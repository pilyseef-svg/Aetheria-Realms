extends Node

signal inventory_changed
signal survival_changed

var health := 100.0
var stamina := 100.0
var hunger := 100.0
var thirst := 100.0
var inventory: Dictionary = {"Wood": 0, "Stone": 0, "Copper": 0, "Iron": 0, "Celesta": 0, "Void": 0, "Seeds": 5, "Wheat": 0}
var autosave_elapsed := 0.0

func _ready() -> void:
	load_game()

func _process(delta: float) -> void:
	autosave_elapsed += delta
	hunger = maxf(0.0, hunger - delta * 0.018)
	thirst = maxf(0.0, thirst - delta * 0.028)
	if autosave_elapsed >= 30.0:
		autosave_elapsed = 0.0
		save_game()
	survival_changed.emit()

func add_item(item_name: String, amount: int = 1) -> void:
	inventory[item_name] = int(inventory.get(item_name, 0)) + amount
	inventory_changed.emit()
	save_game()

func save_game() -> void:
	var data := ConfigFile.new()
	data.set_value("survival", "health", health)
	data.set_value("survival", "stamina", stamina)
	data.set_value("survival", "hunger", hunger)
	data.set_value("survival", "thirst", thirst)
	data.set_value("inventory", "items", inventory)
	data.save("user://aetheria_save.cfg")

func load_game() -> void:
	var data := ConfigFile.new()
	if data.load("user://aetheria_save.cfg") != OK:
		return
	health = float(data.get_value("survival", "health", 100.0))
	stamina = float(data.get_value("survival", "stamina", 100.0))
	hunger = float(data.get_value("survival", "hunger", 100.0))
	thirst = float(data.get_value("survival", "thirst", 100.0))
	inventory = data.get_value("inventory", "items", inventory)
	if not inventory.has("Seeds"):
		inventory["Seeds"] = 5
	if not inventory.has("Wheat"):
		inventory["Wheat"] = 0
