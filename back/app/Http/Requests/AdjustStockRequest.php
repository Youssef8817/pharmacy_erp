<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class AdjustStockRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'drug_id' => 'required|exists:drugs,id',
            'batch_id' => 'required|exists:stock_batches,id',
            'qty_change' => 'required|integer',
            'reason' => 'required|string|max:500',
        ];
    }
}
