<?php

namespace App\Http\Controllers;

use App\Actions\CalculateIndicatorAction;
use App\Http\Requests\CalculateIndicatorRequest;
use App\Http\Resources\IndicatorCalculationResource;
use App\Http\Resources\IndicatorResource;
use App\Models\GameMatch;
use App\Models\Indicator;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class IndicatorController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        return IndicatorResource::collection(Indicator::all());
    }

    public function calculate(CalculateIndicatorRequest $request, GameMatch $match, string $slug, CalculateIndicatorAction $action): IndicatorCalculationResource
    {
        $user = $request->user() ?? \App\Models\User::where('email', 'guest@stonksduel.com')->first();
        if (!$user) {
            abort(401, 'Unauthorized.');
        }

        $prices = $request->input('prices', []);

        $result = $action->execute($user, $match, $slug, $prices);

        return new IndicatorCalculationResource([
            'slug' => $slug,
            'data' => $result,
        ]);
    }
}
