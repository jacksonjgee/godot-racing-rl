extends Node2D

@export var map_size: Vector2 = Vector2(3000.0, 1500.0)

@export var road_width: float = 220.0
@export var border_width: float = 12.0
@export var segment_count: int = 96

@export var oval_center: Vector2 = Vector2(1500.0, 750.0)
@export var oval_radius_x: float = 1050.0
@export var oval_radius_y: float = 500.0

@export var grass_colour: Color = Color(0.06, 0.31, 0.11)
@export var road_colour: Color = Color(0.11, 0.11, 0.14)
@export var border_colour: Color = Color(0.9, 0.1, 0.08)


func _ready() -> void:
	create_track()


func create_track() -> void:
	var centre_points: PackedVector2Array = create_ellipse_points(
		oval_radius_x,
		oval_radius_y
	)

	var outer_points: PackedVector2Array = create_ellipse_points(
		oval_radius_x + road_width / 2.0,
		oval_radius_y + road_width / 2.0
	)

	var inner_points: PackedVector2Array = create_ellipse_points(
		oval_radius_x - road_width / 2.0,
		oval_radius_y - road_width / 2.0
	)

	create_grass()
	create_road(centre_points)
	create_collision_edge("OuterWall", outer_points)
	create_collision_edge("InnerWall", inner_points)


func create_ellipse_points(
	radius_x: float,
	radius_y: float
) -> PackedVector2Array:
	var points := PackedVector2Array()

	for index in range(segment_count):
		var angle: float = TAU * float(index) / float(segment_count)

		var point := Vector2(
			oval_center.x + cos(angle) * radius_x,
			oval_center.y + sin(angle) * radius_y
		)

		points.append(point)

	return points


func create_grass() -> void:
	var grass := Polygon2D.new()
	grass.name = "Grass"

	grass.polygon = PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(map_size.x, 0.0),
		Vector2(map_size.x, map_size.y),
		Vector2(0.0, map_size.y),
	])

	grass.color = grass_colour
	grass.z_index = -3

	add_child(grass)


func create_road(
	centre_points: PackedVector2Array
) -> void:
	var border := Line2D.new()
	border.name = "RoadBorder"
	border.points = centre_points
	border.width = road_width + border_width * 2.0
	border.default_color = border_colour
	border.closed = true
	border.joint_mode = Line2D.LINE_JOINT_ROUND
	border.begin_cap_mode = Line2D.LINE_CAP_ROUND
	border.end_cap_mode = Line2D.LINE_CAP_ROUND
	border.z_index = -2
	add_child(border)

	var road := Line2D.new()
	road.name = "Road"
	road.points = centre_points
	road.width = road_width
	road.default_color = road_colour
	road.closed = true
	road.joint_mode = Line2D.LINE_JOINT_ROUND
	road.begin_cap_mode = Line2D.LINE_CAP_ROUND
	road.end_cap_mode = Line2D.LINE_CAP_ROUND
	road.z_index = -1
	add_child(road)


func create_collision_edge(
	wall_name: String,
	points: PackedVector2Array
) -> void:
	var wall := StaticBody2D.new()
	wall.name = wall_name
	add_child(wall)

	var collision_shape := CollisionShape2D.new()
	collision_shape.name = "CollisionShape2D"

	var concave_shape := ConcavePolygonShape2D.new()
	concave_shape.segments = points_to_segments(points)

	collision_shape.shape = concave_shape
	wall.add_child(collision_shape)


func points_to_segments(
	points: PackedVector2Array
) -> PackedVector2Array:
	var segments := PackedVector2Array()

	for index in range(points.size()):
		var next_index: int = (index + 1) % points.size()

		segments.append(points[index])
		segments.append(points[next_index])

	return segments
