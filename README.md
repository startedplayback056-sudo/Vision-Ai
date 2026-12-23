# Vision AI

Flutter starter untuk aplikasi asisten AI lokal berbasis model GGUF. Tahap awal menargetkan Android ARM64.

## Status saat ini

Yang tersedia: theme dasar, navigasi ke Chat/Model/Workspace/Riwayat/Setelan, placeholder tiap fitur, serta dokumen spesifikasi dan arsitektur di `docs/`.

Belum tersedia: proyek platform Android hasil `flutter create`, integrasi `llama.cpp`, impor/unduh model, database, analisis berkas, dan inference. Scaffold ini bukan APK siap pakai.

## Menyiapkan proyek Flutter

Instal Flutter stable dan Android SDK/NDK. Karena Flutter SDK tidak tersedia di lingkungan pembentukan scaffold ini, buat berkas platform lokal menggunakan Flutter SDK:

```bash
flutter create . --platforms=android
flutter pub get
flutter run
```

Jika `flutter create` menanyakan penggantian berkas yang sudah ada, tinjau perubahannya sebelum menyetujui.

## Dokumen

- `docs/PRODUCT_SPEC.md` — cakupan produk dan fitur.
- `docs/ARCHITECTURE_GUIDE.md` — komponen dan batas tanggung jawab.
- `docs/FOLDER_STRUCTURE.md` — struktur target dan migrasi bertahap.
- `docs/ROADMAP.md` — urutan pengembangan.

Bobot model tidak disertakan. Periksa lisensi setiap model dan dependency sebelum distribusi.
