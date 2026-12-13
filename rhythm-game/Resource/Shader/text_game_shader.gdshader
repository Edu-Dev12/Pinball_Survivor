shader_type canvas_item;

// Cores principais (mude aqui no Inspector para qualquer cor: verde, azul, laranja, etc.)
uniform vec4 core_color : source_color = vec4(1.0, 0.65, 0.1, 1.0);
uniform vec4 glow_color : source_color = vec4(1.0, 0.25, 0.0, 1.0);

// Controle de alcance e espalhamento do brilho
uniform float glow_radius : hint_range(0.0, 30.0) = 12.0;
uniform vec2 glow_stretch = vec2(1.0, 1.6); // Estica o glow verticalmente como no vidro do pinball
uniform float glow_intensity : hint_range(0.0, 5.0) = 2.0;
uniform float glow_softness : hint_range(0.5, 4.0) = 1.5; // Quanto menor, mais longe o brilho espalha
uniform float core_intensity : hint_range(0.5, 3.0) = 1.2;

// Leve oscilação de energia
uniform float flicker_speed : hint_range(0.0, 60.0) = 25.0;
uniform float flicker_amount : hint_range(0.0, 0.2) = 0.03;

void fragment() {
	vec4 base_tex = texture(TEXTURE, UV);
	
	// Amostragem mais ampla (9x9) para espalhar o brilho suavemente sem falhas
	float glow_alpha = 0.0;
	float total_weight = 0.0;
	vec2 step_size = (TEXTURE_PIXEL_SIZE * glow_radius * glow_stretch) / 4.0;
	
	for (float x = -4.0; x <= 4.0; x += 1.0) {
		for (float y = -4.0; y <= 4.0; y += 1.0) {
			float dist = length(vec2(x, y)) / 4.0;
			if (dist <= 1.0) {
				// Decaimento exponencial suave para o brilho ir bem longe
				float weight = pow(1.0 - dist, glow_softness);
				vec2 offset = vec2(x, y) * step_size;
				glow_alpha += texture(TEXTURE, UV + offset).a * weight;
				total_weight += weight;
			}
		}
	}
	
	glow_alpha = clamp((glow_alpha / total_weight) * glow_intensity, 0.0, 1.0);
	
	// Oscilação sutil de energia
	float flicker = 1.0 - (sin(TIME * flicker_speed) * 0.5 + 0.5) * flicker_amount;
	
	// Ignora completamente a cor original da fonte e usa apenas o formato (alpha)
	vec3 final_glow = glow_color.rgb * glow_alpha;
	vec3 final_core = core_color.rgb * base_tex.a * core_intensity;
	
	// Soma o brilho externo com o núcleo colorido
	vec3 final_rgb = (final_glow + final_core) * flicker;
	float final_alpha = clamp(max(base_tex.a, glow_alpha), 0.0, 1.0);
	
	COLOR = vec4(final_rgb, final_alpha);
}
