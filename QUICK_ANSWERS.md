# Quick Answers to Your Questions

## Question 1: How does the backend connect to the database?

### Answer:
The backend uses **SQLAlchemy ORM** to connect to a **SQLite database** file.

**Connection Flow:**
```
backend/database.py
    ↓
create_engine("sqlite:///./scans.db")
    ↓
SQLAlchemy Engine (connection pool)
    ↓
scans.db (SQLite file)
```

**Key File:** `backend/database.py`
```python
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, declarative_base

DATABASE_URL = "sqlite:///./scans.db"  # ← Points to database file

engine = create_engine(DATABASE_URL)   # ← Creates connection

SessionLocal = sessionmaker(bind=engine)  # ← Creates sessions

Base = declarative_base()  # ← Base class for models
```

**How it works:**
1. `create_engine()` creates a connection pool to SQLite
2. `SessionLocal()` creates database sessions for each request
3. `Base` is used to define database tables in `models.py`
4. Each endpoint gets a session via `Depends(get_db)`

**Database Tables:**
- `users` - User accounts
- `scans` - Scan history
- `health_tips` - Health tips
- `allergens` - Allergen database
- `additives` - Additive database

---

## Question 2: Did we use Shared Preferences?

### Answer: NO ❌

**We use Riverpod instead.**

### What is Shared Preferences?
- Flutter library for storing small data locally on device
- Used for: preferences, settings, small amounts of data
- Example: `SharedPreferences.getInstance()`

### What We Use Instead
**Riverpod** - In-memory state management

```dart
// ✅ We use Riverpod
final userProvider = StateNotifierProvider<UserNotifier, UserState>(...);
final authProvider = StateNotifierProvider<AuthNotifier, bool>(...);
final scannerProvider = StateNotifierProvider<ScannerNotifier, ScanState>(...);

// ❌ We DON'T use Shared Preferences
```

### Why Not Shared Preferences?

| Reason | Explanation |
|--------|-------------|
| **Data on backend** | All data (users, scans) stored in backend database |
| **Riverpod sufficient** | Manages app state during session |
| **No local storage needed** | Data fetched from backend API |
| **Stateless design** | App doesn't need persistent local data |

### What We Store in Riverpod

```dart
// User info (from backend)
userProvider
  └─ userId, name, email

// Auth state (login status)
authProvider
  └─ isLoggedIn (true/false)

// Scan results (from backend)
scannerProvider
  └─ imageBytes, result, loading, error
```

### Dependency Check

```yaml
# pubspec.yaml
dependencies:
  flutter_riverpod: ^2.5.1   # ✅ We use this
  flutter_secure_storage: ^9.2.2  # For secure storage (not used)
  # NO shared_preferences dependency
```

**Conclusion:** We use **Riverpod** for state management, NOT Shared Preferences.

---

## Question 3: Error Fixed ✅

**Error:** `Error when reading 'lib/pages/login_page.dart': Le fichier spécifié est introuvable.`

**Cause:** `login_page.dart` was missing from `lib/pages/`

**Solution:** Recreated `lib/pages/login_page.dart` with complete login functionality

**Status:** ✅ FIXED - No more errors

---

## Architecture Summary

```
┌─────────────────────────────────────────────────────────────┐
│                    FLUTTER FRONTEND                         │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  Riverpod (In-Memory State)                                │
│  ├─ userProvider (user info)                               │
│  ├─ authProvider (login status)                            │
│  └─ scannerProvider (scan results)                         │
│                                                              │
│  Dio (HTTP Client)                                         │
│  └─ Sends requests to backend                             │
│                                                              │
└─────────────────────────────────────────────────────────────┘
                          ↓ HTTP
┌─────────────────────────────────────────────────────────────┐
│                    FASTAPI BACKEND                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  main.py (API Endpoints)                                   │
│  ├─ /login                                                 │
│  ├─ /register                                              │
│  ├─ /scan                                                  │
│  └─ /api/statistics                                        │
│                                                              │
│  database.py (Connection)                                  │
│  └─ create_engine("sqlite:///./scans.db")                 │
│                                                              │
│  models.py (Schema)                                        │
│  ├─ User table                                             │
│  ├─ Scan table                                             │
│  ├─ HealthTip table                                        │
│  ├─ Allergen table                                         │
│  └─ Additive table                                         │
│                                                              │
│  scans.db (SQLite Database)                               │
│  └─ Stores all data                                        │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

---

## Key Files

### Frontend
- `lib/core/api_client.dart` - HTTP communication
- `lib/provider/*.dart` - State management (Riverpod)
- `lib/pages/*.dart` - UI pages

### Backend
- `backend/database.py` - Database connection
- `backend/models.py` - Database schema
- `backend/main.py` - API endpoints
- `backend/scans.db` - SQLite database file

---

## Data Flow Example: User Login

```
1. User enters email & password
   ↓
2. login_page.dart calls api.login()
   ↓
3. Dio sends HTTP request
   POST http://localhost:8000/login
   {email: "user@example.com", password: "123456"}
   ↓
4. main.py receives request
   ↓
5. database.py creates session
   ↓
6. models.py queries User table
   ↓
7. Validates credentials
   ↓
8. Returns response
   {user_id: 123, name: "John", email: "user@example.com"}
   ↓
9. Frontend receives response
   ↓
10. Updates Riverpod providers
    ├─ authProvider = true
    └─ userProvider = {userId: 123, name: "John"}
    ↓
11. Navigates to home page
```

---

## Summary

| Question | Answer |
|----------|--------|
| **How does backend connect to database?** | SQLAlchemy ORM → SQLite file (`scans.db`) |
| **Did we use Shared Preferences?** | NO - We use Riverpod instead |
| **Error fixed?** | YES - Recreated `login_page.dart` |

All set! 🎯
