extends Node2D

const ROOM_HEIGHT: float = 384.0
const SPAWN_ROOM: PackedScene = preload("res://scenes/spawn_room.tscn")
const ROOM_SCENES: Array[PackedScene] = [
	preload("res://scenes/room_1.tscn"),
	preload("res://scenes/room_2.tscn"),
	preload("res://scenes/room_3.tscn")
]

@onready var room_container: Node2D = $RoomContainer
@onready var player = $Player

var generated_rooms: Array[Node2D] = []
var next_room_y: float = -ROOM_HEIGHT

func _ready() -> void:
	randomize()
	
	var spawn_room := SPAWN_ROOM.instantiate() as Node2D
	room_container.add_child(spawn_room)
	spawn_room.position = Vector2.ZERO
	generated_rooms.append(spawn_room)
	
	setup_room(spawn_room)
	
	player.tile_map = spawn_room.get_node("Ground") as TileMapLayer
	
	generate_room()
	generate_room()



func setup_room(room: Node2D) -> void:
	var ground := room.get_node("Ground") as TileMapLayer
	
	var enemies_node := room.get_node("Enemies")
	
	print("started setting up: ", room.name)
	
	for enemy in enemies_node.get_children():
		if enemy is CharacterBody2D:
			enemy.set("tile_map", ground)
			enemy.set("player", player)
			
			print("assigned references to: ", enemy.name)



func generate_room() -> void:
	var chosen_scene: PackedScene = ROOM_SCENES.pick_random()
	var new_room := chosen_scene.instantiate() as Node2D
	
	room_container.add_child(new_room)
	new_room.position = Vector2(0, next_room_y)
	
	generated_rooms.append(new_room)
	
	setup_room(new_room)
	
	print("Generated a new room at: ", next_room_y)
	
	next_room_y -= ROOM_HEIGHT




func get_terrain_type_at(world_position: Vector2) -> String:
	for room in generated_rooms:
		var ground := room.get_node("Ground") as TileMapLayer
		var cell := ground.local_to_map(ground.to_local(world_position))
		var tile_data := ground.get_cell_tile_data(cell)
		
		if tile_data != null:
			return str(tile_data.get_custom_data("terrain_type"))
	
	return ""




func get_tile_map_at_world_position(world_position: Vector2) -> TileMapLayer:
	for room in generated_rooms:
		var ground := room.get_node("Ground") as TileMapLayer
		var cell := ground.local_to_map(ground.to_local(world_position))
		
		if ground.get_cell_tile_data(cell) != null:
			return ground
	
	return null



func update_room_generation(player_position: Vector2) -> void:
	while player_position.y <= next_room_y + ROOM_HEIGHT * 2.0:
		generate_room()



#README

## XENOGROWTH
### A turn-based alien survival roguelike
#
#Made for Hack Club Terra Week 7, with the theme "Gather".
#Built in Godot 4.7.2
#
### About the game
#
#Xenogrowth is a turn-based survival roguelike where you play as a small organism trying to 
#survive in a dangerous alien ecosystem filled with hostile creatures and exotic plants.
#
#You can explore a procedurally generated world and fight enemies to collect biomass,
#which can help you heal and evolve to survive.
#
#Xenogrowth follows the theme "gather" because your goal is to collect biomass to evolve
#your organism and heal it to survive. 
#
### Gameplay
#
#Xenogrowth is turn-based, so you make one action at a time.
#You start with 5 health, 0 biomass, a basic stringshot attack, and two actions per turn.
#You have four choices for each action:
#
#### Movement
#
#You can move in 8 directions around you by spending one action
#WASD to turn and ENTER to select
#ESC to cancel
#
#### Attacking
#
#You can attack in 8 directions around you by spending one action
#WASD to turn and ENTER to select
#ESC to cancel
#
#### Healing
#
#You can heal one heart by spending one action and 10 biomass
#
### Mutating
#
#You can mutate by spending one action and 25 (increases over time) biomass
#This has not been added to the game, unfortunately...
#
### Enemies
#
#Currently, there is one enemy type. An unknown creature similar to a spider that has
#two actions per turn, 2 health, 1 damage, and the ability to heal
#It's AI currently follows a checklist of importance.
#If the player is in range, it attacks
#If it is damaged it heals
#If not then it moves to the player
#
#Plan out your moves or these creatures could punish you!
#
### World Generation
#
#Currently, the world only generates vertically forever. There are three rooms that are picked 
#randomly and created.
#
### How to play
#
#Press this link to play in your browser:
#Enjoy!
#
#### Accessing the source code
#
#If you want to access the source code or run the game locally:
#1. Clone or download this repository
#2. Import the project.godot file into Godot 4.7.2
#Enjoy!
#
#
#
#
#
#
