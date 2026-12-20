<?php

namespace App\Providers;

use App\Channels\SmsChannel;
use Illuminate\Notifications\ChannelManager;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        $this->app->extend(ChannelManager::class, function ($manager) {
            $manager->extend('sms', function () {
                return new SmsChannel;
            });

            return $manager;
        });
    }
}
