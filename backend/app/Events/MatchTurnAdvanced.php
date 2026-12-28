<?php

namespace App\Events;

use App\Models\GameMatch;
use Illuminate\Broadcasting\Channel;
use Illuminate\Broadcasting\InteractsWithSockets;
use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcastNow;
use Illuminate\Foundation\Events\Dispatchable;

class MatchTurnAdvanced implements ShouldBroadcastNow
{
    use Dispatchable, InteractsWithSockets;

    public function __construct(
        public GameMatch $match,
        public array $telemetry,
        public array $currentPrices = [],
        public array $candles = [],
        public ?array $scorecard = null
    ) {}

    public function broadcastOn(): array
    {
        return [
            new PrivateChannel('match.' . $this->match->id),
        ];
    }

    public function broadcastAs(): string
    {
        return 'MatchTurnAdvanced';
    }

    public function broadcastWith(): array
    {
        return [
            'match_id' => $this->match->id,
            'current_turn' => $this->match->current_turn,
            'max_turns' => $this->match->max_turns,
            'status' => $this->match->status,
            'telemetry' => $this->telemetry,
            'current_prices' => $this->currentPrices,
            'candles' => $this->candles,
            'scorecard' => $this->scorecard ?? $this->match->scorecard,
        ];
    }
}
