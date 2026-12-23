# Panduan Arsitektur Vision AI

## Tujuan dan batas awal

Vision AI adalah aplikasi Flutter untuk menjalankan model bahasa GGUF secara lokal. Target awal Android ARM64. Chat, metadata model, dan riwayat berada di perangkat; internet hanya diperlukan bila pengguna memilih mengunduh model. Bobot model tidak dibundel ke APK.

Starter ini kini memiliki pemilihan path GGUF lokal dan chat streaming melalui `llamadart`, riwayat lokal SQLite, serta pembaca berkas teks/kode terbatas di Workspace. Analisis otomatis, pratinjau kode, pengunduhan katalog, dan penyimpanan file Workspace belum diimplementasikan.

## Prinsip

- Susun kode berdasarkan fitur; pisahkan UI, logika aplikasi, dan akses data hanya saat kompleksitasnya perlu.
- Sembunyikan runtime di balik kontrak `InferenceEngine`, agar UI tidak terikat pada pilihan binding `llama.cpp`.
- Alirkan aksi dari UI ke controller/use case, lalu state kembali ke UI. Operasi panjang jangan berjalan di `build()` atau UI thread.
- Pisahkan metadata SQLite dari file GGUF. Jangan pernah membaca model multi-GB ke array Dart.
- Akses file hanya melalui tindakan pengguna; validasi impor dan jangan menjalankan kode impor otomatis.

## Gambaran komponen

```text
┌────────────────────── Flutter / Presentation ──────────────────────┐
│ Chat │ Models │ Workspace │ History │ Settings                     │
│ Widgets + controller/view model + state                            │
└───────────────────────────┬───────────────────────────────────────┘
                            │ actions / state
┌───────────────────────────▼───────────────────────────────────────┐
│ Application / use cases                                            │
│ SendMessage · StopGeneration · LoadModel · ImportModel             │
│ SearchHistory · AnalyzeProject · UpdateInferenceSettings           │
└──────────────┬─────────────────────────┬──────────────────────────┘
               │                         │
┌──────────────▼──────────┐  ┌───────────▼─────────────────────────┐
│ Domain                  │  │ Data & platform adapters             │
│ Conversation, Model,     │  │ SQLite · file storage · downloader   │
│ GenerationConfig, ports │  │ SAF · ZIP/PDF parsers · native bridge│
└──────────────┬──────────┘  └─────────────────────────────────────┘
               │
┌──────────────▼────────────────────────────────────────────────────┐
│ LocalAiService / llamadart                                          │
└──────────────┬────────────────────────────────────────────────────┘
               │ package native build hooks
┌──────────────▼────────────────────────────────────────────────────┐
│ Android native adapter → llama.cpp → file GGUF                    │
│ load/unload · stream token · cancel · resource cleanup             │
└───────────────────────────────────────────────────────────────────┘
```

## Batas tanggung jawab

**Presentation:** halaman, input, loading/error, dan token streaming. Tidak mengakses database, file system, atau native binding secara langsung.

**Application:** mengatur kasus penggunaan. Contoh `SendMessage`: validasi model aktif → simpan pesan pengguna → bentuk konteks berbatas token → mulai inference → teruskan token ke UI → simpan jawaban atau status gagal/dibatalkan.

**Domain:** entitas dan kontrak yang tidak terikat Flutter atau database. Kontrak yang mungkin diperlukan: `InferenceEngine`, `ModelRepository`, `ConversationRepository`, `FileImportService`.

**Data/platform:** implementasi melalui SQLite untuk pesan/riwayat dan file picker Android untuk memilih model serta file Workspace.

**Native inference:** load/unload, generasi streaming, pembatalan, dan pembersihan resource. Uji konsumsi RAM serta ABI pada perangkat nyata sebelum menetapkan model/context default.

## Kontrak inference (arah desain)

```dart
abstract interface class InferenceEngine {
  Stream<String> generate({
    required String prompt,
    required GenerationConfig config,
  });

  Future<void> loadModel(ModelDescriptor model);
  Future<void> unloadModel();
  Future<void> cancelGeneration();
}
```

Implementasi awal berada di `lib/data/inference/local_ai_service.dart`, memuat model GGUF lokal dengan CPU dan context 2048, lalu memakai `ChatSession` untuk streaming multi-turn. Ini belum menyambungkan stop/regenerate, persistensi percakapan, GPU offload, atau pengaturan context ke UI. Verifikasi RAM, file picker, dan performa pada perangkat Android ARM64 sebelum rilis.

## Alur fitur utama

### Chat

1. Validasi pesan dan model aktif.
2. Simpan pesan pengguna dan susun konteks sesuai batas token.
3. Jalankan stream dari `InferenceEngine`.
4. Perbarui UI per token; sediakan aksi berhenti.
5. Simpan jawaban akhir atau state error/pembatalan.

### Model

1. Pengguna memilih file GGUF atau sumber unduhan.
2. Validasi format/metadata, ruang penyimpanan, dan sumber.
3. Unduh bertahap ke file sementara; verifikasi checksum bila tersedia; pindahkan secara atomik.
4. Load/unload dengan state dan pesan kegagalan yang jelas.
5. Hapus hanya file yang dikelola aplikasi, setelah aksi eksplisit.

Katalog berisi metadata (nama, ukuran, format, lisensi, sumber, checksum opsional), bukan bobot model. Jangan menganggap semua model kompatibel atau boleh didistribusikan.

### Workspace dan impor berkas

Mulai dari format teks yang dibutuhkan (mis. TXT, Markdown, JSON, berkas kode). ZIP harus membatasi ukuran total, ukuran per file, jumlah entri, kedalaman, dan mencegah path traversal. Jangan mengeksekusi skrip. Batasi HTML preview ke konten lokal terisolasi dan matikan akses yang tidak diperlukan.

## State, kegagalan, dan data

Gunakan state eksplisit seperti idle/loading/ready/generating/cancelling/error. Tangani model rusak/tidak kompatibel, ruang penyimpanan kurang, pembatalan, dan lifecycle background. Hentikan subscription saat controller ditutup; lepaskan model saat pergantian/penutupan sesuai lifecycle native.

SQLite menyimpan percakapan dan pesan; schema v1 memiliki cascade delete. File model tidak disalin ke database. Backup dan ekspor belum tersedia.

## Keamanan, privasi, lisensi

- Anggap model, model card, dan dokumen impor sebagai data tak tepercaya.
- Jangan menjalankan kode dari Workspace atau arsip.
- Jangan kirim percakapan/berkas ke server tanpa fitur dan persetujuan eksplisit.
- Cantumkan sumber dan lisensi model; audit izin sebelum membundel bobot atau menyalin kode.
- Hindari klaim privasi absolut sebelum memeriksa telemetry, log, analytics, dan seluruh jalur jaringan.

## Referensi dan keputusan tertunda

[Uncensored-Local-AI-Multiplatform](https://github.com/techjarves/Uncensored-Local-AI-Multiplatform) memberi contoh produk Flutter dengan pengelolaan GGUF, inference lokal, riwayat, dan metrik. [all-uncensored-ai](https://github.com/51bodila/all-uncensored-ai) memberi inspirasi pencocokan model dengan kemampuan perangkat, pengaturan konteks, dan pengukuran performa. Keduanya adalah referensi, bukan jaminan kecocokan implementasi atau klaim.

Sebelum rilis, audit lisensi model, tetapkan versi Android minimum, uji lifecycle model besar di perangkat target, lalu benchmark RAM dan kecepatan. Local API server dan pemilihan model otomatis tidak dimasukkan ke scope awal.
