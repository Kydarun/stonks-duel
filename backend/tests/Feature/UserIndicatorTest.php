<?php

namespace Tests\Feature;

use App\Models\Indicator;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class UserIndicatorTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_unlocked_indicator_check(): void
    {
        $user = User::factory()->create();

        $defaultIndicator = Indicator::create([
            'slug' => 'sma',
            'name' => 'SMA',
            'is_default' => true,
        ]);

        $lockedIndicator = Indicator::create([
            'slug' => 'rsi',
            'name' => 'RSI',
            'is_default' => false,
        ]);

        // Default indicator is unlocked for everyone
        $this->assertTrue($user->hasUnlockedIndicator('sma'));

        // Locked indicator is false until attached
        $this->assertFalse($user->hasUnlockedIndicator('rsi'));

        // Unlock for user
        $user->unlockedIndicators()->attach($lockedIndicator->id);

        $this->assertTrue($user->hasUnlockedIndicator('rsi'));
    }
}
