# Opacity Research — Flutter client

Separate Flutter source project for the MSc research prototype. Uses the existing FastAPI backend only; no models, samples or fabricated API results are embedded. Two screens: image upload and model analysis results (Grad-CAM image and signed SHAP logit bar chart). Only prepared RGB-compatible 224 × 224 PNG study images are supported, not arbitrary camera photos or DICOM. Research use only.

## Windows setup
1. Extract this source ZIP. Open the inner rsna_flutter_source folder in VS Code PowerShell.
2. Confirm Flutter is available: `flutter --version`. Requires Flutter >= 3.35.0 and Dart >= 3.5.0.
3. Execute:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\setup_flutter.ps1
   cd ..\rsna_research_app
   flutter devices
   flutter run
   ```
   The script creates Android, web and Windows native scaffolding using your installed Flutter SDK, copies the source, then runs pub get, formatting, analysis and tests. It never overwrites an existing destination. To select a different location use `-Destination "D:\path\rsna_research_app"`.
4. Keep the separately installed FastAPI server running using run_windows.cmd. Enter the correct base URL (no /docs):
   - Android emulator: http://10.0.2.2:8000 (default).
   - Physical Android with USB debugging: execute `adb reverse tcp:8000 tcp:8000`, enter http://127.0.0.1:8000 in the app.
   - Windows desktop: http://127.0.0.1:8000.
   - Web: use `flutter run -d chrome --web-port 5173` with the existing CORS configuration.
   Debug Android manifest is configured for localhost HTTP only for debug builds. Do not expose the unauthenticated API publicly.
5. Check connection. Select the original sample PNG and enter the matching age/sex from its JSON. Select M2 or M4, turn on both explanations, analyse and compare against Swagger. M1/M3 hide demographics and SHAP. The result values are supplied by the backend, not hardcoded.
6. Save actual mobile screenshots for dissertation after successful testing. No clinical reliability or localisation validity is established.

## Architecture
Flutter BLoC events/states for health and prediction; repository uses HTTP multipart and typed response model. AppColors and Material 3 theme are separate. No patient records are persisted in the client.

## Verification
The source was prepared against the actual API contract; generated platform scaffolding, dependencies, flutter analyze and flutter test must run on the user's laptop. Flutter SDK is not available in the preparation environment. The tests use synthetic fixtures, not experimental outputs. Commit the generated Flutter project separately from the Python API, without patient samples or server credentials.
