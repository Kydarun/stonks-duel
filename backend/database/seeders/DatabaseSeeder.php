<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'admin@kydarun.com'],
            [
                'name' => 'ADMIN',
                'password' => env('ADMIN_PASSWORD', 'password'),
                'avatar' => 'avatar_bull_runner',
                'coins' => 2450,
                'gems' => 120,
                'trophies' => 1250,
                'level' => 4,
                'xp' => 85,
                'is_guest' => false,
            ]
        );

        $this->call([
            IndicatorsSeeder::class,
            InstrumentsSeeder::class,
            TrajectoryTemplatesSeeder::class,
        ]);
    }
}
