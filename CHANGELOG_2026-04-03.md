# Nibi — Development Progress
## Thursday, April 3, 2026

---

### Overview

Today's session added two new LLM providers (Claude and Gemini), improved the API key entry experience in Settings, and added development-time key loading via environment variables and bundled files.

---

## New LLM Providers

### Claude (Anthropic)

Added full support for the Anthropic Messages API, which uses a different protocol from the existing OpenAI-compatible providers:

- **Endpoint:** `https://api.anthropic.com/v1/messages`
- **Auth:** `x-api-key` header (not Bearer token) + `anthropic-version` header
- **Request format:** System prompt in top-level `system` field, not as a message
- **Response format:** `content[0].text` (array of content blocks)
- **Models:** claude-sonnet-4-6, claude-haiku-4-5, claude-opus-4-6
- **Default:** claude-sonnet-4-6-20250514

Both `callLLM()` and `testConnection()` handle Claude's distinct auth headers and body format.

### Gemini (Google)

Added via Google's OpenAI-compatible endpoint — no special request/response handling needed:

- **Endpoint:** `https://generativelanguage.googleapis.com/v1beta/openai/chat/completions`
- **Auth:** Standard Bearer token
- **Models:** gemini-2.0-flash (default), gemini-2.0-flash-lite, gemini-2.5-flash-preview, gemini-2.5-pro-preview
- **Signup:** aistudio.google.com (free tier available)

---

## Settings UI Improvements

### API Key Entry

The API key field was replaced from `SecureField` to `TextEditor` to fix paste issues on iOS Simulator. Additional entry methods added:

- **TextEditor** with placeholder overlay for reliable Cmd+V paste support
- **"Load from file" button** (debug only) — reads key from the app's Documents directory

### Visibility Toggle

Added eye icon button to toggle between `SecureField` (hidden) and `TextField` (visible) for the API key — later replaced by `TextEditor` for better paste reliability.

---

## Developer Key Loading

### Environment Variables

Added support for loading API keys from Xcode scheme environment variables on launch:

- `NIBI_CLAUDE_KEY` — auto-selects Claude provider and saves to Keychain
- `NIBI_GEMINI_KEY` — auto-selects Gemini provider and saves to Keychain

Both keys can be set simultaneously; each is saved to Keychain independently.

### Bundled keys.txt

Added `keys.txt` file-based key loading for development:

- Location: `Nibi/Resources/keys.txt`
- Format: `Provider=key` (one per line, e.g. `Claude=sk-ant-...`)
- Loaded at init, saved to Keychain, auto-selects provider
- File added to `.gitignore` to prevent accidental commits

---

## Files Changed

| File | Changes |
|------|---------|
| `Nibi/Services/AIService.swift` | Added `claude` and `gemini` enum cases with all provider properties; Claude-specific auth headers and body format in `callLLM()` and `testConnection()`; Anthropic response parsing in `extractContent()`; env var and keys.txt loading in `init()` |
| `Nibi/Views/SettingsView.swift` | Replaced SecureField with TextEditor for API key input; added visibility toggle, clipboard paste button, manual entry sheet, and "Load from file" debug button |
| `Nibi/Resources/keys.txt` | New file — placeholder for development API keys |
| `.gitignore` | New file — excludes keys.txt from version control |
| `README.md` | Updated AI configuration section with all 6 providers, dev key loading instructions, and architecture description |
