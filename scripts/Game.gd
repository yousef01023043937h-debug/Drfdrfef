extends Node2D

var score: int = 0
var is_paused: bool = false

@onready var health_bar: ProgressBar = $UI/HealthBar
@onready var health_label: Label = $UI/HealthLabel
@onready var score_label: Label = $UI/ScoreLabel
@onready var pause_menu: Control = $UI/PauseMenu
@onready var player: CharacterBody2D = $Player

func _ready() -> void:
	$UI/PauseMenu/ResumeButton.pressed.connect(_on_resume_pressed)
	$UI/PauseMenu/MainMenuButton.pressed.connect(_on_main_menu_pressed)
	player.health_changed.connect(_on_player_health_changed)
	player.died.connect(_on_player_died)
	update_score()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		toggle_pause()

func toggle_pause() -> void:
	is_paused = not is_paused
	pause_menu.visible = is_paused
	get_tree().paused = is_paused

func _on_resume_pressed() -> void:
	toggle_pause()

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_player_health_changed(current: int, maximum: int) -> void:
	health_bar.max_value = maximum
	health_bar.value = current
	health_label.text = "HP: %d/%d" % [current, maximum]

func _on_player_died() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func add_score(points: int) -> void:
	score += points
	update_score()

func update_score() -> void:
	score_label.text = "Score: %d" % score

func _on_enemy_died() -> void:
	add_score(100)
