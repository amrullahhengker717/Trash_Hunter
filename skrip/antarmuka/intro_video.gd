extends Control

const TARGET_SCENE := "res://adegan/kota/distrik_tahap_awal.tscn"
# Waktu takarir mengikuti trek suara di intro_cerita.ogv.
const TAKARIR := [
	[0.28, "Nah, lihat kulit pisang ini. Masuknya ke tong organik, ya."],
	[6.12, "Kalau botol plastik kosong? Masuk ke tong anorganik, biar bisa didaur ulang."],
	[12.52, "Kalau kita pilah sampah, sekolah kita jadi bersih."],
	[16.58, "Yuk, kita jaga bumi bareng-bareng!"],
	[19.47, ""],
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
