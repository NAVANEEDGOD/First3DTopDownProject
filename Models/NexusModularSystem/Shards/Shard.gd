@abstract
class_name Shard extends Node

var P_ShardOwner : Entity
var P_ShardNexus : Nexus
@abstract func P_GetShardName()->StringName

#@abstract func P_EnableShard(_owner : Entity , _nexus :Nexus)->void

@abstract func P_ConstructShard(_owner : Entity , _nexus :Nexus)->void
@abstract func P_DestroyShard()->void
