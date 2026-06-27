<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Misi extends Model
{
    protected $table = 'missions';

    protected $fillable = ['level_id', 'nama_misi', 'deskripsi', 'tipe_misi', 'timer'];

    public function tingkat()
    {
        return $this->belongsTo(Tingkat::class, 'level_id');
    }

    public function opsi()
    {
        return $this->hasMany(OpsiMisi::class, 'mission_id')->orderBy('id');
    }
}
