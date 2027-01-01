extends Node2D

const E := preload("res://skrip/pertarungan/emblem.gd")
const TINTA := Color("20192a")
const KULIT := Color("ffbc87")
const PUTIH := Color("fff9e9")
var orbit: Node2D
var dekat: AnimatedSprite2D
var penutup := false:
	set(nilai):
		penutup = nilai
		if orbit: orbit.visible = not nilai
		dekat.visible = nilai
var tangan := 1.
var potret := false
var id := 0
var t := 0.
var c := Color.WHITE

func mulai(pilihan: int, pemain: AnimatedSprite2D) -> void:
	if not orbit:
		orbit = preload("res://skrip/pertarungan/orbit.gd").new()
		add_child(orbit)
		dekat = AnimatedSprite2D.new()
		add_child(dekat)
	orbit.justin.pasang(pemain)
	dekat.sprite_frames = pemain.sprite_frames
	dekat.material = pemain.material
	dekat.texture_filter = pemain.texture_filter
	dekat.offset = pemain.offset
	id = pilihan
	penutup = false
	c = E.WARNA[id]
	show()
	pose(0)

func pose(dt: float) -> void:
	t = dt
	if not penutup and orbit: orbit.pose(id,t)
	modulate.a = 1.-smoothstep(.82 if penutup else .91,1.,t)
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

func seragam() -> void:
	var kain := Color(GameManager.TOKO[GameManager.baju][3])
	bentuk([-190,746,-186,407,-236,339,-239,226,-176,163,-66,125,62,125,182,163,246,234,236,339,188,407,198,746],kain,9)
	bentuk([-181,583,-188,389,-211,328,-179,197,-89,365,-153,326,-97,420,-159,388,-135,457,-161,436],kain.darkened(.21))
	bentuk([-70,123,1,182,65,122,124,162,71,236,0,187,-74,234,-122,163],kain,7)
	bentuk([-31,185,32,185,17,220,44,433,0,485,-45,433,-16,219],Color("c32835"),7)

func wajah(teriak: float) -> void:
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

func topi() -> void:
	bentuk([-161,-76,-146,-153,-103,-206,-30,-229,41,-228,113,-196,145,-152,162,-79,84,-95,-5,-97,-88,-92],Color("d3293f"),9)
	bentuk([-81,-96,-78,-176,-52,-208,-5,-224,50,-213,78,-184,84,-94],PUTIH,6)
	bentuk([-42,-100,-39,-145,-22,-158,23,-158,42,-145,44,-98],TINTA)
	bentuk([-36,-104,-35,-124,36,-124,38,-104],Color("c72836"))
	bentuk([-161,-75,-83,-96,3,-102,95,-95,163,-76,125,-50,34,-60,-56,-57,-128,-48],Color("a41d36"),8)
	bentuk([-129,-81,-49,-94,28,-95,120,-83,23,-85],Color("ff8976"))

func latar() -> void:
	var gelap := Color("0a0d21")
	draw_rect(Rect2(-1350,-600,2700,1200),gelap)
	for i in 55:
		var x := fposmod(i*53.,1660.)-830.
		var y := 440.-fposmod(i*119.+t*(530.+i*7.),900.)
		var v := Vector2(x*.16,-78.-32.*cos(i))
		var p := Vector2(x,y)
		var a := 16.+14.*cos(i)
		draw_colored_polygon(PackedVector2Array([p,p+v*2.6,p+Vector2(a,15)]),Color(c,.25+.2*sin(i)))
		draw_line(p,p+v*.3,Color("ffdb63"),3.,true)
	draw_set_transform(Vector2.ZERO)

func skala_layar() -> float:
	var layar := get_viewport_rect().size
	return minf(layar.x/1152.,layar.y/648.)

func _draw() -> void:
	if orbit and not penutup: return
	if potret:
		seragam()
		wajah(0.)
		topi()
		return
	var layar := get_viewport_rect().size
	var pusat := layar*.5
	var k := skala_layar()
	draw_set_transform(pusat,0,Vector2.ONE*k)
	latar()

# Rangkaian uppercut berjalan sekali di arena. Kamera dekat menyalin
# frame yang sama sesudah kombo mengatur waktu lambatnya.
func ikuti(pemain: AnimatedSprite2D) -> void:
	dekat.animation = pemain.animation
	dekat.set_frame_and_progress(pemain.frame,pemain.frame_progress)
	var k := skala_layar()
	var tarik := smoothstep(.0,.83,t)
	var zoom := (1.23+.29*tarik)*k
	dekat.scale = Vector2.ONE*zoom
	dekat.rotation = tangan*(-.055+.104*tarik)
	dekat.position = get_viewport_rect().size*.5 + Vector2(-tangan*40.*k,515.*zoom).rotated(dekat.rotation)
