extends CharacterBody2D


@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar: ProgressBar = $HealthBar
@onready var atk_timer: Timer = $AtkTimer
@onready var can_atk: Timer = $CanAtk
@onready var atk_boxe: CollisionShape2D = $AtkBox/Atk
@onready var dying_timer: Timer = $DyingTimer

var health = 100
var is_atk = false
var player_in = false
var mc
var allow_atk = true
var is_dying = false
# Patrol
@export var patrol_point_1: Vector2
@export var patrol_point_2: Vector2
var SPEED = 100
var state = "patrol"
var target = null
var patrol_index = 0
var patrol_points = []
var atkbox_pos_def: Vector2




func _ready() -> void:
	patrol_points = [patrol_point_1, patrol_point_2]
	atkbox_pos_def = atk_boxe.position

func _physics_process(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		velocity.y = 0  # Prevent floating/jitter

	if state == "patrol":
		move_toward_point(patrol_points[patrol_index])
	elif state == "chase" and target:
		move_toward_point(target.global_position)

	move_and_slide()

	if is_atk:
		pass
	if is_dying:
		animated_sprite_2d.play("Hurt")
	else:
		animated_sprite_2d.play("Run")

func move_toward_point(point: Vector2) -> void:
	var dir = (point - global_position).normalized()
	velocity.x = dir.x * SPEED
	animated_sprite_2d.flip_h = velocity.x < 0
	if velocity.x <0:
		atk_boxe.position = atkbox_pos_def + Vector2(-14,0)
	else:
		atk_boxe.position = atkbox_pos_def
	if global_position.distance_to(point) < 21 and state == "patrol":
		patrol_index = (patrol_index + 1) % patrol_points.size()

func _on_enter_hitbox_area_entered(area: Area2D) -> void:
	if area.name == "SwordBox":
		health -= 20
		health_bar.value = health
		is_dying = true
		dying_timer.start(0.5)
		if health <= 0:
			die()
func die():
	call_deferred("queue_free")


func _on_atk_box_area_entered(area: Area2D) -> void:
	if area.get_parent().name == "MainCharacter":
		mc = area.get_parent()
		attack(mc,20)
		player_in = true
func attack(targete,dmg) -> void:
	if allow_atk:
		is_atk = true
		targete.take_damage(dmg)
		atk_timer.start(0.5)
		can_atk.start(1.5)
		allow_atk = false


func _on_atk_box_area_exited(area: Area2D) -> void:
	if area.get_parent().name == "MainCharacter":
		player_in = false


func _on_atk_timer_timeout() -> void:
	is_atk = false


func _on_can_atk_timeout() -> void:
	if player_in:
		allow_atk = true
		attack(mc,20)


func _on_player_detection_body_entered(body: Node2D) -> void:
	if body.name == "MainCharacter":
		state = "chase"
		target = body


func _on_player_detection_body_exited(body: Node2D) -> void:
	if body.name == "MainCharacter":
		state = "patrol"
		target = null


func _on_dying_timer_timeout() -> void:
	is_dying = false
