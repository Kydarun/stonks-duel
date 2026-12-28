<?php

namespace App\Services;

use App\Events\MatchFound;
use App\Models\GameMatch;
use App\Models\Instrument;
use App\Models\MatchPlayer;
use App\Models\User;
use Illuminate\Support\Facades\Cache;

class MatchmakingService
{
    private const QUEUE_KEY = 'matchmaking:active_queue';
    private const MATCHED_PREFIX = 'matchmaking:matched:';

    public function joinQueue(User $user): array
    {
        $queue = Cache::get(self::QUEUE_KEY, []);

        $waitingUserId = null;
        $updatedQueue = [];
        foreach ($queue as $queuedId) {
            if ($queuedId !== $user->id && $waitingUserId === null) {
                $waitingUserId = $queuedId;
            } else if ($queuedId !== $user->id) {
                $updatedQueue[] = $queuedId;
            }
        }

        if ($waitingUserId) {
            Cache::put(self::QUEUE_KEY, $updatedQueue, 3600);

            $opponent = User::find($waitingUserId);
            if (!$opponent) {
                return $this->joinQueue($user);
            }

            $match = $this->createMatchBetween($user, $opponent);

            $matchInfo = [
                'status' => 'MATCH_FOUND',
                'match_id' => $match->id,
                'arena' => $match->arena,
            ];
            Cache::put(self::MATCHED_PREFIX . $user->id, $matchInfo, 300);
            Cache::put(self::MATCHED_PREFIX . $opponent->id, $matchInfo, 300);

            MatchFound::dispatch($user->id, $match, [
                'id' => $opponent->id,
                'name' => $opponent->name,
                'avatar' => $opponent->avatar,
                'trophies' => $opponent->trophies,
            ]);

            MatchFound::dispatch($opponent->id, $match, [
                'id' => $user->id,
                'name' => $user->name,
                'avatar' => $user->avatar,
                'trophies' => $user->trophies,
            ]);

            return [
                'status' => 'MATCH_FOUND',
                'match_id' => $match->id,
                'arena' => $match->arena,
            ];
        }

        if (!in_array($user->id, $queue, true)) {
            $queue[] = $user->id;
            Cache::put(self::QUEUE_KEY, $queue, 3600);
        }

        return [
            'status' => 'QUEUED',
            'user_id' => $user->id,
        ];
    }

    public function cancelQueue(User $user): array
    {
        $queue = Cache::get(self::QUEUE_KEY, []);
        $queue = array_values(array_filter($queue, fn($id) => $id !== $user->id));
        Cache::put(self::QUEUE_KEY, $queue, 3600);

        return ['status' => 'CANCELLED'];
    }

    public function status(User $user): array
    {
        $matched = Cache::pull(self::MATCHED_PREFIX . $user->id);
        if (is_array($matched) && ! empty($matched['match_id'])) {
            return [
                'status' => 'MATCH_FOUND',
                'is_queued' => false,
                'match_id' => $matched['match_id'],
                'arena' => $matched['arena'] ?? 'THE BASEMENT GARAGE',
            ];
        }

        $queue = Cache::get(self::QUEUE_KEY, []);
        $isQueued = in_array($user->id, $queue, true);

        return [
            'status' => $isQueued ? 'QUEUED' : 'IDLE',
            'is_queued' => $isQueued,
        ];
    }

    private function createMatchBetween(User $p1, User $p2): GameMatch
    {
        $selectedInstrumentIds = Instrument::inRandomOrder()->limit(4)->pluck('id')->toArray();
        $arena = max($p1->trophies, $p2->trophies) >= 1000 ? 'GOLD EXCHANGE' : 'THE BASEMENT GARAGE';

        $match = GameMatch::create([
            'status' => 'MATCHMAKING',
            'arena' => $arena,
            'instrument_ids' => $selectedInstrumentIds,
            'current_turn' => 0,
            'max_turns' => config('duels.max_turns', 20),
            'warmup_steps' => config('duels.warmup_steps', 10),
        ]);

        MatchPlayer::create([
            'match_id' => $match->id,
            'user_id' => $p1->id,
            'is_ai' => false,
            'current_cash' => 10000.00,
            'peak_nav' => 10000.00,
        ]);

        MatchPlayer::create([
            'match_id' => $match->id,
            'user_id' => $p2->id,
            'is_ai' => false,
            'current_cash' => 10000.00,
            'peak_nav' => 10000.00,
        ]);

        return $match;
    }
}
