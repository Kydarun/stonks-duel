<?php

namespace Database\Seeders;

use App\Models\TrajectoryTemplate;
use Illuminate\Database\Seeder;

class TrajectoryTemplatesSeeder extends Seeder
{
    public function run(): void
    {
        $templates = [
            [
                'name' => 'Bull Run',
                'color' => '#10B981',
                'multipliers' => [1.00, 1.02, 1.05, 1.08, 1.12, 1.15, 1.18, 1.22, 1.25, 1.30, 1.35, 1.38, 1.42, 1.45, 1.50, 1.55, 1.60, 1.65, 1.70, 1.75, 1.80, 1.85, 1.90, 1.95, 2.00, 2.05, 2.10, 2.15, 2.20, 2.25],
            ],
            [
                'name' => 'Bear Collapse',
                'color' => '#EF4444',
                'multipliers' => [1.00, 0.98, 0.95, 0.92, 0.88, 0.85, 0.82, 0.78, 0.75, 0.70, 0.65, 0.62, 0.58, 0.55, 0.50, 0.48, 0.45, 0.42, 0.40, 0.38, 0.35, 0.33, 0.30, 0.28, 0.25, 0.23, 0.20, 0.18, 0.15, 0.12],
            ],
            [
                'name' => 'Volatile V-Reversal',
                'color' => '#3B82F6',
                'multipliers' => [1.00, 0.95, 0.90, 0.82, 0.75, 0.70, 0.65, 0.68, 0.75, 0.85, 0.95, 1.05, 1.15, 1.25, 1.35, 1.40, 1.45, 1.50, 1.55, 1.60, 1.65, 1.70, 1.75, 1.80, 1.85, 1.90, 1.95, 2.00, 2.05, 2.10],
            ],
            [
                'name' => 'Sideways Wave',
                'color' => '#F59E0B',
                'multipliers' => [1.00, 1.08, 0.92, 1.10, 0.90, 1.12, 0.88, 1.15, 0.85, 1.10, 0.92, 1.08, 0.94, 1.06, 0.95, 1.05, 0.95, 1.08, 0.92, 1.10, 0.90, 1.12, 0.88, 1.10, 0.92, 1.08, 0.94, 1.06, 0.95, 1.05],
            ],
        ];

        foreach ($templates as $data) {
            TrajectoryTemplate::updateOrCreate(['name' => $data['name']], $data);
        }
    }
}
