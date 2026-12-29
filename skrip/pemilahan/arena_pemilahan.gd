extends CanvasLayer

class_name ArenaPemilahan

@onready var panel_container: PanelContainer = $PanelContainer
@onready var container_kartu: HBoxContainer = $PanelContainer/VBox/DaftarSampah/Scroll/HBoxKartu
@onready var feedback_label: Label = $PanelContainer/VBox/FeedbackLabel
@onready var kosong_label: Label = $PanelContainer/VBox/DaftarSampah/KosongLabel
@onready var btn_tutup: Button = $PanelContainer/VBox/TombolBawah/BtnTutup

@onready var btn_tong_organik: Button = $PanelContainer/VBox/AreaTong/VBoxOrganik/BtnTongOrganik
@onready var btn_tong_anorganik: Button = $PanelContainer/VBox/AreaTong/VBoxAnorganik/BtnTongAnorganik
@onready var btn_tong_residu: Button = $PanelContainer/VBox/AreaTong/VBoxResidu/BtnTongResidu

var selected_index: int = -1

func _ready() -> void:
	visible = false
	btn_tutup.pressed.connect(tutup_arena)
	
	btn_tong_organik.pressed.connect(func(): on_tong_dipilih("organik"))
	btn_tong_anorganik.pressed.connect(func(): on_tong_dipilih("anorganik"))
	btn_tong_residu.pressed.connect(func(): on_tong_dipilih("residu"))
	
	GameManager.trash_sorted.connect(_on_trash_sorted)
	GameManager.game_won.connect(tutup_arena)
	GameManager.game_over.connect(tutup_arena)

func buka_arena() -> void:
	visible = true
	selected_index = -1
	feedback_label.text = "Pilih satu sampah dari tas di bawah, lalu klik tong yang sesuai!"
	feedback_label.modulate = Color.WHITE
	perbarui_daftar_sampah()

func tutup_arena() -> void:
	visible = false
	selected_index = -1

func perbarui_daftar_sampah() -> void:
	for child in container_kartu.get_children():
		child.queue_free()
		
	var items = GameManager.trash_inventory
	if items.is_empty():
		kosong_label.visible = true
		container_kartu.get_parent().visible = false
		feedback_label.text = "Semua sampah di tas sudah dipilah! Keren!"
		feedback_label.modulate = Color.GREEN
		return
	
	kosong_label.visible = false
	container_kartu.get_parent().visible = true
	
	for i in range(items.size()):
		var item = items[i]
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(110, 110)
		btn.text = item.get("name", "Sampah")
		btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD
		
		var tex_path = item.get("texture", "")
		if ResourceLoader.exists(tex_path):
			btn.icon = load(tex_path)
			btn.expand_icon = true
			
		var idx = i
		btn.pressed.connect(func(): pilih_sampah(idx, btn))
		container_kartu.add_child(btn)

func pilih_sampah(index: int, btn: Button) -> void:
	selected_index = index
	# Highlight tombol yang dipilih
	for b in container_kartu.get_children():
		if b is Button:
			b.modulate = Color.WHITE
	btn.modulate = Color(1.3, 1.3, 0.7, 1.0)
	
	var item = GameManager.trash_inventory[index]
	feedback_label.text = "Kamu memilih: %s. Masukkan ke tong mana?" % item.get("name", "")
	feedback_label.modulate = Color.YELLOW

func on_tong_dipilih(kategori: String) -> void:
	if selected_index < 0 or selected_index >= GameManager.trash_inventory.size():
		feedback_label.text = "Pilih dulu sampah yang mau dipilah di bawah!"
		feedback_label.modulate = Color(1.0, 0.5, 0.2, 1.0)
		return
		
	var benar := GameManager.sort_trash(selected_index, kategori)
	selected_index = -1
	perbarui_daftar_sampah()
	if benar:
		feedback_label.text = "Tepat! +30 XP   •   Buka Bank Sampah untuk menukar hasil pilahan."

func _on_trash_sorted(success: bool, message: String, _score_delta: int) -> void:
	feedback_label.text = message
	if success:
		feedback_label.modulate = Color(0.2, 0.9, 0.3, 1.0)
	else:
		feedback_label.modulate = Color(1.0, 0.3, 0.3, 1.0)
