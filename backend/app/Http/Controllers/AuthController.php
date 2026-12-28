<?php

namespace App\Http\Controllers;

use App\Http\Requests\GoogleAuthRequest;
use App\Http\Requests\LoginRequest;
use App\Http\Requests\RegisterRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;

class AuthController extends Controller
{
    public function guest(): JsonResponse
    {
        $suffix = Str::upper(Str::random(5));
        $user = User::create([
            'name' => 'GUEST_' . $suffix,
            'email' => 'guest_' . Str::lower(Str::random(12)) . '@guest.stonksduel.local',
            'password' => Str::random(32),
            'avatar' => 'avatar_bull_runner',
            'coins' => 0,
            'gems' => 0,
            'trophies' => 0,
            'level' => 1,
            'xp' => 0,
            'is_guest' => true,
        ]);

        $token = $user->createToken('guest-client')->plainTextToken;

        return response()->json([
            'token' => $token,
            'user' => new UserResource($user),
        ], 201);
    }

    public function register(RegisterRequest $request): JsonResponse
    {
        $name = $request->string('name')->trim()->value();
        $email = Str::lower($request->string('email')->trim()->value());
        $currentUser = $request->user('sanctum');

        if ($currentUser && $currentUser->is_guest) {
            $currentUser->update([
                'name' => $name,
                'email' => $email,
                'password' => $request->input('password'),
                'is_guest' => false,
            ]);
            $currentUser->currentAccessToken()?->delete();
            $token = $currentUser->createToken('game-client')->plainTextToken;

            return response()->json([
                'token' => $token,
                'user' => new UserResource($currentUser->fresh()),
                'upgraded' => true,
            ], 200);
        }

        $user = User::create([
            'name' => $name,
            'email' => $email,
            'password' => $request->input('password'),
            'avatar' => 'avatar_bull_runner',
            'coins' => 0,
            'gems' => 0,
            'trophies' => 0,
            'level' => 1,
            'xp' => 0,
            'is_guest' => false,
        ]);

        $token = $user->createToken('game-client')->plainTextToken;

        return response()->json([
            'token' => $token,
            'user' => new UserResource($user),
            'upgraded' => false,
        ], 201);
    }

    public function login(LoginRequest $request): JsonResponse
    {
        $email = Str::lower($request->string('email')->trim()->value());
        $user = User::where('email', $email)->first();

        if (! $user || ! Hash::check($request->input('password'), $user->password)) {
            return response()->json([
                'message' => 'Invalid email or password.',
            ], 401);
        }

        $token = $user->createToken('game-client')->plainTextToken;

        return response()->json([
            'token' => $token,
            'user' => new UserResource($user),
        ]);
    }

    public function google(GoogleAuthRequest $request): JsonResponse
    {
        $response = Http::timeout(6)->get('https://oauth2.googleapis.com/tokeninfo', [
            'id_token' => $request->input('id_token'),
        ]);

        if (! $response->ok()) {
            return response()->json([
                'message' => 'Invalid Google ID token.',
            ], 401);
        }

        $claims = $response->json();
        $expectedClientId = config('services.google.client_id');
        if ($expectedClientId && ($claims['aud'] ?? null) !== $expectedClientId) {
            return response()->json([
                'message' => 'Google token audience mismatch.',
            ], 401);
        }

        $googleId = $claims['sub'] ?? null;
        $email = isset($claims['email']) ? Str::lower($claims['email']) : null;
        if (! $googleId || ! $email) {
            return response()->json([
                'message' => 'Google token missing required claims.',
            ], 401);
        }

        $user = User::where('google_id', $googleId)
            ->orWhere('email', $email)
            ->first();

        $upgraded = false;
        if (! $user) {
            $currentUser = $request->user('sanctum');
            if ($currentUser && $currentUser->is_guest) {
                $currentUser->update([
                    'name' => Str::limit($claims['name'] ?? $currentUser->name, 32, ''),
                    'email' => $email,
                    'google_id' => $googleId,
                    'is_guest' => false,
                ]);
                $currentUser->currentAccessToken()?->delete();
                $user = $currentUser->fresh();
                $upgraded = true;
            } else {
                $user = User::create([
                    'name' => Str::limit($claims['name'] ?? explode('@', $email)[0], 32, ''),
                    'email' => $email,
                    'google_id' => $googleId,
                    'password' => Str::random(32),
                    'avatar' => 'avatar_bull_runner',
                    'coins' => 0,
                    'gems' => 0,
                    'trophies' => 0,
                    'is_guest' => false,
                ]);
            }
        } else {
            if (! $user->google_id) {
                $user->google_id = $googleId;
            }
            $user->is_guest = false;
            $user->save();
        }

        $token = $user->createToken('google-client')->plainTextToken;

        return response()->json([
            'token' => $token,
            'user' => new UserResource($user),
            'upgraded' => $upgraded,
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()?->currentAccessToken()?->delete();

        return response()->json([
            'message' => 'Logged out.',
        ]);
    }
}
