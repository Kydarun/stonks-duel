<?php

namespace App\Http\Controllers;

use App\Actions\ExecuteTradeAction;
use App\Http\Requests\CreatePracticeMatchRequest;
use App\Http\Requests\ExecuteTradeRequest;
use App\Http\Requests\LockTurnRequest;
use App\Http\Requests\SubmitDrawnChartsRequest;
use App\Http\Resources\MatchResource;
use App\Http\Resources\TransactionResource;
use App\Models\GameMatch;
use App\Models\Instrument;
use App\Services\MatchService;

class MatchController extends Controller
{
    public function __construct(
        protected MatchService $matchService,
        protected ExecuteTradeAction $executeTradeAction
    ) {}

    public function practice(CreatePracticeMatchRequest $request): MatchResource
    {
        $user = $request->user();
        if (!$user) {
            // Fallback for guest testing
            $user = \App\Models\User::firstOrCreate(
                ['email' => 'guest@stonksduel.com'],
                ['name' => 'Guest Player', 'password' => bcrypt('guest')]
            );
        }

        $match = $this->matchService->createPracticeMatch($user);

        return new MatchResource($match);
    }

    public function show(GameMatch $match): MatchResource
    {
        return new MatchResource($match->load(['players.user', 'players.positions.instrument', 'players.transactions']));
    }

    public function submitCharts(SubmitDrawnChartsRequest $request, GameMatch $match): MatchResource
    {
        $user = $request->user() ?? \App\Models\User::where('email', 'guest@stonksduel.com')->first();
        $player = $match->players()->where('user_id', $user?->id)->firstOrFail();

        $this->matchService->submitDrawnCharts($player, $request->input('drawn_charts'));

        return new MatchResource($match->fresh(['players.positions.instrument', 'players.transactions']));
    }

    public function trade(ExecuteTradeRequest $request, GameMatch $match): TransactionResource
    {
        $user = $request->user() ?? \App\Models\User::where('email', 'guest@stonksduel.com')->first();
        $player = $match->players()->where('user_id', $user?->id)->firstOrFail();
        $instrument = Instrument::findOrFail($request->input('instrument_id'));

        $transaction = $this->executeTradeAction->execute(
            $player,
            $instrument,
            $request->input('type'),
            (float) $request->input('quantity'),
            (float) $request->input('price')
        );

        return new TransactionResource($transaction);
    }

    public function lockTurn(LockTurnRequest $request, GameMatch $match): MatchResource
    {
        $user = $request->user() ?? \App\Models\User::where('email', 'guest@stonksduel.com')->first();
        $player = $match->players()->where('user_id', $user?->id)->firstOrFail();

        $updatedMatch = $this->matchService->lockTurn($player);

        return new MatchResource($updatedMatch);
    }

    public function ready(\Illuminate\Http\Request $request, GameMatch $match): \Illuminate\Http\JsonResponse
    {
        $user = $request->user() ?? \App\Models\User::where('email', 'guest@stonksduel.com')->first();
        $player = $match->players()->where('user_id', $user?->id)->firstOrFail();

        $player->is_turn_ready = true;
        $player->save();

        \App\Events\MatchPlayerReady::dispatch($match, $player->id);

        $allReady = $match->players()->where('is_turn_ready', false)->count() === 0;
        if ($allReady) {
            $match->status = 'PREPARATION';
            $match->players()->update(['is_turn_ready' => false]);
            $match->save();

            \App\Events\MatchStarting::dispatch($match);
        }

        return response()->json([
            'status' => $match->status,
            'is_ready' => true,
        ]);
    }
}
