extends RefCounted

const E := preload("res://skrip/pertarungan/emblem.gd")
const LAMA := 1.08
var daya
var arena
var pemain: AnimatedSprite2D
var sorot := preload("res://skrip/pertarungan/sorot.gd").new()
var id := -1
var urutan := 0
var kena := 0
var waktu := 0.0
var lompat := 0.0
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
	daya.fx.meteor = -1.0

func mulai(pilihan: int) -> void:
	id = pilihan
	waktu = -LAMA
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
	arena.durasi_cooldown = LAMA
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
		for t in [.24,.50,.69]:
			if lalu < t-LAMA and waktu >= t-LAMA:
				if t<.6:
					daya.suara_aksi("blok",-3,1.04 if t<.3 else .83)
				else:
					daya.suara_aksi("siap",-7,1.25)
		sorot.pose(waktu+LAMA)
		if waktu < 0: return
		sorot.hide()
		daya.fx.persiapan = 0
		arena.isyarat.text = E.JURUS[id].to_upper()
		arena.isyarat.add_theme_color_override("font_color",E.WARNA[id])
		arena.isyarat.show()
		arena.waktu_kontak = arena.durasi_cooldown-LAMA
		if mengelak:
			arena.monster_mengelak("kanan" if sisi>0 else "kiri")
		siapkan()
	var aksi: Array = E.KOMBO[id][urutan]
	var titik: float = aksi[3]
	var pulih: float = aksi[4]
	var akhir: bool = urutan == E.KOMBO[id].size()-1
	var jenis: String = aksi[0]
	if jenis=="meteor":
		daya.fx.meteor = clampf(waktu/titik,0,1) if waktu<titik else -1.0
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
	if jenis=="meteor":
		pemain.play(&"block")
		return
	var anim := StringName(jenis+("_kanan" if arena.sisi_pukulan>0 else "_kiri"))
	kontak = arena.indeks_kontak(pemain.sprite_frames,anim)
	pemain.play(anim)
	pemain.pause()

func pose(jenis: String,titik: float,pulih: float,akhir: bool) -> void:
	var s: float = arena.sisi_pukulan
	var u := clampf(waktu/titik,0,1)
	var v := clampf((waktu-titik)/pulih,0,1)
	var naga := id==E.NAGA and akhir
	var tahan := .33 if naga else .05
	var balik := smoothstep(tahan,1.,v)
	# Peregangan waktu hanya pada bagian menjelang kontak, tanpa mengubah jam dunia.
	var f := u if not naga else (1.32*u if u<.5 else .66+.34*(u-.5)*2)
	var n := pemain.sprite_frames.get_frame_count(pemain.animation)
	var fase := lerpf(kontak*f,n-1.0,balik)
	pemain.set_frame_and_progress(floori(fase),fmod(fase,1.0))
	var tarik := sin(PI*smoothstep(0.0,.94,u))
	var maju := smoothstep(.48,1.,f)*(1.-balik)
	var geser := Vector2(-s*8,-3)
	var rotasi := .045
	if jenis=="hook":
		geser = Vector2(-s*29,8)
		rotasi = .19
	elif jenis=="uppercut":
		geser = Vector2(-s*12,33)
		rotasi = .10
	if id==E.TOPAN: geser.x *= 1.45
	if id==E.PETIR: geser.x -= s*14
	var offset := geser*tarik+Vector2(53-11*s,-32)*maju
	pemain.rotation = s*rotasi*(tarik-maju)
	if naga:
		var terbang := clampf((waktu-.43)/.91,0.,1.)
		lompat = 4.*terbang*(1.-terbang)
		offset += Vector2(-47+10*s,-81)*lompat
		if not pukul:
			arena.monster_node.position.x = arena.POSISI_MONSTER.x + lompat*22.
		pemain.rotation += s*.08*lompat
	pemain.position = arena.POSISI_PEMAIN+offset

func hantam(jenis: String,damage: int,akhir: bool) -> void:
	kena += 1
	var target: Vector2 = daya.fx.musuh+Vector2(arena.sisi_pukulan*22,-35 if jenis=="uppercut" else 0)
	if id == E.NAGA and akhir:
		target.y -= 45
	var efek := id if akhir or id==E.PISTOL else -1
	if efek>=0:
		if id==E.METEOR:
			daya.suara_aksi("hantam",-4,.66)
			daya.suara_aksi("naga",-6,.76)
		else:
			daya.suara_aksi(E.NAMA[id].to_lower(),-4,1.+.07*urutan if id==E.PISTOL else 1.)
	else:
		arena.dentum(jenis)
	daya.fx.pancar(target,E.WARNA[id],efek,1.55 if akhir else .68,daya.fx.pusat)
	arena.shake_screen(8. if akhir else 3.,.23 if akhir else .11)
	arena.terapkan_damage_ke_monster(damage,jenis,id,akhir)
	if akhir and id==E.TOPAN:
		GameManager.heal_player(12)
		arena.player_hp = GameManager.player_hp
		arena.update_player_hp_ui()

func selesai() -> void:
	pemain.z_index = 0
	id = -1
	lompat = 0
	daya.fx.meteor = -1.
	arena.attack_cooldown = 0
	arena.player_state = arena.PlayerState.IDLE
	arena.reset_visual_pemain()
