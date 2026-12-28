<?php

namespace Tests\Feature;

use App\Models\GameMatch;
use App\Models\Instrument;
use App\Models\MatchPlayer;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class SubmitDrawnChartsRequestTest extends TestCase
{
    use RefreshDatabase;

    public function test_rejects_flatline_drawn_chart_with_low_volatility(): void
    {
        $user = User::factory()->create();
        $instrument = Instrument::create([
            'name' => 'Test Asset',
            'symbol' => 'TEST',
            'asset_type' => 'Stock',
            'base_price' => 100.00,
        ]);

        $match = GameMatch::create([
            'status' => 'PREPARATION',
            'instrument_ids' => [$instrument->id],
            'current_turn' => 0,
            'max_turns' => 20,
            'warmup_steps' => 10,
        ]);

        $player = MatchPlayer::create([
            'match_id' => $match->id,
            'user_id' => $user->id,
            'is_ai' => false,
            'current_cash' => 10000.00,
            'peak_nav' => 10000.00,
        ]);

        // Perfectly flat line array (CV = 0.0 < 0.05)
        $flatlineChart = array_fill(0, 30, 100.0);

        $response = $this->actingAs($user)
            ->postJson("/api/matches/{$match->id}/submit-charts", [
                'drawn_charts' => [
                    $instrument->id => $flatlineChart,
                ],
            ]);

        $response->assertStatus(422)
            ->assertJsonValidationErrors(["drawn_charts.{$instrument->id}"]);
    }

    public function test_accepts_volatile_drawn_chart(): void
    {
        $user = User::factory()->create();
        $instrument = Instrument::create([
            'name' => 'Test Asset',
            'symbol' => 'TEST',
            'asset_type' => 'Stock',
            'base_price' => 100.00,
        ]);

        $match = GameMatch::create([
            'status' => 'PREPARATION',
            'instrument_ids' => [$instrument->id],
            'current_turn' => 0,
            'max_turns' => 20,
            'warmup_steps' => 10,
        ]);

        $player = MatchPlayer::create([
            'match_id' => $match->id,
            'user_id' => $user->id,
            'is_ai' => false,
            'current_cash' => 10000.00,
            'peak_nav' => 10000.00,
        ]);

        // Sine wave array with sufficient volatility (CV >= 0.05)
        $volatileChart = [];
        for ($t = 0; $t < 30; $t++) {
            $volatileChart[] = round(100.0 + (sin($t * 0.4) * 15.0), 2);
        }

        $response = $this->actingAs($user)
            ->postJson("/api/matches/{$match->id}/submit-charts", [
                'drawn_charts' => [
                    $instrument->id => $volatileChart,
                ],
            ]);

        $response->assertSuccessful();
    }
}
