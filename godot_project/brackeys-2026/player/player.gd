extends CharacterBody3D

var speed
const WALK_SPEED = 10.0
const SPRINT_SPEED = 20.0
const JUMP_VELOCITY = 15
const SENSITIVITY = 0.004

const max_mouse_distance = 75

var slip_speed_mult = 1.0

const BASE_FOV = 75.0

var gravity = 40

#This fixes a web build bug.
var last_mouse_delta := Vector2.ZERO
const MAX_DELTA_CHANGE := 100.0
var current_delta



@onready var head = $Head
@onready var camera = $Head/Camera3D

@onready var footsteps = $Footstep


@onready var footstep_sfx = get_node("Footstep")

func _ready():
	footsteps.play()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _unhandled_input(event):
	
		
	if !in_conversation:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	if event.is_action_pressed("M1"):
		skip_dialouge()

	if event is InputEventMouseMotion:

		#This is a web build fix, prevents sudden mouse jumps.
		current_delta = event.relative
		var delta_change = current_delta - last_mouse_delta
		if delta_change.length() > MAX_DELTA_CHANGE:
			return
		last_mouse_delta = current_delta
		
		if in_conversation:
			return
		
		head.rotate_y(-event.relative.x * SENSITIVITY)
		camera.rotate_x(-event.relative.y * SENSITIVITY)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-90), deg_to_rad(90))



func _physics_process(delta):
	
	if camera.current == true:
		if in_conversation:
			if $Container.visible == false:
				in_conversation = false


	if in_conversation:
		interact.visible = false
		if  Input.is_action_just_pressed("M1") or Input.is_action_just_pressed("interact"):
			next_dialouge()
		return
		
		
		
		
	if raycast.get_collider():
		if raycast.get_collider().is_in_group("interactable"):
			interact.visible = true
			if Input.is_action_just_pressed("M1") or Input.is_action_just_pressed("interact"):
				
				print("pressed on interactable")
				
				if raycast.get_collider().is_in_group("talking"):
					print("Talking")
					start_conversation(raycast.get_collider().npc_dialogue)
					in_conversation = true

	else:
		interact.visible = false

	# Add the gravity.
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Handle Jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	# Handle Sprint.
	if Input.is_action_pressed("sprint"):
		speed = SPRINT_SPEED
		footsteps.pitch_scale = 1.2
	else:
		speed = WALK_SPEED
		footsteps.pitch_scale = 1.0

	# Get the input direction and handle the movement/deceleration.
	var input_dir = Input.get_vector("left", "right", "up", "down")
	var direction = (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if is_on_floor():
		if direction:
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
			footsteps.volume_db = -7
				
		else:

			velocity.x = lerp(velocity.x, direction.x * speed, delta * 7.0)
			velocity.z = lerp(velocity.z, direction.z * speed, delta * 7.0)
			footsteps.volume_db = -80.0

	else:
		velocity.x = lerp(velocity.x, direction.x * speed, delta * 3.0)
		velocity.z = lerp(velocity.z, direction.z * speed, delta * 3.0)
		footsteps.volume_db = -80.0

	move_and_slide()

	if in_conversation:
		footsteps.volume_db = -80.0


















###          DIALOUGE STUFF

var conversation = []
var dialogue_index := 0
var waiting_for_choice:bool = false
@export var in_conversation:bool = false

@onready var dialouge_container = $Container
@onready var timer: Timer = get_node("DialougeLetterTimer")
@onready var dialouge = $Container/Dialouge

var current_string: String
var target_string: String

var dialouge_being_written: bool = false

@onready var dialouge_text_a: RichTextLabel = $ParentOfDialouge/OptionA/Dialouge
@onready var dialouge_text_b: RichTextLabel = $ParentOfDialouge/OptionB/Dialouge
@onready var dialouge_text_c: RichTextLabel = $ParentOfDialouge/OptionC/Dialouge

@onready var raycast: RayCast3D = $Head/Camera3D/RayCast3D
@onready var interact: RichTextLabel = $Interact

@onready var all_dialouge_parent: Control = $ParentOfDialouge
var dialouge_end_objective: bool = false


func set_dialouge_text(text:String, time: float = 0.02) -> void:
	dialouge_container.visible = true
	dialouge_being_written = true
	current_string = ""
	dialouge.text = ""
	target_string = text
	timer.wait_time = time

var play_pop_effect: bool = false

func _dialouge_timer_timeout():
	#print(current_string)
	dialouge.text = current_string
	if current_string.length() < target_string.length():
		# Add next letter
		play_pop_effect = true #so tru
		current_string += target_string[current_string.length()]
		dialouge.text = current_string
	else:
		dialouge_being_written = false
		play_pop_effect = false

func _on_pop_sfx_timer_timeout():
	if play_pop_effect:
		$PopSFX.pitch_scale = randf_range(0.64 , 0.72)
		$PopSFX.play()

func skip_dialouge():
	if dialouge_being_written == true:
		timer.wait_time = 0.003

func start_conversation(dialogue_data: Array) -> void:
	dialouge_end_objective = false
	conversation = dialogue_data 
	dialogue_index = 0
	in_conversation = true
	hide_all_options()
	_show_current_line()


func _show_current_line():
	if dialogue_index >= conversation.size():
		end_conversation()
		return
	
	var entry = conversation[dialogue_index]
	
	
	waiting_for_choice = false
	set_dialouge_text(entry["text"])


func next_dialouge():
	if conversation.is_empty():
		return
	
	if dialouge_being_written:
		skip_dialouge()
		return
	
	if waiting_for_choice:
		return
	
	var entry = conversation[dialogue_index]
	
	# -1 is my 'next' number to end dialouge. 
	if entry.has("next") and entry["next"] == -1:
		end_conversation()
		return
	
	if entry["choices"] != null:
		show_choices(entry["choices"])
	else:
		dialogue_index += 1
		_show_current_line()


func show_choices(choices: Array):

	if choices.size() < 2:
		print("Only two choices because time crunch")
		return
	
	all_dialouge_parent.visible = true
	
	dialouge_text_a.text = choices[0]["text"]
	dialouge_text_b.text = choices[1]["text"]
	dialouge_text_c.text = "Leave"
	
	waiting_for_choice = true

func select_choice(choice_index: int):
	if not waiting_for_choice:
		return

	var entry = conversation[dialogue_index]
	var choice = entry["choices"][choice_index]


	var next_index = choice["next"]

	if next_index == -1:
		end_conversation()
		return

	waiting_for_choice = false
	hide_all_options()

	dialogue_index = next_index
	_show_current_line()

func end_conversation():
	in_conversation = false
	waiting_for_choice = false
	
	dialogue_index = 0
	conversation.clear()
	dialouge_container.visible = false
	hide_all_options()
	
	print("Conversation ended")
	
	if raycast.get_collider():
		raycast.get_collider().finished_talking(dialouge_end_objective)




func hide_all_options():
	all_dialouge_parent.visible = false

func show_all_options():
	all_dialouge_parent.visible = true

func _dialouge_option_A_clicked():
	if not waiting_for_choice:
		return
	
	select_choice(0)

func _dialouge_option_B_clicked():
	if not waiting_for_choice:
		return
	
	select_choice(1)
	
#Option C will ALLWAYS be to leave conversation. This is a small scope.
func _dialouge_option_C_clicked():
	end_conversation()
