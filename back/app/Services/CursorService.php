<?php

namespace App\Services;

use Carbon\Carbon;

class CursorService
{
    public function encode(string $updatedAt, int $id): string
    {
        // Normalize to UTC database-compatible format (Y-m-d H:i:s)
        // Handle both ISO8601 (2026-12-08T18:09:11+00:00) and database format (2026-12-08 18:09:11)
        $carbon = Carbon::parse($updatedAt)->utc();
        $normalized = $carbon->format('Y-m-d H:i:s');

        $payload = json_encode(['u' => $normalized, 'i' => $id]);

        return base64_encode($payload);
    }

    public function decode(string $cursor): ?array
    {
        try {
            $decoded = base64_decode($cursor, true);
            if ($decoded === false) {
                return null;
            }
            $data = json_decode($decoded, true);
            if (! $data || ! isset($data['u'], $data['i'])) {
                return null;
            }

            return $data;
        } catch (\Throwable) {
            return null;
        }
    }

    public function applyToQuery($query, ?string $cursor, string $updatedAtColumn = 'updated_at', string $idColumn = 'id')
    {
        if (! $cursor) {
            return $query;
        }

        $decoded = $this->decode($cursor);
        if (! $decoded) {
            return $query;
        }

        // The cursor stores timestamp in Y-m-d H:i:s format, which matches database storage
        return $query->where(function ($q) use ($decoded, $updatedAtColumn, $idColumn) {
            $q->where($updatedAtColumn, '>', $decoded['u'])
                ->orWhere(function ($q2) use ($decoded, $updatedAtColumn, $idColumn) {
                    $q2->where($updatedAtColumn, $decoded['u'])
                        ->where($idColumn, '>', $decoded['i']);
                });
        });
    }
}
