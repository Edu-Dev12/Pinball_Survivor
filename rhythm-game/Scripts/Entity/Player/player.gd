@icon("uid://by6wa2ghwntw6")
extends Node2D
class_name PlayerBody

@export var rigidBody2D: RigidBody2D

@export var max_speed: float = 1200.0
@export var passthrough_speed: float = 1000.0

@export var passThroughControllerComponent: PassThroughControllerComponent
@export var flipperControllerComponent: FlipperControllerComponent
@export var inputControllerComponent: InputControllerComponent

func _physics_process(_delta: float) -> void:
	flipperControllerComponent.update(inputControllerComponent.get_input())
