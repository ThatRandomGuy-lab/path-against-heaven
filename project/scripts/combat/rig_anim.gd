class_name RigAnim
extends RefCounted
## M0g keyframed animation library for rig v2 (humans). Smooth & flowing: Hermite curves through key poses,
## per-joint delays for overlapping action (arms trail the chest, hands trail the arms).
##
## Joint keys (degrees unless noted). The source art faces LEFT; positive = towards the facing direction:
##   fx  body forward offset (rig px)      py  body lift (rig px, + = up)       pv  pelvis tilt
##   ch  chest vs pelvis (- = lean forward) hd  head (- = nod forward)
##   au/al/ha  front upper arm / forearm / hand   (au +90 = arm pointing forward, +180 = straight up;
##   bu/bl/bh  back arm                             al/bl + = elbow bends; ha/bh - = wrist back, palm out)
##   tf/sf tb/sb  thighs (+ = leg forward) and shins (- = knee bends, foot back)
##   w   held weapon vs the forearm line. Weapon direction D = 90 + au + al + ha + w (180 = level forward, more = tilted up)
##   sr/br  shoulder reach (rig px): the near/far shoulder slides forward as the body turns into a strike
##   lx ly lead-foot step (rig px forward, lift) from STEPS; a planted foot never moves unless one of them does
## A move: {len (s), loop, keys: [[u 0..1, {joint: value}], ...], base (optional), aim: [joints], blend (s), air (feet free)}
## Key times are the hit timing and never move. Between them: smooth Hermite curves without overshoot, an
## accelerating segment into the strike key and a short settle after it (STRIKE). Legs: CutoutRig plants the feet;
## tf/sf/tb/sb only pose legs that are off the ground.

const JOINTS := ["fx", "py", "pv", "ch", "hd", "au", "al", "ha", "bu", "bl", "bh", "tf", "sf", "tb", "sb", "w", "sr", "br", "lx", "ly"]
const DELAY := {"sr": 0.008, "br": 0.012, "hd": 0.035, "au": 0.012, "al": 0.03, "ha": 0.03, "bu": 0.02, "bl": 0.04, "bh": 0.06, "w": 0.0}

# ---------------------------------------------------------------- stances
const BARE := {"au": 4.0, "al": 10.0, "bu": 6.0, "bl": 14.0, "ha": 0.0, "bh": 0.0, "w": 0.0}
const ARMED := {"au": 22.0, "al": 38.0, "ha": -10.0, "w": 60.0, "bu": -6.0, "bl": 30.0, "ch": -3.0}
const SPEAR := {"au": 30.0, "al": 55.0, "ha": 0.0, "w": 25.0, "bu": 10.0, "bl": 40.0, "ch": -3.0}

static func _stance(kind: String) -> Dictionary:
	match kind:
		"sword", "saber": return ARMED
		"spear": return SPEAR
	return BARE

## The key at which each move strikes or releases (u). The pose there is exactly the keyed one.
const STRIKE := {
	"atk_sword_0": 0.14, "atk_sword_1": 0.14, "atk_sword_2": 0.13, "atk_saber_0": 0.15, "atk_saber_1": 0.15, "atk_saber_2": 0.16,
	"atk_spear_0": 0.13, "atk_spear_1": 0.15, "atk_spear_2": 0.2, "atk_fist_0": 0.2, "atk_fist_1": 0.2, "atk_fist_2": 0.2,
	"atk_palm_0": 0.16, "atk_palm_1": 0.16, "atk_palm_2": 0.17, "atk_finger_0": 0.18, "atk_finger_1": 0.18, "atk_finger_2": 0.2,
	"atk_spell_0": 0.16, "atk_spell_1": 0.16, "atk_spell_2": 0.18,
	"tech_swords": 0.72, "tech_rain": 0.75, "tech_seal": 0.76, "tech_summon": 0.75, "tech_divine": 0.7, "tech_slam": 0.72, "item_talisman": 0.3}
const SETTLE_JOINTS := ["au", "al", "bu", "bl", "ch", "hd"]

## Lead-foot steps: [distance (rig px), lift off, land, leave again, back home (u), height]
const STEPS := {
	"atk_sword_0": [45.0, 0.0, 0.14, 0.6, 0.95, 16.0], "atk_sword_1": [30.0, 0.0, 0.14, 0.6, 0.95, 12.0],
	"atk_sword_2": [100.0, 0.0, 0.13, 0.55, 0.95, 32.0], "atk_saber_0": [50.0, 0.0, 0.15, 0.6, 0.95, 18.0],
	"atk_saber_1": [70.0, 0.0, 0.15, 0.58, 0.95, 24.0], "atk_saber_2": [80.0, 0.0, 0.16, 0.6, 0.95, 28.0],
	"atk_spear_0": [100.0, 0.0, 0.13, 0.55, 0.95, 28.0], "atk_spear_1": [55.0, 0.0, 0.15, 0.58, 0.95, 20.0],
	"atk_spear_2": [100.0, 0.02, 0.2, 0.58, 0.95, 28.0], "atk_fist_0": [35.0, 0.0, 0.2, 0.6, 1.0, 12.0],
	"atk_fist_1": [55.0, 0.0, 0.2, 0.6, 1.0, 18.0], "atk_palm_0": [45.0, 0.0, 0.16, 0.62, 0.95, 16.0],
	"atk_palm_1": [50.0, 0.0, 0.16, 0.62, 0.95, 16.0], "atk_palm_2": [80.0, 0.0, 0.17, 0.62, 0.95, 24.0],
	"tech_swords": [60.0, 0.5, 0.72, 0.82, 1.0, 22.0], "tech_rain": [60.0, 0.5, 0.75, 0.82, 1.0, 22.0],
	"tech_seal": [65.0, 0.6, 0.76, 0.84, 1.0, 22.0], "tech_slam": [100.0, 0.5, 0.72, 0.8, 1.0, 36.0]}

# ---------------------------------------------------------------- moves
const MOVES := {
	# --- locomotion / idle -------------------------------------------------
	"idle": {"len": 2.6, "loop": true, "blend": 0.25, "keys": [
		[0.0, {"py": 0.0, "ch": -1.5, "hd": 0.0, "au": 0.0, "al": 0.0, "bu": 0.0, "bl": 0.0}],
		[0.5, {"py": 4.0, "ch": -3.0, "hd": -1.5, "au": 3.0, "al": 4.0, "bu": 2.5, "bl": 4.0}],
		[1.0, {"py": 0.0, "ch": -1.5, "hd": 0.0, "au": 0.0, "al": 0.0, "bu": 0.0, "bl": 0.0}]]},
	"run": {"len": 0.62, "loop": true, "blend": 0.12, "keys": [
		[0.0, {"tf": 36.0, "sf": -14.0, "tb": -36.0, "sb": -55.0, "au": -34.0, "al": 48.0, "bu": 40.0, "bl": 78.0, "py": 0.0, "ch": -9.0, "hd": 8.0}],
		[0.25, {"tf": 14.0, "sf": -8.0, "tb": -14.0, "sb": -85.0, "au": 4.0, "al": 62.0, "bu": 2.0, "bl": 70.0, "py": 9.0, "ch": -10.0, "hd": 9.0}],
		[0.5, {"tf": -8.0, "sf": -55.0, "tb": 10.0, "sb": -14.0, "au": 42.0, "al": 76.0, "bu": -30.0, "bl": 52.0, "py": 0.0, "ch": -9.0, "hd": 8.0}],
		[0.75, {"tf": 14.0, "sf": -85.0, "tb": -14.0, "sb": -8.0, "au": 4.0, "al": 62.0, "bu": 2.0, "bl": 70.0, "py": 9.0, "ch": -10.0, "hd": 9.0}],
		[1.0, {"tf": 36.0, "sf": -14.0, "tb": -36.0, "sb": -55.0, "au": -34.0, "al": 48.0, "bu": 40.0, "bl": 78.0, "py": 0.0, "ch": -9.0, "hd": 8.0}]]},
	"stun": {"len": 1.4, "loop": true, "blend": 0.15, "keys": [
		[0.0, {"ch": 9.0, "hd": 16.0, "au": -6.0, "bu": -4.0, "py": -6.0, "pv": 2.0}],
		[0.5, {"ch": 4.0, "hd": 10.0, "au": -2.0, "bu": -8.0, "py": -10.0, "pv": -2.0}],
		[1.0, {"ch": 9.0, "hd": 16.0, "au": -6.0, "bu": -4.0, "py": -6.0, "pv": 2.0}]]},
	"jump": {"air": true, "len": 0.5, "loop": false, "blend": 0.1, "keys": [
		[0.0, {"tb": 30.0, "sb": -60.0, "tf": -10.0, "sf": -50.0, "au": 40.0, "bu": 50.0, "ch": -6.0}],
		[1.0, {"tb": 35.0, "sb": -70.0, "tf": -15.0, "sf": -55.0, "au": 55.0, "bu": 60.0, "ch": -6.0}]]},

	# --- reactions ------------------------------------------------------------
	"hurt": {"len": 0.38, "loop": false, "blend": 0.04, "keys": [
		[0.0, {"ch": 0.0, "hd": 0.0, "fx": 0.0}],
		[0.18, {"ch": 20.0, "hd": 16.0, "fx": -26.0, "au": -26.0, "al": 30.0, "bu": -30.0, "bl": 30.0, "py": -6.0, "tb": -8.0, "tf": 10.0}],
		[0.6, {"ch": 8.0, "hd": 6.0, "fx": -18.0, "au": -8.0, "al": 20.0, "bu": -10.0, "bl": 20.0}],
		[1.0, {"ch": 0.0, "hd": 0.0, "fx": -10.0}]]},
	"hurt_heavy": {"len": 0.6, "loop": false, "blend": 0.03, "keys": [
		[0.0, {"ch": 0.0, "hd": 0.0, "fx": 0.0}],
		[0.15, {"ch": 30.0, "hd": 24.0, "fx": -44.0, "au": -40.0, "al": 40.0, "bu": -45.0, "bl": 40.0, "py": -18.0, "tf": -18.0, "sf": -30.0, "tb": 16.0, "sb": -20.0}],
		[0.45, {"ch": 14.0, "hd": 12.0, "fx": -40.0, "au": -15.0, "al": 30.0, "bu": -20.0, "bl": 30.0, "py": -26.0, "tf": -10.0, "sf": -45.0, "tb": 20.0, "sb": -30.0}],
		[0.75, {"ch": -4.0, "hd": -2.0, "fx": -24.0, "py": -10.0, "tb": 8.0, "sb": -14.0}],
		[1.0, {"ch": 0.0, "hd": 0.0, "fx": -14.0}]]},
	"death": {"air": true, "len": 0.95, "loop": false, "blend": 0.05, "keys": [
		[0.0, {}],
		[0.2, {"ch": 18.0, "hd": 22.0, "au": -30.0, "bu": -35.0, "al": 30.0, "bl": 30.0, "py": -20.0, "fx": -16.0, "tb": 15.0, "sb": -30.0, "tf": -10.0, "sf": -25.0}],
		[0.5, {"tb": 80.0, "sb": -84.0, "tf": -5.0, "sf": -95.0, "py": -230.0, "ch": -10.0, "hd": 12.0, "au": 20.0, "al": 30.0, "bu": 10.0, "bl": 30.0, "fx": -10.0}],
		[0.75, {"pv": -45.0, "py": -300.0, "ch": -8.0, "hd": 14.0, "tb": 62.0, "sb": -70.0, "tf": 34.0, "sf": -92.0, "au": 118.0, "al": 30.0, "bu": 104.0, "bl": 40.0, "fx": 30.0}],
		[1.0, {"pv": -82.0, "py": -350.0, "ch": -6.0, "hd": 22.0, "tb": -22.0, "sb": -12.0, "tf": 6.0, "sf": -16.0, "au": 168.0, "al": 12.0, "bu": 150.0, "bl": 30.0, "fx": 60.0}]]},
	"ward": {"len": 1.6, "loop": true, "blend": 0.1, "keys": [
		[0.0, {"sr": 70.0, "au": 74.0, "al": 72.0, "ha": -45.0, "bu": 50.0, "bl": 95.0, "bh": -20.0, "ch": 4.0, "py": -10.0, "tb": 8.0, "sb": -18.0, "tf": -6.0, "sf": -14.0}],
		[0.5, {"sr": 70.0, "au": 78.0, "al": 70.0, "ha": -48.0, "bu": 52.0, "bl": 96.0, "bh": -22.0, "ch": 3.0, "py": -12.0, "tb": 8.0, "sb": -18.0, "tf": -6.0, "sf": -14.0}],
		[1.0, {"sr": 70.0, "au": 74.0, "al": 72.0, "ha": -45.0, "bu": 50.0, "bl": 95.0, "bh": -20.0, "ch": 4.0, "py": -10.0, "tb": 8.0, "sb": -18.0, "tf": -6.0, "sf": -14.0}]]},
	"dash": {"air": true, "len": 0.26, "loop": false, "blend": 0.04, "keys": [
		[0.0, {"ch": -18.0, "py": -10.0, "tb": 30.0, "sb": -20.0, "tf": -30.0, "sf": -40.0, "au": -30.0, "al": 30.0, "bu": -40.0, "bl": 30.0}],
		[0.5, {"ch": -28.0, "py": -22.0, "tb": 48.0, "sb": -35.0, "tf": -45.0, "sf": -30.0, "au": -55.0, "al": 20.0, "bu": -60.0, "bl": 20.0, "hd": 6.0}],
		[1.0, {"ch": -14.0, "py": -14.0, "tb": 30.0, "sb": -40.0, "tf": -25.0, "sf": -45.0, "au": -20.0, "al": 40.0, "bu": -25.0, "bl": 40.0}]]},
	"blink": {"air": true, "len": 0.2, "loop": false, "blend": 0.03, "keys": [
		[0.0, {"py": -40.0, "ch": -22.0, "tb": 34.0, "sb": -70.0, "tf": -30.0, "sf": -55.0, "au": 20.0, "al": 50.0, "bu": -20.0, "bl": 40.0}],
		[1.0, {"py": -20.0, "ch": -12.0, "tb": 22.0, "sb": -45.0, "tf": -20.0, "sf": -35.0, "au": 10.0, "al": 30.0, "bu": -10.0, "bl": 30.0}]]},

	# --- basic attack chains (lead-in ~0.07 s, flowing follow-through) ------
	# sword
	"atk_sword_0": {"len": 0.5, "aim": ["au"], "blend": 0.05, "keys": [
		[0.0, {"au": 165.0, "al": 35.0, "w": 25.0, "ch": 7.0, "hd": 4.0, "bu": -25.0, "bl": 40.0, "fx": -4.0}],
		[0.14, {"sr": 60.0, "au": 72.0, "al": 6.0, "w": 18.0, "ch": -14.0, "hd": -4.0, "bu": 30.0, "bl": 25.0, "fx": 14.0, "tb": 14.0, "tf": -8.0}],
		[0.55, {"sr": 40.0, "au": 28.0, "al": 14.0, "w": 52.0, "ch": -10.0, "bu": 18.0, "bl": 30.0, "fx": 10.0, "tb": 10.0}],
		[1.0, {"au": 22.0, "al": 38.0, "ha": -10.0, "w": 60.0, "bu": -6.0, "bl": 30.0, "ch": -3.0}]]},
	"atk_sword_1": {"len": 0.5, "aim": ["au"], "blend": 0.05, "keys": [
		[0.0, {"au": 8.0, "al": 30.0, "w": -83.0, "ch": -10.0, "bu": 25.0, "bl": 30.0, "pv": 2.0}],
		[0.14, {"sr": 40.0, "au": 128.0, "al": 6.0, "w": -6.0, "ch": 6.0, "hd": 6.0, "bu": -20.0, "bl": 40.0, "py": 8.0, "fx": 10.0}],
		[0.55, {"sr": 20.0, "au": 168.0, "al": 18.0, "w": -34.0, "ch": 8.0, "bu": -26.0, "bl": 46.0, "py": 4.0, "fx": 8.0}],
		[1.0, {"au": 22.0, "al": 38.0, "ha": -10.0, "w": 60.0, "bu": -6.0, "bl": 30.0, "ch": -3.0}]]},
	"atk_sword_2": {"len": 0.55, "aim": ["au"], "blend": 0.05, "keys": [
		[0.0, {"au": 40.0, "al": 115.0, "w": -65.0, "ch": 7.0, "fx": -12.0, "bu": 30.0, "bl": 60.0, "tb": -6.0}],
		[0.13, {"sr": 120.0, "au": 94.0, "al": 0.0, "w": -4.0, "ch": -17.0, "hd": -3.0, "fx": 44.0, "tb": 26.0, "sb": -12.0, "tf": -16.0, "sf": -10.0, "bu": -62.0, "bl": 10.0, "py": -6.0}],
		[0.5, {"sr": 110.0, "au": 92.0, "al": 4.0, "w": -2.0, "ch": -14.0, "fx": 40.0, "tb": 22.0, "sb": -10.0, "tf": -14.0, "bu": -55.0, "bl": 14.0, "py": -6.0}],
		[1.0, {"au": 22.0, "al": 38.0, "ha": -10.0, "w": 60.0, "bu": -6.0, "bl": 30.0, "ch": -3.0}]]},
	# saber
	"atk_saber_0": {"len": 0.55, "aim": ["au"], "blend": 0.05, "keys": [
		[0.0, {"au": -40.0, "al": 60.0, "w": -95.0, "ch": 8.0, "bu": 40.0, "bl": 40.0, "pv": 3.0}],
		[0.15, {"sr": 60.0, "au": 100.0, "al": 10.0, "w": 10.0, "ch": -12.0, "bu": -30.0, "bl": 30.0, "fx": 16.0, "tb": 12.0}],
		[0.55, {"sr": 50.0, "au": 140.0, "al": 20.0, "w": -10.0, "ch": -8.0, "bu": -40.0, "bl": 40.0, "fx": 14.0}],
		[1.0, {"au": 22.0, "al": 38.0, "ha": -10.0, "w": 60.0, "bu": -6.0, "bl": 30.0, "ch": -3.0}]]},
	"atk_saber_1": {"len": 0.55, "aim": ["au"], "blend": 0.05, "keys": [
		[0.0, {"au": 135.0, "al": 25.0, "w": -20.0, "ch": -6.0, "bu": -30.0, "bl": 30.0}],
		[0.15, {"sr": 50.0, "au": 40.0, "al": 10.0, "w": 70.0, "ch": -16.0, "bu": 30.0, "bl": 30.0, "fx": 24.0, "tb": 24.0, "sb": -14.0, "tf": -14.0}],
		[0.55, {"au": -20.0, "al": 30.0, "w": 40.0, "ch": -6.0, "bu": 30.0, "bl": 40.0, "fx": 22.0, "tb": 18.0}],
		[1.0, {"au": 22.0, "al": 38.0, "ha": -10.0, "w": 60.0, "bu": -6.0, "bl": 30.0, "ch": -3.0}]]},
	"atk_saber_2": {"len": 0.6, "aim": ["au"], "blend": 0.05, "keys": [
		[0.0, {"au": 190.0, "al": 20.0, "w": 20.0, "ch": 10.0, "hd": 8.0, "bu": 160.0, "bl": 30.0, "py": 10.0}],
		[0.16, {"sr": 70.0, "au": 50.0, "al": 5.0, "w": 30.0, "ch": -26.0, "hd": -6.0, "bu": 40.0, "bl": 20.0, "py": -18.0, "fx": 20.0, "tb": 30.0, "sb": -40.0, "tf": -20.0, "sf": -30.0}],
		[0.55, {"sr": 60.0, "au": 30.0, "al": 10.0, "w": 50.0, "ch": -22.0, "bu": 20.0, "bl": 30.0, "py": -16.0, "fx": 18.0, "tb": 26.0, "sb": -34.0, "tf": -18.0, "sf": -26.0}],
		[1.0, {"au": 22.0, "al": 38.0, "ha": -10.0, "w": 60.0, "bu": -6.0, "bl": 30.0, "ch": -3.0}]]},
	# spear
	"atk_spear_0": {"len": 0.5, "aim": ["au"], "blend": 0.05, "keys": [
		[0.0, {"au": 25.0, "al": 105.0, "w": -40.0, "ch": 6.0, "fx": -10.0, "bu": 40.0, "bl": 70.0}],
		[0.13, {"sr": 120.0, "au": 90.0, "al": 2.0, "w": -2.0, "ch": -14.0, "fx": 46.0, "tb": 26.0, "sb": -12.0, "tf": -16.0, "bu": -50.0, "bl": 10.0}],
		[0.5, {"sr": 110.0, "au": 88.0, "al": 6.0, "w": -4.0, "ch": -12.0, "fx": 40.0, "tb": 22.0, "bu": -40.0, "bl": 20.0}],
		[1.0, {"au": 30.0, "al": 55.0, "ha": 0.0, "w": 25.0, "bu": 10.0, "bl": 40.0, "ch": -3.0}]]},
	"atk_spear_1": {"len": 0.55, "aim": ["au"], "blend": 0.05, "keys": [
		[0.0, {"au": 150.0, "al": 30.0, "w": -20.0, "ch": 6.0, "bu": -20.0, "bl": 40.0}],
		[0.15, {"sr": 60.0, "au": 70.0, "al": 10.0, "w": -10.0, "ch": -12.0, "fx": 18.0, "bu": 30.0, "bl": 30.0, "tb": 14.0}],
		[0.55, {"au": 30.0, "al": 20.0, "w": 10.0, "ch": -8.0, "fx": 14.0, "bu": 30.0, "bl": 40.0}],
		[1.0, {"au": 30.0, "al": 55.0, "ha": 0.0, "w": 25.0, "bu": 10.0, "bl": 40.0, "ch": -3.0}]]},
	"atk_spear_2": {"len": 0.6, "aim": ["au"], "blend": 0.05, "keys": [
		[0.0, {"au": 60.0, "al": 80.0, "w": -40.0, "ch": 4.0, "bu": 20.0, "bl": 60.0}],
		[0.1, {"au": 70.0, "al": 70.0, "w": -220.0, "ch": 0.0, "bu": 20.0, "bl": 60.0}],
		[0.2, {"sr": 120.0, "au": 92.0, "al": 0.0, "w": -362.0, "ch": -16.0, "fx": 48.0, "tb": 28.0, "sb": -14.0, "tf": -18.0, "bu": -55.0, "bl": 10.0}],
		[0.55, {"sr": 110.0, "au": 90.0, "al": 4.0, "w": -364.0, "ch": -13.0, "fx": 42.0, "tb": 24.0, "bu": -45.0, "bl": 18.0}],
		[1.0, {"au": 30.0, "al": 55.0, "ha": 0.0, "w": -335.0, "bu": 10.0, "bl": 40.0, "ch": -3.0}]]},
	# fist
	"atk_fist_0": {"len": 0.36, "aim": ["au"], "blend": 0.04, "keys": [
		[0.0, {"au": 40.0, "al": 120.0, "bu": 30.0, "bl": 120.0, "ch": 2.0}],
		[0.2, {"sr": 110.0, "au": 84.0, "al": 6.0, "bu": 26.0, "bl": 118.0, "ch": -10.0, "fx": 12.0, "tb": 8.0}],
		[0.6, {"sr": 60.0, "au": 70.0, "al": 40.0, "bu": 28.0, "bl": 118.0, "ch": -6.0, "fx": 8.0}],
		[1.0, {"au": 40.0, "al": 115.0, "bu": 30.0, "bl": 115.0, "ch": -2.0}]]},
	"atk_fist_1": {"len": 0.38, "aim": ["bu"], "blend": 0.04, "keys": [
		[0.0, {"au": 60.0, "al": 60.0, "bu": 30.0, "bl": 120.0, "ch": 4.0, "pv": 3.0}],
		[0.2, {"sr": -20.0, "au": 30.0, "al": 125.0, "bu": 88.0, "bl": 6.0, "ch": -18.0, "pv": -4.0, "fx": 18.0, "tb": 14.0, "tf": -8.0}],
		[0.6, {"au": 35.0, "al": 120.0, "bu": 75.0, "bl": 30.0, "ch": -12.0, "fx": 14.0}],
		[1.0, {"au": 40.0, "al": 115.0, "bu": 30.0, "bl": 115.0, "ch": -2.0}]]},
	"atk_fist_2": {"len": 0.42, "aim": ["au"], "blend": 0.04, "keys": [
		[0.0, {"au": 10.0, "al": 60.0, "bu": 30.0, "bl": 120.0, "ch": -12.0, "py": -14.0, "tb": 16.0, "sb": -24.0}],
		[0.2, {"au": 72.0, "al": 98.0, "sr": 95.0, "bu": 10.0, "bl": 110.0, "ch": 5.0, "hd": 6.0, "py": 14.0, "fx": 10.0}],
		[0.6, {"au": 80.0, "al": 100.0, "sr": 80.0, "bu": 10.0, "bl": 110.0, "ch": 6.0, "py": 10.0}],
		[1.0, {"au": 40.0, "al": 115.0, "bu": 30.0, "bl": 115.0, "ch": -2.0}]]},
	# palm
	"atk_palm_0": {"len": 0.5, "aim": ["au"], "blend": 0.05, "keys": [
		[0.0, {"au": 45.0, "al": 115.0, "ha": -30.0, "bu": 40.0, "bl": 100.0, "bh": -20.0, "ch": 4.0}],
		[0.16, {"sr": 110.0, "au": 86.0, "al": 5.0, "ha": -65.0, "bu": 30.0, "bl": 110.0, "ch": -10.0, "fx": 14.0, "tb": 10.0}],
		[0.6, {"sr": 100.0, "au": 82.0, "al": 12.0, "ha": -58.0, "bu": 32.0, "bl": 105.0, "ch": -8.0, "fx": 12.0}],
		[1.0, {"au": 4.0, "al": 10.0, "bu": 6.0, "bl": 14.0}]]},
	"atk_palm_1": {"len": 0.5, "aim": ["bu"], "blend": 0.05, "keys": [
		[0.0, {"au": 80.0, "al": 20.0, "ha": -50.0, "bu": 40.0, "bl": 110.0, "bh": -30.0, "ch": 2.0}],
		[0.16, {"sr": -20.0, "au": 40.0, "al": 115.0, "ha": -20.0, "bu": 88.0, "bl": 5.0, "bh": -65.0, "ch": -16.0, "pv": -3.0, "fx": 16.0, "tb": 12.0}],
		[0.6, {"au": 40.0, "al": 110.0, "bu": 82.0, "bl": 12.0, "bh": -58.0, "ch": -12.0, "fx": 14.0}],
		[1.0, {"au": 4.0, "al": 10.0, "bu": 6.0, "bl": 14.0}]]},
	"atk_palm_2": {"len": 0.55, "aim": ["au", "bu"], "blend": 0.05, "keys": [
		[0.0, {"au": 20.0, "al": 120.0, "ha": -20.0, "bu": 20.0, "bl": 120.0, "bh": -20.0, "ch": 6.0, "py": -6.0}],
		[0.17, {"sr": 100.0, "au": 84.0, "al": 6.0, "ha": -68.0, "bu": 80.0, "bl": 8.0, "bh": -68.0, "ch": -16.0, "fx": 22.0, "py": -14.0, "tb": 24.0, "sb": -26.0, "tf": -16.0, "sf": -20.0}],
		[0.6, {"sr": 90.0, "au": 80.0, "al": 12.0, "ha": -60.0, "bu": 76.0, "bl": 14.0, "bh": -60.0, "ch": -12.0, "fx": 20.0, "py": -12.0, "tb": 20.0, "sb": -22.0}],
		[1.0, {"au": 4.0, "al": 10.0, "bu": 6.0, "bl": 14.0}]]},
	# finger
	"atk_finger_0": {"len": 0.4, "aim": ["au"], "blend": 0.04, "keys": [
		[0.0, {"au": 50.0, "al": 100.0, "ha": 10.0, "bu": 20.0, "bl": 60.0}],
		[0.18, {"sr": 100.0, "au": 96.0, "al": 0.0, "ha": 12.0, "bu": 10.0, "bl": 60.0, "ch": -8.0, "fx": 8.0}],
		[0.6, {"sr": 90.0, "au": 92.0, "al": 6.0, "ha": 8.0, "bu": 10.0, "bl": 60.0, "ch": -6.0, "fx": 6.0}],
		[1.0, {"au": 4.0, "al": 10.0, "bu": 6.0, "bl": 14.0}]]},
	"atk_finger_1": {"len": 0.4, "aim": ["bu"], "blend": 0.04, "keys": [
		[0.0, {"au": 70.0, "al": 40.0, "bu": 60.0, "bl": 110.0, "bh": 30.0, "ch": 2.0}],
		[0.18, {"au": 40.0, "al": 90.0, "bu": 100.0, "bl": 4.0, "bh": 14.0, "ch": -12.0, "pv": -3.0, "fx": 10.0}],
		[0.6, {"au": 40.0, "al": 85.0, "bu": 95.0, "bl": 10.0, "bh": 10.0, "ch": -9.0, "fx": 8.0}],
		[1.0, {"au": 4.0, "al": 10.0, "bu": 6.0, "bl": 14.0}]]},
	"atk_finger_2": {"len": 0.48, "aim": ["au", "bu"], "blend": 0.04, "keys": [
		[0.0, {"au": 60.0, "al": 110.0, "bu": 60.0, "bl": 110.0, "ch": 4.0, "hd": -6.0}],
		[0.2, {"sr": 100.0, "au": 98.0, "al": 0.0, "ha": 12.0, "bu": 88.0, "bl": 4.0, "bh": 12.0, "ch": -12.0, "fx": 12.0, "tb": 10.0}],
		[0.6, {"sr": 90.0, "au": 94.0, "al": 6.0, "bu": 84.0, "bl": 10.0, "ch": -9.0, "fx": 10.0}],
		[1.0, {"au": 4.0, "al": 10.0, "bu": 6.0, "bl": 14.0}]]},
	# spell
	"atk_spell_0": {"len": 0.5, "aim": ["au"], "blend": 0.05, "keys": [
		[0.0, {"au": 55.0, "al": 105.0, "ha": 20.0, "bu": 20.0, "bl": 50.0}],
		[0.16, {"sr": 90.0, "au": 102.0, "al": 10.0, "ha": 25.0, "bu": 14.0, "bl": 50.0, "ch": -8.0, "fx": 8.0}],
		[0.6, {"sr": 80.0, "au": 98.0, "al": 16.0, "ha": 18.0, "bu": 14.0, "bl": 50.0, "ch": -6.0, "fx": 6.0}],
		[1.0, {"au": 4.0, "al": 10.0, "bu": 6.0, "bl": 14.0}]]},
	"atk_spell_1": {"len": 0.5, "aim": ["bu"], "blend": 0.05, "keys": [
		[0.0, {"au": 40.0, "al": 50.0, "bu": -10.0, "bl": 95.0, "bh": 20.0, "ch": 2.0}],
		[0.16, {"au": 30.0, "al": 60.0, "bu": 92.0, "bl": 6.0, "bh": 22.0, "ch": -12.0, "pv": -3.0, "fx": 10.0}],
		[0.6, {"au": 30.0, "al": 58.0, "bu": 88.0, "bl": 12.0, "bh": 16.0, "ch": -9.0, "fx": 8.0}],
		[1.0, {"au": 4.0, "al": 10.0, "bu": 6.0, "bl": 14.0}]]},
	"atk_spell_2": {"len": 0.6, "aim": ["au", "bu"], "blend": 0.05, "keys": [
		[0.0, {"au": 48.0, "al": 125.0, "ha": 10.0, "bu": 48.0, "bl": 125.0, "bh": 10.0, "ch": 4.0, "hd": -8.0}],
		[0.18, {"sr": 90.0, "au": 90.0, "al": 8.0, "ha": -40.0, "bu": 86.0, "bl": 8.0, "bh": -40.0, "ch": -14.0, "fx": 16.0, "tb": 14.0, "py": -6.0}],
		[0.6, {"sr": 80.0, "au": 86.0, "al": 14.0, "ha": -34.0, "bu": 82.0, "bl": 14.0, "bh": -34.0, "ch": -10.0, "fx": 14.0, "py": -4.0}],
		[1.0, {"au": 4.0, "al": 10.0, "bu": 6.0, "bl": 14.0}]]},

	# --- techniques (sampled by cast progress; release ≈ 0.7) ---------------
	"tech_swords": {"len": 1.0, "by_progress": true, "aim": ["au"], "blend": 0.08, "keys": [
		[0.0, {"au": 40.0, "al": 125.0, "ha": 5.0, "bu": 20.0, "bl": 60.0, "hd": -6.0, "ch": 2.0}],
		[0.55, {"au": 150.0, "al": 15.0, "ha": 10.0, "bu": -20.0, "bl": 50.0, "hd": 6.0, "ch": 6.0, "py": 6.0}],
		[0.72, {"sr": 90.0, "au": 92.0, "al": 0.0, "ha": 12.0, "bu": -30.0, "bl": 40.0, "ch": -12.0, "fx": 14.0, "tb": 12.0}],
		[1.0, {"sr": 70.0, "au": 80.0, "al": 10.0, "ha": 8.0, "bu": -10.0, "bl": 40.0, "ch": -8.0, "fx": 10.0}]]},
	"tech_rain": {"len": 1.0, "by_progress": true, "blend": 0.08, "keys": [
		[0.0, {"au": 60.0, "al": 100.0, "bu": 30.0, "bl": 80.0, "hd": -4.0}],
		[0.5, {"au": 178.0, "al": 0.0, "ha": 10.0, "bu": 140.0, "bl": 20.0, "ch": 10.0, "hd": 12.0, "py": 12.0}],
		[0.75, {"au": 58.0, "al": 6.0, "ha": 10.0, "bu": 20.0, "bl": 40.0, "ch": -16.0, "hd": -6.0, "py": -10.0, "fx": 10.0, "tb": 14.0, "sb": -16.0}],
		[1.0, {"au": 40.0, "al": 20.0, "bu": 10.0, "bl": 30.0, "ch": -10.0, "py": -4.0}]]},
	"tech_seal": {"len": 1.0, "by_progress": true, "aim": ["au", "bu"], "blend": 0.08, "keys": [
		[0.0, {"au": 30.0, "al": 80.0, "bu": 30.0, "bl": 80.0}],
		[0.3, {"au": 50.0, "al": 128.0, "ha": 10.0, "bu": 50.0, "bl": 128.0, "bh": 10.0, "hd": -10.0, "ch": 2.0, "py": -4.0}],
		[0.62, {"au": 54.0, "al": 126.0, "ha": 14.0, "bu": 54.0, "bl": 126.0, "bh": 14.0, "hd": -8.0, "ch": 4.0, "py": -6.0}],
		[0.76, {"sr": 80.0, "au": 92.0, "al": 6.0, "ha": -45.0, "bu": 88.0, "bl": 6.0, "bh": -45.0, "ch": -14.0, "fx": 16.0, "tb": 14.0}],
		[1.0, {"sr": 60.0, "au": 80.0, "al": 16.0, "ha": -30.0, "bu": 76.0, "bl": 16.0, "bh": -30.0, "ch": -10.0, "fx": 12.0}]]},
	"tech_support": {"len": 1.0, "by_progress": true, "blend": 0.1, "keys": [
		[0.0, {"au": 30.0, "al": 80.0, "bu": 30.0, "bl": 80.0}],
		[0.4, {"au": 48.0, "al": 132.0, "ha": 10.0, "bu": 48.0, "bl": 132.0, "bh": 10.0, "hd": 4.0, "ch": 3.0, "py": 10.0}],
		[0.75, {"au": 50.0, "al": 130.0, "ha": 12.0, "bu": 50.0, "bl": 130.0, "bh": 12.0, "hd": 6.0, "ch": 4.0, "py": 14.0}],
		[1.0, {"au": 20.0, "al": 40.0, "bu": 20.0, "bl": 40.0, "py": 4.0}]]},
	"tech_summon": {"len": 1.0, "by_progress": true, "blend": 0.1, "keys": [
		[0.0, {"au": 30.0, "al": 70.0, "ha": -10.0}],
		[0.55, {"au": 125.0, "al": 45.0, "ha": -45.0, "bu": 30.0, "bl": 60.0, "ch": 6.0, "hd": 6.0}],
		[0.75, {"au": 110.0, "al": 30.0, "ha": -55.0, "bu": 30.0, "bl": 60.0, "ch": 2.0, "fx": 8.0}],
		[1.0, {"au": 60.0, "al": 40.0, "ha": -20.0, "bu": 20.0, "bl": 40.0}]]},
	"tech_divine": {"len": 1.0, "by_progress": true, "aim": ["au"], "blend": 0.1, "keys": [
		[0.0, {"au": 40.0, "al": 60.0, "bu": 40.0, "bl": 60.0, "py": -10.0, "tb": 14.0, "sb": -24.0}],
		[0.45, {"au": 150.0, "al": 12.0, "ha": -20.0, "bu": 150.0, "bl": 12.0, "bh": -20.0, "ch": 10.0, "hd": 10.0, "py": 90.0, "tb": 34.0, "sb": -70.0, "tf": -18.0, "sf": -50.0}],
		[0.7, {"sr": 60.0, "au": 84.0, "al": 0.0, "ha": -50.0, "bu": 160.0, "bl": 20.0, "ch": -14.0, "hd": -4.0, "py": 70.0, "fx": 12.0, "tb": 24.0, "sb": -50.0, "tf": -10.0, "sf": -40.0}],
		[1.0, {"au": 60.0, "al": 20.0, "bu": 40.0, "bl": 30.0, "ch": -6.0, "py": 0.0}]]},
	"tech_domain": {"len": 1.0, "by_progress": true, "blend": 0.1, "keys": [
		[0.0, {"au": 60.0, "al": 100.0, "bu": 60.0, "bl": 100.0}],
		[0.45, {"py": -230.0, "ch": -30.0, "hd": -10.0, "tb": 82.0, "sb": -84.0, "tf": -5.0, "sf": -95.0, "au": 40.0, "al": 10.0, "ha": -70.0, "bu": 30.0, "bl": 10.0, "bh": -70.0, "fx": 10.0}],
		[0.8, {"py": -234.0, "ch": -32.0, "hd": -12.0, "tb": 82.0, "sb": -84.0, "tf": -5.0, "sf": -96.0, "au": 42.0, "al": 8.0, "ha": -75.0, "bu": 32.0, "bl": 8.0, "bh": -75.0, "fx": 12.0}],
		[1.0, {"py": -50.0, "ch": -12.0, "tb": 20.0, "sb": -30.0, "tf": -5.0, "sf": -30.0, "au": 30.0, "al": 40.0, "bu": 30.0, "bl": 40.0}]]},
	"tech_slam": {"len": 1.0, "by_progress": true, "blend": 0.08, "keys": [
		[0.0, {"au": 60.0, "al": 80.0, "bu": 60.0, "bl": 80.0}],
		[0.5, {"au": 170.0, "al": 0.0, "ha": -30.0, "bu": 165.0, "bl": 5.0, "bh": -30.0, "ch": 10.0, "py": 14.0, "hd": 8.0}],
		[0.72, {"sr": 70.0, "au": 60.0, "al": 6.0, "ha": -70.0, "bu": 56.0, "bl": 6.0, "bh": -70.0, "ch": -30.0, "py": -40.0, "fx": 16.0, "tb": 30.0, "sb": -50.0, "tf": -30.0, "sf": -30.0}],
		[1.0, {"au": 40.0, "al": 30.0, "bu": 40.0, "bl": 30.0, "ch": -12.0, "py": -10.0}]]},
	"item_talisman": {"len": 0.45, "aim": ["au"], "blend": 0.05, "keys": [
		[0.0, {"au": 30.0, "al": 110.0, "ha": 20.0}],
		[0.3, {"sr": 80.0, "au": 104.0, "al": 4.0, "ha": 25.0, "ch": -8.0, "fx": 8.0}],
		[1.0, {"au": 4.0, "al": 10.0}]]},
	"item_pill": {"len": 0.5, "blend": 0.06, "keys": [
		[0.0, {"au": 20.0, "al": 60.0}],
		[0.4, {"au": 46.0, "al": 150.0, "ha": 20.0, "hd": 8.0, "ch": 4.0}],
		[1.0, {"au": 4.0, "al": 10.0}]]},
}

## Technique id -> move (human casters). Unknown ids fall back to the spell seal.
const TECH_MOVE := {
	"swords": "tech_swords", "fan": "tech_swords", "sword_wall": "tech_swords", "fan3": "tech_swords", "fan7": "tech_swords",
	"sword_rain": "tech_rain", "sword_storm": "tech_rain",
	"frost_ring": "tech_seal", "spike": "tech_seal", "ring8": "tech_seal", "ring12": "tech_seal", "ring16": "tech_seal", "mines": "tech_seal",
	"qi_barrier": "tech_support", "heal": "tech_support",
	"summon_beast": "tech_summon",
	"thunder": "tech_divine", "spear_halo": "tech_divine", "spiral": "tech_divine",
	"ink_domain": "tech_domain",
	"slam": "tech_slam",
}

static func tech_move(id: String) -> String:
	return TECH_MOVE.get(id, "tech_seal")

static func has_move(name: String) -> bool:
	return MOVES.has(name)

## Sample a move at time t (seconds) into `out` (joint -> value). `stance` fills joints a key leaves out.
static func sample(name: String, t: float, prog: float, stance_kind: String, out: Dictionary) -> void:
	var mv: Dictionary = MOVES.get(name, MOVES["idle"])
	var keys: Array = mv["keys"]
	var ln: float = float(mv["len"])
	var loop: bool = bool(mv.get("loop", false))
	var by_prog: bool = bool(mv.get("by_progress", false))
	var stance: Dictionary = _stance(stance_kind)
	var weapon_stance: bool = not stance.is_empty() and stance_kind in ["sword", "saber", "spear"]
	var add: bool = weapon_stance and name in ["idle", "run", "ward", "stun"]
	var strike: float = float(STRIKE.get(name, -1.0))
	var main_u := 0.0
	for j in JOINTS:
		var d: float = float(DELAY.get(j, 0.0))
		var u: float
		if by_prog:
			u = clampf(prog - d * 0.8, 0.0, 1.0)
		else:
			u = (t - d) / ln
			u = fposmod(u, 1.0) if loop else clampf(u, 0.0, 1.0)
		if j == "lx":
			main_u = u
		out[j] = _curve(keys, j, u, loop, stance, add, strike)
		if strike > 0.0 and j in SETTLE_JOINTS:
			out[j] = float(out[j]) + _settle(keys, j, u, stance, add, strike)
	if name == "idle" and not weapon_stance:   # bare hands: the far arm is held forward, or the body hides it
		out["bu"] = float(out["bu"]) + 24.0
		out["bl"] = float(out["bl"]) + 30.0
	out["al"] = clampf(float(out["al"]), 0.0, 155.0)   # elbows and knees never bend backwards
	out["bl"] = clampf(float(out["bl"]), 0.0, 155.0)
	out["sf"] = clampf(float(out["sf"]), -150.0, 0.0)
	out["sb"] = clampf(float(out["sb"]), -150.0, 0.0)
	if STEPS.has(name):
		var st: Array = STEPS[name]
		var go := smoothstep(float(st[1]), float(st[2]), main_u)
		var home := smoothstep(float(st[3]), float(st[4]), main_u)
		out["lx"] = float(st[0]) * (go - home)
		out["ly"] = float(st[5]) * (sin(go * PI) if go < 1.0 else sin(home * PI))

## Small follow-through past the strike pose, gone again before the recovery ends.
static func _settle(keys: Array, j: String, u: float, stance: Dictionary, add: bool, strike: float) -> float:
	var x := (u - strike) / 0.26
	if x <= 0.0 or x >= 1.0:
		return 0.0
	for i in range(1, keys.size()):
		if is_equal_approx(float(keys[i][0]), strike):
			return 0.09 * (_val(keys[i], j, stance, add) - _val(keys[i - 1], j, stance, add)) * sin(x * PI) * (1.0 - x)
	return 0.0

static func _val(key: Array, j: String, stance: Dictionary, add_stance: bool) -> float:
	var pose: Dictionary = key[1]
	var base: float = float(stance.get(j, 0.0))
	if pose.has(j):
		# idle/run on a weapon user: add the armed stance on top of the move's swing
		return float(pose[j]) + (base if add_stance else 0.0)
	return base

## Slope at key i: from its neighbours in real key time, flat at a turning point so nothing overshoots.
static func _slope(keys: Array, j: String, i: int, loop: bool, stance: Dictionary, add_stance: bool) -> float:
	var n := keys.size()
	var a := i - 1
	var b := i + 1
	var ta := 0.0
	var tb := 0.0
	if loop:   # keys[n-1] == keys[0]; step past the duplicate
		if a < 0:
			a = n - 2
			ta = -1.0
		if b > n - 1:
			b = 1
			tb = 1.0
	elif a < 0 or b > n - 1:
		return 0.0
	ta += float(keys[a][0])
	tb += float(keys[b][0])
	var t: float = float(keys[i][0])
	var p := _val(keys[i], j, stance, add_stance)
	var d0 := (p - _val(keys[a], j, stance, add_stance)) / maxf(t - ta, 0.0001)
	var d1 := (_val(keys[b], j, stance, add_stance) - p) / maxf(tb - t, 0.0001)
	if d0 * d1 <= 0.0:
		return 0.0
	return 2.0 * d0 * d1 / (d0 + d1)

static func _curve(keys: Array, j: String, u: float, loop: bool, stance: Dictionary, add_stance: bool, strike: float = -1.0) -> float:
	var n := keys.size()
	if n == 1:
		return _val(keys[0], j, stance, add_stance)
	var i := 0
	while i < n - 2 and u > float(keys[i + 1][0]):
		i += 1
	var t0: float = float(keys[i][0])
	var t1: float = float(keys[i + 1][0])
	var span := maxf(t1 - t0, 0.0001)
	var s: float = clampf((u - t0) / span, 0.0, 1.0)
	if is_equal_approx(t1, strike):
		s = pow(s, 1.6)   # hold the wind-up, then snap into the strike
	var p1 := _val(keys[i], j, stance, add_stance)
	var p2 := _val(keys[i + 1], j, stance, add_stance)
	var m1 := _slope(keys, j, i, loop, stance, add_stance) * span
	var m2 := _slope(keys, j, i + 1, loop, stance, add_stance) * span
	var s2 := s * s
	var s3 := s2 * s
	return (2.0 * s3 - 3.0 * s2 + 1.0) * p1 + (s3 - 2.0 * s2 + s) * m1 + (-2.0 * s3 + 3.0 * s2) * p2 + (s3 - s2) * m2
