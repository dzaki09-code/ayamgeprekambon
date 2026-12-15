

## Langkah 1: Buat Project di Supabase
1. Buka [https://supabase.com](https://supabase.com) lalu login / buat akun.
2. Klik **New Project**, beri nama misalnya `ayam-geprek-ambon`, pilih region terdekat (misal `Singapore`), dan buat database password.

## Langkah 2: Jalankan SQL Schema
1. Di sidebar kiri Supabase, buka **SQL Editor**.
2. Klik **New Query**.
3. Copy seluruh isi file `supabase/schema.sql` dan paste ke SQL Editor, lalu klik **Run**.
4. Pastikan muncul pesan sukses (`Success. No rows returned`).

## Langkah 3: Buat Akun Admin Toko
1. Buka menu **Authentication** → **Users** → klik **Add user** → **Create new user**.
2. Masukkan email admin (misalnya `admin@ayamgeprekambon.com`) dan password. Centang *Auto Confirm User*.
3. Setelah user dibuat, jalankan query berikut di **SQL Editor** untuk mengubah role-nya menjadi `admin`:
   ```sql
   UPDATE public.profiles
   SET role = 'admin', nama = 'Admin Ayam Geprek Ambon'
   WHERE id = (
     SELECT id FROM auth.users WHERE email = 'admin@ayamgeprekambon.com'
   );
   ```

## Langkah 4: Atur Login Tanpa Konfirmasi Email (Agar Pelanggan Delivery Mudah Daftar)
1. Buka **Authentication** → **Providers** → **Email**.
2. Matikan opsi **Confirm email** (jika ingin pelanggan Delivery langsung bisa login setelah daftar tanpa buka email verifikasi).

## Langkah 5: Bagikan Credentials ke Tim (Orang 2, 3, 4, 5)
1. Buka **Project Settings** (ikon gerigi) → **API**.
2. Salin dan bagikan 2 nilai ini ke grup tim (JANGAN bagikan `service_role` key ke frontend!):
   - **Project URL** (`SUPABASE_URL`)
   - **anon public key** (`SUPABASE_ANON_KEY`)

---

## Ringkasan Kontrak Data untuk Tim Frontend (Orang 2–5)

### Tabel `menu`
- `id`, `nama_menu`, `kategori`, `deskripsi`, `harga`, `harga_coret`, `stok_porsi`, `tersedia` (boolean), `is_terlaris`, `rating`, `gambar_url`

### Tabel `area_delivery`
- `id`, `nama_area`, `ongkir`, `aktif`

### Tabel `pesanan`
- `tipe_pesanan`: `'Dine-In'` | `'Take Away'` | `'Delivery'`
- `nomor_meja`: `1` | `2` | `3` (khusus Dine-In, selain itu `null`)
- `user_id`: `uuid` (wajib diisi jika `Delivery`, isi `null` jika tamu `Dine-In`/`Take Away`)
- `metode_pembayaran`: `'Bayar di Kasir'` | `'COD'` | `'DANA'`
- `status_pembayaran`: `'Belum Lunas'` | `'Menunggu Verifikasi'` | `'Lunas'`
- `status`: `'Menunggu'` | `'Dimasak'` | `'Siap Diambil'` | `'Diantar'` | `'Selesai'` | `'Ditolak'`

### Storage Buckets
- `menu-images` (upload oleh Admin dari Flutter)
- `payment-proofs` (upload bukti transfer DANA oleh Pelanggan dari Web React)
