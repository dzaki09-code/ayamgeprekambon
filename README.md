# Ayam Geprek Ambon — Sistem Pemesanan & Manajemen Toko

Project ini terdiri dari 2 aplikasi yang terhubung ke satu database **Supabase** secara *real-time*:
1. **Aplikasi Admin Toko (Flutter)** — berada di folder utama (`lib/`). Digunakan oleh pemilik toko/kasir untuk login admin, menambah/mengedit menu beserta foto, mengatur stok & status aktif/habis, memantau pesanan masuk secara *real-time*, memverifikasi bukti transfer DANA, dan memperbarui status pesanan.
2. **Web App Pelanggan (React.js + Vite + Tailwind CSS)** — berada di folder `web-pelanggan/`. Digunakan oleh pelanggan lewat browser (tanpa download aplikasi) untuk memesan **Dine-In** (pilih Meja 1, 2, atau 3), **Take Away**, dan **Delivery** (khusus area sekitar toko, wajib login).

---

## Prasyarat

Pastikan perangkat Anda sudah terpasang:
- **Flutter SDK** (untuk menjalankan aplikasi Admin)
- **Node.js & npm** (untuk menjalankan Web App Pelanggan)
- **Git**

---

## Cara Menjalankan Project (Untuk Anggota Tim)

### 1. Setup Database (Jika Ingin Pakai Supabase Sendiri)
Jika belum memakai project Supabase yang sudah ada di repo ini, ikuti panduan di [supabase/README_SUPABASE.md](supabase/README_SUPABASE.md) untuk menjalankan [supabase/schema.sql](supabase/schema.sql) dan membuat akun Admin.

Jika ingin memakai konfigurasi tim yang sudah ada:
- **Flutter Admin:** cek `lib/config/supabase_config.dart`.
- **Web Pelanggan:** pastikan file `web-pelanggan/.env` sudah ada (bisa salin dari `web-pelanggan/.env.example` lalu isi `VITE_SUPABASE_URL` dan `VITE_SUPABASE_PUBLISHABLE_KEY`).

---

### 2. Menjalankan Aplikasi Admin (Flutter)
Buka terminal di folder root project (`aplikasi_ayamgeprekambon`):

```bash
# Ambil dependency Flutter
flutter pub get

# Jalankan di browser Chrome (paling cepat untuk testing)
flutter run -d chrome

# Atau jalankan di HP Android / Emulator yang terhubung
flutter run
```

> **Login Admin:** Masukkan email & password akun yang memiliki `role = 'admin'` di tabel `profiles` Supabase.

---

### 3. Menjalankan Web App Pelanggan (React + Vite)
Buka terminal baru, lalu masuk ke folder `web-pelanggan`:

```bash
cd web-pelanggan

# Install package npm (cukup sekali saat pertama kali clone)
npm install

# Jalankan server development
npm run dev
```

Setelah berjalan, buka URL yang muncul di terminal (biasanya `http://localhost:5173`) melalui browser.

---

## Skenario Uji Coba Lengkap (End-to-End)

1. **Kelola Menu (Admin Flutter):**
   - Login sebagai Admin → buka tab **Menu & Stok** → tambah atau edit menu beserta foto dari Galeri/Kamera.
   - Cek di Web Pelanggan (`http://localhost:5173`), menu & foto baru akan langsung tampil.
2. **Pesan Dine-In / Take Away (Web Pelanggan):**
   - Pelanggan bisa langsung memilih menu tanpa login, lalu saat Checkout pilih **Dine-In (Meja 1, 2, atau 3)** atau **Take Away**.
   - Jika pelanggan sudah punya akun Delivery, cukup klik **Masuk** agar Nama & No. HP terisi otomatis tanpa mengisi formulir ulang.
3. **Pesan Delivery (Web Pelanggan):**
   - Klik mode **Delivery** → daftar/masuk akun → pilih area pengantaran sekitar toko → isi alamat & patokan → pilih pembayaran **COD** atau **Transfer DANA** (+ upload bukti transfer).
4. **Pantau Realtime (Admin ↔ Pelanggan):**
   - Pesanan baru langsung muncul di **Dashboard Admin Flutter**.
   - Ketika Admin mengubah status (`Menunggu` → `Dimasak` → `Siap Diambil` / `Diantar` → `Selesai`), status di layar Web Pelanggan akan ikut berubah otomatis.

---

## Struktur Folder Utama

```text
aplikasi_ayamgeprekambon/
├── lib/                    # Kode Aplikasi Admin (Flutter)
│   ├── config/             # Konfigurasi Supabase
│   ├── models/             # Model Menu, Pesanan, Detail, User
│   ├── screens/            # Splash, Login Admin, dan halaman Admin
│   ├── services/           # SupabaseService (Auth, Menu, Storage, Realtime)
│   └── utils/ & widgets/   # Warna, tema, formatter, logo
├── supabase/               # Skema SQL & panduan setup Supabase
└── web-pelanggan/          # Kode Web App Pelanggan (React + Vite + Tailwind)
    ├── src/components/     # Modal menu, keranjang, checkout, auth, tracking status
    └── src/constants/      # Pengaturan toko (nomor DANA, meja, level pedas, dll.)
```
