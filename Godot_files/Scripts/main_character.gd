extends CharacterBody2D


const SPEED = 150
const JUMP_VELOCITY = -300.0
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
var was_on_floor: bool = false
@onready var hitbox: CollisionShape2D = $TakeDmg/Hitbox

@onready var roll_timer: Timer = $RollTimer
@onready var roll_pause: Timer = $RollPause
@onready var atk_timer: Timer = $AtkTimer
@onready var sword_box: CollisionShape2D = $SwordBox/CollisionShape2D
var health := 80
@onready var health_bar: TextureProgressBar = $HealthBar
@onready var death_pause: Timer = $DeathPause
@onready var timer_heals: Timer = $TimerHeals

#Rolling
var is_rolling = false
var roll_speed = 400.0
var roll_direction = Vector2.ZERO
var rolled_distance = 0.0
var can_roll = true
#Attacking
var can_attack = true
var is_attacking = false
var hitbox_default_pos: Vector2
#dmg
var is_taking_dmg = false
@onready var hurt_timer: Timer = $HurtTimer


# ladders
var is_climbing = false
var flip_key
var ladder_entry_direction = 1  # 1 = right, -1 = left
var has_healed = false
# level 1
@export var reset_jump := false
@export var reset_atk := false
@export var reset_left := false
@export var reset_stand := false

var idle_timer
var max_idle_time = 0.5
func _ready() -> void:
	hitbox_default_pos = hitbox.position
	sword_box.disabled = true
	velocity.x = 1
	
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor() and not is_climbing:
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("MoveLeft") and reset_left:
		get_tree().reload_current_scene()
	if reset_stand:
		if abs(velocity.x) < 0.1:
			idle_timer += delta
		else:
			idle_timer = 0
		
		if idle_timer >= max_idle_time:
			idle_timer = 0
			take_damage(20)
	# Handle jump.
	if Input.is_action_just_pressed("Jump") and is_on_floor() and not is_rolling:
		velocity.y = JUMP_VELOCITY
		if reset_jump:
			get_tree().reload_current_scene()

	#Handle Roll
	if Input.is_action_just_pressed("Roll") and can_roll and not is_rolling:
		start_roll()
	if is_rolling:
		velocity.x = roll_direction.x * roll_speed
		var input_dir := Input.get_axis("MoveLeft", "MoveRight")
		if input_dir !=0:
			roll_direction.x = input_dir
		

	

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	
	
	var direction := Input.get_axis("MoveLeft", "MoveRight")
	flip_key = direction
	if direction > 0 and not is_climbing:
		animated_sprite.flip_h = false
	elif direction < 0 and not is_climbing:
		animated_sprite.flip_h = true
	
	#Play other animations
	#Handle Attack
	if Input.is_action_just_pressed("BasicAttack") and reset_atk:
		get_tree().reload_current_scene()
		
	if Input.is_action_just_pressed("BasicAttack") and not is_rolling and not is_attacking and can_attack:
		can_attack = false
		is_attacking = true
		atk_timer.start(0.5)
		animated_sprite.play("Attack")
		sword_box.disabled = false
	if is_attacking:
		if animated_sprite.flip_h:
			hitbox.position = hitbox_default_pos + Vector2(12,0)
		else:
			hitbox.position = hitbox_default_pos + Vector2(-12,0)
	else:
		hitbox.position = hitbox_default_pos
	if animated_sprite.flip_h:
		sword_box.position.x = -abs(sword_box.position.x)
	else:
		sword_box.position.x = abs(sword_box.position.x)
	
	if Input.is_action_just_pressed("heal") and not has_healed:
		health += 10
		take_damage(0)
		has_healed = true
		timer_heals.start(5)
		
	
	if is_on_floor():
		if is_rolling:
			animated_sprite.play("Rolling")
		elif is_attacking:
			pass
		elif is_taking_dmg:
			animated_sprite.play("Hurt")
		elif direction == 0:
			animated_sprite.play("Idle")
		else:
			animated_sprite.play("Run")
	else:
		if not is_attacking:
			animated_sprite.play("Falling")
	if is_on_floor() and not was_on_floor:
		animated_sprite.play("Landing")
		
	
	if direction and not is_climbing:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	if is_climbing:
		climb()
	if is_inside_tree():
		move_and_slide()
	
	was_on_floor = is_on_floor()

func start_roll():
	is_rolling = true
	can_roll = false
	hitbox.disabled = true

	roll_direction = Vector2(Input.get_axis("MoveLeft", "MoveRight"), 0)
	
	if roll_direction == Vector2.ZERO:
		roll_direction = Vector2.RIGHT if not animated_sprite.flip_h else Vector2.LEFT

	roll_timer.start(0.5)  # roll time thing
	roll_pause.start(1.0)   # 1s cooldown

func _on_roll_pause_timeout() -> void:
	can_roll = true


func _on_roll_timer_timeout() -> void:
	is_rolling = false
	hitbox.disabled = false
func climb():
	is_climbing = true

	if Input.is_action_pressed("MoveRight"):
		if ladder_entry_direction  > 0:
			velocity.y = -150
		else:
			velocity.y = 150
	elif Input.is_action_pressed("MoveLeft"):
		if ladder_entry_direction  < 0:
			velocity.y = -150
		else:
			velocity.y = 150
	else:
		velocity.y = 0
	
	
func stop_climb():
	is_climbing = false
	
func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite.animation == "Attack":
		is_attacking = false
		sword_box.disabled = true

func _on_atk_timer_timeout() -> void:
	can_attack = true

func take_damage(amount):
	health -= amount
	health_bar.value = health
	is_taking_dmg = true
	hurt_timer.start(0.9)
	if health <= 0:
		death_pause.start(1)
	


func _on_hurt_timer_timeout() -> void:
	is_taking_dmg = false


func _on_death_pause_timeout() -> void:
	get_tree().call_deferred("reload_current_scene")


func _on_timer_heals_timeout() -> void:
	has_healed = false
