from fastapi import FastAPI, UploadFile, File, Depends, HTTPException
from pydantic import BaseModel
import shutil
import uuid
import json
from datetime import datetime, timedelta

from database import Base, engine, SessionLocal
from models import Scan, User, HealthTip
from ocr import extract_text
from ner import analyze_text
from risk_engine import RiskEngine
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session

Base.metadata.drop_all(bind=engine)
Base.metadata.create_all(bind=engine)

app = FastAPI(title="NutriScan API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

class RegisterRequest(BaseModel):
    name: str
    email: str
    password: str

class LoginRequest(BaseModel):
    email: str
    password: str

@app.post("/register")
def register(req: RegisterRequest, db: Session = Depends(get_db)):
    existing = db.query(User).filter(User.email == req.email).first()
    if existing:
        raise HTTPException(status_code=400, detail="Email already registered")
    
    user = User(name=req.name, email=req.email, password=req.password)
    db.add(user)
    db.commit()
    db.refresh(user)
    return {"message": "Registered successfully", "user_id": user.id}

@app.post("/login")
def login(req: LoginRequest, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.email == req.email).first()
    if not user or user.password != req.password:
        raise HTTPException(status_code=401, detail="Invalid email or password")
    return {"message": "Login successful", "user_id": user.id, "name": user.name, "email": user.email}

@app.get("/api/users/profile")
def get_profile(user_id: int, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    
    total_scans = db.query(Scan).filter(Scan.user_id == user_id).count()
    healthy_scans = db.query(Scan).filter(Scan.user_id == user_id).all()
    healthy_count = sum(1 for s in healthy_scans if s.health_status == "safe")
    
    return {
        "id": user.id,
        "name": user.name,
        "email": user.email,
        "bio": user.bio or "",
        "profile_picture": user.profile_picture or "",
        "total_scans": total_scans,
        "healthy_scans": healthy_count,
        "health_score": user.health_score or 0.0
    }

@app.get("/api/health-tips")
def get_health_tips(db: Session = Depends(get_db)):
    tips = db.query(HealthTip).all()
    return [{"id": t.id, "title": t.title, "description": t.description, "severity": t.severity, "helpful_count": t.helpful_count} for t in tips]

@app.post("/api/health-tips/{tip_id}/helpful")
def mark_helpful(tip_id: int, db: Session = Depends(get_db)):
    tip = db.query(HealthTip).filter(HealthTip.id == tip_id).first()
    if not tip:
        raise HTTPException(status_code=404, detail="Tip not found")
    tip.helpful_count += 1
    db.commit()
    return {"message": "Marked as helpful"}

@app.get("/")
def home():
    return {"status": "online", "message": "NutriScan API"}

@app.post("/scan")
async def scan_image(file: UploadFile = File(...), user_id: int = None, product_name: str = "", db: Session = Depends(get_db)):
    file_path = f"temp_{uuid.uuid4()}.png"
    try:
        with open(file_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)
        
        text = extract_text(file_path)
        if not text.strip():
            raise HTTPException(status_code=400, detail="No text detected in image")
        
        ner_results = analyze_text(text)
        analysis = RiskEngine.analyze(text, ner_results)
        
        final_analysis = {
            **analysis,
            "ner_entities": ner_results["entities"],
            "ner_method": ner_results["method"]
        }
        
        health_status = "safe" if analysis.get("risk_level") == "low" else "concerning"
        
        new_scan = Scan(
            user_id=user_id,
            product_name=product_name or "Unknown",
            ingredients=text,
            items=json.dumps(analysis),
            health_status=health_status
        )
        db.add(new_scan)
        db.commit()
        db.refresh(new_scan)
        return {"id": new_scan.id, "text": text, "analysis": analysis}
    except HTTPException as e:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Scan failed: {str(e)}")

@app.get("/api/statistics")
def get_statistics(user_id: int, db: Session = Depends(get_db)):
    scans = db.query(Scan).filter(Scan.user_id == user_id).all()
    total_scans = len(scans)
    healthy_scans = sum(1 for s in scans if s.health_status == "safe")
    health_score = (healthy_scans / total_scans * 100) if total_scans > 0 else 0
    
    scan_streak = 0
    if scans:
        scans_sorted = sorted(scans, key=lambda x: x.created_at, reverse=True)
        today = datetime.utcnow().date()
        for i, scan in enumerate(scans_sorted):
            expected_date = today - timedelta(days=i)
            if scan.created_at.date() == expected_date:
                scan_streak += 1
            else:
                break
    
    return {
        "total_scans": total_scans,
        "healthy_scans": healthy_scans,
        "health_score": round(health_score, 1),
        "scan_streak": scan_streak
    }

@app.get("/api/scans")
def get_scans(user_id: int, page: int = 1, page_size: int = 20, db: Session = Depends(get_db)):
    skip = (page - 1) * page_size
    scans = db.query(Scan).filter(Scan.user_id == user_id).order_by(Scan.created_at.desc()).offset(skip).limit(page_size).all()
    total = db.query(Scan).filter(Scan.user_id == user_id).count()
    
    return {
        "scans": [
            {
                "id": s.id,
                "product_name": s.product_name,
                "ingredients": s.ingredients,
                "items": json.loads(s.items) if s.items else {},
                "health_status": s.health_status,
                "created_at": s.created_at.isoformat()
            }
            for s in scans
        ],
        "total": total,
        "page": page,
        "page_size": page_size
    }

@app.get("/history")
def get_history(user_id: int = None, db: Session = Depends(get_db)):
    if user_id:
        scans = db.query(Scan).filter(Scan.user_id == user_id).order_by(Scan.id.desc()).all()
    else:
        scans = db.query(Scan).order_by(Scan.id.desc()).all()
    return [{"id": s.id, "text": s.ingredients, "analysis": json.loads(s.items) if s.items else {}} for s in scans]

@app.delete("/history/{scan_id}")
def delete_scan(scan_id: int, db: Session = Depends(get_db)):
    scan = db.query(Scan).filter(Scan.id == scan_id).first()
    if not scan:
        raise HTTPException(status_code=404, detail="Scan not found")
    db.delete(scan)
    db.commit()
    return {"message": "Deleted successfully"}

def seed_health_tips():
    db = SessionLocal()
    tips = [
        {"title": "Sleep", "description": "Get 7-9 hours of quality sleep daily", "severity": "low"},
        {"title": "Meditation", "description": "Practice mindfulness for mental clarity", "severity": "low"},
        {"title": "Medication", "description": "Take prescribed medications on time", "severity": "low"},
        {"title": "Exercise", "description": "Move for 30 minutes every day", "severity": "low"},
        {"title": "Support", "description": "Connect with friends and family", "severity": "low"},
        {"title": "Diet", "description": "Eat balanced meals with whole foods", "severity": "low"},
    ]
    for tip_data in tips:
        existing = db.query(HealthTip).filter(HealthTip.title == tip_data["title"]).first()
        if not existing:
            tip = HealthTip(**tip_data)
            db.add(tip)
    db.commit()
    db.close()

seed_health_tips()
