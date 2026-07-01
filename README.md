<img width="1344" height="768" alt="Whisk_823bd095f02051d9a7c445f1801f101fdr" src="https://github.com/user-attachments/assets/ecb1ee6c-62e9-4812-ba5a-8cfea835fe8d" />






# RealQuick  E_learning

RealQuick is a Flutter-based cross-platform mobile application that enables eLearning professionals to quickly create, edit, package, and distribute short-form training content. Users can record or import videos, add voice narration or AI-generated voiceovers, generate captions, and export content as SCORM-compliant packages for Learning Management Systems (LMS).

## Key Features

* User authentication and profile management
* Video recording and importing
* Video trimming, editing, and clip sequencing
* AI voiceovers powered by ElevenLabs
* Automatic caption generation and editing
* SCORM 1.2, SCORM 2004, AICC, xAPI, and cmi5 export support
* Publish history and usage tracking
* Subscription-based feature access
* In-app purchases for additional publishing credits
* Cross-platform support for iOS and Android

## Project Structure

```text
lib/
├── Controller/
├── Model/
├── Routes/
│   └── app_routes.dart
├── View/
│   ├── Audio/
│   ├── Auth/
│   ├── Drafts/
│   ├── Home/
│   ├── Premium/
│   ├── SplashOnboarding/
│   ├── VideoEditingExport/
│   ├── VideoEditingTrimDelete/
│   └── Profile/
├── core/
│   ├── Extension/
│   ├── Service/
│   ├── common/
│   └── config/
└── main.dart
```

## Technology Stack

* Flutter 3.38.5
* DevTools 2.51.1
* Dart
* ElevenLabs AI Voice API
* SCORM Package Generation
* iOS & Android Support
* Modern Liquid Glass UI Design

## Run Locally

```bash
flutter --version
flutter pub get
flutter run
```

Build release APK:

```bash
flutter build apk --release
```

<img width="1344" height="768" alt="Whisk_823bd095f02051d9a7c445f1801f101fdr" src="https://github.com/user-attachments/assets/d4a7ee5b-3b97-46a5-b83b-624405d47836" />

<p align="center">
  <img src="https://github.com/user-attachments/assets/93e4e528-3420-4f78-89c6-9c6313427c39" width="30%" />
  <img src="https://github.com/user-attachments/assets/4eca7e8c-adbe-4a90-bf1c-78bb8be0e271" width="30%" />
  <img src="https://github.com/user-attachments/assets/3225b129-ab14-4348-8c14-8f94bc8f46e8" width="30%" />
</p>
