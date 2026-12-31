class_name ParcelLocker
extends LootContainer
## A parcel locker (WP-117, D-200): a bank of small doors that opens onto the parcel network's shared store
## (ParcelNetwork). One stands in every convenience store (on the +x wall by the staff door) and works while
## the store has power; others stand at the survivors' hubs (the Temple Watch's camp in Yonghe, the Harbour
## Crew's yard in Keelung) and always work. Opening it with a tracking slip for a parcel waiting here hands
## that parcel over first.
## Built with its region, before the HUD connects its containers (KI-029).

## The locker's place in the network: the store's id, or the hub's.
var locker_id := ""
## The store it stands in (power needed), or null.
var store : StoreInstance


## Builds a locker on [param parent] at [param pos] (its foot), its doors facing [param facing].
static func make(parent: Node3D, id: String, pos: Vector3, facing: Vector3, p_store: StoreInstance = null) -> ParcelLocker:
	var l := ParcelLocker.new()
	l.name = "ParcelLocker"
	l.locker_id = id
	l.store = p_store
	l.container_id = "parcel_locker/" + id
	l.persistent_storage = true
	l.slots = ParcelNetwork.SLOTS
	l.search_time = 0.0
	l.inventory_name = "Parcel Locker"
	l.text_when_closed = "Open parcel locker"
	l.text_when_open = "Close parcel locker"
	l.collision_layer = 3
	l.position = pos
	l.rotation.y = atan2(facing.x, facing.z)
	l._build_look()
	parent.add_child(l)
	return l


## In its own frame the doors face +z: 0.9 m wide (x), 1.8 m tall, 0.5 m deep.
func _build_look() -> void:
	var w := 0.9
	var h := 1.8
	var dp := 0.5
	# One mesh with three surfaces (the stores' draw-call budget, test_eft_store).
	var k := MeshKit.new()
	k.set_material("body", _mat(Color(0.82, 0.48, 0.12), 0.5))
	k.set_material("door", _mat(Color(0.88, 0.86, 0.82), 0.4))
	k.set_material("screen", _mat(Color(0.05, 0.06, 0.08), 0.2))
	k.box("body", Vector3(0, h * 0.5, 0), Vector3(w, h, dp))
	for row in 5:
		for col in 3:
			if row == 2 and col == 1:
				continue
			k.box("door", Vector3(-0.28 + col * 0.28, 0.2 + row * 0.33, dp * 0.5 + 0.005), Vector3(0.25, 0.3, 0.01))
	k.box("screen", Vector3(0, 0.2 + 2 * 0.33, dp * 0.5 + 0.005), Vector3(0.22, 0.16, 0.01))
	var mi := MeshInstance3D.new()
	mi.name = "Look"
	mi.mesh = k.commit()
	add_child(mi)
	var label := Label3D.new()
	label.text = "PARCELS"
	label.font_size = 48
	label.pixel_size = 0.004
	label.modulate = Color(1, 1, 1)
	label.position = Vector3(0, h - 0.06, dp * 0.5 + 0.012)
	add_child(label)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(w, h, dp)
	cs.shape = bs
	cs.position = Vector3(0, h * 0.5, 0)
	add_child(cs)
	add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	add_child(ap)


func _mat(c: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m


func _ready() -> void:
	super()
	add_to_group(&"parcel_locker")


func powered() -> bool:
	return store == null or store.power_on


func interact(pic) -> void:
	if is_open:
		super(pic)
		return
	if !powered():
		_hint(pic, "Parcel locker: no power.")
		return
	var holder := pic.get_parent() as Node3D if pic else null
	var inv : InventoryPD = holder.get("inventory_data") as InventoryPD if holder else null
	var lines := ParcelNetwork.collect(locker_id, inv, holder)
	if lines.size() > 0:
		_hint(pic, " ".join(lines))
	inventory_data = ParcelNetwork.make_inventory()
	super(pic)


func _hint(pic, text: String) -> void:
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)
