extends Control

# Intro Video & Storyboard Player — Trash Hunter Superhero
# Memutar video intro jika file video tersedia, atau menampilkan storyboard 4 panel beranimasi

@onready var video_player: VideoStreamPlayer = $VideoStreamPlayer
@onready var storyboard_container: Control = $StoryboardContainer
@onready var panel_texture: TextureRect = $StoryboardContainer/PanelTexture
@onready var label_subtitle: Label = $StoryboardContainer/SubtitlePanel/Margin/LabelSubtitle
@onready var label_page: Label = $StoryboardContainer/TopBar/LabelPage
@onready var btn_lewati: Button = $TopBar/BtnLewati
@onready var btn_next: Button = $StoryboardContainer/NavContainer/BtnNext
@onready var btn_prev: Button = $StoryboardContainer/NavContainer/BtnPrev
@onready var fader: ColorRect = $Fader

const VIDEO_PATH: String = "res://aset/video/intro_cerita.ogv"
const TARGET_SCENE: String = "res://adegan/kota/distrik_tahap_awal.tscn"

const STORYBOARD_PANELS: Array[Dictionary] = [
	{
		"texture": "res://aset/gambar/storyboard/storyboard_1_kelas.svg",
		"title": "BABAK 1: KELAS INSPIRASI LINGKUNGAN",
		"text": "Di sebuah sekolah kota Jepang, Pak Guru mengajarkan betapa pentingnya memilah sampah ke dalam 3 kategori: Organik, Anorganik, dan Residu B3 agar lingkungan tetap asri."
	},
	{
		"texture": "res://aset/gambar/storyboard/storyboard_2_invasi.svg",
		"title": "BABAK 2: ANCAMAN MONSTER SAMPAH",
		"text": "Namun tiba-tiba, timbunan sampah yang terabaikan bermutasi menjadi monster raksasa! Para monster sampah mulai menginvasi jalanan kota dan meneror warga!"
	},
	{
		"texture": "res://aset/gambar/storyboard/storyboard_3_transformasi.svg",
		"title": "BABAK 3: KELAHIRAN SUPERHERO TRASH HUNTER",
		"text": "Melihat kota dalam bahaya, seorang murid bertekad bangkit! Dengan sarung tinju merah perkasa dan semangat pantang menyerah, ia menjadi superhero pelindung kota!"
	},
	{
		"texture": "res://aset/gambar/storyboard/storyboard_4_patroli.svg",
		"title": "BABAK 4: MISI PATROLI DIMULAI",
		"text": "Kini saatnya beraksi! Jelajahi distrik kota secara bebas, hadapi monster dalam duel tinju heroik, kumpulkan sampah yang dijatuhkan, dan pilah demi kedamaian kota!"
	}
]

var current_panel_index: int = 0
var is_transitioning: bool = false
var auto_play_timer: float = 0.0
const AUTO_PLAY_DELAY: float = 7.0

func _ready() -> void:
	if fader:
		fader.color.a = 1.0
		fader.visible = true
		
	btn_lewati.pressed.connect(selesaikan_intro)
	btn_next.pressed.connect(lanjut_panel)
	btn_prev.pressed.connect(kembali_panel)
	
	# Periksa apakah file video intro tersedia
	if FileAccess.file_exists(VIDEO_PATH) and video_player:
		putar_video()
	else:
		mulai_storyboard()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			selesaikan_intro()
		elif event.keycode == KEY_SPACE or event.keycode == KEY_RIGHT or event.keycode == KEY_ENTER:
			lanjut_panel()
		elif event.keycode == KEY_LEFT:
			kembali_panel()

func _process(delta: float) -> void:
	if storyboard_container and storyboard_container.visible and not is_transitioning:
		auto_play_timer += delta
		if auto_play_timer >= AUTO_PLAY_DELAY:
			auto_play_timer = 0.0
			lanjut_panel()

func putar_video() -> void:
	if not video_player:
		mulai_storyboard()
		return
	storyboard_container.visible = false
	video_player.visible = true
	var stream = load(VIDEO_PATH)
	if stream:
		video_player.stream = stream
		video_player.finished.connect(selesaikan_intro)
		video_player.play()
		_fade_in()
	else:
		mulai_storyboard()

func mulai_storyboard() -> void:
	if video_player:
		video_player.visible = false
	if storyboard_container:
		storyboard_container.visible = true
		
	current_panel_index = 0
	tampilkan_panel(current_panel_index, false)
	_fade_in()

func tampilkan_panel(index: int, with_transition: bool = true) -> void:
	if index < 0 or index >= STORYBOARD_PANELS.size():
		return
		
	auto_play_timer = 0.0
	var data = STORYBOARD_PANELS[index]
	
	if with_transition:
		is_transitioning = true
		var t = create_tween()
		t.tween_property(panel_texture, "modulate:a", 0.0, 0.2)
		t.tween_callback(func():
			_set_panel_content(data, index)
		)
		t.tween_property(panel_texture, "modulate:a", 1.0, 0.25)
		t.tween_callback(func():
			is_transitioning = false
		)
	else:
		_set_panel_content(data, index)

func _set_panel_content(data: Dictionary, index: int) -> void:
	if panel_texture and ResourceLoader.exists(data["texture"]):
		panel_texture.texture = load(data["texture"])
		
	if label_subtitle:
		label_subtitle.text = data["text"]
		
	if label_page:
		label_page.text = "%s  (%d / %d)" % [data["title"], index + 1, STORYBOARD_PANELS.size()]
		
	btn_prev.visible = (index > 0)
	if index == STORYBOARD_PANELS.size() - 1:
		btn_next.text = "🎮 MULAI PATROLI KOTA ▶"
	else:
		btn_next.text = "LANJUT ▶"

func lanjut_panel() -> void:
	if is_transitioning:
		return
	if current_panel_index < STORYBOARD_PANELS.size() - 1:
		current_panel_index += 1
		tampilkan_panel(current_panel_index, true)
	else:
		selesaikan_intro()

func kembali_panel() -> void:
	if is_transitioning:
		return
	if current_panel_index > 0:
		current_panel_index -= 1
		tampilkan_panel(current_panel_index, true)

func _fade_in() -> void:
	if fader:
		fader.visible = true
		fader.color.a = 1.0
		var t = create_tween()
		t.tween_property(fader, "color:a", 0.0, 0.4)
		t.tween_callback(func(): fader.visible = false)

func selesaikan_intro() -> void:
	if is_transitioning:
		return
	is_transitioning = true
	
	if video_player and video_player.is_playing():
		video_player.stop()
		
	if fader:
		fader.visible = true
		var t = create_tween()
		t.tween_property(fader, "color:a", 1.0, 0.35)
		t.tween_callback(func():
			GameManager.reset_game()
			get_tree().change_scene_to_file(TARGET_SCENE)
		)
	else:
		GameManager.reset_game()
		get_tree().change_scene_to_file(TARGET_SCENE)
