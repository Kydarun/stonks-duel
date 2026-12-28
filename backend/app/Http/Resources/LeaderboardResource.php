<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class LeaderboardResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'rank' => $this->resource['rank'] ?? 1,
            'user_id' => $this->resource['id'] ?? null,
            'name' => $this->resource['name'] ?? 'Anonymous Trader',
            'avatar' => $this->resource['avatar'] ?? 'avatar_bull_runner',
            'trophies' => (int) ($this->resource['trophies'] ?? 0),
            'tier' => $this->resource['tier'] ?? 'GOLD EXCHANGE',
        ];
    }
}
