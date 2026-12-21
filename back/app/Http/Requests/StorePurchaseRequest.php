<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StorePurchaseRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'supplier_id' => 'nullable|exists:suppliers,id',
            'items' => 'required|array|min:1',
            'items.*.drug_id' => 'required|exists:drugs,id',
            'items.*.qty' => 'required|integer|min:1',
            'items.*.unit_cost' => 'nullable|numeric|min:0',
            'items.*.batch_no' => 'nullable|string|max:100',
            'items.*.production_date' => 'nullable|date',
            'items.*.expiry_date' => 'required|date|after:today',
            'invoice_no' => 'nullable|string|max:100',
            'invoice_date' => 'nullable|date',
            'discount' => 'nullable|numeric|min:0',
            'tax_amount' => 'nullable|numeric|min:0',
            'paid_amount' => 'nullable|numeric|min:0',
            'payment_method' => 'nullable|in:cash,card,mixed,credit',
            'notes' => 'nullable|string|max:1000',
            'shift_id' => ['nullable', \Illuminate\Validation\Rule::exists('shifts', 'id')
                ->where('pharmacy_id', (int) $this->user()?->activePharmacyId())->where('status', 'open')],
        ];
    }
}
