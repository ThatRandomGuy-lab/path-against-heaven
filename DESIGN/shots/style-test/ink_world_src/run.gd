extends SceneTree
var D := ""
var W := Vector2(1920,1080)
func vp(sz: Vector2, clear := true) -> SubViewport:
	var v := SubViewport.new(); v.size = sz; v.transparent_bg = clear; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.msaa_2d = Viewport.MSAA_4X; root.add_child(v); return v
func sh(n: String, p := {}) -> ShaderMaterial:
	var s := Shader.new(); s.code = FileAccess.get_file_as_string(D+n+".gdshader"); var m := ShaderMaterial.new(); m.shader = s
	for k in p: m.set_shader_parameter(k,p[k])
	return m
func pic(par: Node, tex: Texture2D, sz: Vector2, mat: Material = null) -> TextureRect:
	var t := TextureRect.new(); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.texture = tex; t.size = sz; t.material = mat; par.add_child(t); return t
func brush(par: Node, items: Array) -> void:
	var b: Node2D = load(D+"brush.gd").new(); b.items = items; par.add_child(b)
func house(par: Node, plan: String, x: float, y: float, s: float) -> void:
	var b = load("res://scripts/core/building.gd").new(); par.add_child(b)
	if plan.contains("/") or plan == "barrel": b._piece(plan, Vector2.ZERO)
	else:
		var n: int = b.PLANS[plan].get("bays",[0,0]).size()
		brush(par,[{"kind":"shade","at":Vector2(x,y-2),"s":1.0,"r":Vector2((n*88+50)*s,15*s+5),"a":0.22}]); par.move_child(b,-1)
		b.build(b.PLANS[plan])
	b.position = Vector2(x,y); b.scale = Vector2(s,s)
func layer(items: Array, sz: Vector2) -> SubViewport:
	var v := vp(sz)
	for i in items:
		if i is Array: house(v,i[0],i[1],i[2],i[3])
		else: brush(v,[i])
	return v
func f(x: float, y: float, s: float, col: Color, e := {}) -> Dictionary:
	var d := {"kind":"folk","at":Vector2(x,y),"s":s,"col":col}; d.merge(e); return d
func shot(v: SubViewport, n: String) -> void:
	for k in 6: await process_frame
	await RenderingServer.frame_post_draw
	v.get_texture().get_image().save_png(D+"out/"+n+".png")
func mist(v: Node, sz: Vector2, y: float, h: float, a: float) -> void:
	var g := Gradient.new(); g.offsets=[0.0,0.5,1.0]; g.colors=[Color(.92,.92,.89,0),Color(.92,.92,.89,a),Color(.92,.92,.89,0)]
	var t := GradientTexture2D.new(); t.gradient=g; t.fill_from=Vector2(0,0); t.fill_to=Vector2(0,1); var p := pic(v,t,Vector2(sz.x,h)); p.stretch_mode=TextureRect.STRETCH_SCALE; p.position.y=y-h/2
func _initialize() -> void:
	D = OS.get_environment("INKDIR")
	await process_frame
	var TV = load("res://scripts/ui/town_view.gd")
	var before := vp(W,false); var tv = TV.new(); before.add_child(tv); tv.loc="qinghe_city"; tv.district="market"; tv._build(false)
	for c in tv.get_children(): if not c in [tv.pic,tv.world_box]: c.visible=false
	await shot(before,"town_before")
	var blue := Color(.42,.5,.6); var grn := Color(.48,.57,.47); var brn := Color(.58,.48,.38); var red := Color(.62,.3,.27); var gry := Color(.6,.6,.58); var plum := Color(.5,.4,.48)
	var town := vp(W,false)
	pic(town,preload_white(),W,sh("ground"))
	pic(town,load("res://art/towns/qinghe_city.jpg"),W,sh("ink",{"sat":.38,"haze":.42,"cut":.45,"ink":.7,"warp":2.6}))
	var L1 := layer([["c_house",560,520,.27],["c_house2",985,512,.28],["c_house",1235,520,.25],["c_house2",1790,540,.3],{"kind":"willow","at":Vector2(1010,560),"s":.52,"seed":4}],W)
	pic(town,L1.get_texture(),W,sh("ink",{"sat":.4,"haze":.36,"base_mist":.5,"base_y":.5,"seed":1.0}))
	mist(town,W,560,150,.6)
	var L2 := layer([["c_pills",770,640,.45],["c_auction",1190,650,.45],{"kind":"willow","at":Vector2(975,690),"s":.72,"seed":2},["c_gate",1462,716,.56],["c_tavern",330,716,.55],
		f(700,690,.62,gry),f(724,693,.6,brn,{"dir":-1}),f(1010,722,.66,blue,{"prop":"umbrella"}),f(1130,716,.66,plum,{"dir":-1,"long":true}),f(1372,752,.72,red,{"prop":"sword"}),f(1548,752,.72,red,{"prop":"sword","dir":-1}),f(480,752,.74,grn,{"back":true})],W)
	pic(town,L2.get_texture(),W,sh("ink",{"sat":.52,"haze":.13,"seed":2.0}))
	mist(town,W,748,120,.33)
	var L3 := layer([{"kind":"pine","at":Vector2(1880,800),"s":.95,"seed":3},["city/stall_blue",655,862,.68],["city/stall_red",1245,880,.72],
		f(600,884,.98,brn,{"front_arm":1}),f(745,888,1.0,plum,{"dir":-1,"long":true}),f(905,850,.92,gry,{"prop":"pole"}),f(1080,866,.95,blue,{"dir":-1,"prop":"hat"}),f(1165,902,1.02,grn,{"front_arm":1}),f(1345,900,1.0,brn,{"dir":-1,"hair":Color(.7,.7,.7)}),
		["c_store",235,994,.68],["c_smith",1728,1004,.66],
		f(500,1000,1.22,blue,{"dir":-1,"prop":"umbrella","long":true}),f(925,1012,1.28,Color(.8,.79,.75),{"back":true,"long":true,"prop":"sword"}),f(1010,1006,1.24,plum,{"dir":-1}),f(1420,1012,1.24,gry,{"prop":"pole","dir":-1})],W)
	pic(town,L3.get_texture(),W,sh("ink",{"sat":.62,"haze":.02,"seed":3.0}))
	var L4 := layer([{"kind":"strands","at":Vector2(1930,20),"s":1.15,"seed":5}],W)
	pic(town,L4.get_texture(),W,sh("ink",{"sat":.6,"haze":.0,"seed":4.0}))
	pic(town,preload_white(),W,sh("paper"))
	await shot(town,"town_after")
	await event()
	quit()
func preload_white() -> Texture2D:
	var i := Image.create(4,4,false,Image.FORMAT_RGBA8); i.fill(Color.WHITE); return ImageTexture.create_from_image(i)
func event() -> void:
	var E := Vector2(1020,1490)
	var PL = load("res://scripts/core/person_look.gd"); var r := RandomNumberGenerator.new(); r.seed=5
	var me: Dictionary = PL.make(r,"male","village"); me.hair={"id":"half_up","col":"26242e"}; me.face="sharp"; me.robe.col="c7d6ed"; me.beard=""; me.mark=""; me.skin=.2
	var a: Dictionary = PL.make(r,"female","village"); a.hair={"id":"high_bun","col":"33302f"}; a.face="gentle"; a.robe.col="b3c7ad"; a.mark=""; a.skin=.25
	var b: Dictionary = PL.make(r,"male","village"); b.hair={"id":"topknot","col":"3d2b21"}; b.face="rough"; b.robe.col="b8a399"; b.beard="full"; b.mark=""; b.skin=.55
	var lm: Array = PL.portrait(me,24.0,80.0); var la: Array = PL.portrait(a,31.0,80.0); var lb: Array = PL.portrait(b,46.0,80.0)
	var v := vp(E,false); var pv = load("res://scripts/ui/place_view.gd").new(); v.add_child(pv); pv.size=E
	var pl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/places.json")).places
	pv.show_place(pl["ev_city_market"]); pv.show_people([la,lb],lm)
	await shot(v,"event_before")
	var o := vp(E,false)
	pic(o,preload_white(),E,sh("ground",{"px":E,"hor":.36,"cx":.5}))
	var far := pic(o,load("res://art/towns/qinghe_city.jpg"),Vector2(E.x*2.0,E.y*.8),sh("ink",{"px":Vector2(2040,1190),"sat":.36,"haze":.46,"cut":.47,"ink":.65})); far.position=Vector2(-640,0)
	var l1 := layer([["c_auction",800,700,.62],{"kind":"willow","at":Vector2(470,740),"s":.95,"seed":2},["c_tavern",120,770,.78],["city/stall_red",850,830,.8],f(560,800,.95,Color(.42,.5,.6),{"prop":"umbrella"}),f(690,850,1.05,Color(.58,.48,.38),{"front_arm":1}),f(430,850,1.05,Color(.5,.4,.48),{"dir":-1,"long":true})],E)
	pic(o,l1.get_texture(),E,sh("ink",{"px":E,"sat":.48,"haze":.2,"seed":2.0}))
	mist(o,E,900,520,.55)
	var PP = load("res://scripts/ui/person_portrait.gd")
	# [layers, middle of the head x, top y, size, tilt, skew, haze]
	for q in [[lb,.535,.455,.90,-.03,0.0,.12],[la,.225,.465,.99,.05,0.0,.03],[lm,.80,.40,1.09,-.04,0.0,.0]]:
		var pvp := vp(E); var p = PP.new(); pvp.add_child(p); p.show_layers(q[0]); p.widen()
		p.size=Vector2(624,912)*q[3]; p.pivot_offset=Vector2(322,700)*q[3]; p.position=Vector2(E.x*q[1]-322*q[3],E.y*q[2]); p.rotation=q[4]
		pic(o,pvp.get_texture(),E,sh("ink",{"px":E,"sat":.78,"haze":q[6],"warp":.45,"thin":.15,"ink":.35,"wash":.22,"seed":q[1]*9.0}))
		if q[6]>.1: mist(o,E,1330,560,.4)
	var l4 := layer([{"kind":"strands","at":Vector2(1040,10),"s":1.3,"seed":5}],E); pic(o,l4.get_texture(),E,sh("ink",{"px":E,"sat":.6,"seed":4.0}))
	pic(o,preload_white(),E,sh("paper",{"px":E}))
	await shot(o,"event_after")
