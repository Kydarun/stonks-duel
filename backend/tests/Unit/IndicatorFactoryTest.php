<?php

namespace Tests\Unit;

use App\Factories\IndicatorFactory;
use App\Strategies\BollingerBandsStrategy;
use App\Strategies\MacdStrategy;
use App\Strategies\RsiStrategy;
use App\Strategies\SmaStrategy;
use InvalidArgumentException;
use Tests\TestCase;

class IndicatorFactoryTest extends TestCase
{
    public function test_resolves_valid_strategies(): void
    {
        $factory = new IndicatorFactory();

        $this->assertInstanceOf(SmaStrategy::class, $factory->make('sma'));
        $this->assertInstanceOf(RsiStrategy::class, $factory->make('rsi'));
        $this->assertInstanceOf(MacdStrategy::class, $factory->make('macd'));
        $this->assertInstanceOf(BollingerBandsStrategy::class, $factory->make('bollinger_bands'));
    }

    public function test_throws_exception_for_invalid_slug(): void
    {
        $this->expectException(InvalidArgumentException::class);
        $factory = new IndicatorFactory();
        $factory->make('invalid_indicator');
    }
}
