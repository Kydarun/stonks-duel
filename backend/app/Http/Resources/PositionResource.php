<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PositionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'match_player_id' => $this->match_player_id,
            'instrument_id' => $this->instrument_id,
            'quantity' => (float) $this->quantity,
            'average_buy_price' => (float) $this->average_buy_price,
            'instrument' => new InstrumentResource($this->whenLoaded('instrument')),
        ];
    }
}
