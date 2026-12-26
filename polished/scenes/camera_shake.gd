class_name CameraShake
extends Camera2D

const MAX_SHAKE: float = 20.0

var shake_amount: float = 0.0
var shake_decay: float = 5.0
var noise: FastNoiseLite = FastNoiseLite.new()
var noise_y: float = 0.0


func _ready() -> void:
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.seed = randi()
	noise.frequency = 2.0


func _process(delta: float) -> void:
	if shake_amount > 0.0:
		shake_amount = lerpf(shake_amount, 0.0, shake_decay * delta)
		noise_y += delta * 10.0
		offset.x = noise.get_noise_2d(0.0, noise_y) * shake_amount
		offset.y = noise.get_noise_2d(100.0, noise_y) * shake_amount
	else:
		offset = Vector2.ZERO


func add_shake(amount: float) -> void:
	shake_amount = minf(shake_amount + amount, MAX_SHAKE)
