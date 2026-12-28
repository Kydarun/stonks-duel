<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class GameMatch extends Model
{
    use HasFactory, HasUuids;

    protected $table = 'matches';

    protected $fillable = [
        'status',
        'arena',
        'instrument_ids',
        'current_turn',
        'max_turns',
        'warmup_steps',
        'scorecard',
    ];

    protected $casts = [
        'instrument_ids' => 'array',
        'current_turn' => 'integer',
        'max_turns' => 'integer',
        'warmup_steps' => 'integer',
        'scorecard' => 'array',
    ];

    public function players(): HasMany
    {
        return $this->hasMany(MatchPlayer::class, 'match_id');
    }
}
