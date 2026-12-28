<?php

namespace App\Strategies;

use App\Contracts\IndicatorStrategyInterface;

class RsiStrategy implements IndicatorStrategyInterface
{
    public function calculate(array $prices, int $period = 14): array
    {
        $count = count($prices);
        if ($count < 2) {
            return ['values' => array_fill(0, $count, 50.0), 'signal' => 'Trajectory neutral.', 'current_rsi' => 50.0];
        }

        $gains = [];
        $losses = [];

        for ($i = 1; $i < $count; $i++) {
            $diff = $prices[$i] - $prices[$i - 1];
            $gains[] = $diff > 0 ? $diff : 0.0;
            $losses[] = $diff < 0 ? abs($diff) : 0.0;
        }

        $rsiValues = [50.0]; // First index default
        for ($i = 0; $i < count($gains); $i++) {
            $sliceGains = array_slice($gains, max(0, $i - $period + 1), min($i + 1, $period));
            $sliceLosses = array_slice($losses, max(0, $i - $period + 1), min($i + 1, $period));

            $avgGain = array_sum($sliceGains) / count($sliceGains);
            $avgLoss = array_sum($sliceLosses) / count($sliceLosses);

            if ($avgLoss == 0) {
                $rsi = 100.0;
            } else {
                $rs = $avgGain / $avgLoss;
                $rsi = 100 - (100 / (1 + $rs));
            }

            $rsiValues[] = round($rsi, 2);
        }

        $lastRsi = end($rsiValues);
        $signal = 'Trajectory neutral.';

        if ($lastRsi > 70) {
            $signal = 'High probability of decline (RSI Overbought).';
        } elseif ($lastRsi < 30) {
            $signal = 'High probability of increase (RSI Oversold).';
        }

        return [
            'values' => $rsiValues,
            'current_rsi' => $lastRsi,
            'signal' => $signal,
        ];
    }
}
