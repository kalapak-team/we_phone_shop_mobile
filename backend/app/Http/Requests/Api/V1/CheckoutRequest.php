<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;

class CheckoutRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'address_id' => ['required', 'uuid', 'exists:addresses,id'],
            'payment_method' => ['required', 'string', 'in:cod,bank_transfer,credit_card,e_wallet,bakong'],
            'shipping_method' => ['nullable', 'string'],
            'notes' => ['nullable', 'string', 'max:500'],
        ];
    }
}
