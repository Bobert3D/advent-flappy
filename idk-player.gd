extends CharacterBody2D

signal died
signal health_changed(new_health: int)

var SPEED = 250.0
const GRAVITY = 1500.0
const FLAP_STRENGTH = -500.0

var started = false
var alive = true
var health: int = 3
var invincible: bool = false

@onready var flap_sound: AudioStreamPlayer = $flap
@onready var die_sound: AudioStreamPlayer = $die
@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _physics_process(delta: float) -> void:
	if not alive:
		return
		
	if Input.is_action_just_pressed("jump"):
		velocity.y = FLAP_STRENGTH
		started = true
		flap_sound.play()
		anim_sprite.play("fly")
		
	if not started:
		return
		
	velocity.x = SPEED
	velocity.y += GRAVITY * delta
	move_and_slide()
	
	if get_slide_collision_count() > 0 and not invincible:
		take_damage()

func take_damage() -> void:
	health -= 1
	health_changed.emit(health)
	
	if health <= 0:
		die()
	else:
		velocity.y = FLAP_STRENGTH * 0.8
		invincible = true
		modulate.a = 0.5
		await get_tree().create_timer(1.0).timeout
		invincible = false
		modulate.a = 1.0

func die() -> void:
	alive = false
	anim_sprite.play("death")
	die_sound.play()
	await anim_sprite.animation_finished
	died.emit()
