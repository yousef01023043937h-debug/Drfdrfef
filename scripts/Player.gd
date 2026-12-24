extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal died

@export var speed: float = 300.0
@export var max_health: int = 100
@export var attack_damage: int = 25
@export var dodge_distance: float = 150.0
@export var dodge_duration: float = 0.2

var health: int
var is_attacking: bool = false
var is_dodging: bool = false
var facing_right: bool = true
var attack_cooldown: float = 0.0
var dodge_cooldown: float = 0.0

@onready var sprite: Polygon2D = $Sprite
@onready var health_bar: ProgressBar = $HealthBar
@onready var attack_area: Area2D = $AttackArea

func _ready() -> void:
	add_to_group("players")
	health = max_health
	health_bar.max_value = max_health
	health_bar.value = health
	attack_area.body_entered.connect(_on_attack_hit)
	emit_signal("health_changed", health, max_health)

func _physics_process(delta: float) -> void:
	attack_cooldown = max(0, attack_cooldown - delta)
	dodge_cooldown = max(0, dodge_cooldown - delta)
	
	if is_dodging:
		return
	
	var input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	if input_dir:
		velocity = input_dir * speed
		if input_dir.x != 0:
			facing_right = input_dir.x > 0
			sprite.flip_horizontal = not facing_right
			attack_area.position.x = 40 if facing_right else -40
	else:
		velocity = Vector2.ZERO
	
	move_and_slide()
	
	if Input.is_action_just_pressed("attack") and attack_cooldown <= 0:
		attack()
	
	if Input.is_action_just_pressed("dodge") and dodge_cooldown <= 0:
		dodge()

func attack() -> void:
	is_attacking = true
	attack_cooldown = 0.5
	
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.3, 1.3), 0.1)
	tween.tween_property(sprite, "scale", Vector2(1, 1), 0.1)
	
	await get_tree().create_timer(0.1).timeout
	check_attack_hits()
	
	await get_tree().create_timer(0.4).timeout
	is_attacking = false

func check_attack_hits() -> void:
	for body in attack_area.get_overlapping_bodies():
		if body.has_method("take_damage"):
			body.take_damage(attack_damage)
			body.get_parent().add_score(10) if body.get_parent().has_method("add_score") else null

func dodge() -> void:
	is_dodging = true
	dodge_cooldown = 1.0
	
	var dodge_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if dodge_dir == Vector2.ZERO:
		dodge_dir = Vector2(1 if facing_right else -1, 0)
	
	var tween = create_tween()
	tween.tween_property(self, "position", position + dodge_dir.normalized() * dodge_distance, dodge_duration)
	tween.tween_callback(func(): is_dodging = false)
	
	sprite.modulate.a = 0.5
	await get_tree().create_timer(dodge_duration).timeout
	sprite.modulate.a = 1.0

func take_damage(amount: int) -> void:
	if is_dodging:
		return
	
	health -= amount
	health_bar.value = health
	emit_signal("health_changed", health, max_health)
	
	sprite.modulate = Color(1, 0.3, 0.3)
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color(1, 1, 1), 0.2)
	
	if health <= 0:
		die()

func die() -> void:
	emit_signal("died")
	var tween = create_tween()
	tween.tween_property(sprite, "modulate:a", 0, 0.5)
	tween.tween_callback(queue_free)

func _on_attack_hit(body: Node2D) -> void:
	if body.has_method("take_damage") and is_attacking:
		body.take_damage(attack_damage)
