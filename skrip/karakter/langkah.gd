extends Node2D

# Langkah dikunci pada jarak tempuh, sehingga berhenti saat menabrak tembok.
var fase := 0.0
var botol := false
var arah := Vector2.ZERO
var tubuh: Texture2D
var sprite: AnimatedSprite2D
var lalu := Vector2.ZERO
var kepala: Sprite2D

func pasang(target: AnimatedSprite2D, musuh := false) -> void:
	sprite = target
	botol = musuh
	material = target.material
	lalu = global_position

func _process(_delta: float) -> void:
	var gerak := global_position - lalu
	lalu = global_position
	visible = gerak.length() > 0.01 and sprite.animation.begins_with("jalan_")
	sprite.visible = not visible
	if not visible:
		return
	arah = gerak.normalized()
	fase = fmod(fase + gerak.length() / (84.0 if botol else 88.0),1.0)
	var samping := absf(arah.x) >= absf(arah.y)
	var pose := "jalan_kanan" if samping else ("diam_depan" if arah.y > 0 else "diam_belakang")
	var atlas: AtlasTexture = sprite.sprite_frames.get_frame_texture(pose,0)
	tubuh = atlas.atlas
	scale = Vector2(-1 if samping and arah.x < 0 else 1,1) * (1.05 if botol else 1.0)
	queue_redraw()

func ruas(a: Vector2, b: Vector2, r: float, c: Color) -> void:
	for i in [1.25,0.0]:
		var tinta := Color("211926") if i > 0 else c
		draw_line(a,b,tinta,(r+i)*2,true)
		draw_circle(a,r+i,tinta)
		draw_circle(b,r+i,tinta)

func _draw() -> void:
	if not tubuh:
		return
	var samping := absf(arah.x) >= absf(arah.y)
	var pinggang := -49.0 - 3.0*sin(fase*TAU)*sin(fase*TAU)
	for sisi in [-1,1]:
		# Setengah siklus pertama menapak. Kecepatan kaki melawan translasi tubuh.
		var t := fmod(fase + (0.5 if sisi < 0 else 0.0),1.0)
		var langkah := (40.0 if botol else 44.0)
		var ayun := clampf(2.0*t-1.0,0.0,1.0)
		var x := (0.5-t*2.0) if t < 0.5 else smoothstep(0.0,1.0,ayun)-0.5
		var angkat := sin(PI*ayun)
		var paha := Vector2(sisi*(4 if samping else 10),pinggang+3)
		var kaki := Vector2(x*langkah if samping else sisi*12,-8-angkat*12)
		if not samping:
			kaki.y += x*13*signf(arah.y)
		var lutut := paha.lerp(kaki,0.5) + Vector2(3+angkat*10 if samping else sisi*1.5,-angkat*4)
		var gelap := 0.26 if sisi < 0 else 0.0
		ruas(lutut,kaki,5.3,(Color("a88b73") if botol else Color("ffbf8a")).darkened(gelap))
		ruas(paha,lutut,8.4,(Color("514741") if botol else Color("ac2836")).darkened(gelap))
		var jari := kaki + Vector2(10 if samping else sisi*5,1+sin(ayun*TAU)*3)
		ruas(kaki,jari,6,(Color("473d35") if botol else Color("39374a")).darkened(gelap))
		draw_line(kaki+Vector2(-4,4),jari+Vector2(5,4),Color("ddd6c8"),2,true)
		draw_line(kaki+Vector2(1,-3),kaki+Vector2(5,-3),Color("dfd3be"),1.6,true)
	var ukuran := Vector2(tubuh.get_size())
	var potong := 345.0 if botol else (143.0 if samping else 146.0)
	var lebar := ukuran.x* (0.35 if botol else 0.5)
	var tinggi := 72.0 if not botol else 76.0
	var goyang := sin(fase*TAU)
	var poros := Vector2(goyang*1.6,pinggang+4)
	draw_set_transform(poros,goyang*0.037)
	if kepala:
		kepala.position = poros + Vector2(-1,-54).rotated(goyang*0.037)
		kepala.rotation = goyang*0.037
	var atas := 175.0 if kepala else 0.0
	var h := tinggi*(1.0-atas/potong)
	draw_texture_rect_region(tubuh,Rect2(-lebar/2,-h,lebar,h),Rect2(0,atas,ukuran.x,potong-atas))
