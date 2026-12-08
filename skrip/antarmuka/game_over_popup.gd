extends CanvasLayer

class_name GameOverPopup

@onready var title_label: Label = $Panel/VBox/TitleLabel
@onready var desc_label: Label = $Panel/VBox/DescLabel
@onready var score_detail: Label = $Panel/VBox/ScoreDetail
@onready var btn_replay: Button = $Panel/VBox/HBoxBtn/BtnReplay
@onready var btn_menu: Button = $Panel/VBox/HBoxBtn/BtnMenu

func _ready() -> void:
	visible = false
	GameManager.game_won.connect(show_victory)
	GameManager.game_over.connect(show_defeat)
	
	btn_replay.pressed.connect(on_replay)
	btn_menu.pressed.connect(on_menu)

var is_victory_state: bool = false

func show_victory() -> void:
	visible = true
	is_victory_state = true
	title_label.text = "🏆 TARGET TERCAPAI! KOTA LEBIH BERSIH!"
	title_label.modulate = Color(0.2, 0.95, 0.4, 1.0)
	desc_label.text = "Hebat! Monster sampah berhasil dikalahkan dan sampah dipilah!\nSebagai superhero, kamu dapat terus berpatroli, berlatih di gym, dan menjaga kebersihan kota!"
	score_detail.text = "⭐ Total Skor: %d\n👾 Monster Dikalahkan: %d\n♻️ Sampah Terpilah: %d" % [
		GameManager.score,
		GameManager.monsters_defeated,
		GameManager.total_trash_sorted
	]
	btn_replay.text = "🛡️ LANJUT PATROLI"

func show_defeat() -> void:
	visible = true
	is_victory_state = false
	title_label.text = "💀 KAMU TUMBANG!"
	title_label.modulate = Color(0.95, 0.3, 0.3, 1.0)
	desc_label.text = "HP karaktermu habis! Beristirahat sejenak dan bangkit kembali untuk melindungi kota!"
	score_detail.text = "Skor Terkumpul: %d" % GameManager.score
	btn_replay.text = "⚡ BANGKIT KEMBALI"

func on_replay() -> void:
	if is_victory_state:
		# Lanjut patroli open-world tanpa reload scene
		visible = false
	else:
		# Bangkit kembali dengan HP penuh di kota
		GameManager.revive_player()
		visible = false

func on_menu() -> void:
	GameManager.reset_game()
	get_tree().change_scene_to_file("res://adegan/antarmuka/menu_utama.tscn")

