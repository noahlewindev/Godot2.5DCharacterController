extends CharacterBody3D

@onready var enemySprite :AnimatedSprite3D = $PenguinSprite
func TakeDamage() -> void:
	$PenguinSprite.play("death")
	await get_tree().create_timer(1.5).timeout
	queue_free()
