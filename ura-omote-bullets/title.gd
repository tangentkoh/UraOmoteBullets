extends Control

# 難易度を表示・変更するボタン
@onready var difficulty_button: Button = $VBoxContainer/DifficultyButton
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	update_difficulty_button_text()

func _process(_delta: float) -> void:
	# 【仕様追加】Xキー（swapアクション）で難易度変更
	if Input.is_action_just_pressed("swap"):
		_on_difficulty_button_pressed()
		
	# 【仕様追加】Zキー（shootアクション）でゲームスタート
	if Input.is_action_just_pressed("shoot"):
		start_game()

# 難易度ボタンがクリックされた時（またはXキーが押された時）
func _on_difficulty_button_pressed() -> void:
	GameManager.toggle_difficulty()
	update_difficulty_button_text()

# ボタンのテキストを更新する
func update_difficulty_button_text() -> void:
	difficulty_button.text = "Level: " + GameManager.get_difficulty_name()

# ゲーム開始処理（Zキーまたはスタートボタン共通）
func _on_start_button_pressed() -> void:
	start_game()

func start_game() -> void:
	# 連打防止
	set_process(false)
	$VBoxContainer/StartButton.disabled = true
	
	animation_player.play("fade_out")
	await animation_player.animation_finished
	get_tree().change_scene_to_file("res://game.tscn")
