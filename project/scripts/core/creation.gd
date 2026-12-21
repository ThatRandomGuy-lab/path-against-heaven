class_name Creation
extends RefCounted
## M1b.2c 1.6 (DESIGN/15-m1b2c-starts-pace-world.md §2.3, Executor review row 5): the Choice creation rules as
## pure functions. A Choice build spends 12 points on a root and three talents; each unspent point becomes 3
## attribute points the player places on any of the nine attributes (Fortune included, cap 25 at birth).
## Fate mode has no budget and no placement (it keeps its rerolls and +5 Fortune). No UI code here: the
## current creation screen (1.6) and the step pages with the point shop (1.7) call these.
##
## spec = {
##   "root": {"elements": {element: purity}, "fused": [parents]}   (also accepts {"elements": [...], "fusion": id}),
##   "physique": "" | id | {"id": ..., "stage": 0}, "bone": ..., "eye": ...,
##   "attrs": {attribute: value},       rolled base attributes (optional; needed for placement and unplaceable),
##   "placement": {attribute: points},  attribute points placed: 1 point = +1 attribute (optional),
## }

const BUDGET := 12
const ATTR_PER_POINT := 3
const ATTR_CAP := 25.0
const FUSION_EXTRA := 2
const MAX_FUSIONS := 1
## Sentinel returned by root_cost / talent_cost for anything a Choice player cannot buy.
const NOT_PURCHASABLE := 999
## Root cost by element count: pseudo five 0, four 1, triple 3, dual 5, Heavenly single 7.
const ROOT_COST := {1: 7, 2: 5, 3: 3, 4: 1, 5: 0}
## Purity of a chosen root, at the top of each Fate band: single 90, dual 75, triple 60, four 45, five 35.
const PURITY := {1: 90, 2: 75, 3: 60, 4: 45, 5: 35}
## Talent cost by tier. A cursed physique is taken instead of a normal one and gives back 3 points.
const TALENT_COST := {
	"physique": {"minor": 2, "rare": 4, "legendary": 6, "cursed": -3},
	"bone": {"minor": 1, "rare": 2, "legendary": 4},
	"eye": {"minor": 2, "rare": 3, "legendary": 5},
}
const KINDS := ["physique", "bone", "eye"]
## Tiers that are never for sale in Choice (forged by body forging, mastered from a curse or implant-only).
const EXCLUDED_TIERS := ["forged", "mastered"]

# ---------------------------------------------------------------- roots
## Purity of a chosen root by its element count (clamped to 1..5).
static func choice_purity(n: int) -> int:
	return int(PURITY[clampi(n, 1, 5)])

## A Choice root from picked plain elements and an optional fusion id: the fusion element joins the element
## list, its parents are recorded in "fused", and every element gets the chosen purity for the final count.
## (The caller checks the picks with validate / root_cost: Heaven-born and Chaos roots are Fate-only.)
static func choice_root(elements: Array, fusion := "") -> Dictionary:
	var keys: Array = []
	for e in elements:
		keys.append(String(e))
	if fusion != "" and not keys.has(fusion):
		keys.append(fusion)
	var els := {}
	var fused := []
	if fusion != "":
		fused = fusion_parents(fusion)
	var pur := choice_purity(keys.size())
	for k in keys:
		els[k] = pur
	return {"elements": els, "fused": fused}

## Parents of a fusion mutation ([] when the element is not a fusion).
static func fusion_parents(el: String) -> Array:
	for f in Talents.FUSIONS:
		if String(f[0]) == el:
			return (f[1] as Array).duplicate()
	return []

## Root of a root dict ({"elements", "fused"}) or of a spec ({"root": ...}); the compact shop form
## {"elements": [ids], "fusion": id} is turned into a proper Choice root first.
static func _root_of(x: Dictionary) -> Dictionary:
	var r: Dictionary = x
	if x.has("root") and not x.has("elements"):
		var inner = x["root"]
		r = inner if inner is Dictionary else {}
	if r.has("elements") and r["elements"] is Array:
		return choice_root(r["elements"], String(r.get("fusion", "")))
	return r

## Check a root against the Choice rules: {ok, cost, errors}.
## - plain root: cost by element count (1:7, 2:5, 3:3, 4:1, 5:0);
## - one fusion at most: its parents' tier cost + 2 (Lightning from 2 parents = 5 + 2 = 7; Illusion from
##   3 parents = 3 + 2 = 5); extra elements outside the parents count toward the parents' tier;
## - Heaven-born roots (Dark, Light, Space, Time) and Chaos are Fate-only, and a fusion cannot also hold
##   one of its parents as a separate element.
static func root_check(root: Dictionary) -> Dictionary:
	var errors: Array = []
	var els_raw = root.get("elements", {})
	var els: Dictionary = els_raw if els_raw is Dictionary else {}
	var fused_raw = root.get("fused", [])
	var fused: Array = fused_raw if fused_raw is Array else []
	if els.is_empty():
		errors.append("Pick at least one root element.")
		return {"ok": false, "cost": 0, "errors": errors}
	var fusions: Array = []
	var fate_only: Array = []
	for e in els:
		var el := String(e)
		if Talents.is_mutation(el):
			if String(Talents.MUT_KIND.get(el, "")) == "fusion":
				fusions.append(el)
			else:
				fate_only.append(el)
		elif not Talents.FIVE.has(el):
			errors.append("Unknown root element '%s'." % el)
	for el in fate_only:
		errors.append("%s is Fate-only (not purchasable)." % Talents.el_name(String(el)))
	if fusions.size() > MAX_FUSIONS:
		errors.append("Only one fusion is allowed.")
	var cost := 0
	if fusions.size() == MAX_FUSIONS:
		var mut := String(fusions[0])
		var parents := fusion_parents(mut)
		if parents.is_empty():
			errors.append("%s is not a fusion." % Talents.el_name(mut))
		else:
			var match_ok: bool = fused.size() == parents.size() and parents.all(func(p): return fused.has(p))
			if not match_ok:
				errors.append("%s must be fused from %s." % [Talents.el_name(mut), _join_names(parents)])
			for p in parents:
				if els.has(p):
					errors.append("%s's parent %s cannot also be in the root." % [Talents.el_name(mut), Talents.el_name(String(p))])
			var count: int = parents.size() + els.size() - 1
			if count > 5:
				errors.append("A fusion root can hold at most five parent elements.")
			elif errors.is_empty():
				cost = int(ROOT_COST[count]) + FUSION_EXTRA
	elif fusions.is_empty() and errors.is_empty():
		if ROOT_COST.has(els.size()):
			cost = int(ROOT_COST[els.size()])
		else:
			errors.append("A root holds between one and five elements.")
	return {"ok": errors.is_empty(), "cost": cost, "errors": errors}

## Points a Choice root costs; NOT_PURCHASABLE when the root is invalid or Fate-only.
## Accepts a root dict or a spec dict ({"root": ...}).
static func root_cost(root_or_spec) -> int:
	if not (root_or_spec is Dictionary):
		return NOT_PURCHASABLE
	var res := root_check(_root_of(root_or_spec))
	return int(res.cost) if bool(res.ok) else NOT_PURCHASABLE

static func _join_names(ids: Array) -> String:
	var names: Array = ids.map(func(p): return Talents.el_name(String(p)))
	return " + ".join(names)

# ---------------------------------------------------------------- talents
static func _talent_id(t) -> String:
	if t is Dictionary:
		return String((t as Dictionary).get("id", ""))
	if t == null:
		return ""
	return String(t)

static func _talent_name(kind: String, id: String) -> String:
	var d := Talents.data(kind, id)
	return String(d.get("name", id))

## Talents a Choice player may buy for `kind` (physique / bone / eye): {id: cost} in data order.
## Pools exclude implant-only talents (annihilation_eye) and the forged / mastered tiers.
static func pool(kind: String) -> Dictionary:
	var out := {}
	if not Talents.KINDS.has(kind):
		return out
	var costs: Dictionary = TALENT_COST[kind]
	for id in Talents.KINDS[kind]:
		var d: Dictionary = Talents.KINDS[kind][id]
		var tier := String(d.get("tier", ""))
		if bool(d.get("implant_only", false)) or tier in EXCLUDED_TIERS:
			continue
		if costs.has(tier):
			out[String(id)] = int(costs[tier])
	return out

## Whether `kind` / `id` can be taken in Choice ("" and empty slots are always allowed = none).
static func is_purchasable(kind: String, id) -> bool:
	var tid := _talent_id(id)
	return tid == "" or pool(kind).has(tid)

## Cost of one talent pick in Choice: 0 for none, the tier cost for a purchasable talent (a cursed physique
## gives back 3, so -3), NOT_PURCHASABLE for anything a Choice player cannot take.
## Accepts an id, a slot dict {"id": ...} or null / "".
static func talent_cost(kind: String, id) -> int:
	var tid := _talent_id(id)
	if tid == "":
		return 0
	return int(pool(kind).get(tid, NOT_PURCHASABLE))

## Points spent on root + physique + bone + eye (negative when a cursed physique gives points back).
## Meaningful for valid picks; validate() reports the errors of invalid ones.
static func build_cost(spec: Dictionary) -> int:
	var total := root_cost(spec)
	for kind in KINDS:
		total += talent_cost(kind, spec.get(kind, ""))
	return total

# ---------------------------------------------------------------- attributes
## Attribute points a leftover budget buys: each unspent Choice point = +3 attribute points.
static func attr_points(left: int) -> int:
	return maxi(0, left) * ATTR_PER_POINT

## Attribute points that fit on the nine attributes without any passing the cap at birth (25).
static func attr_capacity(base_attrs: Dictionary) -> int:
	var room := 0
	for k in Attributes.LIST:
		var v := float(base_attrs.get(k, Attributes.AVG))
		if v < ATTR_CAP:
			room += int(floor(ATTR_CAP - v))
	return room

## Add placed attribute points (1 point = +1 attribute) to the rolled base attributes.
## Returns {ok, attrs, errors}: an unknown attribute, a negative or fractional amount, or a result above
## 25 at birth is an error and that entry is not applied. The input dicts are never changed.
static func apply_attrs(base_attrs: Dictionary, placement: Dictionary) -> Dictionary:
	var attrs := {}
	for k in Attributes.LIST:
		attrs[k] = float(base_attrs.get(k, Attributes.AVG))
	var errors: Array = []
	for k in placement:
		var key := String(k)
		if not Attributes.LIST.has(key):
			errors.append("Unknown attribute '%s'." % key)
			continue
		var raw = placement[k]
		if not (raw is int) and not (raw is float):
			errors.append("%s: placement must be a number of points." % Attributes.NAME[key])
			continue
		var amt := float(raw)
		if amt < 0.0 or not is_equal_approx(amt, roundf(amt)):
			errors.append("%s: placement must be a whole, non-negative amount." % Attributes.NAME[key])
			continue
		if amt == 0.0:
			continue
		var after := float(attrs[key]) + amt
		if after > ATTR_CAP + 0.0001:
			errors.append("%s would be %d at birth (the cap is %d)." % [Attributes.NAME[key], roundi(after), int(ATTR_CAP)])
			continue
		attrs[key] = after
	return {"ok": errors.is_empty(), "attrs": attrs, "errors": errors}

static func _placement_total(placement: Dictionary) -> int:
	var total := 0
	for k in placement:
		var raw = placement[k]
		if Attributes.LIST.has(String(k)) and ((raw is int) or (raw is float)):
			var v := float(raw)
			if v > 0.0 and is_equal_approx(v, roundf(v)):
				total += int(roundf(v))
	return total

# ---------------------------------------------------------------- whole build
## Check a Choice build against the 12-point budget.
## Returns {ok, spent, left, attr_points, placed, attr_left, unplaceable, attrs, errors}:
##   spent       points spent on root + talents (may be negative: a cursed physique gives 3 back)
##   left        BUDGET - spent
##   attr_points attribute points the leftover buys (left x 3, 0 when over budget or invalid)
##   placed      attribute points the spec's placement spends
##   attr_left   attribute points still unplaced
##   unplaceable attribute points of the pool that can never be placed under the 25 cap
##   attrs       base attributes + placement (when spec["attrs"] is given), else {}
##   errors      short reasons; ok is true when it is empty. Unspent attribute points are allowed to
##               stay unplaced (the 1.7 shop shows them; 1.6 simply begins).
static func validate(spec: Dictionary) -> Dictionary:
	var errors: Array = []
	var root_res := root_check(_root_of(spec))
	for e in root_res.errors:
		errors.append(e)
	var invalid_pick := not bool(root_res.ok)
	var spent := 0 if bool(root_res.ok) else NOT_PURCHASABLE
	if bool(root_res.ok):
		spent = int(root_res.cost)
	for kind in KINDS:
		var id := _talent_id(spec.get(kind, ""))
		if id == "":
			continue
		var p := pool(kind)
		if p.has(id):
			spent += int(p[id])
		else:
			invalid_pick = true
			spent += NOT_PURCHASABLE
			errors.append("%s is not available in Choice." % _talent_name(kind, id))
	var left := BUDGET - spent
	var over := not invalid_pick and spent > BUDGET
	if over:
		errors.append("Over budget: %d / %d points." % [spent, BUDGET])
	var pool_pts := attr_points(left)
	var base_raw = spec.get("attrs", {})
	var base: Dictionary = base_raw if base_raw is Dictionary else {}
	var place_raw = spec.get("placement", {})
	var placement: Dictionary = place_raw if place_raw is Dictionary else {}
	var res: Dictionary = {"ok": true, "attrs": {}, "errors": []}
	if not base.is_empty() or not placement.is_empty():
		res = apply_attrs(base, placement)
		for e in res.errors:
			errors.append(e)
	var placed := _placement_total(placement)
	if placed > pool_pts and not over and not invalid_pick:
		errors.append("Too many attribute points placed: %d of %d." % [placed, pool_pts])
	var unplaceable := 0
	if not invalid_pick:
		unplaceable = maxi(0, pool_pts - attr_capacity(base))
	return {"ok": errors.is_empty(), "spent": spent, "left": left, "attr_points": pool_pts, "placed": placed,
		"attr_left": maxi(0, pool_pts - placed), "unplaceable": unplaceable,
		"attrs": (res.attrs as Dictionary) if not base.is_empty() else {}, "errors": errors}
