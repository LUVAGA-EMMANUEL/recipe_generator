# AI Recipe Generator

## Run the app

The app needs a Gemini API key at build time. Copy `dart_defines.example.json`
to `dart_defines.json` and enter your key:

```json
{
  "GEMINI_API_KEY": "your-api-key"
}
```

`dart_defines.json` is ignored by Git. With an Android device or emulator
connected, run this from the project directory:

```powershell
flutter run --dart-define-from-file=dart_defines.json
```

If the app is already running without the key, stop it and run this command
again; hot reload does not update compile-time defines.

> A key embedded in a client app can be extracted from the app. Use a
> server-side proxy to protect a production API key, and restrict development
> keys in Google Cloud.
