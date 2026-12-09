<?php

namespace Tests\Feature;

use App\Enums\Peran;
use App\Models\PerangkatDaerah;
use App\Models\Permintaan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ApiContractTest extends TestCase
{
    use RefreshDatabase;

    private User $admin;
    private User $dev1;
    private User $dev2;
    private User $operatorA;
    private User $operatorB;
    private PerangkatDaerah $opdA;
    private PerangkatDaerah $opdB;

    protected function setUp(): void
    {
        parent::setUp();

        $this->opdA = PerangkatDaerah::factory()->create(['nama' => 'Dinas A', 'kode' => 'A']);
        $this->opdB = PerangkatDaerah::factory()->create(['nama' => 'Dinas B', 'kode' => 'B']);

        $this->admin = User::factory()->admin()->create([
            'username' => 'admin', 'email' => 'admin@test.local', 'password' => 'Admin#2026',
        ]);
        $this->dev1 = User::factory()->developer()->create([
            'username' => 'dev1', 'email' => 'dev1@test.local', 'password' => 'Dev#2026',
        ]);
        $this->dev2 = User::factory()->developer()->create([
            'username' => 'dev2', 'email' => 'dev2@test.local', 'password' => 'Dev#2026',
        ]);
        $this->operatorA = User::factory()->create([
            'username' => 'op.a', 'email' => 'op.a@test.local', 'password' => 'Operator#2026',
            'peran' => Peran::Operator, 'perangkat_daerah_id' => $this->opdA->id,
        ]);
        $this->operatorB = User::factory()->create([
            'username' => 'op.b', 'email' => 'op.b@test.local', 'password' => 'Operator#2026',
            'peran' => Peran::Operator, 'perangkat_daerah_id' => $this->opdB->id,
        ]);
    }

    private function token(string $username, string $password): string
    {
        return $this->postJson('/api/login', [
            'username' => $username,
            'password' => $password,
        ])->json('data.token');
    }

    private function permintaan(User $pemohon, ?User $developer = null, array $overrides = []): Permintaan
    {
        return Permintaan::factory()->create(array_merge([
            'perangkat_daerah_id' => $pemohon->perangkat_daerah_id,
            'pemohon_id' => $pemohon->id,
            'developer_id' => $developer?->id,
        ], $overrides));
    }

    public function test_login_mengembalikan_token_dan_profil_tanpa_password(): void
    {
        $respons = $this->postJson('/api/login', [
            'username' => 'admin',
            'password' => 'Admin#2026',
        ]);

        $respons->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonStructure(['data' => ['token', 'token_type', 'user' => ['id', 'nama', 'peran']]]);

        $this->assertNotEmpty($respons->json('data.token'));
        $this->assertArrayNotHasKey('password', $respons->json('data.user'));
        $this->assertArrayNotHasKey('remember_token', $respons->json('data.user'));
    }

    public function test_login_bisa_memakai_email(): void
    {
        $this->postJson('/api/login', [
            'email' => 'admin@test.local',
            'password' => 'Admin#2026',
        ])->assertOk()->assertJsonPath('success', true);
    }

    public function test_login_salah_401_dan_field_kosong_422(): void
    {
        $this->postJson('/api/login', [
            'username' => 'admin',
            'password' => 'salah',
        ])->assertStatus(401)->assertJsonPath('success', false);

        $this->postJson('/api/login', [])
            ->assertStatus(422)
            ->assertJsonPath('success', false)
            ->assertJsonStructure(['errors']);
    }

    public function test_endpoint_terlindungi_tanpa_token_401(): void
    {
        $this->getJson('/api/me')->assertStatus(401)->assertJsonPath('success', false);
        $this->getJson('/api/permintaan')->assertStatus(401);
    }

    public function test_me_mengembalikan_profil(): void
    {
        $token = $this->token('admin', 'Admin#2026');

        $this->withToken($token)->getJson('/api/me')
            ->assertOk()
            ->assertJsonPath('data.username', 'admin')
            ->assertJsonPath('data.peran', 'admin');
    }

    public function test_daftar_permintaan_mengikuti_rbac(): void
    {
        $this->permintaan($this->operatorA, $this->dev1);
        $this->permintaan($this->operatorA, $this->dev2);
        $this->permintaan($this->operatorB, $this->dev1);

        $admin = $this->token('admin', 'Admin#2026');
        $this->app['auth']->forgetGuards();
        $this->withToken($admin)->getJson('/api/permintaan')
            ->assertOk()
            ->assertJsonPath('meta.total', 3);

        $operatorA = $this->token('op.a', 'Operator#2026');
        $this->app['auth']->forgetGuards();
        $this->withToken($operatorA)->getJson('/api/permintaan')
            ->assertOk()
            ->assertJsonPath('meta.total', 2);

        $dev2 = $this->token('dev2', 'Dev#2026');
        $this->app['auth']->forgetGuards();
        $this->withToken($dev2)->getJson('/api/permintaan')
            ->assertOk()
            ->assertJsonPath('meta.total', 1);
    }

    public function test_filter_status_paginasi_dan_validasi(): void
    {
        $this->permintaan($this->operatorA, null, ['status' => 'diajukan']);
        $this->permintaan($this->operatorA, $this->dev1, ['status' => 'dikerjakan']);
        $this->permintaan($this->operatorA, $this->dev1, ['status' => 'dikerjakan']);

        $token = $this->token('admin', 'Admin#2026');

        $this->withToken($token)->getJson('/api/permintaan?status=dikerjakan&per_page=1&page=2')
            ->assertOk()
            ->assertJsonPath('meta.page', 2)
            ->assertJsonPath('meta.per_page', 1)
            ->assertJsonPath('meta.total', 2)
            ->assertJsonCount(1, 'data');

        $this->withToken($token)->getJson('/api/permintaan?status=ngawur')
            ->assertStatus(422)
            ->assertJsonPath('success', false);
    }

    public function test_format_updated_at_iso_8601_wib(): void
    {
        $this->permintaan($this->operatorA);
        $token = $this->token('admin', 'Admin#2026');

        $updated = $this->withToken($token)->getJson('/api/permintaan')
            ->json('data.0.updated_at');

        $this->assertMatchesRegularExpression('/\+07:00$/', $updated);
    }

    public function test_detail_403_lintas_opd_dan_404_tidak_ada(): void
    {
        $milikB = $this->permintaan($this->operatorB, null, ['status' => 'diajukan']);
        $operatorA = $this->token('op.a', 'Operator#2026');

        $this->withToken($operatorA)->getJson('/api/permintaan/'.$milikB->id)
            ->assertStatus(403)
            ->assertJsonPath('success', false);

        $this->withToken($operatorA)->getJson('/api/permintaan/999999')
            ->assertStatus(404)
            ->assertJsonPath('success', false);
    }

    public function test_detail_mengandung_riwayat_status(): void
    {
        $permintaan = $this->permintaan($this->operatorA, null, ['status' => 'dikerjakan']);
        \App\Models\RiwayatStatus::create([
            'permintaan_id' => $permintaan->id,
            'status_dari' => null,
            'status_ke' => 'diajukan',
            'user_id' => $this->operatorA->id,
            'catatan' => 'Diajukan.',
            'waktu' => now(),
        ]);

        $token = $this->token('op.a', 'Operator#2026');

        $this->withToken($token)->getJson('/api/permintaan/'.$permintaan->id)
            ->assertOk()
            ->assertJsonPath('data.nomor', $permintaan->nomor)
            ->assertJsonStructure(['data' => ['riwayat_status', 'progres_pekerjaan', 'lampiran']]);
    }

    public function test_logout_mencabut_token(): void
    {
        $token = $this->token('admin', 'Admin#2026');

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/logout')
            ->assertOk()
            ->assertJsonPath('success', true);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/me')->assertStatus(401);
    }

    public function test_pesan_validasi_api_memakai_bahasa_indonesia(): void
    {
        $respons = $this->postJson('/api/login', []);

        $respons->assertStatus(422)->assertJsonPath('success', false);

        $this->assertStringContainsString(
            'wajib',
            strtolower((string) $respons->json('errors.password.0')),
        );
    }

    public function test_pesan_403_api_memakai_bahasa_indonesia(): void
    {
        $milikB = $this->permintaan($this->operatorB, null, ['status' => 'diajukan']);
        $operatorA = $this->token('op.a', 'Operator#2026');

        $respons = $this->withToken($operatorA)
            ->getJson('/api/permintaan/'.$milikB->id)
            ->assertStatus(403);

        $this->assertStringContainsString(
            'tidak berhak',
            strtolower((string) $respons->json('message')),
        );
    }

    public function test_header_keamanan_dasar_tersedia(): void
    {
        $this->get('/login')
            ->assertHeader('X-Frame-Options', 'DENY')
            ->assertHeader('X-Content-Type-Options', 'nosniff')
            ->assertHeader('Referrer-Policy', 'strict-origin-when-cross-origin');

        $this->getJson('/api/me')
            ->assertHeader('X-Content-Type-Options', 'nosniff')
            ->assertHeader('X-Frame-Options', 'DENY');
    }
}