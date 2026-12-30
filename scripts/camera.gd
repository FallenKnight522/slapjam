extends Camera2D

const BASE_WIDTH: float = 64.0

func _ready() -> void:
    make_current()
    get_viewport().size_changed.connect(update_camera)
    update_camera()


func update_camera() -> void:
    var screen_width = get_viewport_rect().size.x
    var factor = maxf(1.0, ceilf(screen_width / BASE_WIDTH))

    zoom = Vector2(factor, factor)

    print("Viewport: ", get_viewport_rect().size)
    print("Camera zoom: ", zoom)
    