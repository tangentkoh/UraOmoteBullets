extends Node2D

# ゲームのステータス管理
var score: int = 0
var player_hp: int = 100
var is_game_over: bool = false

@onready var animation_player: AnimationPlayer = $CanvasLayer/AnimationPlayer

# UIノードへの参照
@onready var score_label: Label = $CanvasLayer/ScoreLabel
@onready var hp_bar: ProgressBar = $CanvasLayer/HPBar
@onready var cooldown_bar: ProgressBar = $CanvasLayer/CooldownBar

# 自機（Player）ノードへの参照（後でPlayerをGameシーンに配置した状態を想定）
@onready var player: Area2D = $Player 

@onready var bgm_player: AudioStreamPlayer2D = $BGMPlayer
@onready var boss_bgm_player: AudioStreamPlayer2D = $BossBGMPlayer

func _ready() -> void:
	animation_player.play("fade_in")
	
	# UIの初期化
	update_ui()

func _process(_delta: float) -> void:
	# クールタイムの残り時間を毎フレームゲージに反映する
	if player and has_node("Player"):
		# 自機の「SwapCooldownTimer」の残り時間（time_left）をそのままゲージのバリューにする
		cooldown_bar.value = player.get_node("SwapCooldownTimer").time_left

# UIの表示を最新にする関数
func update_ui() -> void:
	score_label.text = "SCORE: %06d" % score # 6桁のゼロ埋め表示
	hp_bar.value = player_hp

# スコアが加算されたときに外部から呼ぶ関数
func add_score(amount: int) -> void:
	score += amount
	update_ui()

# 被弾したときに外部から呼ぶ関数
func take_damage(amount: int) -> void:
	player_hp -= amount
	if player_hp < 0:
		player_hp = 0
	update_ui()
	
	if has_node("HitSEPlayer"):
		$HitSEPlayer.play()
	
	if player_hp <= 0:
		# 本来はここにリザルト画面への遷移などを書きます
		print("ゲームオーバー")
		end_game(false)

func end_game(_is_player_win: bool) -> void:
	if is_game_over: return
	is_game_over = true
	
	# オートロード変数に今回のスコアを保存
	GameManager.final_score = score
	
	await get_tree().create_timer(1.0).timeout
	
	# フェードアウト
	animation_player.play("fade_out")
	await animation_player.animation_finished
	
	# リザルト画面へ遷移
	get_tree().change_scene_to_file("res://result.tscn")

func switch_to_boss_bgm() -> void:
	# ザコ用BGMをスムーズに止める（今回は即停止ですが、Volumeを下げてもOK）
	bgm_player.stop()
	
	# ボス用BGMを再生
	boss_bgm_player.play()
	print("BGMがボス戦用に切り替わりました！")
