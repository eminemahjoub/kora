# STADORA – Professional Football Platform

Flutter frontend (mobile/PWA) + Node.js/Express backend. Professional UI/UX inspired by Transfermarkt + Hudl.

## Tech stack

- **Frontend**: Flutter 3.24+ (Android / iOS / Web PWA)
- **Backend**: Node.js 20+ + Express + MongoDB + TypeScript
- **State**: Riverpod 2.5+
- **Services**: Stripe (payments), Firebase (notifications planned)
- **UI**: Poppins, Football blue #1E40AF, Gold #F59E0B, dark #0F172A
- **i18n**: EN / FR / AR (easy_localization)
- **PWA**: manifest + service worker (Flutter web build)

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

**Option A – Docker (no Node 20 needed):**
```bash
# From project root; uses backend/.env (MONGODB_URI, JWT_SECRET)
docker compose up --build
# API: http://localhost:4000
```

**Option B – Local Node 20+:**
```bash
cd backend
cp .env.example .env   # set MONGODB_URI, JWT_SECRET
npm install
npm run dev            # http://localhost:4000
```

### Frontend

```bash
cd frontend
flutter pub get
flutter run            # or: flutter run -d chrome (web)
```

- **Bottom nav**: Home, Teams, Booking, Scouting, Profile.
- **Language**: Profile → language icon → EN / FR / AR.
- **Deploy**: See [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md) (Railway backend, Vercel/Netlify PWA).

## MVP phases (implemented)

1. **Auth** – `/auth/register`, `/auth/login`, `/users/profile`, Flutter login/register/profile  
2. **Player profiles & rating** – Player model, profile + radar stats, post-match rating (Technique/Physique/Mentality/Tactics), AI overall  
3. **Teams & matches** – Team model, team dashboard, player search, add match  
4. **Field booking** – Field model, calendar (table_calendar), book slots, Stripe payment intent ready  
5. **AI scouting** – Matching algorithm (age ±2, position, rating >7.5), talent list, analytics dashboard  

## License

MIT
