# Kost App — Panduan Pengembangan & Pengelolaan Form

Aplikasi Manajemen Kost berbasis Flutter yang terintegrasi dengan REST API (MockAPI) untuk pengelolaan **Data Kamar**, **Data Penghuni**, dan **Data Tagihan**.

Dokumen ini berisi panduan lengkap bagi pengembang / mahasiswa mengenai:
1. **Cara Membuat Input Form Dinamis** (Bisa Tambah `[+]` dan Hapus `[-]` field input secara realtime).
2. **Cara Menambahkan Field Input Baru** ke dalam Form yang sudah ada (Model $\to$ Form Tambah $\to$ Form Ubah $\to$ Detail).
3. **Cara Kerja Alur Hapus (Delete)** data dengan dialog konfirmasi dan sinkronisasi status.
4. **Arsitektur Standar CRUD** pada aplikasi ini.

---

## DAFTAR ISI
- [1. Panduan Input Dinamis (Bisa Tambah dan Hapus Field Input)](#1-panduan-input-dinamis-bisa-tambah-dan-hapus-field-input)
  - [Konsep Dasar List Controller](#konsep-dasar-list-controller)
  - [Kode Lengkap Dynamic Form](#kode-lengkap-dynamic-form)
  - [Cara Mengambil Data untuk Disimpan](#cara-mengambil-data-untuk-disimpan)
- [2. Panduan Menambahkan Field Input Baru ke Form yang Sudah Ada](#2-panduan-menambahkan-field-input-baru-ke-form-yang-sudah-ada)
  - [Langkah 1: Update Model](#langkah-1-update-model)
  - [Langkah 2: Tambahkan Controller di Form Tambah](#langkah-2-tambahkan-controller-di-form-tambah)
  - [Langkah 3: Render Widget Input di UI](#langkah-3-render-widget-input-di-ui)
  - [Langkah 4: Kirim Data saat Tombol Simpan Ditekan](#langkah-4-kirim-data-saat-tombol-simpan-ditekan)
  - [Langkah 5: Sinkronkan ke Form Ubah (Update Form)](#langkah-5-sinkronkan-ke-form-ubah-update-form)
  - [Langkah 6: Tampilkan di Halaman Detail](#langkah-6-tampilkan-di-halaman-detail)
- [3. Panduan Alur Hapus (Delete) dengan Konfirmasi Dialog](#3-panduan-alur-hapus-delete-dengan-konfirmasi-dialog)
- [4. Tips & Best Practices (Memory Leak & Validasi)](#4-tips--best-practices)

---

## 1. Panduan Input Dinamis (Bisa Tambah dan Hapus Field Input)

Input dinamis adalah fitur di mana pengguna bisa menambah baris input baru dengan menekan tombol **Tambah (+)** dan menghapus baris tertentu dengan menekan tombol **Hapus / Icon Sampah (-)**. Contohnya: memasukkan daftar nama penghuni tambahan, daftar fasilitas kamar, atau nomor kontak darurat.

### Konsep Dasar List Controller

Kunci dari form dinamis di Flutter adalah menyimpan `TextEditingController` di dalam sebuah `List`:

```dart
// Simpan semua controller baris input dalam List
List<TextEditingController> _inputControllers = [];
```

- **Menambah Input (+):** Tambahkan `TextEditingController()` baru ke dalam list lalu panggil `setState()`.
- **Menghapus Input (-):** Buang memori controller dengan `.dispose()`, hapus dari list dengan `.removeAt(index)`, lalu panggil `setState()`.

---

### Kode Lengkap Dynamic Form

Berikut contoh implementasi lengkap widget form input dinamis yang dapat langsung dicoba atau diintegrasikan:

```dart
import 'package:flutter/material.dart';

class DynamicInputFormExample extends StatefulWidget {
  const DynamicInputFormExample({super.key});

  @override
  State<DynamicInputFormExample> createState() => _DynamicInputFormExampleState();
}

class _DynamicInputFormExampleState extends State<DynamicInputFormExample> {
  final _formKey = GlobalKey<FormState>();

  // 1. List untuk menampung controller tiap baris input
  final List<TextEditingController> _controllers = [];

  @override
  void initState() {
    super.initState();
    // Default: sediakan 1 baris input pertama saat form dibuka
    _tambahFieldInput();
  }

  // 2. Fungsi untuk Menambah Field Input Baru
  void _tambahFieldInput() {
    setState(() {
      _controllers.add(TextEditingController());
    });
  }

  // 3. Fungsi untuk Menghapus Field Input Tertentu berdasarkan Index
  void _hapusFieldInput(int index) {
    if (_controllers.length > 1) {
      setState(() {
        // Bebaskan resource memori controller sebelum dihapus
        _controllers[index].dispose();
        _controllers.removeAt(index);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Minimal harus ada 1 baris input!")),
      );
    }
  }

  // 4. Bersihkan seluruh controller saat halaman ditutup
  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryTeal = Color(0xFF0F766E);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Input Form Dinamis (Tambah & Hapus)"),
        backgroundColor: primaryTeal,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Daftar Input Tambahan",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                // Tombol Tambah Baris Input
                ElevatedButton.icon(
                  onPressed: _tambahFieldInput,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text("Tambah Baris"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryTeal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Render setiap baris input menggunakan ListView / Column
            ...List.generate(_controllers.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    // Kolom Input Text
                    Expanded(
                      child: TextFormField(
                        controller: _controllers[index],
                        decoration: InputDecoration(
                          labelText: "Item ke-${index + 1}",
                          hintText: "Ketik teks di sini...",
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                          prefixIcon: const Icon(Icons.edit_note, color: primaryTeal),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return "Item ${index + 1} tidak boleh kosong";
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Tombol Hapus Baris (Icon Sampah Merah)
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFDC2626)),
                      tooltip: "Hapus baris ini",
                      onPressed: () => _hapusFieldInput(index),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 24),

            // Tombol Simpan
            SizedBox(
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryTeal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // Ambil seluruh data teks dari list controller
                    List<String> listHasil = _controllers
                        .map((ctrl) => ctrl.text.trim())
                        .where((text) => text.isNotEmpty)
                        .toList();

                    print("Data yang disimpan: $listHasil");

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Berhasil menyimpan ${listHasil.length} data!")),
                    );
                  }
                },
                child: const Text("Simpan Data", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

### Cara Mengambil Data untuk Disimpan

Jika data ingin digabungkan menjadi satu string (misal dipisahkan koma atau simbol peluru `•` untuk dikirim ke backend API):

```dart
// Menggabungkan semua input menjadi satu teks: "Item 1 • Item 2 • Item 3"
String dataGabungan = _controllers.map((c) => c.text.trim()).join(" • ");
```

Atau jika ingin dikirim dalam bentuk `List<String>`:

```dart
List<String> dataList = _controllers.map((c) => c.text.trim()).toList();
```

---

## 2. Panduan Menambahkan Field Input Baru ke Form yang Sudah Ada

Misalkan Anda ingin menambahkan field baru bernama **`keterangan`** atau **`tanggalMasuk`** pada modul `Penghuni`. Ikuti 6 langkah terstruktur berikut:

### Langkah 1: Update Model (`lib/model/penghuni.dart`)
Tambahkan field pada class, constructor, `fromJson`, dan `toJson`:

```dart
class Penghuni {
  String? id;
  String nik;
  String namaPenghuni;
  String nomorKamar;
  String noTelp;
  String asalKota;
  String tanggalMasuk; // 1. Tambah atribut baru

  Penghuni({
    this.id,
    required this.nik,
    required this.namaPenghuni,
    required this.nomorKamar,
    required this.noTelp,
    required this.asalKota,
    this.tanggalMasuk = "", // 2. Default value agar tidak error
  });

  factory Penghuni.fromJson(Map<String, dynamic> json) => Penghuni(
        id: json["id"]?.toString(),
        nik: (json["nik"] ?? "").toString(),
        namaPenghuni: (json["nama_penghuni"] ?? "").toString(),
        nomorKamar: (json["nomor_kamar"] ?? "").toString(),
        noTelp: (json["no_telp"] ?? "").toString(),
        asalKota: (json["asal_kota"] ?? "").toString(),
        tanggalMasuk: (json["tanggal_masuk"] ?? "").toString(), // 3. Mapping fromJson
      );

  Map<String, dynamic> toJson() => {
        "nik": nik,
        "nama_penghuni": namaPenghuni,
        "nomor_kamar": nomorKamar,
        "no_telp": noTelp,
        "asal_kota": asalKota,
        if (tanggalMasuk.isNotEmpty) "tanggal_masuk": tanggalMasuk, // 4. Mapping toJson
      };
}
```

---

### Langkah 2: Tambahkan Controller di Form Tambah (`lib/ui/penghuni_form.dart`)

```dart
class _PenghuniFormState extends State<PenghuniForm> {
  // Tambahkan controller baru
  final _tglMasukCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Beri nilai awal jika diperlukan (misal tanggal hari ini)
    final now = DateTime.now();
    _tglMasukCtrl.text = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  @override
  void dispose() {
    // WAJIB: dispose controller saat widget dihancurkan
    _tglMasukCtrl.dispose();
    super.dispose();
  }
}
```

---

### Langkah 3: Render Widget Input di UI

Buat widget helper untuk menampilkan kolom input:

```dart
Widget _fieldTanggalMasuk() {
  return TextFormField(
    controller: _tglMasukCtrl,
    readOnly: true, // Jika tanggal, jadikan readOnly dan gunakan showDatePicker
    onTap: () async {
      DateTime? picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime(2035),
      );
      if (picked != null) {
        setState(() {
          _tglMasukCtrl.text =
              "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
        });
      }
    },
    decoration: InputDecoration(
      hintText: "YYYY-MM-DD",
      prefixIcon: const Icon(Icons.calendar_today_outlined),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    validator: (val) {
      if (val == null || val.trim().isEmpty) return "Tanggal masuk wajib diisi";
      return null;
    },
  );
}
```

Masukkan widget tersebut ke dalam daftar children form di method `build()`:

```dart
_labelField("Tanggal Masuk Kost"),
const SizedBox(height: 6),
_fieldTanggalMasuk(),
const SizedBox(height: 16),
```

---

### Langkah 4: Kirim Data saat Tombol Simpan Ditekan

Pada fungsi `onPressed` tombol Simpan, masukkan nilai controller ke dalam objek model:

```dart
Penghuni penghuni = Penghuni(
  nik: _nikCtrl.text.trim(),
  namaPenghuni: _namaPenghuniCtrl.text.trim(),
  nomorKamar: _selectedNomorKamar!,
  noTelp: _noTelpCtrl.text.trim(),
  asalKota: _asalKotaCtrl.text.trim(),
  tanggalMasuk: _tglMasukCtrl.text.trim(), // Masukkan nilai dari controller
);

await PenghuniService().simpan(penghuni);
```

---

### Langkah 5: Sinkronkan ke Form Ubah (`lib/ui/penghuni_update_form.dart`)

Agar saat tombol **Ubah** diklik nilai lama otomatis terisi:
1. Buat controller `_tglMasukCtrl = TextEditingController();`
2. Di `initState()`:
   ```dart
   _tglMasukCtrl.text = widget.penghuni.tanggalMasuk;
   ```
3. Di tombol simpan ubah:
   ```dart
   Penghuni penghuni = Penghuni(
     ...
     tanggalMasuk: _tglMasukCtrl.text.trim(),
   );
   await PenghuniService().ubah(penghuni, widget.penghuni.id!);
   ```

---

### Langkah 6: Tampilkan di Halaman Detail (`lib/ui/penghuni_detail.dart`)

Tambahkan baris detail:

```dart
if (penghuni.tanggalMasuk.isNotEmpty) ...[
  _barisDetail(
    icon: Icons.calendar_month_outlined,
    label: "Tanggal Masuk",
    value: penghuni.tanggalMasuk,
  ),
],
```

---

## 3. Panduan Alur Hapus (Delete) dengan Konfirmasi Dialog

Untuk menghapus data dengan aman di Flutter, selalu tampilkan `AlertDialog` konfirmasi sebelum memanggil service hapus:

```dart
void _konfirmasiHapus(BuildContext context, Penghuni penghuni) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text("Konfirmasi Hapus", style: TextStyle(fontWeight: FontWeight.bold)),
      content: Text("Yakin ingin menghapus ${penghuni.namaPenghuni}?"),
      actions: [
        // Tombol Batal
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Batal"),
        ),
        // Tombol Hapus (Merah)
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFDC2626),
            foregroundColor: Colors.white,
          ),
          onPressed: () async {
            Navigator.pop(ctx); // Tutup dialog

            // 1. Panggil service hapus API
            await PenghuniService().hapus(penghuni);

            // 2. Sinkronkan status kamar terkait menjadi 'Tersedia' kembali
            try {
              final kamarList = await KamarService().listData();
              final k = kamarList.firstWhere(
                (item) => item.nomorKamar.trim() == penghuni.nomorKamar.trim(),
              );
              k.statusKamar = "Tersedia";
              await KamarService().ubah(k, k.id!);
            } catch (_) {}

            if (!context.mounted) return;

            // 3. Tampilkan notifikasi
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Data ${penghuni.namaPenghuni} berhasil dihapus!")),
            );

            // 4. Kembali ke halaman list
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const PenghuniPage()),
            );
          },
          child: const Text("Hapus"),
        ),
      ],
    ),
  );
}
```

---

## 4. Tips & Best Practices

1. **Selalu Panggil `.dispose()`:**
   Setiap `TextEditingController` mengonsumsi listener memori native. Selalu panggil `.dispose()` pada method `dispose()` widget untuk mencegah *memory leak*.

2. **Gunakan Validasi Form:**
   Bungkus kolom input dengan widget `Form(key: _formKey, ...)` dan selalu lakukan pengecekan `if (_formKey.currentState!.validate())` sebelum mengeksekusi penyimpanan.

3. **Gunakan `context.mounted`:**
   Setelah operasi `await` (seperti panggilan API), selalu cek `if (!mounted) return;` sebelum memanggil `Navigator` atau `ScaffoldMessenger` agar tidak terjadi error `setState() called after dispose()`.

4. **Kombinasi Sinkronisasi Status:**
   Saat menambah atau menghapus penghuni, pastikan status kamar terkait diubah secara dua arah (`"Terisi"` saat ditambah, dan `"Tersedia"` saat dihapus/selesai sewa).
