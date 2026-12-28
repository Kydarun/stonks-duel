<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ConfigResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'max_turns' => (int) ($this['max_turns'] ?? 20),
            'warmup_steps' => (int) ($this['warmup_steps'] ?? 10),
            'total_points' => (int) (($this['warmup_steps'] ?? 10) + ($this['max_turns'] ?? 20)),
            'min_volatility' => (float) ($this['min_volatility'] ?? 0.05),
            'feature_live_duel_enabled' => true,
            'google_auth_enabled' => ! empty(config('services.google.client_id')),
            'google_client_id' => config('services.google.client_id') ?: null,
        ];
    }
}
