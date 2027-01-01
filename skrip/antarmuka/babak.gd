extends Node2D

const TONG := [preload("res://aset/gambar/tong_sampah/tong_organik.svg"),preload("res://aset/gambar/tong_sampah/tong_anorganik.svg")]
const FONT := preload("res://aset/font/barlow_condensed/BarlowCondensed-BlackItalic.ttf")
var waktu := 0.
var film: VideoStreamPlayer

func _draw() -> void:
	var t := waktu
	var skala := film.size.x/1152.
	if skala<=0.: return
	draw_set_transform(film.position,0.,Vector2.ONE*skala)
	# Butir debu di dekat jendela, kemudian percikan sewaktu meteor mendarat.
	if t<22. or (t>=33. and t<=42.):
		var bara := t>=33.
		for i in 35:
			var u := fposmod(i*.338+t*(.53 if bara else .086),1.)
			var x := 526.+568.*sin(57.*i)+63.*cos(i*3.+u*4.)
			var p := Vector2(x,(1.-u)*648.)
			if bara:
				draw_line(p,p+Vector2(-6.,15.),Color("ffd074",sin(PI*u)*.84),3.,true)
			elif x<508.:
				draw_circle(p,2.+cos(i),Color("ffefbb",sin(PI*u)*.51))
	if t>=6.44 and t<16.71:
		var jenis := 0 if t<11.55 else 1
		var masuk := smoothstep(0.,.34,t-(6.44 if jenis==0 else 11.55))
		var keluar := smoothstep(0.,.27,(11.55 if jenis==0 else 16.71)-t)
		var pusat := Vector2(72.-428.*(1.-masuk*keluar),116.)
		draw_set_transform(film.position+pusat*skala,-.05,Vector2.ONE*skala)
		var c := Color("0d694c") if jenis==0 else Color("0c5197")
		var teks := "ORGANIK" if jenis==0 else "ANORGANIK"
		var w := FONT.get_string_size(teks,HORIZONTAL_ALIGNMENT_LEFT,-1,45).x+102.
		var tag := PackedVector2Array([Vector2(-165,-54),Vector2(w+22,-54),Vector2(w,20),Vector2(-165,20)])
		draw_colored_polygon(tag,c)
		draw_line(Vector2(-120,21),Vector2(w,21),Color("ffcf54"),5.)
		draw_string(FONT,Vector2(74.,0.),teks,HORIZONTAL_ALIGNMENT_LEFT,-1,45,Color("fff9e9"))
		draw_texture_rect(TONG[jenis],Rect2(-36,-75,92,115),false)
	elif t>=32.94 and t<33.84:
		var usia := (t-32.94)/.90
		var pusat := Vector2(589,364)
		for i in 32:
			var v := Vector2.from_angle(i*2.4)
			var q := pusat+v*((199.+110.*sin(i))*sqrt(usia)*3.5)
			q.y += 192.*usia*usia
			draw_line(q,q+v*35.*(1.-usia),Color("ffdd94",1.-usia),5.,true)
