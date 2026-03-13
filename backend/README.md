# Backend API - Campus Navigation App

## Setup
```bash
cd backend
npm install
npm run dev
```

## Environment
Create a `.env` file:
```
PORT=3000
JWT_SECRET=your_jwt_secret_here
GOOGLE_MAPS_API_KEY=your_google_maps_api_key_here
```

## API Endpoints

### Auth
- `POST /api/auth/register` - Register admin
- `POST /api/auth/login` - Login admin

### Locations
- `GET /api/locations` - Get all locations
- `GET /api/locations/:id` - Get location by ID
- `GET /api/locations/search?q=query` - Search locations
- `POST /api/locations` - Create location (admin)
- `PUT /api/locations/:id` - Update location (admin)
- `DELETE /api/locations/:id` - Delete location (admin)

### Directions
- `GET /api/directions?originLat=&originLng=&destLat=&destLng=` - Get walking directions
