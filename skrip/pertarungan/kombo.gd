extends RefCounted

const E := preload("res://skrip/pertarungan/emblem.gd")
const LAMA := 1.27
const TEMPO_PEMBUKA := 1.08 / LAMA
var daya
var arena
var pemain: AnimatedSprite2D
var sorot := preload("res://skrip/pertarungan/sorot.gd").new()
var id := -1
var urutan := 0
var kena := 0
var waktu := 0.0
var lompat := 0.0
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
			var batas: float = t/TEMPO_PEMBUKA-LAMA
			if lalu < batas and waktu >= batas:
				if t<.6:
					daya.suara_aksi("blok",-3,1.04 if t<.3 else .83)
				else:
					daya.suara_aksi("siap",-7,1.25)
		sorot.pose((waktu+LAMA)*TEMPO_PEMBUKA)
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
	if akhir:
		var datang := smoothstep(.12,.91,waktu/titik)
		var reda := smoothstep(.12,.97,(waktu-titik)/pulih)
		fokus_akhir = datang*(1.-reda)
	if jenis=="meteor":
		daya.fx.meteor = tempo_akhir(waktu/titik) if waktu<titik else -1.0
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

# Awal tetap cepat. Regangkan waktu hanya menjelang kontak, tanpa mengubah
# jam input, AI, audio atau waktu status beku.
func tempo_akhir(u: float) -> float:
	return u + .56*u*(1.0-u)

func pose(jenis: String,titik: float,pulih: float,akhir: bool) -> void:
	var s: float = arena.sisi_pukulan
	var u := clampf(waktu/titik,0,1)
	var v := clampf((waktu-titik)/pulih,0,1)
	var naga := id==E.NAGA and akhir
	var tahan := .30 if naga else (.23 if akhir else .13)
	var balik := smoothstep(tahan,1.,v)
	var f := tempo_akhir(u) if akhir else u
	var n := pemain.sprite_frames.get_frame_count(pemain.animation)
	var fase := lerpf(kontak*f,n-1.0,balik)
	# Atlas uppercut menampilkan lengan lurus di puncak. Pada jurus Naga,
	# sarung menyentuh dagu tiga pose lebih awal, lalu terus naik bersama tubuh.
	if naga:
		fase = (kontak-3)*f+3.*smoothstep(0.,.22,v)+(n-1.-kontak)*balik
	pemain.set_frame_and_progress(floori(fase),fmod(fase,1.0))
	var tarik := sin(PI*smoothstep(0.0,.94,f))
	# Gerak kaki mendahului ayunan. Tangan tetap menahan pose di titik kontak.
	var kembali := smoothstep(.07 if not akhir else .18,1.,v)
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
		maju = smoothstep(.19,.98,f)*(1.-smoothstep(.39,1.,v))
		lompat = 4.*v*(1.-v)
	# Jangan mundur satu langkah penuh di sela setiap pukulan. Bawa
	# tumpuan awal ke pukulan berikutnya, lalu kembali saat penutup.
	var langkah := Vector2(39.,-9.)
	var masuk := (1.-smoothstep(.12,.87,f)) if urutan>0 else 0.
	var keluar := 0. if akhir or mengelak else kembali
	if jenis=="uppercut" and id==E.METEOR: keluar = 0.
	var offset := geser*tarik+sasaran*maju+langkah*(masuk+keluar)
	pemain.rotation = s*rotasi*tarik+arah*maju
	if naga:
		offset += Vector2(-s*22.,-106.)*lompat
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
	daya.fx.pancar(target,E.WARNA[id],efek,1.55 if akhir else .68,daya.fx.pusat,arena.sisi_pukulan,jenis)
	arena.shake_screen(8. if akhir else 3.,.23 if akhir else .11)
	arena.terapkan_damage_ke_monster(damage,jenis,id,akhir)
	if akhir and id==E.TOPAN:
		GameManager.heal_player(12)
		arena.player_hp = GameManager.player_hp

func selesai() -> void:
	pemain.z_index = 0
	id = -1
	lompat = 0
	fokus_akhir = 0.0
	daya.fx.meteor = -1.
	arena.attack_cooldown = 0
	arena.player_state = arena.PlayerState.IDLE
	arena.reset_visual_pemain()
