extends RefCounted
# Bake many parts into one indexed, vertex-coloured mesh per moving object.
var vertices:=PackedVector3Array()
var normals:=PackedVector3Array()
var colors:=PackedColorArray()
var indices:=PackedInt32Array()
static var shapes=[]
static var paint:StandardMaterial3D
var root:Node3D
func _init(parent):
	root=parent
	if not paint:
		paint=StandardMaterial3D.new()
		paint.vertex_color_use_as_albedo=true
		paint.vertex_color_is_srgb=true
		paint.roughness=0.57
		paint.cull_mode=BaseMaterial3D.CULL_DISABLED
		var sphere=SphereMesh.new()
		sphere.radius=0.5
		sphere.height=1
		sphere.radial_segments=12
		sphere.rings=6
		var cyl=CylinderMesh.new()
		cyl.height=1
		cyl.radial_segments=16
		cyl.rings=1
		var box=BoxMesh.new()
		shapes=[box.get_mesh_arrays(),sphere.get_mesh_arrays(),cyl.get_mesh_arrays()]
func part(id,p,size,c,rot=Basis.IDENTITY):
	var a=shapes[id]
	var offset=vertices.size()
	var color=Color(c)
	var v=a[0]
	var n=a[1]
	for i in v.size():
		vertices.append(p+rot*(v[i]*size))
		normals.append(rot*(n[i]/size).normalized())
		colors.append(color)
	for i in a[12]: indices.append(offset+i)
func box(x,y,z,w,h,d,c,r=Basis.IDENTITY):
	part(0,Vector3(x,y,z),Vector3(w,h,d),c,r)
func oval(x,y,z,w,h,d,c):
	part(1,Vector3(x,y,z),Vector3(w,h,d),c)
func rod(a,b,r,c,round_end=false):
	var v=b-a
	var rot=Basis(Quaternion(Vector3.UP,v.normalized()))
	part(1 if round_end else 2,(a+b)/2,Vector3(r,v.length(),r),c,rot)
func quad(a,b,c,d,shade):
	var ofs=vertices.size()
	var n=(c-a).cross(b-a).normalized()
	for v in [a,b,c,d]:
		vertices.append(v)
		normals.append(n)
		colors.append(Color(shade))
	for i in [0,1,2,0,2,3]: indices.append(ofs+i)
# Stacked beveled cross sections [height, half width, front, rear, chamfer].
func shell(rings,c):
	var prev=[]
	for ring in rings:
		var y=ring[0]
		var w=ring[1]
		var f=ring[2]
		var b=ring[3]
		var t=ring[4]
		var pts=[Vector3(-w+t,y,b),Vector3(w-t,y,b),Vector3(w,y,b-t),Vector3(w,y,f+t),Vector3(w-t,y,f),Vector3(-w+t,y,f),Vector3(-w,y,f+t),Vector3(-w,y,b-t)]
		if prev:
			for j in 8: quad(prev[j],pts[j],pts[(j+1)%8],prev[(j+1)%8],c)
		prev=pts
	for j in range(1,7): quad(prev[0],prev[j+1],prev[j],prev[0],c)
func text(s,x,y,z,h,c="ffffff",side=0):
	var l=Label3D.new()
	l.text=s
	l.font_size=64
	l.pixel_size=h/64
	l.outline_size=2
	l.modulate=Color(c)
	l.position=Vector3(x,y,z)
	l.rotation.y=side*PI/2
	l.alpha_cut=Label3D.ALPHA_CUT_DISCARD
	l.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(l)
	return l
func bake():
	var a=[]
	a.resize(Mesh.ARRAY_MAX)
	a[0]=vertices
	a[1]=normals
	a[3]=colors
	a[12]=indices
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	var obj=MeshInstance3D.new()
	obj.mesh=mesh
	obj.material_override=paint
	root.add_child(obj)
	return obj
