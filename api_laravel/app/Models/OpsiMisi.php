<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class OpsiMisi extends Model
{
    protected $table = 'mission_options';

    protected $fillable = ['mission_id', 'nama_opsi', 'tipe_opsi', 'is_correct', 'urutan_benar'];

    protected $casts = ['is_correct' => 'boolean'];
}
