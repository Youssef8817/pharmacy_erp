<?php

namespace Database\Seeders;

/**
 * Demo photos (Wikimedia Commons, see public/images/CREDITS.md) assigned by
 * dosage form. Returns public-relative paths; the public API makes them absolute.
 */
class DemoImages
{
    private const FORM_GROUPS = [
        'tablet' => 'tablet', 'capsule' => 'capsule',
        'syrup' => 'syrup', 'suspension' => 'syrup',
        'ampoule' => 'ampoule', 'injection' => 'ampoule', 'vial' => 'ampoule',
        'inhaler' => 'inhaler', 'suppository' => 'suppository', 'kit' => 'kit',
        'cream' => 'cream', 'ointment' => 'cream', 'gel' => 'cream',
        'drops' => 'drops', 'eye_drops' => 'drops',
    ];

    public static function drug(?string $form, int $index = 0): ?string
    {
        $group = self::FORM_GROUPS[strtolower((string) $form)] ?? 'generic';
        $files = self::files('drugs', $group) ?: self::files('drugs', 'generic');

        return $files ? '/images/drugs/'.$files[$index % count($files)] : null;
    }

    public static function pharmacy(int $index): ?string
    {
        $files = self::files('pharmacies', 'pharmacy');

        return $files ? '/images/pharmacies/'.$files[$index % count($files)] : null;
    }

    /** @return list<string> */
    private static function files(string $dir, string $prefix): array
    {
        $found = glob(public_path("images/{$dir}/{$prefix}-*.jpg")) ?: [];
        sort($found);

        return array_map('basename', $found);
    }
}
