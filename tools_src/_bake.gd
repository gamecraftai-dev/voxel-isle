extends SceneTree
func _initialize() -> void:
	var f: FileAccess = FileAccess.open("/tmp/tr/mesh.bin", FileAccess.READ)
	var nv: int = f.get_32()
	var nt: int = f.get_32()
	var pos: PackedVector3Array = PackedVector3Array()
	var nrm: PackedVector3Array = PackedVector3Array()
	var cols: PackedColorArray = PackedColorArray()
	for i: int in nv:
		pos.append(Vector3(f.get_float(), f.get_float(), f.get_float()))
	for i: int in nv:
		nrm.append(Vector3(f.get_float(), f.get_float(), f.get_float()))
	for i: int in nv:
		cols.append(Color(f.get_float(), f.get_float(), f.get_float()))
	var ind: PackedInt32Array = PackedInt32Array()
	for i: int in nt * 3:
		ind.append(f.get_32())
	var bones: PackedInt32Array = PackedInt32Array()
	for i: int in nv * 4:
		bones.append(f.get_32())
	var w: PackedFloat32Array = PackedFloat32Array()
	for i: int in nv * 4:
		w.append(f.get_float())
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pos
	arrays[Mesh.ARRAY_NORMAL] = nrm
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = ind
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = w
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var rigf: Array = JSON.parse_string(FileAccess.get_file_as_string("/tmp/tr/rig.json"))
	var skin: Skin = Skin.new()
	for i: int in rigf.size():
		var t: Array = []
		for k: int in 12:
			t.append(f.get_float())
		var g: Transform3D = Transform3D(Basis(Vector3(t[0], t[1], t[2]), Vector3(t[3], t[4], t[5]), Vector3(t[6], t[7], t[8])), Vector3(t[9], t[10], t[11]))
		skin.add_named_bind(String(rigf[i]["n"]), g.affine_inverse())
	ResourceSaver.save(mesh, "res://assets/models/player/trellis_player_mesh.res")
	ResourceSaver.save(skin, "res://assets/models/player/trellis_player_skin.res")
	print("BAKED ", nv, " ", nt)
	quit()
