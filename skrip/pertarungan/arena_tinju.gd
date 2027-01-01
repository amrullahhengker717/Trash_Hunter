extends CanvasLayer

class_name ArenaTinju

signal pertarungan_selesai(menang: bool, monster_data: Dictionary)

# Node Referensi
@onready var bg: TextureRect = $Latar/TextureRect
@onready var pemain_tinju: AnimatedSprite2D = $AreaPertarungan/PemainRear

@onready var monster_node: Node2D = $AreaPertarungan/Monster
@onready var animasi_botol: AnimatedSprite2D = $AreaPertarungan/Monster/AnimasiBotol
@onready var visual_monster: Node2D = animasi_botol
@onready var telegraph_label: Label = $UI/TelegraphLabel
@onready var telegraph_icon: Label = $AreaPertarungan/Monster/TelegraphIcon

@onready var feedback_floating: Label = $UI/FeedbackFloating
var status_ring := preload("res://skrip/pertarungan/status_ring.gd").new()
@onready var efek_stun: Node2D = $AreaPertarungan/Monster.get_node_or_null("EfekStun") as Node2D
@onready var critical_splash: Control = $UI.get_node_or_null("CriticalSplash") as Control
@onready var area_pertarungan: Node2D = $AreaPertarungan

const ANCAMAN_MONSTER = {&"jab": 0.44, &"hook": 0.87, &"uppercut": 1.24}
const PENGALI_DAMAGE_MONSTER = {&"jab": 0.65, &"hook": 1.0, &"uppercut": 1.4}
const JARAK_ABA_KE_KONTAK := 0.39
var sisa_aba_elak := 0.0
const DURASI_ELAK = 0.51
const AWAL_ELAK_AKTIF = 0.06
const AKHIR_ELAK_AKTIF = 0.45
const JEDA_ELAK_MONSTER = 2.6
const POSISI_MONSTER = Vector2(612, 290)
const POSISI_PEMAIN = Vector2(502,466)
var irama := 0.0
var balas_cepat := false
var asal_siaga := Vector2.ZERO
var isyarat := Label.new()
var waktu_kontak := 0.0
const WARNA_JURUS := {"jab": Color("63f4ff"), "hook": Color("ffd057"), "uppercut": Color("ff8666")}
var fokus := Vector2.ZERO
var lensa := ShaderMaterial.new()
var skala_pemain := Vector2.ONE
var skala_lawan := Vector2.ONE
var mendekat := 0.0
var surut := 0.0
var mundur := 0.0
var jarak_es := 0.
var lensa_zoom := 2.30
var waktu_getar := 0.0
var kemiringan := 0.0
var aksen := 0.0
var hentak := Vector2.ZERO
var dorong := 0.0
var sisi_pukulan := 1.0
var jeda_visual := 0.0
var pola := 0
var gaya := "plastik"
var rentetan := 0
var pesan: Tween
var tahan_sentuh := false
var kendali: KendaliSentuh
var daya := preload("res://skrip/pertarungan/daya.gd").new()
var bayang_lawan := Polygon2D.new()
var bayang_pemain := Polygon2D.new()

var pukulan_pemain_kanan: bool = true
var jenis_pukulan_botol: StringName = &"jab"
var pukulan_pemain_sebelumnya: String = ""
var jeda_elak_monster: float = 0.0
var aba_aba_elak: bool = false
var tumbang_lawan: Tween
var nomor_duel: int = 0
var reaksi_pemain: Tween
var gerak_serangan_monster: Tween

var shake_intensity: float = 0.0
var shake_duration: float = 0.0

# Mobile Buttons
@onready var btn_jab: Button = $UI/KontrolSentuh/BtnJab
@onready var btn_hook: Button = $UI/KontrolSentuh/BtnHook
@onready var btn_uppercut: Button = $UI/KontrolSentuh/BtnUppercut
@onready var btn_dodge_left: Button = $UI/KontrolSentuh/BtnDodgeLeft
@onready var btn_dodge_right: Button = $UI/KontrolSentuh/BtnDodgeRight
@onready var btn_block: Button = $UI/KontrolSentuh/BtnBlock

# State Enums
enum PlayerState { IDLE, ATTACKING, BLOCKING, DODGING, HURT, KNOCKED_OUT }
enum MonsterState { IDLE, TELEGRAPH, ATTACKING, VULNERABLE, HURT, KNOCKED_OUT, DODGING, BEKU }

var player_state: PlayerState = PlayerState.IDLE
var monster_state: MonsterState = MonsterState.IDLE

# State Data
var monster_info: Dictionary = {}
var monster_max_hp: int = MonsterSampah.HP_MONSTER_DASAR
var monster_hp: int = MonsterSampah.HP_MONSTER_DASAR
var monster_attack_power: int = 15

var player_hp: int = GameManager.MAX_HP_BASE
var player_max_hp: int = GameManager.MAX_HP_BASE

var current_dodge_dir: String = "" # "kiri" atau "kanan"
var dodge_timer: float = 0.0
var attack_cooldown: float = 0.0
var durasi_cooldown: float = 0.0

var monster_timer: float = 1.5
var incoming_attack_dir: String = "" # "kiri" atau "kanan"

var is_active: bool = false
var is_in_combat: bool = false
var combat_resolved: bool = false

# Compatibility getters for QA and external checks
var is_dodging: bool:
	get:
		return player_state == PlayerState.DODGING and dodge_timer >= AWAL_ELAK_AKTIF and dodge_timer <= AKHIR_ELAK_AKTIF

var is_player_busy: bool:
	get:
		return player_state != PlayerState.IDLE and player_state != PlayerState.BLOCKING
	set(val):
		if not val and player_state != PlayerState.KNOCKED_OUT:
			player_state = PlayerState.IDLE

func _ready() -> void:
	lensa.shader = preload("res://skrip/pertarungan/perspektif.gdshader")
	bg.material = lensa
	skala_pemain = pemain_tinju.scale
	skala_lawan = animasi_botol.scale
	animasi_botol.self_modulate.a = 0.0
	animasi_botol.sprite_frames = preload("res://skrip/monster/gerak_ring.gd").irama(pemain_tinju.sprite_frames, ANCAMAN_MONSTER)
	animasi_botol.play(&"idle")
	$UI.add_child(isyarat)
	isyarat.position = Vector2(29, 96)
	isyarat.size = Vector2(174, 38)
	isyarat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	isyarat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	isyarat.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	isyarat.add_theme_font_override("font", preload("res://aset/font/barlow_condensed/BarlowCondensed-BlackItalic.ttf"))
	isyarat.add_theme_font_size_override("font_size", 23)
	var dasar := StyleBoxFlat.new()
	dasar.bg_color = Color("101b32eb")
	dasar.set_corner_radius_all(7)
	isyarat.add_theme_stylebox_override("normal", dasar)
	telegraph_label.add_theme_stylebox_override("normal", dasar)
	telegraph_label.offset_left = -134
	telegraph_label.offset_right = 134
	telegraph_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	isyarat.hide()

	for bayang in [bayang_lawan,bayang_pemain]:
		var titik := PackedVector2Array()
		for i in 40:
			titik.append(Vector2.from_angle(TAU*i/40.0)*Vector2(94,16))
		bayang.polygon = titik
		bayang.color = Color(0.02,0.05,0.14,0.47)
		area_pertarungan.add_child(bayang)
		area_pertarungan.move_child(bayang,0)
	get_viewport().size_changed.connect(pusat_ring)
	pusat_ring()
	for b in [btn_jab,btn_hook,btn_uppercut,btn_block,btn_dodge_left,btn_dodge_right]:
		var kotak := StyleBoxFlat.new()
		kotak.bg_color = Color("13203cef")
		kotak.border_color = Color("ffd462") if b in [btn_jab,btn_hook,btn_uppercut] else Color("68dafa")
		kotak.border_width_bottom = 5
		kotak.set_corner_radius_all(16)
		b.add_theme_stylebox_override("normal",kotak)
		var tekan := kotak.duplicate() as StyleBoxFlat
		tekan.bg_color = Color("944436") if kotak.border_color == Color("ffd462") else Color("206688")
		b.add_theme_stylebox_override("pressed",tekan)
		b.focus_mode = Control.FOCUS_NONE
		b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		b.add_theme_font_override("font",preload("res://aset/font/barlow_condensed/BarlowCondensed-BlackItalic.ttf"))
		b.add_theme_font_size_override("font_size",21)
		if OS.get_name() == "Android":
			b.text = b.text.get_slice("\n",0)
	visible = false
	if telegraph_label:
		telegraph_label.visible = false
	if telegraph_icon:
		telegraph_icon.visible = false
	if feedback_floating:
		feedback_floating.visible = false
	if critical_splash:
		critical_splash.visible = false
	if efek_stun:
		efek_stun.hentikan_stun()
		
	add_child(daya)
	setup_touch_buttons()
	$UI.add_child(status_ring)
	GameManager.gaya(pemain_tinju)
	(pemain_tinju.material as ShaderMaterial).set_shader_parameter("ring_hd", true)

func setup_touch_buttons() -> void:
	btn_jab.pressed.connect(func(): eksekusi_pukulan("jab"))
	btn_hook.pressed.connect(func(): eksekusi_pukulan("hook"))
	btn_uppercut.pressed.connect(func(): eksekusi_pukulan("uppercut"))
	
	btn_dodge_left.pressed.connect(func(): eksekusi_dodge("kiri"))
	btn_dodge_right.pressed.connect(func(): eksekusi_dodge("kanan"))
	
	# Block button (support press & release)
	btn_block.button_down.connect(func():
		tahan_sentuh = true
		mulai_block()
	)
	btn_block.button_up.connect(akhiri_sentuhan)
	get_window().focus_exited.connect(akhiri_sentuhan)

	if KendaliSentuh.aktif():
		for b in [btn_jab, btn_hook, btn_uppercut, btn_block, btn_dodge_left, btn_dodge_right]:
			b.hide()
		kendali = KendaliSentuh.new()
		kendali.ring = true
		kendali.tombol = [daya.jurus, daya.ganti]
		kendali.elak.connect(eksekusi_dodge)
		kendali.bertahan.connect(func(aktif: bool):
			if aktif:
				tahan_sentuh = true
				mulai_block()
			else:
				akhiri_sentuhan()
		)
		kendali.pukul.connect(func(jenis: String):
			if tahan_sentuh and attack_cooldown <= 0:
				lepas_block()
			eksekusi_pukulan(jenis)
		)
		$UI/KontrolSentuh.add_child(kendali)

func akhiri_sentuhan() -> void:
	tahan_sentuh = false
	if not Input.is_key_pressed(KEY_SPACE) and not Input.is_key_pressed(KEY_B):
		lepas_block()

func mulai_pertarungan(data: Dictionary) -> void:
	if is_in_combat:
		return
		
	tahan_sentuh = false
	daya.reset()
	nomor_duel += 1
	is_in_combat = true
	combat_resolved = false
	is_active = true
	visible = true

	monster_info = data
	monster_max_hp = data.get("max_hp", MonsterSampah.HP_MONSTER_DASAR)
	monster_hp = monster_max_hp
	monster_attack_power = data.get("attack_damage", 15)
	
	player_max_hp = GameManager.max_hp
	player_hp = GameManager.player_hp
	
	var tex_path = data.get("texture", "").to_lower()
	var mon_name = data.get("name", "").to_lower()
	var mon_type = "plastik"
	if "apel" in mon_name:
		mon_type = "apel"
	elif "kardus" in tex_path.to_lower() or "kardus" in mon_name:
		mon_type = "kardus"
	elif "kaleng" in tex_path.to_lower() or "kaleng" in mon_name or "baterai" in mon_name:
		mon_type = "kaleng"
		
	gaya = mon_type
	pola = 0
	rentetan = 0
	balas_cepat = false
	reset_visual_monster()
	preload("res://skrip/monster/petinju.gd").ring(animasi_botol,gaya)
	var rig = animasi_botol.get_node("Rangka")
	rig.pemain = pemain_tinju
	status_ring.pasang(self,rig.wajah)
	player_state = PlayerState.IDLE
	monster_state = MonsterState.IDLE
	monster_timer = 1.5
	attack_cooldown = 0.0
	current_dodge_dir = ""
	aba_aba_elak = false
	dodge_timer = 0.0
	
	if telegraph_label:
		telegraph_label.visible = false
	if telegraph_icon:
		telegraph_icon.visible = false
	if critical_splash:
		critical_splash.visible = false
	if efek_stun:
		efek_stun.hentikan_stun()
	
	pukulan_pemain_kanan = true
	pukulan_pemain_sebelumnya = ""
	jeda_elak_monster = 0.0
	reset_visual_pemain()
		
	tampilkan_feedback("Mulai!", Color.YELLOW)

func reset_visual_monster() -> void:
	shake_duration = 0.0
	fokus = Vector2.ZERO
	mendekat = 0.
	surut = 0.
	mundur = 0.
	jarak_es = 0.
	lensa_zoom = 2.30
	lensa.set_shader_parameter("tumbuk",0.)
	kemiringan = 0.
	aksen = 0.
	hentak = Vector2.ZERO
	dorong = 0.0
	jeda_visual = 0.0
	pemain_tinju.speed_scale = 1.0
	animasi_botol.speed_scale = 1.0
	
	if efek_stun:
		efek_stun.hentikan_stun()
	if critical_splash:
		critical_splash.visible = false
		
	if not monster_node:
		return
	if gerak_serangan_monster and gerak_serangan_monster.is_valid():
		gerak_serangan_monster.kill()
	monster_node.position = POSISI_MONSTER
	monster_node.rotation = 0.0
	monster_node.scale = Vector2(1.0, 1.0)
	monster_node.modulate = Color.WHITE
	monster_node.visible = true
	
	animasi_botol.modulate = Color.WHITE
	animasi_botol.play(&"idle")
	animasi_botol.position = Vector2(0,119)
	bayang_lawan.position = POSISI_MONSTER + Vector2(0,117)
	bayang_pemain.position = POSISI_PEMAIN
	atur_kamera(0.0)

var ayunan: Tween

func reset_visual_pemain() -> void:
	daya.aktif = -1
	daya.fx.persiapan = 0.0
	isyarat.hide()
	if ayunan and ayunan.is_valid():
		ayunan.kill()
	pemain_tinju.position = POSISI_PEMAIN
	if reaksi_pemain and reaksi_pemain.is_valid():
		reaksi_pemain.kill()
	pemain_tinju.modulate = Color.WHITE
	pemain_tinju.rotation = 0.0
	pemain_tinju.speed_scale = 1.0
	pemain_tinju.play(&"idle")

func tampilkan_reaksi_pemain(tumbang: bool) -> void:
	reset_visual_pemain()
	pemain_tinju.modulate = Color(1.0, 0.55, 0.55) if not tumbang else Color.WHITE
	reaksi_pemain = create_tween()
	if tumbang:
		reaksi_pemain.tween_property(pemain_tinju, "rotation", -1.2, 0.42)
	else:
		var sisi := 1. if incoming_attack_dir=="kiri" else -1.
		var reaksi := Vector2(11.*sisi,7.)
		if jenis_pukulan_botol==&"hook": reaksi = Vector2(28.*sisi,12.)
		if jenis_pukulan_botol==&"uppercut": reaksi = Vector2(8.*sisi,-27.)
		reaksi_pemain.tween_property(pemain_tinju,"rotation",-.15*sisi,.06)
		reaksi_pemain.parallel().tween_property(pemain_tinju,"position",POSISI_PEMAIN+reaksi,.06).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		reaksi_pemain.tween_property(pemain_tinju, "rotation", 0.0, 0.16)
		reaksi_pemain.parallel().tween_property(pemain_tinju,"position",POSISI_PEMAIN,.16).set_trans(Tween.TRANS_SINE)
		reaksi_pemain.parallel().tween_property(pemain_tinju, "modulate", Color.WHITE, 0.16)

func _process(delta: float) -> void:
	if not is_active:
		return
	if combat_resolved:
		if daya.aktif>=0:
			daya.kombo.perbarui(delta)
		update_shake(delta)
		return
	daya.perbarui(delta,player_state==PlayerState.BLOCKING)
	if combat_resolved: return
	irama += delta*5.2
	if isyarat.visible:
		waktu_kontak -= delta
		if waktu_kontak <= 0.0:
			isyarat.hide()
	if player_state == PlayerState.IDLE:
		var tumpu := sin(irama*.57)
		pemain_tinju.position = pemain_tinju.position.lerp(POSISI_PEMAIN + Vector2(tumpu*7.4,cos(irama)*3.8),1.0-exp(-delta*17))
		pemain_tinju.rotation = lerp_angle(pemain_tinju.rotation,tumpu*.026,1.-exp(-delta*12.))
	elif player_state == PlayerState.BLOCKING:
		pemain_tinju.position = pemain_tinju.position.lerp(POSISI_PEMAIN + Vector2(0,6+sin(irama)*2),1.0-exp(-delta*18))
	if monster_state == MonsterState.IDLE:
		animasi_botol.position = animasi_botol.position.lerp(Vector2(sin(irama*0.45)*3,119+sin(irama)*2),1-exp(-delta*16))
	bayang_lawan.position.x = monster_node.position.x
	bayang_pemain.position.x = pemain_tinju.position.x
	update_shake(delta)
		
	# Update Attack Cooldown
	if attack_cooldown > 0.0:
		attack_cooldown = maxf(0.0, attack_cooldown - delta)
	# Update Dodge Window Timer
	if player_state == PlayerState.DODGING:
		dodge_timer += delta
		if dodge_timer >= DURASI_ELAK:
			player_state = PlayerState.IDLE
			current_dodge_dir = ""
			reset_visual_pemain()
				
	handle_keyboard_input()
	update_monster_ai(delta)

func handle_keyboard_input() -> void:
	if not is_active or combat_resolved:
		return
	if player_state == PlayerState.KNOCKED_OUT or player_state == PlayerState.HURT:
		return
		
	# Block (Tahan Spasi atau B)
	var block_pressed = tahan_sentuh or Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_B)
	if block_pressed and player_state == PlayerState.IDLE:
		mulai_block()
	elif not block_pressed and player_state == PlayerState.BLOCKING:
		lepas_block()
		
	if player_state != PlayerState.IDLE:
		return
		
	# Serangan Pukulan
	if Input.is_action_just_pressed("ui_accept") or Input.is_key_pressed(KEY_J) or Input.is_key_pressed(KEY_1):
		eksekusi_pukulan("jab")
	elif Input.is_key_pressed(KEY_K) or Input.is_key_pressed(KEY_2):
		eksekusi_pukulan("hook")
	elif Input.is_key_pressed(KEY_L) or Input.is_key_pressed(KEY_3):
		eksekusi_pukulan("uppercut")

func _input(event: InputEvent) -> void:
	if not is_active or combat_resolved:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F:
			daya.lepas()
		elif event.keycode == KEY_Q:
			daya.ganti_emblem()
	if player_state != PlayerState.IDLE:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_A, KEY_LEFT:
				eksekusi_dodge("kiri")
			KEY_D, KEY_RIGHT:
				eksekusi_dodge("kanan")

# ==================== KONTROL BLOCK ====================
func mulai_block() -> void:
	if not is_active or combat_resolved:
		return
	if player_state == PlayerState.IDLE:
		player_state = PlayerState.BLOCKING
		pemain_tinju.play(&"block")

func lepas_block() -> void:
	if player_state == PlayerState.BLOCKING:
		player_state = PlayerState.IDLE
		pemain_tinju.play(&"block_release")

# ==================== MEKANIK PUKULAN PEMAIN ====================
# Koreksi jangkauan sarung pada atlas tampak belakang. x/y adalah langkah
# di kanvas ring dan z adalah sudut bahu (radian) ketika tangan menyentuh lawan.
func pose_kontak(tipe: String, sisi: float) -> Vector3:
	# Atlas kiri dan kanan mengapit pipi yang berlawanan. Beri ruang
	# di tengah supaya mata dan reaksi lawan tetap terlihat saat kontak.
	match tipe:
		"hook": return Vector3(104.-51.*sisi,-30.,.065)
		"uppercut": return Vector3(104.-36.*sisi,67.,.046)
		_: return Vector3(96.-36.*sisi,12.,.083)

func eksekusi_pukulan(tipe: String) -> void:
	if player_state != PlayerState.IDLE or attack_cooldown > 0.0 or not is_active or combat_resolved:
		return

	var arah_pukul = "kanan" if pukulan_pemain_kanan else "kiri"
	var animasi_pukul = StringName(tipe + "_" + arah_pukul)
	var frames = pemain_tinju.sprite_frames
	if not frames.has_animation(animasi_pukul):
		return

	var damage: int
	var kecepatan = 1.0
	var jeda_tambahan = 0.0
	match tipe:
		"jab":
			damage = GameManager.get_jab_damage()
			kecepatan = 0.25 / GameManager.get_jab_cooldown()
		"hook":
			damage = GameManager.get_hook_damage()
			jeda_tambahan = 0.06
		"uppercut":
			damage = GameManager.get_uppercut_damage()
			jeda_tambahan = 0.08
		_:
			return

	# Durasi berasal dari urutan pose. Akselerasi gym tetap berlaku untuk jab.
	var kontak := indeks_kontak(frames, animasi_pukul)
	var waktu_impact = durasi_frame(frames, animasi_pukul, 0, kontak) / kecepatan
	var pemulihan = durasi_frame(frames, animasi_pukul, kontak, frames.get_frame_count(animasi_pukul)) / kecepatan
	durasi_cooldown = waktu_impact + pemulihan + jeda_tambahan
	attack_cooldown = durasi_cooldown
	player_state = PlayerState.ATTACKING
	waktu_kontak = waktu_impact
	isyarat.text = tipe.to_upper() + "   /   " + arah_pukul.to_upper()
	isyarat.add_theme_color_override("font_color", WARNA_JURUS[tipe])
	isyarat.show()
	var sisi := 1.0 if arah_pukul == "kanan" else -1.0
	sisi_pukulan = sisi
	var duel_saat_ini := nomor_duel
	pemain_tinju.play(animasi_pukul, kecepatan)
	var asal := POSISI_PEMAIN
	# Pindahkan berat ke kaki belakang, putar bahu, baru dorong ke sasaran.
	var tarik := Vector2(-9*sisi,4)
	var pose := pose_kontak(tipe,sisi)
	var sasaran := Vector2(pose.x,pose.y)
	var putar := pose.z
	if tipe == "hook":
		tarik = Vector2(-33*sisi,7)
	elif tipe == "uppercut":
		tarik = Vector2(-17*sisi,43)
	var kunci := 0.016 if tipe == "jab" else (0.08 if tipe == "hook" else 0.14)
	var siap: float = waktu_impact - minf(waktu_impact*.53, .24)
	kunci = minf(kunci,siap*.65)
	var bahu := sisi * (0.016 if tipe == "jab" else (0.195 if tipe == "hook" else 0.065))
	var lepas: float = waktu_impact-siap
	ayunan = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	ayunan.tween_property(pemain_tinju,"position",asal+tarik,maxf(.01,siap-kunci))
	ayunan.parallel().tween_property(pemain_tinju,"rotation",bahu,maxf(.01,siap-kunci))
	ayunan.tween_interval(kunci)
	ayunan.tween_property(pemain_tinju,"position",asal+sasaran,lepas).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	ayunan.parallel().tween_property(pemain_tinju,"rotation",putar,lepas)
	# Lanjutkan putaran bahu saat tinju lewat, lalu kembalikan tumpuan.
	var lanjut := Vector2(5.,-3.)
	if tipe=="hook": lanjut = Vector2(sisi*16.,6.)
	if tipe=="uppercut": lanjut = Vector2(sisi*4.,-50.)
	var diam: float = .17 if tipe=="jab" else .27
	ayunan.tween_property(pemain_tinju,"position",asal+sasaran+lanjut,pemulihan*diam).set_ease(Tween.EASE_OUT)
	ayunan.parallel().tween_property(pemain_tinju,"rotation",putar-sisi*.045,pemulihan*diam)
	ayunan.tween_property(pemain_tinju,"position",asal,pemulihan*(1.-diam))
	ayunan.parallel().tween_property(pemain_tinju,"rotation",0.0,pemulihan*(1.-diam))
	pukulan_pemain_kanan = not pukulan_pemain_kanan

	var serangan_berulang = (tipe == pukulan_pemain_sebelumnya)
	pukulan_pemain_sebelumnya = tipe
	rentetan = rentetan+1 if serangan_berulang else 1
	desis(duel_saat_ini,waktu_impact)
	if rentetan >= (3 if tipe == "jab" else 2) and jeda_elak_monster <= 0.0:
		# Monster hanya bereaksi mendekati impact jika masih siap menghindar.
		var waktu_reaksi = minf(waktu_impact*0.8,0.12)
		await get_tree().create_timer(waktu_impact - waktu_reaksi).timeout
		if not pukulan_pemain_aktif(duel_saat_ini):
			return
		if monster_state == MonsterState.IDLE:
			monster_mengelak(arah_pukul)
		waktu_impact = waktu_reaksi

	await get_tree().create_timer(waktu_impact).timeout
	if not pukulan_pemain_aktif(duel_saat_ini):
		return

	if monster_state == MonsterState.DODGING:
		tampilkan_feedback("Dielak! Ganti pukulan", Color.CYAN)
	else:
		if monster_state == MonsterState.VULNERABLE:
			damage = int(damage * 1.5)
			tampilkan_critical_hit(damage, tipe)
			shake_screen(9.0, 0.28)
		else:
			var shake_pwr = 2.5 if tipe == "jab" else (5.0 if tipe == "hook" else 7.5)
			shake_screen(shake_pwr, 0.16)
		terapkan_damage_ke_monster(damage, tipe)

	await get_tree().create_timer(pemulihan).timeout
	if pukulan_pemain_aktif(duel_saat_ini):
		player_state = PlayerState.IDLE
		reset_visual_pemain()

func indeks_kontak(frames: SpriteFrames, aksi: StringName) -> int:
	for i in frames.get_frame_count(aksi):
		if frames.get_frame_texture(aksi, i).has_meta(&"kontak"):
			return i
	assert(false, "Penanda kontak hilang pada " + str(aksi))
	return frames.get_frame_count(aksi) - 1

func durasi_frame(frames: SpriteFrames, animasi: StringName, awal: int, akhir: int) -> float:
	var durasi = 0.0
	for index in range(awal, akhir):
		durasi += frames.get_frame_duration(animasi, index)
	return durasi / frames.get_animation_speed(animasi)

func pukulan_pemain_aktif(duel_saat_ini: int) -> bool:
	return nomor_duel == duel_saat_ini and is_active and not combat_resolved and player_state == PlayerState.ATTACKING

# ==================== MEKANIK DODGE (MENGHINDAR) ====================
func eksekusi_dodge(arah: String) -> void:
	if player_state != PlayerState.IDLE or not is_active or combat_resolved:
		return
		
	player_state = PlayerState.DODGING
	current_dodge_dir = arah
	dodge_timer = 0.0
	
	pemain_tinju.play(StringName("dodge_" + arah))

func monster_mengelak(arah_pukul: String) -> void:
	monster_state = MonsterState.DODGING
	monster_timer = DURASI_ELAK
	balas_cepat = true
	jeda_elak_monster = JEDA_ELAK_MONSTER
	var arah_elak = "kiri" if arah_pukul == "kanan" else "kanan"
	animasi_botol.play(StringName("dodge_" + arah_elak))
	var offset_x = -38.0 if arah_elak == "kiri" else 38.0
	gerak_serangan_monster = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	gerak_serangan_monster.tween_property(monster_node, "position:x", POSISI_MONSTER.x + offset_x, 0.10)
	gerak_serangan_monster.tween_interval(DURASI_ELAK - 0.25)
	gerak_serangan_monster.tween_property(monster_node, "position:x", POSISI_MONSTER.x, 0.15)

# ==================== DAMAGE & FEEDBACK MONSTER ====================
func terapkan_damage_ke_monster(amount: int, tipe_pukul: String, spesial := -1, penutup := true) -> void:
	if not is_active or combat_resolved or monster_state == MonsterState.KNOCKED_OUT:
		return
		
	if spesial < 0:
		daya.tambah(8)
		var kena: Vector2 = daya.fx.titik_wajah(tipe_pukul,sisi_pukulan)
		daya.fx.pancar(kena,WARNA_JURUS[tipe_pukul],-1,.76 if tipe_pukul=="jab" else 1.18,daya.fx.pusat,sisi_pukulan,tipe_pukul)
	daya.lawan = minf(100.0,daya.lawan+9)
	if spesial < 0:
		dentum(tipe_pukul)
	jeda_visual = 0.028 if tipe_pukul == "jab" else 0.046
	pemain_tinju.speed_scale = 0.18
	dorong = 0.027 if tipe_pukul == "jab" else 0.061
	var penutup_kombo := spesial >= 0 and penutup
	var kuat := tipe_pukul != "jab" or penutup_kombo
	surut = .095 if penutup_kombo else (.065 if kuat else .032)
	kemiringan = sisi_pukulan * (.034 if kuat else .016)
	aksen = 1. if penutup_kombo else (.70 if kuat else .34)
	var rangka := animasi_botol.get_node_or_null("Rangka")
	if rangka:
		rangka.benturan(tipe_pukul,sisi_pukulan,penutup_kombo)
	monster_hp = maxi(0, monster_hp - amount)
		
	var judul := ("%d HIT" % daya.kombo.kena) if spesial >= 0 else tipe_pukul
	tampilkan_feedback("%s   −%d" % [judul.to_upper(),amount],Color("ffe293"))

	# Jab tetap memberi damage, tetapi monster menyelesaikan serangan yang sedang disiapkan.
	var monster_sedang_menyerang = monster_state == MonsterState.TELEGRAPH or monster_state == MonsterState.ATTACKING
	if spesial >= 0 or tipe_pukul != "jab" or not monster_sedang_menyerang or monster_hp == 0:
		reaksi_monster_kena_pukul(tipe_pukul,spesial if penutup else -1)

	if monster_hp == 0:
		menangkan_pertarungan()

func reaksi_monster_kena_pukul(tipe_pukul: String, spesial: int) -> void:
	if monster_state == MonsterState.BEKU:
		daya.cairkan()
	var jadwalkan_serangan_baru = monster_state != MonsterState.IDLE and monster_state != MonsterState.HURT
	if efek_stun:
		efek_stun.hentikan_stun()
	sembunyikan_telegraph()
	if gerak_serangan_monster and gerak_serangan_monster.is_running():
		gerak_serangan_monster.kill()

	daya.kuat = false
	monster_state = MonsterState.HURT
	animasi_botol.play(&"idle")
		
	var orig_pos = POSISI_MONSTER
	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	gerak_serangan_monster = tween
	# Sisakan waktu agar kepala bergerak lebih dulu, baru badan menyusul.
	if spesial >= 0:
		tween.tween_interval(daya.Emblem.TAHAN[spesial])
	if tipe_pukul == "uppercut":
		if spesial != daya.Emblem.NAGA:
			tween.tween_property(monster_node,"position:x",orig_pos.x,.14)
	else:
		tween.tween_property(monster_node,"position:y",orig_pos.y,.12)
	if tipe_pukul != "hook":
		tween.parallel().tween_property(monster_node,"rotation",0.0,.12)
	tween.parallel().tween_property(animasi_botol,"position",Vector2(0,119),.14)
	tween.parallel()
	visual_monster.modulate = Color(1.5, 0.84, 0.78, 1.0)
	
	if tipe_pukul == "meteor":
		tween.tween_property(monster_node,"position",orig_pos+Vector2(-28,62),.10).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(monster_node,"rotation",-.29,.10)
		tween.tween_property(monster_node,"position",orig_pos+Vector2(-10,-13),.20)
		tween.parallel().tween_property(monster_node,"rotation",.06,.20)
		tween.tween_property(monster_node,"position",orig_pos,.18)
		tween.parallel().tween_property(monster_node,"rotation",0.,.18)
	elif spesial == daya.Emblem.NAGA:
		# Beri ruang di samping kepalan agar dua siluet terbaca di puncak.
		var arah := sisi_pukulan
		tween.tween_method(func(t: float):
			var tinggi := 4.*t*(1.-t)
			monster_node.position = orig_pos + Vector2(124.*arah,-144.)*tinggi
			monster_node.rotation = arah*.32*sin(PI*t)
		,0.,1.,.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	elif spesial==daya.Emblem.TOPAN:
		tween.tween_method(func(t: float):
			monster_node.position = orig_pos+Vector2(54.*sisi_pukulan*sin(TAU*t),-88.*sin(PI*t))
			monster_node.rotation = .37*sisi_pukulan*sin(TAU*t)
		,0.,1.,.41).set_trans(Tween.TRANS_LINEAR)
	elif spesial==daya.Emblem.PISTOL:
		tween.tween_property(monster_node,"position",orig_pos+Vector2(21.*sisi_pukulan,-21.),.07)
		tween.tween_property(monster_node,"position",orig_pos,.24).set_trans(Tween.TRANS_BACK)
	elif spesial==daya.Emblem.PETIR:
		for i in 3:
			var x := (43. if i==0 else (-16. if i==1 else 0.))*sisi_pukulan
			tween.tween_property(monster_node,"position:x",orig_pos.x+x,.086)
			tween.parallel().tween_property(monster_node,"rotation",x*.006,.086)
	elif tipe_pukul == "uppercut":
		tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(monster_node, "position:y", orig_pos.y - 34.0, 0.12)
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(monster_node, "position:y", orig_pos.y, 0.22)
	elif tipe_pukul == "hook":
		# Putaran lateral kuat khas Punch Hero
		tween.tween_property(monster_node, "position:x", orig_pos.x + 24.0*sisi_pukulan, 0.08)
		tween.parallel().tween_property(monster_node, "rotation", 0.15*sisi_pukulan, 0.08)
		tween.tween_property(monster_node, "position:x", orig_pos.x, 0.14)
		tween.parallel().tween_property(monster_node, "rotation", 0.0, 0.14)
	else:
		# Jab snap cepat
		tween.tween_property(monster_node, "position:x", orig_pos.x + 9.0*sisi_pukulan, 0.05)
		tween.tween_property(monster_node, "position:x", orig_pos.x, 0.08)
		
	tween.tween_callback(func():
		visual_monster.modulate = Color.WHITE
		if not combat_resolved and monster_state == MonsterState.HURT:
			monster_kembali_siap(jadwalkan_serangan_baru)
			daya.efek_lanjutan(spesial)
	)

# ==================== AI MONSTER DENGAN TELEGRAPHING ====================
func update_monster_ai(delta: float) -> void:
	if not is_active or combat_resolved or monster_state == MonsterState.KNOCKED_OUT:
		return

	if daya.aktif>=0 and monster_state not in [MonsterState.DODGING,MonsterState.BEKU]:
		return
	jeda_elak_monster = maxf(0.0, jeda_elak_monster - delta)
	monster_timer -= delta

	match monster_state:
		MonsterState.IDLE:
			if monster_timer <= 0.0 and daya.aktif < 0:
				mulai_telegraph_serangan()
		MonsterState.TELEGRAPH:
			if not aba_aba_elak and monster_timer <= sisa_aba_elak:
				aba_aba_elak = true
				tampilkan_telegraph()
			var siaga := 1.0-clampf(monster_timer/float(ANCAMAN_MONSTER[jenis_pukulan_botol]),0,1)
			var arah := -1.0 if incoming_attack_dir == "kiri" else 1.0
			var tekuk := 6.0 if jenis_pukulan_botol == &"uppercut" else 2.0
			animasi_botol.position = asal_siaga.lerp(Vector2(arah*9,119+tekuk),smoothstep(0.0,1.0,siaga))
			if monster_timer <= 0.0:
				lepaskan_serangan_monster()
		MonsterState.VULNERABLE:
			monster_node.rotation = sin((1.5-monster_timer)*12.0) * 0.095 * smoothstep(0.0,0.24,monster_timer)
			if monster_timer <= 0.0:
				monster_node.rotation = 0.0
				if efek_stun:
					efek_stun.hentikan_stun()
				monster_kembali_siap()
		MonsterState.BEKU:
			if monster_timer <= 0.0:
				daya.cairkan()
				monster_kembali_siap()
		MonsterState.DODGING:
			if monster_timer <= 0.0:
				monster_kembali_siap()
				monster_timer = 0.05

func monster_kembali_siap(jadwalkan_serangan_baru: bool = true) -> void:
	monster_state = MonsterState.IDLE
	if jadwalkan_serangan_baru:
		monster_timer = randf_range(0.85, 1.35)
	animasi_botol.play(&"idle")

func mulai_telegraph_serangan() -> void:
	if not is_active or combat_resolved or monster_state != MonsterState.IDLE:
		return

	monster_state = MonsterState.TELEGRAPH
	var jurus := ANCAMAN_MONSTER.keys()
	var khas := {"plastik": &"jab", "kardus": &"hook", "kaleng": &"uppercut", "apel": &"jab"}
	jenis_pukulan_botol = khas[gaya] if pola % 3 == 0 else jurus.pick_random()
	if balas_cepat:
		jenis_pukulan_botol = &"jab"
		balas_cepat = false
	daya.kuat = daya.lawan>=100
	if daya.kuat:
		jenis_pukulan_botol = &"uppercut"
	asal_siaga = animasi_botol.position
	pola += 1
	monster_timer = ANCAMAN_MONSTER[jenis_pukulan_botol]
	incoming_attack_dir = "kiri" if randf() < 0.5 else "kanan"
	aba_aba_elak = false
	# Hitung mundur dari frame kontak agar elak saat aba-aba selalu sah.
	var pukul := StringName("punch_%s_%s" % [jenis_pukulan_botol, incoming_attack_dir])
	var frames := animasi_botol.sprite_frames
	sisa_aba_elak = JARAK_ABA_KE_KONTAK - durasi_frame(frames, pukul, 0, indeks_kontak(frames, pukul))

	animasi_botol.play(StringName("telegraph_%s_%s" % [jenis_pukulan_botol, incoming_attack_dir]))
	tampilkan_telegraph()

func tampilkan_telegraph() -> void:
	if telegraph_label:
		telegraph_label.visible = true
		if aba_aba_elak:
			var arah_elak = "KANAN" if incoming_attack_dir == "kiri" else "KIRI"
			telegraph_label.text = "%s  /  ELAK %s!" % [jenis_pukulan_botol.to_upper(), arah_elak]
			telegraph_label.modulate = Color.YELLOW
		else:
			telegraph_label.text = "%s  /  %s" % [jenis_pukulan_botol.to_upper(), incoming_attack_dir.to_upper()]
			telegraph_label.modulate = WARNA_JURUS[jenis_pukulan_botol]
		if daya.kuat and not aba_aba_elak:
			telegraph_label.text = "SUPER  " + telegraph_label.text
	if telegraph_icon:
		telegraph_icon.visible = true
		telegraph_icon.position.x = -123 if incoming_attack_dir == "kiri" else 100
		telegraph_icon.modulate = telegraph_label.modulate if telegraph_label else Color.WHITE
	visual_monster.modulate = Color(1.15, 0.9, 0.79) if aba_aba_elak else Color.WHITE

func sembunyikan_telegraph() -> void:
	aba_aba_elak = false
	if telegraph_label:
		telegraph_label.visible = false
	if telegraph_icon:
		telegraph_icon.visible = false
	visual_monster.modulate = Color.WHITE

func lepaskan_serangan_monster() -> void:
	if not is_active or combat_resolved or monster_state != MonsterState.TELEGRAPH:
		return

	monster_state = MonsterState.ATTACKING
	var super_lawan := daya.kuat
	daya.kuat = false
	daya.lawan = 0.0 if super_lawan else minf(100.0,daya.lawan+27)
	daya.suara_aksi("ayun",-7,.82)
	sembunyikan_telegraph()
	var animasi = StringName("punch_%s_%s" % [jenis_pukulan_botol, incoming_attack_dir])
	var frames = animasi_botol.sprite_frames
	var kontak := indeks_kontak(frames, animasi)
	var ayun = durasi_frame(frames, animasi, 0, kontak)
	var pemulihan = durasi_frame(frames, animasi, kontak, frames.get_frame_count(animasi))
	animasi_botol.play(animasi)

	var sisi := -1. if incoming_attack_dir=="kiri" else 1.
	var target_x := POSISI_PEMAIN.x + (76. if sisi<0 else 69.)
	var tujuan := Vector2(target_x,POSISI_MONSTER.y+26.)
	var busur := Vector2(sisi*11.,-2.)
	match jenis_pukulan_botol:
		&"hook": busur = Vector2(24.*sisi,-13.)
		&"uppercut": busur = Vector2(9.*sisi,34.)
	gerak_serangan_monster = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	gerak_serangan_monster.tween_method(func(t: float):
		monster_node.position = POSISI_MONSTER.lerp(tujuan,t)+busur*sin(PI*t)
	,0.,1.,ayun)
	gerak_serangan_monster.parallel().tween_property(animasi_botol, "position", Vector2(0,119), ayun)
	gerak_serangan_monster.tween_property(monster_node, "position", POSISI_MONSTER, pemulihan)

	var duel_saat_ini = nomor_duel
	await get_tree().create_timer(ayun).timeout
	if not serangan_monster_aktif(duel_saat_ini):
		return

	if is_dodging and current_dodge_dir != incoming_attack_dir:
		monster_state = MonsterState.VULNERABLE
		monster_timer = 1.5
		daya.tambah(17)
		tampilkan_feedback("Serang balik!", Color.CYAN)
		if efek_stun:
			efek_stun.mulai_stun()
		return

	var rig = animasi_botol.get_node("Rangka")
	var sarung: Polygon2D = rig.sarung[0 if sisi<0 else 1]
	var titik_kena: Vector2 = daya.fx.to_local(sarung.global_position)
	if player_state == PlayerState.BLOCKING or daya.fx.persiapan > 0:
		daya.fx.pancar(titik_kena,Color("64eaff"),-1,1.15)
		if daya.aktif < 0:
			daya.tambah(8)
		dentum("block")
		player_hp = max(0, player_hp - 2)
		GameManager.damage_player(2)
		tampilkan_feedback("TERTAHAN! -2 HP", Color.AQUAMARINE)
		if player_hp <= 0:
			kalah_pertarungan()
			return
	else:
		var damage = maxi(1, roundi(monster_attack_power * PENGALI_DAMAGE_MONSTER[jenis_pukulan_botol]))
		daya.fx.pancar(titik_kena,Color("ff7744"),-1,1.65 if super_lawan else .95)
		pemain_terkena_serangan(damage+8 if super_lawan else damage)

	await get_tree().create_timer(pemulihan).timeout
	if serangan_monster_aktif(duel_saat_ini):
		monster_kembali_siap()

func serangan_monster_aktif(duel_saat_ini: int) -> bool:
	return nomor_duel == duel_saat_ini and is_active and not combat_resolved and monster_state == MonsterState.ATTACKING

func pemain_terkena_serangan(amount: int) -> void:
	if not is_active or combat_resolved or player_state == PlayerState.KNOCKED_OUT:
		return
		
	player_hp = max(0, player_hp - amount)
	GameManager.damage_player(amount)
	dentum(jenis_pukulan_botol)
	kemiringan = -.028 if incoming_attack_dir=="kiri" else .028
	aksen = .67
	
	player_state = PlayerState.HURT
	tampilkan_reaksi_pemain(false)
		
	tampilkan_feedback("Kena! -%d HP" % amount, Color.RED)
	shake_screen(6.0, 0.2)
	
	if player_hp <= 0:
		kalah_pertarungan()
	else:
		await get_tree().create_timer(0.25).timeout
		if is_active and not combat_resolved and player_state == PlayerState.HURT:
			player_state = PlayerState.IDLE
			reset_visual_pemain()

func menangkan_pertarungan() -> void:
	if combat_resolved:
		return
	combat_resolved = true
	monster_state = MonsterState.KNOCKED_OUT
	
	sembunyikan_telegraph()
	if efek_stun:
		efek_stun.hentikan_stun()
		
	feedback_floating.hide()
	daya.fx.waktu_ko = 0.
	daya.atur_kontrol()
	shake_screen(17.,.34)
	# Biarkan lontaran terbaca, lalu ambil alih pose sekali saat mulai jatuh.
	var duel := nomor_duel
	tumbang_lawan = create_tween()
	tumbang_lawan.tween_interval(.38)
	tumbang_lawan.tween_callback(func():
		if gerak_serangan_monster and gerak_serangan_monster.is_valid():
			gerak_serangan_monster.kill()
		visual_monster.modulate = Color.WHITE
	)
	tumbang_lawan.tween_property(monster_node,"rotation",PI*.5,.33).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tumbang_lawan.parallel().tween_property(monster_node,"position",POSISI_MONSTER+Vector2(44.,69.),.33).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tumbang_lawan.tween_callback(func(): daya.suara_aksi("blok",-7.,.65))
	tumbang_lawan.tween_property(monster_node,"position:y",POSISI_MONSTER.y+60.,.065)
	tumbang_lawan.tween_property(monster_node,"position:y",POSISI_MONSTER.y+69.,.08)
	tumbang_lawan.tween_interval(.36)
	await tumbang_lawan.finished
	if not is_active or nomor_duel!=duel: return
	tutup_arena()
	pertarungan_selesai.emit(true, monster_info)

func kalah_pertarungan() -> void:
	if combat_resolved:
		return
	combat_resolved = true
	player_state = PlayerState.KNOCKED_OUT
	
	if telegraph_label:
		telegraph_label.visible = false
	if telegraph_icon:
		telegraph_icon.visible = false
	if efek_stun:
		efek_stun.hentikan_stun()
		
	tampilkan_reaksi_pemain(true)
		
	tampilkan_feedback("K.O.   /   KAMU TUMBANG", Color.RED)
	await get_tree().create_timer(0.6).timeout
	tutup_arena()
	pertarungan_selesai.emit(false, monster_info)

func tutup_arena() -> void:
	if tumbang_lawan and tumbang_lawan.is_valid():
		tumbang_lawan.kill()
	tahan_sentuh = false
	daya.reset()
	is_active = false
	is_in_combat = false
	combat_resolved = true
	visible = false
	player_state = PlayerState.IDLE
	monster_state = MonsterState.IDLE
	current_dodge_dir = ""
	aba_aba_elak = false
	dodge_timer = 0.0
	attack_cooldown = 0.0
	monster_timer = 999.0
	incoming_attack_dir = ""
	
	if telegraph_label:
		telegraph_label.visible = false
	if telegraph_icon:
		telegraph_icon.visible = false
	if feedback_floating:
		feedback_floating.visible = false
	if critical_splash:
		critical_splash.visible = false
	if efek_stun:
		efek_stun.hentikan_stun()
	if area_pertarungan:
		atur_kamera(0.0)
		
	# Reset visual monster & pemain agar siap untuk pertarungan berikutnya
	reset_visual_monster()
	reset_visual_pemain()

func tampilkan_feedback(text: String, color: Color) -> void:
	if not feedback_floating:
		return
	if pesan:
		pesan.kill()
	feedback_floating.position.x = get_viewport().get_visible_rect().size.x/2.0+12
	feedback_floating.position.y = 188
	feedback_floating.text = text
	feedback_floating.modulate = color
	feedback_floating.visible = true
	var tween = create_tween()
	pesan = tween
	tween.tween_property(feedback_floating, "position:y", 143.0, 0.38)
	tween.tween_property(feedback_floating, "modulate:a", 0.0, 0.4)
	tween.tween_callback(func():
		feedback_floating.visible = false
		feedback_floating.position.y = 146.0
		feedback_floating.modulate.a = 1.0
	)

func shake_screen(intensity: float, duration: float) -> void:
	shake_intensity = intensity
	shake_duration = duration
	waktu_getar = duration

func update_shake(delta: float) -> void:
	if jeda_visual > 0.0:
		jeda_visual -= delta
		if jeda_visual <= 0.0:
			pemain_tinju.speed_scale = 1.0
	shake_duration = maxf(0,shake_duration-delta)
	# Satu sentakan teredam. Mulai dan selesai di titik netral pada semua fps.
	var u := 1.-shake_duration/maxf(.001,waktu_getar)
	var getar := shake_intensity*(1.-u)*(1.-u)
	hentak = Vector2(sin(TAU*u)*sisi_pukulan,-.65*sin(PI*u))*getar
	atur_kamera(delta)

func atur_kamera(delta: float) -> void:
	var tekanan := daya.kombo.tekanan
	var hantaman := daya.kombo.hentakan
	var lompat := daya.kombo.lompat
	var penutup := daya.kombo.fokus_akhir
	var gerak := pemain_tinju.position-POSISI_PEMAIN
	var gerak_lawan := monster_node.position-POSISI_MONSTER
	var jatuh := smoothstep(.26,.78,daya.fx.waktu_ko)
	var target := gerak*.16+gerak_lawan*.23+Vector2(0.,38.)*jatuh
	target += Vector2(-42,20)*daya.fx.persiapan+Vector2(-4,-44)*lompat
	# Sisakan ruang untuk kedua ujung berlian, termasuk ketika kombo usai.
	var es := daya.fx.beku or daya.fx.retakan>=0. or (daya.aktif==daya.Emblem.ES and penutup>.65)
	jarak_es = lerpf(jarak_es,1. if es else 0.,1.-exp(-delta*12.))
	var langit := penutup if daya.aktif==daya.Emblem.METEOR else 0.
	target += Vector2(1.,49.)*jarak_es + Vector2(0,-46)*langit
	if daya.fx.ancang==daya.Emblem.NAGA:
		var u := daya.fx.fase
		target.y += 40.*smoothstep(.16,.42,u)*(1.-smoothstep(.72,.96,u))
	var hadap := sin(irama*.31)
	fokus = fokus.lerp(target,1.0-exp(-delta*9.0))
	dorong *= exp(-delta*11.)
	surut *= exp(-delta*7.)
	mundur = lerpf(mundur,surut,1.-exp(-delta*20.))
	kemiringan *= exp(-delta*9.)
	aksen *= exp(-delta*6.)
	# Saat pemain melangkah ke arah lawan, kamera tertinggal sedikit.
	# Perubahan skala berporos di kaki, bukan di pusat sprite.
	var langkah := 0.
	if player_state == PlayerState.ATTACKING:
		langkah = clampf(gerak.x/68.,-.43,1.)*(1.-lompat)
	mendekat = lerpf(mendekat,langkah,1.-exp(-delta*22.))
	var maju_lawan := clampf(gerak_lawan.y/26.,0.,1.) if monster_state==MonsterState.ATTACKING else 0.
	var kedalaman := (1.+.042*(1.-lompat))/(1.+.049*mendekat)
	pemain_tinju.scale = skala_pemain*kedalaman
	animasi_botol.scale = skala_lawan/(1.+mundur-.06*maju_lawan)
	bayang_pemain.scale = Vector2(1.-.42*lompat,1.-.28*lompat)
	bayang_pemain.modulate.a = 1.-.65*lompat
	bayang_lawan.scale = Vector2.ONE*(1.-mundur)
	bayang_lawan.modulate.a = 1.-clampf(-gerak_lawan.y*.009,0.,.65)
	# Buka bidang pandang sebelum lepas landas agar kepalan tidak terpotong.
	var naik := smoothstep(.38,1.,penutup) if daya.aktif==daya.Emblem.NAGA else 0.
	var lebar := maxf(lompat*1.08,naik*.68)
	var desak := .075*mendekat+.17*penutup*(1.-lebar)+.08*maju_lawan
	var tujuan := 2.30+.16*daya.fx.persiapan-.98*lebar+desak
	tujuan += .40*tekanan-.34*hantaman*(1.-lebar)
	tujuan = lerpf(tujuan,1.065,jarak_es)
	tujuan = lerpf(tujuan,1.33,langit)
	tujuan = lerpf(tujuan,1.48,jatuh)
	lensa_zoom = lerpf(lensa_zoom,tujuan,1.-exp(-delta*16.))
	var zoom := lensa_zoom+dorong*.52
	var miring := kemiringan*.42-.026*pemain_tinju.rotation+sisi_pukulan*(.049*hantaman-.038*tekanan)
	lensa.set_shader_parameter("tumbuk",hantaman)
	lensa.set_shader_parameter("warna",daya.fx.warna)
	area_pertarungan.rotation = miring
	area_pertarungan.scale = Vector2.ONE*zoom
	area_pertarungan.position = Vector2(576,324)-((Vector2(570,217)+fokus)*zoom).rotated(miring)+hentak
	bg.pivot_offset = bg.size*.5
	bg.scale = Vector2.ONE*1.10
	bg.rotation = miring*.59
	bg.position = hentak*.26
	var geser := (fokus+Vector2(2.*hadap,0.))/Vector2(900.,720.)
	lensa.set_shader_parameter("geser",geser)
	lensa.set_shader_parameter("maju",desak*.58+dorong*.48-.038*lompat)
	lensa.set_shader_parameter("aksen",maxf(aksen,penutup*.82))

func tampilkan_critical_hit(damage: int, tipe_pukul: String) -> void:
	if not critical_splash:
		return
	var text_bonus = critical_splash.get_node_or_null("VBox/TextBonus") as Label
	if text_bonus:
		text_bonus.text = "150%% CRITICAL: %d DMG (%s)!" % [damage, tipe_pukul.to_upper()]
		
	critical_splash.visible = true
	critical_splash.scale = Vector2(0.2, 0.2)
	critical_splash.modulate.a = 1.0
	
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(critical_splash, "scale", Vector2(1.2, 1.2), 0.18)
	tween.set_trans(Tween.TRANS_LINEAR)
	tween.tween_property(critical_splash, "scale", Vector2(1.0, 1.0), 0.12)
	tween.tween_interval(0.35)
	tween.tween_property(critical_splash, "modulate:a", 0.0, 0.25)
	tween.tween_callback(func():
		critical_splash.visible = false
	)

func pusat_ring() -> void:
	offset = (get_viewport().get_visible_rect().size-Vector2(1152,648))*0.5
	# Kontrol GUI sudah memakai anchor viewport.
	$Latar.position = -offset
	$UI.position = -offset

func desis(duel: int, durasi: float) -> void:
	await get_tree().create_timer(maxf(0.01,durasi-.116)).timeout
	if pukulan_pemain_aktif(duel):
		daya.suara_aksi("ayun",-7,1.05)

func dentum(jurus: String) -> void:
	var nada: float = {"jab":1.25,"hook":.98,"uppercut":.81,"block":1.2}.get(jurus,1.0)
	daya.suara_aksi("blok" if jurus=="block" else "hantam",-5,nada*randf_range(.96,1.04))
