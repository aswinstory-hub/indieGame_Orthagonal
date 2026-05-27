# tool is used to see code-made changes in the editor
@tool
extends MeshInstance3D

# Declare variables
var mesh_data :Array = []
var vertex :PackedVector3Array
var index :PackedInt32Array
var normal :PackedVector3Array


func _ready() -> void:
	mesh_data.resize(ArrayMesh.ARRAY_MAX)
	
	generate_mesh()
	
	render_mesh()


func generate_mesh() -> void:
	
	vertex = PackedVector3Array(
		[
			Vector3(0, 0, 0),
			Vector3(1, 0, 0),
			Vector3(1, 1, 0),
			Vector3(0, 1, 0),
			Vector3(0, 0, 1),
			Vector3(1, 0, 1),
			Vector3(1, 1, 1),
			Vector3(0, 1, 1),
		]
	)
	
	index = PackedInt32Array(
		[
			1, 2, 0,
			2, 3, 0,
			2, 1, 5,
			5, 6, 2,
			6, 5, 4,
			4, 7, 6,
			7, 4, 0,
			0, 3, 7,
			7, 3, 2,
			2, 6, 7, 
		]
	)
	
	normal = PackedVector3Array(
		[
			Vector3.FORWARD,
			Vector3.FORWARD,
			Vector3.FORWARD,
			Vector3.FORWARD,
			Vector3.FORWARD,
			Vector3.FORWARD,
			Vector3.FORWARD,
			Vector3.FORWARD,
		]
	)


func render_mesh() -> void:
	mesh_data[ArrayMesh.ARRAY_VERTEX] = vertex
	mesh_data[ArrayMesh.ARRAY_INDEX] = index 
	mesh_data[ArrayMesh.ARRAY_NORMAL] = normal
	
	
	mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh_data)
