<?php

use App\Http\Middleware\EnsurePeran;
use App\Http\Middleware\SecurityHeaders;
use App\Support\ApiResponse;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Exceptions\ThrottleRequestsException;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\AccessDeniedHttpException;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->alias([
            'peran' => EnsurePeran::class,
        ]);

        $middleware->append(SecurityHeaders::class);

        // Render mengakhiri TLS di edge dan meneruskan HTTP + X-Forwarded-*.
        // Hanya percayai proxy bila TRUSTED_PROXIES diisi (Render: "*").
        $trustedProxies = env('TRUSTED_PROXIES');
        if (is_string($trustedProxies) && trim($trustedProxies) !== '') {
            $at = trim($trustedProxies) === '*'
                ? '*'
                : array_values(array_filter(array_map('trim', explode(',', $trustedProxies))));

            $middleware->trustProxies(
                at: $at,
                headers: Request::HEADER_X_FORWARDED_FOR
                    | Request::HEADER_X_FORWARDED_HOST
                    | Request::HEADER_X_FORWARDED_PORT
                    | Request::HEADER_X_FORWARDED_PROTO,
            );
        }

        $middleware->redirectGuestsTo(fn () => route('login'));
        $middleware->redirectUsersTo(fn () => route('dashboard'));
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->render(function (Throwable $e, Request $request) {
            if (! $request->is('api/*')) {
                return null;
            }

            if ($e instanceof ValidationException) {
                return ApiResponse::galat('Data yang dikirim tidak valid.', 422, $e->errors());
            }

            if ($e instanceof AuthenticationException) {
                return ApiResponse::galat('Token tidak valid atau sudah kedaluwarsa.', 401);
            }

            if ($e instanceof AccessDeniedHttpException || $e instanceof \Illuminate\Auth\Access\AuthorizationException) {
                return ApiResponse::galat('Anda tidak berhak mengakses data ini.', 403);
            }

            if ($e instanceof NotFoundHttpException || $e instanceof \Illuminate\Database\Eloquent\ModelNotFoundException) {
                return ApiResponse::galat('Data yang Anda minta tidak ditemukan.', 404);
            }

            if ($e instanceof ThrottleRequestsException) {
                return ApiResponse::galat('Terlalu banyak percobaan. Silakan coba lagi nanti.', 429);
            }

            if (config('app.debug')) {
                return null;
            }

            return ApiResponse::galat('Terjadi kesalahan pada server.', 500);
        });
    })->create();
