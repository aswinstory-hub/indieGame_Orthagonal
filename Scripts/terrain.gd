@tool
extends MeshInstance3D

#region Variables

#region Engine Variables 
@onready var collisionShape3d = $StaticBody3D/CollisionShape3D
@export var block_texture: Texture2D
#endregion 

#region Refrence Variables
enum Face { FRONT, BACK, LEFT, RIGHT, BOTTOM, TOP }

var cube_vertices: PackedVector3Array = [
	Vector3(0, 0, 0),
	Vector3(1, 0, 0),
	Vector3(1, 0, 1),
	Vector3(0, 0, 1),
	Vector3(0, 1, 0),
	Vector3(1, 1, 0),
	Vector3(1, 1, 1),
	Vector3(0, 1, 1),
]

var face_indices: Dictionary = {
	Face.FRONT:  [[0, 5, 4], [0, 1, 5]],
	Face.BACK:   [[2, 3, 7], [2, 7, 6]],
	Face.LEFT:   [[3, 4, 7], [3, 0, 4]],
	Face.RIGHT:  [[1, 6, 5], [1, 2, 6]],
	Face.BOTTOM: [[0, 2, 1], [0, 3, 2]],
	Face.TOP:    [[4, 6, 7], [4, 5, 6]]
}

var face_normals: Dictionary = {
	Face.FRONT:  Vector3(0, 0, -1),
	Face.BACK:   Vector3(0, 0, 1),
	Face.LEFT:   Vector3(-1, 0, 0),
	Face.RIGHT:  Vector3(1, 0, 0),
	Face.BOTTOM: Vector3(0, -1, 0),
	Face.TOP:    Vector3(0, 1, 0)
}

var uv_template: Array = [
	[Vector2(0, 1), Vector2(1, 0), Vector2(0, 0)],
	[Vector2(0, 1), Vector2(1, 1), Vector2(1, 0)]
]

var atlas_size: Vector2 = Vector2(3.0, 4.0)

var face_uv_bounds: Dictionary = {
	Face.TOP:    {"min": Vector2(1, 0), "max": Vector2(2, 1)},
	Face.LEFT:   {"min": Vector2(0, 1), "max": Vector2(1, 2)},
	Face.FRONT:  {"min": Vector2(1, 1), "max": Vector2(2, 2)},
	Face.RIGHT:  {"min": Vector2(2, 1), "max": Vector2(3, 2)},
	Face.BOTTOM: {"min": Vector2(1, 2), "max": Vector2(2, 3)},
	Face.BACK:   {"min": Vector2(1, 3), "max": Vector2(2, 4)}
}
#endregion 

var mesh_data : Array = []
var terrain_data : Array = []
var vertices : PackedVector3Array
var indices : PackedInt32Array
var normals : PackedVector3Array
var uvs : PackedVector2Array

#endregion

func _ready() -> void:
	vertices.clear()
	indices.clear()
	normals.clear()
	uvs.clear()
	
	generate_mesh()
	compile_mesh()
	render_mesh()
	
	# print(terrain_data)

func generate_mesh(SizeX: int = 8, SizeY: int = 8):
	
	for x in SizeX:
		for z in SizeY:
			var randY = randi_range(1, 2)
			for y in randY:
				for face in Face:
					terrain_data.push_back([Vector3(x, y, z), Face[face]])

func compile_mesh():
	
	for data in terrain_data:
		var face_type = data[1]
		var pos = data[0] 
		var triangle_order = face_indices[face_type]
		
		for i in range(2):
			for v in range(3):
				var vertex = cube_vertices[triangle_order[i][v]]
				vertices.push_back(Vector3(vertex + pos))
				normals.push_back(face_normals[face_type])
		
		# DEBUG 
		# print(pos)


func render_mesh() -> void:
	mesh_data.resize(ArrayMesh.ARRAY_MAX)
	
	mesh_data[ArrayMesh.ARRAY_VERTEX] = vertices
	#mesh_data[ArrayMesh.ARRAY_INDEX] = indices
	mesh_data[ArrayMesh.ARRAY_NORMAL] = normals
	#mesh_data[ArrayMesh.ARRAY_TEX_UV] = uvs

	mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh_data)

	# Apply texture as a material on surface 0
	if block_texture:
		var mat = StandardMaterial3D.new()
		mat.albedo_texture = block_texture
		mesh.surface_set_material(0, mat)

	if collisionShape3d:
		collisionShape3d.shape = mesh.create_trimesh_shape()
