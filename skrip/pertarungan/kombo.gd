extends RefCounted

const E := preload("res://skrip/pertarungan/emblem.gd")
const DURASI := [2.28,1.83,1.88,2.14,2.05,2.14]
# Waktu relatif ke animasi masing-masing jurus, nama suara, volume dan nada.
const ISYARAT := [
	[[.22,"blok",-3.,1.04],[.48,"blok",-3.,.83],[.63,"siap",-7.,1.25]],
	[[.2,"ayun",-4.,1.4],[.52,"ayun",-4.,1.18]],
	[[.36,"petir",-9.,1.36]],
	[[.31,"es",-10.,.88]],
	[[.09,"topan",-10.,1.17],[.57,"ayun",-5.,.84]],
	[[.23,"ayun",-5.,.61],[.58,"naga",-10.,.78]]
]
var durasi_awal := 0.
var daya
var arena
var pemain: AnimatedSprite2D
var sorot := preload("res://skrip/pertarungan/sorot.gd").new()
var id := -1
var urutan := 0
var kena := 0
var waktu := 0.0
var lompat := 0.0
var tekanan := 0.0
var hentakan := 0.0
var fokus_akhir := 0.0
var sisi := 1
var kontak := 0
var pukul := false
var ayun := false
var mengelak := false
var sebelumnya := -1

func pasang(induk,ui: Control) -> void:
	daya = induk
	arena = induk.arena
	pemain = arena.pemain_tinju
	ui.add_child(sorot)
	sorot.z_index = 5
	sorot.hide()

func reset() -> void:
	id = -1
	kena = 0
	sebelumnya = -1
	sorot.hide()
	pemain.z_index = 0
	lompat = 0
	fokus_akhir = 0.0
	tekanan = 0.
	hentakan = 0.
	daya.fx.sapuan = -1.
	daya.fx.meteor = -1.0
	daya.fx.ancang = -1

func mulai(pilihan: int) -> void:
	id = pilihan
	durasi_awal = DURASI[id]
	waktu = -durasi_awal
	urutan = 0
	kena = 0
	sisi = -1 if randf()<.5 else 1
	# Lawan yang sudah mengelak atau membaca pengulangan jurus bisa lolos dari pembuka.
	mengelak = arena.monster_state==arena.MonsterState.DODGING or (
		arena.monster_state==arena.MonsterState.IDLE and sebelumnya==id and arena.jeda_elak_monster<=0)
	sebelumnya = -1 if mengelak else id
	arena.sembunyikan_telegraph()
	arena.reset_visual_monster()
	arena.monster_state = arena.MonsterState.IDLE
	arena.monster_timer = 1.0
	daya.kuat = false
	daya.cairkan()
	pemain.z_index = 3
	arena.player_state = arena.PlayerState.ATTACKING
	arena.durasi_cooldown = durasi_awal
	for aksi in E.KOMBO[id]:
		arena.durasi_cooldown += aksi[3]+aksi[4]
	arena.attack_cooldown = arena.durasi_cooldown
	pemain.play(&"block")
	daya.fx.persiapan = 1
	sorot.mulai(id)
	daya.suara_aksi("ayun",-6,.8)

func perbarui(dt: float) -> void:
	if id < 0: return
	var lalu := waktu
	waktu += dt
	if lalu < 0:
		for suara in ISYARAT[id]:
			var batas: float = (suara[0]-1.)*durasi_awal
			if lalu < batas and waktu >= batas:
				daya.suara_aksi(suara[1],suara[2],suara[3])
		sorot.pose(1.+waktu/durasi_awal)
		if waktu < 0: return
		sorot.hide()
		daya.fx.persiapan = 0
		arena.isyarat.text = E.JURUS[id].to_upper()
		arena.isyarat.add_theme_color_override("font_color",E.WARNA[id])
		arena.isyarat.show()
		arena.waktu_kontak = arena.durasi_cooldown-durasi_awal
		if mengelak:
			arena.monster_mengelak("kanan" if sisi>0 else "kiri")
		siapkan()
	var aksi: Array = E.KOMBO[id][urutan]
	var titik: float = aksi[3]
	var pulih: float = aksi[4]
	var akhir: bool = urutan == E.KOMBO[id].size()-1
	var jenis: String = aksi[0]
	if akhir:
		var u := clampf(waktu/titik,0.,1.)
		daya.fx.ancang = id if waktu<titik else -1
		daya.fx.fase = u
		daya.fx.sisi_akhir = arena.sisi_pukulan
		if id==E.NAGA and sorot.visible:
			sorot.pose(minf(1.,u/.42))
			if u>=.42: sorot.hide()
		if id==E.METEOR and lalu<titik*.4 and waktu>=titik*.4:
			daya.suara_aksi("naga",-8,.64)
		var datang := smoothstep(.12,.91,u)
		var reda := smoothstep(.12,.97,(waktu-titik)/pulih)
		fokus_akhir = datang*(1.-reda)
		tekanan = smoothstep(.33,.73,u)*(1.-smoothstep(.76,1.,u))
		hentakan = (1.-smoothstep(E.TAHAN[id],pulih*.84,waktu-titik)) if waktu>=titik and not mengelak else 0.
	daya.fx.sapuan = inverse_lerp(titik-minf(titik*.53,.19 if akhir else .12),titik,waktu) if waktu<titik and jenis!="meteor" else -1.
	daya.fx.gaya_sapuan = jenis
	daya.fx.arah_sapuan = arena.sisi_pukulan
	if jenis=="meteor":
		# Merunduk dan melindungi kepala dari gelombang kejut.
		var lindung := smoothstep(.65,.97,daya.fx.fase)*(1.-smoothstep(.12,.68,waktu-titik))
		pemain.position = arena.POSISI_PEMAIN+Vector2(-26.,44.)*lindung
		pemain.rotation = -.16*lindung
		daya.fx.meteor = waktu/titik if waktu<titik else -1.0
	else:
		pose(jenis,titik,pulih,akhir)
	if not ayun and waktu>=titik-(.40 if jenis=="meteor" else .105):
		ayun = true
		daya.suara_aksi("ayun",-6,.42 if jenis=="meteor" else 1.12)
	if not pukul and waktu>=titik:
		pukul = true
		if mengelak or arena.monster_state==arena.MonsterState.DODGING:
			mengelak = true
			arena.tampilkan_feedback("Dielak!",Color.CYAN)
		else:
			hantam(jenis,aksi[2],akhir)
	if waktu >= titik+pulih:
		if akhir or arena.combat_resolved or mengelak:
			selesai()
		else:
			waktu -= titik+pulih
			urutan += 1
			siapkan()

func siapkan() -> void:
	pukul = false
	ayun = false
	var aksi: Array = E.KOMBO[id][urutan]
	var jenis: String = aksi[0]
	arena.sisi_pukulan = float(sisi*aksi[1])
	if id==E.NAGA and jenis=="uppercut":
		sorot.penutup = true
		sorot.tangan = arena.sisi_pukulan
		sorot.pose(0.)
		sorot.show()
		daya.suara_aksi("ayun",-6,.59)
	if jenis=="meteor":
		pemain.play(&"block")
		return
	var anim := StringName(jenis+("_kanan" if arena.sisi_pukulan>0 else "_kiri"))
	kontak = arena.indeks_kontak(pemain.sprite_frames,anim)
	pemain.play(anim)
	pemain.pause()

# Awal tetap cepat. Regangkan waktu hanya menjelang kontak, tanpa mengubah
# jam input, AI, audio atau waktu status beku.
func tempo_akhir(u: float) -> float:
	return u + .56*u*(1.0-u)

func pose(jenis: String,titik: float,pulih: float,akhir: bool) -> void:
	var s: float = arena.sisi_pukulan
	var u := clampf(waktu/titik,0,1)
	var v := clampf((waktu-titik)/pulih,0,1)
	if akhir:
		v = clampf((waktu-titik-E.TAHAN[id])/(pulih-E.TAHAN[id]),0.,1.)
	var naga := id==E.NAGA and akhir
	var tahan := .27 if naga else (.18 if akhir else .045)
	var balik := smoothstep(tahan,1.,v)
	# Perlambat pergantian tumpuan, lalu percepat kepalan tepat sebelum kontak.
	var f := tempo_akhir(u) if akhir else lerpf(u,smoothstep(0.,1.,u),.48)
	# Tiap penutup punya tumpuan, waktu menahan, dan percepatan sendiri.
	if akhir:
		match id:
			E.NAGA: f = .54*smoothstep(.06,.55,u)+.15*smoothstep(.55,.81,u)+.31*smoothstep(.81,1.,u)
			E.PISTOL: f = .31*smoothstep(0.,.44,u)+.69*smoothstep(.70,1.,u)
			E.PETIR: f = .46*smoothstep(.04,.54,u)+.54*smoothstep(.78,1.,u)
			E.ES: f = .51*smoothstep(0.,.38,u)+.49*smoothstep(.59,1.,u)
			E.TOPAN: f = .61*smoothstep(0.,.62,u)+.39*smoothstep(.62,1.,u)
	var n := pemain.sprite_frames.get_frame_count(pemain.animation)
	var fase := lerpf(kontak*f,n-1.0,balik)
	# Atlas uppercut menampilkan lengan lurus di puncak. Pada jurus Naga,
	# sarung menyentuh dagu tiga pose lebih awal, lalu terus naik bersama tubuh.
	if naga:
		fase = (kontak-3)*f+3.*smoothstep(0.,.22,v)+(n-1.-kontak)*balik
	pemain.set_frame_and_progress(floori(fase),fmod(fase,1.0))
	var tarik := sin(PI*smoothstep(0.0,.94,f))
	# Gerak kaki mendahului ayunan. Tangan tetap menahan pose di titik kontak.
	var kembali := smoothstep(.02 if not akhir else .16,1.,v)
	var maju := smoothstep(.19 if s<0 else .28,1.,f)*(1.-kembali)
	var geser := Vector2(-s*8,-3)
	var rotasi := .045
	var bidik: Vector3 = arena.pose_kontak(jenis,s)
	var sasaran := Vector2(bidik.x,bidik.y)
	var arah := bidik.z
	if jenis=="hook":
		geser = Vector2(-s*29,8)
		rotasi = .19
	elif jenis=="uppercut":
		geser = Vector2(-s*12,33)
		rotasi = .10
	if id==E.TOPAN: geser.x *= 1.45
	if id==E.PETIR: geser.x -= s*14
	if naga:
		# Pindah tumpuan ke sisi tangan yang memukul selama ancang-ancang.
		sasaran = Vector2(110.-44.*s,9.)
		arah = .05*s
		maju = smoothstep(.50,1.,f)*(1.-smoothstep(.39,1.,v))
		var fase_udara := pow(v,.73)
		lompat = 4.*fase_udara*(1.-fase_udara)
	# Jangan mundur satu langkah penuh di sela setiap pukulan. Bawa
	# tumpuan awal ke pukulan berikutnya, lalu kembali saat penutup.
	var langkah := Vector2(54.,-14.)
	var masuk := (1.-smoothstep(.18,.88,f)) if urutan>0 else 0.
	var keluar := 0. if akhir or mengelak else kembali
	if jenis=="uppercut" and id==E.METEOR: keluar = 0.
	var offset := geser*tarik+sasaran*maju+langkah*(masuk+keluar)
	if urutan>0 and not akhir:
		offset += Vector2(-s*9.,7.)*sin(PI*f)
	if jenis=="hook":
		offset += Vector2(s*14.,-6.)*sin(v*PI)
	elif jenis=="jab":
		offset.x += 8.*sin(v*PI)
	pemain.rotation = s*rotasi*tarik+arah*maju
	if akhir:
		var tarik_akhir := sin(PI*u)
		match id:
			E.NAGA:
				var jongkok := smoothstep(.12,.49,u)*(1.-smoothstep(.69,.98,u))
				offset += Vector2(-s*13.,47.)*jongkok
				pemain.rotation += s*.105*jongkok
			E.PISTOL:
				offset += Vector2(-s*24.,12.)*tarik_akhir
				offset += Vector2(-39.,-8.)*sin(PI*sqrt(v))
				pemain.rotation -= s*.12*sin(PI*sqrt(v))
			E.PETIR:
				offset += Vector2(-s*47.,21.)*smoothstep(.03,.6,u)*(1.-smoothstep(.75,.98,u))
				offset.x += 42.*s*sin(PI*smoothstep(.80,1.,u))
			E.ES:
				pemain.rotation -= s*.16*tarik_akhir
				offset += Vector2(-19.,18.)*tarik_akhir
			E.TOPAN:
				offset += Vector2(-s*42.*sin(u*TAU),31.*tarik_akhir)
				pemain.rotation += s*.31*sin(TAU*u)
				offset += Vector2(24.*s,-57.)*sin(PI*v)
	if naga:
		offset += Vector2(-s*28.,-141.)*lompat
		pemain.rotation += s*.054*lompat
	pemain.position = arena.POSISI_PEMAIN+offset

func hantam(jenis: String,damage: int,akhir: bool) -> void:
	kena += 1
	var target: Vector2 = daya.fx.musuh
	if jenis=="uppercut" or jenis=="hook":
		target = daya.fx.to_local(arena.animasi_botol.to_global(Vector2(0,-493)))
	var efek := id if akhir or id==E.PISTOL else -1
	if efek>=0:
		if id==E.NAGA:
			daya.suara_aksi("hantam",-6,.81)
			daya.suara_aksi("raung",-1.5)
		elif id==E.METEOR:
			daya.suara_aksi("hantam",-4,.66)
			daya.suara_aksi("naga",-6,.76)
		else:
			daya.suara_aksi(E.NAMA[id].to_lower(),-4,1.+.07*urutan if id==E.PISTOL else 1.)
	else:
		arena.dentum(jenis)
	if akhir and id!=E.METEOR and id!=E.NAGA:
		daya.suara_aksi("hantam",-7.,.74)
	daya.fx.pancar(target,E.WARNA[id],efek,1.55 if akhir else .68,daya.fx.pusat,arena.sisi_pukulan,jenis)
	arena.shake_screen(19. if akhir else 5.,.32 if akhir else .13)
	arena.terapkan_damage_ke_monster(damage,jenis,id,akhir)
	if akhir and id==E.TOPAN:
		GameManager.heal_player(12)
		arena.player_hp = GameManager.player_hp

func selesai() -> void:
	pemain.z_index = 0
	id = -1
	lompat = 0
	fokus_akhir = 0.0
	tekanan = 0.
	hentakan = 0.
	daya.fx.sapuan = -1.
	daya.fx.meteor = -1.
	daya.fx.ancang = -1
	sorot.hide()
	arena.attack_cooldown = 0
	arena.player_state = arena.PlayerState.IDLE
	arena.reset_visual_pemain()
