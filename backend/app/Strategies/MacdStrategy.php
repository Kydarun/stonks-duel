<?php

namespace App\Strategies;

use App\Contracts\IndicatorStrategyInterface;

class MacdStrategy implements IndicatorStrategyInterface
{
    public function calculate(array $prices): array
    {
        $count = count($prices);
        if ($count < 26) {
            $zeros = array_fill(0, $count, 0.0);
            return [
                'macd' => $zeros,
                'signal_line' => $zeros,
                'histogram' => $zeros,
                'signal' => 'Trajectory neutral.',
            ];
        }

        $ema12 = $this->calculateEma($prices, 12);
        $ema26 = $this->calculateEma($prices, 26);

        $macdLine = [];
        for ($i = 0; $i < $count; $i++) {
            $macdLine[] = round($ema12[$i] - $ema26[$i], 4);
        }

        $signalLine = $this->calculateEma($macdLine, 9);
        $histogram = [];
        for ($i = 0; $i < $count; $i++) {
            $histogram[] = round($macdLine[$i] - $signalLine[$i], 4);
        }

        $lastMacd = end($macdLine);
        $lastSignal = end($signalLine);

        $signal = 'Trajectory neutral.';
        if ($lastMacd > $lastSignal) {
            $signal = 'MACD flags bullish crossover.';
        } elseif ($lastMacd < $lastSignal) {
            $signal = 'MACD flags bearish crossover.';
        }

        return [
            'macd' => $macdLine,
            'signal_line' => $signalLine,
            'histogram' => $histogram,
            'signal' => $signal,
        ];
    }

    private function calculateEma(array $values, int $period): array
    {
        $count = count($values);
        $k = 2 / ($period + 1);
        $ema = [];

        $ema[0] = $values[0];
        for ($i = 1; $i < $count; $i++) {
            $ema[$i] = ($values[$i] * $k) + ($ema[$i - 1] * (1 - $k));
        }

        return $ema;
    }
}
