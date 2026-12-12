<?php
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(web: __DIR__.'/../routes/web.php', health: '/up')
    ->withMiddleware(function (Middleware $middleware): void {
        // Only enable wildcard proxy trust when the container is bound to loopback
        // and is exclusively reached through the controlled reverse proxy.
        if (filter_var(env('TRUST_REVERSE_PROXY', false), FILTER_VALIDATE_BOOLEAN)) $middleware->trustProxies(at: '*');
    })
    ->withExceptions(function (Exceptions $exceptions): void {})
    ->create();
