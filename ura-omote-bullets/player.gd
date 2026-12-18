extends Area2D

@export var normal_speed: float = 400.0
@export var slow_speed: float = 200.0

# --- 射撃用の設定 ---
# 先ほど作った弾のシーン（tscn）をインスペクターから登録できるようにする
@export var bullet_scene: PackedScene
# 連射速度（秒）。0.1なら1秒に10発
@export var shoot_cooldown: float = 0.1

# --- スワップ用の設定（前回と同じ） ---
@export var blue_texture: Texture2D
@export var red_texture: Texture2D
var current_color: String = "blue"
var is_invincible: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var hitbox_visible: Sprite2D = $HitboxVisible
@onready var swap_cooldown_timer: Timer = $SwapCooldownTimer
@onready var invincible_timer: Timer = $InvincibleTimer

# 射撃用のノードを取得
@onready var shoot_timer: Timer = $ShootTimer
@onready var muzzle_left: Node2D = $MuzzleLeft
@onready var muzzle_right: Node2D = $MuzzleRight

func _ready() -> void:
	hitbox_visible.visible = false
	if blue_texture:
		sprite.texture = blue_texture
	area_entered.connect(_on_enemy_bullet_entered)

func _process(delta: float) -> void:
	# 移動処理（省略せずそのまま機能します）
	var current_speed: float = normal_speed
	if Input.is_action_pressed("slow_mode"):
		current_speed = slow_speed
		hitbox_visible.visible = true
	else:
		hitbox_visible.visible = false

	var input_vector: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	position += input_vector * current_speed * delta
	
	# 画面外ハミ出し対策
	var viewport_size = get_viewport_rect().size
	position.x = clamp(position.x, 0, viewport_size.x)
	position.y = clamp(position.y, 0, viewport_size.y)

	# スワップ入力（前回と同じ）
	if Input.is_action_just_pressed("swap") and swap_cooldown_timer.is_stopped():
		execute_swap()

	# --- 射撃入力の監視 ---
	# is_action_pressed を使うことで、Zキーを「押しっぱなし」で連射になります
	if Input.is_action_pressed("shoot"):
		if shoot_timer.is_stopped():
			shoot()

func execute_swap() -> void:
	if current_color == "blue":
		current_color = "red"
		if red_texture: sprite.texture = red_texture
	else:
		current_color = "blue"
		if blue_texture: sprite.texture = blue_texture
			
	is_invincible = true
	
	var invincible_time = GameManager.get_invincible_time()
	invincible_timer.start(invincible_time)
	
	if invincible_time <= 0.0:
		is_invincible = false
		
	swap_cooldown_timer.start(4.0)
	
	var game = get_tree().current_scene
	if game.has_node("SwapSEPlayer"):
		game.get_node("SwapSEPlayer").play()

# --- 射撃の核心処理 ---
func shoot() -> void:
	# 弾のシーンが登録されているかチェック
	if not bullet_scene:
		return
		
	# 1. 左側の発射口から弾を生成
	var bullet_l = bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet_l) # メインのゲームシーンに弾を出す
	bullet_l.global_position = muzzle_left.global_position # 発射口の位置に合わせる
	
	# 2. 右側の発射口から弾を生成
	var bullet_r = bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet_r)
	bullet_r.global_position = muzzle_right.global_position
	
	# 次の弾を撃てるようになるまでのタイマーを開始
	shoot_timer.start(shoot_cooldown)

func _on_invincible_timer_timeout() -> void:
	is_invincible = false

# 敵の弾が自機の判定に重なった瞬間に実行される
func _on_enemy_bullet_entered(area: Area2D) -> void:
	# 相手が敵の弾（EnemyBullet）かどうか名前やスクリプトでチェック
	if area.is_in_group("enemy_bullet"):
		var bullet = area
		var game = get_tree().current_scene
		
		# 1. 0.5秒の「完全無敵」時間の場合
		if is_invincible:
			bullet.queue_free() # 弾だけが消える
			game.add_score(10) # 弾消しボーナス
			return
			
		# 2. 自機の色と、敵の弾の色が「一致」している場合 ➔ 【すり抜け成功！】
		if current_color == bullet.color_type:
			if game.has_method("add_score"):
				game.add_score(20) # 1回すり抜ける = 20点
				print("すり抜け成功！ +20点")
			# すり抜けたので、弾は消えずにそのまま通り抜けます
			
		# 3. 色が一致していない（青状態に赤弾、またはその逆）場合 ➔ 【被弾】
		else:
			bullet.queue_free() # 仕様通り、被弾した時に敵弾自体は消える
			if game.has_method("take_damage"):
				game.take_damage(10) # 一律10ダメージ
				print("被弾！ 10ダメージ")
