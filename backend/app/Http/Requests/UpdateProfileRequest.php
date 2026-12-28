<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateProfileRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'name' => ['sometimes', 'string', 'min:2', 'max:32'],
            'avatar' => ['sometimes', 'string', 'in:avatar_bull_runner,avatar_bear_raider'],
        ];
    }
}
