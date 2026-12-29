extends Node2D

const Emblem := preload("res://skrip/pertarungan/emblem.gd")
var usia := 0.0
var pusat := Vector2.ZERO
var musuh := Vector2.ZERO
var isi := -1.0
var lawan := -1.0
var warna := Color.WHITE
var ledakan: Array[Dictionary] = []

func pancar(pos: Vector2, c: Color, tipe := -1, besar := 1.0, asal := Vector2.ZERO) -> void:
	ledakan.append({"p":pos,"asal":asal,"c":c,"jenis":tipe,"skala":besar,"t":0.0,
		"lama":.34 if tipe<0 or tipe==1 else .74})

func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	usia += dt
	for i in range(ledakan.size()-1,-1,-1):
		ledakan[i].t += dt/ledakan[i].lama
		if ledakan[i].t >= 1:
			ledakan.remove_at(i)
	queue_redraw()

func garis(a: Vector2,b: Vector2,c: Color,w: float) -> void:
	draw_line(a,b,Color(c,c.a*.17),w*4,true)
	draw_line(a,b,c,w*1.7,true)
	draw_line(a,b,Color(Color.WHITE,c.a),w*.62,true)

func serpih(pos: Vector2, arah: Vector2, r: float, w: float, c: Color) -> void:
	if r <= .01 or w <= .01 or c.a <= .001:
		return
	var sisi := arah.orthogonal()*w
	draw_colored_polygon(PackedVector2Array([pos-arah*r*.4,pos+sisi,pos+arah*r,pos-sisi]),c)

func aura(p: Vector2,tenaga: float,c: Color) -> void:
	var r := 107+tenaga*41+6*sin(usia*10)
	for i in 3:
		var awal := usia*(2.8+i*.8)+i*TAU/3
		draw_arc(p,r+8*i,awal,awal+1.45,32,Color(c,.18),14,true)
		draw_arc(p,r+8*i,awal,awal+1.45,32,Color(c,.9),3,true)
		draw_arc(p,r+8*i,awal+1,awal+1.45,12,Color.WHITE,2,true)
	for i in 26:
		var t := fposmod(usia*1.24+i*.618,1)
		var a := i*2.4+usia*.54
		var v := Vector2.from_angle(a)*Vector2(1,1.18)
		var q := p + v*(r+86-106*t)
		garis(q,q+v*(7+26*t),Color(c,sin(t*PI)),2.4)
	if tenaga>=1:
		for i in 8:
			var a := i*TAU/8-usia
			var v := Vector2.from_angle(a)
			serpih(p+v*(r+21),v,25,5,c)

func naga(p: Vector2,a: Vector2,t: float,c: Color) -> void:
	var ujung := a
	for i in range(1,24):
		var z := i/23.0
		var q := a.lerp(p,z)+Vector2(48*sin(z*TAU),-80*sin(PI*z))
		draw_line(ujung,q,Color("e84024",c.a*.52),z*67,true)
		draw_line(ujung,q,Color("ffe374",c.a),z*24,true)
		if i%2==0:
			serpih(q,Vector2(-.8,-.6),46*z,17*z,c)
		ujung=q
	draw_set_transform(p+Vector2(-18,-44*t),-.35,Vector2.ONE*(1+t*.34))
	var forma := PackedVector2Array([Vector2(-111,-60),Vector2(-39,-41),Vector2(-77,-83),Vector2(13,-37),Vector2(38,-41),Vector2(28,-19),Vector2(85,-8),Vector2(72,16),Vector2(18,7),Vector2(62,43),Vector2(8,37),Vector2(-41,12),Vector2(-102,20),Vector2(-64,-11)])
	draw_colored_polygon(forma,Color("dd3b21",c.a))
	draw_polyline(forma,Color("ffdf69",c.a),6,true)
	serpih(Vector2(5,-15),Vector2(-1,-.37),34,8,Color("fffbd0",c.a))
	serpih(Vector2(55,10),Vector2.DOWN,15,6,Color(Color.WHITE,c.a))
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	if isi >= 0: aura(pusat,isi,warna)
	if lawan >= 0: aura(musuh,lawan,Color("ff5d47"))
	for e in ledakan:
		var t: float = e.t
		var p: Vector2 = e.p
		var c := Color(e.c,1.0-t*t)
		var r: float = e.skala*(1.0-pow(1.0-t,3))*128
		if e.jenis == 0:
			naga(p,e.asal,t,c)
		elif e.jenis == 1:
			garis(e.asal,p,c,9*(1-t))
			draw_arc(p,38+55*t,0,TAU,32,c,3,true)
		elif e.jenis == 2:
			for j in 3:
				var a := p
				for i in range(1,11):
					var b := p+Vector2(43*sin(i*14+j*7+floor(t*12))+i*(j-1)*17,-i*39)
					garis(a,b,c,5*(1-t)+1)
					a=b
		elif e.jenis == 3:
			for i in 9:
				var b := p+Vector2((i-4)*35,125)
				var v := Vector2.from_angle(-PI/2+(i-4)*.14)
				var h := (90+50*sin(i*4))*(1-t*t)
				serpih(b,v,h,26,c)
				serpih(b+v*16,v,h*.71,9,Color(Color.WHITE,c.a))
		elif e.jenis == 4:
			for i in 6:
				draw_set_transform(p+Vector2(0,126-i*39-85*t),-.14,Vector2(1,.32))
				var mulai := t*12+i*2
				draw_arc(Vector2.ZERO,68+i*24,mulai,mulai+4,36,c,14,true)
				draw_arc(Vector2.ZERO,75+i*24,mulai,mulai+3,36,Color(Color.WHITE,c.a),5,true)
			draw_set_transform(Vector2.ZERO)
		var alfa := clampf(1-t*1.6,0,1)
		draw_arc(p,r,0,TAU,52,Color(c,.65*alfa),10*alfa+1,true)
		draw_circle(p,47*alfa,Color("fff6c6",alfa*.8))
		for i in 19:
			var v := Vector2.from_angle(i*2.4)
			var q := p+v*r*(.57+.54*absf(sin(i*37)))
			serpih(q,v,(16+44*alfa)*e.skala,2+5*alfa,Color(c,c.a*(1-t)))
			if i%3==0:
				serpih(q,v,31*alfa,3,Color(Color.WHITE,alfa))
