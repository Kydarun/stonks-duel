<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Instrument extends Model
{
    use HasFactory, HasUuids;

    protected $fillable = [
        'name',
        'symbol',
        'asset_type',
        'base_price',
        'real_world_equivalent',
    ];

    protected $casts = [
        'base_price' => 'decimal:4',
    ];
}
