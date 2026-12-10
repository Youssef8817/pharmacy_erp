<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class ReceiveStockRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'drug_id' => 'required|exists:drugs,id',
            'batch_no' => 'required|string|max:100',
            'expiry_date' => 'required|date|after:today',
            'qty' => 'required|integer|min:1',
        ];
    }
}
