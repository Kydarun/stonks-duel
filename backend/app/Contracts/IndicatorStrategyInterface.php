<?php

namespace App\Contracts;

interface IndicatorStrategyInterface
{
    /**
     * Calculates indicator values from a price history array.
     *
     * @param array<float> $prices
     * @return array<string, mixed>
     */
    public function calculate(array $prices): array;
}
