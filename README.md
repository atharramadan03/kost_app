# KostApp — Aplikasi Manajemen Rumah Kost

**KostApp** adalah aplikasi mobile pengelolaan rumah kost berbasis **Flutter** dan **REST API** yang dirancang untuk membantu pemilik atau pengelola kost (Admin) mengelola operasional harian secara terpusat dalam satu aplikasi.

Aplikasi ini menyatukan tiga modul utama — **Data Kamar**, **Data Penghuni**, dan **Data Tagihan Sewa** — lengkap dengan sinkronisasi otomatis antarmodul, perhitungan biaya sewa multi-penghuni, pelacakan jatuh tempo dengan masa toleransi 5 hari, serta pengingat pembayaran via WhatsApp.

---

## Fitur Utama

### 1. Autentikasi & Dashboard Beranda
- **Login Admin** dengan penyimpanan sesi lokal melalui `SharedPreferences` (username: `admin`, password bawaan: `admin`).
- **Lupa Password** untuk memperbarui kata sandi admin secara lokal tanpa perlu memasukkan sandi lama (sandi baru tetap tersimpan saat logout).
- **Dashboard Beranda** menampilkan ringkasan total **Kamar**, **Penghuni**, dan **Tagihan**, pintasan modul pengelolaan, dukungan *pull-to-refresh*, serta navigasi ganda melalui **Sidebar Drawer** dan **Bottom Navigation Bar**.

### 2. Data Kamar (`/kamar`)
- Operasi CRUD penuh (Tambah, Lihat Daftar & Detail, Ubah, Hapus dengan dialog konfirmasi).
- Pencarian berdasarkan nomor atau tipe kamar serta filter status (**Semua**, **Tersedia**, **Terisi**).
- Pilihan tipe kamar (`Standar`, `Tipe A`, `Tipe B`, `Deluxe`), kapasitas maksimal (`1–4 Orang`), pratinjau format Rupiah otomatis, daftar fasilitas kamar, dan informasi penghuni yang sedang menempati kamar.

### 3. Data Penghuni (`/penghuni`)
- Operasi CRUD penuh dengan pencarian berdasarkan nama, nomor kamar, asal kota, atau NIK.
- Pilihan kamar otomatis **hanya menampilkan kamar berstatus `Tersedia`** untuk mencegah pemesanan ganda.
- **Perhitungan sewa otomatis** untuk kapasitas lebih dari 1 orang (tambahan **Rp 200.000/bulan** per penghuni tambahan).
- **Sinkronisasi otomatis antarmodul:**
  - Saat penghuni baru disimpan → status kamar terkait otomatis berubah menjadi **`Terisi`** dan **tagihan perdana** otomatis diterbitkan.
  - Saat penghuni dihapus → status kamar terkait otomatis dikembalikan menjadi **`Tersedia`**.

### 4. Data Tagihan Sewa (`/tagihan`)
- Tagihan terbit otomatis saat pendaftaran penghuni, serta mendeteksi otomatis penghuni aktif yang belum memiliki catatan tagihan di server.
- Pencarian dan filter status (**Semua**, **Lunas**, **Menunggu**, **Lewat Tempo**).
- **Masa toleransi 5 hari inklusif** sejak tanggal jatuh tempo (`jatuh tempo + 4 hari`), dengan perhitungan status dinamis bulan berjalan.
- Tombol cepat **Tandai Sudah Lunas / Batalkan Status Lunas** di halaman detail, serta fitur Ubah dan Hapus tagihan.
- **Pengingat WhatsApp:** tombol **Tagih WA** dan **Kirim Pengingat Tagihan via WhatsApp** menampilkan pratinjau pesan penagihan lengkap yang dapat langsung disalin ke *clipboard*.

---

## Tech Stack

| Kategori | Teknologi / Pustaka | Keterangan |
| :--- | :--- | :--- |
| **Framework** | Flutter (`3.47.5`, channel stable) | Pengembangan antarmuka lintas platform (Android & Web responsif) |
| **Bahasa** | Dart (`^3.13.4`) | Bahasa pemrograman utama aplikasi |
| **UI System** | Material Design 3 | Komponen antarmuka bawaan Flutter bertema *Deep Emerald Teal* |
| **HTTP Client** | `dio` (`^5.11.1`) | Komunikasi REST API (`GET`, `POST`, `PUT`, `DELETE`) dengan *timeout* 5 detik & penanganan `DioException` |
| **Penyimpanan Lokal** | `shared_preferences` (`^2.5.6`) | Penyimpanan token sesi login, `userID`, `username`, dan sandi admin lokal |
| **Ikon** | `cupertino_icons` (`^1.0.8`) | Paket ikon standar Flutter |
| **State Management** | Bawaan Flutter (`StatefulWidget`, `setState`, `StreamBuilder`) | Tanpa pustaka *state management* eksternal |
| **Backend / API** | MockAPI.io (REST API JSON) | Dua Base URL: API 1 (`/kamar`, `/penghuni`) dan API 2 (`/tagihan`) |

---

## Struktur Proyek (`lib/`)

```text
lib/
├── main.dart                     # Titik masuk aplikasi, pengecekan token, & tema Material 3
├── helpers/
│   ├── api_client.dart           # Konfigurasi Dio, 2 Base URL MockAPI, & timeout 5 detik
│   ├── format_helper.dart        # Pemformatan angka dan mata uang Rupiah
│   └── user_info.dart            # Pengelolaan sesi & kata sandi via SharedPreferences
├── model/
│   ├── kamar.dart                # Model data Kamar (fromJson / toJson)
│   ├── penghuni.dart             # Model data Penghuni (termasuk tanggal_masuk)
│   └── tagihan.dart              # Model data Tagihan & logika jatuh tempo / toleransi 5 hari
├── service/
│   ├── login_service.dart        # Verifikasi login admin
│   ├── kamar_service.dart        # Operasi CRUD endpoint /kamar (API 1)
│   ├── penghuni_service.dart     # Operasi CRUD endpoint /penghuni (API 1)
│   └── tagihan_service.dart      # Operasi CRUD endpoint /tagihan (API 2)
├── ui/
│   ├── beranda.dart              # Dashboard ringkasan & pintasan modul
│   ├── login.dart                # Halaman Login Admin
│   ├── lupa_password.dart        # Halaman ubah kata sandi admin
│   ├── kamar/                    # Halaman daftar, kartu, detail, form tambah, & ubah kamar
│   ├── penghuni/                 # Halaman daftar, kartu, detail, form tambah, & ubah penghuni
│   └── tagihan/                  # Halaman daftar, kartu, detail, form tambah, & ubah tagihan
└── widget/
    ├── app_bottom_nav.dart       # Bottom Navigation Bar (4 tab)
    └── sidebar.dart              # Sidebar Drawer navigasi & Logout
```

---

## Cara Menjalankan Aplikasi

1. **Clone repositori:**
   ```bash
   git clone https://github.com/atharramadan03/kost_app.git
   cd kost_app
   ```
2. **Pasang dependensi:**
   ```bash
   flutter pub get
   ```
3. **Jalankan aplikasi:**
   ```bash
   # Menjalankan pada peramban Chrome (Web)
   flutter run -d chrome

   # Atau menjalankan pada emulator / perangkat Android yang terhubung
   flutter run
   ```
4. **Masuk sebagai Admin:**
   - **Username:** `admin`
   - **Password bawaan:** `admin`

---

## Pengujian

```bash
flutter analyze
flutter test
```
