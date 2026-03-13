# 🏫 Campus Navigation App

A full-stack campus navigation application built with **Flutter** (frontend) and **Node.js/Express** (backend). Helps students navigate large campuses by integrating Google Maps, custom markers, building search, and route navigation.

---

## 📁 Project Structure

```
Case_Study_Romil/
├── backend/                        # Node.js REST API
│   ├── src/
│   │   ├── server.js               # Express server entry point
│   │   ├── data/mockDatabase.js    # In-memory mock database (8 buildings)
│   │   ├── middleware/auth.js      # JWT authentication middleware
│   │   └── routes/
│   │       ├── auth.js             # Login/register endpoints
│   │       ├── locations.js        # CRUD for campus locations
│   │       └── directions.js       # Walking directions endpoint
│   ├── .env                        # Environment configuration
│   └── package.json
│
└── campus_nav_app/                 # Flutter application
    └── lib/
        ├── main.dart               # App entry point
        ├── config/
        │   ├── router.dart         # go_router configuration
        │   └── theme.dart          # App theme
        ├── core/
        │   ├── models/             # Data models
        │   ├── providers/          # State management (Provider)
        │   ├── services/           # API service layer
        │   └── utils/              # Constants & helpers
        └── features/
            ├── map/                # Map/Home screen
            ├── search/             # Search bar with autocomplete
            ├── building_details/   # Building info bottom sheet/sidebar
            ├── navigation/         # Route navigation screen
            └── admin/              # Admin login & dashboard
```

---

## 🚀 Getting Started

### Prerequisites
- **Node.js** 18+
- **Flutter** 3.11+
- **Google Maps API Key** (optional for MVP — mock data works without it)

### 1. Start the Backend

```bash
cd backend
npm install
npm run dev
```

The API runs at `http://localhost:3000`. Default admin: `admin@campus.edu` / `admin123`

### 2. Run the Flutter App

```bash
cd campus_nav_app
flutter pub get

# Run on web
flutter run -d chrome

# Run on iOS simulator
flutter run -d ios

# Run on Android emulator
flutter run -d android
```

---

## 🔑 No API Key Required

This app uses **OpenStreetMap** tiles via `flutter_map` — completely free, no API key needed. Maps work out of the box on all platforms (Android, iOS, Web).

The backend directions endpoint uses a Haversine-based distance calculator for walking estimates.

---

## 📱 Features

### User-Facing App
| Feature | Description |
|---------|-------------|
| **Interactive Map** | Full-screen Google Map with campus centered view |
| **Custom Markers** | Color-coded markers for different facility types |
| **Search** | Auto-complete search bar for buildings and facilities |
| **Building Details** | Bottom sheet (mobile) / side panel (web) with hours, facilities |
| **Route Navigation** | Walking directions with distance and time estimates |
| **Current Location** | Floating button to re-center on campus |
| **Category Filters** | Filter chips to show specific facility types |

### Admin Panel
| Feature | Description |
|---------|-------------|
| **Login** | JWT-authenticated admin access |
| **Dashboard** | Overview stats and category breakdown |
| **Manage Locations** | Add, edit, delete campus buildings |
| **Responsive** | Navigation rail (web) / bottom nav (mobile) |

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| **Frontend** | Flutter 3.11, Dart |
| **Maps** | flutter_map + OpenStreetMap (free, no API key) |
| **State Management** | Provider |
| **Routing** | go_router |
| **Backend** | Node.js, Express |
| **Auth** | JWT (jsonwebtoken), bcryptjs |
| **Data** | In-memory mock database |

---

## 📡 API Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/health` | No | Health check |
| GET | `/api/locations` | No | List all locations |
| GET | `/api/locations/search?q=` | No | Search locations |
| GET | `/api/locations/:id` | No | Get single location |
| POST | `/api/locations` | Yes | Create location |
| PUT | `/api/locations/:id` | Yes | Update location |
| DELETE | `/api/locations/:id` | Yes | Delete location |
| POST | `/api/auth/login` | No | Admin login |
| POST | `/api/auth/register` | No | Register admin |
| GET | `/api/directions?originLat=&originLng=&destLat=&destLng=` | No | Get walking directions |

---

## 🏗️ Architecture

- **Feature-first folder structure** for scalability
- **Clean separation** of UI, business logic, and data layers
- **Service interfaces** — swap `ApiService` with Firebase/Supabase easily
- **Responsive design** — `LayoutBuilder` adapts UI for mobile vs web
- **go_router** — supports web URLs and deep linking
