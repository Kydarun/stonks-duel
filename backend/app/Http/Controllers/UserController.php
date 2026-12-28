<?php

namespace App\Http\Controllers;

use App\Http\Requests\UpdateProfileRequest;
use App\Http\Resources\MatchResource;
use App\Http\Resources\UserResource;
use App\Models\GameMatch;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class UserController extends Controller
{
    public function me(Request $request): UserResource
    {
        return new UserResource($request->user());
    }

    public function update(UpdateProfileRequest $request): UserResource
    {
        $user = $request->user();
        $user->fill($request->validated());
        $user->save();

        return new UserResource($user->fresh());
    }

    public function matches(Request $request): AnonymousResourceCollection
    {
        $user = $request->user() ?? User::where('email', 'guest@stonksduel.com')->first();
        if (!$user) {
            return MatchResource::collection(collect());
        }

        $matches = GameMatch::whereHas('players', function ($query) use ($user) {
            $query->where('user_id', $user->id);
        })
        ->with(['players.positions.instrument', 'players.transactions'])
        ->latest()
        ->paginate(20);

        return MatchResource::collection($matches);
    }
}
