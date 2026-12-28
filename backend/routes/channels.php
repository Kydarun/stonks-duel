<?php

use App\Models\GameMatch;
use Illuminate\Support\Facades\Broadcast;

Broadcast::channel('App.Models.User.{id}', function ($user, $id) {
    return (string) $user->id === (string) $id;
});

Broadcast::channel('user.{id}', function ($user, $id) {
    return (string) $user->id === (string) $id;
});

Broadcast::channel('match.{matchId}', function ($user, $matchId) {
    $match = GameMatch::find($matchId);

    return $match !== null && $match->players()->where('user_id', $user->id)->exists();
});
