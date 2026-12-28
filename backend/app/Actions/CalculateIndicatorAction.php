<?php

namespace App\Actions;

use App\Factories\IndicatorFactory;
use App\Models\GameMatch;
use App\Models\User;
use Illuminate\Auth\Access\AuthorizationException;

class CalculateIndicatorAction
{
    public function __construct(
        protected IndicatorFactory $indicatorFactory
    ) {}

    /**
     * Executes the indicator strategy for a given match and indicator slug.
     */
    public function execute(User $user, GameMatch $match, string $slug, array $prices): array
    {
        if (!$user->hasUnlockedIndicator($slug)) {
            throw new AuthorizationException("Indicator {$slug} is locked for this user.");
        }

        $strategy = $this->indicatorFactory->make($slug);

        return $strategy->calculate($prices);
    }
}
