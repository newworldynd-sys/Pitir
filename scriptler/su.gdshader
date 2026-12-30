shader_type canvas_item;
// Oda resmindeki suyu dalgalandırır. TEXTURE = maske (araclar/su_maske_uret.py), oda = oda resmi.
// Yer değiştirme maskeyle çarpılır: kıyıda sıfıra iner, taşlar ve çimen yerinde kalır.
uniform sampler2D oda : filter_linear;
uniform vec4 alan;                    // maskenin oda resmindeki yeri (x, y, genişlik, yükseklik; piksel)
uniform vec2 oda_boyu = vec2(1080.0, 1920.0);
uniform float parilti = 0.5;

varying vec4 ton;

void vertex() {
	ton = COLOR;
}

void fragment() {
	vec4 m = texture(TEXTURE, UV);
	vec2 p = alan.xy + UV * alan.zw;
	float t = TIME;
	vec2 kay = vec2(
		sin(p.y * 0.055 + t * 1.5) * 7.0 + sin(p.y * 0.021 - t * 0.9) * 6.0,
		sin(p.x * 0.018 + t * 1.2) * 5.0 + sin(p.x * 0.043 - t * 1.7) * 2.5) * m.r;
	kay.y += (sin(t * 0.9 + p.x * 0.004) * 15.0 + sin(p.x * 0.03 + t) * 3.0) * m.b;       // kıyı: köpük gelir gider
	vec3 c = texture(oda, (p + kay) / oda_boyu).rgb;
	// güneş parıltısı: ince, kayan açık çizgiler
	float cz = sin(p.x * 0.03 + sin(p.y * 0.05 + t) * 1.5 + t * 0.7) * sin(p.y * 0.13 + sin(p.x * 0.012) * 2.0 - t * 0.5);
	c += smoothstep(0.78, 0.95, cz) * parilti * m.r * (1.0 - m.b);
	// şelale: aşağı akan açık ve koyu şeritler
	float sr = sin(p.x * 0.42 + sin(p.y * 0.03) * 0.8) * 0.5 + 0.5;
	float ak = sin(p.y * 0.09 - t * 9.0 + sr * 5.0) * 0.5 + 0.5;
	c = mix(c, mix(vec3(0.42, 0.79, 0.97), vec3(0.95, 1.0, 1.0), smoothstep(0.45, 0.95, ak * sr + 0.25 * sr)), m.g * 0.85);
	COLOR = vec4(c, max(max(m.r, m.g), m.b)) * ton;
}
