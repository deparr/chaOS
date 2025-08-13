extends Node

@warning_ignore_start("unused_signal")

# game management
## all game windows should start playing
signal games_start
## all game windows should stop playing
signal games_end

signal password_attempt(String)
signal password_result(bool)

# scoring
signal global_score_update(int)

# game windows
signal mini_game_over(GameNode, bool)
signal global_game_over

signal login_transition
