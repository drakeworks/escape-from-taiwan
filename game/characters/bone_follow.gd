class_name BoneFollow
extends Node
## WP-175 (KI-048, D-240): nodes that follow a skeleton's bones, in place of BoneAttachment3D. With Godot 4.2.2's
## release export templates every BoneAttachment3D logged engine errors ("Attempt to disconnect a nonexistent
## connection ... bone_pose_changed" and "already connected"), about 600 a smoke run, for the infected's and the
## guards' hit zones and the catalog's sockets. One BoneFollow per skeleton listens to the skeleton's pose_updated
## and moves its followers to their bones' poses; the followers are plain Node3D children of the skeleton, so
## their local transform is the bone's pose in skeleton space, as a BoneAttachment3D's is.

var skeleton : Skeleton3D
var followers : Array = []   # [Node3D, bone index]


## A Node3D named [param node_name] under [param sk] that follows [param bone]; null if the skeleton has no such
## bone. The follower carries meta "bone_name".
static func attach(sk: Skeleton3D, bone: String, node_name: String) -> Node3D:
	var idx := sk.find_bone(bone)
	if idx < 0:
		return null
	var f := sk.get_node_or_null(^"BoneFollow") as BoneFollow
	if f == null:
		f = BoneFollow.new()
		f.name = "BoneFollow"
		f.skeleton = sk
		sk.add_child(f)
		sk.pose_updated.connect(f.update)
	var n := Node3D.new()
	n.name = node_name
	n.set_meta(&"bone_name", bone)
	sk.add_child(n)
	n.transform = sk.get_bone_global_pose(idx)
	f.followers.append([n, idx])
	return n


## The bone a follower follows ("" for any other node).
static func bone_of(n: Node) -> String:
	return String(n.get_meta(&"bone_name", "")) if n else ""


func update() -> void:
	if skeleton == null:
		return
	var alive := 0
	for e in followers:
		var n : Node3D = e[0]
		if is_instance_valid(n):
			if n.visible:   # a hidden prop (most of the imported characters' weapons) is not moved
				n.transform = skeleton.get_bone_global_pose(e[1])
			alive += 1
	if alive < followers.size():
		followers = followers.filter(func(e): return is_instance_valid(e[0]))
