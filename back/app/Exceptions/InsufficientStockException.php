<?php

namespace App\Exceptions;

class InsufficientStockException extends \Exception
{
    public function __construct(string $message = 'Insufficient stock', int $code = 422, ?\Throwable $previous = null)
    {
        parent::__construct($message, $code, $previous);
    }
}
