## Handle All Input To Control The Character
class_name ControllerShard extends Shard

func P_GetShardName()->StringName:
	return &"ControllerShard"

func P_ConstructShard(_owner : Entity , _nexus :Nexus)->void:
	P_ShardOwner = _owner
	P_ShardNexus = _nexus
	P_ShardNexus.P_RegisterShard(self)
	P_ShardOwner.add_child(self)

func P_DestroyShard()->void:
	P_ShardNexus.P_RemoveShard(&"ControllerShard")
	queue_free()

var P_MoveXAxis : float
var P_MoveYAxis : float
var P_MoveZAxis : float
var P_MoveDirection : Vector3

var P_LookXAxis : float
var P_LookYAxis : float
var P_LookZAxis : float
var P_LookDirection : Vector3

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	P_MoveXAxis = Input.get_axis("move_left","move_right")
	P_MoveYAxis = Input.get_axis("move_down","move_up")
	P_MoveZAxis = Input.get_axis("move_back","move_front")
	P_MoveDirection = Vector3(P_MoveXAxis,P_MoveYAxis,P_MoveZAxis)
	
	P_LookXAxis = Input.get_axis("look_left","look_right")
	P_LookYAxis = Input.get_axis("look_down","look_up")
	P_LookZAxis = Input.get_axis("look_back","look_front")
	P_LookDirection = Vector3(P_LookXAxis,P_LookYAxis,P_LookZAxis)

func _input(event: InputEvent) -> void:
	pass
	#Development Only
	print(P_MoveDirection)
