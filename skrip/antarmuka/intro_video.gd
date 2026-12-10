extends Control

const TARGET_SCENE := "res://adegan/kota/distrik_tahap_awal.tscn"
# Waktu takarir mengikuti trek suara di intro_cerita.ogv.
const TAKARIR := [
	[2.15, "Bu Guru", "Selamat pagi, anak-anak. Hari ini Ibu bawa dua benda."],
	[6.44, "Bu Guru", "Ini kulit pisang. Kalau buahnya sudah habis, kulitnya masuk ke tong organik."],
	[11.55, "Bu Guru", "Untuk botol plastik kosong, kita pakai tong anorganik. Botolnya bisa didaur ulang."],
	[16.71, "Bu Guru", "Kita mulai dari kelas kita, ya. Lama-lama, lingkungan kita jadi lebih bersih."],
	[22.04, "Bu Guru", "Eh, kok tiba-tiba gelap? Coba lihat ke jendela."],
	[25.27, "", ""],
	[26.42, "Warga", "Eh, itu apa? Coba lihat ke atas!"],
	[29.08, "", ""],
	[37.00, "Master Bottle", "Aku Master Bottle. Aku akan menguasai Bumi ini!"],
	[40.14, "", ""],
	[41.67, "Tokoh utama", "Aku nggak bisa diam saja. Aku harus melawannya!"],
	[45.46, "", ""],
]

@onready var film: VideoStreamPlayer = $Bingkai/Film
@onready var pembicara: Label = $Takarir/Pembicara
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
		pembicara.text = TAKARIR[takarir_berikut][1]
		ucapan.text = TAKARIR[takarir_berikut][2]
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
