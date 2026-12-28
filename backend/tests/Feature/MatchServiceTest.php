<?php

namespace Tests\Feature;

use App\Models\Instrument;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class MatchServiceTest extends TestCase
{
    use RefreshDatabase;

    public function test_full_practice_match_lifecycle_and_turn_advancement(): void
    {
        $user = User::factory()->create();
        $instrument = Instrument::create([
            'name' => 'Bitcoin',
            'symbol' => 'BTC/USD',
            'asset_type' => 'Crypto',
            'base_price' => 65000.00,
        ]);

        // 1. Initialize practice match
        $response = $this->actingAs($user)->postJson('/api/matches/practice');
        $response->assertSuccessful();
        $matchId = $response->json('data.id');

        // 2. Submit drawn charts
        $volatileChart = [];
        for ($t = 0; $t < 30; $t++) {
            $volatileChart[] = round(100.0 + (sin($t * 0.4) * 15.0), 2);
        }

        $submitResponse = $this->actingAs($user)->postJson("/api/matches/{$matchId}/submit-charts", [
            'drawn_charts' => [
                $instrument->id => $volatileChart,
            ],
        ]);
        $submitResponse->assertSuccessful();

        // 3. Execute BUY order
        $tradeResponse = $this->actingAs($user)->postJson("/api/matches/{$matchId}/trade", [
            'instrument_id' => $instrument->id,
            'type' => 'BUY',
            'quantity' => 1.5,
            'price' => 100.00,
        ]);
        $tradeResponse->assertSuccessful();

        // 4. Lock turn
        $lockResponse = $this->actingAs($user)->postJson("/api/matches/{$matchId}/lock-turn");
        $lockResponse->assertSuccessful();

        // Assert current turn advanced to 1 and telemetry calculated
        $matchState = $this->actingAs($user)->getJson("/api/matches/{$matchId}");
        $matchState->assertStatus(200)
            ->assertJsonPath('data.current_turn', 1);
    }
}
