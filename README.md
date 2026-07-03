# LuminaLense

LuminaLense is a Flutter app for real-time text translation using an ESP32-CAM smart-glasses workflow (plus a mobile-camera demo mode). It captures text, runs OCR, translates to the selected language, supports TTS playback, and saves results to Supabase.

## Highlights

- Real-time capture from ESP32-CAM (`/capture`)  
- Demo mode with phone camera  
- OCR with Google ML Kit  
- Translation into 15 languages  
- Text-to-speech output  
- Supabase auth + persisted History/Extracts  
- Clean MVVM-style structure with Provider

## Built With

- Flutter / Dart
- Provider
- Supabase
- google_mlkit_text_recognition
- translator
- flutter_tts
- image_picker

## Screens

- Login / Signup
- Home
- Device Pairing
- Live Translation
- History
- Extracts
- Settings

## Quick Start

### 1) Prerequisites

- Flutter SDK (Dart `^3.9.0`)
- Android Studio and/or Xcode setup
- A Supabase project
- ESP32-CAM on the same network (for hardware mode)

### 2) Install dependencies

```bash
flutter pub get
```

### 3) Configure environment

This project currently reads Supabase config from constants in:

- `lib/services/supabase_service.dart`

Update these values:

- `SUPABASE_URL`
- `SUPABASE_API_KEY`

Update ESP32 endpoint if needed:

- `lib/services/ocr_service.dart` → `esp32Url`
- default: `http://192.168.1.50/capture`

### 4) Run

```bash
flutter run
```

## Database Setup (Supabase)

Run this in your Supabase SQL editor:

```sql
create table if not exists history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  action text not null,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists extracts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  content jsonb not null default '{}'::jsonb,
  status text not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
```

Enable RLS and restrict each user to their own records.

## Project Structure

```text
lib/
├─ main.dart
├─ models/
├─ services/
├─ viewmodels/
├─ screens/
└─ widgets/
```

## Current Notes

- Some in-app branding still shows **TransVision** (legacy naming).
- Local HTTP is used for ESP32-CAM streams/capture.
- `.env` exists, but runtime config is currently constant-based in services.

## Roadmap

- Move config fully to `.env`
- Improve BLE/device discovery flow
- Add screenshots and demo GIFs
- Add CI, lint, and release workflow

## Contributing

1. Fork the repo  
2. Create a feature branch  
3. Commit your changes  
4. Open a pull request

## License

No license file is currently defined in this repository.
# LuminaLense
LuminaLense is a Flutter app for real-time text translation using an ESP32-CAM smart-glasses workflow (plus a mobile-camera demo mode). It captures text, runs OCR, translates to the selected language, supports TTS playback, and saves results to Supabase.
