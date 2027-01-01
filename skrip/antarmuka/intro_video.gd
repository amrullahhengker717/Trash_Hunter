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
	[41.67, GameManager.TOKOH, "Aku nggak bisa diam saja. Aku harus melawannya!"],
	[45.46, "", ""],
]

@onready var film: VideoStreamPlayer = $Bingkai/Film
@onready var pembicara: Label = $Takarir/Pembicara
@onready var ucapan: Label = $Takarir/Ucapan
var takarir_berikut := 0
var selesai := false
var babak := preload("res://skrip/antarmuka/babak.gd").new()

func _ready() -> void:
	$Takarir.hide()
	$TopBar/BtnLewati.pressed.connect(selesaikan_intro)
	film.finished.connect(selesaikan_intro)
	suasana()
	babak.film = film
	add_child(babak)
	move_child(babak,$Takarir.get_index())
	film.play()

func _process(_delta: float) -> void:
	var t := film.stream_position
	babak.waktu = t
	babak.queue_redraw()
	if t > 25.3 and film.bus == "Kelas":
		film.bus = "Master"
	if t < 26:
		var gelap := smoothstep(19.6,22.0,t)*(1.0-smoothstep(23.0,25.5,t))
		kilat.color = Color(0.04,0.09,0.24,gelap*0.23)
	else:
		var getar := smoothstep(32.84,33.0,t)*(1.0-smoothstep(33.0,33.73,t))
		film.pivot_offset = film.size/2
		film.scale = Vector2.ONE * (1.0+0.04*getar)
		film.rotation = sin(t*48.0)*0.014*getar
		kilat.color = Color(1.0,0.81,0.53,getar*getar*0.19)
	while takarir_berikut < TAKARIR.size() and film.stream_position >= TAKARIR[takarir_berikut][0]:
		pembicara.text = TAKARIR[takarir_berikut][1]
		ucapan.text = TAKARIR[takarir_berikut][2]
		var warna := Color("ffcd58")
		if pembicara.text=="Master Bottle": warna = Color("ff6956")
		if pembicara.text==GameManager.TOKOH: warna = Color("4be7dc")
		pembicara.add_theme_color_override("font_color",warna)
		$Takarir.visible = not ucapan.text.is_empty()
		if $Takarir.visible:
			$Takarir.modulate.a = .15
			create_tween().tween_property($Takarir,"modulate:a",1.,.12)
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

# Dialog dan musik berada di satu trek. Batasi pemrosesan pada bagian kelas.
var bus_kelas := -1
var kilat: ColorRect

func suasana() -> void:
	AudioServer.add_bus()
	bus_kelas = AudioServer.bus_count - 1
	AudioServer.set_bus_name(bus_kelas, "Kelas")
	var eq := AudioEffectEQ6.new()
	eq.set_band_gain_db(1,1.6)
	eq.set_band_gain_db(2,0.8)
	eq.set_band_gain_db(4,-1.8)
	eq.set_band_gain_db(5,-1.0)
	AudioServer.add_bus_effect(bus_kelas,eq)
	var ruang := AudioEffectReverb.new()
	ruang.room_size = 0.26
	ruang.damping = 0.78
	ruang.wet = 0.055
	ruang.dry = 0.98
	AudioServer.add_bus_effect(bus_kelas,ruang)
	film.bus = "Kelas"
	kilat = ColorRect.new()
	add_child(kilat)
	move_child(kilat,$Takarir.get_index())
	kilat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kilat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kilat.color = Color.TRANSPARENT

func _exit_tree() -> void:
	if bus_kelas > 0 and AudioServer.get_bus_index("Kelas") == bus_kelas:
		AudioServer.remove_bus(bus_kelas)
