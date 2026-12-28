<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class SubmitDrawnChartsRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'drawn_charts' => ['required', 'array'],
            'drawn_charts.*' => ['required', 'array'],
            'drawn_charts.*.*' => ['required', 'numeric'],
        ];
    }

    public function withValidator($validator): void
    {
        $validator->after(function ($validator) {
            $drawnCharts = $this->input('drawn_charts', []);
            $minVolatility = config('duels.min_volatility', 0.05);

            foreach ($drawnCharts as $instrumentId => $prices) {
                $count = count($prices);
                if ($count === 0) continue;

                $mean = array_sum($prices) / $count;
                if ($mean == 0) {
                    $validator->errors()->add("drawn_charts.{$instrumentId}", "The chart drawn is too flat. Inject more structural volatility.");
                    continue;
                }

                $variance = 0.0;
                foreach ($prices as $p) {
                    $variance += pow($p - $mean, 2);
                }
                $stdDev = sqrt($variance / $count);
                $cv = $stdDev / abs($mean);

                if ($cv < $minVolatility) {
                    $validator->errors()->add("drawn_charts.{$instrumentId}", "The chart drawn is too flat (CV: " . round($cv, 4) . "). Inject more structural volatility.");
                }
            }
        });
    }
}
