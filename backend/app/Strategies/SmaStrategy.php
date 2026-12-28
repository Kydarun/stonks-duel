<?php

namespace App\Strategies;

use App\Contracts\IndicatorStrategyInterface;

class SmaStrategy implements IndicatorStrategyInterface
{
    public function calculate(array $prices, int $period = 14): array
    {
        $count = count($prices);
        if ($count === 0) {
            return ['values' => [], 'signal' => 'Trajectory neutral.'];
        }

        $smaValues = [];
        for ($i = 0; $i < $count; $i++) {
            if ($i < $period - 1) {
                $smaValues[] = null;
            } else {
                $slice = array_slice($prices, $i - $period + 1, $period);
                $smaValues[] = round(array_sum($slice) / $period, 4);
            }
        }

        $lastPrice = end($prices);
        $lastSma = end($smaValues) ?? $lastPrice;

        $signal = 'Trajectory neutral.';
        if ($lastPrice > $lastSma) {
            $signal = 'SMA flags bullish momentum.';
        } elseif ($lastPrice < $lastSma) {
            $signal = 'SMA flags bearish drift.';
        }

        return [
            'values' => $smaValues,
            'signal' => $signal,
        ];
    }
}
