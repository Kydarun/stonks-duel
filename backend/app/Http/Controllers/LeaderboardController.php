<?php

namespace App\Http\Controllers;

use App\Http\Resources\LeaderboardResource;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class LeaderboardController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        $users = User::orderByDesc('trophies')
            ->limit(50)
            ->get();

        $rank = 1;
        $items = $users->map(function (User $user) use (&$rank) {
            return [
                'rank' => $rank++,
                'id' => $user->id,
                'name' => $user->name,
                'avatar' => $user->avatar,
                'trophies' => $user->trophies,
                'tier' => $user->arena_tier,
            ];
        });

        return LeaderboardResource::collection($items);
    }
}
