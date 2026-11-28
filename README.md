# NusaInfo (Tugas Sesi 6 - Integrasi API & HTTP)

Aplikasi pengumuman yang mengambil data dari
`https://jsonplaceholder.typicode.com` memakai package `http`.

## Cara Menjalankan
1. Buat folder platform (android/ios/dll):
   `flutter create --org com.nusaputra.ppm --project-name nusa_info .`
   (jika ditanya soal berkas yang sudah ada, pertahankan berkas milik Anda)
2. **Android (wajib untuk build release):** tambahkan izin internet pada
   `android/app/src/main/AndroidManifest.xml`, sebelum tag `<application>`:
   `<uses-permission android:name="android.permission.INTERNET"/>`
   (mode debug sudah otomatis punya izin ini).
3. `flutter pub get`
4. `flutter run`
5. (opsional) `flutter test`

## Fitur
- **Home**: `FutureBuilder` + `ListView.builder` (GET `/posts`), loading, pesan error,
  tombol "Coba Lagi", `RefreshIndicator`, dan `SnackBar` setelah pengumuman dibuat
  (`await Navigator.push()`).
- **Detail**: isi pengumuman + komentar (GET `/posts/{id}/comments`).
- **Tambah Pengumuman**: form `GlobalKey<FormState>` + POST `/posts` dengan `jsonEncode()`.
- `PostService`: buat alamat -> kirim request -> cek status code -> ubah JSON jadi objek.
- Future dipanggil di `initState()`, bukan di `build()`.

> Catatan: JSONPlaceholder tidak benar-benar menyimpan data. Pengumuman baru
> ditampilkan di bagian atas daftar secara lokal setelah server membalas sukses (HTTP 201).

## Struktur
lib/
  main.dart
  models/post.dart, comment.dart
  services/post_service.dart
  screens/home_screen.dart, detail_screen.dart, add_post_screen.dart
  widgets/gradient_app_bar.dart, error_view.dart
  theme/app_theme.dart
  utils/text_utils.dart

## Screenshot
Tambahkan di folder `screenshots/`:
- Halaman Home, Detail, dan Tambah Pengumuman
- Pesan error saat internet mati (+ tombol Coba Lagi)
- SnackBar setelah pengumuman berhasil dibuat
