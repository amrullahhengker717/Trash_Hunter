extends Control

const TARGET_SCENE := "res://adegan/kota/distrik_tahap_awal.tscn"
# Waktu takarir mengikuti trek suara di intro_cerita.ogv.
const TAKARIR := [
	[0.28, "Anak-anak, kulit pisang ini kita taruh di tong organik, ya."],
	[4.28, "Kalau botol plastik kosong? Masuk tong anorganik, biar bisa didaur ulang."],
	[9.71, "Sampah yang dipilah bikin sekolah kita lebih bersih."],
	[13.13, "Yuk, mulai dari kelas kita. Kita jaga bumi bareng!"],
	[16.70, ""],
]

@onready var film: VideoStreamPlayer = $Bingkai/Film
@onready var ucapan: Label = $Takarir/Ucapan
var takarir_berikut := 0
var selesai := false

func _ready() -> void:
	$Takarir.hide()
	$TopBar/BtnLewati.pressed.connect(selesaikan_intro)
	film.finished.connect(selesaikan_intro)
	film.play()

func _process(_delta: float) -> void:
	while takarir_berikut < TAKARIR.size() and film.stream_position >= TAKARIR[takarir_berikut][0]:
		ucapan.text = TAKARIR[takarir_berikut][1]
		$Takarir.visible = not ucapan.text.is_empty()
		takarir_berikut += 1

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		selesaikan_intro()

func selesaikan_intro() -> void:
	if selesai:
		return
	selesai = true
	film.stop()
	GameManager.reset_game()
	get_tree().change_scene_to_file(TARGET_SCENE)
