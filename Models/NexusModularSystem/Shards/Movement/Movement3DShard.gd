class_name Movement3DShard
extends Shard

func P_GetShardName()->StringName:
	return &"Movement3DShard"

func P_EnableShard(_owner : Entity , _nexus :Nexus)->void:
	P_ShardOwner = _owner
	P_ShardNexus = _nexus
	self._EntityBody = _owner.P_EntityCollision

func P_ConstructShard(_owner : Entity , _nexus :Nexus)->void:
	P_ShardOwner = _owner
	P_ShardNexus = _nexus
	P_ShardNexus.P_RegisterShard(self)
	P_ShardOwner.add_child(self)

func P_DestroyShard()->void:
	P_ShardNexus.P_RemoveShard(&"ControllerShard")
	queue_free()

#@export var EntityAnimation3D : _EntityAnimation3D_
@export var _EntityBody : CollisionShape3D
@export var EntityCamera : PhantomCamera3D # Maybe Need To FIX
@export var DefaultCameraAnchor : SpringArm3D 

#var _CameraShard : Camera3DShard
var _CameraShard : Node

#region Other Shard Required
var P_ControllerShard : ControllerShard

#endregion Other Shard Required


#region Movement State

signal OnEntityMovementModeChange(value:MovementMode)

enum MovementMode {
	NONE,
	WALKING,
	RUNNING,
	SPRINTING
}

var _MovementMode : MovementMode = MovementMode.RUNNING : 
	set(new_mode):
		if new_mode != _MovementMode:
			_MovementMode = new_mode
			match _MovementMode:
				MovementMode.WALKING :
					pass
					StandSpeed = WalkSpeed
					MovementSpeed = StandSpeed
				MovementMode.RUNNING :
					pass
					StandSpeed = _DefaultRunJogSpeed
					MovementSpeed = StandSpeed
				MovementMode.SPRINTING :
					pass
					StandSpeed = SprintSpeed
					MovementSpeed = StandSpeed
			OnEntityMovementModeChange.emit(_MovementMode)
		#print(_MovementMode)

var _InputValueSprint : float = 0.0

#endregion

#region Movement Attribute

var E_MovementShardData : Movement3DShardData

var MovementSpeed : float = 0.0

@export var WalkSpeed : float = 0.0
@export var RunSpeed : float = 0.0
@export var JogSpeed : float = 0.0
var _DefaultRunJogSpeed = 0.0
@export var SprintSpeed : float = 0.0 :
	set(new):
		SprintSpeed = new
		StandSpeed = SprintSpeed
@export var StandSpeed : float = 0.0

var _CalculatedVelocity : Vector3 = Vector3.ZERO
var _VerticalVelocity : float = 0.0

#endregion

#region Helper Attribute

var _ZAxis : Vector3
var _XAxis : Vector3
var _MoveDirection : Vector3
var _LastMoveDirection : Vector3
var _InputMoveDirection : Vector3
var _RangedMovementSpeed : float # Movement Base On Input value
var _HelperInputMoveDirection : Vector3

# Look At
var _LookAt : Vector3
var _LookAtDirection : Vector3
#endregion



#region Initialization

func _init(_data:Movement3DShardData) -> void:
	pass
	E_MovementShardData = _data


func _ready() -> void:
	
	_DefaultRunJogSpeed = RunSpeed
	StandSpeed = _DefaultRunJogSpeed
	MovementSpeed = StandSpeed
	
	RequestEndDash.connect(Callable(self,"OnRequestEndDash"))

func _process(delta: float) -> void:
	pass
	if !P_ShardOwner and !P_ShardNexus : return
	
	if !is_instance_valid(P_ControllerShard):
		P_ControllerShard = P_ShardNexus.P_Shards.get("ControllerShard")
	
	if !is_instance_valid(_CameraShard):
		_CameraShard = P_ShardNexus.P_Shards.get("Camera3DShard")

#endregion

func SetZeroMovement():
	P_ShardOwner.velocity = Vector3.ZERO
	_RangedMovementSpeed = 0.0
	_InputMoveDirection = Vector3.ZERO


func MovementDisableProcess(delta:float)->void:
	pass
	_ZAxis = DefaultCameraAnchor.global_basis.z
	_ZAxis.y = 0.0
	_ZAxis = _ZAxis.normalized()
		
	_XAxis = DefaultCameraAnchor.global_basis.x
	_XAxis.y = 0.0
	_XAxis = _XAxis.normalized()
	_CameraShard.CameraProcess(_ZAxis,_XAxis,delta)
	P_ShardOwner.get_gravity()
	P_ShardOwner.velocity -= P_ShardOwner.get_gravity()


func MovementProcess(delta: float) -> float: ## Return The Stamina Consume
	if P_ShardOwner.EntityStateMachine._DeathState.is_active(): 
		P_ShardOwner.velocity = Vector3.ZERO
		return 0
	var _ConsumedStamina : float = 0.0
	if P_ShardOwner.is_on_floor():
		_ZAxis = DefaultCameraAnchor.global_basis.z
		_ZAxis.y = 0.0
		_ZAxis = _ZAxis.normalized()
		_XAxis = DefaultCameraAnchor.global_basis.x
		_XAxis.y = 0.0
		_XAxis = _XAxis.normalized()
	# Camera Functionality
	if is_instance_valid(_CameraShard):
		var _NewBasis : Basis = _CameraShard.CameraProcess(_ZAxis,_XAxis,delta)
		_XAxis = _NewBasis.x
		_ZAxis = _NewBasis.z
	# Camera Functionality
	_MoveDirection =  _ZAxis * _InputMoveDirection.z + _XAxis * _InputMoveDirection.x
	var _MovementSpeedInput : Vector3 = Vector3(absf(_InputMoveDirection.x),0.0,absf(_InputMoveDirection.z))
	_RangedMovementSpeed = MovementSpeed * _MovementSpeedInput.length()
	_MoveDirection.y = 0.0
	_MoveDirection = _MoveDirection.normalized()
	_CalculatedVelocity = P_ShardOwner.velocity.move_toward(_MoveDirection * _RangedMovementSpeed, Engine.physics_ticks_per_second * delta)
	#_VerticalVelocity = lerpf(_VerticalVelocity, -PhysicsSynergy.gravity * Engine.physics_ticks_per_second  * delta , 0.1)
	
	# NOTE : Jump Feature
	if IsJumpFeatureUsed and IsCanJump:
		if _IsJumping and P_ShardOwner.is_on_floor():
			print("Jump")
			_VerticalVelocity += -_VerticalVelocity + JumpVelocity
			_IsJumping = false
	# NOTE : Jump Feature
	
	#region Dash Feature
	DashTimeout -= delta
	if _IsDashing and DashTimeout <= 0.0:
		print("Dash")
		_ConsumedStamina += 20.0
		
		# Nanti Pakai Root Motion
		if (_CalculatedVelocity.x <= 3.0 and _CalculatedVelocity.x >= -3.0) and (_CalculatedVelocity.y <= 3.0 and _CalculatedVelocity.y >= -3.0):
			print("dash in zero move")
			var new_velocity : Vector3 = (_LastMoveDirection * DashDistance * MovementSpeed)
			new_velocity.y = 0.0
			_CalculatedVelocity = new_velocity
		else:
			_CalculatedVelocity *= DashDistance
		
		_IsDashing = false
		RequestEndDash.emit()
		DashTimeout = DashWaitTime
	#endregion Dash Feature
	_CalculatedVelocity.y = _VerticalVelocity
	P_ShardOwner.velocity = _CalculatedVelocity
	
	#print(P_ShardOwner.velocity)
	
	
	# Apply _Ranged MOVE SPEED TO MOVE MODE
	#if _RangedMovementSpeed <= WalkSpeed:
		#_MovementMode = MovementMode.WALKING
	#elif(_RangedMovementSpeed > WalkSpeed and _RangedMovementSpeed <= RunSpeed):
		#_MovementMode = MovementMode.RUNNING
	#else:
		#_MovementMode = MovementMode.SPRINTING
		
		
	# Movement Rotation
	if _MoveDirection.length() > 0.1 :
		_LastMoveDirection = _MoveDirection
	
	var target_angle : float = Vector3.BACK.signed_angle_to(_LastMoveDirection, Vector3.UP)
	var new_angle : float = lerp_angle(_EntityBody.global_rotation.y,target_angle,6.0 * delta) # body Rotation not character body
	var new_rotation : Vector3 = _EntityBody.global_rotation # body rotation
	new_rotation.y = new_angle
	
	if P_ShardOwner.EntityCameraStateMachine._RotationVelocity.is_active() or (_MovementMode in [MovementMode.WALKING,MovementMode.SPRINTING] and P_ShardOwner.EntityStateMachine._StandState.is_active()):
		#print(new_rotation.y - seravilian_body.global_rotation.y)
		_EntityBody.global_rotation = _EntityBody.global_rotation.lerp(new_rotation, Engine.physics_ticks_per_second * delta)
	elif P_ShardOwner.EntityCameraStateMachine._RotationLookAt.is_active() :
		
		_LookAtDirection = _InputMoveDirection.normalized()
		_LookAtDirection.y = 0
		_LookAt = _LookAt.lerp(_LookAtDirection , Engine.physics_ticks_per_second * delta)
		if _LookAt.length() > 1.0 : _LookAt = _LookAt.normalized()
		#if current_seravilian_state == SeravilianState.STAND:
			#if current_movement_state == MovementState.RUN:
				#seravilian_animation_tree.set("parameters/BaseTree/StandStates/RunStates/RunCore/RunAimControl/blend_position", Vector2(_LookAt.x, -1.0 * _LookAt.z))
			#elif current_movement_state == MovementState.WALK:
				#pass
		#if current_seravilian_state == SeravilianState.CROUCH:
			#seravilian_animation_tree.set("parameters/BaseTree/CrouchStates/CrouchCore/CrouchAimControl/blend_position",Vector2(_LookAt.x, -1.0 * _LookAt.z))
			
		var helper_rotation : Vector3 = DefaultCameraAnchor.rotation
		helper_rotation.y += PI
		helper_rotation.x = 0.0
		helper_rotation.z = 0.0
		_EntityBody.global_rotation = helper_rotation
		
		if (_LookAtDirection == Vector3.ZERO):
			_LookAt = _LookAt.lerp(Vector3.ZERO,Engine.physics_ticks_per_second * delta)
	
	
	# Consume Sementara
	_ConsumedStamina += (1 + _InputMoveDirection.length()) * delta
	return _ConsumedStamina

func AddMovementInputProcess(value : Vector3,delta:float)->void: # Value is Between 0 - 1
	if P_ShardOwner.is_on_floor():
		_InputMoveDirection = value
	else:
		_InputMoveDirection = _InputMoveDirection.move_toward(Vector3.ZERO,delta)

func AddMovementModeFeature():
	pass
	if Input.is_action_just_pressed("switch_to_walk") and is_same(_MovementMode,MovementMode.RUNNING) and P_ShardOwner.EntityStateMachine._StandState.is_active():
		print("Switch To Walk")
		_MovementMode = MovementMode.WALKING
	if Input.is_action_just_pressed("switch_to_run") and is_same(_MovementMode,MovementMode.WALKING) and P_ShardOwner.EntityStateMachine._StandState.is_active():
		print("Switch To Run")
		_MovementMode = MovementMode.RUNNING
	if Input.is_action_pressed("request_sprint") and is_same(_MovementMode,MovementMode.RUNNING) and P_ShardOwner.EntityStateMachine._StandState.is_active():
		_InputValueSprint = Input.get_joy_axis(0,JOY_AXIS_TRIGGER_RIGHT)
		#_MovementMode = MovementMode.SPRINTING
		#print("Request Sprint With Value : ", _InputValueSprint)
	if Input.is_action_just_released("request_sprint"):
		_InputValueSprint = 0.0
		_MovementMode = MovementMode.RUNNING
		print("Release Sprint")




#region Jump Feature
var IsJumpFeatureUsed : bool = false
var IsCanJump : bool = true
@export var JumpVelocity : float = 0.0

var _IsJumping : bool = false


func AddJumpFeature()->void:
	IsJumpFeatureUsed = true
	if Input.is_action_just_pressed("jump") and !_IsJumping and P_ShardOwner.is_on_floor() and IsCanJump and P_ShardOwner.EntityStateMachine._StandState.is_active():
		_IsJumping = true
		print("Development Only | Request Jump")

#endregion

#region Dash
signal RequestEndDash

var IsDashFeatureUsed = false
var _IsDashing : bool = false
var IsCanDash :bool = true
@export var  DashSpeed : float = 5.0
var DashDistance : float = 5.0
var DashTimeout : float = 0.0
var DashWaitTime :float = 1.0
var _DashAnimationWaitTime : float = 0.5

func AddDashFeature()->void:
	IsDashFeatureUsed = true
	if Input.is_action_just_pressed("dash") and !_IsDashing and IsCanDash and DashTimeout <= 0.0 and (P_ShardOwner.EntityStateMachine._StandState.is_active() or P_ShardOwner.EntityStateMachine._JumpState.is_active()):
		_IsDashing = true
		P_ShardOwner.EntityStateMachine.dispatch(&"StandToDash")
		print("Development Only | Request Dash")

func OnRequestEndDash():
	await  get_tree().create_timer(_DashAnimationWaitTime).timeout
	P_ShardOwner.EntityStateMachine.dispatch(&"DashToStand")
	
#endregion
func ChangeEntityState()->void:
	
	if Input.is_action_just_pressed("crouch"):
		if P_ShardOwner.EntityStateMachine._StandState.is_active():
			P_ShardOwner.EntityStateMachine.dispatch(&"StandToCrouch")
			MovementSpeed = CrouchSpeed
		elif(P_ShardOwner.EntityStateMachine._CrouchState.is_active()):
			P_ShardOwner.EntityStateMachine.dispatch(&"CrouchToStand")
			MovementSpeed = StandSpeed
		
	if Input.is_action_just_pressed("crawl"):
		if P_ShardOwner.EntityStateMachine._StandState.is_active():
			P_ShardOwner.EntityStateMachine.dispatch(&"StandToCrawl")
			MovementSpeed = CrawlSpeed
		elif(P_ShardOwner.EntityStateMachine._CrawlState.is_active()):
			P_ShardOwner.EntityStateMachine.dispatch(&"CrawlToStand")
			MovementSpeed = StandSpeed

	if Input.is_action_just_pressed("dodge"):
		if P_ShardOwner.EntityStateMachine._StandState.is_active():
			P_ShardOwner.EntityStateMachine.dispatch(&"StandToDodge")
	if Input.is_action_pressed("defense"):
		if P_ShardOwner.EntityStateMachine._StandState.is_active():
			P_ShardOwner.EntityStateMachine.dispatch(&"StandToDefense")
	if Input.is_action_just_released("defense"):
		if P_ShardOwner.EntityStateMachine._StandState.is_active(): # INFO : INI NANTI DIGANTI SAMA DEFFENSE
			P_ShardOwner.EntityStateMachine.dispatch(&"DefenseToStand")
			#MovementSpeed = 
	

#region Crouch

@export var CrouchSpeed : float



#endregion
#region Crawl

@export var CrawlSpeed : float


#endregion
#region Swim
@export var SwimSpeed : float


#endregion
#region Climb
@export var ClimbSpeed : float


#endregion




func OnRotatiomModeChanged(current: LimboState, previous: LimboState) -> void:
	pass # Replace with function body.
	if current and previous and P_ShardOwner and P_ShardOwner.EntityCameraStateMachine:
		if current == P_ShardOwner.EntityCameraStateMachine._RotationVelocity:
			_DefaultRunJogSpeed = RunSpeed
			StandSpeed = _DefaultRunJogSpeed
			if P_ShardOwner.EntityStateMachine._StandState.is_active() and _MovementMode == MovementMode.RUNNING:
				MovementSpeed = StandSpeed
		if current == P_ShardOwner.EntityCameraStateMachine._RotationLookAt:
			_DefaultRunJogSpeed = JogSpeed
			StandSpeed = _DefaultRunJogSpeed
			if P_ShardOwner.EntityStateMachine._StandState.is_active() and _MovementMode == MovementMode.RUNNING:
				MovementSpeed = StandSpeed
			
