
extends StaticBody2D

@export var map_left: float = -560.0
@export var map_right: float = 1240.0
@export var map_top: float = -560.0
@export var map_bottom: float = 740.0

@export var wall_thickness: float = 40.0

func _ready() -> void:
	var center_x = (map_left + map_right) / 2.0
	var center_y = (map_top + map_bottom) / 2.0
	var width = map_right - map_left
	var height = map_bottom - map_top

	create_wall(Vector2(center_x, map_top), Vector2(width, wall_thickness))
	create_wall(Vector2(center_x, map_bottom), Vector2(width, wall_thickness))
	create_wall(Vector2(map_left, center_y), Vector2(wall_thickness, height))
	create_wall(Vector2(map_right, center_y), Vector2(wall_thickness, height))


func create_wall(wall_position: Vector2, wall_size: Vector2) -> void:
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()

	shape.size = wall_size
	collision.shape = shape
	collision.position = wall_position

	add_child(collision)
