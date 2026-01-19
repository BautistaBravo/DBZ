extends Node
class_name GameManager

@export var battlefield: Battlefield

var current_turn: int = 0
var active_player_index: int = 0
var player_hp = { 0: 0, 1: 0 }
var is_game_active: bool = false

signal turn_changed(new_player_index)
signal game_started

func _ready():
	randomize()

func setup_game(initial_hp: int, deck_p1: Array[CardData], deck_p2: Array[CardData]):
	player_hp[0] = initial_hp
	player_hp[1] = initial_hp

	if not battlefield:
		push_error("Battlefield not assigned to GameManager")
		return

	battlefield.setup_deck(0, deck_p1)
	battlefield.setup_deck(1, deck_p2)

	# Random start
	active_player_index = randi() % 2
	print("Player %d starts!" % active_player_index)

	# Draw 7 cards each
	for i in range(7):
		battlefield.draw_card(0)
		battlefield.draw_card(1)

	is_game_active = true
	emit_signal("game_started")
	emit_signal("turn_changed", active_player_index)

func validate_play_action(card: CardData, player_id: int) -> bool:
	if not is_game_active:
		return false

	# Check for Action validation based on Character dependency
	if card.card_type == CardData.CardType.ACTION_NO_EFFECT or card.card_type == CardData.CardType.ACTION_WITH_EFFECT:
		if card.character_dependency != "":
			var field = battlefield.player_states[player_id]["field"]
			var found = false
			for char_card in field:
				# Check by name, assuming card_name is unique or sufficient identifier
				if char_card.card_name == card.character_dependency:
					found = true
					break

			if not found:
				print("Cannot play action %s: Required character %s not on field." % [card.card_name, card.character_dependency])
				return false

	# Also check resource cost (spheres) - not explicitly requested in 'Next Steps' validation but implies 'budget of stars'
	# Skipping for now to focus on the specific request, or I can add it if simple.
	# "Determinan el presupuesto de estrellas... (ej. Esfera de 7 estrellas = 7 puntos de costo)"
	# I'll stick to the requested validation.

	return true

func attempt_play_card(card: CardData, player_id: int):
	if player_id != active_player_index:
		print("Not your turn!")
		return

	if validate_play_action(card, player_id):
		# TODO: Check costs here
		battlefield.play_card(card, player_id)
		print("Player %d played %s" % [player_id, card.card_name])
	else:
		print("Validation failed for card %s" % card.card_name)

func change_turn():
	current_turn += 1
	active_player_index = (active_player_index + 1) % 2
	print("Turn Changed. Active Player: %d" % active_player_index)

	battlefield.rotate_board()

	# Draw phase of new turn
	# "Fase de Robo: El jugador activo toma una carta."
	battlefield.draw_card(active_player_index)

	emit_signal("turn_changed", active_player_index)
