<?php

use App\Http\Controllers\PengendaliAdmin;
use App\Http\Controllers\PengendaliRacikQuest;
use Illuminate\Support\Facades\Route;

Route::post('/login', [PengendaliRacikQuest::class, 'login'])->middleware('throttle:10,1');
Route::post('/login-siswa', [PengendaliRacikQuest::class, 'loginSiswa'])->middleware('throttle:10,1');

Route::middleware(['auth:sanctum', 'throttle:120,1'])->group(function () {
    Route::post('/logout', [PengendaliRacikQuest::class, 'logout']);
    Route::get('/student/dashboard/{user_id}', [PengendaliRacikQuest::class, 'dashboardSiswa']);
    Route::get('/student/progress/{user_id}', [PengendaliRacikQuest::class, 'progressSiswa']);
    Route::get('/levels', [PengendaliRacikQuest::class, 'levels']);
    Route::get('/missions/{level_id}', [PengendaliRacikQuest::class, 'missions']);
    Route::get('/mission/{id}', [PengendaliRacikQuest::class, 'mission']);
    Route::post('/mission/{id}/start', [PengendaliRacikQuest::class, 'startMission'])->middleware('role:siswa');
    Route::post('/submit-answer', [PengendaliRacikQuest::class, 'submitAnswer'])->middleware('role:siswa');
    Route::get('/history/{user_id}', [PengendaliRacikQuest::class, 'history']);
    Route::get('/leaderboard', [PengendaliRacikQuest::class, 'leaderboard']);
    Route::get('/badges', [PengendaliRacikQuest::class, 'badges']);
    Route::get('/admin/dashboard', [PengendaliRacikQuest::class, 'adminDashboard'])->middleware('role:admin');

    Route::prefix('admin')->middleware('role:admin')->group(function () {
        Route::get('/levels', [PengendaliAdmin::class, 'daftarLevel']);
        Route::post('/levels', [PengendaliAdmin::class, 'simpanLevel']);
        Route::get('/levels/{id}', [PengendaliAdmin::class, 'detailLevel']);
        Route::put('/levels/{id}', [PengendaliAdmin::class, 'perbaruiLevel']);
        Route::delete('/levels/{id}', [PengendaliAdmin::class, 'hapusLevel']);

        Route::get('/missions', [PengendaliAdmin::class, 'daftarMisi']);
        Route::post('/missions', [PengendaliAdmin::class, 'simpanMisi']);
        Route::get('/missions/{id}', [PengendaliAdmin::class, 'detailMisi']);
        Route::put('/missions/{id}', [PengendaliAdmin::class, 'perbaruiMisi']);
        Route::delete('/missions/{id}', [PengendaliAdmin::class, 'hapusMisi']);

        Route::get('/students', [PengendaliAdmin::class, 'daftarSiswa']);
        Route::post('/students', [PengendaliAdmin::class, 'simpanSiswa']);
        Route::get('/students/{id}', [PengendaliAdmin::class, 'detailSiswa']);
        Route::put('/students/{id}', [PengendaliAdmin::class, 'perbaruiSiswa']);
        Route::delete('/students/{id}', [PengendaliAdmin::class, 'hapusSiswa']);

        Route::get('/badges', [PengendaliAdmin::class, 'daftarBadge']);
        Route::post('/badges', [PengendaliAdmin::class, 'simpanBadge']);
        Route::get('/badges/{id}', [PengendaliAdmin::class, 'detailBadge']);
        Route::put('/badges/{id}', [PengendaliAdmin::class, 'perbaruiBadge']);
        Route::delete('/badges/{id}', [PengendaliAdmin::class, 'hapusBadge']);

        Route::get('/all-missions', [PengendaliAdmin::class, 'daftarSemuaMisi']);
    });
});
