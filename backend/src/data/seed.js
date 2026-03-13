/**
 * Seed script — run with: npm run seed
 * Populates the MongoDB database with sample campuses, locations, and users.
 */
require('dotenv').config();
const mongoose = require('mongoose');
const Campus = require('../models/Campus');
const Location = require('../models/Location');
const User = require('../models/User');

const MONGODB_URI = process.env.MONGODB_URI || 'mongodb://localhost:27017/campus_navigation';

const campusesData = [
  {
    name: 'Delhi Technical University',
    shortName: 'DTU',
    latitude: 28.7501, longitude: 77.1177,
    radiusMeters: 800,
    address: 'Shahbad Daulatpur, Main Bawana Road, Delhi 110042',
  },
  {
    name: 'Indian Institute of Technology Delhi',
    shortName: 'IIT Delhi',
    latitude: 28.5459, longitude: 77.1926,
    radiusMeters: 1000,
    address: 'Hauz Khas, New Delhi 110016',
  },
  {
    name: 'Jawaharlal Nehru University',
    shortName: 'JNU',
    latitude: 28.5402, longitude: 77.1662,
    radiusMeters: 1200,
    address: 'New Mehrauli Road, New Delhi 110067',
  },
  {
    name: 'University of Delhi - North Campus',
    shortName: 'DU North',
    latitude: 28.6889, longitude: 77.2099,
    radiusMeters: 900,
    address: 'University Enclave, Delhi 110007',
  },
];

// Locations keyed by campus shortName
const locationsData = {
  'DTU': [
    { name: 'DTU Main Library', category: 'library', latitude: 28.7495, longitude: 77.1170,
      description: 'Central library with 3 floors, study rooms, and digital resources.',
      imageUrl: 'https://images.unsplash.com/photo-1568667256549-094345857637?w=400',
      operatingHours: 'Mon-Fri: 8:00 AM - 10:00 PM, Sat: 9:00 AM - 6:00 PM',
      floor: '3 Floors', facilities: ['WiFi', 'Study Rooms', 'Computer Lab', 'Printing'] },
    { name: 'DTU Computer Science Block', category: 'academic', latitude: 28.7510, longitude: 77.1185,
      description: 'Houses CS, IT, and Software Engineering departments with smart classrooms.',
      imageUrl: 'https://images.unsplash.com/photo-1562774053-701939374585?w=400',
      operatingHours: 'Mon-Fri: 8:00 AM - 6:00 PM',
      floor: '4 Floors', facilities: ['Labs', 'Lecture Halls', 'Server Room', 'WiFi'] },
    { name: 'DTU Cafeteria', category: 'cafeteria', latitude: 28.7498, longitude: 77.1160,
      description: 'Main dining facility with veg and non-veg options.',
      imageUrl: 'https://images.unsplash.com/photo-1567521464027-f127ff144326?w=400',
      operatingHours: 'Mon-Sat: 7:00 AM - 9:00 PM',
      floor: 'Ground Floor', facilities: ['Dining Hall', 'Food Court', 'Juice Bar'] },
    { name: 'DTU Sports Complex', category: 'sports', latitude: 28.7485, longitude: 77.1195,
      description: 'Multi-sport facility with gym, pool, and courts.',
      imageUrl: 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400',
      operatingHours: 'Mon-Sun: 6:00 AM - 9:00 PM',
      floor: '2 Floors', facilities: ['Gym', 'Swimming Pool', 'Basketball Court'] },
    { name: 'DTU Admin Block', category: 'administrative', latitude: 28.7505, longitude: 77.1175,
      description: 'Administrative offices, Dean and registrar offices.',
      imageUrl: 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?w=400',
      operatingHours: 'Mon-Fri: 9:00 AM - 5:00 PM',
      floor: '3 Floors', facilities: ['Reception', 'Meeting Rooms', 'Conference Hall'] },
  ],
  'IIT Delhi': [
    { name: 'IIT-D Central Library', category: 'library', latitude: 28.5465, longitude: 77.1930,
      description: 'One of the finest technical libraries in India.',
      imageUrl: 'https://images.unsplash.com/photo-1568667256549-094345857637?w=400',
      operatingHours: 'Mon-Sat: 8:00 AM - 11:00 PM',
      floor: '4 Floors', facilities: ['WiFi', 'Digital Archive', 'Study Rooms'] },
    { name: 'IIT-D Bharti Building', category: 'academic', latitude: 28.5455, longitude: 77.1918,
      description: 'School of IT and Telecom with research labs.',
      imageUrl: 'https://images.unsplash.com/photo-1497366216548-37526070297c?w=400',
      operatingHours: 'Mon-Fri: 9:00 AM - 6:00 PM',
      floor: '5 Floors', facilities: ['Research Labs', 'Seminar Halls', 'WiFi'] },
    { name: 'IIT-D Rajdhani (Cafeteria)', category: 'cafeteria', latitude: 28.5450, longitude: 77.1940,
      description: 'Popular student food court with multiple vendors.',
      imageUrl: 'https://images.unsplash.com/photo-1567521464027-f127ff144326?w=400',
      operatingHours: 'Mon-Sun: 8:00 AM - 10:00 PM',
      floor: 'Ground Floor', facilities: ['Food Court', 'Seating Area'] },
    { name: 'IIT-D Hospital', category: 'health', latitude: 28.5470, longitude: 77.1935,
      description: 'Campus hospital with OPD and emergency services.',
      imageUrl: 'https://images.unsplash.com/photo-1519494026892-80bbd2d6fd0d?w=400',
      operatingHours: 'Mon-Sat: 8:00 AM - 8:00 PM, Emergency: 24/7',
      floor: '2 Floors', facilities: ['OPD', 'Pharmacy', 'Emergency'] },
  ],
  'JNU': [
    { name: 'JNU Central Library', category: 'library', latitude: 28.5410, longitude: 77.1668,
      description: 'Dr. B.R. Ambedkar Central Library with vast collection.',
      imageUrl: 'https://images.unsplash.com/photo-1568667256549-094345857637?w=400',
      operatingHours: 'Mon-Fri: 9:00 AM - 8:00 PM',
      floor: '3 Floors', facilities: ['WiFi', 'Reading Rooms', 'Periodicals'] },
    { name: 'JNU Admin Block', category: 'administrative', latitude: 28.5395, longitude: 77.1655,
      description: 'Administrative offices and Vice Chancellor office.',
      imageUrl: 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?w=400',
      operatingHours: 'Mon-Fri: 9:00 AM - 5:00 PM',
      floor: '3 Floors', facilities: ['Reception', 'Meeting Rooms'] },
    { name: 'JNU School of Languages', category: 'academic', latitude: 28.5408, longitude: 77.1672,
      description: 'Centre for linguistics, foreign languages, and literature.',
      imageUrl: 'https://images.unsplash.com/photo-1562774053-701939374585?w=400',
      operatingHours: 'Mon-Fri: 9:00 AM - 5:00 PM',
      floor: '4 Floors', facilities: ['Classrooms', 'Language Lab', 'Faculty Offices'] },
  ],
  'DU North': [
    { name: 'DU Science Centre', category: 'academic', latitude: 28.6895, longitude: 77.2105,
      description: 'Physics, Chemistry and Maths departments.',
      imageUrl: 'https://images.unsplash.com/photo-1562774053-701939374585?w=400',
      operatingHours: 'Mon-Fri: 8:00 AM - 5:00 PM',
      floor: '4 Floors', facilities: ['Labs', 'Lecture Halls'] },
    { name: 'DU Health Center', category: 'health', latitude: 28.6880, longitude: 77.2090,
      description: 'On-campus clinic for students and staff.',
      imageUrl: 'https://images.unsplash.com/photo-1519494026892-80bbd2d6fd0d?w=400',
      operatingHours: 'Mon-Sat: 8:00 AM - 6:00 PM',
      floor: '2 Floors', facilities: ['Consultation', 'Pharmacy', 'Emergency'] },
    { name: 'DU Arts Faculty', category: 'academic', latitude: 28.6892, longitude: 77.2095,
      description: 'Faculty of Arts with multiple departments.',
      imageUrl: 'https://images.unsplash.com/photo-1497366216548-37526070297c?w=400',
      operatingHours: 'Mon-Fri: 8:00 AM - 5:00 PM',
      floor: '3 Floors', facilities: ['Classrooms', 'Seminar Hall', 'Library'] },
  ],
};

async function seed() {
  try {
    await mongoose.connect(MONGODB_URI);
    console.log('Connected to MongoDB');

    // Clear existing data
    await Campus.deleteMany({});
    await Location.deleteMany({});
    await User.deleteMany({});
    console.log('Cleared existing data');

    // Insert campuses
    const campuses = await Campus.insertMany(campusesData);
    console.log(`Inserted ${campuses.length} campuses`);

    // Build campus lookup by shortName
    const campusMap = {};
    for (const c of campuses) {
      campusMap[c.shortName] = c._id;
    }

    // Insert locations with campusId references
    let totalLocs = 0;
    for (const [shortName, locs] of Object.entries(locationsData)) {
      const campusId = campusMap[shortName];
      if (!campusId) continue;
      const withCampus = locs.map((l) => ({ ...l, campusId }));
      await Location.insertMany(withCampus);
      totalLocs += locs.length;
    }
    console.log(`Inserted ${totalLocs} locations`);

    // Insert users
    const dtuId = campusMap['DTU'];
    const admin = new User({ email: 'admin@campus.edu', password: 'admin123', name: 'Super Admin', role: 'admin', campusId: null });
    const marker = new User({ email: 'marker@dtu.edu', password: 'marker123', name: 'DTU Marker', role: 'marker', campusId: dtuId });
    await admin.save();
    await marker.save();
    console.log('Inserted 2 users (admin + marker)');

    console.log('\n✅ Seed complete!');
    console.log('🔑 Admin:  admin@campus.edu / admin123');
    console.log('📌 Marker: marker@dtu.edu / marker123 (DTU only)\n');

    process.exit(0);
  } catch (err) {
    console.error('Seed error:', err);
    process.exit(1);
  }
}

seed();
