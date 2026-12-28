# Ayam Geprek Ambon — Sistem Pemesanan & Manajemen Toko (Flutter)

Project ini adalah **satu aplikasi Flutter** terintegrasi yang terhubung ke satu database **Supabase** secara *real-time* untuk **Pelanggan** dan **Admin Toko**:

1. **Mode Pelanggan (Beranda Utama)** — langsung terbuka setelah Splash Screen. Pelanggan dapat melihat daftar menu *real-time*, memilih level pedas, jenis sambal, dan *topping*, lalu memesan **Dine-In** (pilih Meja 1, 2, atau 3), **Take Away**, dan **Delivery** (khusus area sekitar toko, wajib masuk/daftar akun). Tersedia juga pelacakan status pesanan secara *real-time* melalui kode pesanan.
2. **Mode Admin Toko** — dapat diakses melalui tombol ikon Admin di pojok kanan atas Beranda Pelanggan. Digunakan oleh pemilik toko/kasir untuk login admin, menambah/mengedit menu beserta foto, mengatur stok & status aktif/habis, memantau pesanan masuk secara *real-time*, memverifikasi bukti transfer DANA, dan memperbarui status pesanan.

---

## Prasyarat

Pastikan perangkat Anda sudah terpasang:
- **Flutter SDK**
- **Git**

---

## Cara Menjalankan Project

### 1. Setup Database (Jika Ingin Pakai Supabase Sendiri)
Jika belum memakai project Supabase yang sudah ada di repo ini, ikuti panduan di [supabase/README_SUPABASE.md](supabase/README_SUPABASE.md) untuk menjalankan [supabase/schema.sql](supabase/schema.sql) dan membuat akun Admin.

Untuk konfigurasi koneksi atau mode mock data lokal, cek `lib/config/supabase_config.dart`.

---

### 2. Menjalankan Aplikasi Flutter (Pelanggan & Admin)
Buka terminal di folder root project (`geprekambon`):

```bash
# Ambil dependency Flutter
flutter pub get

# Jalankan di browser Chrome (paling cepat untuk testing)
flutter run -d chrome

# Atau jalankan di HP Android / Emulator yang terhubung
flutter run
```

> **Login Admin:** Ketuk ikon Admin di pojok kanan atas Beranda Pelanggan, lalu masukkan email & password akun yang memiliki `role = 'admin'` di tabel `profiles` Supabase.

---

## Skenario Uji Coba Lengkap (End-to-End)

1. **Pesan Dine-In / Take Away (Pelanggan):**
   - Buka aplikasi → langsung pilih menu tanpa login, atur level pedas, sambal, dan topping.
   - Buka keranjang → Lanjut ke Pembayaran → pilih **Dine-In (Meja 1, 2, atau 3)** atau **Take Away** → pilih **Bayar di Kasir** atau **Transfer DANA**.
2. **Pesan Delivery (Pelanggan):**
   - Pilih mode **Delivery** → daftar/masuk akun pelanggan → pilih area pengantaran sekitar toko → isi alamat & patokan → pilih pembayaran **COD** atau **Transfer DANA** (+ upload bukti transfer).
3. **Kelola Menu & Pantau Realtime (Admin):**
   - Ketuk ikon Admin di Beranda Pelanggan → login sebagai Admin → kelola tab **Menu & Stok** atau pantau pesanan masuk di **Dashboard Admin**.
   - Ketika Admin mengubah status (`Menunggu` → `Dimasak` → `Siap Diambil` / `Diantar` → `Selesai`), status di layar **Lacak Pesanan** Pelanggan akan ikut berubah otomatis.

---

## Struktur Folder Utama

```text
geprekambon/
├── lib/
│   ├── config/             # Konfigurasi Supabase & konstanta toko (StoreConfig)
│   ├── models/             # Model Menu, Pesanan, Detail, Keranjang, Area Delivery, User
│   ├── screens/
│   │   ├── pelanggan/      # Beranda Pelanggan & widgets (Menu, Keranjang, Checkout, Auth, Tracking)
│   │   ├── admin/          # Dashboard Admin, Kelola Menu, & AdminMainScreen
│   │   ├── login_screen.dart
│   │   └── splash_screen.dart
│   ├── services/           # SupabaseService (Auth, Menu, Storage, Order, Realtime)
│   └── utils/ & widgets/   # Warna, tema, formatter, animasi rute, logo
└── supabase/               # Skema SQL & panduan setup Supabase
```
