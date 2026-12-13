extends CanvasLayer

@onready var crosshair: Sprite2D = $Crosshair
var hotspot := Vector2i(5, 5)

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	Input.use_accumulated_input = false
	crosshair.offset = -Vector2(hotspot)

func _process(_delta):
	crosshair.position = get_viewport().get_mouse_position().floor()

func _notification(what):
	if not crosshair: return
	match what:
		NOTIFICATION_WM_MOUSE_EXIT:
			crosshair.visible = false
		NOTIFICATION_WM_MOUSE_ENTER:
			crosshair.visible = true
