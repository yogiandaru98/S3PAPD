<?php

namespace App\Http\Controllers;

use App\Services\RingkasanPermintaan;
use Illuminate\Http\Request;
use Illuminate\View\View;

class DashboardController extends Controller
{
    public function __invoke(Request $request, RingkasanPermintaan $ringkasan): View
    {
        return view('dashboard', $ringkasan->untuk($request->user()));
    }
}
