extends Node
class_name DeckManager

const MAX_DECKS = 10
const DECK_DIR = "user://decks/"

func _ready():
	var dir = DirAccess.open("user://")
	if not dir.dir_exists("decks"):
		dir.make_dir("decks")

func get_deck_path(slot_index: int) -> String:
	return DECK_DIR + "deck_%d.json" % slot_index

func save_deck(slot_index: int, deck_data: Array) -> void:
	# deck_data expected to be Array of resource paths (Strings) or CardData
	# If CardData, we extract resource_path.
	if slot_index < 0 or slot_index >= MAX_DECKS:
		push_error("Invalid deck slot index")
		return

	var paths: Array[String] = []
	for item in deck_data:
		if item is CardData:
			paths.append(item.resource_path)
		elif item is String:
			paths.append(item)

	var file = FileAccess.open(get_deck_path(slot_index), FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(paths))
		file.close()

func load_deck(slot_index: int) -> Array[CardData]:
	if slot_index < 0 or slot_index >= MAX_DECKS:
		return []

	var path = get_deck_path(slot_index)
	if not FileAccess.file_exists(path):
		return []

	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		return []

	var content = file.get_as_text()
	var json = JSON.new()
	var error = json.parse(content)
	if error != OK:
		push_error("Failed to parse deck file: " + path)
		return []

	var paths = json.data
	var cards: Array[CardData] = []

	if paths is Array:
		for card_path in paths:
			if ResourceLoader.exists(card_path):
				var card = load(card_path) as CardData
				if card:
					cards.append(card)

	return cards

func _exit_tree():
	pass
