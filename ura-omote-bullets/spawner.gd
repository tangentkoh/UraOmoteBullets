extends Node

# スポーンさせるザコ敵のシーン（enemy.tscn）を登録
@export var enemy_scene: PackedScene
@export var boss_scene: PackedScene

# ザコ敵をスポーンさせる間隔（秒）
@export var spawn_interval: float = 2.0
# ボスが出現するまでの時間（秒）。
@export var time_to_boss: float = 90.0

@onready var spawn_timer: Timer = $SpawnTimer
@onready var stage_timer: Timer = $StageTimer
@onready var stop_spawn_timer: Timer = $StopSpawnTimer

# ボス戦が始まったかどうかを管理するフラグ
var is_boss_active: bool = false
var is_rush_started: bool = false

func _ready() -> void:
	# 各タイマーの時間を設定してスタート
	spawn_timer.start(spawn_interval)
	stage_timer.start(time_to_boss)
	var stop_wait_time = max(0.0, time_to_boss - 5.0)
	stop_spawn_timer.start(stop_wait_time)
	
	# タイマー終了時のイベント（シグナル）をコード上で接続
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	stage_timer.timeout.connect(_on_stage_timer_timeout)
	stop_spawn_timer.timeout.connect(_on_stop_spawn_timer_timeout)

func _process(_delta: float) -> void:
	# ボス戦が始まっていない、かつ、まだラッシュが始まっていない場合
	if not is_boss_active and not is_rush_started:
		if stage_timer.time_left <= 30.0:
			start_rush_mode()

# スポーン間隔を0.5秒減少させる処理
func start_rush_mode() -> void:
	is_rush_started = true
	
	# スポーン間隔を0.5秒減少（ただしマイナスにならないよう max で最低 0.1秒 を保証）
	var new_interval = max(0.1, spawn_interval - 0.5)
	
	# タイマーの間隔（wait_time）を書き換えてリスタート
	spawn_timer.wait_time = new_interval
	spawn_timer.start()
	print("ボス出現まで残り30秒！敵のスポーン間隔が ", new_interval, " 秒に減少 ")

func _on_stop_spawn_timer_timeout() -> void:
	spawn_timer.stop() # ザコ敵の新規生成を完全にストップ

func _on_spawn_timer_timeout() -> void:
	if is_boss_active or not enemy_scene:
		return
		
	var viewport_size = get_viewport().get_visible_rect().size
	var random_x = randf_range(50, viewport_size.x - 50)
	
	var enemy = enemy_scene.instantiate()
	enemy.global_position = Vector2(random_x, -50)
	get_tree().current_scene.add_child(enemy)

func _on_stage_timer_timeout() -> void:
	is_boss_active = true
	var game = get_tree().current_scene
	if game.has_method("switch_to_boss_bgm"):
		game.switch_to_boss_bgm()
	
	if boss_scene:
		var boss = boss_scene.instantiate()
		# 画面の上部中央に出現
		var viewport_size = get_viewport().get_visible_rect().size
		boss.global_position = Vector2(viewport_size.x / 2.0, 100.0)
		
		get_tree().current_scene.add_child(boss)
		print("ボスが出現しました！")
