extends Node

const icicles_scene = preload("res://death.tscn")

const SPACING = 450.0
const SPAWN_AHEAD = 1500.0
const GAP_Y_MIN = 225.0
const GAP_Y_MAX = 375.0

var next_icicle_x = 900.0
var icicle_list = []
var scored_icicles = []

var score = 0
var game_over = false
var can_restart = false

@onready var player = $player
@onready var borders = $Borders
@onready var score_label = $UI/Score
@onready var message_label = $UI/MessageLabel
@onready var hearts_container = $UI/heart

func _ready() -> void:
	player.died.connect(_on_player_died)
	player.health_changed.connect(_on_player_health_changed)

func _process(delta: float) -> void:
	borders.position.x = player.position.x
	
	if player.started and not game_over:
		message_label.hide()
	
	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING
		
	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 995.0:
		icicle_list.pop_front().queue_free()
		
	if can_restart and Input.is_action_just_pressed("jump"):
		get_tree().reload_current_scene()
		
	for icicle in icicle_list:
		if not icicle in scored_icicles and icicle.position.x < player.position.x:
			scored_icicles.append(icicle)
			_on_scored()	
		
func spawn_icicles(x: float) -> void:
	var icicles = icicles_scene.instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	add_child(icicles)
	icicle_list.append(icicles)
	
func _on_scored() -> void:
	score += 1
	score_label.text = str(score)
	player.SPEED += 25

func _on_player_health_changed(new_health: int) -> void:
	var hearts = hearts_container.get_children()
	for i in range(hearts.size()):
		hearts[i].visible = i < new_health

func _on_player_died() -> void:
	game_over = true
	message_label.text = "oh no, the reindeer are not impressed :(\npress space to try again"
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	can_restart = true
