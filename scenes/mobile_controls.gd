extends CanvasLayer

const BASE_WIDTH: float = 64.0

@onready var left_anchor = $Screen/LeftAnchor
@onready var right_anchor = $Screen/RightAnchor


func _ready() -> void:
    get_viewport().size_changed.connect(update_ui)
    update_ui()


func update_ui() -> void:
    var screen_width = get_viewport().get_visible_rect().size.x
    var factor = maxf(1.0, ceilf(screen_width / BASE_WIDTH))

    left_anchor.scale = Vector2(factor, factor)
    right_anchor.scale = Vector2(factor, factor)