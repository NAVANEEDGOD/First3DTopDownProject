class_name CharacterStateMachine
extends LimboHSM


@onready var P_SpawnState: LimboState = $Spawn
@onready var P_IdleState: LimboState = $Idle
@onready var P_MoveWalkState: LimboState = $MoveWalk
@onready var P_MoveRunState: LimboState = $MoveRun
@onready var P_JumpState: LimboState = $Jump
@onready var P_CrouchState: LimboState = $Crouch
@onready var P_DeathState: LimboState = $Death
@onready var P_ReSpawnState: LimboState = $ReSpawn

func _ready() -> void:
	initial_state = P_SpawnState


func _setup() -> void:
	pass
