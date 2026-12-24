# Vision AI

Flutter starter untuk aplikasi asisten AI lokal berbasis model GGUF. Tahap awal menargetkan Android ARM64.

## Status saat ini

Yang tersedia: theme dasar, navigasi, pemilihan file GGUF lokal, pemuatan/inference lokal melalui `llamadart`, chat multi-turn streaming, serta riwayat SQLite yang dapat dicari/dibuka/dihapus.

Workspace dapat mengimpor dan membaca file teks/kode UTF-8 (maksimum 10 file, 1 MiB per file, 5 MiB total); file hanya dibaca dan tidak dijalankan. File Workspace hanya disimpan selama sesi aplikasi. Tab Model menyediakan katalog unduhan enam model GGUF dan memuat model setelah unduhan selesai; model tersimpan di penyimpanan privat aplikasi dan perlu dipilih ulang setelah aplikasi dimulai ulang. Analisis otomatis, pratinjau HTML, Markdown chat, serta pengaturan inference lanjutan belum tersedia. Model berjalan lokal; unduhan memerlukan koneksi internet dan ruang penyimpanan yang cukup.

## Menyiapkan proyek Flutter

Instal Flutter stable (minimal Flutter 3.38.6 / Dart 3.10.7) dan Android SDK/NDK. Buat berkas platform Android menggunakan Flutter SDK:

```bash
flutter create . --platforms=android
flutter pub get
flutter run
```

Jika `flutter create` menanyakan penggantian berkas yang sudah ada, tinjau perubahannya sebelum menyetujui.

Untuk build Android lokal, tambahkan permission berikut di `android/app/src/main/AndroidManifest.xml`, di dalam elemen `<manifest>` dan sebelum `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

## Dokumen

- `docs/PRODUCT_SPEC.md` — cakupan produk dan fitur.
- `docs/ARCHITECTURE_GUIDE.md` — komponen dan batas tanggung jawab.
- `docs/FOLDER_STRUCTURE.md` — struktur target dan migrasi bertahap.
- `docs/ROADMAP.md` — urutan pengembangan.

Bobot model tidak disertakan. Periksa lisensi setiap model dan dependency sebelum distribusi.
