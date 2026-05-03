class_name OverflowBar extends VBoxContainer 
#originally created for enemy bar, but expanded for general textureprogressbar use

# max value for any single bar is 10 by default
@export var max_per_bar : int = 10
@onready var initial_bar = $bar
#total and killed values accessible at top of node, so can be set externally
#default to 20 total and 15 killed for editing
var max_value : int = 20
var current_value : int = 15
#number of value increments denoted by one full sprite (2 for health, 1 for enemies)
@export var val_per_sprite : int = 2
#texture width and height (must be same for all parts of progress bar)
@export var texture_width : int = 11
@export var texture_height : int = 11 #default corresponds to health texture

#texture y value in atlas (x value must be 0 for texture repeating)
@export var backing_y : int = 80
@export var fill_y : int = 96

@export var texture_atlas : Texture2D 

#store individual texturebar objects in an array (start with one bar)
var bars_list : Array[Node] 

func _ready() -> void:
	bars_list.append(initial_bar)
	
#change max value for full overflowbar object
func update_max() -> void:
	#calculate total number of bars needed for the specified max value
	var num_bars = ceil(float(max_value)/float(max_per_bar))
	#for last bar, get remainder
	var remainder = max_value % max_per_bar
	
	#instance needed number of bars
		#check how many bars are currently instanced -> if fewer, instance more; if greater, delete some
	while (bars_list.size() > num_bars):
		#delete from end of bars list
		bars_list.pop_back().queue_free()
	while (bars_list.size() < num_bars):
		#instance new bars and store at end of list
		var newBar = TextureProgressBar.new()
		add_child(newBar)
		bars_list.append(newBar)
		
	for bar in bars_list:
		#set up/reset all bars in list with full max values
		_set_up_bar(bar)
		
	#deal with remainder
		#if 0, last bar is full
	if (remainder != 0):
		_set_bar_max_val(bars_list.back(), remainder)
		
	update_current_val(current_value)
	
#change current value for full overflowbar object
func update_current_val(new_val) -> void:
	current_value = new_val
	if ((current_value > -1) and (current_value <= max_value)):
		#divide and floor current val by max val per bar to get number of full bars
		var num_full = floor(float(current_value)/float(max_per_bar))
		for i in num_full:
			_set_bar_value(bars_list[i], max_per_bar)
		#get remainder of current val/max val per bar to get the value to set on the bar after
		var remainder = current_value % max_per_bar
		var empty_index = num_full
		if (remainder != 0):
			empty_index = num_full + 1
			_set_bar_value(bars_list[num_full], remainder)
				
		#set all other bars to empty (end index - 1 = last index of list) (last index of list - num_full = number of empty bars)
		if ((bars_list.size() - empty_index) > 0):
			for j in (bars_list.size() - empty_index):
				_set_bar_value(bars_list[empty_index + j], 0)
	
	
func _set_up_bar(bar) -> void:
	#settings for newly initialized bars
	bar.rounded = true
	
	bar.texture_under = AtlasTexture.new()
	bar.texture_under.set_atlas(texture_atlas)
	bar.texture_progress = AtlasTexture.new()
	bar.texture_progress.set_atlas(texture_atlas)
	#start with all bars at max value per bar
	_set_bar_max_val(bar, max_per_bar)
	
	
func _set_bar_max_val(bar, new_max : int = 10) -> void:
	#change width of bar textures depending on max amount for individual bar
	bar.max_value = float(new_max)
	#print(initial_bar.max_value)
	#for backing, ceil to even number
	bar.texture_under.region = Rect2(0, backing_y, ceil((float(new_max)/val_per_sprite)*texture_width), texture_height)#change only width value
	#for fill, do not round
	bar.texture_progress.region= Rect2(0, fill_y, (float(new_max)/val_per_sprite)*texture_width, texture_height) #change only width value of texture
	
func _set_bar_value(bar, val) -> void:
	#increase or decrease value stored in "fill" for individual bar
	bar.value = float(val)
	#print(initial_bar.value)
