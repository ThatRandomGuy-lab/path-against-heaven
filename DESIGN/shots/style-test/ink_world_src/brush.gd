extends Node2D
## Ink trees and small townspeople, drawn in code (placeholders for the test).
var items := []
const INK := Color(0.13,0.12,0.14)
var r := RandomNumberGenerator.new()
func _draw() -> void:
	for i in items:
		r.seed = int(i.get("seed",1)); var at: Vector2 = i.at; var s: float = i.s
		draw_set_transform(at, 0.0, Vector2(s*float(i.get("dir",1)), s))
		match i.kind:
			"willow": _willow()
			"pine": _pine()
			"strands": _strands()
			"folk": _folk(i)
			"shade": draw_colored_polygon(_oval(Vector2.ZERO, i.r.x, i.r.y), Color(0.16,0.15,0.16,i.get("a",0.16)))
func _oval(c: Vector2, a: float, b: float, n := 24) -> PackedVector2Array:
	var p := PackedVector2Array()
	for k in n: p.append(c+Vector2(cos(TAU*k/n)*a, sin(TAU*k/n)*b))
	return p
func _limb(pts: Array, w0: float, w1: float, col: Color) -> void:
	var c := Curve2D.new()
	for k in pts.size():
		var t: Vector2 = (pts[mini(k+1,pts.size()-1)]-pts[maxi(k-1,0)])*0.18
		c.add_point(pts[k], -t, t)
	var b := c.tessellate(4); var l := PackedVector2Array(); var q := PackedVector2Array()
	for k in b.size():
		var d := (b[mini(k+1,b.size()-1)]-b[maxi(k-1,0)]).normalized().orthogonal()
		var w := lerpf(w0,w1,float(k)/(b.size()-1))*r.randf_range(0.86,1.14)
		l.append(b[k]+d*w); q.append(b[k]-d*w)
	for k in b.size()-1:
		draw_colored_polygon(PackedVector2Array([l[k],l[k+1],q[k+1]]),col); draw_colored_polygon(PackedVector2Array([l[k],q[k+1],q[k]]),col)
	draw_polyline(l,INK,2.2,true); draw_polyline(q,INK,1.5,true)
func _willow_fall(a: Vector2, ln: float, sway: float, col: Color) -> void:
	var p := PackedVector2Array(); var n := int(ln/9.0)
	for k in n+1:
		var t := float(k)/n
		p.append(a+Vector2(sway*t*t+4.0*sin(t*5.0+a.x), ln*t))
	draw_polyline(p, Color(0.28,0.31,0.22,0.55), 1.1, true)
	for k in range(1,p.size()):
		for sd in [-1.0,1.0]:
			if r.randf()<0.8:
				var e := p[k]+Vector2(sd*r.randf_range(1.2,3.6), r.randf_range(11,19)); var c := col.lightened(r.randf_range(-0.12,0.16)); c.a=0.8
				draw_line(p[k],e,c,r.randf_range(1.2,2.4),true)
func _willow() -> void:
	var bark := Color(0.40,0.36,0.33)
	var tips := []
	_limb([Vector2(0,0),Vector2(-10,-110),Vector2(12,-210),Vector2(6,-290)],19,9,bark)
	for b in [[Vector2(10,-200),Vector2(70,-285),Vector2(150,-318)],[Vector2(6,-215),Vector2(-60,-300),Vector2(-140,-322)],[Vector2(6,-285),Vector2(30,-350),Vector2(86,-388)],[Vector2(6,-285),Vector2(-30,-352),Vector2(-70,-380)]]:
		_limb(b,8,2.5,bark)
		for k in 13:
			var t := 0.3+0.75*k/12.0; tips.append((b[1] as Vector2).lerp(b[2],t)+Vector2(r.randf_range(-16,16),r.randf_range(-14,8)))
	for k in 16: tips.append(Vector2(r.randf_range(-70,80),r.randf_range(-400,-360)))
	for t in tips:
		var o := _oval(t+Vector2(0,24),r.randf_range(24,44),r.randf_range(16,30)); draw_colored_polygon(o,Color(0.53,0.60,0.40,0.16))
	for t in tips:
		_willow_fall(t,r.randf_range(90,235),r.randf_range(-6,20),Color(0.42,0.52,0.30))
func _strands() -> void:
	_limb([Vector2(40,-40),Vector2(-120,8),Vector2(-300,14),Vector2(-430,40)],9,2,Color(0.33,0.3,0.28))
	for k in 34: _willow_fall(Vector2(-430+k*13.5+r.randf_range(-6,6), 30-k*1.2), r.randf_range(70,210), r.randf_range(4,26), Color(0.36,0.46,0.27))
func _pine() -> void:
	var bark := Color(0.42,0.34,0.30)
	_limb([Vector2(0,0),Vector2(-26,-100),Vector2(8,-190),Vector2(-18,-300),Vector2(20,-390)],20,6,bark)
	_limb([Vector2(4,-180),Vector2(70,-215),Vector2(140,-215)],8,3,bark); _limb([Vector2(-16,-250),Vector2(-90,-275),Vector2(-150,-268)],7,3,bark)
	for c in [Vector2(135,-228),Vector2(-140,-282),Vector2(60,-318),Vector2(-60,-368),Vector2(24,-416)]:
		for k in 5: draw_colored_polygon(_oval(c+Vector2((k-2)*28,-6-7*(2-absf(k-2))),32,17),Color(0.36,0.45,0.38,0.62))
		for k in 95:
			var x := r.randf_range(-88,88); var y := r.randf_range(-24,12)*(1.0-absf(x)/120.0); var a := -PI/2+x/88.0*1.0+r.randf_range(-.35,.35)
			draw_line(c+Vector2(x,y),c+Vector2(x,y)+Vector2(cos(a),sin(a))*r.randf_range(10,18),Color(0.15,0.21,0.18,0.62),1.5,true)
func _fill(p: Array, col: Color, w := 1.7) -> void:
	var v := PackedVector2Array(p); draw_colored_polygon(v,col); v.append(v[0]); draw_polyline(v,INK,w,true)
func _folk(i: Dictionary) -> void:   # about 100 high, long robe, cloth shoes, facing right
	var c: Color = i.col; var under := Color(0.86,0.83,0.76); var skin := Color(0.86,0.72,0.60); var hair: Color = i.get("hair",Color(0.17,0.16,0.18))
	var back: bool = i.get("back",false)
	draw_colored_polygon(_oval(Vector2(6,0),24,5),Color(0.16,0.15,0.16,0.2))
	_fill([Vector2(-9,-5),Vector2(0,-5),Vector2(1,0),Vector2(-10,0)],INK,1.0); _fill([Vector2(4,-5),Vector2(12,-5),Vector2(16,0),Vector2(4,0)],INK,1.0)
	_fill([Vector2(-9,-80),Vector2(8,-80),Vector2(11,-52),Vector2(18,-6),Vector2(6,-3),Vector2(-6,-4),Vector2(-17,-7),Vector2(-11,-52)],c)
	draw_colored_polygon(PackedVector2Array([Vector2(-9,-78),Vector2(-3,-78),Vector2(-4,-50),Vector2(-7,-5),Vector2(-16,-8),Vector2(-10,-52)]),c.darkened(0.22))
	draw_line(Vector2(3,-48),Vector2(7,-6),INK,1.1,true); draw_line(Vector2(-3,-46),Vector2(-5,-12),Color(INK,0.6),0.9,true)
	if not back: draw_polyline(PackedVector2Array([Vector2(-3,-81),Vector2(3,-70),Vector2(9,-81)]),under,2.6,true)
	_fill([Vector2(-11,-55),Vector2(11,-55),Vector2(12,-50),Vector2(-12,-50)],i.get("belt",Color(0.3,0.25,0.23)),1.0)
	if i.get("front_arm",0)==1:   # reaching out
		_fill([Vector2(-3,-78),Vector2(7,-77),Vector2(27,-62),Vector2(24,-50),Vector2(8,-58)],c.lightened(0.06)); draw_circle(Vector2(28,-59),2.6,skin)
	else:
		_fill([Vector2(-7,-79),Vector2(3,-78),Vector2(7,-58),Vector2(13,-46),Vector2(3,-38),Vector2(-6,-50)],c.lightened(0.06)); draw_circle(Vector2(12,-45),2.4,skin)
	draw_rect(Rect2(-2.5,-86,5,7),skin.darkened(0.15))
	_fill(Array(_oval(Vector2(0.5,-92),7.4,8.6,18)),hair if back else skin,1.3)
	if not back:
		draw_colored_polygon(PackedVector2Array([Vector2(-7.6,-90),Vector2(-7,-98),Vector2(-1,-101.5),Vector2(6,-99),Vector2(7.6,-95),Vector2(1,-95.5),Vector2(-2.5,-91),Vector2(-3.4,-85)]),hair)
		draw_line(Vector2(4,-92),Vector2(6.4,-92),INK,1.1,true)
	if i.get("long",false): _fill([Vector2(-8,-95),Vector2(-2,-92),Vector2(-5,-60),Vector2(-10,-58)],hair,0.8)
	_fill(Array(_oval(Vector2(-1.5,-103),3.8,3.3,12)),hair,1.0)
	match i.get("prop",""):
		"umbrella":
			draw_line(Vector2(12,-45),Vector2(10,-128),Color(0.35,0.25,0.18),1.8,true)
			_fill([Vector2(-30,-112),Vector2(-12,-126),Vector2(10,-131),Vector2(32,-126),Vector2(50,-112),Vector2(30,-115),Vector2(10,-113),Vector2(-10,-115)],Color(0.74,0.36,0.29))
			for x in [-10,30]: draw_line(Vector2(10,-131),Vector2(x,-115),INK,0.8,true)
		"pole":
			draw_line(Vector2(-44,-82),Vector2(46,-80),Color(0.4,0.3,0.2),2.6,true)
			for x in [-42,44]:
				draw_line(Vector2(x,-81),Vector2(x-8,-38),INK,0.8,true); draw_line(Vector2(x,-81),Vector2(x+8,-38),INK,0.8,true)
				_fill([Vector2(x-13,-38),Vector2(x+13,-38),Vector2(x+9,-20),Vector2(x-9,-20)],Color(0.66,0.53,0.35))
		"hat": _fill([Vector2(-19,-96),Vector2(0,-110),Vector2(20,-96),Vector2(0,-93)],Color(0.76,0.66,0.46))
		"sword": draw_line(Vector2(-16,-90),Vector2(9,-36),Color(0.25,0.2,0.2),2.8,true); draw_line(Vector2(-20,-99),Vector2(-16,-90),Color(0.66,0.5,0.3),2.8,true)
