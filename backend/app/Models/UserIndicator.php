<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Relations\Pivot;

class UserIndicator extends Pivot
{
    use HasUuids;

    protected $table = 'user_indicators';
}
