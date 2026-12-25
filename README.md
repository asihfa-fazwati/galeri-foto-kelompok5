# Galeri Foto — Proyek Kelompok 05 PBO (P13–P15)

Aplikasi **Galeri Foto** berbasis Flutter yang dikembangkan secara kolaboratif menggunakan Git & GitHub untuk mata kuliah **Pemrograman Berorientasi Objek (DTI3019)**, Program Studi D4 Teknik Informatika Semester 3.

- **Kelas / Kelompok:** 3B / Kelompok 05
- **Dosen Pengampu:** M. Nishom, S.Kom., M.Kom.
- **Tahun Akademik:** 2026/2027
- **Repository:** https://github.com/asihfa-fazwati/galeri-foto-kelompok5

---

## Anggota Kelompok & Peran

| No | NIM | Nama | Peran | Tanggung Jawab Utama |
| :-: | :--- | :--- | :--- | :--- |
| 1 | 25090023 | Asihfa Fazwati | Mahasiswa A — Repo & Integrasi | Setup repo & GitHub, struktur proyek, integrasi service, halaman detail, dan `abstract class PhotoService` |
| 2 | 25090049 | Fadlan Sandi Albasith | Mahasiswa B — Data & Halaman Galeri | Setup Supabase (tabel, RLS, Realtime, bucket), halaman galeri (grid, cari, hapus), dan `SqlitePhotoService` |
| 3 | 25090063 | Mohamad Surya Darma Kusuma | Mahasiswa C — Form & Dokumentasi | Dokumentasi `README.md`, integrasi `photo_service.dart`, form tambah/edit foto, penyimpanan file lokal & mode aplikasi |

---

## Fitur Utama

- **Lihat & Cari:** Menampilkan daftar foto secara realtime, pencarian berdasarkan judul, dan halaman detail foto.
- **Tambah & Ubah:** Memilih foto dari galeri atau kamera, serta mengedit judul, deskripsi, atau mengganti foto.
- **Hapus:** Menghapus baris data di database sekaligus file gambarnya di storage.
- **Online & Lokal:** Menggunakan Supabase (Minggu 2) dan dukungan penyimpanan lokal SQLite (Minggu 3).

---

## Cara Setup Supabase

1. Masuk ke [Supabase](https://supabase.com/) dan buat proyek baru (atau gunakan proyek Supabase tim yang disiapkan Mahasiswa B).
2. Buka menu **SQL Editor** di dashboard Supabase.
3. Salin seluruh isi berkas `supabase/setup.sql` dari repositori ini, lalu jalankan (*Run*) untuk membuat:
   - Tabel `photos`
   - Kebijakan *Row Level Security* (RLS)
   - Fitur *Realtime* pada tabel `photos`
   - Storage bucket `photos` (public) beserta kebijakan aksesnya
4. Buka menu **Project Settings → API**, lalu salin **Project URL** dan **anon/public key**.

> **Catatan Keamanan:** Jangan pernah membagikan atau meng-commit `service_role` key ke repositori.

---

## Cara Menjalankan Proyek dengan env.json

1. Clone repository dan masuk ke folder proyek:
   ~~~bash
   git clone https://github.com/asihfa-fazwati/galeri-foto-kelompok5.git
   cd galeri-foto-kelompok5
   ~~~

2. Salin file `env.example.json` menjadi `env.json`:
   ~~~bash
   cp env.example.json env.json
   ~~~
   *(Di Windows PowerShell juga bisa menjalankan `Copy-Item env.example.json env.json`.)*

3. Buka `env.json` dan isi dengan kredensial Supabase milik kelompok:
   ~~~json
   {
     "SUPABASE_URL": "https://project-ref-kamu.supabase.co",
     "SUPABASE_ANON_KEY": "anon-public-key-kamu"
   }
   ~~~
   > **Catatan:** File `env.json` sudah terdaftar di `.gitignore` agar kredensial tidak ikut ter-push ke GitHub.

4. Unduh dependensi Flutter:
   ~~~bash
   flutter pub get
   ~~~

5. Jalankan aplikasi dengan memuat konfigurasi dari `env.json`:
   ~~~bash
   flutter run --dart-define-from-file=env.json
   ~~~