# Paw Rescue — Crowdsourced Stray Animal Reporting & Rescue Monitoring System

**Course:** ICT602 Mobile Technology (Group Project)

Paw Rescue is a full-stack Flutter mobile application paired with a PHP + MySQL server-side Admin Web Panel designed to help community members report stray and distressed animals in real time and assist rescuers in monitoring rescue progress.

## Development Team
1. **MUHAMMAD FARIS AIMAN BIN RAIEE** (`2024409966`) — Flutter UI, Authentication, Profile & About
2. **NUR SYAZWANI BINTI ZAINOR** (`2024207102`) — GPS Location, Rescue Map & Case Reporting
3. **NURUL SYAZWANI ROSLI** (`2024409782`) — Server-Side Web Admin Panel & MySQL Database
4. **ANIS NATASYA BINTI MOHAMAD NASIR** (`2023466258`) — System Integration, Testing & Documentation

## Features

### Flutter Mobile Application (`lib/`)
- **User Login, Registration & Session Persistence** (`SharedPreferences` + PHP/MySQL REST API)
- **Home Screen** with real-name greeting, live GPS coordinates, mini-map preview, and recent nearby cases
- **Interactive Rescue Map** powered by OpenStreetMap (`flutter_map`) with live GPS location (`geolocator`), category-specific & status-coded markers (`New`, `Rescue in Progress`, `Rescued`), filter sheet, legend, and live server refresh
- **Animal Case Details Screen** showing animal type, category, reporter, description, status, GPS coordinates, timestamp, and uploaded photo
- **Report Animal Case Submission** with automatic GPS coordinates, date/time, device User-Agent, and camera/gallery photo upload (`image_picker`)
- **Profile Page** with user details, live Total Reports & Animals Rescued stats, runtime Server Connection settings, and Logout
- **About Page** with app details, team information, copyright notice, and clickable GitHub URL
- **Custom Theme, App Title Bar & Unique App Icon**

### Server-Side Web Admin Panel & REST API (`server/`)
- **Admin Dashboard** (`server/admin/index.php`) — Total Users, Total Reports, Open Cases, Animals Rescued, and Recent Reports
- **Manage Reports** (`server/admin/reports.php`) — Lists username, date/time, User-Agent, animal type, category, description, photo, GPS coordinates, and status with Search & Filter (animal type, category, date, status)
- **Complete Admin CRUD** — Create (`create_report.php`), Read & Photo Preview (`report_details.php`), Update details/status, and Delete (synced live with the mobile app map)
- **Shelter & Rescue Center Management** (`server/admin/shelters.php`)
- **MySQL Database Schema & Seed Data** (`server/database/paw_rescue.sql`)

## Getting Started

### 1. Server-Side Setup (Laragon / XAMPP)
1. Copy the `server/` folder to `C:\laragon\www\paw_rescue\` (or `C:\xampp\htdocs\paw_rescue\`).
2. Start Apache/Nginx and MySQL.
3. Import `server/database/paw_rescue.sql` into MySQL (via SQLyog, HeidiSQL, or phpMyAdmin).
4. Open the Admin Panel at `http://127.0.0.1/paw_rescue/admin/` (`admin` / `admin123`).

### 2. Flutter App Setup
```bash
flutter pub get
flutter run
```
Default mobile demo accounts:
- `idayati` / `password123`
- `ahmad` / `password123`
