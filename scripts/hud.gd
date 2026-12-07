extends CanvasLayer

signal move_requested
signal attack_requested
signal heal_requested
signal mutate_requested

@onready var panel: PanelContainer = $BottomPanel
@onready var main_row: HBoxContainer = $BottomPanel/MainRow
@onready var status: VBoxContainer = $BottomPanel/MainRow/Status

@onready var health_label: Label = $BottomPanel/MainRow/Status/HealthLabel
@onready var biomass_label: Label = $BottomPanel/MainRow/Status/BiomassLabel
@onready var actions_label: Label = $BottomPanel/MainRow/Status/ActionsLabel
@onready var mode_label: Label = $BottomPanel/MainRow/Status/ModeLabel

@onready var move_button: Button = $BottomPanel/MainRow/ButtonGrid/MoveButton
@onready var attack_button: Button = $BottomPanel/MainRow/ButtonGrid/AttackButton
@onready var heal_button: Button = $BottomPanel/MainRow/ButtonGrid/HealButton
@onready var mutate_button: Button = $BottomPanel/MainRow/ButtonGrid/MutateButton

func _ready() -> void:
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 0
	panel.offset_right = 0
	panel.offset_top = -70
	panel.offset_bottom = 0
	
	main_row.add_theme_constant_override("separation", 5)
	
	status.custom_minimum_size = Vector2(105, 0)
	status.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	
	main_row.add_theme_constant_override("separation", 3)
	
	var button_grid: GridContainer = $BottomPanel/MainRow/ButtonGrid
	
	button_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button_grid.add_theme_constant_override("h_separation", 6)
	button_grid.add_theme_constant_override("v_separation", 4)
	
	for button in [move_button, attack_button, heal_button, mutate_button]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		button.custom_minimum_size = Vector2(0, 30)
		button.add_theme_font_size_override("font_size", 10)
	
	for label in [health_label, biomass_label, actions_label, mode_label]:
		label.add_theme_font_size_override("font_size", 9)
	
	
	
	move_button.text = "MOVE"
	attack_button.text = "ATTACK"
	heal_button.text = "HEAL (10)"
	mutate_button.text = "MUTATE (25)"
	
	health_label.text = "Health: 5/5"
	biomass_label.text = "Biomass: 0"
	actions_label.text = "Actions: 2/2"
	mode_label.text = "Mode: Choosing"
	
	move_button.pressed.connect(_on_move_pressed)
	attack_button.pressed.connect(_on_attack_pressed)
	heal_button.pressed.connect(_on_heal_pressed)
	mutate_button.pressed.connect(_on_mutate_pressed)

func _on_move_pressed() -> void:
	move_requested.emit()


func _on_attack_pressed() -> void:
	attack_requested.emit()


func _on_heal_pressed() -> void:
	heal_requested.emit()


func _on_mutate_pressed() -> void:
	mutate_requested.emit()

func update_status(health: int, max_health: int, biomass: int, actions: int, mutation_cost: int, mode_text: String) -> void:
	health_label.text = "Health: %d/%d" % [health, max_health]
	biomass_label.text = "Biomass: %d" % biomass
	actions_label.text = "Actions: %d/2" % actions
	mode_label.text = "Mode: " + mode_text
	
	move_button.text = "MOVE"
	attack_button.text = "ATTACK"
	heal_button.text = "HEAL (10)"
	mutate_button.text = "MUTATE (%d)" % mutation_cost
