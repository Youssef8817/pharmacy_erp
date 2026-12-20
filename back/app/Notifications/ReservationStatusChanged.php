<?php

namespace App\Notifications;

use App\Models\Reservation;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Notifications\Notification;

class ReservationStatusChanged extends Notification implements ShouldQueue
{
    use Queueable;

    public function __construct(
        public Reservation $reservation,
        public string $oldStatus,
        public string $newStatus,
    ) {}

    public function via(object $notifiable): array
    {
        return ['sms'];
    }

    public function toSms(object $notifiable): string
    {
        $statusAr = match ($this->newStatus) {
            'accepted' => 'مقبول وجاهز للاستلام',
            'rejected' => 'مرفوض',
            'expired' => 'منتهي المهلة',
            default => $this->newStatus,
        };

        return 'تحية من الصيدلية. تم تحديث حالة حجز الدواء رقم #'.$this->reservation->id
            .' إلى: '.$statusAr
            .' (الدواء رقم #'.$this->reservation->drug_id.')';
    }
}
