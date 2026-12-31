class_name T101Shapes
## Collision shapes for streamed Taipei 101 geometry (WP-051): attached through the body's shape owner API
## instead of CollisionShape3D child nodes. Floors are built on a worker thread, and in Godot 4.2 a
## CollisionShape3D parented off the main thread cannot read its own transform (a read thread guard), so
## the shape would sit at the body's origin and log an error. Shape owners take the transform directly.


## Adds [param shape] to [param body] at [param xform] (body space). Returns the shape owner id.
static func attach(body: CollisionObject3D, shape: Shape3D, xform := Transform3D.IDENTITY) -> int:
	var owner_id := body.create_shape_owner(body)
	body.shape_owner_add_shape(owner_id, shape)
	body.shape_owner_set_transform(owner_id, xform)
	return owner_id


## Box of [param size] at [param xform].
static func box(body: CollisionObject3D, size: Vector3, xform := Transform3D.IDENTITY) -> int:
	var b := BoxShape3D.new()
	b.size = size
	return attach(body, b, xform)
