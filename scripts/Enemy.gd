extends CharacterBody2D

signal died

@export var speed: float = 150.0
@export var max_health: int = 50
@export var attack_damage: int = 10
@export var detection_range: float = 400.0
@export var attack_range: float = 80.0

var health: int
var target: Node2D = null
var attack_cooldown: float = 0.0
var is_attacking: bool = false

@onready var sprite: Polygon2D = $Sprite
@onready var health_bar: ProgressBar = $HealthBar
@onready var attack_area: Area2D = $AttackArea

func _ready() -> void:
	health = max_health
	health_bar.max_value = max_health
	health_bar.value = health
	attack_area.body_entered.connect(_on_attack_hit)
	
	await get_tree().create_timer(0.5).timeout
	find_target()

func _physics_process(delta: float) -> void:
	attack_cooldown = max(0, attack_cooldown - delta)
	
	if target == null or not is_instance_valid(target):
		find_target()
		return
	
	var distance = global_position.distance_to(target.global_position)
	
	if distance > attack_range:
		var direction = (target.global_position - global_position).normalized()
		velocity = direction * speed
		sprite.flip_horizontal = direction.x < 0
		attack_area.position.x = 35 if direction.x > 0 else -35
	else:
		velocity = Vector2.ZERO
		if attack_cooldown <= 0 and not is_attacking:
			attack()
	
	move_and_slide()

func find_target() -> void:
	var players = get_tree().get_nodes_in_group("players")
	if not players.is_empty():
		var closest = players[0]
		var closest_dist = global_position.distance_to(closest.global_position)
		for player in players:
			var dist = global_position.distance_to(player.global_position)
			if dist < closest_dist and dist < detection_range:
				closest = player
				closest_dist = dist
		if closest_dist < detection_range:
			target = closest

func attack() -> void:
	is_attacking = true
	attack_cooldown = 1.5
	
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.2, 1.2), 0.1)
	tween.tween_property(sprite, "scale", Vector2(1, 1), 0.1)
	
	await get_tree().create_timer(0.2).timeout
	
	for body in attack_area.get_overlapping_bodies():
		if body.has_method("take_damage"):
			body.take_damage(attack_damage)
	
	await get_tree().create_timer(0.3).timeout
	is_attacking = false

func take_damage(amount: int) -> void:
	health -= amount
	health_bar.value = health
	
	sprite.modulate = Color(1, 1, 0.3)
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color(1, 1, 1), 0.2)
	
	if health <= 0:
		die()

func die() -> void:
	emit_signal("died")
	var game = get_tree().current_scene
	if game.has_method("add_score"):
		game.add_score(100)
	
	var tween = create_tween()
	tween.tween_property(sprite, "modulate:a", 0, 0.5)
	tween.tween_callback(queue_free)

func _on_attack_hit(body: Node2D) -> void:
	if body.has_method("take_damage") and is_attacking:
		body.take_damage(attack_damage)
