extends Node
class_name Utilities

static func calculate_area(mesh_vertices: PackedVector2Array) -> float:
	var result : float = 0.0
	var num_vertices : int = mesh_vertices.size()
	
	for q: int in range(num_vertices):
		var p : int = (q - 1 + num_vertices) % num_vertices
		result += mesh_vertices[q].cross(mesh_vertices[p])
	
	return result * 0.5

static func calculate_center(mesh_vertices: PackedVector2Array) -> Vector2:
	var centroid : Vector2 = Vector2()
	var area : float = calculate_area(mesh_vertices)
	var num_vertices : int = mesh_vertices.size()
	var factor : float = 0.0

	for q: int in range(num_vertices):
		var p : int = (q - 1 + num_vertices) % num_vertices
		factor = mesh_vertices[q].cross(mesh_vertices[p])
		centroid += (mesh_vertices[q] + mesh_vertices[p]) * factor

	centroid /= (6.0 * area)
	return centroid.abs()

static func get_length(points: PackedVector2Array) -> float:
	var result : float = 0.0
	for i: int in len(points):
		if i != len(points) - 1:
			result += (points[i] - points[i + 1]).length()
	return result

enum types {
	CLIP,
	MERGE
}

static func change_poly(col1: CollisionPolygon2D,col2: CollisionPolygon2D,type: types = types.CLIP) -> PackedVector2Array:
	if !col1.polygon || !col2.polygon: return []
	
	var offest_poly : PackedVector2Array = []
	var res : Array[PackedVector2Array] = []
	var poly : PackedVector2Array = col2.polygon
	
	offest_poly = col2.global_transform * poly
	
	if type == types.MERGE:
		res = Geometry2D.merge_polygons(col1.polygon,offest_poly)
	elif type == types.CLIP:
		res = Geometry2D.clip_polygons(col1.polygon,offest_poly)
	else:
		printt("There is no Change Poly Type in :")
		return []
	
	if len(res) > 0:
		#shape.polygon = res[0]
		return res[0]
	else:
		return []
	#if len(res) > 1:
		
		#var j = 1
		#var len_res = len(res)
#
		#
		#while j<len_res:
			#var mini_static_body = mini_static_body_scene.instantiate() as StaticBody2D
			#get_parent().add_child(mini_static_body)
			#mini_static_body.get_node("Shape").polygon = res[j]
			#mini_static_body.get_node("Surface").points = res[j]
			#mini_static_body.get_node("Collision").set_deferred("polygon",res[j])
			#j += 1
	#call_deferred("is_dead")
	#call_deferred("queue_free")

static func is_node_from(node: Node,scene: PackedScene) -> bool:
	return true if node.scene_file_path == scene.resource_path else false

static func is_inside_area(c:StringName,area: Area2D) -> bool:
	if area && area.monitoring:
		match c:
			"Blob": return area.get_overlapping_areas().any(func(a: Area2D)->bool:return a is Blob)
			"Enemy": return area.get_overlapping_areas().any(func(a: Area2D)->bool:return a is Enemy)
			_: printerr("Class not found");return false
	else:
		printt(c,area)
		printerr("Invalid Area");return false

static func create_timer(wait_time:float=1.0,one_shot:bool=false,autostart:bool=false) -> Timer:
	var timer : Timer = Timer.new()
	timer.one_shot = one_shot
	timer.wait_time = wait_time
	timer.autostart = autostart
	return timer
