extends CharacterBody2D

const MAX_HEALTH: int = 2
const STARTING_ACTIONS: int = 2
const MOVE_DURATION: float = 0.12
const ROTATION_STEP: float = PI / 4.0
const BIOMASS_DROP: int = 5

@export var tile_map: TileMapLayer
@export var player: CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_label: Label = $HealthLabel

var health: int = MAX_HEALTH
var actions_remaining: int = STARTING_ACTIONS
var is_acting: bool = false
var facing_angle: float = 0.0




func _ready() -> void:
	add_to_group("enemies")
	
	health = MAX_HEALTH
	actions_remaining = STARTING_ACTIONS
	
	sprite.play("Idle")
	
	update_health_label()




func enemy_take_damage(amount: int) -> void:
	if health <= 0:
		return
	
	health -= amount
	health = max(health, 0)
	
	update_health_label()
	
	print("Enemy took", amount, " damage. Health: ", health, "/", MAX_HEALTH)
	
	if health <= 0:
		die()
		return
	
	sprite.play("Damage")




func heal() -> void:
	if health >= MAX_HEALTH:
		return
	
	health = min(health + 1, MAX_HEALTH)
	
	print("Enemy healed. Health: ", health, "/", MAX_HEALTH)




func die() -> void:
	print("Enemy was killed!")
	
	if is_instance_valid(player):
		player.add_biomass(BIOMASS_DROP)
	
	queue_free()




func play_animation(animation_name: String) -> void:
	if sprite.sprite_frames == null:
		return
	if sprite.sprite_frames.has_animation(animation_name):
		sprite.play(animation_name)




func _on_animation_finished() -> void:
	if sprite.animation == "Attack" or sprite.animation == "Damage":
		sprite.play("Idle")

func _on_animated_sprite_2d_animation_finished() -> void:
	pass # Replace with function body.




func move_to_cell(target_cell: Vector2i) -> void:
	if is_acting or tile_map == null:
		return
	
	var current_cell := tile_map.local_to_map(
		tile_map.to_local(global_position)
	)
	
	if target_cell == current_cell:
		return
	
	var difference := target_cell - current_cell
	
	if abs(difference.x) > 1 or abs(difference.y) > 1:
		return
	
	if not is_cell_available(target_cell):
		return
	
	if difference.x != 0 and difference.y != 0:
		var horizontal_cell := current_cell + Vector2i(difference.x, 0)
		var vertical_cell := current_cell + Vector2i(0, difference.y)
		
		if not can_enter_cell(horizontal_cell) and not can_enter_cell(vertical_cell):
			return
	
	var target_position := tile_map.to_global(
		tile_map.map_to_local(target_cell)
	)
	
	is_acting = true
	
	facing_angle = Vector2(target_cell - current_cell).angle() + PI / 2.0
	
	sprite.rotation = facing_angle
	
	play_animation("Walk")
	
	var tween := create_tween()
	
	tween.tween_property(
		self,
		"global_position",
		target_position,
		MOVE_DURATION
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	await tween.finished
	
	play_animation("Idle")
	
	is_acting = false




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
			return false
		_:
			return false




func take_turn() -> void:
	print("enemy diagnostic started")
	print(health)
	print(player)
	print(tile_map)
	
	
	if health <= 0 or player == null or tile_map == null:
		print("diagnostic failed")
		return
	
	actions_remaining = STARTING_ACTIONS
	
	print("Enemy turn started!")
	
	while actions_remaining > 0 and health > 0:
		if not is_instance_valid(player) or player.health <= 0:
			break
		
		if is_player_in_range():
			print("Enemy attacks!")
			await attack_player()
		elif health < MAX_HEALTH:
			print("Enemy heals!")
			heal()
		else:
			print("Enemy moves towards the player!")
			await move_toward_player()
		
		actions_remaining -= 1
		
	
	play_animation("Idle")
	
	is_acting = false
	
	print("Enemy turn finished!")


func is_player_in_range() -> bool:
	if player == null or tile_map == null:
		return false
	
	var enemy_cell := tile_map.local_to_map(
		tile_map.to_local(global_position)
	)
	
	var player_cell := tile_map.local_to_map(
		tile_map.to_local(player.global_position)
	)
	
	var difference := player_cell - enemy_cell
	
	return (
		difference != Vector2i.ZERO
		and max(abs(difference.x), abs(difference.y)) <= 1
	)




func attack_player() -> void:
	if player == null:
		return
	
	var direction := player.global_position - global_position
	
	facing_angle = direction.angle() + PI / 2.0
	
	sprite.rotation = facing_angle
	
	is_acting = true
	
	play_animation("Attack")
	
	if sprite.sprite_frames.has_animation("Attack"):
		await sprite.animation_finished
	
	if is_instance_valid(player):
		player.take_damage(1)
	
	play_animation("Idle")
	
	is_acting = false




func is_cell_available(cell: Vector2i) -> bool:
	if not can_enter_cell(cell):
		return false
	
	var player_cell := tile_map.local_to_map(
		tile_map.to_local(player.global_position)
	)
	
	if cell == player_cell:
		return false
	
	for other in get_tree().get_nodes_in_group("enemies"):
		if other == self or not is_instance_valid(other):
			continue
		
		var other_cell := tile_map.local_to_map(
			tile_map.to_local(other.global_position)
		)
		
		if cell == other_cell:
			return false
	
	return true




func move_toward_player() -> void:
	var current_cell := tile_map.local_to_map(
		tile_map.to_local(global_position)
	)
	
	var player_cell := tile_map.local_to_map(
		tile_map.to_local(player.global_position)
	)
	
	var difference := player_cell - current_cell
	
	var step := Vector2i(
		signi(difference.x),
		signi(difference.y)
	)
	
	if step.x != 0 and step.y != 0:
		var horizontal := current_cell + Vector2i(step.x, 0)
		var vertical := current_cell + Vector2i(0, step.y)
		
		if is_cell_available(horizontal) and is_cell_available(vertical):
			await move_to_cell(current_cell + step)
			return
	
	if step.x != 0:
		var horizontal_target := current_cell + Vector2i(step.x, 0)
		
		if is_cell_available(horizontal_target):
			await move_to_cell(horizontal_target)
			return
	
	if step.y != 0:
		var vertical_target := current_cell + Vector2i(0, step.y)
		
		if is_cell_available(vertical_target):
			await move_to_cell(vertical_target)
			return
	
	
	print("Enemy cannot move.")


func update_health_label() -> void:
	health_label.text = str(health) + "/2"
