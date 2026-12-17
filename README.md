# BimbinganSync

Aplikasi mobile multiuser berbasis **Flutter** dan **Supabase** untuk **pelacakan antrean bimbingan *real-time*** serta ***checklist* revisi terstruktur menuju Siap ACC**.

Proyek ini dikembangkan untuk **Final Project — Innovation Showcase (PAB107)**, D4 Teknologi Rekayasa Perangkat Lunak, Polman Babel (**KEL 4 — Tessar & Fadhil**).

## Masalah yang Diselesaikan
Catatan revisi bimbingan tugas akhir/proyek sering tercecer di chat grup atau kertas, sementara mahasiswa kerap tidak tahu kapan giliran bimbingannya dipanggil. **BimbinganSync** merapikan proses tersebut dalam satu aplikasi terhubung antara mahasiswa dan dosen pembimbing.

## Pembagian Peran & Hak Akses
| Peran (`role`) | Wewenang Utama | Batasan Akses |
| :--- | :--- | :--- |
| **Mahasiswa** (`mahasiswa`) | Melihat sesi & kuota bimbingan, booking slot (otomatis dapat nomor antrean), memantau giliran *real-time*, serta menandai poin revisi yang sudah diperbaiki beserta catatan. | Tidak bisa membuka sesi, memanggil antrean, menambah revisi, atau memverifikasi/ACC revisinya sendiri. |
| **Dosen Pembimbing** (`dosen`) | Membuka sesi & kuota bimbingan, memanggil antrean berikutnya, menambahkan poin revisi terstruktur, memverifikasi perbaikan mahasiswa, dan memberikan **ACC Final**. | Tombol **ACC Final** tetap terkunci sebelum 100% poin revisi terverifikasi. |

## Fitur Unggulan
- **Booking slot & antrean *real-time*** — Nomor antrean otomatis diberikan via fungsi database (`book_guidance_slot`) yang mencegah kuota berlebih dan booking ganda; status giliran (`menunggu` → `dipanggil` → `sedang` → `selesai`) langsung tersinkronisasi antar perangkat.
- **Pelacakan revisi berbasis *checklist* persentase** — Setiap mahasiswa memiliki *progress bar* otomatis (jumlah poin terverifikasi dibanding total poin) agar tidak ada arahan dosen yang terlewat.
- **Kunci "Siap ACC" otomatis** — Tombol **ACC Final** pada sisi dosen baru aktif ketika seluruh poin revisi mencapai **100% terverifikasi**.
- **Pembatasan akses di level database** — Ditegakkan menggunakan **Row Level Security (RLS)** Supabase sehingga keamanan data tetap terjaga di sisi server.

## Alur Penggunaan
1. **Dosen membuka sesi** — Menentukan judul, tanggal, jam mulai–selesai, ruangan, dan kuota maksimal mahasiswa.
2. **Mahasiswa booking slot** — Memilih sesi yang tersedia, mengisi bab/topik bahasan dan tautan dokumen progres, lalu menerima nomor antrean.
3. **Antrean berjalan *real-time*** — Dosen menekan **Panggil** / **Mulai** / **Selesai**, dan status giliran langsung berubah di HP mahasiswa.
4. **Checklist revisi & verifikasi** — Dosen menambahkan poin revisi; mahasiswa menandai selesai beserta catatan perbaikan; dosen memverifikasi hingga **100% (Siap ACC)**.

## Daftar Halaman UI (7 Layar Inti)
1. Login & Register
2. Jadwal & Kuota Sesi Bimbingan
3. Form Buka Sesi Baru (khusus Dosen)
4. Form Booking Slot (khusus Mahasiswa)
5. Antrean Live (*real-time*)
6. Checklist Revisi & Progres ACC
7. Profil & Logout

## Tech Stack
- **Frontend:** Flutter (Dart, Material 3)
- **Backend:** Supabase (Auth, PostgreSQL, Realtime, Row Level Security)
- **Package Utama:** `supabase_flutter`, `intl`

## Cara Menjalankan
1. Clone repository ini:
   ```bash
   git clone [https://github.com/ThuathaDe/ruangpinjam.git](https://github.com/ThuathaDe/ruangpinjam.git)
   cd ruangpinjam
   ```
2. Buat project gratis di [Supabase](https://supabase.com), lalu jalankan seluruh isi file `supabase/schema.sql` di **SQL Editor**.
3. Pada dashboard Supabase (**Authentication → Sign In / Providers → Email**), matikan opsi **Confirm email** agar akun demo bisa langsung login tanpa verifikasi email.
4. Isi `supabaseUrl` dan `supabaseAnonKey` di `lib/main.dart` menggunakan **Project URL** dan **Publishable / Anon Key** Anda (`Supabase.initialize` memakai parameter `publishableKey`).
5. Pastikan izin internet sudah ada di `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
6. Unduh dependency dan jalankan aplikasi:
   ```bash
   flutter pub get
   flutter run
   ```

> **Catatan Akun Demo Dosen:** Semua akun baru otomatis ber-role `mahasiswa`. Untuk membuat akun **Dosen Pembimbing**, daftar lewat aplikasi (atau lewat **Authentication → Users → Add user** dengan *Auto Confirm User*), lalu ubah kolom `role` pada tabel `public.profiles` menjadi `dosen`.

## Skenario Uji Demo (2 Perangkat Android)
- **Sinkronisasi *real-time*:** HP 1 (`mahasiswa`) booking slot → langsung tampil di antrean HP 2 (`dosen`) → tekan **Panggil** → status di HP 1 langsung berubah.
- **Pembatasan akses:** Pastikan akun `mahasiswa` tidak memiliki tombol buka sesi, panggil antrean, maupun verifikasi revisi sendiri.
- **Kondisi gagal:** Coba booking sesi yang kuotanya penuh atau booking 2 kali di sesi yang sama → sistem menolak otomatis.
