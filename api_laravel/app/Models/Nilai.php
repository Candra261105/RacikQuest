<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Nilai extends Model
{
    protected $table = 'scores';

    protected $fillable = ['user_id', 'mission_id', 'score', 'bonus_waktu', 'penalti', 'total_score', 'status'];

    public function siswa()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function misi()
    {
        return $this->belongsTo(Misi::class, 'mission_id');
    }
}
