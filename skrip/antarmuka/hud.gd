extends CanvasLayer

class_name HUD

@onready var hp_bar: ProgressBar = $Margin/TopBar/VBoxStatus/HPContainer/HPBar
@onready var hp_text: Label = $Margin/TopBar/VBoxStatus/HPContainer/HPText
@onready var score_label: Label = $Margin/TopBar/VBoxStatus/ScoreLabel
@onready var trash_label: Label = $Margin/TopBar/VBoxStatus/TrashLabel
@onready var monster_label: Label = $Margin/TopBar/VBoxStatus/MonsterLabel
@onready var mission_label: Label = $Margin/TopBar/VBoxStatus.get_node_or_null("MissionLabel")

@onready var btn_pilah_cepat: Button = $Margin/TopBar/BtnPilahCepat

# Mobile Virtual Touch Controls
@onready var touch_controls: Control = $TouchControls
@onready var btn_up: Button = $TouchControls/DPad/BtnUp
@onready var btn_down: Button = $TouchControls/DPad/BtnDown
@onready var btn_left: Button = $TouchControls/DPad/BtnLeft
@onready var btn_right: Button = $TouchControls/DPad/BtnRight
@onready var btn_attack: Button = $TouchControls/Actions/BtnAttack
@onready var btn_interact: Button = $TouchControls/Actions/BtnInteract

# Dialog Konfirmasi Tantangan
@onready var dialog_konfirmasi: PanelContainer = $DialogKonfirmasi
@onready var dialog_desc: Label = $DialogKonfirmasi/VBox/DescLabel
@onready var btn_tantang: Button = $DialogKonfirmasi/VBox/HBoxBtn/BtnTantang
@onready var btn_batal: Button = $DialogKonfirmasi/VBox/HBoxBtn/BtnBatal

var player_ref: CharacterBody2D = null
var arena_ref: CanvasLayer = null

var touch_dir: Vector2 = Vector2.ZERO
var active_monster_target: Node2D = null
var current_interact_target: Node2D = null

var pusat := preload("res://skrip/antarmuka/pusat.gd").new()

func _ready() -> void:
	add_child(pusat)
	var peta := pusat.tombol($Margin/TopBar,"Peta",func():
		if not is_dialog_open() and get_parent().has_method("toggle_map_overview"):
			get_parent().toggle_map_overview()
	)
	peta.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var latar := Panel.new()
	latar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	latar.show_behind_parent = true
	latar.add_theme_stylebox_override("panel",pusat.kotak(Color("101b2af0")))
	add_child(latar)
	latar.z_index = -1
	latar.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	latar.position = Vector2(10,8)
	latar.size = Vector2(372,149)
	for b in [btn_interact,btn_attack,btn_up,btn_down,btn_left,btn_right,btn_pilah_cepat]:
		var gaya := pusat.kotak(Color("101b2af0"),8)
		if b in [btn_interact,btn_attack,btn_pilah_cepat]:
			b.add_theme_font_override("font",pusat.JUDUL_FONT)
			b.add_theme_font_size_override("font_size",23)
		gaya.content_margin_left = 4
		gaya.content_margin_right = 4
		b.add_theme_stylebox_override("normal", gaya)
		b.add_theme_stylebox_override("pressed", pusat.kotak(Color("237976")))
	var nav := pusat.tombol($Margin/TopBar, "Menu Kota", func():
		if not is_dialog_open():
			touch_dir = Vector2.ZERO
			pusat.buka(2 if GameManager.siap_setor > 0 else 0)
	,true)
	nav.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	btn_pilah_cepat.text = "Tas"
	btn_pilah_cepat.custom_minimum_size = Vector2(120,52)
	btn_pilah_cepat.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	btn_attack.text = "PUKUL"
	btn_interact.text = "PILAH"
	_on_hp_changed(GameManager.player_hp,GameManager.max_hp)
	_on_score_changed(GameManager.score)
	add_to_group("hud")
	GameManager.hp_changed.connect(_on_hp_changed)
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.trash_collected.connect(func(_d): update_badges())
	GameManager.trash_sorted.connect(func(_s, _m, _d): update_badges())
	GameManager.stats_updated.connect(func(): update_badges())
	GameManager.milestone_reached.connect(_on_milestone_reached)
	
	btn_pilah_cepat.pressed.connect(buka_arena_pemilahan)
	
	if btn_tantang:
		btn_tantang.pressed.connect(_on_btn_tantang_pressed)
	if btn_batal:
		btn_batal.pressed.connect(_on_btn_batal_pressed)
	
	setup_touch_controls()
	update_badges()

var kios := -1

func _process(_delta: float) -> void:
	for panel in ["ArenaTinju", "ArenaPemilahan", "GymUpgradePopup", "GameOverPopup"]:
		var layar := get_parent().get_node_or_null(panel)
		if layar and layar.visible:
			hide()
			touch_dir = Vector2.ZERO
			return
	show()
	if not player_ref or not is_instance_valid(player_ref):
		player_ref = get_tree().get_first_node_in_group("pemain") as CharacterBody2D
		
	if player_ref and is_instance_valid(player_ref):
		var dekat := -1
		for id in [2,3]:
			var toko := get_parent().get_node_or_null("Bank" if id == 2 else "Toko")
			if toko and player_ref.global_position.distance_to(toko.global_position) < 115:
				dekat = id
		if kios != dekat:
			kios = dekat
			set_interact_target(current_interact_target)
		if kios != -1 and not is_instance_valid(current_interact_target):
			btn_interact.text = "Setor" if kios == 2 else "Toko"
		if is_dialog_open():
			player_ref.virtual_input_vector = Vector2.ZERO
		else:
			player_ref.virtual_input_vector = touch_dir

func setup_touch_controls() -> void:
	# D-Pad Button Events (button_down & button_up)
	btn_up.button_down.connect(func(): touch_dir.y = -1.0)
	btn_up.button_up.connect(func(): if touch_dir.y < 0: touch_dir.y = 0.0)
	
	btn_down.button_down.connect(func(): touch_dir.y = 1.0)
	btn_down.button_up.connect(func(): if touch_dir.y > 0: touch_dir.y = 0.0)
	
	btn_left.button_down.connect(func(): touch_dir.x = -1.0)
	btn_left.button_up.connect(func(): if touch_dir.x < 0: touch_dir.x = 0.0)
	
	btn_right.button_down.connect(func(): touch_dir.x = 1.0)
	btn_right.button_up.connect(func(): if touch_dir.x > 0: touch_dir.x = 0.0)
	
	btn_attack.pressed.connect(func():
		if player_ref and is_instance_valid(player_ref):
			player_ref.trigger_attack()
	)
	
	btn_interact.pressed.connect(on_btn_interact_pressed)

func set_interact_target(target: Node2D) -> void:
	current_interact_target = target
	if current_interact_target and is_instance_valid(current_interact_target):
		if current_interact_target.is_in_group("monster"):
			btn_interact.text = "TANTANG"
		elif current_interact_target.is_in_group("gym"):
			btn_interact.text = "GYM"
		else:
			btn_interact.text = "PILAH"
	else:
		btn_interact.text = "PILAH"

func on_btn_interact_pressed() -> void:
	if kios != -1 and not is_instance_valid(current_interact_target):
		pusat.buka(kios)
		return
	if current_interact_target and is_instance_valid(current_interact_target):
		if current_interact_target.is_in_group("monster"):
			buka_konfirmasi_tantangan(current_interact_target)
		elif current_interact_target.is_in_group("gym"):
			if current_interact_target.has_method("buka_gym"):
				current_interact_target.buka_gym()
		else:
			buka_arena_pemilahan()
	else:
		buka_arena_pemilahan()

func is_dialog_open() -> bool:
	var gym_popup = get_tree().get_first_node_in_group("gym_popup")
	var is_gym_open = (gym_popup != null and gym_popup.visible)
	return (dialog_konfirmasi != null and dialog_konfirmasi.visible) or is_gym_open


func buka_konfirmasi_tantangan(monster: Node2D) -> void:
	if not monster or not is_instance_valid(monster):
		return
	active_monster_target = monster
	var m_name = monster.get("monster_name")
	if m_name == null or m_name == "":
		m_name = "Monster Sampah"
	dialog_desc.text = "Tantang %s untuk bertarung?" % m_name
	dialog_konfirmasi.visible = true
	touch_dir = Vector2.ZERO

func tutup_konfirmasi_tantangan() -> void:
	if dialog_konfirmasi:
		dialog_konfirmasi.visible = false
	active_monster_target = null

func _on_btn_tantang_pressed() -> void:
	dialog_konfirmasi.visible = false
	var m = active_monster_target
	active_monster_target = null
	if m and is_instance_valid(m) and m.has_method("konfirmasi_tantangan_diterima"):
		m.konfirmasi_tantangan_diterima()

func _on_btn_batal_pressed() -> void:
	dialog_konfirmasi.visible = false
	var m = active_monster_target
	active_monster_target = null
	if m and is_instance_valid(m) and m.has_method("konfirmasi_tantangan_dibatalkan"):
		m.konfirmasi_tantangan_dibatalkan()

func _unhandled_input(event: InputEvent) -> void:
	if kios != -1 and not is_dialog_open() and event is InputEventKey and event.pressed and event.keycode == KEY_E:
		if not get_parent().get_node("ArenaTinju").visible and not get_parent().get_node("ArenaPemilahan").visible:
			on_btn_interact_pressed()
			get_viewport().set_input_as_handled()
			return
	if dialog_konfirmasi.visible:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
				_on_btn_tantang_pressed()
				get_viewport().set_input_as_handled()
			elif event.keycode == KEY_ESCAPE:
				_on_btn_batal_pressed()
				get_viewport().set_input_as_handled()

func _on_hp_changed(current: int, max_val: int) -> void:
	if hp_bar:
		hp_bar.max_value = max_val
		hp_bar.value = current
	if hp_text:
		hp_text.text = "HP: %d / %d" % [current, max_val]

func _on_score_changed(new_score: int) -> void:
	if score_label:
		score_label.text = "Poin   %d" % new_score

func update_badges() -> void:
	if trash_label:
		trash_label.text = "Lv. %d    •    %d koin    •    Tas %d" % [GameManager.level(),GameManager.koin,GameManager.trash_inventory.size()]
	if monster_label:
		monster_label.text = "Misi    %d/3 KO    •    %d/3 pilahan" % [mini(GameManager.monsters_defeated,3),mini(GameManager.total_trash_sorted,3)]
	if mission_label:
		if not GameManager.trash_inventory.is_empty():
			mission_label.text = "Buka Pilah dan pilih tong yang cocok."
		elif GameManager.siap_setor > 0:
			mission_label.text = "Menu Kota  /  Bank Sampah   •   Setor %d" % GameManager.siap_setor
		else:
			mission_label.text = "Tantang monster dan ambil sampahnya."

func _on_milestone_reached(title: String, desc: String, _bonus: int) -> void:
	update_badges()
	if mission_label:
		mission_label.text = "🏆 PENCAPAIAN: %s!" % title


func buka_arena_pemilahan() -> void:
	if not arena_ref:
		arena_ref = get_tree().get_first_node_in_group("arena_pemilahan") as CanvasLayer
	if arena_ref:
		arena_ref.buka_arena()
