const { v4: uuidv4 } = require('uuid');

// ── Campuses ────────────────────────────────────────────────────────────────
const campuses = [
  {
    id: 'c1',
    name: 'Delhi Technical University',
    shortName: 'DTU',
    latitude: 28.7501,
    longitude: 77.1177,
    radiusMeters: 800,
    address: 'Shahbad Daulatpur, Main Bawana Road, Delhi 110042',
  },
  {
    id: 'c2',
    name: 'Indian Institute of Technology Delhi',
    shortName: 'IIT Delhi',
    latitude: 28.5459,
    longitude: 77.1926,
    radiusMeters: 1000,
    address: 'Hauz Khas, New Delhi 110016',
  },
  {
    id: 'c3',
    name: 'Jawaharlal Nehru University',
    shortName: 'JNU',
    latitude: 28.5402,
    longitude: 77.1662,
    radiusMeters: 1200,
    address: 'New Mehrauli Road, New Delhi 110067',
  },
  {
    id: 'c4',
    name: 'University of Delhi - North Campus',
    shortName: 'DU North',
    latitude: 28.6889,
    longitude: 77.2099,
    radiusMeters: 900,
    address: 'University Enclave, Delhi 110007',
  },
];

// ── Locations (each linked to a campus) ─────────────────────────────────────
const locations = [
  // DTU locations
  {
    id: '1', campusId: 'c1', name: 'DTU Main Library',
    category: 'library', latitude: 28.7495, longitude: 77.1170,
    description: 'Central library with 3 floors, study rooms, and digital resources.',
    imageUrl: 'https://images.unsplash.com/photo-1568667256549-094345857637?w=400',
    operatingHours: 'Mon-Fri: 8:00 AM - 10:00 PM, Sat: 9:00 AM - 6:00 PM',
    floor: '3 Floors', facilities: ['WiFi', 'Study Rooms', 'Computer Lab', 'Printing'],
  },
  {
    id: '2', campusId: 'c1', name: 'DTU Computer Science Block',
    category: 'academic', latitude: 28.7510, longitude: 77.1185,
    description: 'Houses CS, IT, and Software Engineering departments with smart classrooms.',
    imageUrl: 'https://images.unsplash.com/photo-1562774053-701939374585?w=400',
    operatingHours: 'Mon-Fri: 8:00 AM - 6:00 PM',
    floor: '4 Floors', facilities: ['Labs', 'Lecture Halls', 'Server Room', 'WiFi'],
  },
  {
    id: '3', campusId: 'c1', name: 'DTU Cafeteria',
    category: 'cafeteria', latitude: 28.7498, longitude: 77.1160,
    description: 'Main dining facility with veg and non-veg options.',
    imageUrl: 'https://images.unsplash.com/photo-1567521464027-f127ff144326?w=400',
    operatingHours: 'Mon-Sat: 7:00 AM - 9:00 PM',
    floor: 'Ground Floor', facilities: ['Dining Hall', 'Food Court', 'Juice Bar'],
  },
  {
    id: '4', campusId: 'c1', name: 'DTU Sports Complex',
    category: 'sports', latitude: 28.7485, longitude: 77.1195,
    description: 'Multi-sport facility with gym, pool, and courts.',
    imageUrl: 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400',
    operatingHours: 'Mon-Sun: 6:00 AM - 9:00 PM',
    floor: '2 Floors', facilities: ['Gym', 'Swimming Pool', 'Basketball Court'],
  },
  // IIT Delhi locations
  {
    id: '5', campusId: 'c2', name: 'IIT-D Central Library',
    category: 'library', latitude: 28.5465, longitude: 77.1930,
    description: 'One of the finest technical libraries in India.',
    imageUrl: 'https://images.unsplash.com/photo-1568667256549-094345857637?w=400',
    operatingHours: 'Mon-Sat: 8:00 AM - 11:00 PM',
    floor: '4 Floors', facilities: ['WiFi', 'Digital Archive', 'Study Rooms'],
  },
  {
    id: '6', campusId: 'c2', name: 'IIT-D Bharti Building',
    category: 'academic', latitude: 28.5455, longitude: 77.1918,
    description: 'School of IT and Telecom with research labs.',
    imageUrl: 'https://images.unsplash.com/photo-1497366216548-37526070297c?w=400',
    operatingHours: 'Mon-Fri: 9:00 AM - 6:00 PM',
    floor: '5 Floors', facilities: ['Research Labs', 'Seminar Halls', 'WiFi'],
  },
  {
    id: '7', campusId: 'c2', name: 'IIT-D Rajdhani (Cafeteria)',
    category: 'cafeteria', latitude: 28.5450, longitude: 77.1940,
    description: 'Popular student food court with multiple vendors.',
    imageUrl: 'https://images.unsplash.com/photo-1567521464027-f127ff144326?w=400',
    operatingHours: 'Mon-Sun: 8:00 AM - 10:00 PM',
    floor: 'Ground Floor', facilities: ['Food Court', 'Seating Area'],
  },
  // JNU locations
  {
    id: '8', campusId: 'c3', name: 'JNU Central Library',
    category: 'library', latitude: 28.5410, longitude: 77.1668,
    description: 'Dr. B.R. Ambedkar Central Library with vast collection.',
    imageUrl: 'https://images.unsplash.com/photo-1568667256549-094345857637?w=400',
    operatingHours: 'Mon-Fri: 9:00 AM - 8:00 PM',
    floor: '3 Floors', facilities: ['WiFi', 'Reading Rooms', 'Periodicals'],
  },
  {
    id: '9', campusId: 'c3', name: 'JNU Admin Block',
    category: 'administrative', latitude: 28.5395, longitude: 77.1655,
    description: 'Administrative offices and Vice Chancellor office.',
    imageUrl: 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?w=400',
    operatingHours: 'Mon-Fri: 9:00 AM - 5:00 PM',
    floor: '3 Floors', facilities: ['Reception', 'Meeting Rooms'],
  },
  // DU North Campus locations
  {
    id: '10', campusId: 'c4', name: 'DU Science Centre',
    category: 'academic', latitude: 28.6895, longitude: 77.2105,
    description: 'Physics, Chemistry and Maths departments.',
    imageUrl: 'https://images.unsplash.com/photo-1562774053-701939374585?w=400',
    operatingHours: 'Mon-Fri: 8:00 AM - 5:00 PM',
    floor: '4 Floors', facilities: ['Labs', 'Lecture Halls'],
  },
  {
    id: '11', campusId: 'c4', name: 'DU Health Center',
    category: 'health', latitude: 28.6880, longitude: 77.2090,
    description: 'On-campus clinic for students and staff.',
    imageUrl: 'https://images.unsplash.com/photo-1519494026892-80bbd2d6fd0d?w=400',
    operatingHours: 'Mon-Sat: 8:00 AM - 6:00 PM',
    floor: '2 Floors', facilities: ['Consultation', 'Pharmacy', 'Emergency'],
  },
];

// ── Users (admin + marker roles) ────────────────────────────────────────────
const users = [
  {
    id: '1',
    email: 'admin@campus.edu',
    password: '$2a$10$placeholder_will_be_set_on_init',
    name: 'Super Admin',
    role: 'admin',        // admin: full access to all campuses
    campusId: null,
  },
  {
    id: '2',
    email: 'marker@dtu.edu',
    password: '$2a$10$placeholder_will_be_set_on_init',
    name: 'DTU Marker',
    role: 'marker',       // marker: can only manage locations in their campus
    campusId: 'c1',
  },
];

// ── Haversine distance helper (meters) ──────────────────────────────────────
function haversineDistance(lat1, lng1, lat2, lng2) {
  const R = 6371e3;
  const toRad = (d) => (d * Math.PI) / 180;
  const dLat = toRad(lat2 - lat1);
  const dLng = toRad(lng2 - lng1);
  const a = Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLng / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

// ── Data Access Methods ─────────────────────────────────────────────────────
const db = {
  // ── Campuses ──────────────────────────────────────────────────────────
  getAllCampuses: () => [...campuses],

  getCampusById: (id) => campuses.find((c) => c.id === id) || null,

  searchCampuses: (query) => {
    const q = query.toLowerCase();
    return campuses.filter(
      (c) =>
        c.name.toLowerCase().includes(q) ||
        c.shortName.toLowerCase().includes(q) ||
        c.address.toLowerCase().includes(q)
    );
  },

  addCampus: (data) => {
    const campus = { id: uuidv4(), ...data };
    campuses.push(campus);
    return campus;
  },

  // ── Locations ─────────────────────────────────────────────────────────
  getAllLocations: () => [...locations],

  getLocationsByCampus: (campusId) =>
    locations.filter((loc) => loc.campusId === campusId),

  getLocationById: (id) => locations.find((loc) => loc.id === id) || null,

  searchLocations: (query, campusId) => {
    const q = query.toLowerCase();
    let results = locations.filter(
      (loc) =>
        loc.name.toLowerCase().includes(q) ||
        loc.category.toLowerCase().includes(q) ||
        loc.description.toLowerCase().includes(q)
    );
    if (campusId) {
      results = results.filter((loc) => loc.campusId === campusId);
    }
    return results;
  },

  addLocation: (locationData) => {
    const newLocation = { id: uuidv4(), ...locationData };
    locations.push(newLocation);
    return newLocation;
  },

  updateLocation: (id, updates) => {
    const index = locations.findIndex((loc) => loc.id === id);
    if (index === -1) return null;
    locations[index] = { ...locations[index], ...updates, id };
    return locations[index];
  },

  deleteLocation: (id) => {
    const index = locations.findIndex((loc) => loc.id === id);
    if (index === -1) return false;
    locations.splice(index, 1);
    return true;
  },

  // Check if coordinates are within a campus boundary
  isWithinCampus: (campusId, lat, lng) => {
    const campus = campuses.find((c) => c.id === campusId);
    if (!campus) return false;
    const dist = haversineDistance(campus.latitude, campus.longitude, lat, lng);
    return dist <= campus.radiusMeters;
  },

  // ── Users ─────────────────────────────────────────────────────────────
  getUserByEmail: (email) => users.find((u) => u.email === email) || null,

  getUserById: (id) => users.find((u) => u.id === id) || null,

  addUser: (userData) => {
    const newUser = { id: uuidv4(), ...userData };
    users.push(newUser);
    return newUser;
  },

  // Legacy aliases for backward compatibility
  getAdminByEmail: (email) => {
    const user = users.find((u) => u.email === email);
    return user || null;
  },

  addAdmin: (adminData) => {
    const newUser = { id: uuidv4(), role: 'admin', campusId: null, ...adminData };
    users.push(newUser);
    return newUser;
  },
};

module.exports = db;
