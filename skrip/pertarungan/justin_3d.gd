extends Node2D

# Sendi di ruang ring, digambar dari belakang ke depan setelah proyeksi.
const E := preload("res://skrip/pertarungan/emblem.gd")
const WAJAH := preload("res://aset/gambar/karakter/justin_ekspresi.png")
const SARUNG := preload("res://aset/gambar/monster/sarung_ring.svg")
const TINTA := Color("1c1427")
const KULIT := Color("ffae72")
var kamera: Camera3D
var pusat := Vector2.ZERO
var tangan: Array[Vector2] = [Vector2.ZERO,Vector2.ZERO]
var bahu: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
var siku: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
var kepal: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
var dada := Transform3D.IDENTITY
var kepala := Vector3.ZERO
var ekspresi := 0
var miring := 0.
var kain := Color.WHITE
var dekat := 1
var lapis := Node2D.new()
var tint := ShaderMaterial.new()

func _ready() -> void:
	tint.shader = preload("res://skrip/karakter/seragam.gdshader")
	tint.set_shader_parameter("hanya_tekstur",true)
	tint.set_shader_parameter("baju",Color.WHITE)
	lapis.material = tint
	add_child(lapis)
	lapis.draw.connect(func():
		sarung(1-dekat)
		sarung(dekat)
	)

func pasang(asli: AnimatedSprite2D) -> void:
	var seragam := asli.material as ShaderMaterial
	kain = seragam.get_shader_parameter("baju")
	for parameter in ["warna","sarung"]:
		tint.set_shader_parameter(parameter,seragam.get_shader_parameter(parameter))

func ketuk(t: float, p: float, siap: float, balik: float) -> float:
	return smoothstep(p-siap,p,t)*(1.-smoothstep(p+.022,p+balik,t))

func pose(id: int, t: float, lensa: Camera3D, akhir: float) -> void:
	kamera = lensa
	var isi := smoothstep(.02,.58,t)
	var lepas := smoothstep(.57,.82,t)
	var tekan := isi-lepas
	var tarik := ketuk(t,.67,.32,.28)
	var putar := -.24+.34*isi
	var condong := .08*tekan
	var turun := .08*tekan
	var ketukan := ketuk(t,.22,.16,.125)+ketuk(t,.48,.16,.125)
	var ledak := ketuk(t,.79,.16,.25)
	if id==E.TOPAN: putar = -.55+1.16*smoothstep(.08,.51,t)-.9*smoothstep(.51,.91,t)
	if id==E.PETIR: condong = -.17*tekan
	if id==E.PISTOL: putar += .36*(ketuk(t,.54,.16,.18)-ketuk(t,.22,.16,.18)-ledak)
	if id==E.METEOR: condong = .14*isi
	if akhir!=0.:
		putar = akhir*(.13-.58*isi)
		condong = akhir*(.09+.18*isi-.21*lepas)
		turun = .32*isi-.23*lepas
	dada = Transform3D(Basis.from_euler(Vector3(.08+.13*tekan,putar,condong)),Vector3(-condong*.55,2.38-turun,.085*tekan))
	kepala = dada*Vector3(.07*putar,.73-.092*tekan,.025)
	miring = -.46*condong+.026*putar
	ekspresi = 0 if t<.13 else (1 if t<.35 else (2 if t<.68 else 3))
	if akhir!=0.: ekspresi = 2 if t<.71 else 3
	if id==E.ES and t<.46: ekspresi = 0
	if id==E.PISTOL and t>=.08: ekspresi = 1 if t<.66 else 2
	pusat = kamera.unproject_position(dada.origin)
	for i in 2:
		var s := -1. if i==0 else 1.
		var l := Vector3(.64*s,.05+isi*.19,.63)
		if akhir!=0.:
			l += Vector3(.08*s,-.64,.06)*isi if s==akhir else Vector3(.015,.15,.07)*isi
		else:
			match id:
				E.NAGA:
					l += Vector3(-.36*s,.08,.23)*ketukan+Vector3(.15*s,-.36,.01)*lepas
				E.PISTOL:
					var pukul := ketuk(t,.54,.17,.16) if i else ketuk(t,.22,.14,.17)+ledak
					l += Vector3(-.38*s,.10,.82)*pukul
				E.PETIR:
					l += Vector3(-.87*s,.21*s,.17)*tekan+Vector3(.27*s,-.33*s,.05)*lepas
				E.ES:
					l += Vector3(-.39*s,-.19,.04)*isi+Vector3(.74*s,.21,.04)*lepas
				E.TOPAN:
					l += Vector3(.32*s,.32*s*cos(t*TAU),.32*s*sin(t*TAU))*isi
				E.METEOR:
					if i==1: l += Vector3(.065,1.01,-.29)*smoothstep(.25,.66,t)
					else: l.y -= .32*tarik
		bahu[i] = dada*Vector3(.51*s,.01,0.)
		kepal[i] = dada*l
		# Tekuk siku menjauh dari rusuk dengan dua ruas panjang tetap.
		var v := (kepal[i]-bahu[i]).limit_length(1.47)
		kepal[i] = bahu[i]+v
		var arah := v.normalized()
		var luar := (dada.basis*Vector3(.52*s,-1.,-.13)).slide(arah).normalized()
		var x := (v.length_squared()+.68*.68-.81*.81)/(2.*v.length())
		siku[i] = bahu[i]+arah*x+luar*sqrt(maxf(0.,.68*.68-x*x))
		tangan[i] = kamera.unproject_position(kepal[i])-Vector2(576,324)
	dekat = 0 if kamera.position.distance_squared_to(kepal[0])<kamera.position.distance_squared_to(kepal[1]) else 1
	queue_redraw()

func ukuran(v: Vector3) -> float:
	return kamera.unproject_position(v).distance_to(kamera.unproject_position(v+kamera.global_basis.y))

func bidang(data: Array, warna: Color, tebal:=0.) -> void:
	var pts := PackedVector2Array()
	for i in range(0,data.size(),2):
		pts.append(Vector2(data[i],data[i+1]))
	draw_colored_polygon(pts,warna)
	if tebal>0.:
		pts.append(pts[0])
		draw_polyline(pts,TINTA,tebal,true)

func badan() -> void:
	var k := ukuran(dada.origin)/300.
	var rot := (kamera.unproject_position(bahu[1])-kamera.unproject_position(bahu[0])).angle()
	draw_set_transform(pusat,rot,Vector2.ONE*k)
	var bayang := kain*Color("bbb4cf")
	bidang([-153,-25,-71,-64,66,-64,151,-23,128,212,146,278,123,310,-132,310,-152,273,-131,238],kain,8)
	bidang([-146,16,-84,114,-124,92,-98,194,-41,240,-101,220,-47,272,113,250,137,276,118,310,-129,310,-144,271,-124,236],bayang)
	bidang([146,12,99,147,129,118,87,205,124,181],bayang)
	bidang([-58,-108,51,-105,47,-30,0,15,-54,-31],Color("ce6944"),7)
	bidang([-62,-66,0,2,59,-65,100,-39,61,46,0,9,-66,47,-105,-40],kain,6)
	bidang([-26,9,26,9,15,42,34,184,3,229,-32,184,-11,42],Color("c92337"),6)
	bidang([-12,46,14,42,22,111],Color("841e32"))
	bidang([58,70,111,65,108,113,85,131,60,115],Color("ac243a"),5)
	draw_line(Vector2(84,79),Vector2(84,111),Color.WHITE,8.,true)
	draw_line(Vector2(70,94),Vector2(99,94),Color.WHITE,8.,true)
	bidang([-134,291,135,291,142,328,-142,328],Color("342738"),7)
	bidang([-142,327,141,327,169,534,13,534,0,413,-18,534,-171,534],Color("a41d33"),8)
	draw_set_transform(Vector2.ZERO)

func ruas(a: Vector2,b: Vector2,r: float,warna: Color) -> void:
	draw_line(a,b,warna,r*2.,true)
	draw_circle(a,r,warna,true,-1,true)
	draw_circle(b,r,warna,true,-1,true)

func lengan(i: int) -> void:
	var a := kamera.unproject_position(bahu[i])
	var b := kamera.unproject_position(siku[i])
	var c := kamera.unproject_position(kepal[i])
	var k := ukuran(siku[i])
	var r := k*.133
	for tepi in [true,false]:
		var lebar := r+k*.023 if tepi else r
		ruas(a,b,lebar,TINTA if tepi else KULIT)
		ruas(b,c,lebar,TINTA if tepi else KULIT)
	ruas(b+Vector2(-r*.52,0),c+Vector2(-r*.52,0),.22*r,Color("ffe198"))
	draw_set_transform(a,(b-a).angle()-PI*.5,Vector2.ONE*k/300.)
	bidang([-56,-14,-38,-46,24,-50,54,-32,68,73,0,94,-59,81],kain,7.)
	bidang([-53,34,-6,65,13,13,8,61,60,47,64,71,0,90,-54,78],kain*Color("b7aac8"))
	draw_set_transform(Vector2.ZERO)

func sarung(i: int) -> void:
	var s := 1. if i==0 else -1.
	var v := kamera.unproject_position(kepal[i])-kamera.unproject_position(siku[i])
	var rot := clampf(atan2(v.x,-v.y),-.88,.88)
	var k := ukuran(kepal[i])*.69
	lapis.draw_set_transform(kamera.unproject_position(kepal[i]),rot,Vector2(s*k,k))
	lapis.draw_texture_rect(SARUNG,Rect2(-.5,-.5,1.,1.),false)
	lapis.draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	if not kamera: return
	badan()
	lengan(1-dekat)
	lengan(dekat)
	var r := ukuran(kepala)*1.29
	draw_set_transform(kamera.unproject_position(kepala),miring,Vector2.ONE*r)
	var sel := WAJAH.get_size()*.5
	draw_texture_rect_region(WAJAH,Rect2(-.5,-.5,1.,1.),Rect2(Vector2(ekspresi%2,ekspresi/2)*sel,sel))
	draw_set_transform(Vector2.ZERO)
	lapis.queue_redraw()
