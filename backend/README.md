# NutriScan Backend Setup

## Prerequisites
- Python 3.8+
- Tesseract OCR installed on your system

## Installation

1. **Install dependencies**:
```bash
pip install -r requirements.txt
```

2. **Initialize database and seed data**:
```bash
python setup.py
```

3. **Run the server**:
```bash
python main.py
```

The API will be available at `http://localhost:8000`

## API Endpoints

### Authentication
- `POST /register` - Register new user
- `POST /login` - Login user

### Profile
- `GET /api/users/profile?user_id={id}` - Get user profile with stats

### Health Tips
- `GET /api/health-tips` - Get all health tips
- `POST /api/health-tips/{tip_id}/helpful` - Mark tip as helpful

### Scanning
- `POST /scan` - Upload image for OCR and analysis
- `GET /history` - Get scan history
- `DELETE /history/{scan_id}` - Delete a scan

## Notes
- Passwords are hashed using bcrypt
- All user data is stored in SQLite database (scans.db)
- CORS is enabled for all origins
