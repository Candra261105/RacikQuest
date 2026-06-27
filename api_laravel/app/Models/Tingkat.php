<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Tingkat extends Model
{
    protected $table = 'levels';

    protected $fillable = ['nama_level', 'deskripsi', 'tingkat_kesulitan'];

    public function misi()
    {
        return $this->hasMany(Misi::class, 'level_id');
    }
}
