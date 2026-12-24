# Roadmap Pengembangan

## Selesai pada MVP awal

- Navigasi lima area aplikasi dan tema Graphite/Ice Blue.
- Memilih file GGUF lokal serta memuat inference CPU/streaming melalui `llamadart`.
- Chat multi-turn dengan konteks terbatas, dan penyimpanan pesan/percakapan lokal SQLite.
- Riwayat dapat dicari, dibuka kembali, dan dihapus.
- Workspace dapat mengimpor serta membaca file teks/kode UTF-8 dengan batas 10 file, 1 MiB per file, dan 5 MiB total; konten tidak dieksekusi.

## Belum selesai

1. Audit kompatibilitas Android minimum dan benchmark nyata di Android ARM64.
2. Menangani generasi stop/cancel, Markdown/code rendering, regenerasi, dan ekspor percakapan.
3. Katalog model, unduh bertahap, checksum, metadata lisensi, validasi GGUF yang lebih kuat, dan manajemen file model.
4. Persistensi file proyek Workspace, pohon folder, analisis dengan model, dan editor.
5. Pratinjau HTML terisolasi, impor ZIP dengan batas ekstraksi, serta ekstraksi teks PDF.
6. Uji Flutter di CI/perangkat: format, analyze, unit/widget test, offline, low-memory, file/model rusak.
7. Build APK Android dan dokumentasi rilis.

Model tidak dibundel. Periksa lisensi model sebelum merekomendasikan atau mendistribusikan bobot.
