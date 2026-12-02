# 📜 UmrahaGo Chat History & Technical Reference Summary

## 📌 Executive Summary & Architecture Overview
- **Project Location**: `C:\Users\ISAQ\StudioProjects\UmrahaGo`
- **Backend Target Environments**:
  - **Python Flask API** on Port 5000 (`http://10.0.2.2:5000` / `http://localhost:5000` / `http://192.168.1.5:5000`)
  - **Legacy XAMPP PHP API** on Port 8080 (`http://localhost:8080/umrahago_api`)
  - **Production cPanel VPS** (`https://api.umrahago.com`)
- **Database**: MySQL (`umrahago_db`) on Port 3306 with 11 relational tables (`users`, `agencies`, `packages`, `package_itineraries`, `ziyarat_perks`, `enquiries`, `bookings`, `agent_dashboard_metrics`, `state_views`, `monthly_booking_trends`, `agent_analytics`).

---

## 🔑 Key Features & Technical Topics Covered

### 1. Database `agency_id` Auto-Incrementation & Multi-Tenancy
- **Auto-Increment Primary Key**: In `umrahago_db.agencies`, the `id` column is configured as `AUTO_INCREMENT`.
  - Agency #1 ➔ `id = 1` (*e.g., Al-Hidayah Travels*)
  - Agency #2 ➔ `id = 2` (*e.g., Al-Bait Universal*)
  - Agency #3 ➔ `id = 3`
- **Multi-Tenant Data Isolation**: When travel agents query or post packages, leads, or bookings, queries filter by `WHERE agency_id = %s`, ensuring each travel agent sees **ONLY** their own agency data.

---

### 2. Media & Live Market Publishing (Step 4 of Create Package)
- **Dynamic Agency Name Pre-filling**: Updated `CreatePackageScreen` (`lib/agent/screens/create_package_screen.dart`) so Step 4 automatically pre-fills the "Publishing Travel Agency" field with the logged-in agent's agency name (`widget.userData?['agency_name']` or `widget.userData?['full_name']`).
- **Data Propagation**: Updated `AgentDashboardScreen` and `AgentPackagesScreen` to pass `widget.userData` when opening `CreatePackageScreen`.

---

### 3. Backend `assets/` Directory & Image Helper Integration
- **Server Asset Storage**: Uploaded image assets are stored in subdirectories inside `umrahago_backend/assets/`:
  - `/assets/profiles/`: Profile pictures & agency logos
  - `/assets/packages/`: Package cover photos
  - `/assets/makkah/`: Makkah hotel posters
  - `/assets/madinah/`: Madinah hotel posters
- **`ApiService.getImageUrl(String? path)`**: Helper method in `lib/services/api_service.dart` that resolves relative paths (*e.g., `/assets/profiles/user_1.jpg`*) into complete accessible HTTP URLs (`http://10.0.2.2:5000/assets/profiles/user_1.jpg`).

---

### 4. Pilgrim User Requirements Validation
Validated the 5 Pilgrim User screens against `umrahago_db` and Flask routes:
1. **Profile Screen**: User avatar, Name, Mobile, Email, City/State, Password (hashed securely via `pbkdf2:sha256`). Supported via `GET` & `PUT /api/auth/profile`.
2. **Home Screen**: Top deal cards (`destination_type = Umrah/Baghdad`) & Featured packages (`category = Premium` / verified agents).
3. **Packages Screen**: Pre-filtered by pilgrim's departure city (`departure_city = user.city`).
4. **Package Details Screen**: Detailed package view + `POST /api/enquiries` (Lead submission) + `POST /api/bookings` (Seat locking transaction).
5. **Bookings Screen**: Filtered by user mobile into `Upcoming`, `Completed`, and `Cancelled` tabs via `GET /api/bookings?mobile=<user_mobile>`.

---

### 5. Profile Image Upload, Storage & Re-Login Fetch Lifecycle

#### 📥 Save Phase (Upload)
1. **Device Selection**: User picks a photo via `image_picker` (Camera/Gallery).
2. **HTTP Multipart Request**: Flutter calls `ApiService.uploadProfileAvatar(File imageFile)`, sending `POST /api/auth/upload-avatar` with `Authorization: Bearer <token>`.
3. **Real File Saved on Hard Disk**: Flask receives the file and saves it to:
   `C:\xampp\htdocs\umrahago_backend\assets\profiles\user_1_1710000000.jpg`
4. **Relative Path Saved in Database**: MySQL updates `umrahago_db.users`:
   `logo_url = '/assets/profiles/user_1_1710000000.jpg'`

#### 📤 Fetch Phase (Re-Login)
1. **API Profile Fetch**: When the user logs in or launches the app, `POST /api/auth/login` or `GET /api/auth/profile` returns:
   ```json
   {
     "user": {
       "id": 1,
       "full_name": "Mohammed Farooq",
       "logo_url": "/assets/profiles/user_1_1710000000.jpg"
     }
   }
   ```
2. **URL Resolution**: `ApiService.getImageUrl(user['logo_url'])` converts the relative path to:
   `http://10.0.2.2:5000/assets/profiles/user_1_1710000000.jpg`
3. **Display**: Flutter renders the image on `ProfileScreen` & `UmrahAppBar` using `Image.network(url)`.

---

## 🛠️ Python Flask Backend Code Reference

### `app.py` (Static Assets Serving Route):
```python
from flask import send_from_directory

@app.route('/assets/<path:filename>')
def serve_assets(filename):
    assets_dir = os.path.join(app.root_path, 'assets')
    return send_from_directory(assets_dir, filename)
```

### `routes/auth.py` (`POST /api/auth/upload-avatar` Endpoint):
```python
@auth_bp.route('/upload-avatar', methods=['POST'])
@token_required
def upload_avatar():
    if 'avatar' not in request.files:
        return jsonify({"success": False, "message": "No file provided"}), 400

    file = request.files['avatar']
    if file.filename == '':
        return jsonify({"success": False, "message": "No file selected"}), 400

    user_id = request.current_user['user_id']
    profiles_dir = os.path.join(current_app.root_path, 'assets', 'profiles')
    os.makedirs(profiles_dir, exist_ok=True)

    filename = f"user_{user_id}_{int(datetime.now().timestamp())}.jpg"
    file.save(os.path.join(profiles_dir, filename))

    relative_url = f"/assets/profiles/{filename}"

    connection = get_db_connection()
    if connection:
        cursor = connection.cursor()
        cursor.execute("UPDATE users SET logo_url = %s WHERE id = %s", (relative_url, user_id))
        connection.commit()
        cursor.close()
        connection.close()

    return jsonify({
        "success": True,
        "message": "Avatar uploaded successfully",
        "image_url": relative_url
    }), 200
```
