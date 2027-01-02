class_name OptionHelp
extends PanelContainer
## WP-254 (D-321): the right-hand side of the options page: what the setting one is on does, in a sentence or two, and for the field of view a picture of what one
## would see from where one stands (the page covers the world itself). Texts by the name the setting has on the page; test_eft_settings checks that none is missing.

const WORDS := {
	# Gameplay
	"Invert up and down when looking": "On: push the mouse or the stick forward to look down, as in an aeroplane.",
	"Mouse sensitivity": "How far the view turns when you move the mouse. Lower is steadier for aiming. The gamepad has its own setting, under Controls.",
	"Field of view": "How much you see at once. Wider shows more at the edges and makes everything look a little smaller and further away. If playing makes you queasy, try a wider view. Very wide asks a little more of the computer.",
	# Graphics
	"Window size": "How large the game's window is. Full screen uses the whole screen, so there is nothing to choose.",
	"Window mode": "Full screen is right for most. \"Exclusive\" gives the game the screen for itself. In a window you can have other programs beside it.",
	"Edge smoothing, interface": "Smooths slanted lines in the menus. Hardly needed on a sharp screen.",
	"Edge smoothing, world": "Smooths the jagged edges of buildings, wires and railings. \"Quick\" costs almost nothing; 4x and 8x are finer and cost much more.",
	"Graphics quality": "Low leaves out the soft shade in corners and the haze. Medium has both. High adds light thrown back by what is near, and reflections. Ultra adds light from the whole scene and finer haze, for strong graphics cards.",
	"Render scale": "How sharply the world is drawn, against your screen's own sharpness. Lower is softer and much faster. Try this first if the game stutters. Text stays sharp.",
	"Interface size": "How large the text, the menus and the signs on the screen are.",
	"V-sync": "On: only whole pictures are shown, so the view does not tear when you turn. Off can feel a little quicker.",
	# Audio
	"Effects": "Steps, blows, shots, doors, and the infected.",
	"Music": "The music in the menus and in the game.",
	"Voice": "What people say.",
	"Ambience": "The sounds of a place: wind, rain, the sea, the city.",
	# Controls
	"Crouch: toggle (off: hold)": "On: press once to crouch and once more to stand up. Off: you crouch for as long as you hold the key.",
	"Aim: toggle (off: hold)": "On: press once to aim and once more to stop. Off: you aim for as long as you hold the button.",
	"Sprint: toggle (off: hold; stops when you stop)": "On: press once and you run until you stop moving. Off: you run for as long as you hold the key.",
	"Gamepad look sensitivity": "How fast the view turns with the gamepad's right stick. Aiming is always slower.",
	"Head bob (comfort)": "How much the view rocks as you walk. Turn it down if it makes you queasy.",
	"Objective marker on screen": "Shows where the story goes on, and how far it is.",
	"Button prompts": "Whose button signs the game shows. \"Automatic\" shows those of the gamepad in your hands.",
	"Reset all to defaults": "Puts every key and button back to what a new player has.",
	# Accessibility
	"How hard it is": "Easy: you take half the damage, meet fewer infected and find more. Hard: you take more, meet more and find less. You can change it at any time.",
	"Show a control when it is first needed": "Shows you the key for something the first time you need it: opening the bag, blocking, running.",
	"Show subtitles for spoken lines": "Writes what people say at the foot of the screen.",
	"Subtitle size": "How large the subtitles are.",
	"Remarks between scenes": "How often Zhen and the people with him say something between the scenes of the story.",
	"HUD colours for": "Changes the colours on the screen so that they can be told apart. The row under it shows them.",
	"Camera shake when hit": "The view shakes when somebody hits you.",
	"Infection blur and vignette": "The view blurs and darkens at the edges as the infection gets worse. Off: you read it from the bar only.",
	"Reduced motion": "Keeps the view still: the menu, the head as he walks, the weapon in his hands and the shake when he is hit.",
	"Blood": "How much blood there is on people, on weapons and on the ground.",
	"Show the frame rate": "Shows at the top right how many pictures a second your computer draws. 60 is smooth.",
	"Keep a play log on this computer": "Writes down how long each act takes, where Zhen dies and when you save. It stays on this computer; nothing is sent.",
	"Open the play-log folder": "Shows the play logs in a window of your computer.",
	"Reset accessibility to defaults": "Puts everything on this page back to what a new player has.",
	# on two pages
	"Reset this page": "Puts everything on this page back to what a new player has.",
}
## For the rows of keys, which have no words of their own.
const KEYS := "Choose a box and press the new key or button. The left box is for keyboard and mouse, the right one for the gamepad. Escape leaves it as it was."
const PAGES := {"Gameplay": "How looking round feels.", "Graphics": "How the game looks, and how fast it runs.", "Audio": "How loud each kind of sound is.",
	"Bindings": KEYS, "Accessibility": "How hard the game is, and what makes it easier to read, to hear and to bear."}

var showing := ""                  # the setting told about now (tests)
var _head : Label
var _text : Label
var _view : PanelContainer         # the picture of the field of view
var _port : SubViewport
var _eye : Camera3D
var _fov := 75.0


func _ready() -> void:
	name = "Help"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override(&"separation", 10)
	add_child(v)
	_head = UILook.heading("")
	_head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_head)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_text)
	_view = PanelContainer.new()
	_view.name = "View"
	_view.add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.hide()
	v.add_child(_view)


## What the setting is called on the page whose row, switch or button [param c] is; "" if it is none.
static func name_of(c: Control) -> String:
	if c is Button and !(c is OptionButton) and c.theme_type_variation != &"KeyButton":
		return (c as Button).text
	var row := c
	while row and !(row is HBoxContainer):
		row = row.get_parent() as Control
	if row == null:
		return ""
	for l in row.get_children():
		if l is Label:
			return (l as Label).text
	return ""


static func words_for(title: String, c: Control = null) -> String:
	if WORDS.has(title):
		return WORDS[title]
	return KEYS if c and ((c is Button and c.theme_type_variation == &"KeyButton") or !c.find_children("*", "Button", true, false).filter(func(b): return b.theme_type_variation == &"KeyButton").is_empty()) else ""


## Every setting under [param page] tells about itself when one is on it, with the mouse or with the keys.
func listen(page: Control) -> void:
	for c : Control in page.find_children("*", "Control", true, false):
		if (c is BaseButton or c is Range or c is HBoxContainer) and !(c is ScrollBar) and !c.has_meta(&"told"):
			c.set_meta(&"told", true)
			if !(c is HBoxContainer) and words_for(name_of(c)) != "":
				c.set_meta(&"words", words_for(name_of(c)))
			c.mouse_entered.connect(tell.bind(c))
			if !(c is HBoxContainer):
				c.focus_entered.connect(tell.bind(c))


## Where there is no room for this panel ([param on] false), the same words come up under the mouse.
func under_the_mouse(on: bool, pages: Array[Node]) -> void:
	for p in pages:
		for c : Control in p.find_children("*", "Control", true, false):
			if c.has_meta(&"words"):
				c.tooltip_text = c.get_meta(&"words") if on else ""


func tell(c: Control) -> void:
	var title := name_of(c)
	var words := words_for(title, c)
	if words != "":
		_say(title, words)


## What a page is for, until one is on a setting.
func page_opened(page: String, title: String) -> void:
	_say(title, PAGES.get(page, ""))


func _say(title: String, words: String) -> void:
	showing = title
	_head.text = title.split(":")[0].split(" (")[0]
	_text.text = words
	_picture(title == "Field of view")


## The field of view has been moved.
func set_fov(fov: float) -> void:
	_fov = fov
	if _eye:
		_eye.fov = fov


## What he would see from where he stands, drawn small. Not at the title, where there is no world.
func _picture(on: bool) -> void:
	var cam := get_viewport().get_camera_3d() if on and is_inside_tree() else null
	_view.visible = cam != null
	if cam == null:
		if _port:
			_port.queue_free()
			_port = null
			_eye = null
			for c in _view.get_children():
				c.queue_free()
		return
	if _port:
		return
	var whole := get_viewport().get_visible_rect().size
	_port = SubViewport.new()
	_port.size = Vector2i(640, roundi(640.0 * whole.y / maxf(whole.x, 1.0)))
	_port.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	_port.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_eye = Camera3D.new()
	_eye.near = cam.near
	_eye.far = cam.far
	_eye.cull_mask = cam.cull_mask
	_eye.environment = cam.environment
	_eye.attributes = cam.attributes
	_eye.fov = _fov
	_port.add_child(_eye)
	_view.add_child(_port)
	_eye.global_transform = cam.global_transform
	var t := TextureRect.new()
	t.texture = _port.get_texture()
	t.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	t.custom_minimum_size.y = maxf(custom_minimum_size.x - 40.0, 200.0) * whole.y / maxf(whole.x, 1.0)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.add_child(t)
