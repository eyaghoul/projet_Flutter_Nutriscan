# How Backend Connects to Database

## Quick Answer
The backend uses **SQLAlchemy ORM** to connect to a **SQLite database** file called `scans.db`. The connection is established in `backend/database.py` using the `create_engine()` function.

---

## Backend Database Connection Flow

```
backend/main.py
    ↓
backend/database.py (creates connection)
    ↓
SQLAlchemy Engine (connection pool)
    ↓
SQLite Database (scans.db file)
```

---

## File: `backend/database.py` - THE CONNECTION FILE

**Location:** `c:\Users\eyagh\projet_flutterV1\backend\database.py`

```python
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, declarative_base

# 1. DATABASE URL - Points to SQLite file
DATABASE_URL = "sqlite:///./scans.db"
#              ↑
#              SQLite database file in current directory

# 2. CREATE ENGINE - Establishes connection pool
engine = create_engine(
    DATABASE_URL, 
    connect_args={"check_same_thread": False}
    #              ↑
    #              Allows multiple threads to access database
)

# 3. CREATE SESSION FACTORY - Creates database sessions
SessionLocal = sessionmaker(
    bind=engine, 
    autoflush=False, 
    autocommit=False
)

# 4. CREATE BASE CLASS - For ORM models
Base = declarative_base()
```

**What each line does:**

| Line | Purpose |
|------|---------|
| `DATABASE_URL = "sqlite:///./scans.db"` | Points to SQLite database file |
| `engine = create_engine(DATABASE_URL)` | Creates connection pool to database |
| `SessionLocal = sessionmaker(bind=engine)` | Factory to create database sessions |
| `Base = declarative_base()` | Base class for all database models |

---

## File: `backend/models.py` - DATABASE SCHEMA

**Location:** `c:\Users\eyagh\projet_flutterV1\backend\models.py`

```python
from database import Base
from sqlalchemy import Column, Integer, String, DateTime, Float
from datetime import datetime

# Define User table
class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String)
    email = Column(String, unique=True)
    password = Column(String)
    bio = Column(String, default="")
    profile_picture = Column(String, default="")
    health_score = Column(Float, default=0.0)

# Define Scan table
class Scan(Base):
    __tablename__ = "scans"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer)
    product_name = Column(String, default="")
    ingredients = Column(String)
    items = Column(String, default="{}")  # JSON data
    health_status = Column(String, default="unknown")
    created_at = Column(DateTime, default=datetime.utcnow)

# Define HealthTip table
class HealthTip(Base):
    __tablename__ = "health_tips"
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String)
    description = Column(String)
    severity = Column(String)
    helpful_count = Column(Integer, default=0)
```

**What this does:**
- Defines database tables using Python classes
- SQLAlchemy converts these to SQL CREATE TABLE statements
- Each class = one table
- Each Column = one column in the table

---

## File: `backend/main.py` - USING THE CONNECTION

**Location:** `c:\Users\eyagh\projet_flutterV1\backend\main.py`

```python
from fastapi import FastAPI, Depends
from sqlalchemy.orm import Session
from database import Base, engine, SessionLocal
from models import User, Scan, HealthTip

# 1. CREATE TABLES
Base.metadata.create_all(bind=engine)
#                        ↑
#                        Creates all tables defined in models.py

# 2. CREATE FASTAPI APP
app = FastAPI()

# 3. DEPENDENCY INJECTION - Get database session
def get_db():
    db = SessionLocal()  # ← Create session
    try:
        yield db
    finally:
        db.close()  # ← Close session

# 4. USE DATABASE IN ENDPOINTS
@app.post("/login")
def login(req: LoginRequest, db: Session = Depends(get_db)):
    #                                       ↑
    #                                       Injects database session
    
    # Query database
    user = db.query(User).filter(User.email == req.email).first()
    
    if not user or user.password != req.password:
        raise HTTPException(status_code=401, detail="Invalid credentials")
    
    return {"user_id": user.id, "name": user.name}

@app.post("/scan")
async def scan_image(file: UploadFile, user_id: int, db: Session = Depends(get_db)):
    # Process image
    text = extract_text(file_path)
    analysis = RiskEngine.analyze(text)
    
    # Save to database
    new_scan = Scan(
        user_id=user_id,
        product_name="Unknown",
        ingredients=text,
        items=json.dumps(analysis),
        health_status="safe" if analysis.get("risk_level") == "low" else "concerning"
    )
    db.add(new_scan)      # ← Add to session
    db.commit()           # ← Save to database
    db.refresh(new_scan)  # ← Refresh object with ID
    
    return {"id": new_scan.id, "analysis": analysis}

@app.get("/api/statistics")
def get_statistics(user_id: int, db: Session = Depends(get_db)):
    # Query database
    scans = db.query(Scan).filter(Scan.user_id == user_id).all()
    
    total_scans = len(scans)
    healthy_scans = sum(1 for s in scans if s.health_status == "safe")
    health_score = (healthy_scans / total_scans * 100) if total_scans > 0 else 0
    
    return {
        "total_scans": total_scans,
        "healthy_scans": healthy_scans,
        "health_score": round(health_score, 1)
    }
```

---

## Database Connection Sequence

```
1. STARTUP
   ↓
2. main.py imports database.py
   ↓
3. database.py creates engine
   └─> engine = create_engine("sqlite:///./scans.db")
       └─> Connects to scans.db file
   ↓
4. main.py creates tables
   └─> Base.metadata.create_all(bind=engine)
       └─> Creates User, Scan, HealthTip tables
   ↓
5. READY FOR REQUESTS
   ↓
6. User makes request (e.g., POST /login)
   ↓
7. FastAPI calls get_db()
   └─> db = SessionLocal()
       └─> Creates new database session
   ↓
8. Endpoint receives db session
   └─> Queries database
   └─> Modifies data
   └─> Commits changes
   ↓
9. get_db() closes session
   └─> db.close()
```

---

## SQLAlchemy ORM Explained

**ORM = Object-Relational Mapping**

It converts between:
- **Python objects** (what developers write)
- **SQL queries** (what database understands)

### Example: Creating a User

**Without ORM (raw SQL):**
```sql
INSERT INTO users (name, email, password) 
VALUES ('John', 'john@example.com', '123456');
```

**With SQLAlchemy ORM:**
```python
user = User(name='John', email='john@example.com', password='123456')
db.add(user)
db.commit()
```

SQLAlchemy automatically converts the Python object to SQL!

---

## Database File Location

```
c:\Users\eyagh\projet_flutterV1\
├── backend/
│   ├── database.py          ← Connection setup
│   ├── models.py            ← Table definitions
│   ├── main.py              ← API endpoints
│   └── scans.db             ← ⭐ ACTUAL DATABASE FILE
│       └── Contains:
│           ├── users table
│           ├── scans table
│           ├── health_tips table
│           ├── allergens table
│           └── additives table
```

The `scans.db` file is a SQLite database file that stores all the data.

---

## Database Operations

### **CREATE (Insert)**
```python
new_scan = Scan(user_id=123, ingredients="Gluten, milk")
db.add(new_scan)
db.commit()
```

### **READ (Query)**
```python
scans = db.query(Scan).filter(Scan.user_id == 123).all()
user = db.query(User).filter(User.email == "john@example.com").first()
```

### **UPDATE (Modify)**
```python
user = db.query(User).filter(User.id == 123).first()
user.health_score = 85.5
db.commit()
```

### **DELETE (Remove)**
```python
scan = db.query(Scan).filter(Scan.id == 42).first()
db.delete(scan)
db.commit()
```

---

## Connection Parameters Explained

```python
engine = create_engine(
    DATABASE_URL,
    connect_args={"check_same_thread": False}
)
```

| Parameter | Value | Meaning |
|-----------|-------|---------|
| `DATABASE_URL` | `"sqlite:///./scans.db"` | Path to database file |
| `check_same_thread` | `False` | Allow multiple threads (FastAPI uses threads) |

---

## Session Management

```python
def get_db():
    db = SessionLocal()  # ← Create session
    try:
        yield db         # ← Provide to endpoint
    finally:
        db.close()       # ← Always close
```

**Why this pattern?**
- Creates new session for each request
- Ensures session is closed after request
- Prevents connection leaks
- Thread-safe

---

## Summary: Backend Database Connection

| Component | File | Purpose |
|-----------|------|---------|
| **Connection** | `database.py` | Creates engine and session factory |
| **Schema** | `models.py` | Defines tables and columns |
| **API** | `main.py` | Uses database in endpoints |
| **Database** | `scans.db` | Actual SQLite file storing data |

---

---

# Did We Use Shared Preferences?

## Answer: NO ❌

**Shared Preferences is NOT used in this project.**

### What is Shared Preferences?

Shared Preferences is a Flutter library for storing **small key-value data** on the device locally:
- User preferences (theme, language)
- Simple settings
- Small amounts of data

### What We Use Instead

We use **Riverpod** for state management:

```dart
// ✅ We use Riverpod (in-memory state)
final userProvider = StateNotifierProvider<UserNotifier, UserState>(...);

// ❌ We DON'T use Shared Preferences
// (would be: final prefs = await SharedPreferences.getInstance();)
```

### Why Not Shared Preferences?

1. **Data is on backend** - All data (users, scans) is stored in backend database
2. **Riverpod is sufficient** - Manages app state during session
3. **No persistent local storage needed** - Data comes from backend API
4. **Stateless design** - App fetches data from backend each time

### What We Store in Riverpod

```dart
// User info (from backend)
final userProvider = StateNotifierProvider<UserNotifier, UserState>(
  (ref) => UserNotifier(),
);

// Scan results (from backend)
final scannerProvider = StateNotifierProvider<ScannerNotifier, ScanState>(
  (ref) => ScannerNotifier(ref),
);

// Auth state (login status)
final authProvider = StateNotifierProvider<AuthNotifier, bool>(
  (ref) => AuthNotifier(),
);
```

### Dependency Check

Looking at `pubspec.yaml`:

```yaml
dependencies:
  flutter_riverpod: ^2.5.1   # ✅ We use this
  flutter_secure_storage: ^9.2.2  # For secure storage (not used)
  # NO shared_preferences dependency
```

**Conclusion:** We use **Riverpod** for state management, NOT Shared Preferences.

---

## Architecture Summary

```
FRONTEND (Flutter)
├── Riverpod (in-memory state)
│   ├── userProvider (user info)
│   ├── authProvider (login status)
│   └── scannerProvider (scan results)
└── Dio (HTTP client)
    ↓
BACKEND (FastAPI)
├── main.py (API endpoints)
├── database.py (connection)
├── models.py (schema)
└── scans.db (SQLite database)
    ├── users table
    ├── scans table
    ├── health_tips table
    ├── allergens table
    └── additives table
```

**Data Flow:**
1. User logs in → Frontend sends credentials via Dio
2. Backend validates → Queries database
3. Backend returns user_id → Frontend stores in Riverpod
4. User scans product → Frontend sends image via Dio
5. Backend analyzes → Saves to database
6. Backend returns results → Frontend displays

All data is stored on the **backend database**, not on the device. 🎯
