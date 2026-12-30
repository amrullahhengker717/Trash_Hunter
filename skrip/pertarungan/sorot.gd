extends Node2D

const E := preload("res://skrip/pertarungan/emblem.gd")
const FONT := preload("res://aset/font/barlow_condensed/BarlowCondensed-BlackItalic.ttf")
const TINTA := Color("20192a")
const KULIT := Color("ffbc87")
const PUTIH := Color("fff9e9")
const SARUNG := preload("res://aset/gambar/monster/sarung_ring.svg")
var potret := false
var tint := ShaderMaterial.new()
var id := 0
var t := 0.
var c := Color.WHITE

func mulai(pilihan: int) -> void:
	id = pilihan
	tint.shader = preload("res://skrip/karakter/seragam.gdshader")
	tint.set_shader_parameter("hanya_tekstur",true)
	tint.set_shader_parameter("baju",Color.WHITE)
	tint.set_shader_parameter("warna",GameManager.sarung!="Merah")
	tint.set_shader_parameter("sarung",Color(GameManager.TOKO[GameManager.sarung][3]))
	material = tint
	c = E.WARNA[id]
	show()
	pose(0)

func pose(dt: float) -> void:
	t = dt
	modulate.a = 1.-smoothstep(.94,1.08,t)
	queue_redraw()

func bentuk(data: Array, cat: Color, tebal := 0.) -> void:
	var pts := PackedVector2Array()
	for i in range(0,data.size(),2):
		pts.append(Vector2(data[i],data[i+1]))
	draw_colored_polygon(pts,cat)
	if tebal>0:
		pts.append(pts[0])
		draw_polyline(pts,TINTA,tebal,true)

func oval(p: Vector2,r: Vector2,cat: Color,garis := 0.) -> void:
	var pts := PackedVector2Array()
	for j in 40:
		pts.append(p+r*Vector2.from_angle(j*TAU/40.))
	draw_colored_polygon(pts,cat)
	if garis>0:
		pts.append(pts[0])
		draw_polyline(pts,TINTA,garis,true)

func wajah(teriak: float) -> void:
	var kain := Color(GameManager.TOKO[GameManager.baju][3])
	bentuk([-277,368,-239,226,-176,163,-66,125,62,125,182,163,246,234,286,368],kain,9)
	bentuk([-199,355,-184,187,-54,325,-17,351,81,224,166,186,126,355],kain.darkened(.21))
	bentuk([-70,123,1,182,65,122,124,162,71,236,0,187,-74,234,-122,163],kain,7)
	bentuk([-31,185,32,185,17,220,44,366,-45,366,-16,219],Color("c32835"),7)
	bentuk([-178,14,-211,-48,-171,-47,-216,-109,-144,-100,-173,-151,145,-154,195,-100,164,-97,219,-48,183,-47,164,52],Color("392931"),9)
	for s in [-1,1]:
		oval(Vector2(s*141,58),Vector2(36,43),KULIT,8)
		oval(Vector2(s*149,59),Vector2(15,22),Color("d57c60"))
	var menton := 157.+20*teriak
	bentuk([-145,-46,143,-44,133,70,100,114,41,menton-6,0,menton,-42,menton-6,-108,112,-136,65],KULIT,9)
	bentuk([-133,14,-101,100,-34,menton-12,0,menton-6,49,menton-19,-18,menton-22,-80,91,-96,42],Color("ec906b"))
	bentuk([-131,-41,138,-51,117,12,69,-7,2,30,-62,-8,-108,24],Color("d7805e"))
	for s in [-1,1]:
		var x: float = 64*s
		oval(Vector2(x,43),Vector2(40,37),PUTIH,5)
		oval(Vector2(x-9*s,42),Vector2(21,33),TINTA)
		oval(Vector2(x-9*s,55),Vector2(14,12),Color("6e3c32"))
		oval(Vector2(x-13*s,42),Vector2(13,24),Color("130f1d"))
		draw_circle(Vector2(x-2*s,26),7.,Color.WHITE)
		bentuk([16*s,34,36*s,11,100*s,-6,120*s,1,94*s,8,34*s,36],TINTA)
		bentuk([78*s,84,108*s,74,99*s,84],Color("ba6953"))
	bentuk([-4,70,-13,85,8,85],Color("b76046"))
	bentuk([-48,112,-24,100,23,100,47,110,33,121+teriak*26,-29,121+teriak*26],Color("551427"),6)
	bentuk([-41,111,-22,104,22,104,41,111,27,117,-28,117],PUTIH)
	if teriak>.1:
		oval(Vector2(0,119+18*teriak),Vector2(23,8*teriak),Color("ff6b78"))
	bentuk([-159,44,-171,-29,-198,-64,-139,-62,-166,-116,164,-110,140,-64,182,-73,149,-15,129,35,99,-18,70,-46,24,14,5,-30,-25,6,-63,-40,-104,-8,-117,38,-133,9],Color("382531"),8)
	bentuk([-137,-47,-100,-68,-67,-52,-97,-44,-117,-14],Color("68433b"))
	bentuk([-161,-76,-146,-153,-103,-206,-30,-229,41,-228,113,-196,145,-152,162,-79,84,-95,-5,-97,-88,-92],Color("d3293f"),9)
	bentuk([-81,-96,-78,-176,-52,-208,-5,-224,50,-213,78,-184,84,-94],PUTIH,6)
	bentuk([-42,-100,-39,-145,-22,-158,23,-158,42,-145,44,-98],TINTA)
	bentuk([-36,-104,-35,-124,36,-124,38,-104],Color("c72836"))
	bentuk([-161,-75,-83,-96,3,-102,95,-95,163,-76,125,-50,34,-60,-56,-57,-128,-48],Color("a41d36"),8)
	bentuk([-129,-81,-49,-94,28,-95,120,-83,23,-85],Color("ff8976"))

func sarung(s: float,p: Vector2,rot: float,k: float) -> void:
	draw_set_transform(p,-rot,Vector2(s*k,k))
	bentuk([-60,78,49,68,67,275,9,292,-54,246],KULIT,7)
	bentuk([-58,109,-15,112,-6,254,-49,221],Color("d88364"))
	draw_texture_rect(SARUNG,Rect2(-124,-134,248,268),false)

func _draw() -> void:
	if potret:
		wajah(0.)
		return
	var ukuran := get_viewport_rect().size
	var pusat := ukuran*.5
	var ledak := maxf(1.-absf(t-.24)/.09,1.-absf(t-.50)/.085)
	ledak = maxf(0,ledak)
	var teriak := smoothstep(.58,.72,t)
	var skala := (.87+.13*smoothstep(0,.21,t)+.15*teriak)*minf(ukuran.x/1152.,ukuran.y/648.)
	var fokus := pusat+Vector2(0,-37+40*(1-smoothstep(0,.22,t))+ledak*6-18*teriak)
	draw_rect(Rect2(Vector2.ZERO,ukuran),Color("100f23"))
	for i in 68:
		var v := Vector2.from_angle(i*2.4)
		var q := fokus+v*(164+fposmod(i*47.-t*620.,250.))
		var lebar := v.orthogonal()*(11+8*cos(i))
		draw_colored_polygon(PackedVector2Array([q,q+v*1120+lebar*6,q+v*1120-lebar*6]),Color(c,.24+.14*sin(i)))
		draw_line(q,q+v*1100,Color(c,.92),2+3*ledak,true)
	for s in [-1.,1.]:
		var p := fokus+Vector2(s*190,160)*skala
		draw_line(p,p+Vector2(s*78,205)*skala,TINTA,123*skala,true)
		draw_line(p,p+Vector2(s*78,205)*skala,KULIT,105*skala,true)
	var putar := .032*sin(t*12.)+.05*(1-teriak)
	draw_set_transform(fokus,putar,Vector2.ONE*skala)
	wajah(teriak)
	draw_set_transform(Vector2.ZERO)
	var rapat := maxf(smoothstep(.025,.24,t)*(1-smoothstep(.25,.36,t)),smoothstep(.36,.50,t)*(1-smoothstep(.52,.72,t)))
	for s in [-1.,1.]:
		var x := 221.-96.*rapat+17*teriak
		var y := 82.+51*rapat+75*teriak
		var rot: float = s*(.18+rapat*.71)
		var besar := 1.+.08*rapat
		match id:
			E.PISTOL:
				besar += .54*maxf(0,1-absf(t-(.24 if s<0 else .5))/.18)
				x += 50*rapat
				rot *= .31
			E.PETIR:
				y += s*86*sin(t*13)
				x += 66*rapat
				rot = s*.46
			E.ES:
				y += s*(103*rapat)
				x -= 52*rapat
				rot = s*1.15
			E.TOPAN:
				y += s*98*sin(t*12)
				x += 96*rapat
				rot = s*(.50+.40*sin(t*12))
			E.METEOR:
				if s>0:
					y -= 300*teriak
					besar += .43*teriak
					rot = .07
		sarung(-s,fokus+Vector2(s*x,y)*skala,rot,skala*besar)
	draw_set_transform(Vector2.ZERO)
	if ledak>.04:
		var q := fokus+Vector2.DOWN*116*skala
		for i in 17:
			var v := Vector2.from_angle(i*2.4)
			var n := v.orthogonal()*13*ledak
			draw_colored_polygon(PackedVector2Array([q-n,q+v*ledak*(208+100*sin(i)),q+n]),c.lightened(.65))
		draw_circle(q,42*ledak,Color.WHITE)
	var label: String = E.JURUS[id].to_upper()
	draw_set_transform(Vector2(36-230*(1-smoothstep(0,.18,t)),ukuran.y-63),-.066,Vector2.ONE*skala)
	var panjang := FONT.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,64).x
	bentuk([-75,-73,panjang+71,-73,panjang+38,25,-75,25],TINTA)
	bentuk([-75,19,panjang+45,19,panjang+20,31,-75,31],c)
	draw_string(FONT,Vector2.ZERO,label,HORIZONTAL_ALIGNMENT_LEFT,-1,64,PUTIH)
