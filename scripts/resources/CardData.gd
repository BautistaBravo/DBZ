extends Resource
class_name CardData

enum CardType {
	SPHERE,
	CHARACTER,
	ACTION_NO_EFFECT,
	ACTION_WITH_EFFECT,
	EFFECT
}

@export var card_name: String
@export var card_type: CardType
@export var cost: int
@export var atk: int = 0
@export var def: int = 0
@export_multiline var description: String

# For Actions: Name of the character required on the field.
@export var character_dependency: String = ""

# For Effects: We could attach a script or use an ID.
# For simplicity, we can use an identifier or a signal based approach.
@export var effect_id: String = ""
