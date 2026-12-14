extends Node
class_name FlipperHitComponent

@export_custom(ETP.NONE, ETP.PROPERTY) var hit_max_charge: float = 1200.0
@export_custom(ETP.NONE, ETP.PROPERTY) var hit_min_charge: float = 200.0
@export_custom(ETP.NONE, ETP.PROPERTY) var hit_charge_speed: float = 800.0
@export_range(0, 100, 1, "slider", ETP.PROPERTY) var dynamic_force_percent: float = 0
@export var hit_force_curve: Curve
@export var velocity_override_curve: Curve
@export var slow_motion_curve: Curve
@export_range(0, 1, 0.01, "slider", ETP.PROPERTY) var heavy_impact_percent: float = 0.7

@export_group("Components")
@export var customImpulsePhysic: CustomImpulsePhysicComponent

var can_use_flipper: bool = true
var hit_force: float = 0.0
var hit_direction: Vector2 = Vector2.UP

signal heavy_impact

func flipper_charge(charge_direction: Vector2) -> void:
	if charge_direction != Vector2.ZERO:
		hit_direction = charge_direction.normalized()
		
		if hit_force == 0.0:
			hit_force = hit_min_charge
		else:
			hit_force = min(hit_force + (hit_charge_speed), hit_max_charge)


func flipper_hit(buffer_hit_direction: Vector2 = Vector2.ZERO) -> void:
	if customImpulsePhysic:
		var charge_percent: float = clampf(remap(hit_force, hit_min_charge, hit_max_charge, 0.0, 1.0), 0.0, 1.0)
		
		var final_hit_force: float = hit_force
		if hit_force_curve:
			var curved_percent: float = hit_force_curve.sample(charge_percent)
			final_hit_force = remap(curved_percent, 0.0, 1.0, hit_min_charge, hit_max_charge)
			
		if charge_percent >= heavy_impact_percent:
			heavy_impact.emit()
			
		var calculated_override: float = charge_percent
		if velocity_override_curve:
			calculated_override = velocity_override_curve.sample(charge_percent) * 100.0
			
		customImpulsePhysic.apply_dynamic_impulse(buffer_hit_direction, final_hit_force, int(dynamic_force_percent), int(calculated_override))
	
	hit_force = 0.0
