extends CanvasGroup

@onready var continuer: Button = $ButtonContinuer
@onready var menu: CanvasLayer = owner.get_node("MenuSauvegarde")


func _ready() -> void:
	continuer.visible = SaveSystem.slot_existe(0)
	continuer.pressed.connect(func():
		SaveSystem.charger(0)
	)
	$ButtonSauvegardes.pressed.connect(func():
		menu.ouvrir(false)
	)
	SaveSystem.erreur_survenue.connect(func(_message):
		continuer.visible = SaveSystem.slot_existe(0)
	)
	SaveSystem.sauvegarde_effectuee.connect(func(_slot):
		continuer.visible = SaveSystem.slot_existe(0)
	)
	SaveSystem.sauvegarde_supprimee.connect(func(_slot):
		continuer.visible = SaveSystem.slot_existe(0)
	)
