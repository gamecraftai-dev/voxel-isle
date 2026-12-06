class_name SurfaceNets
extends RefCounted
## Smooth terrain mesher (CR-10 draft): Surface Nets over a density field. Density > 0 is ground. Digging edits lower the density.

const N: int = 16 ## cells per chunk side
const S: int = N + 3 ## samples per side: corners -1 .. N+1

## Density at a world point: height above the point, minus dig edits (none yet).
static func density(px: float, py: float, pz: float) -> float:
	return TerrainGen.height_f(px, pz) - py

## Builds one chunk. origin is the min corner in world units, cell is the cell size. Returns {} when no surface is inside.
static func build(origin: Vector3, cell: float) -> Dictionary:
	var dens: PackedFloat32Array = PackedFloat32Array()
	dens.resize(S * S * S)
	var hcol: PackedFloat32Array = PackedFloat32Array()
	hcol.resize(S * S)
	var any_pos: bool = false
	var any_neg: bool = false
	for i: int in range(S):
		for k: int in range(S):
			hcol[i * S + k] = TerrainGen.height_f(origin.x + float(i - 1) * cell, origin.z + float(k - 1) * cell)
	for i: int in range(S):
		for j: int in range(S):
			var y: float = origin.y + float(j - 1) * cell
			for k: int in range(S):
				var d: float = hcol[i * S + k] - y
				dens[(i * S + j) * S + k] = d
				if d > 0.0:
					any_pos = true
				else:
					any_neg = true
	if not (any_pos and any_neg):
		return {}
	var vidx: PackedInt32Array = PackedInt32Array()
	vidx.resize(S * S * S)
	vidx.fill(-1)
	var verts: PackedVector3Array = PackedVector3Array()
	var norms: PackedVector3Array = PackedVector3Array()
	# Cell vertices: cells with min corner -1 .. N-1 (sample index 0 .. N).
	for i: int in range(0, N + 1):
		for j: int in range(0, N + 1):
			for k: int in range(0, N + 1):
				var c: PackedFloat32Array = PackedFloat32Array([
					dens[(i * S + j) * S + k], dens[((i + 1) * S + j) * S + k],
					dens[(i * S + j + 1) * S + k], dens[((i + 1) * S + j + 1) * S + k],
					dens[(i * S + j) * S + k + 1], dens[((i + 1) * S + j) * S + k + 1],
					dens[(i * S + j + 1) * S + k + 1], dens[((i + 1) * S + j + 1) * S + k + 1]])
				var mask: int = 0
				for b: int in range(8):
					if c[b] > 0.0:
						mask |= 1 << b
				if mask == 0 or mask == 255:
					continue
				var sum: Vector3 = Vector3.ZERO
				var cnt: int = 0
				for e: int in range(12):
					var a: int = _EDGE_A[e]
					var bb: int = _EDGE_B[e]
					if (c[a] > 0.0) == (c[bb] > 0.0):
						continue
					var t: float = c[a] / (c[a] - c[bb])
					sum += _CORNER[a].lerp(_CORNER[bb], t)
					cnt += 1
				var local: Vector3 = sum / float(cnt)
				var pos: Vector3 = origin + (Vector3(float(i - 1), float(j - 1), float(k - 1)) + local) * cell
				vidx[(i * S + j) * S + k] = verts.size()
				verts.append(pos)
				norms.append(_gradient(dens, i, j, k, local))
	var idx: PackedInt32Array = PackedInt32Array()
	# Quads for edges that start at corners 0 .. N-1 (sample index 1 .. N).
	for i: int in range(1, N + 1):
		for j: int in range(1, N + 1):
			for k: int in range(1, N + 1):
				var d0: float = dens[(i * S + j) * S + k]
				for axis: int in range(3):
					var d1: float = dens[((i + (1 if axis == 0 else 0)) * S + j + (1 if axis == 1 else 0)) * S + k + (1 if axis == 2 else 0)]
					if (d0 > 0.0) == (d1 > 0.0):
						continue
					var q: Array[int] = _quad(vidx, i, j, k, axis)
					if q[0] < 0 or q[1] < 0 or q[2] < 0 or q[3] < 0:
						continue
					# Wind the quad so its geometric normal agrees with the density gradient normal (front faces point out of the ground).
					var geo: Vector3 = (verts[q[1]] - verts[q[0]]).cross(verts[q[2]] - verts[q[0]])
					var avg: Vector3 = norms[q[0]] + norms[q[1]] + norms[q[2]] + norms[q[3]]
					if geo.dot(avg) > 0.0:
						idx.append_array(PackedInt32Array([q[0], q[2], q[1], q[0], q[3], q[2]]))
					else:
						idx.append_array(PackedInt32Array([q[0], q[1], q[2], q[0], q[2], q[3]]))
	if idx.is_empty():
		return {}
	return {"verts": verts, "norms": norms, "idx": idx}

## The four cell vertices around the edge that starts at sample (i, j, k) along axis, in ring order.
static func _quad(vidx: PackedInt32Array, i: int, j: int, k: int, axis: int) -> Array[int]:
	var u: int = (axis + 1) % 3
	var v: int = (axis + 2) % 3
	var out: Array[int] = []
	for o: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
		var p: Array[int] = [i, j, k]
		p[u] -= 1 - o.x
		p[v] -= 1 - o.y
		out.append(vidx[(p[0] * S + p[1]) * S + p[2]])
	return out

## Smooth normal from the density gradient (central differences, clamped at the grid edge), averaged over the cell corners.
static func _gradient(dens: PackedFloat32Array, i: int, j: int, k: int, local: Vector3) -> Vector3:
	var g: Vector3 = Vector3.ZERO
	for ci: int in range(2):
		for cj: int in range(2):
			for ck: int in range(2):
				var a: int = i + ci
				var b: int = j + cj
				var c: int = k + ck
				var gx: float = dens[(mini(a + 1, S - 1) * S + b) * S + c] - dens[(maxi(a - 1, 0) * S + b) * S + c]
				var gy: float = dens[(a * S + mini(b + 1, S - 1)) * S + c] - dens[(a * S + maxi(b - 1, 0)) * S + c]
				var gz: float = dens[(a * S + b) * S + mini(c + 1, S - 1)] - dens[(a * S + b) * S + maxi(c - 1, 0)]
				g += Vector3(gx, gy, gz)
	if g.length() < 0.0001:
		return Vector3.UP
	return -g.normalized() # density grows into the ground, the normal points out of it

const _CORNER: Array[Vector3] = [
	Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(1, 1, 0),
	Vector3(0, 0, 1), Vector3(1, 0, 1), Vector3(0, 1, 1), Vector3(1, 1, 1)]
const _EDGE_A: Array[int] = [0, 2, 4, 6, 0, 1, 4, 5, 0, 1, 2, 3]
const _EDGE_B: Array[int] = [1, 3, 5, 7, 2, 3, 6, 7, 4, 5, 6, 7]
