<?php

return [
    'max_turns' => env('DUELS_MAX_TURNS', 20),
    'warmup_steps' => env('DUELS_WARMUP_STEPS', 10),
    'min_volatility' => env('DUELS_MIN_VOLATILITY', 0.05),
];
