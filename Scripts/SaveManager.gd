class_name SaveManager
extends RefCounted

const SAVE_PATH := "user://game_save.cfg"

static func save_game(state: GameState) -> bool:
	return state.save_to(SAVE_PATH)

static func load_game(state: GameState) -> bool:
	return state.load_from(SAVE_PATH)

static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)
