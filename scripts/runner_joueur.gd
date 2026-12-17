extends Area2D

const SOL := 580.0
const GRAVITE := 1700.0
const SAUT := -680.0

var vitesse_verticale := 0.0
var actif := true
var glisse := false
@onready var forme: CollisionShape2D = $Forme
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _physics_process(delta: float) -> void:
	if not actif or Transition.occupe:
		return
	var au_sol := position.y >= SOL
	if au_sol and (Input.is_action_just_pressed("haut") or Input.is_action_just_pressed("interagir")):
		vitesse_verticale = SAUT
		au_sol = false
	glisse = au_sol and Input.is_action_pressed("bas")
	vitesse_verticale += GRAVITE * delta
	position.y = minf(SOL, position.y + vitesse_verticale * delta)
	if position.y >= SOL:
		vitesse_verticale = 0.0
	forme.shape.size = Vector2(54, 30) if glisse else Vector2(32, 70)
	forme.position.y = -15.0 if glisse else -35.0
	sprite.play(&"down" if glisse else (&"jump" if position.y < SOL else &"runer"))
