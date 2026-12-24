# Model storage

No GGUF weights are included in this starter ZIP.

At runtime, imported/downloaded models should be stored in app-private storage, not Flutter assets. This avoids embedding large weights in the APK and lets users manage models.

Before offering a model in an in-app catalog, verify its license, source, checksum, GGUF compatibility, and expected RAM/context requirements.
