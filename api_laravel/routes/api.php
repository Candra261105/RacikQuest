<?php

use App\Http\Controllers\PengendaliRacikQuest;
use Illuminate\Support\Facades\Route;

Route::post('/login', [PengendaliRacikQuest::class, 'login']);
Route::get('/student/dashboard/{user_id}', [PengendaliRacikQuest::class, 'dashboardSiswa']);
Route::get('/student/progress/{user_id}', [PengendaliRacikQuest::class, 'progressSiswa']);
Route::get('/levels', [PengendaliRacikQuest::class, 'levels']);
Route::get('/missions/{level_id}', [PengendaliRacikQuest::class, 'missions']);
Route::get('/mission/{id}', [PengendaliRacikQuest::class, 'mission']);
Route::post('/submit-answer', [PengendaliRacikQuest::class, 'submitAnswer']);
Route::get('/history/{user_id}', [PengendaliRacikQuest::class, 'history']);
Route::get('/leaderboard', [PengendaliRacikQuest::class, 'leaderboard']);
Route::get('/badges', [PengendaliRacikQuest::class, 'badges']);
Route::get('/admin/dashboard', [PengendaliRacikQuest::class, 'adminDashboard']);
Route::post('/seed-demo', [PengendaliRacikQuest::class, 'seedDemo']);
