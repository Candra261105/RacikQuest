<?php

namespace Tests\Feature;

use App\Models\Misi;
use App\Models\OpsiMisi;
use App\Models\Tingkat;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ApiSecurityTest extends TestCase
{
    use RefreshDatabase;

    private function siswa(): User
    {
        return User::factory()->create(['role' => 'siswa']);
    }

    private function misi(): Misi
    {
        $level = Tingkat::create([
            'nama_level' => 'Laboratorium uji', 'deskripsi' => 'Data fiktif',
            'tingkat_kesulitan' => 'Mudah',
        ]);
        $misi = Misi::create([
            'level_id' => $level->id, 'nama_misi' => 'Alat simulasi',
            'deskripsi' => 'Pilih alat dummy', 'tipe_misi' => 'alat', 'timer' => 60,
        ]);
        foreach ([true, false] as $benar) {
            OpsiMisi::create([
                'mission_id' => $misi->id, 'nama_opsi' => $benar ? 'Mortar' : 'Gelas',
                'tipe_opsi' => 'alat', 'is_correct' => $benar,
            ]);
        }

        return $misi;
    }

    public function test_private_routes_require_authentication(): void
    {
        $siswa = $this->siswa();
        foreach ([
            '/api/admin/dashboard', '/api/admin/students', '/api/admin/levels',
            '/api/admin/missions', '/api/admin/badges', '/api/admin/all-missions',
            "/api/student/dashboard/{$siswa->id}", "/api/history/{$siswa->id}",
            "/api/student/progress/{$siswa->id}", '/api/levels', '/api/leaderboard',
        ] as $path) {
            $this->getJson($path)->assertUnauthorized();
        }
        $this->postJson('/api/submit-answer', [])->assertUnauthorized();
    }

    public function test_student_cannot_use_admin_routes(): void
    {
        $this->actingAs($this->siswa());
        foreach (['students', 'missions', 'levels', 'badges', 'dashboard'] as $path) {
            $this->getJson("/api/admin/$path")->assertForbidden();
        }
        $this->postJson('/api/admin/levels', [
            'nama_level' => 'Ditolak', 'deskripsi' => 'Uji', 'tingkat_kesulitan' => 'Mudah',
        ])->assertForbidden();
        $this->assertDatabaseEmpty('levels');
    }

    public function test_admin_can_manage_levels(): void
    {
        $this->actingAs(User::factory()->create(['role' => 'admin']));
        $this->postJson('/api/admin/levels', [
            'nama_level' => 'Baru', 'deskripsi' => 'Dummy', 'tingkat_kesulitan' => 'Mudah',
        ])->assertCreated()->assertJsonPath('level.nama_level', 'Baru');
        $this->assertDatabaseHas('levels', ['nama_level' => 'Baru']);
    }

    public function test_student_can_only_read_own_records(): void
    {
        $pemilik = $this->siswa();
        $lain = $this->siswa();
        $this->actingAs($pemilik);
        foreach (['student/dashboard', 'student/progress', 'history'] as $path) {
            $this->getJson("/api/$path/{$pemilik->id}")->assertOk();
            $this->getJson("/api/$path/{$lain->id}")->assertNotFound()
                ->assertDontSee($lain->email);
        }
    }

    public function test_nipd_alone_is_not_a_password(): void
    {
        $this->siswa()->update(['nipd' => 'DUMMY001']);
        $this->postJson('/api/login-siswa', ['nipd' => 'DUMMY001'])
            ->assertUnprocessable()->assertJsonValidationErrors('password');
    }

    public function test_login_issues_token_and_logout_revokes_it(): void
    {
        $siswa = $this->siswa();
        $response = $this->postJson('/api/login', [
            'email' => $siswa->email, 'password' => 'password',
        ])->assertOk();
        $token = $response->json('token');
        $this->assertIsString($token);
        $this->assertDatabaseCount('personal_access_tokens', 1);
        $this->withToken($token)->postJson('/api/logout')->assertOk();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/levels')->assertUnauthorized();
        $this->assertDatabaseEmpty('personal_access_tokens');
    }

    public function test_login_is_rate_limited(): void
    {
        for ($i = 0; $i < 10; $i++) {
            $this->postJson('/api/login', [
                'email' => 'absent@example.test', 'password' => 'wrong-password',
            ])->assertUnauthorized();
        }
        $this->postJson('/api/login', [
            'email' => 'absent@example.test', 'password' => 'wrong-password',
        ])->assertTooManyRequests();
    }

    public function test_demo_seeding_is_not_an_http_operation(): void
    {
        $this->postJson('/api/seed-demo')->assertNotFound();
        $this->assertDatabaseEmpty('users');
    }

    public function test_student_mission_does_not_expose_answer_key(): void
    {
        $misi = $this->misi();
        $this->actingAs($this->siswa())->getJson("/api/mission/{$misi->id}")
            ->assertOk()->assertJsonCount(2, 'opsi')
            ->assertJsonMissingPaths(['opsi.0.is_correct', 'opsi.0.urutan_benar']);
    }

    public function test_submission_cannot_attribute_scores_to_another_student(): void
    {
        $misi = $this->misi();
        $lain = $this->siswa();
        $this->actingAs($this->siswa())->postJson('/api/submit-answer', [
            'user_id' => $lain->id, 'mission_id' => $misi->id,
            'jawaban' => [$misi->opsi()->where('is_correct', true)->first()->id],
            'waktu_pengerjaan' => 1,
        ])->assertForbidden();
        $this->assertDatabaseEmpty('scores');
        $this->assertDatabaseEmpty('answers');
    }

    public function test_attempt_is_single_use_and_score_is_based_on_server_time(): void
    {
        $misi = $this->misi();
        $this->actingAs($this->siswa());
        $attempt = $this->postJson("/api/mission/{$misi->id}/start")->assertCreated()->json('attempt_id');
        $this->travel(61)->seconds();
        $payload = [
            'mission_id' => $misi->id, 'attempt_id' => $attempt,
            'jawaban' => [$misi->opsi()->where('is_correct', true)->first()->id],
            'waktu_pengerjaan' => 0,
        ];
        $this->postJson('/api/submit-answer', $payload)->assertOk()->assertJsonPath('nilai.total_score', 0);
        $this->postJson('/api/submit-answer', $payload)->assertStatus(409);
        $this->assertDatabaseCount('scores', 1);
    }

    public function test_repeating_a_mission_does_not_inflate_total_score(): void
    {
        $misi = $this->misi();
        $siswa = $this->siswa();
        $this->actingAs($siswa);
        for ($i = 0; $i < 2; $i++) {
            $attempt = $this->postJson("/api/mission/{$misi->id}/start")->assertCreated()->json('attempt_id');
            $this->postJson('/api/submit-answer', [
                'mission_id' => $misi->id, 'attempt_id' => $attempt,
                'jawaban' => [$misi->opsi()->where('is_correct', true)->first()->id],
                'waktu_pengerjaan' => 0,
            ])->assertOk()->assertJsonPath('total_skor_siswa', 150);
        }
        $this->getJson("/api/student/dashboard/{$siswa->id}")->assertJsonPath('total_skor', 150);
        $this->getJson('/api/leaderboard')->assertJsonPath('0.total_skor', 150);
    }
}
