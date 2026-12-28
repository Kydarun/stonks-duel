<?php

namespace App\Strategies;

use App\Contracts\IndicatorStrategyInterface;

class BollingerBandsStrategy implements IndicatorStrategyInterface
{
    public function calculate(array $prices, int $period = 20, float $stdDevMultiplier = 2.0): array
    {
        $count = count($prices);
        $upper = [];
        $middle = [];
        $lower = [];

        for ($i = 0; $i < $count; $i++) {
            if ($i < $period - 1) {
                $upper[] = null;
                $middle[] = null;
                $lower[] = null;
            } else {
                $slice = array_slice($prices, $i - $period + 1, $period);
                $mean = array_sum($slice) / $period;
                
                $variance = 0.0;
                foreach ($slice as $val) {
                    $variance += pow($val - $mean, 2);
                }
                $stdDev = sqrt($variance / $period);

                $middle[] = round($mean, 4);
                $upper[] = round($mean + ($stdDevMultiplier * $stdDev), 4);
                $lower[] = round($mean - ($stdDevMultiplier * $stdDev), 4);
            }
        }

        $lastPrice = end($prices);
        $lastUpper = end($upper) ?? $lastPrice;
        $lastLower = end($lower) ?? $lastPrice;

        $signal = 'Trajectory neutral.';
        if ($lastPrice >= $lastUpper) {
            $signal = 'Bollinger Bands flag upper band squeeze/overbought.';
        } elseif ($lastPrice <= $lastLower) {
            $signal = 'Bollinger Bands flag lower band squeeze/oversold.';
        }

        return [
            'upper' => $upper,
            'middle' => $middle,
            'lower' => $lower,
            'signal' => $signal,
        ];
    }
}
