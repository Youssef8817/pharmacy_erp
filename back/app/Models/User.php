<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

#[Fillable(['name', 'email', 'phone', 'password', 'pharmacy_id', 'branch_id', 'role', 'status', 'permissions', 'last_login_at'])]
#[Hidden(['password', 'remember_token'])]
class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    public const ROLE_OWNER = 'owner';

    public const ROLE_PHARMACIST = 'pharmacist';

    public const ROLE_CASHIER = 'cashier';

    public static array $roles = [self::ROLE_OWNER, self::ROLE_PHARMACIST, self::ROLE_CASHIER];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'permissions' => 'array',
            'last_login_at' => 'datetime',
        ];
    }

    public function pharmacy()
    {
        return $this->belongsTo(Pharmacy::class);
    }

    public function branch()
    {
        return $this->belongsTo(PharmacyBranch::class, 'branch_id');
    }

    public function hasRole(string|array $role): bool
    {
        return is_array($role) ? in_array($this->role, $role) : $this->role === $role;
    }

    public function hasAnyRole(array $roles): bool
    {
        return in_array($this->role, $roles);
    }

    // ---------- Multi-pharmacy tenant context (Owner -> Pharmacies) ----------

    /** @return array<int> pharmacy ids this user may operate on */
    public function accessiblePharmacyIds(): array
    {
        if ($this->role === self::ROLE_OWNER) {
            $owned = Pharmacy::where('owner_user_id', $this->id)->pluck('id')->all();
            $ids = array_values(array_unique([...$owned, ...($this->pharmacy_id ? [(int) $this->pharmacy_id] : [])]));

            return $ids;
        }

        return $this->pharmacy_id ? [(int) $this->pharmacy_id] : [];
    }

    public function canAccessPharmacy(?int $pharmacyId): bool
    {
        if (! $pharmacyId) {
            return false;
        }

        return in_array((int) $pharmacyId, $this->accessiblePharmacyIds(), true);
    }

    public function accessiblePharmacies()
    {
        return Pharmacy::whereIn('id', $this->accessiblePharmacyIds())->orderBy('id')->get();
    }

    /**
     * Active pharmacy: X-Pharmacy-Id header when accessible, else the
     * user's home pharmacy. Memoized per request.
     */
    public function activePharmacyId(): ?int
    {
        $app = app();
        if ($app->bound('active_pharmacy_id')) {
            $cached = $app->make('active_pharmacy_id');

            return $cached instanceof \stdClass ? null : $cached;
        }
        // Sentinel guard against re-entrancy while resolving (a null
        // instance would not satisfy Container::bound()).
        $app->instance('active_pharmacy_id', new \stdClass);

        $id = null;
        $header = request()?->header('X-Pharmacy-Id');
        if ($header && $this->canAccessPharmacy((int) $header)) {
            $id = (int) $header;
        } elseif ($this->pharmacy_id) {
            $id = (int) $this->pharmacy_id;
        } else {
            $id = $this->accessiblePharmacyIds()[0] ?? null;
        }

        $app->instance('active_pharmacy_id', $id);

        return $id;
    }

    /**
     * The pharmacy's single operational stock location. Legacy
     * pharmacy_branches rows are kept only as the public-finder publish
     * target / stock location key — the ERP has no branch management.
     * Prefers the user's assigned branch when it belongs to the active
     * pharmacy, otherwise the pharmacy's first branch (created lazily
     * only on write paths, never here).
     */
    public function activeBranchId(): ?int
    {
        $app = app();
        if ($app->bound('active_branch_id')) {
            $cached = $app->make('active_branch_id');

            return $cached instanceof \stdClass ? null : $cached;
        }
        // PharmacyBranch itself uses BelongsToPharmacy: without this guard
        // the lookup below re-enters the scope and recurses forever.
        $app->instance('active_branch_id', new \stdClass);

        $pharmacyId = $this->activePharmacyId();
        $branchId = null;

        if ($pharmacyId) {
            if ($this->branch_id) {
                $belongs = PharmacyBranch::whereKey($this->branch_id)
                    ->where('pharmacy_id', $pharmacyId)
                    ->exists();
                if ($belongs) {
                    $branchId = (int) $this->branch_id;
                }
            }
            $branchId ??= PharmacyBranch::where('pharmacy_id', $pharmacyId)
                ->orderBy('id')->value('id');
            $branchId = $branchId ? (int) $branchId : null;
        }

        $app->instance('active_branch_id', $branchId);

        return $branchId;
    }

    /** Branch to write operational rows against; creates the pharmacy's
     *  single default branch lazily on first write (legacy rows with a
     *  null branch remain readable via pharmacy_id scopes). */
    public function resolveBranchIdForWrite(): ?int
    {
        $branchId = $this->activeBranchId();
        if ($branchId) {
            return $branchId;
        }
        $pharmacyId = $this->activePharmacyId();
        if (! $pharmacyId) {
            return null;
        }
        $pharmacy = Pharmacy::find($pharmacyId);

        return $pharmacy ? (int) $pharmacy->ensureDefaultBranch()->id : null;
    }

    public function isSuspended(): bool
    {
        return ($this->status ?? 'active') === 'suspended';
    }

    // ---------- Permissions (role defaults + per-user overrides) ----------

    public static function permissionKeys(): array
    {
        return ['dashboard', 'pharmacies', 'pos', 'products', 'inventory', 'purchases', 'suppliers', 'returns', 'stocktaking', 'cashbox', 'financials', 'reports', 'users', 'settings'];
    }

    public static function defaultPermissionsForRole(?string $role): array
    {
        $all = array_fill_keys(self::permissionKeys(), true);

        return match ($role) {
            self::ROLE_OWNER => $all,
            self::ROLE_PHARMACIST => array_merge($all, [
                'pharmacies' => false,
                'users' => false,
                'settings' => false,
            ]),
            default => [ // cashier: limited
                'dashboard' => true,
                'pharmacies' => false,
                'pos' => true,
                'products' => false,
                'inventory' => true,
                'purchases' => false,
                'suppliers' => false,
                'returns' => false,
                'stocktaking' => false,
                'cashbox' => true,
                'financials' => false,
                'reports' => false,
                'users' => false,
                'settings' => false,
            ],
        };
    }

    public function resolvedPermissions(): array
    {
        $resolved = self::defaultPermissionsForRole($this->role);
        foreach (($this->permissions ?? []) as $key => $value) {
            if (array_key_exists($key, $resolved)) {
                $resolved[$key] = (bool) $value;
            }
        }

        return $resolved;
    }

    public function hasPermission(string $key): bool
    {
        return $this->resolvedPermissions()[$key] ?? false;
    }

    public function ownedPharmacies()
    {
        return $this->hasMany(Pharmacy::class, 'owner_user_id');
    }

    public function shifts()
    {
        return $this->hasMany(Shift::class);
    }
}
