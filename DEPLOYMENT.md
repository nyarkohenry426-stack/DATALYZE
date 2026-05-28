# Datalyze — Complete Deployment Guide

---

## 🚀 Quick Start (Local)

### Windows
```
Double-click  start.bat
```

### Mac / Linux
```bash
chmod +x start.sh && ./start.sh
```

Then open **http://localhost:5173** in your browser.

---

## 📱 PWA — Add to iPhone / Android

1. Deploy Datalyze to any public URL (see deployment options below)
2. Open the URL in **Safari** (iPhone) or **Chrome** (Android)
3. Tap **Share → Add to Home Screen** (iPhone) or **⋮ → Add to Home Screen** (Android)
4. The app installs with its own icon — works like a native app

---

## 🖥️ Desktop App (Electron)

### Prerequisites
- Node.js 18+
- Python 3.10+ (installed at system level)

### Build Steps

```bash
# 1. Build frontend first
cd frontend && npm run build && cd ..

# 2. Install Electron dependencies
cd electron && npm install

# 3. Run in dev mode (needs backend running separately)
npm start

# 4. Build installer for your platform
npm run build:win    # Windows .exe installer
npm run build:mac    # macOS .dmg
npm run build:linux  # Linux .AppImage
```

The installer is output to `electron/dist/`.

### First-time backend setup (for packaged app)
The packaged app includes the backend code. When installed, it expects Python 3.10+ at the system level. Run once before first launch:

```bash
cd <install-dir>/resources/backend
python -m venv venv
pip install -r requirements.txt pandasql
```

---

## ☁️ Cloud Deployment

### Option A — Railway (Recommended, Free Tier Available)

1. Push your code to GitHub
2. Go to [railway.app](https://railway.app) → New Project → Deploy from GitHub
3. Select the `backend` folder as the root
4. Add environment variables:
   ```
   SECRET_KEY         = (generate random 32+ char string)
   JWT_SECRET_KEY     = (generate different random string)
   DATABASE_URL       = (Railway PostgreSQL plugin URL — auto-filled)
   ```
5. Railway auto-builds from `Dockerfile`

**Frontend on Vercel:**
1. Go to [vercel.com](https://vercel.com) → New Project → Import frontend folder
2. Set build command: `npm run build`
3. Set output directory: `dist`
4. Add environment variable:
   ```
   VITE_API_URL = https://your-railway-app.up.railway.app/api
   ```

### Option B — Render (Free Tier)

**Backend:**
1. New Web Service → Connect GitHub repo
2. Root directory: `backend`
3. Build command: `pip install -r requirements.txt pandasql gunicorn`
4. Start command: `gunicorn --bind 0.0.0.0:$PORT 'app:create_app()'`
5. Add environment variables (same as Railway above)

**Frontend:** Same as Vercel above.

### Option C — Docker Compose (Self-Hosted VPS)

```bash
# 1. Clone repo on your server
git clone <your-repo> && cd datalyze

# 2. Create production env file
cp backend/.env.production backend/.env
nano backend/.env     # Fill in SECRET_KEY, JWT_SECRET_KEY

# 3. Build frontend
cd frontend && npm install && npm run build && cd ..

# 4. Launch everything
docker-compose up -d

# App available at http://your-server-ip
```

---

## 🔐 First Admin Account

After first launch, the first registered user has the `analyst` role.

**To make yourself admin:**

```bash
# Option 1 — via SQLite (local)
cd backend
python3 -c "
from app import create_app
from models import db, User
app = create_app()
with app.app_context():
    u = User.query.filter_by(email='your@email.com').first()
    u.role = 'admin'
    db.session.commit()
    print('Done —', u.full_name, 'is now admin')
"

# Option 2 — via PostgreSQL (production)
# Run the same script with DATABASE_URL set to your PostgreSQL URL
```

Once you're admin, you can create and manage all other users from the **Admin Panel** in the app.

---

## 🔑 Environment Variables Reference

| Variable | Required | Description |
|---|---|---|
| `SECRET_KEY` | ✅ | Flask session signing key |
| `JWT_SECRET_KEY` | ✅ | JWT token signing key |
| `DATABASE_URL` | ✅ | SQLAlchemy DB connection string |
| `ENCRYPT_KEY` | ⬜ | Fernet key for DB connector passwords |
| `PORT` | ⬜ | Backend port (default: 5000) |

**Generate secure keys:**
```bash
python3 -c "import secrets; print(secrets.token_urlsafe(48))"
```

---

## 🏗️ Architecture

```
Browser / Electron
       │
       ▼
React (Vite + Tailwind)  ──── Nginx (production) ────▶  Flask API
       │                                                      │
       │  JWT auth on every request                           │
       │                                                  SQLAlchemy
       │                                                      │
       └──────────────────────────────────────────────── SQLite / PostgreSQL
```

---

## 📂 File Structure

```
datalyze/
├── backend/
│   ├── app.py                  Main Flask app factory
│   ├── models.py               User + UploadedFile models
│   ├── connectors_models.py    DB/API/Manual dataset models
│   ├── requirements.txt
│   ├── Dockerfile
│   └── routes/
│       ├── auth.py             Login, signup, profile
│       ├── files.py            Upload, sheet data, delete
│       ├── query.py            SQL on uploaded files
│       ├── analysis.py         Formulas, trends, flags, compare
│       ├── export.py           Excel, PDF, Word, PPTX
│       ├── dashboards.py       Saved dashboard CRUD
│       ├── connectors.py       DB / API / Manual data sources
│       └── admin.py            User management, stats
│
├── frontend/
│   ├── src/
│   │   ├── pages/              18 React pages
│   │   ├── components/         Sidebar, DataTable, SummaryStats, FileUpload
│   │   ├── context/            AuthContext (JWT)
│   │   └── services/api.js     All API calls
│   ├── public/
│   │   ├── manifest.json       PWA manifest
│   │   ├── sw.js               Service worker
│   │   └── icon-*.png          App icons
│   ├── Dockerfile
│   └── nginx.conf
│
├── electron/
│   ├── src/main.js             Main process (starts Flask + window)
│   ├── src/preload.js          Secure renderer bridge
│   └── package.json            electron-builder config
│
├── start.bat                   Windows one-click launcher
├── start.sh                    Mac/Linux one-click launcher
├── docker-compose.yml
├── railway.toml
└── README.md
```

---

## 🧩 Feature Summary

| Feature | Status |
|---|---|
| Signup / Login / JWT auth | ✅ |
| File upload (Excel, CSV) + multi-sheet | ✅ |
| Data preview table — sortable, searchable, paginated | ✅ |
| Column summary statistics | ✅ |
| 18 Excel-style formulas (SUM, IF, VLOOKUP, ZSCORE…) | ✅ |
| Trend analysis + moving average + growth rate | ✅ |
| Flag & Rules engine | ✅ |
| Column comparison + grouped aggregation | ✅ |
| Interactive charts — Bar, Line, Pie, Scatter, Radar | ✅ |
| Saved dashboards (multi-widget) | ✅ |
| Export — Excel, PDF, Word, PowerPoint | ✅ |
| SQL query on uploaded files (pandasql) | ✅ |
| PostgreSQL / MySQL / SQLite connector | ✅ |
| REST API connector (Bearer, API Key, Basic auth) | ✅ |
| Manual data entry with schema builder | ✅ |
| PWA — installable on iPhone & Android | ✅ |
| Electron desktop app (Windows, Mac, Linux) | ✅ |
| Admin panel — user management, roles, stats | ✅ |
| Docker + docker-compose deployment | ✅ |
| Railway / Render / Vercel deployment guides | ✅ |
