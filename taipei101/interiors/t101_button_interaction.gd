extends InteractionComponent
## Interaction component of [T101Button]: forwards the interaction to the button.

func interact(pic) -> void:
	(get_parent() as T101Button).press(pic)
