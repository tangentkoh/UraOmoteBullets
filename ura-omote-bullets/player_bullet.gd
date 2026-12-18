extends Area2D

# 弾の飛んでいく速度
@export var speed: float = 800.0

func _process(delta: float) -> void:
	# 正面（画面の上方向＝Y軸のマイナス方向）へまっすぐ進む
	position.y -= speed * delta
	
	# 画面外（上端）に出たら、メモリ節約のために自動で削除する
	if position.y < -50:
		queue_free() # 自身を削除する関数
