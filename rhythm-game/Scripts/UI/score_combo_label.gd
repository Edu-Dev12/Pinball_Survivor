extends RichTextEffect
class_name ComboShakeEffect

var bbcode := "cshake"

func _process_custom_fx(char_fx: CharFXTransform) -> bool:
	var rate: float = char_fx.env.get("rate", 25.0)
	var level: float = char_fx.env.get("level", 0.0)
	
	if level <= 0.0:
		return true
		
	var seed_val: float = float(char_fx.range.x) * 17.31 + char_fx.elapsed_time * rate
	char_fx.offset += Vector2(
		sin(seed_val * 1.7) * level,
		cos(seed_val * 2.3) * level
	)
	return true
