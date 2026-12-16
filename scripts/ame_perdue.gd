extends Pnj

var occupe := false
@onready var choix: CanvasLayer = $Choix


func _ready() -> void:
	super()
	if GameState.a_drapeau("flamme_gardee"):
		queue_free()


func interagir() -> void:
	if occupe:
		return
	if not GameState.a_objet("Lanterne"):
		await Dialogue.jouer("ame_sans_lanterne")
		return
	if GameState.a_drapeau("flamme_partagee"):
		await Dialogue.jouer("ame_remerciement")
		return
	occupe = true
	GameState.controles_bloques = true
	await Dialogue.jouer("ame_demande")
	choix.visible = true
	$Choix/Fond/Partager.grab_focus()


func _choisir(partager: bool) -> void:
	if not occupe or not choix.visible:
		return
	choix.visible = false
	GameState.poser_drapeau("flamme_partagee" if partager else "flamme_gardee")
	GameState.poser_drapeau("choix_flamme_fait")
	await Dialogue.jouer("ame_partage" if partager else "ame_refus")
	GameState.controles_bloques = false
	occupe = false
	if not partager:
		queue_free()
