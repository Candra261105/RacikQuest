<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Jawaban extends Model
{
    protected $table = 'answers';

    protected $fillable = ['user_id', 'mission_id', 'jawaban', 'is_correct', 'waktu_pengerjaan'];

    protected $casts = ['jawaban' => 'array', 'is_correct' => 'boolean'];
}
