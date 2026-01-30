@abstract
class_name Entity extends CharacterBody3D


var P_EntityName : StringName
@export var P_EntityCollision : CollisionShape3D
var P_IsControllable : bool = false

#region NexusModularSystem
var P_NexusSystem : Nexus
@abstract func E_InitializeNexusSystem()->void

#endregion NexusModularSystem
