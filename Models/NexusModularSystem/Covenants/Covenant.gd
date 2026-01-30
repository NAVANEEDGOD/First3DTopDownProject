@abstract
class_name Covenant extends Node


@abstract func P_GetCovenantName()->StringName


@abstract func P_ApplyProcess(_shards:Dictionary[StringName,Shard],_delta:float)->void
@abstract func P_ApplyPhysicsProcess(_shards:Dictionary[StringName,Shard],_delta:float)->void
