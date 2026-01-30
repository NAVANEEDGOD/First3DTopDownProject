class_name Nexus extends Object


#region Shards System
## Shards Collection
var P_Shards : Dictionary[StringName,Shard]
## Register Shard Into Nexus System
func P_RegisterShard(_shard:Shard)->void:
	if not is_instance_valid(P_Shards) : P_Shards = {}
	P_Shards[_shard.P_GetShardName()] = _shard
## Remove Shard From Nexus System
func P_RemoveShard(_shard_name:StringName)->void:
	if not is_instance_valid(P_Shards): return
	if not P_Shards.has(_shard_name) : return
	P_Shards.erase(_shard_name)
#endregion Shards System


#region Covenants System
## Covenant Collections
var P_Covenants : Array[Covenant]
## Register Covenant Into Nexus System
func P_RegisterCovenant(_covenant:Covenant)->void:
	if not is_instance_valid(P_Covenants) : P_Covenants = []
	P_Covenants.append(_covenant)
## Remove Covenant From Nexus System
func P_RemoveConvenant(_covenant:Covenant)->void:
	if not is_instance_valid(P_Covenants) : return
	P_Covenants.erase(_covenant)
#endregion Covenants System


#region Nexus System LifeCylce
## The Owner Of Nexus System
var P_EntityOwner : Entity
## Activate Nexus On Owner 
func P_EnableNexus(_owner:Entity)->void:
	P_EntityOwner = _owner
	print("Development Only | Nexus Initialized with Owner : ",P_EntityOwner)

## Run Time Process Nexus
func P_NexusProcess(delta:float)->void:
	for covenant in P_Covenants:
		covenant.P_ApplyProcess(P_Shards,delta)

## Run Time Physics Process Nexus
func P_NexusPhysicsProcess(delta:float)->void:
	for covenant in P_Covenants:
		covenant.P_ApplyPhysicsProcess(P_Shards,delta)
#endregion Nexus System LifeCylce
