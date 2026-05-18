from database import SessionLocal
from models import HealthTip

db = SessionLocal()

tips = [
    {"title": "E102 (Tartrazine)", "description": "Yellow dye linked to hyperactivity in children", "severity": "high"},
    {"title": "E129 (Allura Red)", "description": "Red dye that may cause behavioral issues", "severity": "high"},
    {"title": "E250 (Sodium Nitrite)", "description": "Preservative in processed meats, potentially harmful", "severity": "high"},
    {"title": "E621 (MSG)", "description": "Flavor enhancer that may cause headaches", "severity": "medium"},
    {"title": "Milk & Lactose", "description": "Can cause digestive issues in lactose-intolerant individuals", "severity": "high"},
    {"title": "Peanuts & Nuts", "description": "Can trigger severe allergic reactions", "severity": "high"},
    {"title": "Gluten", "description": "Problematic for celiac disease sufferers", "severity": "medium"},
    {"title": "Soy", "description": "Common allergen found in processed foods", "severity": "medium"},
    {"title": "Read Labels Carefully", "description": "Always check ingredient lists for allergens", "severity": "low"},
    {"title": "Choose Natural", "description": "Look for natural alternatives when possible", "severity": "low"},
]

for tip_data in tips:
    existing = db.query(HealthTip).filter(HealthTip.title == tip_data["title"]).first()
    if not existing:
        tip = HealthTip(**tip_data)
        db.add(tip)

db.commit()
print("Health tips seeded successfully!")
