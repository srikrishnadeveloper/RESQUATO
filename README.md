# RESQUATO 🚗⛽

A comprehensive Flutter mobile application that provides on-demand vehicle services including fuel delivery, roadside assistance, and vehicle service booking. RESQUATO connects users with service providers to solve vehicle-related problems efficiently.

**Live demo:** [resquato.appwrite.network](https://resquato.appwrite.network) — credential-free demo-mode build running in the browser.

## 🌟 Features

### Core Services
- **🛞 Fuel Delivery**: Order fuel to be delivered directly to your location
- **🔧 Road Service**: Request roadside assistance for vehicle breakdowns
- **📅 Book Service**: Schedule vehicle maintenance and repair services
- **🤖 AI Chatbot**: Get instant help and guidance for vehicle-related issues
- **📊 Status Tracking**: Real-time tracking of all your service requests

### Key Capabilities
- **📍 GPS Location Integration**: Automatic location detection and address fetching
- **👤 User Authentication**: Login and registration flows with an explicit credential-free demo mode
- **💾 Real-time Data**: Live status updates using Supabase real-time subscriptions
- **📱 Cross-platform**: Built with Flutter for iOS and Android
- **🔒 Supabase Backend**: Real-time data infrastructure, with production credential migration documented below

## 🏗️ Architecture

### Frontend
- **Framework**: Flutter (Dart)
- **State Management**: StatefulWidget with setState
- **Navigation**: adaptive bottom navigation on compact screens and an extended navigation rail on desktop-width web/tablet layouts
- **UI/UX**: Material 3 with a custom asphalt-and-rescue-orange visual system

### Backend & Services
- **Database**: Supabase (PostgreSQL)
- **Authentication**: Custom username/password system
- **Real-time Updates**: Supabase real-time subscriptions
- **AI Integration**: Google Gemini API for chatbot functionality
- **Location Services**: Geolocator and Geocoding packages

### Data Tables
- `user_credentials`: User login information
- `fuel_requests`: Fuel delivery orders
- `road_service_requests`: Roadside assistance requests
- `book_service_requests`: Vehicle service bookings
- `status_updates`: Real-time status tracking


## Screenshot/demo web build

For UI review without a Supabase project, build the explicit demo mode:

```bash
flutter build web --dart-define=RESQUATO_DEMO=true
```

The demo build skips Supabase initialization and signs in only with the local `demo / demo` account. Fuel, road-service and booking submissions are simulated in memory for the active browser session, detailed status updates appear on the status tab, and the support chat uses clearly labeled offline guidance when no Gemini key is configured. Demo request evidence is not written to browser storage; reload, demo logout or the status tab's `Clear demo trail` action resets user-created updates to the built-in sample trail. The post-sign-in workflows use a compact guided roadside-intake shell: location/service/contact details are grouped, setup actions are secondary, final dispatch actions are primary, and submissions move the user toward the status trail. It is intended for screenshots, workflow review and responsive design review; leave `RESQUATO_DEMO` unset for real authentication and data persistence.

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (^3.7.2)
- Dart SDK
- Android Studio / Xcode for device testing
- Supabase account
- Google API key for Gemini AI

### Environment Setup
1. **Supabase Configuration**:
   ```bash
   export SUPABASE_URL="your_supabase_url"
   export SUPABASE_ANON_KEY="your_supabase_anon_key"
   ```

2. **Google AI API**:
   ```bash
   export GOOGLE_API_KEY="your_google_api_key"
   ```

### Installation
```bash
# Clone the repository
git clone https://github.com/srikrishnadeveloper/RESQUATO.git
cd RESQUATO

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Database Setup
Create the following tables in your Supabase database:

```sql
-- User credentials table
CREATE TABLE user_credentials (
  id SERIAL PRIMARY KEY,
  username TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Fuel requests table
CREATE TABLE fuel_requests (
  id SERIAL PRIMARY KEY,
  username TEXT NOT NULL,
  location_text TEXT,
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  fuel_type TEXT,
  fuel_quantity DOUBLE PRECISION,
  payment_amount DOUBLE PRECISION,
  custom_message TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Road service requests table
CREATE TABLE roadside_requests (
  id SERIAL PRIMARY KEY,
  username TEXT NOT NULL,
  location_text TEXT,
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  vehicle_type TEXT,
  problem_category TEXT,
  custom_message TEXT,
  contact_number TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Book service requests table
CREATE TABLE service_bookings (
  id SERIAL PRIMARY KEY,
  username TEXT NOT NULL,
  location_text TEXT,
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  vehicle_type TEXT,
  preferred_date DATE,
  preferred_time_slot TEXT,
  custom_message TEXT,
  contact_number TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Status updates table
CREATE TABLE status_updates (
  id SERIAL PRIMARY KEY,
  username TEXT NOT NULL,
  service_type TEXT,
  status TEXT,
  status_message TEXT,
  updated_at TIMESTAMP DEFAULT NOW()
);
```

## 📱 App Structure

```
lib/
├── main.dart                    # App entry point and navigation
└── screens/
    ├── login_page.dart         # User authentication
    ├── registration_page.dart  # New user registration
    ├── fuel_delivery_page.dart # Fuel ordering interface
    ├── road_service_page.dart  # Roadside assistance
    ├── book_service_page.dart  # Service scheduling
    ├── chatbot_page.dart       # AI-powered support
    └── status_page.dart        # Request tracking
```

## 🔧 Key Dependencies

```yaml
dependencies:
  flutter: sdk
  supabase_flutter: ^2.5.3    # Backend and real-time data
  geolocator: ^14.0.0         # GPS location services
  geocoding: ^3.0.0           # Address resolution
  permission_handler: ^12.0.0  # Device permissions
  http: ^1.4.0                # API communication
  intl: ^0.18.0               # Date formatting
```

## 🛡️ Security Considerations

⚠️ **Important Security Notes**:
- Passwords are currently stored in plain text (development only)
- Environment variables should be used for API keys, but a compile-time `GOOGLE_API_KEY` is still visible to web clients; production Gemini access should move behind a server-side proxy
- Implement proper authentication for production
- Production status realtime is user-filtered in the client as data minimization, but that is **not** authorization; real roadside/location data must not be used until Supabase Auth plus Row Level Security enforce per-user access in Postgres
- Input validation and sanitization are partially implemented and should be enforced server-side as well
- Use HTTPS for all communications

## 🚧 Development Status

This is a development version of RESQUATO with the following limitations:
- Plain text password storage (needs encryption)
- Missing production-grade error handling
- Production authentication and authorization migration still pending; client-side username filters are not a privacy boundary for real user data

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request



## 📞 Support

For technical support or feature requests, use the in-app chatbot or contact the development team through the EMAIL: srikrishnawebdeveloper@gmail.com 
