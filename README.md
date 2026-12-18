# passportSnap — An Offline AI Background Remover and ID Photo Maker

A fully offline Android application, built with **Flutter** and **Google ML Kit Selfie Segmentation**, that removes the background from a selfie-style photograph and produces print-ready ID / passport photos in multiple international formats — with no internet connection and no image ever leaving the device.

> MCA Dissertation Project — Shri Rawatpura Sarkar University, Raipur (2025–2026)

## Download

The signed release APK is attached to the **[Releases](../../releases/latest)** page of this repository (`passportSnap-release.apk`). Enable "Install unknown apps" on your Android device to install it.

## Academic Details

| | |
|---|---|
| **Dissertation** | passportSnap: An Offline AI Background Remover and ID Photo Maker |
| **Degree** | Master of Computer Application (MCA) |
| **Student** | Neha Verma |
| **Supervisor** | Mr. Sudhanshu Shekhar Dadsena, Assistant Professor |
| **Head of the Department** | Dr. Komal Prasad Yadav |
| **Dean Engineering** | Prof. Aneesh Somwanshi |
| **Department** | Computer Science & Engineering, Faculty of Engineering |
| **University** | Shri Rawatpura Sarkar University, Raipur (C.G.) |
| **Academic year** | 2025–2026 |

## Features

- Capture a photo with the camera or pick one from the gallery
- On-device AI background removal (ML Kit Selfie Segmentation, model bundled in the APK)
- Background selection: solid colour presets, gradient, custom colour (HSV picker), custom photo
- ID photo cropping in 10 international formats at 300 DPI
- Save to the device gallery, share via the Android share sheet, and generate a print-ready A4 sheet
- Dark glassmorphism UI with Poppins / Inter typography and `flutter_animate` micro-animations
- Heavy image processing runs in `compute()` isolates, so the UI never blocks

### Supported ID formats

| Format | Dimensions (mm) | Pixels (300 DPI) |
|---|---|---|
| Indian Passport | 35 × 45 | 413 × 531 |
| US Passport / Visa | 51 × 51 | 600 × 600 |
| UK Passport | 35 × 45 | 413 × 531 |
| Schengen Visa | 35 × 45 | 413 × 531 |
| Japan Visa | 45 × 45 | 531 × 531 |
| Canada Passport | 50 × 70 | 590 × 826 |
| Australia Passport | 35 × 45 | 413 × 531 |
| LinkedIn / Professional | 400 × 400 px | 400 × 400 |
| Standard ID Card | 25 × 35 | 295 × 413 |
| Driver's Licence | 35 × 45 | 413 × 531 |

## App Flow

Splash → Onboarding (first launch only) → Home → Capture → Processing → Editor → Format → Export

## Architecture

Layered, single-codebase design with no external state-management library. A `PhotoProject` object is passed through `Navigator` route arguments as the user advances through the flow.

1. **Presentation layer** — Flutter screens using the shared design system
2. **Service layer** — `SegmentationService` wraps the ML Kit plugin
3. **Processing layer** — `ImageUtils` performs pixel-level work inside `compute()` isolates
4. **Data layer** — `PhotoProject` and `IdFormat` models; `SharedPreferences` stores the onboarding flag

Image pipeline: mask resize → alpha application (confidence ≥ 0.5) → background compositing → centre-crop and scale to the ID format (JPEG 95 % HD / 80 % Standard).

## Project File Structure

```
passport_snap/
├── android/
│   ├── app/
│   │   ├── build.gradle.kts
│   │   ├── proguard-rules.pro
│   │   └── src/main/
│   │       ├── AndroidManifest.xml
│   │       └── res/xml/file_paths.xml
│   ├── key.properties            (local only — not in version control)
│   └── passport_snap_release.jks (local only — not in version control)
├── assets/
│   ├── icons/
│   │   ├── app_icon.png
│   │   └── app_icon_fg.png
│   └── images/
├── lib/
│   ├── main.dart, app.dart
│   ├── core/
│   │   ├── constants/   (app_constants)
│   │   ├── theme/       (app_colors, app_text_styles, app_theme)
│   │   └── utils/       (image_utils, permission_utils)
│   ├── models/          (photo_project, id_format)
│   ├── shared/widgets/  (app_button, app_card, loading_overlay)
│   └── features/
│       ├── splash/  onboarding/  home/  capture/
│       ├── processing/  (processing_screen, segmentation_service)
│       ├── editor/      (editor_screen, background_presets, checkerboard_painter)
│       └── format/  export/
└── pubspec.yaml
```

## Build Output Paths

| Artifact | Path |
|---|---|
| Debug APK | `build/app/outputs/flutter-apk/app-debug.apk` |
| Release APK | `build/app/outputs/flutter-apk/app-release.apk` |

## Key Configuration

| Parameter | Value |
|---|---|
| Application ID | `com.passportsnap.passport_snap` |
| Min SDK | 21 (Android 5.0 Lollipop) |
| Target SDK | 35 (Android 15) |
| Flutter | 3.35.6 (stable) |
| Dart SDK | 3.9.2 |
| JDK | 21.0.8 (Microsoft OpenJDK) |
| Android Gradle Plugin | 8.4 |
| Kotlin | 2.0.21 |
| Keystore | RSA 2048-bit, 10,000-day validity |

## Permissions

| Permission | Applies to | Purpose |
|---|---|---|
| `CAMERA` | All | Camera capture via image_picker intent |
| `READ_MEDIA_IMAGES` | API 33+ | Gallery read on Android 13+ |
| `READ_EXTERNAL_STORAGE` | API ≤ 32 | Gallery read on Android ≤ 12 |
| `WRITE_EXTERNAL_STORAGE` | API ≤ 28 | Gallery write on Android ≤ 9 |

## Main Dependencies

`google_mlkit_selfie_segmentation`, `image_picker`, `image`, `gal`, `path_provider`, `permission_handler`, `flutter_animate`, `google_fonts`, `flutter_colorpicker`, `shared_preferences`, `share_plus`, `flutter_launcher_icons`.

## Build from Source

```bash
flutter pub get
flutter run                 # debug on a connected device / emulator
flutter build apk --release # needs android/key.properties + keystore (see below)
```

To sign release builds, create `android/key.properties` with `storePassword`, `keyPassword`, `keyAlias` and `storeFile` pointing to your own keystore. These files are intentionally excluded from this repository.

> Note: build from a path that does not contain special characters such as `&` — Gradle and CMD argument parsing break on them.

## Limitations

Rough edges around fine hair; best on front-facing portraits; Android only; no ICAO face-compliance check; accuracy drops on low-light photos.

## Future Scope

Hair-matting refinement (MODNet), ICAO face-compliance checking with ML Kit Face Detection, iOS support, live-preview segmentation, optional cloud backup, Google Play Store publication.
