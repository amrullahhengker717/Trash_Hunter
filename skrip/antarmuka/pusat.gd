extends CanvasLayer

const JUDUL := ["Profil", "Prestasi", "Bank Sampah", "Toko", "Gym"]
const EMAS := Color("ffcc54")
const HIJAU := Color("62e6be")
const GELAP := Color("101f35")
var isi: VBoxContainer
var tab := 0
var g := GameManager
var daftar: ScrollContainer
var catatan: Label

func kotak(warna: Color, tepi := 14) -> StyleBoxFlat:
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = warna
	gaya.set_corner_radius_all(tepi)
	gaya.content_margin_left = 18
	gaya.content_margin_right = 18
	gaya.content_margin_top = 9
	gaya.content_margin_bottom = 9
	return gaya

func tombol(wadah: Control, teks: String, aksi: Callable, fokus := false) -> Button:
	var b := Button.new()
	b.text = teks
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(134, 52)
	b.add_theme_font_size_override("font_size", 18)
	for state in ["normal","hover","pressed","disabled"]:
		var warna := EMAS if fokus else Color("274567")
		b.add_theme_stylebox_override(state, kotak(warna.lightened(0.12) if state == "hover" else warna))
		b.add_theme_color_override("font_color" if state == "normal" else "font_"+state+"_color", GELAP if fokus else Color.WHITE)
	b.pressed.connect(aksi)
	wadah.add_child(b)
	return b

func teks(wadah: Control, label: String, ukuran := 18, warna := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = label
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wadah.add_child(l)
	return l

func baris(judul: String, detail: String, warna := HIJAU) -> HBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", kotak(Color("1a304b")))
	isi.add_child(panel)
	var row := HBoxContainer.new()
	panel.add_child(row)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	teks(info, judul, 20, warna)
	teks(info, detail, 16)
	return row

func _ready() -> void:
	layer = 24
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

func tutup() -> void:
	hide()
	get_tree().paused = false

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		tutup()

func buka(idx := 0) -> void:
	if idx == 4:
		tutup()
		get_parent().get_parent().get_node("GymUpgradePopup").buka_popup()
		return
	tab = idx
	get_tree().paused = true
	show()
	for node in get_children():
		node.queue_free()
	var latar := ColorRect.new()
	latar.color = Color("071326e6")
	add_child(latar)
	latar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pusat := CenterContainer.new()
	latar.add_child(pusat)
	pusat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", kotak(GELAP,24))
	pusat.add_child(panel)
	var badan := VBoxContainer.new()
	badan.custom_minimum_size = Vector2(925, 550)
	badan.add_theme_constant_override("separation",12)
	panel.add_child(badan)
	var header := HBoxContainer.new()
	badan.add_child(header)
	teks(header,"%s    /    Lv. %d" % [g.profil,g.level()],26)
	teks(header,"%d poin    •    %d koin" % [g.score,g.koin],20,EMAS)
	tombol(header,"Kembali",tutup)
	var nav := HBoxContainer.new()
	badan.add_child(nav)
	for i in JUDUL.size():
		tombol(nav,JUDUL[i],buka.bind(i),tab == i).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	daftar = ScrollContainer.new()
	daftar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	daftar.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	badan.add_child(daftar)
	isi = VBoxContainer.new()
	isi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	isi.add_theme_constant_override("separation",8)
	daftar.add_child(isi)
	match tab:
		0: profil()
		1:
			var manajer = get_tree().get_first_node_in_group("achievement_manager")
			for id in manajer.ACHIEVEMENTS:
				var a = manajer.ACHIEVEMENTS[id]
				var punya: bool = g.prestasi.has(id)
				var row := baris(a.title, a.desc, HIJAU if punya else Color.WHITE)
				teks(row,"Diraih" if punya else "+%d poin" % a.bonus,18,EMAS).size_flags_horizontal = 0
		2:
			baris("Tabungan lingkungan", "Pilah sampah dengan benar. Setiap hasil pilahan bernilai 20 koin.")
			var row := baris("%d siap disetor" % g.siap_setor,"Sudah disetor sepanjang permainan • %d" % g.setoran)
			if g.siap_setor > 0:
				tombol(row,"Setor  +%d koin" % (20*g.siap_setor),func():
					g.setor()
					buka(2)
				,true)
			tombol(isi,"Buka tas dan pilah sampah",func():
				tutup()
				get_parent().buka_arena_pemilahan()
			)
			baris("Ke mana sampahmu pergi?", "Sisa buah bisa dikomposkan. Kaleng bersih bisa didaur ulang. Tisu kotor termasuk residu.")
		3:
			for id in g.TOKO:
				var item = g.TOKO[id]
				var punya: bool = id in g.koleksi
				var row := baris(("Sarung tinju • " if item[0]=="sarung" else "Baju • ")+id,
					"Koleksi pribadi" if punya else "Level %d   /   %d koin" % [item[1],item[2]],Color(item[3]))
				if id == g.get(item[0]):
					teks(row,"Dipakai",18,HIJAU).size_flags_horizontal = 0
				elif punya or (g.level() >= item[1] and g.koin >= item[2]):
					tombol(row,"Pakai" if punya else "Beli & pakai",belanja.bind(id),true)
				else:
					teks(row,"Perlu level %d" % item[1] if g.level()<item[1] else "Kurang %d koin" % (item[2]-g.koin),16,EMAS).size_flags_horizontal = 0

func belanja(id: String) -> void:
	var y := daftar.scroll_vertical
	g.pakai(id)
	buka(3)
	daftar.set_deferred("scroll_vertical",y)

func profil() -> void:
	var row := baris("Patroli distrik    /    %d dari 100 XP" % (g.xp()%100),
		"%d KO   •   %d pilahan benar   •   Rekor %d beruntun" % [g.total_lifetime_monsters,g.total_lifetime_perfect_sorts,g.rekor])
	tombol(row,"Menu utama",func():
		tutup()
		get_tree().change_scene_to_file("res://adegan/antarmuka/menu_utama.tscn")
	)
	var xp := ProgressBar.new()
	xp.value = g.xp()%100
	xp.show_percentage = false
	xp.custom_minimum_size.y = 10
	xp.add_theme_stylebox_override("fill",kotak(HIJAU,6))
	isi.add_child(xp)
	baris("Misi    /    %d dari 3 KO    •    %d dari 3 pilahan" % [mini(3,g.monsters_defeated),mini(3,g.total_trash_sorted)],
		"Kalahkan monster (+20 XP), ambil sampahnya lalu pilah dengan benar (+30 XP). Kosongkan tas.")
	var tambah := HBoxContainer.new()
	isi.add_child(tambah)
	var nama := LineEdit.new()
	nama.placeholder_text = "Nama profil lokal baru"
	nama.max_length = 16
	nama.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tambah.add_child(nama)
	tombol(tambah,"Tambah profil",func():
		var n := nama.text.strip_edges()
		if g.arsip.has_section("p_"+n) or n.is_empty() or not n.is_valid_filename() or "[" in n or "]" in n:
			catatan.text = "Pilih nama lain tanpa simbol khusus."
			return
		ganti(n)
	,true)
	catatan = teks(isi,"Berganti profil memulai patroli baru. Tas, poin, latihan dan koleksi tiap profil tersimpan.",16,EMAS)
	for key in g.arsip.get_sections():
		if key.begins_with("p_") and key != "p_"+g.profil:
			tombol(isi,"Main sebagai "+key.substr(2),ganti.bind(key.substr(2)))

func ganti(nama: String) -> void:
	g.pilih_profil(nama)
	tutup()
	get_tree().reload_current_scene()
