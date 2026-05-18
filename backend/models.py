from database import Base
from sqlalchemy import Column, Integer, String, DateTime, Float
from datetime import datetime
import json

class Scan(Base):
    __tablename__ = "scans"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer)
    product_name = Column(String, default="")
    ingredients = Column(String)
    items = Column(String, default="{}")  # Store as JSON string
    health_status = Column(String, default="unknown")  # safe, concerning, unknown
    created_at = Column(DateTime, default=datetime.utcnow)

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String)
    email = Column(String, unique=True)
    password = Column(String)
    bio = Column(String, default="")
    profile_picture = Column(String, default="")
    health_score = Column(Float, default=0.0)

class HealthTip(Base):
    __tablename__ = "health_tips"
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String)
    description = Column(String)
    severity = Column(String)
    helpful_count = Column(Integer, default=0)

class Allergen(Base):
    __tablename__ = "allergens"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, unique=True, index=True)  # "milk", "lait", "egg"
    label = Column(String)  # "Milk/Lactose", "Lait/Lactose"
    level = Column(String)  # "high", "medium", "low"
    language = Column(String)  # "en", "fr"
    category = Column(String)  # "dairy", "nuts", "gluten"

class Additive(Base):
    __tablename__ = "additives"
    id = Column(Integer, primary_key=True, index=True)
    code = Column(String, unique=True, index=True)  # "E102", "E211"
    name = Column(String)  # "Tartrazine", "Sodium Benzoate"
    level = Column(String)  # "high", "medium", "low"
    note = Column(String)  # Description détaillée
    category = Column(String)  # "colorant", "preservative"
