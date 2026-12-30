class_name KendaliSentuh
extends Control

signal pukul(jenis: String)
signal elak(sisi: String)
signal bertahan(aktif: bool)

const FONT := preload("res://aset/font/barlow_condensed/BarlowCondensed-BlackItalic.ttf")
const GELAP := Color("0d1c31db")
const MINT := Color("65efce")
const EMAS := Color("ffda65")
const JARI_KOSONG := -2
const MOUSE := -1
const RADIUS := 72.0
const GESER := 40.0
const PUKULAN := ["jab", "hook", "uppercut"]

var ring := false
var tombol: Array[Button] = []
var arah := Vector2.ZERO
var jari_stik := JARI_KOSONG
var jari_tinju := JARI_KOSONG
var awal := Vector2.ZERO
var sudah_pukul := false
var elak_terakhir := 0
var blok := false

static func aktif() -> bool:
	return OS.get_name() == "Android" or DisplayServer.is_touchscreen_available() or OS.get_cmdline_user_args().has("--sentuh")

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	visibility_changed.connect(reset)
	get_window().focus_exited.connect(reset)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_PAUSED:
		reset()

func reset() -> void:
	jari_stik = JARI_KOSONG
	jari_tinju = JARI_KOSONG
	_gerak(Vector2.ZERO)

func pusat() -> Vector2:
	return Vector2(156, size.y - 153)

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	var dipakai := false
	if event is InputEventScreenTouch:
		dipakai = _sentuh(event.index, event.position, event.pressed, event.canceled)
	elif event is InputEventScreenDrag:
		dipakai = _geser(event.index, event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dipakai = _sentuh(MOUSE, event.position, event.pressed, event.canceled)
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		dipakai = _geser(MOUSE, event.position)
	if dipakai:
		get_viewport().set_input_as_handled()

func _lokal(pos: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * pos

func _sentuh(id: int, pos: Vector2, tekan: bool, batal: bool) -> bool:
	var titik := _lokal(pos)
	if not tekan or batal:
		if id == jari_stik:
			jari_stik = JARI_KOSONG
			_gerak(Vector2.ZERO)
			return true
		if id == jari_tinju:
			jari_tinju = JARI_KOSONG
			if not batal and not sudah_pukul:
				# Sebagian perangkat hanya mengirim titik awal dan akhir.
				_tinju(titik - awal, true)
			return true
		return false

	# Tombol aksi tetap bisa ditekan jari kedua saat analog ditahan.
	for b in tombol:
		if b.is_visible_in_tree() and b.get_global_rect().has_point(b.get_canvas_transform().affine_inverse() * pos):
			if id == MOUSE:
				return false
			if not b.disabled:
				b.pressed.emit()
			return true
	if jari_stik == JARI_KOSONG and titik.distance_to(pusat()) <= 116:
		jari_stik = id
		_gerak(titik - pusat())
		return true
	if ring and jari_tinju == JARI_KOSONG and titik.x >= size.x * 0.5 and titik.y > 100:
		jari_tinju = id
		awal = titik
		sudah_pukul = false
		return true
	return false

func _geser(id: int, pos: Vector2) -> bool:
	if id == jari_stik:
		_gerak(_lokal(pos) - pusat())
		return true
	if id == jari_tinju:
		if not sudah_pukul:
			_tinju(_lokal(pos) - awal, false)
		return true
	return false

func ikon(i: int) -> Vector2:
	return Vector2(size.x - 308 + 106 * i, size.y - 92)

func _tinju(delta: Vector2, selesai: bool) -> void:
	if delta.length() < GESER:
		if selesai:
			# Ikon petunjuk juga bisa diketuk langsung.
			for i in PUKULAN.size():
				if Rect2(ikon(i) - Vector2(50, 42), Vector2(100, 104)).has_point(awal):
					pukul.emit(PUKULAN[i])
					return
			pukul.emit("jab")
		return
	sudah_pukul = true
	if absf(delta.x) >= absf(delta.y):
		pukul.emit("hook")
	elif delta.y < 0:
		pukul.emit("uppercut")

func _gerak(offset: Vector2) -> void:
	var jarak := clampf((offset.length() - 10.0) / (RADIUS - 10.0), 0, 1)
	arah = offset.normalized() * jarak
	queue_redraw()
	if not ring:
		return
	# Dua ambang berbeda mencegah elakan berulang akibat getaran jempol.
	var turun := arah.y > (0.32 if blok else 0.58) and arah.y > absf(arah.x)
	if turun != blok:
		blok = turun
		bertahan.emit(blok)
	if blok or absf(arah.x) < 0.32:
		elak_terakhir = 0
	elif absf(arah.x) > 0.58 and int(signf(arah.x)) != elak_terakhir:
		elak_terakhir = int(signf(arah.x))
		elak.emit("kiri" if arah.x < 0 else "kanan")

func _panah(titik: Vector2, arah_panah: Vector2, warna: Color) -> void:
	var ujung := titik + arah_panah * 6
	var tepi := arah_panah.orthogonal() * 8
	draw_polyline(PackedVector2Array([titik + tepi - arah_panah * 3, ujung, titik - tepi - arah_panah * 3]), warna, 4, true)

func _teks(titik: Vector2, isi: String, warna: Color) -> void:
	draw_string_outline(FONT, titik, isi, HORIZONTAL_ALIGNMENT_CENTER, 120, 21, 5, GELAP)
	draw_string(FONT, titik, isi, HORIZONTAL_ALIGNMENT_CENTER, 120, 21, warna)

func _draw() -> void:
	var p := pusat()
	draw_circle(p, 94, Color("0b1726a8"), true, -1, true)
	draw_arc(p, 93, 0, TAU, 96, Color("d0fff882"), 2, true)
	for v in [Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN, Vector2.UP]:
		if not ring or v != Vector2.UP:
			_panah(p + v * 73, v, MINT if v.dot(arah) > .45 else Color.WHITE)
	var stik := p + arah * RADIUS
	draw_circle(stik + Vector2(0, 4), 39, GELAP, true, -1, true)
	draw_circle(stik, 37, MINT if jari_stik != JARI_KOSONG else Color("eefaffec"), true, -1, true)
	draw_circle(stik, 28, Color("14354b66"), false, 2, true)
	if not ring:
		return
	_teks(p + Vector2(-60, -101), "ELAK", Color.WHITE)
	_teks(p + Vector2(-60, 122), "BLOK / ISI", MINT)
	for i in 3:
		var pusat_ikon := ikon(i)
		draw_circle(pusat_ikon, 30, GELAP, true, -1, true)
		if i == 0:
			draw_circle(pusat_ikon, 13, EMAS, false, 3, true)
			draw_circle(pusat_ikon, 6, EMAS, true, -1, true)
		elif i == 1:
			draw_line(pusat_ikon + Vector2.LEFT * 15, pusat_ikon + Vector2.RIGHT * 15, EMAS, 3)
			for v in [Vector2.LEFT, Vector2.RIGHT]:
				_panah(pusat_ikon + v * 11, v, EMAS)
		else:
			draw_line(pusat_ikon + Vector2.DOWN * 14, pusat_ikon + Vector2.UP * 14, EMAS, 3)
			_panah(pusat_ikon + Vector2.UP * 9, Vector2.UP, EMAS)
		_teks(pusat_ikon + Vector2(-60, 54), PUKULAN[i].to_upper(), Color.WHITE)
