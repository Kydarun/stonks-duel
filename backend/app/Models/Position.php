<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Position extends Model
{
    use HasFactory, HasUuids;

    protected $fillable = [
        'match_player_id',
        'instrument_id',
        'quantity',
        'average_buy_price',
    ];

    protected $casts = [
        'quantity' => 'decimal:4',
        'average_buy_price' => 'decimal:4',
    ];

    public function matchPlayer(): BelongsTo
    {
        return $this->belongsTo(MatchPlayer::class, 'match_player_id');
    }

    public function instrument(): BelongsTo
    {
        return $this->belongsTo(Instrument::class, 'instrument_id');
    }
}
