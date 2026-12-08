extends Control

@onready var btn_mulai: Button = $VBoxContainer/BtnMulai
@onready var btn_intro: Button = $VBoxContainer.get_node_or_null("BtnIntro")
@onready var btn_bantuan: Button = $VBoxContainer/BtnBantuan
@onready var btn_keluar: Button = $VBoxContainer/BtnKeluar
@onready var popup_bantuan: PanelContainer = $PopupBantuan
@onready var btn_tutup_bantuan: Button = $PopupBantuan/VBox/BtnTutupBantuan

func _ready() -> void:
	if popup_bantuan:
		popup_bantuan.visible = false
	btn_mulai.pressed.connect(on_mulai)
	if btn_intro:
		btn_intro.pressed.connect(on_intro)
	btn_bantuan.pressed.connect(on_bantuan)
	btn_keluar.pressed.connect(on_keluar)
	if btn_tutup_bantuan:
		btn_tutup_bantuan.pressed.connect(func(): popup_bantuan.visible = false)

func on_mulai() -> void:
	GameManager.reset_game()
	get_tree().change_scene_to_file("res://adegan/antarmuka/intro_video.tscn")

func on_intro() -> void:
	get_tree().change_scene_to_file("res://adegan/antarmuka/intro_video.tscn")

func on_bantuan() -> void:
	if popup_bantuan:
		popup_bantuan.visible = true

func on_keluar() -> void:
	get_tree().quit()
