<?php

namespace Database\Seeders;

use App\Models\Indicator;
use Illuminate\Database\Seeder;

class IndicatorsSeeder extends Seeder
{
    public function run(): void
    {
        $indicators = [
            [
                'slug' => 'sma',
                'name' => 'Simple Moving Average (SMA)',
                'description' => 'Calculates the average asset price over a specified rolling window.',
                'is_default' => true,
            ],
            [
                'slug' => 'rsi',
                'name' => 'Relative Strength Index (RSI)',
                'description' => 'Measures speed and change of price movements to flag overbought (>70) or oversold (<30) levels.',
                'is_default' => false,
            ],
            [
                'slug' => 'macd',
                'name' => 'Moving Average Convergence Divergence (MACD)',
                'description' => 'Trend-following momentum indicator showing relationship between two moving averages.',
                'is_default' => false,
            ],
            [
                'slug' => 'bollinger_bands',
                'name' => 'Bollinger Bands',
                'description' => 'Volatility bands placed above and below a moving average.',
                'is_default' => false,
            ],
        ];

        foreach ($indicators as $data) {
            Indicator::updateOrCreate(['slug' => $data['slug']], $data);
        }
    }
}
