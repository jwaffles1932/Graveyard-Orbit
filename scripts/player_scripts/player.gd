class_name Player extends CharacterBody2D
const bulletPath = preload('res://scenes/bullet.tscn')
@onready var cam : Camera2D = $Camera2D
@export var health: HealthComponent
@export var movement_stats: MovementStats
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var state_machine: StateMachine = $StateMachine
@onready var audio_player: AudioStreamPlayer = $AudioStreamPlayer

var weapon_offsets : Array[Vector2]
var _gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var horizontal_input: float = 0
var current_weapon_index = 0
var is_invincible: bool = false
var invincibility_duration: float = 0.5
var dead : bool = false

enum Facing {
	Left,
	Right
}

var _direction_facing = Facing.Right
# Create list of player states and pass in self to set value in PlayerState constructor
func _ready() -> void:
	var player_states: Array[State] = [
		PlayerIdleState.new(self),
		PlayerMoveState.new(self), 
		PlayerJumpState.new(self),
		PlayerDeathState.new(self),
	]
	
	state_machine.initialize_machine(player_states)
	equip_weapon(current_weapon_index)
	health.health_depleted.connect(player_died)
	var weapons = $Weapon.get_children()
	for i in weapons.size() -1:
		weapon_offsets.append(weapons[i].sprite.offset)
	
func _physics_process(delta: float) -> void:
	horizontal_input = Input.get_axis("move_left", "move_right")
	
	# Always apply gravity reguardless of state
	if not is_on_floor():
		velocity.y += _gravity * delta
		
		if !state_machine.current_state.get_state_name() == PlayerDeathState.state_name:
			state_machine.transition(PlayerJumpState.state_name)
		
	# Rotate weapon towards mouse
	var mouse_pos = get_global_mouse_position()
	#do not rotate or attack or change weapons if dead
	if (dead == true):
		return
	$Weapon.look_at(mouse_pos)
	# Weapon swap
	if Input.is_action_just_pressed("weapon_1"):
		current_weapon_index = 0
		equip_weapon(current_weapon_index)
	if Input.is_action_just_pressed("weapon_2"):
		current_weapon_index = 1
		equip_weapon(current_weapon_index)
	if Input.is_action_just_pressed("weapon_3"):
		current_weapon_index = 2
		equip_weapon(current_weapon_index)
	
	if Input.is_action_just_pressed("scroll_down"):
		if current_weapon_index == 0:
			current_weapon_index = 2
		else:
			current_weapon_index -= 1
		equip_weapon(current_weapon_index)
	if Input.is_action_just_pressed("scroll_up"):
		if current_weapon_index == 2:
			current_weapon_index = 0
		else:
			current_weapon_index += 1
		equip_weapon(current_weapon_index)
	
	# Attack with currently equipped weapon
	if Input.is_action_just_pressed("attack"):
		var weapons = $Weapon.get_children()
		if weapons.size() > current_weapon_index:
			weapons[current_weapon_index].attack()
	
	move_and_slide()
# Show only the active weapon, hide others
func equip_weapon(index: int) -> void:
	var weapons = $Weapon.get_children()
	for i in weapons.size() - 1 :
		weapons[i].visible = (i == index)
		
func handle_direction_facing() -> void:
	var flip: int = 0
	
	if horizontal_input < 0:
		flip = 1
		#$Weapon.position.x = abs($Weapon.position.y) * -1
	elif horizontal_input > 0:
		flip = -1
		#$Weapon.position.x = abs($Weapon.position.y) * 1
	
	var currentWeapon = $Weapon.get_child(current_weapon_index)
	# Flip the player sprite
	if flip == -1:
		currentWeapon.sprite.flip_v = false
		currentWeapon.sprite.offset.y = weapon_offsets[current_weapon_index].y
		#change rotation
		$Weapon/hand.flip_h= false
		$Weapon/hand.rotation_degrees = -40
		sprite.flip_h = false
		_direction_facing = Facing.Right
	elif flip == 1:
		currentWeapon.sprite.flip_v = true
		currentWeapon.sprite.offset.y = -(currentWeapon.sprite.texture.region.size.y + weapon_offsets[current_weapon_index].y)
		#change rotation
		$Weapon/hand.rotation_degrees = 180 + 40
		$Weapon/hand.flip_h = true
		sprite.flip_h = true
		_direction_facing = Facing.Left
	
# Removed the ranged weapon since the weapon has the code.
func take_damage(damage: int) -> void:	
	if is_invincible:
		return
	audio_player.play()
	health.set_current_health(health.current_health - damage)
	is_invincible = true
	await get_tree().create_timer(invincibility_duration).timeout
	is_invincible = false
		
func player_died() -> void:
	state_machine.transition(PlayerDeathState.state_name)
	dead = true
	
	
	
