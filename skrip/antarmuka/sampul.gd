extends Control

# Lapisan cetak di atas ilustrasi. Koordinat huruf mengikuti area aman menu.
var waktu := 0.
var menu: Control
const FONT := preload("res://aset/font/barlow_condensed/BarlowCondensed-BlackItalic.ttf")
const MALAM := Color("0c1023")
const KERTAS := Color("fff6e6")
const MERAH := Color("f54136")

func _process(delta: float) -> void:
	waktu += delta
	queue_redraw()

func pita(x: float,y: float,w: float,h: float,isi: Color) -> void:
	var k := h*.23
	draw_colored_polygon(PackedVector2Array([Vector2(x+k,y),Vector2(x+w+k,y),Vector2(x+w,y+h),Vector2(x,y+h)]),isi)

func _draw() -> void:
	if not menu: return
	var p := menu.global_position-global_position
	var tepi := p.x+369.
	var h := size.y
	# Bidang miring mengikuti batas kiri ilustrasi dan tepi tombol.
	var bentuk := PackedVector2Array([Vector2.ZERO,Vector2(tepi+123,0),Vector2(tepi-25,h),Vector2(0,h)])
	draw_colored_polygon(bentuk,Color("0a0e20e0"))
	draw_line(Vector2(tepi+127,0),Vector2(tepi-21,h),Color("ff6235"),5.,true)
	draw_line(Vector2(tepi+142,0),Vector2(tepi-6,h),Color("ffbe6888"),2.,true)
	for i in 17:
		var y := fposmod(i*80.-waktu*21.,h+156.)-76.
		var x := tepi+123.-148.*y/h
		draw_line(Vector2(x,y),Vector2(x+24,-68.+y),Color("ffdda1"),3.,true)
	for i in 41:
		var u := fposmod(i*.618+waktu*.109,1.)
		var q := Vector2(tepi+50.+fposmod(i*123.72,size.x-tepi+49.)+u*48.,h*(1.-u))
		draw_line(q,q+Vector2(2.-i%3,-5-i%7),Color("ffe7ac",sin(PI*u)*.83),1.7,true)
	draw_set_transform(p+Vector2(5,17),-.071,Vector2.ONE)
	var masuk := 1.-pow(1.-clampf(waktu/.47,0.,1.),3.)
	var tiba := 1.-pow(1.-clampf((waktu-.09)/.44,0.,1.),3.)
	for i in 3:
		pita(15.+16.*i,-16.,10.,21.,MERAH)
	draw_string(FONT,Vector2(75.,3.),"J U S T I N N   S T U D I O",HORIZONTAL_ALIGNMENT_LEFT,-1,22,KERTAS)
	for i in 2:
		var teks := "TRASH" if i==0 else "HUNTER"
		var asal := Vector2((11. if i==0 else -10.)-566.*(1.-(masuk if i==0 else tiba)),119.+91.*i)
		var besar := 143 if i==0 else 128
		var warna := KERTAS if i==0 else Color("ff5135")
		draw_string_outline(FONT,asal,teks,HORIZONTAL_ALIGNMENT_LEFT,-1,besar,14,MALAM)
		draw_string(FONT,asal+Vector2(-2,8),teks,HORIZONTAL_ALIGNMENT_LEFT,-1,besar,Color("63738a") if i==0 else Color("901931"))
		draw_string(FONT,asal,teks,HORIZONTAL_ALIGNMENT_LEFT,-1,besar,warna)
	draw_set_transform(p,0.,Vector2.ONE)
	pita(-9.,249.,338.,6.,Color("fc4236"))
	pita(336.,249.,17.,6.,KERTAS)
