extends Node2D

@onready var ghost = $Ghost
@onready var start_box = $Start
@onready var goal_box = $Goal
@onready var info = $Info

var running = false
var run = []
var ghost_run = []
var frame = 0
var level = 1

func _ready():
	ghost.hide()
	info.text = "Click green to start"

func _physics_process(_delta):
	var mouse = get_global_mouse_position()
	var on_start = start_box.get_global_rect().has_point(mouse)
	
	if not running:
		if on_start and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			running = true
			info.text = "GO!"
			run.clear()
			frame = 0
		return
		
	run.append(mouse)
	if frame < ghost_run.size():
		ghost.show()
		ghost.global_position = ghost_run[frame]
	frame += 1
	
	if ghost.visible and not on_start and ghost.global_position.distance_to(mouse) < 30.0:
		running = false
		ghost.hide()
		info.text = "CAUGHT! Click green"
	elif goal_box.get_global_rect().has_point(mouse):
		running = false
		ghost.hide()
		ghost_run = run.duplicate()
		level += 1
		
		var temp = start_box.position
		start_box.position = goal_box.position
		goal_box.position = temp
		info.text = "Level " + str(level) + ", click green"
