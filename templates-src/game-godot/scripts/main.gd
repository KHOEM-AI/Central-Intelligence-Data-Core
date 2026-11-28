extends Node2D

var clicks := 0

@onready var label: Label = $Label


func _ready() -> void:
	label.text = "__TITLE__ - click or press space"


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed or event.is_action_pressed("ui_accept"):
		clicks += 1
		label.text = "Clicks: %d" % clicks
