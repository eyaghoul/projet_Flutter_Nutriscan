from typing import List, Dict

ALLERGENS_DB = {
    "milk": {"level": "high", "label": "Milk/Lactose"},
    "lait": {"level": "high", "label": "Lait/Lactose"},
    "lactose": {"level": "high", "label": "Lactose"},
    "egg": {"level": "high", "label": "Eggs"},
    "oeuf": {"level": "high", "label": "Œufs"},
    "peanut": {"level": "high", "label": "Peanuts"},
    "arachide": {"level": "high", "label": "Arachides"},
    "soy": {"level": "medium", "label": "Soy"},
    "soja": {"level": "medium", "label": "Soja"},
    "wheat": {"level": "medium", "label": "Wheat/Gluten"},
    "blé": {"level": "medium", "label": "Blé/Gluten"},
    "ble": {"level": "medium", "label": "Blé/Gluten"},
    "nuts": {"level": "high", "label": "Tree Nuts"},
    "noix": {"level": "high", "label": "Fruits à coque"},
    "gluten": {"level": "medium", "label": "Gluten"},
    "shellfish": {"level": "high", "label": "Shellfish"},
}

ADDITIVES_DB = {
    "E102": {"name": "Tartrazine", "level": "high", "note": "Synthetic yellow dye"},
    "E110": {"name": "Sunset Yellow", "level": "high", "note": "Synthetic orange dye"},
    "E129": {"name": "Allura Red", "level": "high", "note": "Synthetic red dye"},
    "E211": {"name": "Sodium Benzoate", "level": "high", "note": "Preservative"},
    "E250": {"name": "Sodium Nitrite", "level": "high", "note": "Processed meat preservative"},
    "E621": {"name": "MSG", "level": "medium", "note": "Flavor enhancer"},
    "E951": {"name": "Aspartame", "level": "medium", "note": "Artificial sweetener"},
    "E330": {"name": "Citric Acid", "level": "low", "note": "Safe acidity regulator"},
    "E440": {"name": "Pectin", "level": "low", "note": "Fruit-based thickener"},
}

class RiskEngine:
    @staticmethod
    def analyze(extracted_text: str, ner_results: Dict = None) -> Dict:
        text_lower = extracted_text.lower()
        found_allergens = []
        found_additives = []
        
        # Utiliser les résultats NER si disponibles
        if ner_results and "entities" in ner_results:
            ner_allergens = ner_results["entities"].get("allergens", [])
            ner_additives = ner_results["entities"].get("additives", [])
            
            # Enrichir avec les données détaillées de notre base
            for allergen in ner_allergens:
                if allergen in ALLERGENS_DB:
                    data = ALLERGENS_DB[allergen]
                    found_allergens.append({
                        "id": allergen,
                        "label": data["label"],
                        "level": data["level"],
                        "source": "NER"
                    })
            
            for additive in ner_additives:
                if additive in ADDITIVES_DB:
                    data = ADDITIVES_DB[additive]
                    found_additives.append({
                        "id": additive,
                        "name": data["name"],
                        "level": data["level"],
                        "note": data["note"],
                        "source": "NER"
                    })
        
        # Fallback: recherche par mots-clés si NER n'a rien trouvé
        if not found_allergens:
            for key, data in ALLERGENS_DB.items():
                if key in text_lower:
                    found_allergens.append({
                        "id": key,
                        "label": data["label"],
                        "level": data["level"],
                        "source": "keyword_matching"
                    })
        
        # Recherche E-numbers avec regex (toujours faire)
        import re
        e_numbers = re.findall(r'E\s?\d{3,4}', extracted_text.upper())
        for e in e_numbers:
            e_clean = e.replace(" ", "")
            if e_clean in ADDITIVES_DB:
                data = ADDITIVES_DB[e_clean]
                # Éviter les doublons
                if not any(add["id"] == e_clean for add in found_additives):
                    found_additives.append({
                        "id": e_clean,
                        "name": data["name"],
                        "level": data["level"],
                        "note": data["note"],
                        "source": "regex"
                    })
            else:
                # E-number inconnu
                if not any(add["id"] == e_clean for add in found_additives):
                    found_additives.append({
                        "id": e_clean,
                        "name": f"Additive {e_clean}",
                        "level": "medium",
                        "note": "Additif non classifié",
                        "source": "regex"
                    })

        # Calcul du score de risque amélioré
        score = 0
        for a in found_allergens:
            score += 3 if a["level"] == "high" else 2
        for ad in found_additives:
            score += 3 if ad["level"] == "high" else (2 if ad["level"] == "medium" else 1)

        if score >= 5:
            risk_level = "high"
        elif score >= 2:
            risk_level = "medium"
        else:
            risk_level = "low"

        return {
            "risk_level": risk_level,
            "score": score,
            "allergens": found_allergens,
            "additives": found_additives,
            "analysis_methods": {
                "ner_used": ner_results is not None,
                "keyword_matching": True,
                "regex_patterns": True
            }
        }
