<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class MatchPlayer extends Model
{
    use HasFactory, HasUuids;

    protected $table = 'match_players';

    protected $fillable = [
        'match_id',
        'user_id',
        'is_ai',
        'drawn_charts',
        'current_cash',
        'peak_nav',
        'roi',
        'max_drawdown',
        'sharpe',
        'is_turn_ready',
    ];

    protected $casts = [
        'is_ai' => 'boolean',
        'drawn_charts' => 'array',
        'current_cash' => 'decimal:2',
        'peak_nav' => 'decimal:2',
        'roi' => 'decimal:4',
        'max_drawdown' => 'decimal:4',
        'sharpe' => 'decimal:4',
        'is_turn_ready' => 'boolean',
    ];

    public function match(): BelongsTo
    {
        return $this->belongsTo(GameMatch::class, 'match_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function positions(): HasMany
    {
        return $this->hasMany(Position::class, 'match_player_id');
    }

    public function transactions(): HasMany
    {
        return $this->hasMany(Transaction::class, 'match_player_id');
    }
}
