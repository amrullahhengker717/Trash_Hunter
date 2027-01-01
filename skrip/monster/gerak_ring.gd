extends Node2D

# Koordinat desain mengikuti tinggi 670 px dari petinju HD, dengan telapak di y=0.
const TINTA := Color("211d2c")
const ATLAS := preload("res://aset/gambar/monster/plastik/ring_hd_0.webp")
const ASAL := Vector2(2710,2212)
const KULIT := Color("daab8d")
var kaus: Polygon2D
var lengan_depan := Node2D.new()
var sprite: AnimatedSprite2D
var wajah: Sprite2D
var sarung: Array[Polygon2D] = []
var siku: Array[Vector2] = [Vector2.ZERO,Vector2.ZERO]
var pundak: Array[Vector2] = [Vector2.ZERO,Vector2.ZERO]
var badan := Vector2.ZERO
var warna: Color
var celana: Color
var waktu := 0.0
var di_kota := false
# Respons benturan di ruang lokal rangka. Pinggul mengikuti badan lebih sedikit
# daripada kepala sehingga kaki tetap menapak saat terkena hook atau jab.
var sentak := Vector2.ZERO
var sudut_sentak := 0.0
var usia_sentak := 0.0
var lama_sentak := 0.0
var posisi_lalu := Vector2.ZERO
var fase := 0.0
var langkah := 0.0
var kecepatan := 0.0
var arah := 0.0
var angkat := 0.0
var elak := 0.0
var rentang := 0.0
var tanda := 1.0
var jenis := ""
var kontak := 0
var putar := 0.0
var alih := 0.
var ayun_bahu := 0.
var tenaga := 0.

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

# Koordinat gambar pada pose siap. Manset ikut satu transformasi dengan kepalan.
func potongan(titik: PackedVector2Array, pusat: Vector2) -> Polygon2D:
	var potong := Polygon2D.new()
	var uv := PackedVector2Array()
	var lokal := PackedVector2Array()
	for t in titik:
		uv.append(t+ASAL)
		lokal.append(t-pusat)
	potong.texture = ATLAS
	potong.polygon = lokal
	potong.uv = uv
	add_child(potong)
	return potong

func pasang(induk: AnimatedSprite2D, kepala: Sprite2D, kain: Color, bawah: Color) -> void:
	sprite = induk
	posisi_lalu = induk.global_position
	wajah = kepala
	warna = kain
	celana = bawah
	kaus = potongan(PackedVector2Array([
		Vector2(120,315),Vector2(144,292),Vector2(157,277),Vector2(165,243),
		Vector2(195,244),Vector2(210,248),Vector2(220,282),Vector2(231,299),
		Vector2(235,359),Vector2(270,451),Vector2(248,442),Vector2(240,461),
		Vector2(211,440),Vector2(195,416),Vector2(157,469),Vector2(145,439),
		Vector2(108,460),Vector2(111,434),Vector2(88,441),Vector2(117,359)
	]),Vector2(179,320))
	add_child(lengan_depan)
	lengan_depan.draw.connect(gambar_lengan)
	if kepala.name != &"KepalaBotol":
		kaus.modulate = Color(warna.r/.69,warna.g/.52,warna.b/.33)
	for i in 2:
		var tangan := potongan(PackedVector2Array([
			Vector2(116,259),Vector2(126,240),Vector2(144,240),Vector2(161,245),
			Vector2(166,253),Vector2(165,281),Vector2(153,297),Vector2(144,305),
			Vector2(129,299),Vector2(114,284),Vector2(112,273)
		]),Vector2(139,270))
		if i == 1:
			var lokal := tangan.polygon
			for j in lokal.size():
				lokal[j].x *= -1
			tangan.polygon = lokal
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

func benturan(jenis_pukul: String, sisi: float, penutup: bool) -> void:
	usia_sentak = 0.
	lama_sentak = .44 if penutup else (.19 if jenis_pukul=="jab" else .31)
	match jenis_pukul:
		"hook":
			sentak = Vector2(41.*sisi,5.)
			sudut_sentak = .22*sisi
		"uppercut":
			sentak = Vector2(10.*sisi,-29.)
			sudut_sentak = .11*sisi
		"meteor":
			sentak = Vector2(4.*sisi,42.)
			sudut_sentak = -.12*sisi
		_:
			sentak = Vector2(15.*sisi,-9.)
			sudut_sentak = .08*sisi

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
	# Tumpuan mendahului kepalan, bahu menyusul, pinggul meredam hentakan.
	var dorong := smoothstep(.04,.78,maju)
	var pindah := tanda*(tarik-.91*dorong)
	alih = lerpf(alih,pindah,1.-exp(-delta*19.))
	ayun_bahu = lerpf(ayun_bahu,pindah,1.-exp(-delta*31.))
	tenaga = lerpf(tenaga,maju,1.-exp(-delta*24.))
	angkat = lerpf(angkat,tarik,kembali)
	rentang = lerpf(rentang,maju,kembali)
	elak = lerpf(elak,slip,kembali)
	var napas := sin(waktu*(5.5 if di_kota else 4.1))
	var ayun := 0.0
	if di_kota:
		var dx := sprite.global_position.x - posisi_lalu.x
		posisi_lalu = sprite.global_position
		if absf(dx) > .01:
			kecepatan = signf(dx)
		if aksi == "diam":
			kecepatan = 0.0
		langkah = lerpf(langkah,absf(kecepatan),1.0-exp(-delta*14))
		arah = lerpf(arah,kecepatan,1.0-exp(-delta*9))
		fase = fposmod(fase + dx/72.0,1.0)
		ayun = sin(fase*TAU)*langkah
		napas -= absf(ayun)*2.6
	var hook := jenis == "hook"
	var bawah := jenis == "uppercut"
	var tekuk := (61.0 if bawah else (19.0 if hook else 6.0))*angkat
	putar = tanda * ((0.25 if hook else 0.10)*angkat - 0.13*rentang) + elak*0.32
	badan = Vector2((7. if di_kota else 4.)*sin(waktu*3.4)+tanda*(24*angkat-19*rentang)+65*elak,
		-350+napas*5+tekuk+31*absf(elak)-(30 if bawah else 5)*rentang)
	if not di_kota:
		var goyang := sin(waktu*2.83)
		badan += Vector2(11.*goyang+18.*alih,6.*sin(waktu*5.66)-11.*tenaga)
		putar += .041*goyang+ayun_bahu*(.125 if hook else .063)
	putar += ayun*.06
	badan.x += arah*12.0
	wajah.position = badan + Vector2(arah*11,-168).rotated(putar*0.63)
	wajah.rotation = putar*0.45
	var pantul := 0.0
	if usia_sentak < lama_sentak:
		usia_sentak += delta
		var durasi := minf(usia_sentak/lama_sentak,1.)
		pantul = smoothstep(0.,.24,durasi)*(1.-smoothstep(.25,1.,durasi))
		var bahu := smoothstep(.08,.42,durasi)*(1.-smoothstep(.42,1.,durasi))
		wajah.position += sentak*pantul
		wajah.rotation += sudut_sentak*pantul
		badan += sentak*bahu*.46
		putar += sudut_sentak*bahu*.33
	kaus.position = badan
	kaus.rotation = putar*.73
	kaus.scale = Vector2(1.05,clampf(1.0-(badan.y+350)*.002,.84,1.09))
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var aktif := s == tanda
		var jaga := Vector2(s*(73+napas*4)+6*cos(waktu*3.4),-57+napas*7*s)
		jaga += Vector2(s*15,22)*pantul
		var siku_lokal := Vector2(s*(103+napas*4),35+napas*s*5)
		if not di_kota:
			var jaga_sisi := sin(waktu*3.9+s*1.64)
			jaga += Vector2(7.*jaga_sisi,10.*jaga_sisi-9.-19.*tenaga)
			siku_lokal += Vector2(-11.*s*tenaga,6.*jaga_sisi)
		var tangan := jaga
		var besar := 1.09
		if di_kota:
			jaga = Vector2(s*105-37*ayun*s,87+16*ayun*s)
			tangan = jaga
			siku_lokal = Vector2(s*110,14+ayun*s*19)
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
			var susul := rentang-tenaga
			siku_lokal += Vector2(29.*s,19.)*susul
			tangan += Vector2(s*31.,29.)*(tenaga-rentang)
			if hook:
				tangan += Vector2(s*65,-57)*busur
			elif bawah:
				tangan += Vector2(-s*46,41)*busur
			siku_lokal += Vector2(s*(59 if hook else 12),75 if bawah else -28)*angkat
			siku_lokal += Vector2(s*(29 if hook else -53),-82 if hook else -49)*rentang
			# Perspektif kepalan: percepatan paling terasa di ujung jangkauan.
			besar /= 1.-.53*rentang
		else:
			tangan += Vector2(-s*7,-13)*(angkat+rentang)
		pundak[i] = badan + Vector2(64*s,-56-16.*tenaga if aktif else -56.+7.*tenaga).rotated(putar)
		siku[i] = badan+siku_lokal.rotated(putar)
		sarung[i].position = badan+tangan.rotated(putar*0.72)
		# Sumbu manset mengikuti rotasi lengan, termasuk ketika tangan diturunkan.
		var lengan := sarung[i].position-siku[i]
		var sudut := atan2(lengan.x,-lengan.y) + s*.33
		sarung[i].rotation = lerp_angle(sarung[i].rotation,sudut,1.0-exp(-delta*27.0)) if delta>0 else sudut
		sarung[i].scale = Vector2.ONE*besar
		sarung[i].z_index = 2 if aktif else 1
	queue_redraw()
	lengan_depan.queue_redraw()

func bidang(titik: PackedVector2Array, isi: Color, garis := 0.0, kanvas: Node2D = self) -> void:
	kanvas.draw_colored_polygon(titik,isi)
	if garis > 0.0:
		titik.append(titik[0])
		kanvas.draw_polyline(titik,TINTA,garis,true)

# Siluet utuh. Seluruh garis luar dibuat sebelum isi, tanpa garis potong di siku.
func anggota(a: Vector2, b: Vector2, c: Vector2, lebar: float, isi: Color, kanvas: Node2D = self) -> void:
	var jalur := PackedVector2Array([a, a.lerp(b,.80), a.lerp(c,.5).lerp(b,.93), b.lerp(c,.20), c])
	for tepi in [true,false]:
		var warna_garis := TINTA if tepi else isi
		var w := lebar + (10.0 if tepi else 0.0)
		# Garis bersudut tajam menghasilkan tonjolan saat siku terlipat.
		for i in range(1,jalur.size()):
			kanvas.draw_line(jalur[i-1],jalur[i],warna_garis,w,true)
		for titik in jalur:
			kanvas.draw_circle(titik,w*.5,warna_garis,true,-1,true)
	var geser := Vector2(-lebar*.20,-2)
	kanvas.draw_line(a+geser,b+geser,isi.lightened(.14),lebar*.33,true)
	kanvas.draw_line(b+geser,c+geser,isi.lightened(.14),lebar*.33,true)
	kanvas.draw_circle(b+geser,lebar*.165,isi.lightened(.14))

func _draw() -> void:
	var pinggul := Vector2(badan.x*.55,-232+(badan.y+350)*.55)
	for s in [-1,1]:
		var t := fposmod(fase + (.5 if s<0 else 0.0),1.0)
		var ayun := clampf(2*t-1,0,1)
		var pijak := .5-2*t if t<.5 else smoothstep(0,1,ayun)-.5
		var angkat_kaki := sin(PI*ayun)*langkah
		var lutut := Vector2(s*76+pinggul.x*.6+arah*angkat_kaki*46,-140+(pinggul.y+232)*.35-angkat_kaki*30)
		var kaki := Vector2(s*(92-41*langkah)+pijak*188*langkah,-38-angkat_kaki*58)
		if not di_kota:
			var tumit := maxf(0.,alih*s)
			lutut += Vector2(29.*alih+s*18.*angkat,13.*angkat-19.*tumit)
			kaki += Vector2(-s*12.*tumit,-13.*tumit)
		anggota(pinggul+Vector2(s*36,0),lutut,kaki,65,celana)
		draw_set_transform(lutut,s*.18)
		draw_rect(Rect2(-23,-28,42,48),TINTA)
		draw_rect(Rect2(-20,-25,36,42),Color("75835f") if s<0 else Color("93765b"))
		for k in 3:
			draw_line(Vector2(-27,k*13-17),Vector2(-13,k*13-17),TINTA,4,true)
		draw_set_transform(Vector2.ZERO)
		var sepatu := kaki+Vector2(s*32+arah*19,17)
		anggota(kaki+Vector2(0,-16),kaki,sepatu,46,Color("322838"))
		draw_line(kaki+Vector2(-s*14,24),sepatu+Vector2(s*19,9),Color("f3d6aa"),12,true)
		for k in 3:
			draw_line(kaki+Vector2(-9,k*8-12),kaki+Vector2(12,k*8-10),Color("dfc39f"),4,true)

func gambar_lengan() -> void:
	for i in 2:
		var a := pundak[i]
		var b := siku[i]
		var c := sarung[i].position
		var v := (c-b).normalized()
		var n := v.orthogonal()
		anggota(a,a.lerp(b,.48),b,37,KULIT,lengan_depan)
		# Lengan pendek, ujung kain berjumbai dan balutan mengikuti lengkung siku.
		var u := (b-a).normalized()
		var q := u.orthogonal()
		var bibir := a+u*42
		bidang(PackedVector2Array([a-q*24-u*8,a-u*25,a+q*25-u*13,
			bibir+q*28+u*10,bibir+q*12,bibir+u*5,bibir-q*18,bibir-q*25+u*6]),warna.darkened(.26),4,lengan_depan)
		# Lebar dan pencahayaan berubah dari otot di siku ke pergelangan yang lebih kecil.
		var sisi := 1 if i == 1 else -1
		var tepi := PackedVector2Array()
		var tepi_lain := PackedVector2Array()
		var sorot := PackedVector2Array()
		var punggung := PackedVector2Array()
		var jarak := c.distance_to(b)
		if jarak < 2: continue
		for k in 9:
			var t := k*.125
			var r := 17+4*sin(PI*t)-4*t
			var tengah := b.lerp(c,t)+n*sisi*3*sin(PI*t)
			tepi.append(tengah+n*r)
			tepi_lain.insert(0,tengah-n*r)
			sorot.append(tengah-n*r*.47)
			punggung.append(tengah+n*r*.72)
		tepi.append_array(tepi_lain)
		lengan_depan.draw_colored_polygon(tepi,Color("e2bf9c"))
		lengan_depan.draw_polyline(tepi,TINTA,3.4,true)
		lengan_depan.draw_polyline(sorot,Color("ffe4c2"),8,true)
		lengan_depan.draw_polyline(punggung,Color("ae866c"),7,true)
		if jarak>26:
			for j in 5:
				var t := .06+j*.158
				var r := 16+4*sin(PI*t)-4*t
				var q0 := b.lerp(c,t)+n*sisi*3*sin(PI*t)
				var roll := -sisi*4.0 if j%2==0 else sisi*2.0
				lengan_depan.draw_polyline(PackedVector2Array([q0-n*r+v*roll,q0-n*r*.55-v*3,q0-v*5,q0+n*r*.55-v*3,q0+n*r-v*roll]),Color("684d43"),2.6,true)
