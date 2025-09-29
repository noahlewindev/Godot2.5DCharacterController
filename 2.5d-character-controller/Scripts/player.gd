extends CharacterBody3D

@export var SPEED :float =  3.0
@onready var playerSprite :AnimatedSprite3D = $PlayerSprite
@export var isInAnimation :bool = false
@onready var canDoubleJump :bool = true
@export var gravity :float = 12.0
@export var jumpForce :float = 7.0
@export var mouse_sens :float = 0.5
func _ready() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Engine.max_fps = 144
func _process(delta: float) -> void:
	Animate()
func _physics_process(delta: float) -> void:
	Movement()
	Gravity(delta)
	move_and_slide()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotation_degrees.y = lerp(rotation_degrees.y, rotation_degrees.y - event.relative.x * mouse_sens, 0.25)
	
	if event.is_action_pressed("jump"):
		if is_on_floor() && !isInAnimation:
			Jump()
		if !is_on_floor() && !isInAnimation && canDoubleJump:
			DoubleJump()
	if event.is_action_pressed("melee") && !isInAnimation:
		Melee()
	if event.is_action_pressed("shoot") && !isInAnimation:
		Shoot()
func Animate() -> void:
	if isInAnimation:
		return

	if isMoving:
		playerSprite.play("move")
	else:
		playerSprite.play("idle")

func Jump() -> void:
	isInAnimation = true
	playerSprite.play("jump")
	velocity.y = jumpForce
	await get_tree().create_timer(.25).timeout
	canDoubleJump = true
	isInAnimation = false
func DoubleJump() -> void:
	isInAnimation = true
	playerSprite.play("doublejump")
	velocity.y = jumpForce * 2
	canDoubleJump = false
	await get_tree().create_timer(.375).timeout
	isInAnimation = false

@onready var meleeHitbox :Area3D = $MeleeHitbox
func Melee() -> void:
	isInAnimation = true
	playerSprite.play("hammer")
	meleeHitbox.monitoring = true
	await get_tree().create_timer(.4).timeout
	meleeHitbox.monitoring = false
	isInAnimation = false
@onready var shootRaycast :RayCast3D = $ShootRay
func Shoot() -> void:
	isInAnimation = true
	playerSprite.play("shoot")
	await get_tree().create_timer(.25).timeout
	if shootRaycast.is_colliding():
		shootRaycast.get_collider().TakeDamage()
	await get_tree().create_timer(.25).timeout
	isInAnimation = false

var input_direction :Vector2
var current_direction :Vector3
var isMoving : bool = false

func Movement() -> void:
	input_direction = Input.get_vector("move_left","move_right","move_forward","move_backward")
	current_direction = (transform.basis * Vector3(input_direction.x / 2, 0, input_direction.y)).normalized()
	if current_direction:
		isMoving = true
		velocity.x = lerpf(velocity.x, current_direction.x * SPEED, 0.25)
		velocity.z = lerpf(velocity.z, current_direction.z * SPEED, 0.25)
	else:
		isMoving = false
		velocity.x = lerpf(velocity.x, 0.0, 0.25)
		velocity.z = lerpf(velocity.z, 0.0, 0.25)

func Gravity(delta) -> void:
	if !is_on_floor():
		velocity.y -= gravity * delta


func _on_melee_hitbox_body_entered(body: Node3D) -> void:
	body.TakeDamage()
