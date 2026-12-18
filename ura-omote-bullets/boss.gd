extends Area2D

@export var enemy_bullet_scene: PackedScene

var max_hp: int = 4500
var hp: int = max_hp
var speed: float = 10.0
var move_direction: float = 1.0
var current_phase: int = 1

# --- 弾幕制御用の変数 ---
var phase_time: float = 0.0
var spiral_angle: float = 0.0 # フェーズ1用の回転角度
var p1_cooldown: float = 0.0

@onready var shot_timer: Timer = $ShotTimer

func _ready() -> void:
	add_to_group("boss")
	area_entered.connect(_on_area_entered)
	current_phase = 1
	
	# HPバーの初期化
	var game = get_tree().current_scene
	if game.has_node("CanvasLayer/BossHPBar"):
		var boss_bar = game.get_node("CanvasLayer/BossHPBar")
		boss_bar.max_value = max_hp
		boss_bar.value = hp
		boss_bar.visible = true
		
	# 弾幕タイマーを始動
	shot_timer.timeout.connect(_on_shot_timer_timeout)
	shot_timer.start(0.1)

func _process(delta: float) -> void:
	phase_time += delta
	
	# 左右への往復移動
	position.x += speed * move_direction * delta
	var viewport_width = get_viewport_rect().size.x
	if position.x > viewport_width - 400 and move_direction > 0:
		move_direction = -1.0
	elif position.x < 400 and move_direction < 0:
		move_direction = 1.0

# 0.1秒ごとに呼ばれ、現在のフェーズに応じた弾幕を展開
func _on_shot_timer_timeout() -> void:
	# 難易度を取得
	var diff = GameManager.current_difficulty
	
	match current_phase:
		1:
			run_phase_1(diff)
		2:
			run_phase_2(diff)
		3:
			run_phase_3(diff)

# フェーズ1：逆回転双方向渦巻き弾
func run_phase_1(diff: int) -> void:
	p1_cooldown -= 0.1
	if p1_cooldown > 0: return
	# 0.1秒おきに判定：Easy,Normal,Hard,Lunatic
	p1_cooldown = [0.2, 0.2, 0.1, 0.1][diff]

	# 難易度による発射源（ストリーム）の数
	var streams = [2, 6, 10, 18][diff]
	# 難易度による回転の速さ
	var rot_speed = [0.2, 0.18, 0.16, 0.14][diff]
	
	spiral_angle += rot_speed
	
	for i in range(streams):
		# 発射源の数を均等に分散させるためのベース角度
		var base = (PI * 2 / streams) * i
		
		# 青弾：正回転
		var angle_blue = base + spiral_angle
		create_boss_bullet(Vector2.from_angle(angle_blue), "blue")
		
		# 赤弾：逆回転
		var angle_red = base - spiral_angle
		create_boss_bullet(Vector2.from_angle(angle_red), "red")

# フェーズ2：赤青混ざった荒い自機狙いショットガン
var p2_cooldown: float = 0.0
func run_phase_2(diff: int) -> void:
	p2_cooldown -= 0.1
	if p2_cooldown > 0: return
	
	# 難易度による連射速度
	p2_cooldown = [0.8, 0.8, 0.7, 0.7][diff]
	# 難易度による弾数
	var bullet_count = [8, 16, 24, 48][diff]
	# 難易度によるバラツキ度合い（角度）
	var spread = [20.0, 30.0, 40.0, 60.0][diff]
	
	var player = get_tree().current_scene.get_node_or_null("Player")
	if not player: return
	
	var to_player_angle = (player.global_position - global_position).angle()
	
	for i in range(bullet_count):
		# 自機狙い角度にランダムなバラツキを加算
		var random_offset = deg_to_rad(randf_range(-spread, spread))
		var final_angle = to_player_angle + random_offset
		
		# 赤と青を1:1の比率で交互、またはランダムに混ぜる
		var color = "blue" if randi() % 2 == 0 else "red"
		create_boss_bullet(Vector2.from_angle(final_angle), color)

# フェーズ3：幾何学万華鏡（星型）弾幕
var p3_cooldown: float = 0.0
var p3_rotation: float = 0.0
func run_phase_3(diff: int) -> void:
	p3_cooldown -= 0.1
	p3_rotation += [0.1, 0.12, 0.14, 0.16][diff] # 回転速度
	if p3_cooldown > 0: return
	
	p3_cooldown = [0.6, 0.6, 0.5, 0.5][diff] # 発射間隔
	
	# 難易度による星の「角（ポイント）」の数
	var points = [3, 5, 7, 12][diff] 
	var bullets_per_line = [4, 5, 6, 7][diff] # 1本のラインに並べる弾の数

	for i in range(points):
		var base_angle = (PI * 2 / points) * i + p3_rotation
		
		# 頂点に向かうメインライン（青）
		for b in range(bullets_per_line):
			var dir = Vector2.from_angle(base_angle)
			# 弾速を少しずつ変えて生成することで、縦に並んだ「壁」を作る
			var speed_modifier = 150.0 + (b * 30.0)
			create_boss_bullet_custom(dir, "blue", speed_modifier)
			
		# 谷間に向かう中間ライン（赤）
		var sub_angle = base_angle + (PI / points)
		for b in range(bullets_per_line):
			var dir = Vector2.from_angle(sub_angle)
			var speed_modifier = 150.0 + (b * 30.0)
			create_boss_bullet_custom(dir, "red", speed_modifier)

# 弾生成の共通ヘルパー
func create_boss_bullet(dir: Vector2, color: String) -> void:
	create_boss_bullet_custom(dir, color, 200.0)

func create_boss_bullet_custom(dir: Vector2, color: String, b_speed: float) -> void:
	if not enemy_bullet_scene: return
	var b = enemy_bullet_scene.instantiate()
	b.color_type = color
	b.direction = dir
	b.speed = b_speed
	b.global_position = global_position
	get_tree().current_scene.add_child(b)

# 被弾処理
func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_bullet"):
		area.queue_free()
		take_damage(10)

func take_damage(amount: int) -> void:
	hp -= amount
	var game = get_tree().current_scene
	if game.has_node("CanvasLayer/BossHPBar"):
		game.get_node("CanvasLayer/BossHPBar").value = hp
		
	if current_phase == 1 and hp <= 3000:
		current_phase = 2
		phase_time = 0.0
	elif current_phase == 2 and hp <= 1500:
		current_phase = 3
		phase_time = 0.0
		
	if hp <= 0:
		hp = 0
		die()

func die() -> void:
	var game = get_tree().current_scene
	if game.has_node("CanvasLayer/BossHPBar"):
		game.get_node("CanvasLayer/BossHPBar").visible = false
	if game.has_method("add_score"):
		game.add_score(1000)
	if game.has_method("end_game"):
		game.end_game(true)
	if game.has_node("ExplosionSEPlayer"):
		game.get_node("ExplosionSEPlayer").play()
	queue_free()
