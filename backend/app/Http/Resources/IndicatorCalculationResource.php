<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class IndicatorCalculationResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'slug' => $this['slug'] ?? '',
            'data' => $this['data'] ?? [],
        ];
    }
}
