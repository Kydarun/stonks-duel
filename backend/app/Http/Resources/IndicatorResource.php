<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class IndicatorResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'slug' => $this->slug,
            'name' => $this->name,
            'description' => $this->description,
            'is_default' => $this->is_default,
            'is_unlocked' => $request->user() ? $request->user()->hasUnlockedIndicator($this->slug) : $this->is_default,
        ];
    }
}
