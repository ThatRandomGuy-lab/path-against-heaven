class_name Cultivation
extends RefCounted
## M1a cultivation rules (DESIGN/10-m1a-cultivation-loop.md). Pure functions + tables; numbers are first-pass
## and tuned by the balance bot (tests/test_life_balance.gd).

const REALMS := ["Mortal", "Qi Condensation", "Foundation Establishment", "Core Formation", "Nascent Soul"]
const SHORT := ["Mortal", "QC", "FE", "CF", "NS"]
const LIFESPAN := [80, 120, 250, 500, 1000]          # classic xianxia (M1a decision)
const STAGES := ["Early", "Middle", "Late", "Peak"]
const QC_LAYERS := 15
const FIVE := Talents.FIVE
const DAYS_PER_YEAR := 360.0
const BASE_GAIN := 1.0                               # base per day at factor 1.0
## M1b.2c (DESIGN/15 §3): faster base cultivation for Qi Condensation only, so a QC life takes ~25 real
## minutes. Every other realm stays at the old rate until it gets its own pace pass. Applied inside
## gain_per_day, so seclusion, passive and road cultivation all scale together.
const REALM_GAIN := {1: 10.5}

## M1b.2c (DESIGN/15 §2, §2.2): the four starts decide where your story begins, not how strong you are.
## sect + rank: the Wanderer has sect "" and rank "none"; a sect store needs c.sect == the place's sect service
## and rank != "servant" (the Qingxu servant's promotion comes in 2.3). kit: flags set at creation.
const STARTS := {
	"qingxu": {"name": "Qingxu servant disciple", "sect": "Qingxu Sect", "rank": "servant", "location": "qingxu_sect",
		"stones": 20, "kit": {},
		"blurb": "A Qingxu servant in the hut by the herb garden. Chores and no Treasure Pavilion until you are promoted."},
	"xuanji": {"name": "Xuanji outer disciple", "sect": "Xuanji Sect", "rank": "outer", "location": "xuanji_sect",
		"stones": 120, "kit": {},
		"blurb": "An outer disciple of the Xuanji Sect: jade halls on the peaks, a Treasure Pavilion and the Beast Garden."},
	"xuesha": {"name": "Xuesha inner disciple", "sect": "Xuesha Sect", "rank": "inner", "location": "xuesha_sect",
		"stones": 60, "kit": {"sutra_blood": true},
		"blurb": "An inner disciple of the Xuesha Sect above the blood marsh. You begin knowing the Blood Devouring Sutra."},
	"wanderer": {"name": "Wanderer", "sect": "", "rank": "none", "location": "qinghe_outskirts",
		"stones": 40, "kit": {},
		"blurb": "No sect, no master: a rented hut on the edge of Qinghe's rice fields and the whole map open to you."},
}

## M1b.3 (DESIGN/19 §3, §10): a new life picks a home on the map. Homes differ in place and money, not in
## strength: no sect, one small room (WorldMap.START_CAVE_QI). `sect` is the nearest sect's gate ("" for Wanbao,
## where all three recruit). STARTS above stays only so that old saves load and read correctly.
const HOMES := {
	"qinghe_city": {"name": "Qinghe City", "location": "qinghe_city", "stones": 40, "danger": "Low", "sect": "qingxu_sect",
		"blurb": "The rich river capital of a mortal kingdom. It is safe and has a large market, but the Qi is thin."},
	"willow_ferry": {"name": "Willow Ferry", "location": "willow_ferry", "stones": 30, "danger": "Low", "sect": "qingxu_sect",
		"blurb": "A quiet fishing village by the river, halfway to Wanbao City. Everybody knows everybody."},
	"hunters_camp": {"name": "Hunters' Camp", "location": "hunters_camp", "stones": 30, "danger": "Medium", "sect": "qingxu_sect",
		"blurb": "A camp of hunters at the edge of Baishou Forest. The wolves are close, and so is good prey."},
	"cloudmist_town": {"name": "Cloudmist Town", "location": "cloudmist_town", "stones": 60, "danger": "Medium", "sect": "xuanji_sect",
		"blurb": "A rich market town at the foot of the sect mountains. It pays tribute to the Xuanji Sect."},
	"puppet_village": {"name": "Puppet Village", "location": "puppet_village", "stones": 40, "danger": "High", "sect": "xuesha_sect",
		"blurb": "A black market in the blood marsh. Whoever grows up here learns early to trust nobody."},
	"wanbao_city": {"name": "Wanbao City", "location": "wanbao_city", "stones": 80, "danger": "High", "sect": "",
		"blurb": "The free city without a lord. Everything can be bought here, and only the strong are safe."},
}

## M1b.3: sect ranks. "guest" is a guest elder 客卿.
const RANKS := {"none": "no sect", "servant": "servant disciple", "outer": "outer disciple", "inner": "inner disciple", "core": "core disciple", "guest": "guest elder", "master": "head of the sect"}

static func rank_name(rank: String) -> String:
	return String(RANKS.get(rank, rank))

static func rank_with_article(rank: String) -> String:
	return "%s %s" % ["an" if rank in ["outer", "inner"] else "a", rank_name(rank)]

static func rank_order(rank: String) -> int:
	return ["none", "servant", "outer", "inner", "core", "guest"].find(rank)

## Where a life began: a home, or one of the old starts.
static func start_data(id: String) -> Dictionary:
	return HOMES[id] if HOMES.has(id) else STARTS.get(id, {})

## Hub items (used at the residence). Combat quick items keep their ids from Arts.ITEMS.
## cost = sect-store price; market = town-market price (0 = not sold there: sect-only)
const HUB_ITEMS := {
	"qi_gathering": {"name": "Qi Gathering Pill", "cost": 25, "market": 30, "desc": "Absorb at once: + cultivation base (grows with realm)."},
	"layer_pill": {"name": "Layer-Crossing Pill", "cost": 40, "market": 0, "desc": "+15% to your next minor breakthrough (sect recipe)."},
	"healing_pill": {"name": "Meridian Healing Pill", "cost": 50, "market": 60, "desc": "Cures an injury at once."},
	"foundation_pill": {"name": "Foundation Pill", "cost": 300, "market": 300, "desc": "Required to attempt Foundation Establishment (tribulation)."},
	# M1b.1: foundation quality and the heart demon
	"tempering_pill": {"name": "Foundation-Tempering Pill", "cost": 400, "market": 520, "desc": "Taken before your Foundation breakthrough: a sturdier foundation (+15 to its quality)."},
	"mending_pill": {"name": "Foundation-Mending Pill", "cost": 0, "market": 1500, "desc": "Raises your foundation one grade (up to Superior). Rare."},
	"incense": {"name": "Heart-Calming Incense", "cost": 120, "market": 140, "desc": "Lit before a major breakthrough: your heart demon is 15% weaker."},
	"pure_heart_pill": {"name": "Pure Heart Pill", "cost": 300, "market": 360, "desc": "Dao Heart +6, permanently (up to your realm's training cap)."},
	# M1b.2: attribute pills (capped by your realm's soft cap) and training aids
	"enlightenment_tea": {"name": "Enlightenment Tea", "cost": 260, "market": 320, "desc": "Comprehension +2."},
	"soul_jade": {"name": "Soul-Nourishing Jade", "cost": 280, "market": 340, "desc": "Soul +2, Divine Sense +1."},
	"tempering_herbs": {"name": "Tempering Bath Herbs", "cost": 60, "market": 80, "desc": "Used by Body Tempering: twice the gain per session."},
	"jade_face_pill": {"name": "Jade-Face Pill", "cost": 220, "market": 260, "desc": "Charm +2."},
	"qi_thread_pill": {"name": "Qi-Thread Pill", "cost": 240, "market": 300, "desc": "Qi Control +2."},
	"longevity_fruit": {"name": "Longevity Fruit", "cost": 0, "market": 900, "desc": "Life Force +3 (lifespan, recovery)."},
	"purification_pill": {"name": "Purification Pill", "cost": 180, "market": 220, "desc": "Impurity −20."},
	# M1b.2: cures for cursed physiques
	"sun_flame_fruit": {"name": "Sun-Flame Fruit", "cost": 0, "market": 3200, "desc": "Pure yang fire: cures Severed Yin Meridians and masters them."},
	"poison_seal_pill": {"name": "Poison-Sealing Pill", "cost": 0, "market": 400, "desc": "Pauses a Calamity Poison Body's erosion for a year."},
	"frost_spirit_jade": {"name": "Frost Spirit Jade", "cost": 0, "market": 1800, "desc": "Cools burning blood: halves the Burning Blood Body's lifespan loss."},
	# M1b.2b demonic path (Puppet Village dark market; the Xuesha store for its disciples)
	"blood_sutra": {"name": "Blood Devouring Sutra", "cost": 0, "market": 1500, "desc": "A demonic art: devour defeated cultivators, sacrifice captives; +40% battle insight."},
	"graft_canon": {"name": "Heaven-Stealing Graft Canon", "cost": 2400, "market": 3200, "desc": "A demonic art: plunder a spiritual root, physique, bone or eyes and graft it into yourself."},
	"lamp_scroll": {"name": "Soul-Transfer Lamp Art", "cost": 4200, "market": 6000, "desc": "A demonic art: with a Soul Lamp and a captive, escape death into the captive's body (needs Soul 50)."},
	"soul_lamp": {"name": "Soul Lamp", "cost": 600, "market": 800, "desc": "Prepared for the Soul-Transfer Lamp Art. Burns once."},
	"marrow_pill": {"name": "Marrow-Setting Pill", "cost": 240, "market": 320, "desc": "Taken before a graft: +15% success."},
	# DESIGN/39: the two great pills. No shop sells them: brewed, found, or won at the Jade Hammer auction
	"core_pill": {"name": "Core-Condensing Pill", "cost": 0, "market": 0, "worth": 2600, "desc": "Needed to condense your Golden Core at the Peak of Foundation Establishment."},
	"soul_pill": {"name": "Soul-Birth Pill", "cost": 0, "market": 0, "worth": 14000, "desc": "Needed to give birth to your Nascent Soul at the Peak of Core Formation."},
	"escape_talisman": {"name": "Life-Saving Talisman", "cost": 0, "market": 240, "desc": "Burns by itself when you are defeated, and carries you away: no wound, and nothing is taken."},
	# M1b.3: hiding your root at a Testing Stone (black market)
	"veil_talisman": {"name": "Root-Veiling Talisman 敛根符", "cost": 0, "market": 90, "desc": "Carry it to a Testing Stone: hiding your root is much easier. Used up when you hide."},
}
## M1b.2: which attribute pill raises what.
const ATTR_PILLS := {"pure_heart_pill": {"dao_heart": 6.0}, "enlightenment_tea": {"comprehension": 2.0},
	"soul_jade": {"soul": 2.0, "divine_sense": 1.0}, "jade_face_pill": {"charm": 2.0}, "qi_thread_pill": {"qi_control": 2.0},
	"longevity_fruit": {"vitality": 3.0}}
## M1b.1 foundation quality: five grades, set when you build your Foundation (Dao heart and state, accumulated base,
## pills, items and place). Effects in Foundation: power/HP, cultivation speed, breakthrough chances, lifespan.
const FOUNDATION := ["Cracked", "Flawed", "Standard", "Superior", "Perfect"]
const FOUNDATION_POWER := [0.8, 0.9, 1.0, 1.1, 1.2]
const FOUNDATION_SPEED := [0.8, 0.9, 1.0, 1.15, 1.3]
const FOUNDATION_BT := [-0.15, -0.07, 0.0, 0.07, 0.15]
const FOUNDATION_LIFE := [0.9, 0.95, 1.0, 1.05, 1.1]

## M1b.2b (your note 10): Foundation can be built from QC 10; later layers add quality and lift the grade cap.
const FOUNDATION_MIN_LAYER := 10
static func foundation_layer_points(layer: int) -> float:
	return 6.0 * float(clampi(layer, FOUNDATION_MIN_LAYER, QC_LAYERS) - FOUNDATION_MIN_LAYER)

static func foundation_cap(layer: int) -> int:
	if layer >= 14: return 4   # Perfect
	if layer >= 12: return 3   # Superior
	return 2                   # Standard

static func foundation_grade(score: float) -> int:
	if score < -15.0: return 0
	if score < 0.0: return 1
	if score < 20.0: return 2
	if score < 40.0: return 3
	return 4

## Heart demon strength from the Dao heart: 0.8 → ×1.25, 1.0 → ×1.0, 1.2 → ×0.8.
static func heart_demon_factor(dao: float) -> float:
	if dao <= 1.0:
		return lerpf(1.25, 1.0, clampf((dao - 0.8) / 0.2, 0.0, 1.0))
	return lerpf(1.0, 0.8, clampf((dao - 1.0) / 0.2, 0.0, 1.0))
const QUICK_PRICES := {"pill_vitality": 15, "pill_qi": 15, "tal_edge": 20, "tal_bind": 20, "tal_meteor": 30}
## What a market asks for one common hide or bone (it buys them back for MATERIAL_PRICES).
const COMMON_MAT_PRICE := 8.0
const MATERIAL_PRICES := {"Coarse Beast Hide": 2, "Beast Bone": 2, "Spirit Wolf Pelt": 6, "Iron Tusk": 8, "Spirit Ape Hide": 10, "Venom Sac": 12, "Thunder Feather": 14}
const PASSIVE_RATE := 0.4
const ROAD_RATE := 0.2      # M1b: passive cultivation on the road and away from your caves (your call)
const PITY_STEP := 0.25     # minor breakthrough: chance added per failed attempt in a row (M1b.2b: +25%, your note 12)

# ---------------------------------------------------------------- roots (M1b.2: see Talents)
static func root_factor(root: Dictionary) -> float:
	return Talents.root_factor(root)

static func root_name(root: Dictionary) -> String:
	return Talents.root_name(root)

## M1b.2c: roots no longer depend on the start.
static func roll_root(rng: RandomNumberGenerator) -> Dictionary:
	return Talents.roll_root(rng)

## M1b.2c (DESIGN/15 §2.2, lead decision after 1.5): the Heaven-Mending Gem (once the "black seed"; the fields keep that name) for every life, stronger the weaker
## the root: 5 elements ×1.12, 4 ×0.95, triple ×0.7, dual ×0.5, single (incl. mutated/fused) ×0.35
## (1.8 final tune: four and five raised from 0.9 / 1.0 so pseudo-five lands at ~34.7 min, 1.54× Heavenly).
const SEED_BASE := [0.0, 0.35, 0.5, 0.7, 0.95, 1.12]
const SEED_CAP_MULT := 4.0
const SEED_GROW_INSIGHT := 1.15
const SEED_GROW_BREAK := 1.04
const SEED_GROW_FOUNDATION := 2.0
static func seed_base_for(root: Dictionary) -> float:
	return float(SEED_BASE[clampi(Talents.tier(root), 1, 5)])

## Proportional seed growth (insight ×1.15, minor breakthrough ×1.04, Foundation tribulation ×2.0), capped at
## 4× the tier's base, so a weaker root keeps its bigger boost at every stage of Qi Condensation.
static func grow_seed(c: Cultivator, factor: float) -> void:
	c.seed_mult = minf(SEED_CAP_MULT * c.seed_base, c.seed_mult * factor)

static func combat_element(root: Dictionary) -> String:
	return Talents.combat_element(root)

# ---------------------------------------------------------------- realms
static func lifespan(realm: int) -> float:
	return float(LIFESPAN[clampi(realm, 0, LIFESPAN.size() - 1)])

## DESIGN/39 "Numbers to hold": the bars of the four stages of Foundation, Core Formation and Nascent Soul. Tuned in
## tests/test_golden_core.gd: 60-110 years from Foundation to Core for a common root, 120-260 to the Nascent Soul.
const BARS := {2: [4000.0, 6400.0, 17000.0, 33000.0], 3: [36000.0, 40000.0, 44000.0, 50000.0], 4: [90000.0, 130000.0, 190000.0, 280000.0]}

## Base needed to fill the current layer/stage bar.
static func base_needed(realm: int, layer: int) -> float:
	if realm <= 1:
		return 100.0 * pow(1.25, layer - 1)
	return float(BARS[clampi(realm, 2, 4)][clampi(layer, 0, 3)])

static func realm_label(realm: int, layer: int) -> String:
	if realm <= 0:
		return "Mortal"
	if realm == 1:
		return "Qi Condensation, %s Layer" % ordinal(layer)
	return "%s, %s Stage" % [REALMS[realm], STAGES[clampi(layer, 0, 3)]]

## DESIGN/17: "1st", "2nd", "3rd", "4th" … "11th", "12th", "13th", "21st".
static func ordinal(n: int) -> String:
	if n % 100 in [11, 12, 13]:
		return "%dth" % n
	match n % 10:
		1: return "%dst" % n
		2: return "%dnd" % n
		3: return "%drd" % n
	return "%dth" % n

## The Qi Condensation layer read back from a label ("Qi Condensation, 6th Layer" → 6; 0 if none).
## DESIGN/17: "Qi Condensation, 6th Layer" → "QC 6"; "Foundation Establishment, Middle Stage · Beast King" → "FE Middle · Beast King".
static func short_realm(r: String) -> String:
	var head := r.get_slice(" · ", 0)
	var tail := r.substr(head.length())
	if head.contains(" Layer"):
		head = "%s %d" % [head.get_slice(",", 0), layer_of(head)]
	else:
		head = head.replace(", ", " ").replace(" Stage", "")
	return (head + tail).replace("Qi Condensation", "QC").replace("Foundation Establishment", "FE").replace("Foundation", "FE").replace("Core Formation", "CF").replace("Nascent Soul", "NS")

static func layer_of(label: String) -> int:
	var m := RegEx.create_from_string("(\\d+)").search(label)
	return int(m.get_string(1)) if m else 0

## "Qi Condensation, Layers 4–9" / "Qi Condensation, Layer 14 – Foundation Establishment" (bands of a place).
static func band_text(band: Array) -> String:
	var hi := int(band[1])
	if hi <= QC_LAYERS:
		return "Qi Condensation, Layers %d–%d" % [int(band[0]), hi]
	return "Qi Condensation, Layer %d – Foundation Establishment" % int(band[0])

## A whole number for the screen, with a real minus sign ("−3").
static func num(n: int) -> String:
	return str(n).replace("-", "−")

## A change with its sign ("+3", "−3", "+0").
static func signed(n: int) -> String:
	return num(n) if n < 0 else "+%d" % n

## What damage reduction `dr` does to the damage you take: "−5%" reduced, "+1%" increased, "0%" unchanged.
static func damage_taken(dr: float) -> String:
	var n := roundi(-dr * 100.0)
	return "0%" if n == 0 else signed(n) + "%"

static func is_peak(realm: int, layer: int) -> bool:
	return (realm == 1 and layer >= QC_LAYERS) or (realm >= 2 and layer >= 3)

## Combat stats for a realm/layer (FE Early = the combat prototype's tuned baseline).
static func combat_stats(realm: int, layer: int) -> Dictionary:
	if realm <= 1:
		var k := float(layer - 1) / float(QC_LAYERS - 1)
		return {"power": lerpf(0.55, 0.95, k), "hp": lerpf(200.0, 400.0, k), "tier": lerpf(1.0, 1.75, k), "realm_key": "qc"}
	var s := float(layer)
	var r := float(realm - 2)
	return {"power": 1.0 + 0.12 * s + 0.9 * r, "hp": 420.0 + 50.0 * s + 500.0 * r, "tier": 2.0 + 0.1 * s + r, "realm_key": "fe"}

## Minor breakthrough success chance (layer/stage within a realm).
static func minor_chance(c: Cultivator, density := 1.0) -> float:
	var ch := (0.75 - 0.03 * c.layer) if c.realm == 1 else (0.55 - 0.06 * c.layer)
	ch += 0.15 if c.flags.get("layer_pill", false) else 0.0
	ch += (c.dao_heart - 1.0) * 0.5 + (density - 1.0) * 0.05
	# M1b.2: attributes and talents
	ch += 0.002 * Attributes.d(c.attr("comprehension")) + 0.001 * Attributes.d(c.fortune)
	ch += c.tmod("bt") - 0.003 * c.impurity
	# M1a.2: each failed attempt teaches you (+15% per failure, reset on success); injury no longer lowers it
	ch += PITY_STEP * float(c.flags.get("bt_fails", 0))
	if c.realm >= 2 and c.foundation >= 0:
		ch += FOUNDATION_BT[c.foundation]   # M1b.1: foundation quality
	return clampf(ch, 0.05, 0.95)

## Base gained per day of seclusion.
static func gain_per_day(c: Cultivator, density := 1.0, place := 1.0) -> float:
	var g := BASE_GAIN * c.art_rate * root_factor(c.root) * density * (1.0 + c.array_bonus) * c.dao_heart * c.seed_mult
	g *= 1.0 + c.tmod("cult") + (c.tmod("cult_qc") if c.realm <= 1 else 0.0)
	g *= place   # M1b.2b: place affinity (Life.place_mult)
	if c.injury_days > 0:
		g *= 0.5
	if c.declining():
		g *= 0.7
	if c.realm >= 2 and c.foundation >= 0:
		g *= FOUNDATION_SPEED[c.foundation]
	g *= GoldenCore.speed(c)   # DESIGN/39 G
	g *= float(REALM_GAIN.get(c.realm, 1.0))   # M1b.2c: faster Qi Condensation only
	return g
