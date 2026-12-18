extends Control

@onready var score_label: Label = $VBoxContainer/ScoreLabel
@onready var animation_player: AnimationPlayer = $CanvasLayer/AnimationPlayer

func _ready() -> void:
	# 基礎スコアに難易度倍率を掛け算する
	var raw_score = GameManager.final_score
	var multiplier = GameManager.get_score_multiplier()
	var final_calculated_score = int(raw_score * multiplier)
	
	# 難易度名も添えてスコアを表示
	score_label.text = "Level: %s\nScore: %06d" % [GameManager.get_difficulty_name(), final_calculated_score]
	
	animation_player.play("fade_in")

func _process(_delta: float) -> void:
	# 【仕様追加】Zキー（shootアクション）でタイトルに戻る
	if Input.is_action_just_pressed("shoot"):
		return_to_title()

# ボタンがクリックされた時
func _on_back_to_title_button_pressed() -> void:
	return_to_title()

func return_to_title() -> void:
	set_process(false)
	GameManager.final_score = 0
	get_tree().change_scene_to_file("res://title.tscn")
