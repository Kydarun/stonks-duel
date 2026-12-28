<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class MatchPlayerResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'match_id' => $this->match_id,
            'user_id' => $this->user_id,
            'is_ai' => $this->is_ai,
            'drawn_charts' => $this->drawn_charts,
            'current_cash' => (float) $this->current_cash,
            'peak_nav' => (float) $this->peak_nav,
            'roi' => (float) $this->roi,
            'max_drawdown' => (float) $this->max_drawdown,
            'sharpe' => (float) $this->sharpe,
            'is_turn_ready' => $this->is_turn_ready,
            'user' => new UserResource($this->whenLoaded('user')),
            'positions' => PositionResource::collection($this->whenLoaded('positions')),
            'transactions' => TransactionResource::collection($this->whenLoaded('transactions')),
        ];
    }
}
