shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

// Cores do display (mude livremente no Inspector)
uniform vec4 core_color : source_color = vec4(1.0, 0.75, 0.15, 1.0);
uniform vec4 glow_color : source_color = vec4(1.0, 0.3, 0.0, 1.0);

// Alcance e espalhamento do brilho
uniform float glow_radius : hint_range(0.0, 80.0) = 35.0;
uniform vec2 glow_stretch = vec2(1.2, 1.8); // Espalha mais na vertical como reflexo de vidro
uniform float glow_intensity : hint_range(0.0, 4.0) = 1.6;
uniform float glow_falloff : hint_range(0.5, 3.0) = 1.2; // Menor = luz vai mais longe

// Filtro para separar o número amarelo do quadrado escuro ao redor
uniform float threshold : hint_range(0.1, 0.9) = 0.45;

// Função que extrai só o núcleo claro do número
float get_digit_mask(vec3 col) {
	// Como o fundo e a borda da fonte são escuros/avermelhados,
	// o canal verde (col.g) isola perfeitamente só o desenho do número
	return smoothstep(threshold, threshold + 0.25, col.g);
}

void fragment() {
	vec4 bg = texture(screen_texture, SCREEN_UV);
	float center_mask = get_digit_mask(bg.rgb);
	
	// Amostragem ampla na tela inteira para espalhar o brilho sem cortes
	float glow = 0.0;
	float total_weight = 0.0;
	vec2 step_size = (SCREEN_PIXEL_SIZE * glow_radius * glow_stretch) / 5.0;
	
	for (float x = -5.0; x <= 5.0; x += 1.0) {
		for (float y = -5.0; y <= 5.0; y += 1.0) {
			float dist = length(vec2(x, y)) / 5.0;
			if (dist <= 1.0) {
				float weight = pow(1.0 - dist, glow_falloff);
				vec2 offset = vec2(x, y) * step_size;
				vec3 sample_col = texture(screen_texture, SCREEN_UV + offset).rgb;
				
				glow += get_digit_mask(sample_col) * weight;
				total_weight += weight;
			}
		}
	}
	
	glow = (glow / total_weight) * glow_intensity;
	
	// Recolore o número e soma o brilho espalhado por cima do fundo
	vec3 final_col = bg.rgb;
	final_col = mix(final_col, core_color.rgb, center_mask);
	final_col += glow_color.rgb * glow;
	
	COLOR = vec4(final_col, 1.0);
}
