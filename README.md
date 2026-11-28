# NusaInfo

Aplikasi Flutter sederhana untuk menampilkan, melihat detail, dan membuat pengumuman.
Data diambil dari API publik [JSONPlaceholder](https://jsonplaceholder.typicode.com)
menggunakan package `http`.

Tugas Sesi 6 - Integrasi API dan HTTP.

## Fitur

- **Home Screen**: daftar pengumuman dari `GET /posts` memakai `FutureBuilder` dan `ListView.builder`, lengkap dengan loading, pesan error, tombol **Coba Lagi**, dan `RefreshIndicator` (tarik ke bawah untuk memuat ulang).
- **Detail Screen**: isi pengumuman dan daftar komentar dari `GET /posts/{id}/comments`.
- **Add Post Screen**: form judul dan isi dengan validasi `GlobalKey<FormState>`, data dikirim lewat `POST /posts` memakai `jsonEncode()`.
- **SnackBar** di Home Screen setelah pengumuman berhasil dibuat (`await Navigator.push()`).
- `PostService` berisi semua request HTTP dengan urutan: buat alamat, kirim request, cek status code, ubah JSON menjadi objek.
- Future dipanggil di `initState()`, bukan di dalam `build()`.

## Screenshot

### Home Screen
<img width="1532" height="811" alt="Screenshot 2026-11-29 012039" src="https://github.com/user-attachments/assets/dd29a7c1-0b90-435c-b2a8-cb96b819a551" />

### Detail Screen
<img width="1535" height="812" alt="Screenshot 2026-11-29 012102" src="https://github.com/user-attachments/assets/6110f1de-31d3-46a7-91e8-be1db9abb1f6" />


### Add Post Screen
<img width="1535" height="811" alt="Screenshot 2026-11-29 012203" src="https://github.com/user-attachments/assets/1c399f97-27c3-470c-93d7-c70b74e7a359" />


### SnackBar setelah pengumuman berhasil dibuat
<img width="1535" height="816" alt="Screenshot 2026-11-29 012214" src="https://github.com/user-attachments/assets/1f049463-22e1-4274-b2df-7c816239b279" />


### Pesan error saat internet mati
<img width="1533" height="821" alt="Screenshot 2026-11-29 012337" src="https://github.com/user-attachments/assets/751b1467-c6d8-410d-bfdd-0bbc8aa8c64a" />


## Struktur Folder

```
lib/
├── models/
│   ├── post.dart
│   └── comment.dart
├── services/
│   └── post_service.dart
├── screens/
│   ├── home_screen.dart
│   ├── detail_screen.dart
│   └── add_post_screen.dart
├── theme/
│   └── app_theme.dart
├── utils/
│   └── text_utils.dart
├── widgets/
│   ├── error_view.dart
│   └── gradient_app_bar.dart
└── main.dart
```

## Cara Menjalankan

1. Pastikan Flutter sudah terpasang (`flutter doctor`).
2. Jika folder platform (android/ios/web) belum ada, buat dengan:
   ```bash
   flutter create --org com.nusaputra.ppm --project-name nusa_info .
   ```
   Jika ditanya soal berkas yang sudah ada, pertahankan berkas milik Anda.
3. **Android (untuk build release):** tambahkan izin internet pada
   `android/app/src/main/AndroidManifest.xml`, sebelum tag `<application>`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
4. Ambil dependensi dan jalankan:
   ```bash
   flutter pub get
   flutter run
   ```

## Catatan

JSONPlaceholder tidak benar-benar menyimpan data. Setiap `POST /posts` selalu dibalas
dengan ID `101` (HTTP 201), sehingga pengumuman baru hanya ditampilkan di bagian atas daftar
secara lokal dan tidak memiliki komentar.
