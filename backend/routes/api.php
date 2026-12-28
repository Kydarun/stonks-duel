<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\ConfigController;
use App\Http\Controllers\IndicatorController;
use App\Http\Controllers\LeaderboardController;
use App\Http\Controllers\MatchController;
use App\Http\Controllers\MatchmakingController;
use App\Http\Controllers\UserController;
use Illuminate\Support\Facades\Route;

// Public authentication routes
Route::post('/auth/guest', [AuthController::class, 'guest']);
Route::post('/auth/register', [AuthController::class, 'register']);
Route::post('/auth/login', [AuthController::class, 'login']);
Route::post('/auth/google', [AuthController::class, 'google']);

// Public configuration, templates & leaderboard
Route::get('/config', [ConfigController::class, 'config']);
Route::get('/duel-templates', [ConfigController::class, 'templates']);
Route::get('/leaderboard', [LeaderboardController::class, 'index']);

// Authenticated routes (Sanctum Bearer token for both guests & registered users)
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/auth/logout', [AuthController::class, 'logout']);

    Route::get('/me', [UserController::class, 'me']);
    Route::patch('/me', [UserController::class, 'update']);
    Route::get('/user/matches', [UserController::class, 'matches']);

    Route::post('/matchmaking/join', [MatchmakingController::class, 'join']);
    Route::post('/matchmaking/cancel', [MatchmakingController::class, 'cancel']);
    Route::get('/matchmaking/status', [MatchmakingController::class, 'status']);

    Route::post('/matches/practice', [MatchController::class, 'practice']);
    Route::get('/matches/{match}', [MatchController::class, 'show']);
    Route::post('/matches/{match}/ready', [MatchController::class, 'ready']);
    Route::post('/matches/{match}/submit-charts', [MatchController::class, 'submitCharts']);
    Route::post('/matches/{match}/trade', [MatchController::class, 'trade']);
    Route::post('/matches/{match}/lock-turn', [MatchController::class, 'lockTurn']);

    Route::get('/indicators', [IndicatorController::class, 'index']);
    Route::post('/matches/{match}/indicators/{slug}', [IndicatorController::class, 'calculate']);
});
