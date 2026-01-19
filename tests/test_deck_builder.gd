extends Node

var deck_builder: DeckBuilder
var deck_manager: DeckManager
var card_db: CardDatabase

func _ready():
	print("--- Starting DeckBuilder Tests ---")

	deck_manager = DeckManager.new()
	add_child(deck_manager)

	card_db = CardDatabase.new()
	add_child(card_db)

	deck_builder = DeckBuilder.new()
	deck_builder.deck_manager = deck_manager
	deck_builder.card_database = card_db
	add_child(deck_builder)

	test_limits()
	test_validation_size()

	print("--- DeckBuilder Tests Completed ---")
	# get_tree().quit()

func create_card(name: String, type) -> CardData:
	var c = CardData.new()
	c.card_name = name
	c.card_type = type
	return c

func test_limits():
	print("\n[Test] Card Limits")
	deck_builder.clear_deck()

	# Test Character Limit (1)
	var char_card = create_card("Goku", CardData.CardType.CHARACTER)

	var res1 = deck_builder.add_card(char_card)
	var res2 = deck_builder.add_card(char_card)

	if res1 == true and res2 == false:
		print("PASS: Character limit enforced (1 max).")
	else:
		print("FAIL: Character limit broken. (%s, %s)" % [res1, res2])

	# Test Action Limit (3)
	deck_builder.clear_deck()
	var action_card = create_card("Punch", CardData.CardType.ACTION_NO_EFFECT)

	deck_builder.add_card(action_card)
	deck_builder.add_card(action_card)
	deck_builder.add_card(action_card) # 3rd
	var res4 = deck_builder.add_card(action_card) # 4th

	if deck_builder.current_deck.size() == 3 and res4 == false:
		print("PASS: Action limit enforced (3 max).")
	else:
		print("FAIL: Action limit broken. Size: %d" % deck_builder.current_deck.size())

func test_validation_size():
	print("\n[Test] Deck Size Validation (> 40)")
	deck_builder.clear_deck()

	# Create 40 distinct cards (or same cards, limits apply per card name)
	# To reach 41, we need multiple distinct cards because of the 3-limit.
	# 41 cards / 3 copies per card = ~14 distinct cards needed.

	var cards_needed = 41
	var distinct_count = 0

	while deck_builder.current_deck.size() < 40:
		distinct_count += 1
		var c = create_card("Card_%d" % distinct_count, CardData.CardType.SPHERE)
		# Add 3 copies
		deck_builder.add_card(c)
		deck_builder.add_card(c)
		deck_builder.add_card(c)

	# Trim to exactly 40
	while deck_builder.current_deck.size() > 40:
		deck_builder.current_deck.pop_back()

	print("Current Deck Size: ", deck_builder.current_deck.size())

	if deck_builder.validate_deck() == false:
		print("PASS: 40 cards is invalid (needs > 40).")
	else:
		print("FAIL: 40 cards accepted as valid.")

	# Add 1 more
	var final_card = create_card("Final_Card", CardData.CardType.SPHERE)
	deck_builder.add_card(final_card)

	print("Current Deck Size: ", deck_builder.current_deck.size())

	if deck_builder.validate_deck() == true:
		print("PASS: 41 cards is valid.")
	else:
		print("FAIL: 41 cards rejected.")
