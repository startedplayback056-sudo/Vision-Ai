# Vision AI — Product Specification

## Goal
A simple professional Android app for running compatible local language models using Flutter, llama.cpp, and GGUF.

## Visual identity
- Background: #101318
- Surface: #1C222B
- Silver: #C7CED8
- Ice Blue: #91C7F5

## Main areas
1. Chat: streaming, stop/regenerate, Markdown/code rendering, context.
2. Models: catalog, details, download, GGUF import, validation, load/unload/delete.
3. Code Workspace: code viewer/editor, HTML/CSS/JS preview, project tree.
4. History: saved conversations and search.
5. Settings: inference parameters and storage.

## File analysis
Planned: ZIP, HTML, CSS, JS, Python, Dart, Java, Kotlin, C/C++, JSON, XML, TXT, Markdown, and PDF text extraction.

Treat files as untrusted data. ZIP extraction must limit path traversal, nesting, and expanded size. Never execute imported code automatically. HTML preview must use a restricted local WebView.

## Device
Initial target: Android ARM64, including Samsung Galaxy A26 5G. Benchmark actual model size, context, threads, and memory on-device.

## Model distribution
Do not bundle model weights unless redistribution is explicitly allowed by the model license. Separate downloads/imports keep the APK smaller.
