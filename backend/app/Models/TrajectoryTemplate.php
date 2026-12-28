<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class TrajectoryTemplate extends Model
{
    use HasFactory, HasUuids;

    protected $table = 'trajectory_templates';

    protected $fillable = [
        'name',
        'multipliers',
        'color',
    ];

    protected $casts = [
        'multipliers' => 'array',
    ];
}
