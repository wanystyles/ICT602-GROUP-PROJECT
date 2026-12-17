# Paw Rescue — Server-Side Web Admin & PHP + MySQL API

This folder contains the complete **PHP + MySQL** backend and **Admin Web Panel** for the **Paw Rescue (ICT602 Mobile Technology)** project.

## Quick Setup with XAMPP (Windows)

1. **Install & Start XAMPP**
   - Open XAMPP Control Panel and click **Start** on both **Apache** and **MySQL**.

2. **Copy `server/` into `htdocs`**
   - Copy the entire `server/` folder into:
     ```
     C:\xampp\htdocs\paw_rescue\
     ```
   - Make sure `C:\xampp\htdocs\paw_rescue\uploads\` exists and is writable.

3. **Import the MySQL Database**
   - Open `http://localhost/phpmyadmin` in your browser.
   - Click **Import** → choose `server/database/paw_rescue.sql` → click **Go**.
   - This creates the `paw_rescue` database, tables (`users`, `animal_cases`, `shelters`), and sample records.

4. **Open the Admin Web Panel**
   - Visit: **`http://127.0.0.1/paw_rescue/admin/`**
   - Default Admin login:
     - **Username:** `admin`
     - **Password:** `admin123`

5. **Connect the Flutter Mobile App**
   - In the Flutter app, open **Server Settings** (from Login or Profile screen) and enter your server URL:
     - **Flutter Web / Windows:** `http://127.0.0.1/paw_rescue/api`
     - **Android Emulator:** `http://10.0.2.2/paw_rescue/api`
     - **Real Android Phone (same Wi-Fi):** `http://<YOUR_PC_LAN_IP>/paw_rescue/api`
   - Default Mobile User accounts:
     - `idayati` / `password123`
     - `ahmad` / `password123`

## REST API Endpoints
- `GET  /api/health.php` — Check server & MySQL database status
- `POST /api/login.php` — Authenticate mobile user & return live stats
- `POST /api/register.php` — Register a new community rescuer
- `GET  /api/profile.php?user_id=...` — Refresh user report/rescued counts
- `GET  /api/get_cases.php` — Download animal cases (supports `animal_type`, `case_category`, `status`, `date`, `search`)
- `POST /api/create_case.php` — Submit animal report with photo, GPS coordinates, date/time & user-agent
- `POST /api/update_case.php` — Update animal case details/status
- `POST /api/delete_case.php` — Delete animal case & photo
- `GET  /api/shelters.php` — List partner animal shelters
