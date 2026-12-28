<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Services\MatchmakingService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MatchmakingController extends Controller
{
    public function __construct(
        protected MatchmakingService $matchmakingService
    ) {}

    public function join(Request $request): JsonResponse
    {
        $user = $request->user() ?? User::where('email', 'guest@stonksduel.com')->first();
        if (!$user) {
            return response()->json(['error' => 'Unauthenticated.'], 401);
        }

        $result = $this->matchmakingService->joinQueue($user);

        return response()->json($result);
    }

    public function cancel(Request $request): JsonResponse
    {
        $user = $request->user() ?? User::where('email', 'guest@stonksduel.com')->first();
        if (!$user) {
            return response()->json(['error' => 'Unauthenticated.'], 401);
        }

        $result = $this->matchmakingService->cancelQueue($user);

        return response()->json($result);
    }

    public function status(Request $request): JsonResponse
    {
        $user = $request->user() ?? User::where('email', 'guest@stonksduel.com')->first();
        if (!$user) {
            return response()->json(['error' => 'Unauthenticated.'], 401);
        }

        $result = $this->matchmakingService->status($user);

        return response()->json($result);
    }
}
