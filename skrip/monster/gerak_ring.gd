extends Node2D

# Koordinat desain mengikuti tinggi 670 px dari petinju HD, dengan telapak di y=0.
const TINTA := Color("211d2c")
const SARUNG := preload("res://aset/gambar/monster/sarung_ring.svg")
var sprite: AnimatedSprite2D
var wajah: Sprite2D
var sarung: Array[Sprite2D] = []
var siku: Array[Vector2] = [Vector2.ZERO,Vector2.ZERO]
var pundak: Array[Vector2] = [Vector2.ZERO,Vector2.ZERO]
var badan := Vector2.ZERO
var warna: Color
var celana: Color
var waktu := 0.0
var angkat := 0.0
var elak := 0.0
var rentang := 0.0
var tanda := 1.0
var jenis := ""
var kontak := 0
var putar := 0.0

# Gunakan penanda kontak dan tempo pemulihan yang sudah dimuat untuk pemain.
# Rangka menggambar lawan sendiri sehingga tiga atlas tubuh lama tak perlu dimuat.
static func irama(acuan: SpriteFrames, ancaman: Dictionary) -> SpriteFrames:
	var hasil := acuan.duplicate() as SpriteFrames
	var persiapan := {"jab": 5, "hook": 9, "uppercut": 13}
	var ayunan := {"jab": 0.08, "hook": 0.10, "uppercut": 0.12}
	for jurus in ancaman:
		for sisi in ["kiri", "kanan"]:
			var aksi := StringName("%s_%s" % [jurus, sisi])
			var siap := StringName("telegraph_" + str(aksi))
			var tinju := StringName("punch_" + str(aksi))
			for fase in [siap, tinju]:
				hasil.add_animation(fase)
				hasil.set_animation_speed(fase, 1.0)
				hasil.set_animation_loop(fase, false)
			var batas: int = persiapan[jurus]
			var kena := batas
			while kena < acuan.get_frame_count(aksi) and not acuan.get_frame_texture(aksi,kena).has_meta(&"kontak"):
				kena += 1
			assert(kena > batas and kena < acuan.get_frame_count(aksi))
			for i in acuan.get_frame_count(aksi):
				var pose := acuan.get_frame_texture(aksi,i)
				if i < batas:
					hasil.add_frame(siap, pose, float(ancaman[jurus])/batas)
				elif i < kena:
					hasil.add_frame(tinju, pose, float(ayunan[jurus])/(kena-batas))
				else:
					hasil.add_frame(tinju, pose, acuan.get_frame_duration(aksi,i)/acuan.get_animation_speed(aksi))
	return hasil

func pasang(induk: AnimatedSprite2D, kepala: Sprite2D, kaus: Color, bawah: Color) -> void:
	sprite = induk
	wajah = kepala
	warna = kaus
	celana = bawah
	for i in 2:
		var tangan := Sprite2D.new()
		tangan.texture = SARUNG
		tangan.flip_h = i == 1
		add_child(tangan)
		sarung.append(tangan)
	sprite.animation_changed.connect(ganti_aksi)
	ganti_aksi()
	perbarui_pose(0.0)

func ganti_aksi() -> void:
	var aksi := String(sprite.animation)
	if aksi.begins_with("telegraph_"):
		jenis = aksi.get_slice("_",1)
		tanda = -1.0 if aksi.ends_with("kiri") else 1.0
	elif aksi.begins_with("punch_"):
		jenis = aksi.get_slice("_",1)
		tanda = -1.0 if aksi.ends_with("kiri") else 1.0
		for i in sprite.sprite_frames.get_frame_count(sprite.animation):
			if sprite.sprite_frames.get_frame_texture(sprite.animation,i).has_meta(&"kontak"):
				kontak = i
				break

func _process(delta: float) -> void:
	if is_visible_in_tree():
		perbarui_pose(delta)

func perbarui_pose(delta: float) -> void:
	waktu += delta
	var aksi := String(sprite.animation)
	var n := sprite.sprite_frames.get_frame_count(sprite.animation)
	var f := sprite.frame + sprite.frame_progress
	var tarik := 0.0
	var maju := 0.0
	var slip := 0.0
	var kembali := 1.0 - exp(-delta*21.0)
	if aksi.begins_with("telegraph_"):
		tarik = smoothstep(0.0,1.0,f/n)
		kembali = 1.0
	elif aksi.begins_with("punch_"):
		# Siku memimpin ayunan. Progres pecahan memberi pose di antara dua frame atlas.
		var lepas := smoothstep(0.0,float(kontak),f)
		tarik = 1.0-lepas
		maju = lepas*(1.0-smoothstep(kontak+0.6,n-1.0,f))
		kembali = 1.0
	elif aksi.begins_with("dodge_"):
		slip = (-1.0 if aksi.ends_with("kiri") else 1.0)*sin(PI*f/n)
	angkat = lerpf(angkat,tarik,kembali)
	rentang = lerpf(rentang,maju,kembali)
	elak = lerpf(elak,slip,kembali)
	var napas := sin(waktu*5.5)
	var hook := jenis == "hook"
	var bawah := jenis == "uppercut"
	var tekuk := (61.0 if bawah else (19.0 if hook else 6.0))*angkat
	putar = tanda * ((0.25 if hook else 0.10)*angkat - 0.13*rentang) + elak*0.32
	badan = Vector2(7*sin(waktu*3.4)+tanda*(24*angkat-19*rentang)+65*elak,
		-350+napas*5+tekuk+31*absf(elak)-(30 if bawah else 5)*rentang)
	wajah.position = badan + Vector2(0,-177).rotated(putar*0.63)
	wajah.rotation = putar*0.45
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var aktif := s == tanda
		var jaga := Vector2(s*91,-64+napas*4*s)
		var siku_lokal := Vector2(s*108,39)
		var tangan := jaga
		var besar := 0.415
		if aktif:
			var awal := Vector2(95*s,-112)
			var akhir := Vector2(12*s,-145)
			if hook:
				awal = Vector2(174*s,-62)
				akhir = Vector2(-53*s,-115)
			elif bawah:
				awal = Vector2(99*s,54)
				akhir = Vector2(10*s,-195)
			tangan += (awal-jaga)*angkat + (akhir-jaga)*rentang
			var busur := 4.0*angkat*rentang
			if hook:
				tangan += Vector2(s*43,-56)*busur
			elif bawah:
				tangan += Vector2(-s*36,27)*busur
			siku_lokal += Vector2(s*(74 if hook else 23),53 if bawah else -34)*angkat
			siku_lokal += Vector2(s*(29 if hook else -53),-82 if hook else -49)*rentang
			besar += rentang*0.37
		else:
			tangan += Vector2(-s*7,-13)*(angkat+rentang)
		pundak[i] = badan + Vector2(63*s,-62).rotated(putar)
		siku[i] = badan+siku_lokal.rotated(putar)
		sarung[i].position = badan+tangan.rotated(putar*0.72)
		sarung[i].rotation = s*0.18 + putar + (s*rentang*0.58 if aktif and hook else 0.0)
		sarung[i].scale = Vector2.ONE*besar
		sarung[i].z_index = 2 if aktif else 1
	queue_redraw()

func bidang(titik: PackedVector2Array, isi: Color, garis := 0.0) -> void:
	draw_colored_polygon(titik,isi)
	if garis > 0.0:
		titik.append(titik[0])
		draw_polyline(titik,TINTA,garis,true)

func ruas(a: Vector2,b: Vector2,lebar: float,c: Color) -> void:
	draw_line(a,b,TINTA,lebar+10,true)
	for p in [a,b]:
		draw_circle(p,lebar/2+5,TINTA,true,-1,true)
	draw_line(a,b,c,lebar,true)
	for p in [a,b]:
		draw_circle(p,lebar/2,c,true,-1,true)
	draw_line(a+Vector2(-8,0),b+Vector2(-8,0),c.lightened(.20),lebar*.35,true)

func _draw() -> void:
	var pinggul := Vector2(badan.x*.55,-232+(badan.y+350)*.55)
	for s in [-1,1]:
		var lutut := Vector2(s*82+pinggul.x*.6,-140+(pinggul.y+232)*.35)
		var kaki := Vector2(s*99,-38)
		ruas(pinggul+Vector2(s*36,0),lutut,71,celana)
		ruas(lutut,kaki,64,celana.darkened(.18))
		ruas(kaki,kaki+Vector2(s*34,15),46,TINTA)
		draw_line(kaki+Vector2(0,22),kaki+Vector2(s*51,30),Color("e5cdad"),13,true)
	draw_set_transform(badan,putar,Vector2(1,clampf((pinggul.y-badan.y)/118,.74,1.15)))
	bidang(PackedVector2Array([Vector2(-94,-48),Vector2(-46,-99),Vector2(44,-99),Vector2(96,-48),Vector2(69,28),Vector2(88,132),Vector2(48,119),Vector2(36,142),Vector2(9,121),Vector2(-21,153),Vector2(-42,121),Vector2(-90,136),Vector2(-68,36)]),warna,7)
	bidang(PackedVector2Array([Vector2(-78,-45),Vector2(-38,-81),Vector2(18,-80),Vector2(-38,-9),Vector2(-73,118),Vector2(-65,34)]),warna.lightened(.24))
	bidang(PackedVector2Array([Vector2(51,-66),Vector2(83,-47),Vector2(63,31),Vector2(82,126),Vector2(47,110),Vector2(2,102),Vector2(44,92)]),warna.darkened(.32))
	# Lambang petir pada kaus tim.
	draw_circle(Vector2(0,28),48,TINTA,true,-1,true)
	draw_arc(Vector2(0,28),41,0,TAU,40,warna.lightened(.32),3,true)
	bidang(PackedVector2Array([Vector2(3,-5),Vector2(-25,35),Vector2(-4,35),Vector2(-14,63),Vector2(26,20),Vector2(7,20),Vector2(18,-5)]),Color("ffcf65"))
	draw_set_transform(Vector2.ZERO)
	for i in 2:
		ruas(pundak[i],siku[i],46,warna.darkened(.22))
		ruas(siku[i],sarung[i].position,44,Color("ce9a79"))
		for j in 3:
			var arah := sarung[i].position-siku[i]
			var pos := siku[i]+arah*(.47+j*.11)
			var ujung := arah.orthogonal().normalized()*23
			draw_line(pos-ujung,pos+ujung,Color("fff0cc"),9,true)
