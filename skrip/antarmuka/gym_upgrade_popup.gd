extends CanvasLayer

class_name GymUpgradePopup

# Antarmuka Latihan & Peningkatan Kemampuan Superhero
# Mengizinkan pemain membelanjakan poin sampah/skor untuk melatih
# pukulan Jab, Hook, Uppercut, dan meningkatkan Stamina/HP maksimal.

@onready var panel: PanelContainer = $Panel
@onready var title_label: Label = $Panel/VBox/TitleLabel
@onready var score_label: Label = $Panel/VBox/ScoreLabel
@onready var feedback_label: Label = $Panel/VBox/FeedbackLabel

# Tombol & Label Upgrade Jab
@onready var jab_level_label: Label = $Panel/VBox/HBoxTracks/CardJab/VBox/LevelLabel
@onready var jab_stat_label: Label = $Panel/VBox/HBoxTracks/CardJab/VBox/StatLabel
@onready var jab_cost_label: Label = $Panel/VBox/HBoxTracks/CardJab/VBox/CostLabel
@onready var btn_upgrade_jab: Button = $Panel/VBox/HBoxTracks/CardJab/VBox/BtnUpgrade

# Tombol & Label Upgrade Hook
@onready var hook_level_label: Label = $Panel/VBox/HBoxTracks/CardHook/VBox/LevelLabel
@onready var hook_stat_label: Label = $Panel/VBox/HBoxTracks/CardHook/VBox/StatLabel
@onready var hook_cost_label: Label = $Panel/VBox/HBoxTracks/CardHook/VBox/CostLabel
@onready var btn_upgrade_hook: Button = $Panel/VBox/HBoxTracks/CardHook/VBox/BtnUpgrade

# Tombol & Label Upgrade Uppercut
@onready var uppercut_level_label: Label = $Panel/VBox/HBoxTracks/CardUppercut/VBox/LevelLabel
@onready var uppercut_stat_label: Label = $Panel/VBox/HBoxTracks/CardUppercut/VBox/StatLabel
@onready var uppercut_cost_label: Label = $Panel/VBox/HBoxTracks/CardUppercut/VBox/CostLabel
@onready var btn_upgrade_uppercut: Button = $Panel/VBox/HBoxTracks/CardUppercut/VBox/BtnUpgrade

# Tombol & Label Upgrade Stamina
@onready var stamina_level_label: Label = $Panel/VBox/HBoxTracks/CardStamina/VBox/LevelLabel
@onready var stamina_stat_label: Label = $Panel/VBox/HBoxTracks/CardStamina/VBox/StatLabel
@onready var stamina_cost_label: Label = $Panel/VBox/HBoxTracks/CardStamina/VBox/CostLabel
@onready var btn_upgrade_stamina: Button = $Panel/VBox/HBoxTracks/CardStamina/VBox/BtnUpgrade

# Tombol Tutup
@onready var btn_tutup: Button = $Panel/VBox/BtnTutup

func _ready() -> void:
	add_to_group("gym_popup")
	const Gaya = preload("res://skrip/antarmuka/pusat.gd")
	var ikon_latih := [Gaya.SARUNG,Gaya.SARUNG,Gaya.SARUNG,Gaya.KAUS]
	var warna := [Color("50dcb9"),Color("ffb447"),Color("ff6359"),Color("629eff")]
	for i in 4:
		var baris := $Panel/VBox/HBoxTracks.get_child(i).get_node("VBox")
		var gambar := TextureRect.new()
		gambar.texture = ikon_latih[i]
		gambar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gambar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		gambar.custom_minimum_size = Vector2(90,88)
		gambar.modulate = warna[i]
		gambar.flip_h = i == 1
		baris.add_child(gambar)
		baris.move_child(gambar,0)
	visible = false
	
	btn_upgrade_jab.pressed.connect(func(): _latih_kemampuan("jab"))
	btn_upgrade_hook.pressed.connect(func(): _latih_kemampuan("hook"))
	btn_upgrade_uppercut.pressed.connect(func(): _latih_kemampuan("uppercut"))
	btn_upgrade_stamina.pressed.connect(func(): _latih_kemampuan("stamina"))
	
	btn_tutup.pressed.connect(tutup_popup)
	
	GameManager.score_changed.connect(func(_s): perbarui_ui())
	GameManager.stats_updated.connect(perbarui_ui)

func buka_popup() -> void:
	visible = true
	perbarui_ui()
	if feedback_label:
		feedback_label.text = "Kumpulkan poin dari duel dan pemilahan untuk meningkatkan teknikmu."
		feedback_label.modulate = Color(1, 0.85, 0.3, 1)

func tutup_popup() -> void:
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			tutup_popup()
			get_viewport().set_input_as_handled()

func perbarui_ui() -> void:
	if not visible:
		return
		
	if score_label:
		score_label.text = "Saldo latihan    /    %d poin" % GameManager.score
		
	# Update Card Jab
	var jab_lvl = GameManager.jab_level
	var jab_cost = GameManager.get_upgrade_cost("jab")
	jab_level_label.text = "Level %d" % jab_lvl
	jab_stat_label.text = "Dmg: %d | Jeda: %.2fs" % [GameManager.get_jab_damage(), GameManager.get_jab_cooldown()]
	jab_cost_label.text = "Biaya: %d Poin" % jab_cost
	btn_upgrade_jab.disabled = (GameManager.score < jab_cost)
	
	# Update Card Hook
	var hook_lvl = GameManager.hook_level
	var hook_cost = GameManager.get_upgrade_cost("hook")
	hook_level_label.text = "Level %d" % hook_lvl
	hook_stat_label.text = "Dmg: %d | Putaran Kuat" % GameManager.get_hook_damage()
	hook_cost_label.text = "Biaya: %d Poin" % hook_cost
	btn_upgrade_hook.disabled = (GameManager.score < hook_cost)
	
	# Update Card Uppercut
	var upper_lvl = GameManager.uppercut_level
	var upper_cost = GameManager.get_upgrade_cost("uppercut")
	uppercut_level_label.text = "Level %d" % upper_lvl
	uppercut_stat_label.text = "Dmg: %d | Knockdown" % GameManager.get_uppercut_damage()
	uppercut_cost_label.text = "Biaya: %d Poin" % upper_cost
	btn_upgrade_uppercut.disabled = (GameManager.score < upper_cost)
	
	# Update Card Stamina
	var stam_lvl = GameManager.stamina_level
	var stam_cost = GameManager.get_upgrade_cost("stamina")
	stamina_level_label.text = "Level %d" % stam_lvl
	stamina_stat_label.text = "Maks HP: %d" % GameManager.max_hp
	stamina_cost_label.text = "Biaya: %d Poin" % stam_cost
	btn_upgrade_stamina.disabled = (GameManager.score < stam_cost)

func _latih_kemampuan(tipe: String) -> void:
	var success = GameManager.upgrade_stat(tipe)
	if success:
		var nama_tipe = tipe.capitalize()
		feedback_label.text = "Sukses! %s berhasil ditingkatkan ke Level %d!" % [nama_tipe, GameManager.get_stat_level(tipe)]
		feedback_label.modulate = Color(0.2, 0.95, 0.4, 1)
		perbarui_ui()
	else:
		feedback_label.text = "Poin tidak mencukupi! Kumpulkan & pilah lebih banyak sampah di kota."
		feedback_label.modulate = Color(0.95, 0.3, 0.3, 1)
