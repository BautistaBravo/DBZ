extends Node
class_name CardDatabase

# In a real project, this would scan a directory like "res://cards/" for .tres files.
# For this implementation, we will allow registering cards or providing a mock list.

var all_cards: Array[CardData] = []

func _ready():
	# In a real game, we might load these here.
	pass

func register_card(card: CardData):
	if not card in all_cards:
		all_cards.append(card)

func get_all_cards() -> Array[CardData]:
	return all_cards

func get_card_by_name(name: String) -> CardData:
	for c in all_cards:
		if c.card_name == name:
			return c
	return null
