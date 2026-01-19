extends Node
class_name DeckBuilder

# Dependencies
var deck_manager: DeckManager
var card_database: CardDatabase

# State
var current_deck: Array[CardData] = []
var _card_counts: Dictionary = {}

# Constants
const MIN_DECK_SIZE = 41 # "Mas de 40" implies > 40.
const MAX_COPIES_DEFAULT = 3
const MAX_COPIES_CHARACTER = 1

signal deck_updated(current_count: int)
signal message_log(msg: String)

func _ready():
	# We attempt to find managers if they exist in the tree, otherwise we might need them injected.
	# For standalone usage, we assume they might be children or singletons.
	pass

func set_deck(deck: Array[CardData]):
	current_deck = deck
	_rebuild_card_counts()
	emit_signal("deck_updated", current_deck.size())

func _rebuild_card_counts():
	_card_counts.clear()
	for card in current_deck:
		var card_name = card.card_name
		_card_counts[card_name] = _card_counts.get(card_name, 0) + 1

func clear_deck():
	current_deck.clear()
	_card_counts.clear()
	emit_signal("deck_updated", 0)

func get_card_count(card_name: String) -> int:
	return _card_counts.get(card_name, 0)

func add_card(card: CardData) -> bool:
	var current_count = get_card_count(card.card_name)
	var limit = MAX_COPIES_DEFAULT

	if card.card_type == CardData.CardType.CHARACTER:
		limit = MAX_COPIES_CHARACTER

	if current_count >= limit:
		emit_signal("message_log", "Cannot add card %s: Limit of %d reached." % [card.card_name, limit])
		return false

	current_deck.append(card)
	var card_name = card.card_name
	_card_counts[card_name] = _card_counts.get(card_name, 0) + 1
	emit_signal("deck_updated", current_deck.size())
	emit_signal("message_log", "Added %s to deck." % card.card_name)
	return true

func remove_card(card: CardData) -> bool:
	# Find instance of card with same name/id
	var found_idx = -1
	for i in range(current_deck.size()):
		if current_deck[i].card_name == card.card_name:
			found_idx = i
			break

	if found_idx != -1:
		current_deck.remove_at(found_idx)
		var card_name = card.card_name
		_card_counts[card_name] = _card_counts.get(card_name, 0) - 1
		if _card_counts[card_name] == 0:
			_card_counts.erase(card_name)
		emit_signal("deck_updated", current_deck.size())
		emit_signal("message_log", "Removed %s from deck." % card.card_name)
		return true

	return false

func validate_deck() -> bool:
	if current_deck.size() < MIN_DECK_SIZE:
		emit_signal("message_log", "Deck Invalid: Must have more than 40 cards (Current: %d)." % current_deck.size())
		return false
	return true

func save_current_deck(slot_index: int):
	if not deck_manager:
		push_error("DeckManager not assigned")
		return

	if validate_deck():
		deck_manager.save_deck(slot_index, current_deck)
		emit_signal("message_log", "Deck saved to slot %d." % slot_index)
	else:
		emit_signal("message_log", "Failed to save: Deck invalid.")
