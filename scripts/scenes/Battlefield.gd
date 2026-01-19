extends Node2D
class_name Battlefield

# State for 2 players (0 and 1)
# Each holds arrays of CardData
var player_states = [
	{ "deck": [], "hand": [], "discard": [], "field": [], "spheres": [] },
	{ "deck": [], "hand": [], "discard": [], "field": [], "spheres": [] }
]

# Signals to update UI (mocked)
signal hand_updated(player_id, hand)
signal field_updated(player_id, field)
signal discard_updated(player_id, discard)
signal deck_updated(player_id, deck_size)

var current_rotation = 0.0

func _ready():
	pass

func setup_deck(player_id: int, deck: Array[CardData]):
	player_states[player_id]["deck"] = deck.duplicate()
	player_states[player_id]["deck"].shuffle() # Initial shuffle
	emit_signal("deck_updated", player_id, player_states[player_id]["deck"].size())

func draw_card(player_id: int):
	var state = player_states[player_id]

	if state["deck"].is_empty():
		if state["discard"].is_empty():
			print("Player %d: Deck and Discard empty, cannot draw." % player_id)
			return
		else:
			print("Player %d: Deck empty. Shuffling discard into deck." % player_id)
			_refill_deck_from_discard(player_id)

	if not state["deck"].is_empty():
		var card = state["deck"].pop_back()
		state["hand"].append(card)
		emit_signal("hand_updated", player_id, state["hand"])
		emit_signal("deck_updated", player_id, state["deck"].size())
		print("Player %d drew %s" % [player_id, card.card_name])

func _refill_deck_from_discard(player_id: int):
	var state = player_states[player_id]
	var discard = state["discard"]

	# Move all cards from discard to deck
	state["deck"].append_array(discard)
	state["discard"].clear()

	# Shuffle deck
	state["deck"].shuffle()

	emit_signal("discard_updated", player_id, state["discard"])
	emit_signal("deck_updated", player_id, state["deck"].size())

func play_card(card: CardData, player_id: int, target_idx: int = -1):
	var state = player_states[player_id]
	if card in state["hand"]:
		state["hand"].erase(card)

		match card.card_type:
			CardData.CardType.CHARACTER:
				state["field"].append(card)
				emit_signal("field_updated", player_id, state["field"])
			CardData.CardType.SPHERE:
				state["spheres"].append(card)
			CardData.CardType.ACTION_NO_EFFECT, CardData.CardType.ACTION_WITH_EFFECT:
				# Actions go to discard after resolution (logic handled in GameManager usually, but here we move it)
				state["discard"].append(card)
				emit_signal("discard_updated", player_id, state["discard"])
			CardData.CardType.EFFECT:
				state["discard"].append(card)
				emit_signal("discard_updated", player_id, state["discard"])

		emit_signal("hand_updated", player_id, state["hand"])

func move_to_discard(card: CardData, player_id: int, from_zone: String):
	var state = player_states[player_id]
	if card in state[from_zone]:
		state[from_zone].erase(card)
		state["discard"].append(card)
		emit_signal("discard_updated", player_id, state["discard"])
		if from_zone == "field":
			emit_signal("field_updated", player_id, state["field"])

func rotate_board():
	# Visual rotation
	var target_rot = 180.0 if rotation_degrees == 0 else 0.0
	var tween = create_tween()
	tween.tween_property(self, "rotation_degrees", target_rot, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	print("Rotating board to ", target_rot)
