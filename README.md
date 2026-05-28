# Datalyze — Data Analysis Application

A full-stack data analysis web application supporting Excel/CSV upload, interactive visualisations, SQL querying, and column-level statistics.

---

## Project Structure

```
datalyze/
├── backend/          ← Python / Flask API
│   ├── app.py
│   ├── models.py
│   ├── requirements.txt
│   ├── .env.example
│   └── routes/
│       ├── auth.py
│       ├── files.py
│       └── query.py
└── frontend/         ← React / Vite / Tailwind
    ├── src/
    │   ├── pages/
    │   ├── components/
    │   ├── context/
    │   └── services/
    └── package.json
```

---

## Setup — Backend

### Requirements
- Python 3.10+
- pip

### Steps

```bash
cd backend

# 1. Create virtual environment
python -m venv venv
source venv/bin/activate        # Windows: venv\Scripts\activate

# 2. Install dependencies
pip install -r requirements.txt
pip install pandasql

# 3. Configure environment
cp .env.example .env
# Edit .env and set strong SECRET_KEY and JWT_SECRET_KEY

# 4. Run
python app.py
```

Backend runs at: http://localhost:5000

---

## Setup — Frontend

### Requirements
- Node.js 18+

### Steps

```bash
cd frontend

# 1. Install dependencies
npm install

# 2. Run dev server
npm run dev
```

Frontend runs at: http://localhost:5173

### Build for Production

```bash
npm run build
# Outputs to frontend/dist/
```

---

## Environment Variables (.env)

| Variable | Description | Default |
|---|---|---|
| `SECRET_KEY` | Flask secret key | (change this!) |
| `JWT_SECRET_KEY` | JWT signing key | (change this!) |
| `DATABASE_URL` | SQLAlchemy DB URL | `sqlite:///datalyze.db` |

To use PostgreSQL: `DATABASE_URL=postgresql://user:pass@localhost/datalyze`

---

## Features — Phase 1

| Feature | Status |
|---|---|
| User Signup & Login (JWT) | ✅ |
| Password strength validation | ✅ |
| Dashboard with KPI cards | ✅ |
| Upload Excel (XLS, XLSX) & CSV | ✅ |
| Multi-sheet Excel support | ✅ |
| Data preview table (paginated, sortable, searchable) | ✅ |
| Column summary statistics (min, max, mean, median, std, nulls) | ✅ |
| Bar, Line, Pie, Scatter charts | ✅ |
| SQL query interface (pandasql) | ✅ |
| My Files manager | ✅ |
| Profile & password settings | ✅ |

---

## Roadmap — Upcoming Phases

- **Phase 2** — Formula builder, trend analysis, ratio calculations, flags
- **Phase 3** — Saved dashboards, drill-downs, advanced filters
- **Phase 4** — Export to Excel, PDF, Word, PowerPoint
- **Phase 5** — SQL database connector, REST API sources
- **Phase 6** — Electron desktop app wrapper

---

## API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| POST | `/api/auth/signup` | Create account |
| POST | `/api/auth/login` | Login |
| GET | `/api/auth/me` | Get current user |
| PUT | `/api/auth/profile` | Update name |
| PUT | `/api/auth/password` | Change password |
| POST | `/api/upload` | Upload file |
| GET | `/api/files` | List user's files |
| GET | `/api/files/:id/sheet` | Get sheet data |
| DELETE | `/api/files/:id` | Delete file |
| POST | `/api/query` | Run SQL query |

---

## Security Notes

- All API routes (except login/signup) require a valid JWT Bearer token
- Passwords are hashed with bcrypt (salt rounds: 12)
- Files are stored with UUID names, not original filenames
- Each user can only access their own files
- Change `SECRET_KEY` and `JWT_SECRET_KEY` before deploying
