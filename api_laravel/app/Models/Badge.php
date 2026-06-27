<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Badge extends Model
{
    protected $table = 'badges';

    protected $fillable = ['nama_badge', 'deskripsi', 'minimum_score', 'icon'];
}
