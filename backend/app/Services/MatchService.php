<?php

namespace App\Services;

use App\Events\MatchOpponentJoined;
use App\Events\MatchTurnAdvanced;
use App\Events\MatchTurnReady;
use App\Models\GameMatch;
use App\Models\Instrument;
use App\Models\MatchPlayer;
use App\Models\Position;
use App\Models\User;
use Illuminate\Support\Facades\Redis;
use InvalidArgumentException;

class MatchService
{
    /**
     * Initializes a practice match against an AI bot.
     */
    public function createPracticeMatch(User $user): GameMatch
    {
        $selectedInstrumentIds = Instrument::inRandomOrder()->limit(4)->pluck('id')->toArray();

        $match = GameMatch::create([
            'status' => 'PREPARATION',
            'arena' => 'THE BASEMENT GARAGE',
            'instrument_ids' => $selectedInstrumentIds,
            'current_turn' => 0,
            'max_turns' => config('duels.max_turns', 20),
            'warmup_steps' => config('duels.warmup_steps', 10),
        ]);

        $humanPlayer = MatchPlayer::create([
            'match_id' => $match->id,
            'user_id' => $user->id,
            'is_ai' => false,
            'current_cash' => 10000.00,
            'peak_nav' => 10000.00,
        ]);

        $aiPlayer = MatchPlayer::create([
            'match_id' => $match->id,
            'user_id' => null,
            'is_ai' => true,
            'current_cash' => 10000.00,
            'peak_nav' => 10000.00,
        ]);

        return $match->load('players');
    }

    /**
     * Submits custom drawn charts for a player and auto-generates AI curves if in practice mode.
     */
    public function submitDrawnCharts(MatchPlayer $player, array $drawnCharts): MatchPlayer
    {
        $player->drawn_charts = $drawnCharts;
        $player->is_turn_ready = true;
        $player->save();

        $match = $player->match;

        // Auto-generate AI curves if playing against bot
        $aiPlayer = $match->players()->where('is_ai', true)->first();
        if ($aiPlayer && empty($aiPlayer->drawn_charts)) {
            $totalPoints = $match->warmup_steps + $match->max_turns;
            $aiCharts = [];
            foreach ($match->instrument_ids as $instId) {
                // Generate valid sine-wave trajectory
                $base = [];
                for ($t = 0; $t < $totalPoints; $t++) {
                    $base[] = round(100.0 + (sin($t * 0.3) * 15.0) + ($t * 0.5), 2);
                }
                $aiCharts[$instId] = $base;
            }
            $aiPlayer->drawn_charts = $aiCharts;
            $aiPlayer->is_turn_ready = true;
            $aiPlayer->save();
        }

        // If both players submitted charts, transition match to TRADING
        $readyCount = $match->players()->where('is_turn_ready', true)->count();
        if ($readyCount >= 2) {
            $match->status = 'TRADING';
            $match->save();

            // Reset turn ready state for Turn 1
            $match->players()->update(['is_turn_ready' => false]);
        }

        return $player->fresh();
    }

    /**
     * Locks player turn and triggers advancement if both players are ready.
     */
    public function lockTurn(MatchPlayer $player): GameMatch
    {
        $player->is_turn_ready = true;
        $player->save();

        $match = $player->match;

        MatchTurnReady::dispatch($match, $player->id);

        // Auto-trade and ready AI bot if playing against practice bot
        $aiPlayer = $match->players()->where('is_ai', true)->first();
        if ($aiPlayer && !$aiPlayer->is_turn_ready) {
            $this->executeAiTurn($match, $aiPlayer);
            $aiPlayer->is_turn_ready = true;
            $aiPlayer->save();
        }

        $allReady = $match->players()->where('is_turn_ready', false)->count() === 0;
        if ($allReady) {
            $this->advanceTurn($match);
        }

        return $match->fresh(['players']);
    }

    private function executeAiTurn(GameMatch $match, MatchPlayer $aiPlayer): void
    {
        $humanPlayer = $match->players()->where('id', '!=', $aiPlayer->id)->first();
        $charts = $humanPlayer->drawn_charts ?? [];
        if (empty($charts)) {
            return;
        }

        $turnIndex = $match->warmup_steps + max(0, $match->current_turn - 1);
        $prevIndex = max(0, $turnIndex - 1);
        $cash = (float) $aiPlayer->current_cash;

        foreach ($match->instrument_ids ?? [] as $instId) {
            if (!isset($charts[$instId]) || !is_array($charts[$instId])) {
                continue;
            }
            $series = $charts[$instId];
            $price = (float) ($series[$turnIndex] ?? end($series));
            $prevPrice = (float) ($series[$prevIndex] ?? $price);
            if ($price <= 0.0) {
                continue;
            }

            $position = Position::where('match_player_id', $aiPlayer->id)
                ->where('instrument_id', $instId)
                ->first();

            if ($position && (float) $position->quantity > 0.00001) {
                $avg = (float) $position->average_buy_price;
                $change = $avg > 0.0 ? ($price - $avg) / $avg : 0.0;
                if ($change >= 0.04 || $change <= -0.025 || $match->current_turn >= $match->max_turns - 1) {
                    $cash += (float) $position->quantity * $price;
                    $position->delete();
                }
            } elseif ($cash >= 500.0 && $price > $prevPrice * 1.002) {
                $notional = round($cash * 0.25, 2);
                $qty = round($notional / $price, 6);
                if ($qty > 0.0) {
                    $cash -= $notional;
                    Position::create([
                        'match_player_id' => $aiPlayer->id,
                        'instrument_id' => $instId,
                        'quantity' => $qty,
                        'average_buy_price' => $price,
                    ]);
                }
            }
        }

        $aiPlayer->current_cash = max(0.0, round($cash, 2));
    }

    /**
     * Advances turn step index, evaluates open positions, and computes performance metrics.
     */
    public function advanceTurn(GameMatch $match): void
    {
        $match->current_turn += 1;
        $turnIndex = $match->warmup_steps + $match->current_turn - 1;

        $players = $match->players()->with(['positions', 'user'])->get();
        $telemetry = [];
        $currentPrices = [];
        $candles = [];

        foreach ($players as $player) {
            $opponent = $players->firstWhere('id', '!=', $player->id);
            $opponentCharts = $opponent->drawn_charts ?? [];

            $portfolioValue = (float) $player->current_cash;
            foreach ($player->positions as $position) {
                $instrumentId = $position->instrument_id;
                $currentPrice = $opponentCharts[$instrumentId][$turnIndex] ?? $position->average_buy_price;

                $portfolioValue += ($position->quantity * $currentPrice);
            }

            $nav = max(0.01, $portfolioValue);
            $player->peak_nav = max((float) $player->peak_nav, $nav);
            $player->roi = round((($nav - 10000.00) / 10000.00) * 100, 4);

            $drawdown = (($player->peak_nav - $nav) / $player->peak_nav) * 100;
            $player->max_drawdown = max((float) $player->max_drawdown, round($drawdown, 4));

            $risk = max(1.0, (float) $player->max_drawdown);
            $player->sharpe = round(($player->roi / $risk), 4);

            $player->is_turn_ready = false;
            $player->save();

            $telemetry[$player->id] = [
                'cash' => $player->current_cash,
                'nav' => $nav,
                'roi' => $player->roi,
                'max_drawdown' => $player->max_drawdown,
                'sharpe' => $player->sharpe,
            ];
        }

        if ($players->isNotEmpty()) {
            $refPlayer = $players[0];
            $refOpponent = $players->firstWhere('id', '!=', $refPlayer->id);
            $refCharts = $refOpponent->drawn_charts ?? [];
            foreach ($match->instrument_ids as $instId) {
                $pNow = (float) ($refCharts[$instId][$turnIndex] ?? 100.0);
                $pPrev = (float) ($refCharts[$instId][max(0, $turnIndex - 1)] ?? $pNow);
                $spread = abs($pNow - $pPrev) * 0.2;

                $currentPrices[$instId] = $pNow;
                $candles[$instId] = [
                    'open' => $pPrev,
                    'close' => $pNow,
                    'high' => max($pPrev, $pNow) + $spread,
                    'low' => min($pPrev, $pNow) - $spread,
                ];
            }
        }

        $scorecard = null;
        if ($match->current_turn >= $match->max_turns) {
            $match->status = 'COMPLETED';
            $scorecard = $this->resolveMatchResults($players, $match);
        }

        $match->save();

        MatchTurnAdvanced::dispatch($match, $telemetry, $currentPrices, $candles, $scorecard);
    }

    private function resolveMatchResults($players, GameMatch $match): array
    {
        if (count($players) < 2) {
            return [];
        }

        $p1 = $players[0];
        $p2 = $players[1];

        $p1Wins = 0;
        $p2Wins = 0;

        $roiWinnerId = $p1->roi >= $p2->roi ? $p1->id : $p2->id;
        if ($p1->roi > $p2->roi) $p1Wins++;
        elseif ($p2->roi > $p1->roi) $p2Wins++;

        $drawdownWinnerId = $p1->max_drawdown <= $p2->max_drawdown ? $p1->id : $p2->id;
        if ($p1->max_drawdown < $p2->max_drawdown) $p1Wins++;
        elseif ($p2->max_drawdown < $p1->max_drawdown) $p2Wins++;

        $sharpeWinnerId = $p1->sharpe >= $p2->sharpe ? $p1->id : $p2->id;
        if ($p1->sharpe > $p2->sharpe) $p1Wins++;
        elseif ($p2->sharpe > $p1->sharpe) $p2Wins++;

        $overallWinnerId = $p1Wins >= 2 ? $p1->id : ($p2Wins >= 2 ? $p2->id : null);

        $this->updatePlayerTrophies($p1, $p1Wins >= 2 ? 25 : -15);
        $this->updatePlayerTrophies($p2, $p2Wins >= 2 ? 25 : -15);

        $winnerPlayer = $p1Wins >= 2 ? $p1 : ($p2Wins >= 2 ? $p2 : null);
        if ($winnerPlayer && $winnerPlayer->user) {
            $winnerPlayer->user->increment('coins', 150);
            $winnerPlayer->user->increment('gems', 5);
        }

        $scorecard = [
            'roi_winner_id' => $roiWinnerId,
            'drawdown_winner_id' => $drawdownWinnerId,
            'sharpe_winner_id' => $sharpeWinnerId,
            'winner_id' => $overallWinnerId,
            'trophy_deltas' => [
                $p1->id => $p1Wins >= 2 ? 25 : -15,
                $p2->id => $p2Wins >= 2 ? 25 : -15,
            ],
            'rewards' => [
                'coins' => 150,
                'gems' => 5,
            ],
        ];

        $match->scorecard = $scorecard;
        return $scorecard;
    }

    private function updatePlayerTrophies(MatchPlayer $player, int $delta): void
    {
        if ($player->user) {
            $player->user->trophies = max(0, (int) $player->user->trophies + $delta);
            $player->user->save();
        }

        if ($player->user_id) {
            try {
                Redis::zincrby('leaderboard:duels', $delta, $player->user_id);
            } catch (\Throwable $e) {
            }
        }
    }
}
