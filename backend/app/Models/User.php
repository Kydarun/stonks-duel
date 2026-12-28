<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use Database\Factories\UserFactory;
use Filament\Models\Contracts\FilamentUser;
use Filament\Panel;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

#[Fillable(['name', 'email', 'google_id', 'password', 'avatar', 'coins', 'gems', 'trophies', 'level', 'xp', 'is_guest'])]
#[Hidden(['password', 'remember_token'])]
class User extends Authenticatable implements FilamentUser
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, HasUuids, Notifiable;

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'coins' => 'integer',
            'gems' => 'integer',
            'trophies' => 'integer',
            'level' => 'integer',
            'xp' => 'integer',
            'is_guest' => 'boolean',
        ];
    }

    public function canAccessPanel(Panel $panel): bool
    {
        return ! $this->is_guest && $this->email === 'admin@kydarun.com';
    }

    public function getArenaTierAttribute(): string
    {
        $t = $this->trophies ?? 0;
        if ($t < 1000) {
            return 'THE BASEMENT GARAGE';
        }
        if ($t < 2000) {
            return 'GOLD EXCHANGE';
        }
        return 'THE CYBERPUNK PENTHOUSE';
    }

    public function unlockedIndicators()
    {
        return $this->belongsToMany(Indicator::class, 'user_indicators')
                    ->using(UserIndicator::class)
                    ->withPivot('unlocked_at')
                    ->withTimestamps();
    }

    public function hasUnlockedIndicator(string $slug): bool
    {
        $indicator = Indicator::where('slug', $slug)->first();
        if (!$indicator) {
            return false;
        }
        if ($indicator->is_default) {
            return true;
        }
        return $this->unlockedIndicators()->where('indicators.id', $indicator->id)->exists();
    }
}
