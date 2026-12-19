"""MongoDB document builders and initial disease knowledge base seed data."""

from datetime import datetime, timezone
from typing import Any, Dict, List


def _utc_now() -> datetime:
    return datetime.now(timezone.utc)


PAKISTAN_CITIES_UR: Dict[str, str] = {
    "lahore": "لاہور، پاکستان",
    "faisalabad": "فیصل آباد، پاکستان",
    "multan": "ملتان، پاکستان",
    "islamabad": "اسلام آباد، پاکستان",
    "rawalpindi": "راولپنڈی، پاکستان",
    "gujranwala": "گوجرانوالہ، پاکستان",
    "sargodha": "سرگودھا، پاکستان",
    "karachi": "کراچی، پاکستان",
    "peshawar": "پشاور، پاکستان",
    "quetta": "کوئٹہ، پاکستان",
}


def resolve_location_ur(
    location: str,
    explicit_location_ur: str | None = None,
) -> str:
    if explicit_location_ur and explicit_location_ur.strip():
        return explicit_location_ur.strip()
    lower = location.strip().lower()
    for city_key, urdu_label in PAKISTAN_CITIES_UR.items():
        if city_key in lower:
            return urdu_label
    return location.strip() or "لاہور، پاکستان"


def build_user_doc(
    full_name: str,
    email: str,
    password_hash: str,
    location: str = "Lahore, Pakistan",
    primary_crops: List[str] | None = None,
    full_name_ur: str | None = None,
    location_ur: str | None = None,
) -> Dict[str, Any]:
    now = _utc_now()
    resolved_location = location.strip() or "Lahore, Pakistan"
    return {
        "full_name": full_name.strip(),
        "full_name_ur": (full_name_ur or "").strip(),
        "email": email.strip().lower(),
        "password_hash": password_hash,
        "location": resolved_location,
        "location_ur": resolve_location_ur(resolved_location, location_ur),
        "primary_crops": primary_crops or ["Maize", "Sorghum"],
        "created_at": now,
        "updated_at": now,
    }


def build_scan_doc(
    user_id: str,
    crop_type: str,
    predicted_disease: str,
    confidence_score: int,
    risk_level: str = "MODERATE",
    is_healthy: bool = False,
    tags: List[str] | None = None,
    date_label: str | None = None,
) -> Dict[str, Any]:
    now = _utc_now()
    return {
        "user_id": user_id,
        "crop_type": crop_type,
        "predicted_disease": predicted_disease,
        "confidence_score": int(confidence_score),
        "risk_level": risk_level,
        "is_healthy": bool(is_healthy),
        "tags": tags
        or [crop_type.upper(), "NO DISEASE" if is_healthy else "FUNGAL"],
        "date_label": date_label or now.strftime("%b %d, %Y"),
        "timestamp": now,
        "created_at": now,
    }


def build_note_doc(
    user_id: str,
    title: str,
    section: str,
    body: str,
    tags: List[str] | None = None,
    has_photo: bool = False,
    date_label: str | None = None,
) -> Dict[str, Any]:
    now = _utc_now()
    return {
        "user_id": user_id,
        "title": title.strip(),
        "section": section.strip(),
        "body": body.strip(),
        "tags": tags or [section.upper()],
        "has_photo": bool(has_photo),
        "date": date_label or now.strftime("%b %d, %Y").upper(),
        "created_at": now,
        "updated_at": now,
    }


def build_reminder_doc(
    user_id: str,
    title: str,
    subtitle: str,
    time: str,
    day_group: str = "TODAY",
    task_type: str = "General",
    is_completed: bool = False,
) -> Dict[str, Any]:
    now = _utc_now()
    return {
        "user_id": user_id,
        "title": title.strip(),
        "subtitle": subtitle.strip(),
        "time": time.strip(),
        "day_group": "TODAY" if day_group.upper() == "TODAY" else "TOMORROW",
        "task_type": task_type,
        "is_completed": bool(is_completed),
        "created_at": now,
        "updated_at": now,
    }


SEED_DISEASES: List[Dict[str, Any]] = [
    {
        "id": "maize_northern_leaf_blight",
        "name": "Northern Leaf Blight",
        "name_ur": "ناردرن لیف بلائٹ",
        "crop": "Maize",
        "category": "FUNGAL",
        "severity": "HIGH",
        "overview": (
            "Northern Corn Leaf Blight (Exserohilum turcicum) is a major foliar "
            "fungal disease of maize in humid regions of Punjab, causing long "
            "cigar-shaped lesions that reduce grain fill."
        ),
        "overview_ur": (
            "ناردرن لیف بلائٹ مکئی کے پتوں کی ایک شدید پھپھوندی والی بیماری ہے "
            "جو پنجاب کے مرطوب علاقوں میں زیادہ پھیلتی ہے ۔ معتدل درجہ حرارت اور "
            "شبنم کی طویل نمی اس کے پھیلاؤ کو تیز کرتی ہے جس سے دانے بننے کا عمل متاثر ہوتا ہے ۔"
        ),
        "symptoms": [
            "Long, elliptical, grayish-green to tan cigar-shaped lesions (2.5 to 15 cm).",
            "Lesions begin on lower canopy leaves and progress upward.",
            "Dark olive-green fungal spore masses visible during humid mornings.",
        ],
        "symptoms_ur": [
            "پتوں کی رگوں کے متوازی لمبے اور سگار کی شکل کے بھورے سبز دھبے (2.5 سے 15 سینٹی میٹر) نمودار ہوتے ہیں ۔",
            "ابتدائی علامات نچلے پتوں پر ظاہر ہوتی ہیں اور بتدریج اوپری پتوں تک پھیل جاتی ہیں ۔",
            "مرطوب صبح کے وقت دھبوں کے درمیان گہرے زیتونی یا سیاہ رنگ کی پھپھوندی نظر آتی ہے ۔",
        ],
        "chemical_treatment": {
            "name": "Mancozeb 75% WP Fungicide Spray",
            "dosage": "2g / Liter Water",
            "schedule": "Every 10-14 Days",
            "precaution": "Wear gloves and mask; spray during calm morning hours.",
        },
        "chemical_treatment_ur": {
            "name": "مینکوزیب 75% ڈبلیو پی پھپھوندی کش اسپرے",
            "dosage": "2 گرام فی لیٹر پانی",
            "schedule": "ہر 10 سے 14 دن بعد",
            "precaution": "اسپرے کے دوران دستانے، عینک اور ماسک پہنیں اور صبح کے پرسکون وقت میں چھڑکاؤ کریں ۔",
        },
        "organic_treatment": {
            "name": "Neem Oil / Bacillus subtilis Bio-Fungicide",
            "dosage": "5ml / Liter Water",
            "schedule": "Every 7 Days",
            "precaution": "Apply early morning or late afternoon to protect pollinators.",
        },
        "organic_treatment_ur": {
            "name": "نیم کا تیل یا بیسیلس سبٹیلس حیاتیاتی پھپھوندی کش",
            "dosage": "5 ملی لیٹر فی لیٹر پانی",
            "schedule": "ہر 7 دن بعد",
            "precaution": "صبح سویرے یا شام کے وقت اسپرے کریں تاکہ فائدہ مند کیڑوں کی حفاظت رہے ۔",
        },
        "prevention": [
            "Plant resistant maize hybrids.",
            "Rotate maize fields with non-host legumes.",
            "Remove or incorporate infected crop residue after harvest.",
        ],
        "preventive_measures_ur": [
            "پنجاب کے مقامی موسم کے مطابق بیماری کے خلاف مزاحمت رکھنے والی مکئی کی اقسام کاشت کریں ۔",
            "مکئی کے بعد دالوں یا تیلدار اجناس کے ساتھ فصلوں کا ادل بدل کریں ۔",
            "کٹائی کے بعد متاثرہ پودوں کی باقیات کو کھیت سے تلف کریں یا زمین میں دبا دیں ۔",
        ],
    },
    {
        "id": "maize_common_rust",
        "name": "Common Rust",
        "name_ur": "عام زنگ (کامن رسٹ)",
        "crop": "Maize",
        "category": "FUNGAL",
        "severity": "MODERATE",
        "overview": (
            "Common Maize Rust (Puccinia sorghi) is an airborne fungal infection "
            "favored by cool-to-warm nights and high relative humidity."
        ),
        "overview_ur": (
            "مکئی کا عام زنگ ہوا کے ذریعے پھیلنے والی پھپھوندی کی بیماری ہے "
            "جو معتدل راتوں اور زیادہ نمی میں تیزی سے بڑھتی ہے ۔"
        ),
        "symptoms": [
            "Small cinnamon-brown powdery pustules on both upper and lower leaf surfaces.",
            "Chlorotic yellow halos form around dense clusters of pustules.",
            "Pustules darken to brownish-black late in the season.",
        ],
        "symptoms_ur": [
            "پتوں کی اوپری اور نچلی دونوں سطحوں پر دارچینی جیسے بھورے رنگ کے چھوٹے سفوف نما دانے بنتے ہیں ۔",
            "زیادہ متاثرہ حصوں کے گرد زرد رنگ کے حلقے بن جاتے ہیں ۔",
            "فصل پکنے کے قریب یہ ابھار گہرے بھورے یا سیاہ رنگ میں بدل جاتے ہیں ۔",
        ],
        "chemical_treatment": {
            "name": "Mancozeb 75% WP or Azoxystrobin + Tebuconazole",
            "dosage": "2g / Liter Water",
            "schedule": "Every 10-14 Days",
            "precaution": "Avoid spraying before heavy rain; observe 14-day pre-harvest interval.",
        },
        "chemical_treatment_ur": {
            "name": "مینکوزیب 75% ڈبلیو پی یا ایزوکسی اسٹروبن مع ٹیبوکونازول",
            "dosage": "2 گرام فی لیٹر پانی",
            "schedule": "ہر 10 سے 14 دن بعد",
            "precaution": "تیز بارش سے پہلے اسپرے نہ کریں اور کٹائی سے 14 دن پہلے چھڑکاؤ بند کر دیں ۔",
        },
        "organic_treatment": {
            "name": "Wettable Sulfur / Neem Oil Spray",
            "dosage": "3g / Liter Water",
            "schedule": "Every 7-10 Days",
            "precaution": "Avoid sulfur application when temperatures exceed 32°C.",
        },
        "organic_treatment_ur": {
            "name": "ویٹ ایبل سلفر یا نیم کے تیل کا اسپرے",
            "dosage": "3 گرام فی لیٹر پانی",
            "schedule": "ہر 7 سے 10 دن بعد",
            "precaution": "اگر درجہ حرارت 32 ڈگری سینٹی گریڈ سے زیادہ ہو تو سلفر استعمال نہ کریں ۔",
        },
        "prevention": [
            "Select rust-tolerant maize cultivars.",
            "Scout fields weekly after monsoon showers.",
            "Maintain balanced nitrogen and potassium nutrition.",
        ],
        "preventive_measures_ur": [
            "زنگ کے خلاف مزاحمت رکھنے والی مکئی کی اقسام منتخب کریں ۔",
            "صبح کی شبنم یا بارشوں کے بعد ہر ہفتے کھیت کا معائنہ کریں ۔",
            "پودوں کو مضبوط رکھنے کے لیے نائٹروجن اور پوٹاش کھاد کا متوازن استعمال کریں ۔",
        ],
    },
    {
        "id": "sorghum_anthracnose_red_rot",
        "name": "Anthracnose & Red Rot",
        "name_ur": "اینتھراکنوز / ریڈ راٹ",
        "crop": "Sorghum",
        "category": "FUNGAL",
        "severity": "HIGH",
        "overview": (
            "Sorghum Anthracnose and Red Rot (Colletotrichum sublineola) infects "
            "leaves, stalks, and panicles under warm, rainy conditions."
        ),
        "overview_ur": (
            "جوار کا اینتھراکنوز اور ریڈ راٹ گرم اور برسات کے موسم میں پتوں، تنوں اور سٹوں کو متاثر کرتا ہے "
            "جس سے تنے ٹوٹ جاتے ہیں اور دانے سکڑ جاتے ہیں ۔"
        ),
        "symptoms": [
            "Circular to elliptical spots with tan centers and reddish-purple borders.",
            "Reddish discoloration along leaf midribs and internal stalk pith.",
            "Premature lodging and unfilled panicles in severe infections.",
        ],
        "symptoms_ur": [
            "پتوں پر گول یا بیضوی دھبے بنتے ہیں جن کا درمیان ہلکا بھورا اور کنارے سرخ جامنی ہوتے ہیں ۔",
            "پتے کی درمیانی رگ اور تنے کے اندرونی گودے میں سرخی مائل رنگت پیدا ہو جاتی ہے ۔",
            "شدید حملے میں تنے گر جاتے ہیں اور سٹے خالی رہ جاتے ہیں ۔",
        ],
        "chemical_treatment": {
            "name": "Mancozeb 75% WP or Carbendazim 50% WP",
            "dosage": "2g / Liter Water",
            "schedule": "Every 10-12 Days",
            "precaution": "Use gloves and mask; ensure thorough coverage of midribs.",
        },
        "chemical_treatment_ur": {
            "name": "مینکوزیب 75% ڈبلیو پی یا کاربینڈازم 50% ڈبلیو پی",
            "dosage": "2 گرام فی لیٹر پانی",
            "schedule": "ہر 10 سے 12 دن بعد",
            "precaution": "دستانے اور ماسک پہنیں اور پتوں کی درمیانی رگوں پر اچھی طرح اسپرے کریں ۔",
        },
        "organic_treatment": {
            "name": "Trichoderma viride / Neem Kernel Extract",
            "dosage": "5ml / Liter Water",
            "schedule": "Every 7 Days",
            "precaution": "Apply during cool evening hours.",
        },
        "organic_treatment_ur": {
            "name": "ٹرائیکوڈرما ویریڈی یا نیم کی گٹھلی کا عرق",
            "dosage": "5 ملی لیٹر فی لیٹر پانی",
            "schedule": "ہر 7 دن بعد",
            "precaution": "شام کے ٹھنڈے وقت میں اسپرے کریں ۔",
        },
        "prevention": [
            "Use certified disease-free sorghum seed.",
            "Rotate sorghum with non-cereal crops and control reservoir weeds.",
            "Deep-incorporate infected stalks after harvest.",
        ],
        "preventive_measures_ur": [
            "بوائی سے پہلے مصدقہ اور بیماری سے پاک جوار کا بیج استعمال کریں ۔",
            "جوار کے بعد غیر اناج والی فصلوں سے ادل بدل کریں اور جنگلی جڑی بوٹیاں تلف کریں ۔",
            "کٹائی کے فوراً بعد متاثرہ ڈنٹھل زمین میں گہرا دبا دیں ۔",
        ],
    },
    {
        "id": "sorghum_rust",
        "name": "Sorghum Rust",
        "name_ur": "جوار کا زنگ",
        "crop": "Sorghum",
        "category": "FUNGAL",
        "severity": "MODERATE",
        "overview": (
            "Sorghum Rust (Puccinia purpurea) accelerates leaf senescence, lowers "
            "fodder quality, and reduces grain weight in warm, humid zones."
        ),
        "overview_ur": (
            "جوار کا زنگ گرم اور مرطوب علاقوں میں پتوں کی پھپھوندی والی بیماری ہے "
            "جو چارے کا معیار گراتی ہے اور دانوں کا وزن کم کرتی ہے ۔"
        ),
        "symptoms": [
            "Purple, red, or tan flecks on lower leaves developing into blister-like pustules.",
            "Powdery reddish-brown pustules erupt mainly on leaf undersides.",
            "Heavily infected leaves turn reddish-purple and dry out prematurely.",
        ],
        "symptoms_ur": [
            "نچلے پتوں پر چھوٹے جامنی، سرخ یا بھورے نشانات ابھرے ہوئے آبلوں میں بدل جاتے ہیں ۔",
            "پتوں کی نچلی سطح پر سرخی مائل بھورے سفوف والے دانے پھوٹتے ہیں ۔",
            "شدید متاثرہ پتے سرخی مائل جامنی ہو کر وقت سے پہلے سوکھ جاتے ہیں ۔",
        ],
        "chemical_treatment": {
            "name": "Mancozeb 75% WP or Propiconazole 25% EC",
            "dosage": "2g / Liter Water",
            "schedule": "Every 12-14 Days",
            "precaution": "Keep livestock out of sprayed fodder fields for 14 days.",
        },
        "chemical_treatment_ur": {
            "name": "مینکوزیب 75% ڈبلیو پی یا پروپیکونازول 25% ای سی",
            "dosage": "2 گرام فی لیٹر پانی",
            "schedule": "ہر 12 سے 14 دن بعد",
            "precaution": "اسپرے شدہ چارے کے کھیت میں 14 دن تک مویشی نہ چرائیں ۔",
        },
        "organic_treatment": {
            "name": "Neem Oil / Potassium Bicarbonate Bio-Spray",
            "dosage": "5ml / Liter Water",
            "schedule": "Every 7 Days",
            "precaution": "Spray evenly on undersides of leaves under calm wind.",
        },
        "organic_treatment_ur": {
            "name": "نیم کا تیل یا پوٹاشیم بائی کاربونیٹ کا حیاتیاتی اسپرے",
            "dosage": "5 ملی لیٹر فی لیٹر پانی",
            "schedule": "ہر 7 دن بعد",
            "precaution": "ہوا کی رفتار کم ہونے پر پتوں کی نچلی سطح پر یکساں چھڑکاؤ کریں ۔",
        },
        "prevention": [
            "Grow rust-resistant Kharif sorghum varieties.",
            "Avoid overly dense planting and excessive nitrogen.",
            "Remove volunteer sorghum plants between cycles.",
        ],
        "preventive_measures_ur": [
            "خریف کے موسم کے لیے موزوں اور زنگ کے خلاف مزاحم جوار کی اقسام کاشت کریں ۔",
            "فصل کو ضرورت سے زیادہ گھنا نہ لگائیں اور نائٹروجن کھاد کا بے جا استعمال نہ کریں ۔",
            "دو فصلوں کے درمیان خود رو اگنے والے جوار کے پودے کھیت سے نکال دیں ۔",
        ],
    },
]
