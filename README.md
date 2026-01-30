# STADORA – Professional Football Platform

Flutter frontend (mobile/PWA) + Node.js/Express backend. Professional UI/UX inspired by Transfermarkt + Hudl.

## Tech stack

- **Frontend**: Flutter 3.24+ (Android / iOS / Web PWA)
- **Backend**: Node.js 20+ + Express + MongoDB + TypeScript
- **State**: Riverpod 2.5+ (planned)
- **Services**: Firebase (notifications), Stripe (payments) (planned)
- **UI**: shadcn-inspired + custom football design (Poppins, Football blue #1E40AF, Gold #F59E0B)

## Project structure

```
├── frontend/     # Flutter app + PWA
├── backend/      # Node.js/Express API
├── shared/       # Types + utils
├── docs/
├── .github/workflows/
└── README.md
```

## Quick start

### Backend

```bash
cd backend
cp .env.example .env   # edit with your values
npm run dev            # http://localhost:4000
```

### Frontend

```bash
cd frontend
flutter pub get
flutter run            # or: flutter run -d chrome (web)
```

## MVP phases

1. **Setup & Auth** – Express + MongoDB + JWT, Flutter login/register  
2. **Player Profiles & Rating** – Player model, profile screen, post-match rating  
3. **Teams & Matches** – Team model, team dashboard, player search  
4. **Field Booking** – Field model, Stripe, calendar + booking  
5. **AI Scouting** – Matching algorithm, talent lists, stats dashboard  

## License

MIT
