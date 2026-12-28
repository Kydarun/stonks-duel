<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class TransactionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'match_player_id' => $this->match_player_id,
            'instrument_id' => $this->instrument_id,
            'type' => $this->type,
            'quantity' => (float) $this->quantity,
            'price' => (float) $this->price,
            'fee' => (float) $this->fee,
            'turn_number' => $this->turn_number,
        ];
    }
}
