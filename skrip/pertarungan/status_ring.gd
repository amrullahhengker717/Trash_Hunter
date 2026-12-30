extends Node2D

const FONT := preload("res://aset/font/barlow_condensed/BarlowCondensed-BlackItalic.ttf")
const MALAM := Color("0a1124")
const EMAS := Color("ffcf45")
const TENGAH := Vector2(68,63)
const WARNA := [Color("2ee4c0"),Color("ff6050")]
var arena
var kepala := Sprite2D.new()
var ikon := preload("res://skrip/pertarungan/sorot.gd").new()
var bekas := Vector2.ONE
var jeda := Vector2.ZERO
var masker_lawan: Polygon2D

func bingkai() -> Polygon2D:
	var mask := Polygon2D.new()
	var titik := PackedVector2Array()
	for i in 64:
		titik.append(Vector2.from_angle(TAU*i/64.)*40.)
	mask.polygon = titik
	mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	add_child(mask)
	return mask

func _ready() -> void:
	z_index = 1
	var kiri := bingkai()
	kiri.position = TENGAH
	ikon.potret = true
	ikon.scale = Vector2.ONE*.192
	ikon.position.y = 6.
	kiri.add_child(ikon)
	masker_lawan = bingkai()
	masker_lawan.add_child(kepala)

func pasang(ring, wajah: Sprite2D) -> void:
	arena = ring
	bekas = rasio()
	jeda = Vector2.ZERO
	ikon.queue_redraw()
	kepala.texture = wajah.texture
	kepala.hframes = wajah.hframes
	kepala.vframes = wajah.vframes
	kepala.frame = wajah.frame
	kepala.scale = Vector2.ONE * 95./kepala.get_rect().size.x
	kepala.position.y = -8. if wajah.name==&"KepalaBotol" else -3.
	queue_redraw()

func rasio() -> Vector2:
	return Vector2(arena.player_hp,arena.monster_hp)/Vector2(maxi(1,arena.player_max_hp),maxi(1,arena.monster_max_hp))

func _process(dt: float) -> void:
	if not is_visible_in_tree() or not arena: return
	var hp := rasio()
	for i in 2:
		if hp[i] >= bekas[i]:
			bekas[i] = hp[i]
			jeda[i] = .14
		else:
			jeda[i] = maxf(0.,jeda[i]-dt)
			if jeda[i]<=0.: bekas[i] = move_toward(bekas[i],hp[i],dt*1.15)
	masker_lawan.position = Vector2(get_viewport_rect().size.x-TENGAH.x,TENGAH.y)
	queue_redraw()

# Koordinat lokal dari sudut masing-masing petinju. Bentuk miring mengikuti
# ujung bar hingga HP habis, termasuk saat tersisa satu poin.
func pita(x: float,y: float,w: float,h: float,cat: Color) -> void:
	if w<.5: return
	var miring := minf(h*.51,w*.65)
	draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+w,y),Vector2(x+w-miring,y+h),Vector2(x,y+h)]),cat)

func teks(s: String,x: float,y: float,batas: float,ukuran: int,kanan: bool,cat: Color) -> void:
	while ukuran>13 and FONT.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,ukuran).x>batas:
		ukuran -= 1
	draw_string(FONT,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_RIGHT if kanan else HORIZONTAL_ALIGNMENT_LEFT,batas,ukuran,cat)

func _draw() -> void:
	if not arena: return
	var lebar := get_viewport_rect().size.x
	var hp := rasio()
	for i in 2:
		var balik := i==1
		var sisi := -1. if balik else 1.
		var energi: float = arena.daya.lawan if balik else arena.daya.energi
		var c: Color = WARNA[i]
		var nama: String = arena.monster_info.get("name","Monster") if balik else GameManager.profil
		var nilai := "%d / %d" % ([arena.monster_hp,arena.monster_max_hp] if balik else [arena.player_hp,arena.player_max_hp])
		draw_set_transform(Vector2(lebar*i,0),0,Vector2(sisi,1))
		pita(70,20,368,63,Color("050818bb"))
		pita(70,16,368,63,MALAM)
		pita(70,16,368,3,c)
		pita(77,48,342,26,Color("2d3953"))
		pita(100,50,316*bekas[i],22,Color("fff1bc"))
		pita(100,50,316*hp[i],22,c.darkened(.26))
		pita(100,50,316*hp[i],17,c)
		pita(100,50,316*hp[i],3,c.lightened(.57))
		for j in range(1,5):
			var x := 100.+63.2*j
			draw_line(Vector2(x+4,50),Vector2(x-4,72),Color("09132166"),2.,true)
		pita(78,76,310,21,MALAM)
		pita(98,79,278,12,Color("39415b"))
		pita(98,79,2.78*energi,12,EMAS)
		pita(98,79,2.78*energi,3,Color("fffaa2"))
		for j in range(1,4):
			var x := 98.+69.5*j
			draw_line(Vector2(x+2,79),Vector2(x-2,91),MALAM,3.,true)
		draw_circle(TENGAH+Vector2.DOWN*3.,53.,Color("060a15b5"),true,-1,true)
		draw_circle(TENGAH,52.,MALAM,true,-1,true)
		draw_arc(TENGAH,46.,0,TAU,80,c,5.,true)
		draw_circle(TENGAH,40.,c.darkened(.45),true,-1,true)
		var prog := 1.
		if not balik and arena.attack_cooldown>0:
			prog = 1.-arena.attack_cooldown/maxf(.001,arena.durasi_cooldown)
			draw_arc(TENGAH,46.,-PI*.5,TAU*(1.-prog)-PI*.5,72,Color("29304b"),6.,true)
		if energi>=100.:
			draw_arc(TENGAH,49.,0,TAU,80,EMAS,4.,true)
		draw_set_transform(Vector2.ZERO)
		teks(nama.to_upper(),lebar-299 if balik else 116,42,183,25,balik,Color.WHITE)
		teks(nilai,lebar-412 if balik else 304,41,108,21,not balik,c.lightened(.48))
		var titik := Vector2(lebar-395 if balik else 395,88)
		draw_circle(titik,13,MALAM,true,-1,true)
		draw_colored_polygon(PackedVector2Array([titik+Vector2(0,-9),titik+Vector2(7,-9),titik+Vector2(1,-1),titik+Vector2(6,-1),titik+Vector2(-5,10),titik+Vector2(-2,2),titik+Vector2(-7,2)]),EMAS)
