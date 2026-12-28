<?php

namespace Tests\Feature;

use App\Events\MatchFound;
use App\Events\MatchPlayerReady;
use App\Events\MatchStarting;
use App\Models\GameMatch;
use App\Models\Instrument;
use App\Models\MatchPlayer;
use App\Models\User;
use App\Services\MatchService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Event;
use Tests\TestCase;

class WireframeEndpointsTest extends TestCase
{
    use RefreshDatabase;

    public function test_get_me_returns_profile_wallet_and_tier(): void
    {
        $user = User::factory()->create([
            'name' => 'BULL_RUNNER',
            'avatar' => 'avatar_bull_runner',
            'coins' => 2450,
            'gems' => 120,
            'trophies' => 1250,
        ]);

        $response = $this->actingAs($user)->getJson('/api/me');

        $response->assertSuccessful()
            ->assertJsonPath('data.name', 'BULL_RUNNER')
            ->assertJsonPath('data.avatar', 'avatar_bull_runner')
            ->assertJsonPath('data.coins', 2450)
            ->assertJsonPath('data.gems', 120)
            ->assertJsonPath('data.trophies', 1250)
            ->assertJsonPath('data.tier', 'GOLD EXCHANGE');
    }

    public function test_get_leaderboard_returns_ranked_users(): void
    {
        User::factory()->create([
            'name' => 'Whale_1',
            'trophies' => 2500,
            'avatar' => 'avatar_whale',
        ]);
        User::factory()->create([
            'name' => 'Rookie_2',
            'trophies' => 400,
            'avatar' => 'avatar_rookie',
        ]);

        $response = $this->getJson('/api/leaderboard');

        $response->assertSuccessful();
        $this->assertEquals(1, $response->json('data.0.rank'));
        $this->assertEquals('Whale_1', $response->json('data.0.name'));
        $this->assertEquals(2500, $response->json('data.0.trophies'));
    }

    public function test_matchmaking_queue_flow_and_pairing(): void
    {
        Event::fake([MatchFound::class]);

        Instrument::create([
            'name' => 'NVIDIA',
            'symbol' => 'NVDA',
            'asset_type' => 'Stock',
            'base_price' => 120.00,
        ]);

        $user1 = User::factory()->create(['name' => 'Player1', 'trophies' => 1100]);
        $user2 = User::factory()->create(['name' => 'Player2', 'trophies' => 950]);

        // User 1 joins
        $join1 = $this->actingAs($user1)->postJson('/api/matchmaking/join');
        $join1->assertSuccessful()
            ->assertJsonPath('status', 'QUEUED');

        // Check status
        $status1 = $this->actingAs($user1)->getJson('/api/matchmaking/status');
        $status1->assertSuccessful()
            ->assertJsonPath('is_queued', true);

        // User 2 joins -> match created
        $join2 = $this->actingAs($user2)->postJson('/api/matchmaking/join');
        $join2->assertSuccessful()
            ->assertJsonPath('status', 'MATCH_FOUND');

        Event::assertDispatched(MatchFound::class, 2);
    }

    public function test_matchmaking_cancel_queue(): void
    {
        $user = User::factory()->create();

        $this->actingAs($user)->postJson('/api/matchmaking/join');
        $cancel = $this->actingAs($user)->postJson('/api/matchmaking/cancel');
        $cancel->assertSuccessful()->assertJsonPath('status', 'CANCELLED');

        $status = $this->actingAs($user)->getJson('/api/matchmaking/status');
        $status->assertSuccessful()->assertJsonPath('is_queued', false);
    }

    public function test_pre_match_ready_check(): void
    {
        Event::fake([MatchPlayerReady::class, MatchStarting::class]);

        $user1 = User::factory()->create();
        $user2 = User::factory()->create();

        $match = GameMatch::create([
            'status' => 'MATCHMAKING',
            'arena' => 'THE BASEMENT GARAGE',
            'instrument_ids' => [],
            'current_turn' => 0,
            'max_turns' => 20,
            'warmup_steps' => 10,
        ]);

        $p1 = MatchPlayer::create([
            'match_id' => $match->id,
            'user_id' => $user1->id,
            'is_ai' => false,
            'current_cash' => 10000.00,
            'peak_nav' => 10000.00,
        ]);

        $p2 = MatchPlayer::create([
            'match_id' => $match->id,
            'user_id' => $user2->id,
            'is_ai' => false,
            'current_cash' => 10000.00,
            'peak_nav' => 10000.00,
        ]);

        // Player 1 ready
        $r1 = $this->actingAs($user1)->postJson("/api/matches/{$match->id}/ready");
        $r1->assertSuccessful()->assertJsonPath('status', 'MATCHMAKING');
        Event::assertDispatched(MatchPlayerReady::class);
        Event::assertNotDispatched(MatchStarting::class);

        // Player 2 ready -> transitions to PREPARATION
        $r2 = $this->actingAs($user2)->postJson("/api/matches/{$match->id}/ready");
        $r2->assertSuccessful()->assertJsonPath('status', 'PREPARATION');
        Event::assertDispatched(MatchStarting::class);
    }

    public function test_match_show_includes_arena_and_instruments(): void
    {
        $instrument = Instrument::create([
            'name' => 'Tesla',
            'symbol' => 'TSLA',
            'asset_type' => 'Stock',
            'base_price' => 250.00,
        ]);

        $user = User::factory()->create();
        $match = GameMatch::create([
            'status' => 'PREPARATION',
            'arena' => 'THE BASEMENT GARAGE',
            'instrument_ids' => [$instrument->id],
            'current_turn' => 0,
            'max_turns' => 20,
            'warmup_steps' => 10,
        ]);

        $response = $this->actingAs($user)->getJson("/api/matches/{$match->id}");
        $response->assertSuccessful()
            ->assertJsonPath('data.arena', 'THE BASEMENT GARAGE')
            ->assertJsonPath('data.instruments.0.symbol', 'TSLA');
    }

    public function test_match_completion_generates_scorecard_and_awards(): void
    {
        $user1 = User::factory()->create(['trophies' => 1000, 'coins' => 100, 'gems' => 10]);
        $user2 = User::factory()->create(['trophies' => 1000, 'coins' => 100, 'gems' => 10]);

        $match = GameMatch::create([
            'status' => 'ACTIVE',
            'arena' => 'THE BASEMENT GARAGE',
            'instrument_ids' => [],
            'current_turn' => 19,
            'max_turns' => 20,
            'warmup_steps' => 0,
        ]);

        $p1 = MatchPlayer::create([
            'match_id' => $match->id,
            'user_id' => $user1->id,
            'is_ai' => false,
            'current_cash' => 12000.00,
            'peak_nav' => 12000.00,
            'roi' => 20.00,
            'max_drawdown' => 5.00,
            'sharpe' => 2.50,
        ]);

        $p2 = MatchPlayer::create([
            'match_id' => $match->id,
            'user_id' => $user2->id,
            'is_ai' => false,
            'current_cash' => 9000.00,
            'peak_nav' => 10000.00,
            'roi' => -10.00,
            'max_drawdown' => 15.00,
            'sharpe' => -0.50,
        ]);

        $matchService = app(MatchService::class);
        $p1->is_turn_ready = true;
        $p1->save();
        $p2->is_turn_ready = true;
        $p2->save();

        $matchService->lockTurn($p1);

        $match->refresh();
        $this->assertEquals('COMPLETED', $match->status);
        $this->assertNotNull($match->scorecard);
        $this->assertEquals($p1->id, $match->scorecard['winner_id']);
        $this->assertEquals(25, $match->scorecard['trophy_deltas'][$p1->id]);
        $this->assertEquals(-15, $match->scorecard['trophy_deltas'][$p2->id]);

        $user1->refresh();
        $this->assertEquals(1025, $user1->trophies);
        $this->assertEquals(250, $user1->coins);
        $this->assertEquals(15, $user1->gems);

        $user2->refresh();
        $this->assertEquals(985, $user2->trophies);
    }
}
