extends Area2D

@export var enemy_bullet_scene: PackedScene
@export var blue_enemy_texture: Texture2D
@export var red_enemy_texture: Texture2D

# インスペクターから変更できる弾幕パラメータ(easy)
## 射撃の間隔（秒）。数値を小さくするほど激しく連射します
var shot_interval: float = 1.3
## 弾の飛んでいく速度
var bullet_speed: float = 160.0
## 自機狙い（N-Way）の弾数（3 なら 3Way）
var aim_way_count: int = 1
## 自機狙い弾の、弾と弾の間の広がり角度（度数法）
var aim_spread_degrees: float = 15.0
## ばら撒き弾幕で一度に発射される弾の数
var barrage_bullet_count: int = 2

var hp: int = 140
var speed: float = 80.0

# ランダムで決まる属性と基本パターン
var color_type: String = "blue"
var attack_pattern: String = "aim"

@onready var sprite: Sprite2D = $Sprite2D
@onready var shot_timer: Timer = $ShotTimer

func _ready() -> void:
	randomize()
	
	# 色のランダム決定
	if randi() % 2 == 0:
		color_type = "blue"
		sprite.texture = blue_enemy_texture
	else:
		color_type = "red"
		sprite.texture = red_enemy_texture
		
	# 攻撃パターンのランダム決定
	attack_pattern = "aim" if randi() % 2 == 0 else "barrage"
	
	# シグナル接続
	area_entered.connect(_on_area_entered)
	shot_timer.timeout.connect(_on_shot_timer_timeout)
	
	# 難易度補正
	match GameManager.current_difficulty:
		0: # EASY
			pass
		1: # NORMAL
			shot_interval = 1.2
			aim_way_count = 3
			barrage_bullet_count = 6
		2: # HARD
			shot_interval = 1.1
			aim_way_count = 5
			barrage_bullet_count = 10
		3: # LUNATIC
			shot_interval = 1.0
			aim_way_count = 9
			barrage_bullet_count = 14
			bullet_speed = 180.0
			aim_spread_degrees = 10.0
	
	# 設定した発射間隔をタイマーに適用
	if attack_pattern == "barrage":
		# ばら撒き弾幕なら、設定された間隔の半分
		shot_timer.start(shot_interval * 0.5)
	else:
		# 自機狙い弾幕なら、通常
		shot_timer.start(shot_interval)

func _process(delta: float) -> void:
	position.y += speed * delta
	if position.y > get_viewport_rect().size.y + 50:
		queue_free()

func _on_shot_timer_timeout() -> void:
	if attack_pattern == "aim":
		shoot_aim_nway(aim_way_count) # 設定されたWay数で発射
	else:
		shoot_random_barrage(barrage_bullet_count) # ランダムばら撒き

# パターンA：自機狙い N-Way弾
func shoot_aim_nway(count: int) -> void:
	var player = get_tree().current_scene.get_node_or_null("Player")
	if not player: return
	
	var base_dir = (player.global_position - global_position).normalized()
	var base_angle = base_dir.angle()
	
	# インスペクターで設定した角度（度）をラジアンに変換
	var spread = deg_to_rad(aim_spread_degrees)
	
	for i in range(count):
		var angle = base_angle + (i - (count - 1) / 2.0) * spread
		create_bullet(Vector2.from_angle(angle))

# パターンB：ランダム方向ばら撒き弾
func shoot_random_barrage(count: int) -> void:
	for i in range(count):
		# 0 から 360度（PI * 2）の間の完全ランダムな角度を計算
		var random_angle = randf_range(0.0, PI * 2)
		# その角度に向かうベクトルを作って発射
		create_bullet(Vector2.from_angle(random_angle))

# 弾を生成する共通関数
func create_bullet(dir: Vector2) -> void:
	if not enemy_bullet_scene: return
	var b = enemy_bullet_scene.instantiate()
	b.color_type = color_type
	b.direction = dir
	b.speed = bullet_speed
	b.global_position = global_position
	get_tree().current_scene.add_child(b)

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_bullet"):
		area.queue_free()
		hp -= 10
		var game = get_tree().current_scene
		if game.has_method("add_score"):
			game.add_score(10)
		if hp <= 0:
			game.add_score(100)
			if game.has_node("ExplosionSEPlayer"):
				game.get_node("ExplosionSEPlayer").play()
			queue_free()
