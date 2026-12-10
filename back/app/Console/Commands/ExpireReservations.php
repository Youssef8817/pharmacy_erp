<?php

namespace App\Console\Commands;

use App\Services\ReservationService;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;

#[Signature('reservations:expire')]
#[Description('Expire old pending reservations and release accepted reservations past pickup deadline')]
class ExpireReservations extends Command
{
    public function __construct(protected ReservationService $reservations)
    {
        parent::__construct();
    }

    public function handle(): int
    {
        $expiredCount = $this->reservations->expireOldReservations();

        $this->info("Expired {$expiredCount} reservations.");

        return self::SUCCESS;
    }
}
