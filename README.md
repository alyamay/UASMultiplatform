# UAS Multiplatform Programming - Note Taking App

**Nama:** Alya Maysa Saqina
**NIM:** 230605110007
**Mata Kuliah:** Multiplatform Programming
**Tugas:** Ujian Akhir Semester (UAS)

---

## Deskripsi Aplikasi

Aplikasi Note Taking merupakan aplikasi pencatatan sederhana berbasis Flutter yang memanfaatkan penyimpanan file lokal (File Storage) untuk menyimpan data catatan dan lampiran gambar pada perangkat. Aplikasi ini memungkinkan pengguna untuk membuat, mengubah, menghapus, serta mengekspor catatan ke dalam berkas teks.

---

## Fitur Aplikasi

### Fitur Utama

* Menambahkan catatan baru.
* Menampilkan daftar catatan.
* Mengubah (edit) catatan.
* Menghapus catatan.
* Menyimpan data menggunakan File Storage.

### Fitur Tambahan

* Menampilkan tanggal terakhir modifikasi (Last Modified).
* Mengekspor catatan ke file `.txt`.
* Menambahkan lampiran gambar pada catatan.
* Mendukung hingga 3 gambar untuk setiap catatan.
* Menampilkan jumlah gambar yang tersimpan pada setiap catatan.
* Menghapus gambar secara individual tanpa memengaruhi gambar lainnya.

---

## Struktur Penyimpanan

Setiap catatan disimpan dalam folder terpisah dengan struktur sebagai berikut:

```text
notes/
└── note_xxxxx
    ├── content.txt
    ├── image_1.jpg
    ├── image_2.jpg
    └── image_3.jpg
```

Keterangan:

* `content.txt` berisi judul, tanggal modifikasi, dan isi catatan.
* `image_1.jpg`, `image_2.jpg`, dan `image_3.jpg` merupakan lampiran gambar.

---

## Teknologi yang Digunakan

* Flutter
* Dart
* Path Provider
* Image Picker
* Flutter Image Compress
* File Storage

---

## Cara Menjalankan Aplikasi

### 1. Clone Repository

```bash
git clone https://github.com/alyamay/UASMultiplatform.git
```

### 2. Masuk ke Folder Project

```bash
cd UASMultiplatform
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Jalankan Emulator atau Hubungkan Device

Pastikan emulator Android atau perangkat fisik telah terhubung.

### 5. Menjalankan Aplikasi

```bash
flutter run
```

---

## Implementasi Tantangan

### Tantangan 1

Menambahkan informasi tanggal terakhir modifikasi pada setiap catatan.

### Tantangan 2

Menambahkan fitur ekspor catatan ke file teks.

### Tantangan 3

Menambahkan dukungan penyimpanan gambar pada catatan.

### Tantangan 4

Menampilkan informasi jumlah gambar yang tersimpan.

### Tantangan 5

Mendukung hingga tiga lampiran gambar pada setiap catatan dengan:

* Penyimpanan gambar menggunakan nama `image_1.jpg`, `image_2.jpg`, dan `image_3.jpg`.
* Tampilan gambar dalam bentuk horizontal scroll.
* Pembatasan maksimal tiga gambar.
* Penghapusan gambar secara individual.

---
