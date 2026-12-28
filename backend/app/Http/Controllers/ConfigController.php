<?php

namespace App\Http\Controllers;

use App\Http\Resources\ConfigResource;
use App\Http\Resources\TrajectoryTemplateResource;
use App\Models\TrajectoryTemplate;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class ConfigController extends Controller
{
    public function config(): ConfigResource
    {
        return new ConfigResource([
            'max_turns' => (int) config('duels.max_turns', 20),
            'warmup_steps' => (int) config('duels.warmup_steps', 10),
            'total_points' => (int) (config('duels.warmup_steps', 10) + config('duels.max_turns', 20)),
            'min_volatility' => (float) config('duels.min_volatility', 0.05),
            'feature_live_duel_enabled' => true,
        ]);
    }

    public function templates(): AnonymousResourceCollection
    {
        return TrajectoryTemplateResource::collection(TrajectoryTemplate::all());
    }
}
