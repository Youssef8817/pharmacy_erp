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
            'batch_no' => 'nullable|string|max:100',
            'expiry_date' => 'required|date|after:today',
            'qty' => 'required|integer|min:1',
            'unit_cost' => 'nullable|numeric|min:0',
            'supplier_id' => 'nullable|exists:suppliers,id',
            'production_date' => 'nullable|date',
            'reason' => 'nullable|string|max:500',
        ];
    }
}
