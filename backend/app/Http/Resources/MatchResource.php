<?php

namespace App\Http\Resources;

use App\Models\Instrument;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class MatchResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'status' => $this->status,
            'arena' => $this->arena ?? 'THE BASEMENT GARAGE',
            'instrument_ids' => $this->instrument_ids,
            'instruments' => InstrumentResource::collection(
                Instrument::whereIn('id', $this->instrument_ids ?? [])->get()
            ),
            'current_turn' => $this->current_turn,
            'max_turns' => $this->max_turns,
            'warmup_steps' => $this->warmup_steps,
            'scorecard' => $this->scorecard,
            'players' => MatchPlayerResource::collection($this->whenLoaded('players')),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
