# ERD — S3PAPD

```mermaid
erDiagram
    PERANGKAT_DAERAH ||--o{ USERS : memiliki
    PERANGKAT_DAERAH ||--o{ PERMINTAAN : mengajukan
    USERS ||--o{ PERMINTAAN : "pemohon / developer"
    PERMINTAAN ||--o{ RIWAYAT_STATUS : mencatat
    PERMINTAAN ||--o{ LAMPIRAN : memiliki
    PERMINTAAN ||--o{ PROGRES_PEKERJAAN : memiliki
    USERS ||--o{ RIWAYAT_STATUS : melakukan
    USERS ||--o{ PROGRES_PEKERJAAN : menulis

    PERANGKAT_DAERAH {
        bigint id PK
        string nama
        string kode UK
        enum jenis "dinas|badan|kecamatan"
    }

    USERS {
        bigint id PK
        string nama
        string username UK
        string email UK
        string password
        enum peran "admin|developer|operator"
        bigint perangkat_daerah_id FK
    }

    PERMINTAAN {
        bigint id PK
        string nomor UK
        string judul
        enum jenis "aplikasi_baru|pengembangan_fitur|perbaikan_bug"
        text deskripsi
        date target_tanggal
        enum prioritas "rendah|sedang|tinggi (nullable)"
        enum status "diajukan|diverifikasi|ditolak|disetujui|dikerjakan|selesai"
        bigint perangkat_daerah_id FK
        bigint pemohon_id FK
        bigint developer_id FK "nullable"
        timestamp deleted_at "soft delete"
    }

    RIWAYAT_STATUS {
        bigint id PK
        bigint permintaan_id FK
        enum status_dari "nullable"
        enum status_ke
        bigint user_id FK
        text catatan "nullable"
        timestamp waktu
    }

    LAMPIRAN {
        bigint id PK
        bigint permintaan_id FK
        string nama_file
        string path "private disk"
        int ukuran
        string tipe
    }

    PROGRES_PEKERJAAN {
        bigint id PK
        bigint permintaan_id FK
        bigint user_id FK
        text catatan
        tinyint persentase "nullable 0-100"
        timestamp created_at
    }
```

## Catatan

- `riwayat_status` immutable: tidak ada update/delete.
- `permintaan` memakai soft delete agar riwayat tetap terjaga saat operator menghapus permintaan berstatus `diajukan`.
- Index: `permintaan(status)`, `(perangkat_daerah_id,status)`, `(developer_id,status)`, `(status,prioritas)`, `nomor` unique; `riwayat_status(permintaan_id,waktu)`.
- Foreign key `users`/`perangkat_daerah` memakai `RESTRICT` agar master data yang masih dipakai tidak terhapus.