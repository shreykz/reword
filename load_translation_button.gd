extends Button
signal load_pressed

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.pressed.connect(_on_load_pressed) # Connect to a func. signal dispatch
	pass # Replace with function body.

func _on_load_pressed() -> void:
	load_pressed.emit()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
