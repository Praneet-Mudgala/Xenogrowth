extends CharacterBody2D

enum PlayerMode {
	CHOOSING,
	MOVING,
	ATTACKING,
	ENEMY_TURN
}

const MOVE_DURATION: float = 0.12
const ROTATION_STEP: float = PI / 4.0
const MAX_HEALTH: int = 5
const STARTING_ACTIONS: int = 2

@export var tile_map: TileMapLayer

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hud = get_node("../HUD")

var mode: PlayerMode = PlayerMode.CHOOSING
var health: int = MAX_HEALTH
var biomass: int = 0
var actions_remaining: int = STARTING_ACTIONS
var mutation_count: int = 0
var is_moving: bool = false
var facing_angle: float = 0.0
var has_water_mutation: bool = false




func _ready() -> void:
	hud.move_requested.connect(start_move_mode)
	hud.attack_requested.connect(start_attack_mode)
	hud.heal_requested.connect(heal)
	hud.mutate_requested.connect(start_mutate_mode)
	
	sprite.animation_finished.connect(_on_animation_finished)
	
	call_deferred("update_hud")




func _process(_delta: float) -> void:
	if is_moving:
		return
	
	if Input.is_action_just_pressed("ui_cancel"):
		if mode != PlayerMode.CHOOSING:
			mode = PlayerMode.CHOOSING
			update_hud()
			return
	
	if mode != PlayerMode.MOVING and mode != PlayerMode.ATTACKING:
		return
	
	if Input.is_action_just_pressed("move_right"):
		rotate_facing(1)
	elif Input.is_action_just_pressed("move_left"):
		rotate_facing(-1)
	elif Input.is_action_just_pressed("move_down"):
		face_cardinal_direction(4)
	elif Input.is_action_just_pressed("move_up"):
		face_cardinal_direction(0)
	
	if Input.is_action_just_pressed("confirm_move"):
		if mode == PlayerMode.MOVING:
			move_one_tile()
		elif mode == PlayerMode.ATTACKING:
			attack()




func rotate_facing(step: int) -> void:
	facing_angle += ROTATION_STEP * step
	facing_angle = wrapf(facing_angle, 0.0, TAU)
	
	update_sprite_rotation()




func face_cardinal_direction(direction_index: int) -> void:
	facing_angle = direction_index * ROTATION_STEP
	
	update_sprite_rotation()




func update_sprite_rotation() -> void:
	sprite.rotation = facing_angle




func move_one_tile() -> void:
	if is_moving or tile_map == null:
		return
	
	var direction_vector := Vector2.UP.rotated(facing_angle)
	
	var direction := Vector2i(
		roundi(direction_vector.x),
		roundi(direction_vector.y)
	)
	
	var target_position := global_position + Vector2(direction) * 32.0
	
	if not can_enter_world_position(target_position):
		return
	
	if direction.x != 0 and direction.y != 0:
		var horizontal_position := global_position + Vector2(direction.x * 32, 0)
		var vertical_position := global_position + Vector2(0, direction.y * 32)
		
		if not can_enter_world_position(horizontal_position) and not can_enter_world_position(vertical_position):
			return
	
	is_moving = true
	
	play_animation("Walk")
	
	var tween := create_tween()
	
	tween.tween_property(
		self,
		"global_position",
		target_position,
		MOVE_DURATION
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	await tween.finished
	
	var new_tile_map = get_parent().get_tile_map_at_world_position(global_position)
	
	if new_tile_map != null:
		tile_map = new_tile_map
	
	get_parent().update_room_generation(global_position)
	
	play_animation("Idle")
	
	is_moving = false
	
	finish_action()




func can_enter_world_position(world_position: Vector2) -> bool:
	var terrain_type: String = get_parent().get_terrain_type_at(world_position)
	
	match terrain_type:
		"Ground":
			return true
		"Blocked":
			return false
		"Water":
			return has_water_mutation
		_:
			return false




func can_enter_cell(cell: Vector2i) -> bool:
	var tile_data := tile_map.get_cell_tile_data(cell)
	
	if tile_data == null:
		return false
	
	var terrain_type: String = tile_data.get_custom_data("terrain_type")
	
	match terrain_type:
		"Ground":
			return true
		"Blocked":
			return false
		"Water":
			return has_water_mutation
		_:
			return false



func attack() -> void:
	if mode != PlayerMode.ATTACKING:
		return
	
	if tile_map == null:
		return
	
	var direction_vector := Vector2.UP.rotated(facing_angle)
	
	var direction := Vector2i(
		roundi(direction_vector.x),
		roundi(direction_vector.y)
	)
	
	var current_cell := tile_map.local_to_map(
		tile_map.to_local(global_position)
	)
	
	var target_cell := current_cell + direction
	
	var hit_enemy := false
	
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
		
		var enemy_cell := tile_map.local_to_map(
			tile_map.to_local(enemy.global_position)
		)
		
		if enemy_cell == target_cell:
			enemy.enemy_take_damage(1)
			hit_enemy = true
			print("Hit enemy!")
			break
	
	if not hit_enemy:
		print("Attack missed!")
	
	play_animation("Attack")
	
	finish_action()




func play_animation(animation_name: String) -> void:
	if sprite.sprite_frames == null:
		return
	if sprite.sprite_frames.has_animation(animation_name):
		sprite.play(animation_name)




func heal() -> void:
	if mode != PlayerMode.CHOOSING:
		return
	
	if biomass < 10:
		print("Not enough biomass to heal!")
		return
	
	if health >= MAX_HEALTH:
		print("Health is already full.")
		return
	
	biomass -= 10
	health += 1
	
	print("Healed one heart!")
	
	finish_action()



func finish_action() -> void:
	actions_remaining -= 1
	mode = PlayerMode.CHOOSING
	
	if actions_remaining <= 0:
		end_player_turn()
	else:
		update_hud()




func start_move_mode() -> void:
	if mode != PlayerMode.CHOOSING:
		return
	
	mode = PlayerMode.MOVING
	update_hud()




func start_attack_mode() -> void:
	if mode != PlayerMode.CHOOSING:
		return
	
	mode = PlayerMode.ATTACKING
	update_hud()




func start_mutate_mode() -> void:
	if mode != PlayerMode.CHOOSING:
		return
	
	print("Add mutation menu here!")




func end_player_turn() -> void:
	mode = PlayerMode.ENEMY_TURN
	
	update_hud()
	
	print("Enemy turn started!")
	
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy):
			await enemy.take_turn()
	
	actions_remaining = STARTING_ACTIONS
	mode = PlayerMode.CHOOSING
	
	print("Player turn started!")
	
	update_hud()




func calculate_mutation_cost() -> int:
	@warning_ignore("integer_division")
	return 25 + (mutation_count / 2) * 5




func update_hud() -> void:
	var mode_text = "Choosing"
	
	match mode:
		PlayerMode.MOVING:
			mode_text = "Movement"
		PlayerMode.ATTACKING:
			mode_text = "Attacking"
		PlayerMode.CHOOSING:
			mode_text = "Choosing"
		PlayerMode.ENEMY_TURN:
			mode_text = "Enemy's turn"
	
	hud.update_status(
		health,
		MAX_HEALTH,
		biomass,
		actions_remaining,
		calculate_mutation_cost(),
		mode_text
	)




func _on_animation_finished() -> void:
	if sprite.animation == "Attack" or sprite.animation == "Damage":
		sprite.play("Idle")




func take_damage(amount: int) -> void:
	if health <= 0:
		return
	
	health = max(health - amount, 0)
	
	print("Ouch! You took ", amount, " damage! Health: ", health, "/", MAX_HEALTH)
	
	if health > 0:
		if sprite.sprite_frames.has_animation("Damage"):
			play_animation("Damage")
		
		update_hud()
	
	else:
		print("You were killed!")
		
		get_tree().change_scene_to_file("res://scenes/death_screen.tscn")




func add_biomass(amount: int) -> void:
	biomass += amount
	
	print("Collected ", amount, "biomass! Total: ", biomass)
	
	update_hud()
