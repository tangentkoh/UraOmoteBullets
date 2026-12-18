extends Area2D

var speed: float = 200.0

# 弾の属性 ("blue" または "red")。生成時に敵から指定されます
var color_type: String = "blue"

# 弾の移動方向（ベクトル）
var direction: Vector2 = Vector2.DOWN

@export var blue_texture: Texture2D
@export var red_texture: Texture2D

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	# 属性に合わせて見た目を変える
	if color_type == "blue" and blue_texture:
		sprite.texture = blue_texture
	elif color_type == "red" and red_texture:
		sprite.texture = red_texture

func _process(delta: float) -> void:
	# 指定された方向に進む
	position += direction * speed * delta
	
	# 画面外に出たら削除
	var viewport_size = get_viewport_rect().size
	if position.y > viewport_size.y + 50 or position.y < -50 or position.x > viewport_size.x + 50 or position.x < -50:
		queue_free()
