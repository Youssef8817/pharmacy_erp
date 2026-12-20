<?php

namespace App\Channels;

use Illuminate\Notifications\Notification;
use Illuminate\Support\Facades\Log;

class SmsChannel
{
    public function send($notifiable, Notification $notification): void
    {
        $phone = $notifiable->routeNotificationFor('sms');

        if (! $phone) {
            return;
        }

        $message = $notification->toSms($notifiable);

        $driver = config('services.sms.driver', 'log');

        match ($driver) {
            'log' => Log::info('[SMS] to '.$phone.': '.$message),
            default => Log::warning('Sms driver ["'.$driver.'"] is not configured; SMS to '.$phone.' was not sent.'),
        };
    }
}
