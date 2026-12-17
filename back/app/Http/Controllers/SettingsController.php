<?php

namespace App\Http\Controllers;

use App\Models\ActivityLog;
use App\Models\Pharmacy;
use Illuminate\Http\Request;

class SettingsController extends Controller
{
    public const DEFAULTS = [
        'require_shift_for_pos' => true,
        'max_discount_percent' => 100,
        'allow_expired_sale' => false,
        'invoice_footer' => '',
        'receipt_width_mm' => 80,
    ];

    public function show(Request $r)
    {
        $pharmacy = Pharmacy::withoutGlobalScopes()->findOrFail($r->user()->activePharmacyId());

        return [
            'pharmacy' => $pharmacy,
            'settings' => array_merge(self::DEFAULTS, $pharmacy->settings ?? []),
            'subscription' => $pharmacy->settings['subscription'] ?? [
                'plan' => 'تجريبي',
                'status' => 'active',
                'renewal_date' => null,
                'limits' => ['pharmacies' => 5, 'users' => 25, 'products' => 10000],
            ],
        ];
    }

    public function update(Request $r)
    {
        if ($r->user()->role !== 'owner') {
            abort(403, 'الإعدادات للمالك فقط.');
        }

        $r->validate([
            'currency' => 'nullable|string|max:10',
            'language' => 'nullable|string|max:10',
            'timezone' => 'nullable|string|max:50',
            'settings' => 'required|array',
        ]);

        $pharmacy = Pharmacy::withoutGlobalScopes()->findOrFail($r->user()->activePharmacyId());
        $merged = array_merge(self::DEFAULTS, $pharmacy->settings ?? [], $r->input('settings', []));
        $pharmacy->update([
            'currency' => $r->input('currency', $pharmacy->currency),
            'language' => $r->input('language', $pharmacy->language),
            'timezone' => $r->input('timezone', $pharmacy->timezone),
            'settings' => $merged,
        ]);

        return $this->show($r);
    }

    public function activityLogs(Request $r)
    {
        return ActivityLog::withoutGlobalScopes()
            ->where('pharmacy_id', $r->user()->activePharmacyId())
            ->with('user:id,name,email')
            ->latest()->paginate(20);
    }
}
