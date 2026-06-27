<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class BadgeSiswa extends Model
{
    protected $table = 'user_badges';

    protected $fillable = ['user_id', 'badge_id'];
}
