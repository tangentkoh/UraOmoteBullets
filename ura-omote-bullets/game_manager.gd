extends Node

# 最終スコア保存用
var final_score: int = 0

# 難易度の定義（0: Easy, 1: Normal, 2: Hard, 3: Lunatic）
var current_difficulty: int = 0

# 各難易度の名前（ボタン表示用）
const DIFFICULTY_NAMES = ["EASY", "NORMAL", "HARD", "LUNATIC"]

# 各難易度のスコア倍率
const SCORE_MULTIPLIERS = [0.8, 1.0, 1.2, 1.5]

# 各難易度のスワップ無敵時間（秒）
const SWAP_INVINCIBLE_TIMES = [0.75, 0.5, 0.25, 0.0]

# 難易度を変更する関数（Xキーやボタンで呼ばれると、0➔1➔2➔3➔0 とループする）
func toggle_difficulty() -> void:
	current_difficulty = (current_difficulty + 1) % 4
	print("難易度変更: ", DIFFICULTY_NAMES[current_difficulty])

# 現在の難易度の名前を取得する便利関数
func get_difficulty_name() -> String:
	return DIFFICULTY_NAMES[current_difficulty]

# 現在の難易度の無敵時間を取得する便利関数
func get_invincible_time() -> float:
	return SWAP_INVINCIBLE_TIMES[current_difficulty]

# 現在の難易度のスコア倍率を取得する便利関数
func get_score_multiplier() -> float:
	return SCORE_MULTIPLIERS[current_difficulty]
