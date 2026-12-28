<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'avatar' => $this->avatar ?? 'avatar_bull_runner',
            'coins' => (int) ($this->coins ?? 0),
            'gems' => (int) ($this->gems ?? 0),
            'trophies' => (int) ($this->trophies ?? 0),
            'level' => (int) ($this->level ?? 1),
            'xp' => (int) ($this->xp ?? 0),
            'tier' => $this->arena_tier,
            'is_guest' => (bool) ($this->is_guest ?? false),
        ];
    }
}
