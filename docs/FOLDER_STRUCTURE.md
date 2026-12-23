# Struktur Folder Vision AI

Struktur di bawah adalah sasaran bertahap. Tidak perlu membuat semua folder kosong sekarang; tambahkan saat fitur terkait mulai dikerjakan. Struktur `lib/screens/` yang ada dapat dimigrasikan bertahap, bukan dirombak sekaligus.

```text
vision_ai/
├── android/                         # Konfigurasi Android, NDK, JNI/CMake bila diperlukan
├── assets/
│   ├── icons/
│   └── models/                      # README/instruksi saja; jangan commit bobot GGUF
├── docs/
│   ├── PRODUCT_SPEC.md
│   ├── ARCHITECTURE.md              # Ringkasan arsitektur awal
│   ├── ARCHITECTURE_GUIDE.md        # Rancangan lengkap
│   ├── FOLDER_STRUCTURE.md          # Dokumen ini
│   └── ROADMAP.md
├── lib/
│   ├── main.dart                    # Entry point
│   ├── app.dart                     # MaterialApp, theme, routing tingkat aplikasi
│   ├── core/                        # Hal umum lintas fitur, bukan tempat semua kode
│   │   ├── config/                  # Konfigurasi aplikasi/default
│   │   ├── errors/                  # Error/failure bersama bila benar-benar dipakai
│   │   ├── theme/
│   │   ├── utils/                   # Utilitas kecil lintas fitur
│   │   └── widgets/                 # Widget bersama lintas fitur
│   ├── app/                         # Wiring aplikasi bila dibutuhkan
│   │   ├── router.dart
│   │   └── dependencies.dart        # Pembuatan/injeksi implementasi
│   ├── features/
│   │   ├── chat/
│   │   │   ├── presentation/
│   │   │   │   ├── chat_screen.dart
│   │   │   │   ├── chat_controller.dart
│   │   │   │   └── widgets/
│   │   │   ├── domain/
│   │   │   │   ├── conversation.dart
│   │   │   │   ├── message.dart
│   │   │   │   └── conversation_repository.dart
│   │   │   └── application/
│   │   │       ├── send_message.dart
│   │   │       └── build_context.dart
│   │   ├── models/
│   │   │   ├── presentation/        # models_screen, model detail, controller
│   │   │   ├── domain/              # ModelDescriptor, ModelRepository
│   │   │   └── application/         # import, download, validate, load/unload
│   │   ├── workspace/
│   │   │   ├── presentation/
│   │   │   ├── domain/
│   │   │   └── application/         # project/file analysis use cases
│   │   ├── history/
│   │   │   ├── presentation/
│   │   │   └── application/         # search/delete/export bila diperlukan
│   │   └── settings/
│   │       ├── presentation/
│   │       └── application/
│   ├── data/                        # Implementasi lintas fitur yang memang dibagi
│   │   ├── database/
│   │   │   ├── app_database.dart
│   │   │   └── migrations/
│   │   ├── inference/
│   │   │   ├── inference_engine.dart # Kontrak/port bila dipakai lintas fitur
│   │   │   └── llama_cpp_engine.dart # Adapter konkret, setelah binding dipilih
│   │   ├── files/
│   │   │   ├── model_file_store.dart
│   │   │   └── safe_archive_extractor.dart
│   │   └── repositories/             # Implementasi repository
│   └── platform/                     # Integrasi native spesifik platform
│       └── android/
│           ├── model_file_picker.dart
│           └── native_inference_bridge.dart
├── test/
│   ├── features/
│   │   ├── chat/
│   │   ├── models/
│   │   └── workspace/
│   └── data/
├── integration_test/                # Hanya untuk skenario end-to-end perangkat
├── pubspec.yaml
└── README.md
```

## Aturan penempatan praktis

- Widget khusus satu fitur tetap di `features/<fitur>/presentation`; jangan buru-buru memindahkannya ke `core/widgets`.
- Controller/state tetap dekat dengan fitur yang menggunakannya. Gunakan state management yang sudah ada; jangan menambah package tanpa kebutuhan konkret.
- Definisi entitas dan interface repository ada di `domain` jika logika perlu diuji atau implementasinya perlu diganti. Fitur kecil boleh tetap sederhana.
- Implementasi SQLite, native bridge, unduhan, dan file system tidak dipanggil langsung dari screen.
- File model berada di app storage atau URI pilihan pengguna, tidak di `assets/` dan tidak di Git.
- Folder `android/` berisi glue/config platform. Kode C/C++ llama.cpp ditambahkan hanya setelah pilihan binding/runtime dan strategi build ditetapkan.

## Migrasi dari starter saat ini

```text
lib/screens/chat_screen.dart       → lib/features/chat/presentation/
lib/screens/models_screen.dart     → lib/features/models/presentation/
lib/screens/workspace_screen.dart  → lib/features/workspace/presentation/
lib/screens/history_screen.dart    → lib/features/history/presentation/
lib/screens/settings_screen.dart   → lib/features/settings/presentation/
lib/screens/main_shell.dart        → app navigation/shell (atau tetap sementara)
lib/core/theme/                    → tetap di lib/core/theme/
```

Lakukan perpindahan ketika tiap screen benar-benar dikembangkan, bukan sebagai refactor massal di awal.
