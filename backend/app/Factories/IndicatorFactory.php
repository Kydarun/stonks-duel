<?php

namespace App\Factories;

use App\Contracts\IndicatorStrategyInterface;
use App\Strategies\BollingerBandsStrategy;
use App\Strategies\MacdStrategy;
use App\Strategies\RsiStrategy;
use App\Strategies\SmaStrategy;
use InvalidArgumentException;

class IndicatorFactory
{
    /**
     * Map of indicator slugs to strategy classes.
     *
     * @var array<string, class-string<IndicatorStrategyInterface>>
     */
    protected array $strategies = [
        'sma' => SmaStrategy::class,
        'rsi' => RsiStrategy::class,
        'macd' => MacdStrategy::class,
        'bollinger_bands' => BollingerBandsStrategy::class,
    ];

    /**
     * Resolves the strategy instance for a given indicator slug.
     */
    public function make(string $slug): IndicatorStrategyInterface
    {
        $slug = strtolower($slug);
        if (!isset($this->strategies[$slug])) {
            throw new InvalidArgumentException("Strategy not found for indicator slug: {$slug}");
        }

        return app($this->strategies[$slug]);
    }
}
