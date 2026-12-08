extends CanvasLayer

# Achievement Toast Notification UI
# Menampilkan banner pencapaian yang meluncur dari atas layar secara halus dan elegan

@onready var panel_toast: PanelContainer = $ToastContainer
@onready var label_title: Label = $ToastContainer/Margin/HBox/VBox/LabelTitle
@onready var label_desc: Label = $ToastContainer/Margin/HBox/VBox/LabelDesc

var toast_queue: Array[Dictionary] = []
var is_showing: bool = false

func _ready() -> void:
	if panel_toast:
		panel_toast.position.y = -110.0
		panel_toast.visible = false

func tampilkan_toast(title: String, desc: String, bonus: int) -> void:
	var item = {
		"title": title,
		"desc": desc,
		"bonus": bonus
	}
	toast_queue.append(item)
	if not is_showing:
		_proses_antrian_toast()

func _proses_antrian_toast() -> void:
	if toast_queue.is_empty():
		is_showing = false
		return
		
	is_showing = true
	var data = toast_queue.pop_front()
	
	if label_title:
		label_title.text = "🏆 PENCAPAIAN TERBUKA: %s" % data["title"]
	if label_desc:
		label_desc.text = "%s  (+%d Poin Superhero)" % [data["desc"], data["bonus"]]
		
	if not panel_toast:
		is_showing = false
		return
		
	panel_toast.visible = true
	panel_toast.position.y = -110.0
	panel_toast.scale = Vector2(0.9, 0.9)
	
	var tween = create_tween()
	# Slide turun dengan efek pegas
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel_toast, "position:y", 20.0, 0.4)
	tween.parallel().tween_property(panel_toast, "scale", Vector2(1.0, 1.0), 0.4)
	
	# Diam selama 2.8 detik untuk dibaca pemain
	tween.tween_interval(2.8)
	
	# Slide naik kembali ke atas
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(panel_toast, "position:y", -110.0, 0.35)
	tween.tween_callback(func():
		panel_toast.visible = false
		_proses_antrian_toast()
	)
