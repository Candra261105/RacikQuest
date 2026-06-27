<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('levels', function (Blueprint $table) {
            $table->id();
            $table->string('nama_level');
            $table->text('deskripsi');
            $table->string('tingkat_kesulitan');
            $table->timestamps();
        });

        Schema::create('missions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('level_id')->constrained('levels')->cascadeOnDelete();
            $table->string('nama_misi');
            $table->text('deskripsi');
            $table->string('tipe_misi');
            $table->integer('timer')->default(60);
            $table->timestamps();
        });

        Schema::create('mission_options', function (Blueprint $table) {
            $table->id();
            $table->foreignId('mission_id')->constrained('missions')->cascadeOnDelete();
            $table->string('nama_opsi');
            $table->string('tipe_opsi');
            $table->boolean('is_correct')->default(false);
            $table->integer('urutan_benar')->nullable();
            $table->timestamps();
        });

        Schema::create('answers', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('mission_id')->constrained('missions')->cascadeOnDelete();
            $table->json('jawaban');
            $table->boolean('is_correct')->default(false);
            $table->integer('waktu_pengerjaan')->default(0);
            $table->timestamps();
        });

        Schema::create('scores', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('mission_id')->constrained('missions')->cascadeOnDelete();
            $table->integer('score')->default(0);
            $table->integer('bonus_waktu')->default(0);
            $table->integer('penalti')->default(0);
            $table->integer('total_score')->default(0);
            $table->string('status')->default('BELUM LULUS');
            $table->timestamps();
        });

        Schema::create('badges', function (Blueprint $table) {
            $table->id();
            $table->string('nama_badge');
            $table->text('deskripsi');
            $table->integer('minimum_score');
            $table->string('icon')->nullable();
            $table->timestamps();
        });

        Schema::create('user_badges', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('badge_id')->constrained('badges')->cascadeOnDelete();
            $table->timestamps();
            $table->unique(['user_id', 'badge_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('user_badges');
        Schema::dropIfExists('badges');
        Schema::dropIfExists('scores');
        Schema::dropIfExists('answers');
        Schema::dropIfExists('mission_options');
        Schema::dropIfExists('missions');
        Schema::dropIfExists('levels');
    }
};
