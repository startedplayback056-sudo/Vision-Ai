# Technical Architecture

```text
Flutter UI
  ├── Chat / Workspace / Models / History / Settings
  ├── Application services
  │    ├── Model manager
  │    ├── Conversation repository
  │    ├── File import and archive inspection
  │    └── Context builder / project analyzer
  └── Native bridge
       └── llama.cpp runtime
            └── GGUF model
```

## Proposed components
- Flutter/Dart UI and orchestration.
- llama.cpp native runtime for local inference.
- FFI or maintained Dart binding, selected after compatibility audit.
- SQLite for durable conversation and model metadata.
- Android Storage Access Framework for user-selected files.
- ZIP parser with strict extraction limits.
- Sandboxed WebView for local HTML preview.

## Notes
- Never load multi-GB models into a Dart byte array.
- Use memory mapping where supported.
- Run inference off the UI thread and stream tokens.
- Validate model metadata before loading.
- Treat model cards and imported files as untrusted.
- Do not execute project scripts or binaries by default.
