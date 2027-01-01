extends Node2D

const E := preload("res://skrip/pertarungan/emblem.gd")
const FONT := preload("res://aset/font/barlow_condensed/BarlowCondensed-BlackItalic.ttf")
const NAGA := preload("res://aset/gambar/emblem/naga_bara.svg")
const METEOR := preload("res://aset/gambar/emblem/tinju_langit.svg")
var kamera := Camera3D.new()
var justin := preload("res://skrip/pertarungan/justin_3d.gd").new()
var dunia := SubViewport.new()
var cahaya := GradientTexture2D.new()
var t := 0.
var id := 0
var sudut := 0.

func _ready() -> void:
	dunia.transparent_bg = true
	dunia.own_world_3d = true
	dunia.size = Vector2i(1152,648)
	dunia.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(dunia)
	# Tiang sudut tetap di ruang dunia. Petinju disusun di lapisan 2D
	# viewport agar dapat memakai shader baju dan tekstur HD yang sama.
	var tiang := CylinderMesh.new()
	tiang.top_radius = .12
	tiang.bottom_radius = .14
	tiang.height = 2.95
	for i in 4:
		var sudut_ring := MeshInstance3D.new()
		sudut_ring.mesh = tiang
		var bahan := ShaderMaterial.new()
		bahan.shader = preload("res://skrip/pertarungan/tinta.gdshader")
		bahan.set_shader_parameter("cat",Color("452da9") if i%2 else Color("cb293e"))
		sudut_ring.material_override = bahan
		sudut_ring.position = Vector3(4.8 if i<2 else -4.8,1.47,4.8 if i%3 else -4.8)
		dunia.add_child(sudut_ring)
	dunia.add_child(justin)
	dunia.add_child(kamera)
	kamera.fov = 41.
	cahaya.fill = GradientTexture2D.FILL_RADIAL
	cahaya.fill_from = Vector2(.5,.5)
	cahaya.fill_to = Vector2(1.,.5)
	cahaya.width = 160
	cahaya.height = 160
	cahaya.gradient = Gradient.new()
	cahaya.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	visibility_changed.connect(func():
		if not is_visible_in_tree():
			dunia.render_target_update_mode = SubViewport.UPDATE_DISABLED
	)

func pose(jurus: int, fase: float) -> void:
	t = clampf(fase,0.,1.)
	id = jurus
	if not visible or is_zero_approx(t):
		show()
	var balik := -1. if id==E.ES or id==E.PISTOL else 1.
	var putar := smoothstep(.025,.888,t)
	# Sudut awal dan akhir sama untuk setiap putaran penuh.
	var mula: float = [-.25,.48,-.64,.21,-.43,.72][id]
	sudut = mula+balik*TAU*putar
	var tinggi := .19+.26*sin(t*TAU+.36)
	if id==E.METEOR: tinggi -= .36*smoothstep(.41,.81,t)
	if id==E.TOPAN: tinggi += .34*sin(t*PI)
	if id==E.PETIR: tinggi = .5*cos(t*PI)
	var jangkau := 3.56+2.38*sin(PI*putar)+.25*smoothstep(.8,1.,t)
	var sasaran := Vector3(0,2.52-.74*sin(PI*putar),0)
	match id:
		E.NAGA:
			sasaran.y += .12*putar
		E.PISTOL:
			tinggi = -.14+.29*sin(TAU*t)
			jangkau -= .63*pow(sin(t*PI*2.),2.)
		E.PETIR:
			jangkau += .73*sin(PI*t)
		E.ES:
			tinggi = .87-.98*putar
			sasaran.y -= .25*(1.-putar)
		E.TOPAN:
			tinggi = .19+.92*sin(PI*t)
			jangkau += .63*putar
		E.METEOR:
			tinggi -= .3*(1.-putar)
			sasaran.y += .31*smoothstep(.5,.77,t)
	kamera.position = sasaran+Vector3(sin(sudut)*cos(tinggi),sin(tinggi),cos(sudut)*cos(tinggi))*jangkau
	kamera.look_at(sasaran)
	kamera.rotate_object_local(Vector3.BACK,.107*sin(TAU*t))
	justin.pose(id,t,kamera)
	dunia.render_target_update_mode = SubViewport.UPDATE_ONCE
	queue_redraw()

func layar(v: Vector3) -> Vector2:
	return kamera.unproject_position(v)-Vector2(576,324)

func pijar(p: Vector2, r: float, c: Color) -> void:
	draw_texture_rect(cahaya,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2.),false,c)

func _draw() -> void:
	var ukuran := get_viewport_rect().size
	var k := minf(ukuran.x/1152.,ukuran.y/648.)
	var pusat := ukuran*.5
	var c: Color = E.WARNA[id]
	draw_rect(Rect2(Vector2.ZERO,ukuran),Color("08091e"))
	draw_set_transform(pusat,0,Vector2.ONE*k)
	pijar(Vector2(0,82),758.,Color(c,.49))
	var p := justin.pusat-Vector2(576,324)
	# Tiga tingkat tribun bergerak berlawanan dengan kamera.
	var horizon := clampf(layar(Vector3(-sin(sudut)*13.,0.,-cos(sudut)*13.)).y,-130.,220.)
	for j in 3:
		var y := horizon+j*71.
		draw_rect(Rect2(-1450,y,2900,75.),Color("120f2a",.79))
		draw_line(Vector2(-1450,y),Vector2(1450,y),Color(c,.62),3.)
		for i in 68:
			var x := fposmod(i*151.+sudut*325.92,2048.)-1024.
			var q := Vector2(x,y+11.+fposmod(i*17.+j*47.,45.))
			draw_line(q,q+Vector2(9.,0.),Color(c.lightened(.4),.36+.26*sin(i*t)),3.)
	for i in 10:
		var x := fposmod(i*245.+sudut*389.93,2450.)-1225.
		var q := Vector2(x,horizon)
		draw_colored_polygon(PackedVector2Array([q,q+Vector2(-154,-790.),q+Vector2(-312,-790.)]),Color(c,.09))
	for i in 80:
		var v := Vector2.from_angle(2.4*i-sudut*.15)
		var u := fposmod(t*2.83+i*.391,1.)
		var a := v*(251.+589.*u)
		var b := v.orthogonal()*(1.+6.*u)
		draw_colored_polygon(PackedVector2Array([a,a+v*272.+b,a+v*272.-b]),Color(c,.37*sin(u*PI)))
	# Reflektor stadion dalam ruang dunia. Geserannya mengikuti sudut kamera.
	for i in 16:
		var v := Vector3(sin(i*TAU/16.),0,cos(i*TAU/16.))*11.
		if kamera.is_position_behind(v) or v.dot(kamera.position)>0: continue
		var q := layar(v+Vector3.UP*3.8)
		if absf(q.x)>1050: continue
		pijar(q,122.,Color(c,.43))
		for j in 8:
			var a := q+Vector2((j%4-1.5)*20.,floorf(j/4.)*21.)
			draw_rect(Rect2(a,Vector2(15,15)),Color("fff9ec"))
		draw_line(q+Vector2(0,34),q+Vector2(0,680),Color("18152d"),11.)
	# Tali di sisi jauh bergerak dengan perspektif kamera.
	for i in 4:
		var ujung := Vector3(4.8 if i<2 else -4.8,0.,4.8 if i%3 else -4.8)
		var sisi := Vector3(-ujung.z,0.,ujung.x)
		if (ujung+sisi).dot(kamera.position)>0.: continue
		for j in 3:
			var h := Vector3.UP*(.87+.81*j)
			if kamera.is_position_behind(ujung+h) or kamera.is_position_behind(sisi+h): continue
			var kiri := layar(ujung+h)
			var kanan := layar(sisi+h)
			draw_line(kiri,kanan,Color("130e26"),10.,true)
			draw_line(kiri,kanan,Color(c,.81),5.,true)
	var a: Vector2 = justin.tangan[0]
	var b: Vector2 = justin.tangan[1]
	# Pijakan bergeser bersama sprite saat Justin memindahkan tumpuan.
	var tapak := justin.position-Vector2(576,324)
	var radius := justin.scale.x*186.
	draw_set_transform(pusat+tapak*k,0.,Vector2(1.,.19)*k)
	draw_circle(Vector2.ZERO,radius,Color("060819ba"))
	draw_set_transform(pusat,0.,Vector2.ONE*k)
	for pos: Vector2 in [a,b]:
		pijar(pos,186.,Color(c,.87))
	if id==E.NAGA:
		ular(p,c,false)
	elif id==E.METEOR:
		var jatuh := smoothstep(.32,.8,t)
		pijar(b,303.,Color("ff381c",jatuh))
		for i in 13:
			var v := Vector2(.33,.94)
			var q := Vector2(fposmod(i*173.,1534.)-804.,fposmod(i*241.+t*2021.,1050.)-555.)
			draw_line(q,q-v*155.,Color("ffba55"),3.,true)
			if i%4==0:
				draw_texture_rect(METEOR,Rect2(q-Vector2(39,39),Vector2(78,78)),false)
			else:
				pijar(q,42.,Color("ff4b16"))
				draw_circle(q,6.,Color("fff1ae"))
	draw_texture_rect(dunia.get_texture(),Rect2(-576,-324,1152,648),false)
	match id:
		E.NAGA:
			ular(p,c,true)
			var jarak := minf(absf(t-.22),absf(t-.48))
			if jarak<.07:
				pijar((a+b)*.5,222.*(1.-jarak/.07),Color("fff2a8"))
		E.PISTOL:
			for i in 3:
				var f := clampf((t-[.22,.54,.79][i])*5.,0.,1.)
				if f<=0. or f>=1.: continue
				var q := a if i!=1 else b
				var v := (q+Vector2(1,-6)).normalized()
				pijar(q,120.*(1.-f),Color.WHITE)
				draw_line(q+v*f*430.,q+v*f*702.,Color(c,1.-f),21.,true)
				draw_line(q+v*f*430.,q+v*f*702.,Color(Color.WHITE,1.-f),7.,true)
		E.PETIR:
			for i in 3:
				var lalu := a
				for j in range(1,17):
					var u := j/16.
					var q := a.lerp(b,u)+Vector2(9.*cos(j),sin(i*15+j*6.84+floorf(t*28.))*68.)*sin(PI*u)
					draw_line(lalu,q,c,8.,true)
					draw_line(lalu,q,Color.WHITE,2.,true)
					lalu = q
		E.ES:
			for i in 13:
				var v := Vector2.from_angle(i*2.4+t*2.)
				var q := (a+b)*.5+v*(107.+201.*smoothstep(.61,.95,t)+28.*cos(i*7.))
				var r := v.orthogonal()*11.
				draw_colored_polygon(PackedVector2Array([q-v*38.,q-r,q+v*38.,q+r]),Color("8bebff"))
				draw_line(q-v*38.,q+v*38.,Color.WHITE,3.)
		E.TOPAN:
			for i in 6:
				draw_set_transform(pusat+Vector2(0,246.-99.*i)*k,.12,Vector2(1.,.23)*k)
				var f := t*14.+i*2.43
				draw_arc(Vector2.ZERO,232.+42.*i,f,f+1.9,40,c,9.,true)
				draw_arc(Vector2.ZERO,232.+42.*i,f+.45,f+1.9,40,Color.WHITE,4.,true)
	draw_set_transform(pusat,0,Vector2.ONE*k)
	for i in 48:
		var u := fposmod(i*.618+t*1.9,1.)
		var q := Vector2(685.*sin(i*317.)+25.*sin(u*7.),368.-739.*u)
		draw_line(q,q+Vector2(-3,13),Color(c,sin(u*PI)),3.,true)
	var kiri := -550.-551.*(1.-smoothstep(.03,.21,t))
	draw_set_transform(pusat+Vector2(kiri,268.)*k,-.054,Vector2.ONE*k)
	var teks: String = E.JURUS[id].to_upper()
	var w := FONT.get_string_size(teks,HORIZONTAL_ALIGNMENT_LEFT,-1,66).x
	draw_colored_polygon(PackedVector2Array([Vector2(-110,-66),Vector2(w+64,-66),Vector2(w+22,21),Vector2(-110,21)]),Color("111125"))
	draw_line(Vector2(-110,24),Vector2(w+19,24),c,7.)
	draw_string(FONT,Vector2.ZERO,teks,HORIZONTAL_ALIGNMENT_LEFT,-1,66,Color("fffaeb"))

# Balut badan dengan naga yang bergerak dari pinggang menuju atas bahu.
func ular(p: Vector2,c: Color,depan: bool) -> void:
	var u := smoothstep(.37,.95,t)
	if u<.015: return
	var kepala := Vector2.ZERO
	for i in 49:
		var v := u*i/48.
		var rot := v*9.56-1.83
		var turun := 103.*smoothstep(.55,.78,v)*(1.-smoothstep(.83,1.,v))
		var q := p+Vector2((90.+339.*v)*sin(rot),74.-338.*v+52.*cos(rot)+turun)
		if i>0 and (cos(rot)>0.)==depan:
			var lebar := 4.+79.*v
			var duri := Vector2(-1.,-.58+.42*sin(i*1.8+t*21.)).normalized()
			var sisi := duri.orthogonal()*lebar*.31
			draw_colored_polygon(PackedVector2Array([q-sisi,q+duri*(1.52+.43*cos(i*4.))*lebar,q+sisi]),Color("ff4910",.88))
			draw_line(kepala,q,Color("ff4013",.84),lebar,true)
			draw_line(kepala,q,Color("ffb320"),lebar*.67,true)
			if i%2==0:
				draw_arc(q,lebar*.31,-.72,1.68,9,Color("fff6a1",.83),2.9,true)
			draw_line(kepala,q,Color("fff5b4"),lebar*.21,true)
		kepala = q
	if not depan: return
	var r := 189.*sqrt(u)
	pijar(kepala,r*1.43,Color(c,.75))
	draw_texture_rect(NAGA,Rect2(kepala-Vector2(1.32,.81)*r,Vector2(2.,1.38)*r),false)
