import spacy
from spacy.matcher import Matcher

nlp = spacy.load("en_core_web_sm")
matcher = Matcher(nlp.vocab)

ALLERGENS = {
    "milk", "lactose", "casein", "whey", "dairy",
    "egg", "albumin", "eggs",
    "soy", "soya", "soybean", "soja",
    "peanut", "peanuts", "nut", "nuts", "almond", "cashew", "walnut",
    "gluten", "wheat", "barley", "rye", "oat",
    "fish", "shellfish", "crab", "shrimp", "seafood",
    "lait", "lactosérum", "lactose",
    "oeuf", "œuf", "blanc d'oeuf", "oeufs", "œufs",
    "soja",
    "arachide", "cacahuète", "noix", "amande", "noisette",
    "blé", "ble", "orge", "seigle", "avoine",
    "poisson", "crustacé", "crevette", "fruits de mer"
}

ADDITIVES = {
    "E100", "E101", "E102", "E104", "E110",
    "E120", "E122", "E124", "E129",
    "E211", "E220", "E250", "E621", "E951"
}

def analyze_text(text: str):
    doc = nlp(text.lower())
    
    allergens = set()
    additives = set()
    
    for ent in doc.ents:
        if ent.label_ in ["PRODUCT", "ORG", "MISC"]:
            ent_text = ent.text.lower()
            for allergen in ALLERGENS:
                if allergen in ent_text:
                    allergens.add(allergen)
    
    for token in doc:
        token_text = token.text.lower()
        
        if token_text in ALLERGENS:
            allergens.add(token_text)
        
        if token.text.upper() in ADDITIVES:
            additives.add(token.text.upper())
        
        if token.dep_ == "pobj" and token.head.text.lower() in ["contient", "contains", "with"]:
            if token_text in ALLERGENS:
                allergens.add(token_text)
    
    text_lower = text.lower()
    for allergen in ALLERGENS:
        if allergen in text_lower:
            allergens.add(allergen)
    
    import re
    e_numbers = re.findall(r'E\s?\d{3,4}', text.upper())
    for e in e_numbers:
        e_clean = e.replace(" ", "")
        additives.add(e_clean)
    
    score = len(allergens) * 2 + len(additives)
    
    if score >= 4:
        risk = "high"
    elif score >= 2:
        risk = "medium"
    else:
        risk = "low"
    
    return {
        "entities": {
            "allergens": list(allergens),
            "additives": list(additives)
        },
        "risk": risk,
        "method": "spaCy_NER_Advanced",
        "analysis_details": {
            "named_entities_found": len(doc.ents),
            "tokens_analyzed": len(doc),
            "allergens_detected": len(allergens),
            "additives_detected": len(additives)
        }
    }