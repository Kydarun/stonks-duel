<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class AuthControllerTest extends TestCase
{
    use RefreshDatabase;

    public function test_me_requires_sanctum_token(): void
    {
        $this->getJson('/api/me')->assertStatus(401);
    }

    public function test_guest_auth_issues_sanctum_bearer_token(): void
    {
        $res = $this->postJson('/api/auth/guest')
            ->assertStatus(201)
            ->assertJsonStructure(['token', 'user' => ['id', 'name', 'coins', 'gems', 'trophies', 'tier', 'is_guest']]);

        $this->assertTrue($res->json('user.is_guest'));

        $token = $res->json('token');
        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->getJson('/api/me')
            ->assertOk()
            ->assertJsonPath('data.id', $res->json('user.id'));
    }

    public function test_email_register_and_login_flow(): void
    {
        $reg = $this->postJson('/api/auth/register', [
            'name' => 'AlphaTrader',
            'email' => 'alpha@example.com',
            'password' => 'secret1234',
        ])
            ->assertStatus(201)
            ->assertJsonPath('user.name', 'AlphaTrader')
            ->assertJsonPath('user.is_guest', false);

        $this->assertNotEmpty($reg->json('token'));

        $this->postJson('/api/auth/login', [
            'email' => 'alpha@example.com',
            'password' => 'wrongpassword',
        ])->assertStatus(401);

        $login = $this->postJson('/api/auth/login', [
            'email' => 'alpha@example.com',
            'password' => 'secret1234',
        ])->assertOk();

        $token = $login->json('token');
        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/auth/logout')
            ->assertOk();
    }

    public function test_google_sign_in_creates_and_authenticates_user(): void
    {
        config(['services.google.client_id' => 'test-client-id']);

        Http::fake([
            'https://oauth2.googleapis.com/tokeninfo*' => Http::response([
                'sub' => 'google-uid-999',
                'email' => 'guser@example.com',
                'name' => 'Google Trader',
                'aud' => 'test-client-id',
            ], 200),
        ]);

        $res = $this->postJson('/api/auth/google', [
            'id_token' => 'fake-id-token',
        ])
            ->assertOk()
            ->assertJsonPath('user.email', 'guser@example.com')
            ->assertJsonPath('user.is_guest', false);

        $this->assertNotEmpty($res->json('token'));
        $this->assertDatabaseHas('users', [
            'email' => 'guser@example.com',
            'google_id' => 'google-uid-999',
        ]);
    }

    public function test_register_from_guest_upgrades_existing_guest_account(): void
    {
        $guestRes = $this->postJson('/api/auth/guest')->assertStatus(201);
        $guestId = $guestRes->json('user.id');
        $guestToken = $guestRes->json('token');

        User::where('id', $guestId)->update([
            'coins' => 5000,
            'trophies' => 1420,
        ]);

        $res = $this->withHeader('Authorization', 'Bearer ' . $guestToken)
            ->postJson('/api/auth/register', [
                'name' => 'UpgradedBull',
                'email' => 'upgraded@example.com',
                'password' => 'strongpass123',
            ])
            ->assertOk()
            ->assertJsonPath('upgraded', true)
            ->assertJsonPath('user.id', $guestId)
            ->assertJsonPath('user.name', 'UpgradedBull')
            ->assertJsonPath('user.email', 'upgraded@example.com')
            ->assertJsonPath('user.coins', 5000)
            ->assertJsonPath('user.trophies', 1420)
            ->assertJsonPath('user.is_guest', false);

        $this->assertSame(1, User::count());
        $this->assertNotEmpty($res->json('token'));
    }

    public function test_google_sign_in_from_guest_upgrades_existing_guest_account(): void
    {
        config(['services.google.client_id' => 'test-client-id']);

        $guestRes = $this->postJson('/api/auth/guest')->assertStatus(201);
        $guestId = $guestRes->json('user.id');
        $guestToken = $guestRes->json('token');

        User::where('id', $guestId)->update([
            'gems' => 300,
            'trophies' => 1350,
        ]);

        Http::fake([
            'https://oauth2.googleapis.com/tokeninfo*' => Http::response([
                'sub' => 'google-uid-upgrade',
                'email' => 'gupgrade@example.com',
                'name' => 'Google Bull',
                'aud' => 'test-client-id',
            ], 200),
        ]);

        $this->withHeader('Authorization', 'Bearer ' . $guestToken)
            ->postJson('/api/auth/google', [
                'id_token' => 'fake-id-token',
            ])
            ->assertOk()
            ->assertJsonPath('upgraded', true)
            ->assertJsonPath('user.id', $guestId)
            ->assertJsonPath('user.email', 'gupgrade@example.com')
            ->assertJsonPath('user.google_id', null)
            ->assertJsonPath('user.gems', 300)
            ->assertJsonPath('user.trophies', 1350)
            ->assertJsonPath('user.is_guest', false);

        $this->assertSame(1, User::count());
        $this->assertDatabaseHas('users', [
            'id' => $guestId,
            'google_id' => 'google-uid-upgrade',
            'is_guest' => false,
        ]);
    }

    public function test_new_guest_starts_at_level_one_and_can_update_profile(): void
    {
        $guestRes = $this->postJson('/api/auth/guest')
            ->assertStatus(201)
            ->assertJsonPath('user.level', 1)
            ->assertJsonPath('user.xp', 0)
            ->assertJsonPath('user.coins', 0)
            ->assertJsonPath('user.gems', 0)
            ->assertJsonPath('user.trophies', 0);

        $token = $guestRes->json('token');

        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->patchJson('/api/me', [
                'name' => 'BearKing',
                'avatar' => 'avatar_bear_raider',
            ])
            ->assertOk()
            ->assertJsonPath('data.name', 'BearKing')
            ->assertJsonPath('data.avatar', 'avatar_bear_raider');

        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->patchJson('/api/me', [
                'avatar' => 'invalid_avatar',
            ])
            ->assertStatus(422);
    }
}
