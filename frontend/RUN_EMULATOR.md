# Run STADORA on Android emulator

## 1. Start the emulator (if not already running)

```bash
cd frontend
flutter emulators --launch Medium_Phone_API_36.1
```

Wait until the emulator window opens and Android finishes booting (about 30–60 seconds).

## 2. Run the app on the emulator

```bash
cd frontend
flutter run -d emulator-5554
```

Or, if the emulator is the only device:

```bash
flutter run -d android
```

The first Android build can take **3–5 minutes**. Later runs are much faster.

## 3. Backend

Make sure the API is running so login/register work:

```bash
cd backend
npm run dev
```

API: http://localhost:4000  
The Flutter app is configured to use this URL for API calls.
