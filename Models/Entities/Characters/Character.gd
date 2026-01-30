@abstract
class_name Character extends Entity


# Characters State
var E_DefaultCharacterStateMachine : PackedScene = preload("res://Models/Entities/Characters/CharacterStateMachine.tscn")
var P_CharacterStateMachine : LimboHSM

func P_InitializeCharacterStateSystem():
	P_CharacterStateMachine = E_DefaultCharacterStateMachine.instantiate() as LimboHSM
	add_child(P_CharacterStateMachine)

# Characters Animation
@export var P_CharacterAnimationPlayer : AnimationPlayer
@export var P_CharacterAnimationTree : AnimationTree


#region Nexus System
@export_category("Nexus System")
#region Movement Shard (Feature)
@export_group("Movement Shard")
var P_MovementShard : Movement3DShard
@export var P_EnableMovementFeature : bool = false
@export var P_MovementShardData : Movement3DShardData
## Function To Set Movment Shard (Feature) Active or Not
func E_SetMovementShard(_active : bool = true)->void:
	if _active :
		P_MovementShard = Movement3DShard.new(P_MovementShardData)
		P_NexusSystem.P_RegisterShard(P_MovementShard)
		P_MovementShard.P_EnableShard(self,P_NexusSystem)
	else :
		P_NexusSystem.P_RemoveShard(&"Movement3DShard")
		if is_instance_valid(P_MovementShard) : 
			P_MovementShard.queue_free()
#endregion Movement Shard (Feature)
@export_group("Camera Shard")
@export var P_EnableCameraFeature : bool = false

#region Controller Shard (Feature)
@export_group("Controller Shard")
@export var P_EnableControllerShard : bool = false
var P_ControllerShard : ControllerShard
func E_SetControllerShard(_active : bool)->void:
	if _active :
		P_ControllerShard = ControllerShard.new()
		P_ControllerShard.P_ConstructShard(self,P_NexusSystem)
	else:
		if is_instance_valid(P_ControllerShard):
			P_ControllerShard.P_DestroyShard()
#endregion Controller Shard (Feature)


func E_InitializeNexusSystem()->void:
	P_NexusSystem = Nexus.new()
	E_SetMovementShard(P_EnableMovementFeature)
	E_SetControllerShard(P_EnableControllerShard)
	if P_EnableCameraFeature:
		pass

#endregion Nexus System

#region Physics System


#endregion Physics System

func _ready() -> void:
	E_InitializeNexusSystem()
	

func _enter_tree() -> void:
	P_InitializeCharacterStateSystem()
	
