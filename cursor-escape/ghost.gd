extends Sprite2D

var trial = []
var delay = 120

func _ready():
	visible = false
	
func _physics_process(_delta):
	var mouse_pos = get_global_mouse_position()
	trial.append(mouse_pos)
	
	if trial.size() > delay:
		visible = true
		global_position = trial.pop_front()
		
		if global_position.distance_to(mouse_pos) < 30.0:
			get_tree().change_scene_to_file("res://menu.tscn")
