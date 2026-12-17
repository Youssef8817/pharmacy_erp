<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreDrugRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'name_ar' => 'required|string|max:255',
            'name_en' => 'nullable|string|max:255',
            'active_ingredient' => 'nullable|string|max:255',
            'form' => 'nullable|string|max:100',
            'strength' => 'nullable|string|max:100',
            'category' => 'nullable|string|max:100',
            'manufacturer' => 'nullable|string|max:255',
            'unit' => 'nullable|string|max:50',
            'sell_by_unit' => 'nullable|boolean',
            'min_stock' => 'nullable|integer|min:0',
            'image_url' => 'nullable|string|max:500',
            'is_local' => 'nullable|boolean',
            'is_active' => 'nullable|boolean',
            'pharmacy_id' => 'nullable|exists:pharmacies,id',
            'price' => 'required|numeric|min:0',
            'barcodes' => 'nullable|array',
            'barcodes.*' => 'string|max:50',
        ];
    }
}
