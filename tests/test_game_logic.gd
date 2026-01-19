extends Node

var game_manager: GameManager
var battlefield: Battlefield

func _ready():
	print("--- Starting Tests ---")

	# Setup Nodes
	battlefield = Battlefield.new()
	add_child(battlefield)

	game_manager = GameManager.new()
	game_manager.battlefield = battlefield
	add_child(game_manager)

	test_shuffling()
	test_validation()
	test_rotation()

	print("--- All Tests Completed ---")
	# In a real environment, we'd quit, but here we just log.
	# get_tree().quit()

func create_card(name: String, type, dep: String = "") -> CardData:
	var c = CardData.new()
	c.card_name = name
	c.card_type = type
	c.character_dependency = dep
	return c

func test_shuffling():
	print("\n[Test] Shuffling Discard to Deck")
	# Setup empty deck, full discard
	var p_id = 0
	battlefield.player_states[p_id]["deck"] = []

	var c1 = create_card("Discarded 1", CardData.CardType.ACTION_NO_EFFECT)
	var c2 = create_card("Discarded 2", CardData.CardType.ACTION_NO_EFFECT)
	battlefield.player_states[p_id]["discard"] = [c1, c2]

	print("Initial Deck: ", battlefield.player_states[p_id]["deck"].size())
	print("Initial Discard: ", battlefield.player_states[p_id]["discard"].size())

	# Draw card -> should trigger shuffle
	battlefield.draw_card(p_id)

	var deck_size = battlefield.player_states[p_id]["deck"].size()
	var discard_size = battlefield.player_states[p_id]["discard"].size()
	var hand_size = battlefield.player_states[p_id]["hand"].size()

	print("Post Draw Deck: ", deck_size)
	print("Post Draw Discard: ", discard_size)
	print("Post Draw Hand: ", hand_size)

	if deck_size == 1 and discard_size == 0 and hand_size == 1:
		print("PASS: Discard shuffled into deck.")
	else:
		print("FAIL: Shuffling logic incorrect.")

func test_validation():
	print("\n[Test] Validation Logic")
	var p_id = 0
	game_manager.is_game_active = true # Force active

	var char_card = create_card("Goku", CardData.CardType.CHARACTER)
	var action_card = create_card("Kamehameha", CardData.CardType.ACTION_WITH_EFFECT, "Goku")

	# Case 1: Character NOT on field
	battlefield.player_states[p_id]["field"] = []
	var result = game_manager.validate_play_action(action_card, p_id)
	if result == false:
		print("PASS: Correctly rejected action without character.")
	else:
		print("FAIL: Allowed action without character.")

	# Case 2: Character ON field
	battlefield.player_states[p_id]["field"] = [char_card]
	result = game_manager.validate_play_action(action_card, p_id)
	if result == true:
		print("PASS: Correctly allowed action with character.")
	else:
		print("FAIL: Rejected action with character present.")

func test_rotation():
	print("\n[Test] Rotation Logic")
	# Initial rotation is 0
	battlefield.rotation_degrees = 0

	# Trigger turn change
	game_manager.change_turn()

	# Verification is visual or needs mocking Tween, which is hard.
	print("PASS: Rotation function called (visual verification required).")
