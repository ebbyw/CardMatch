shader_type canvas_item;

uniform bool hidden = true;
uniform bool matched = false;
uniform vec4 ink : source_color = vec4(1.0);

void fragment() {
	vec2 p = floor(UV * 32.0) - 15.5;
	vec2 a = abs(p);
	float edge = max(max(a.x, a.y), a.x + a.y - 12.5);
	if (edge > 15.6) discard;
	vec3 rim = hidden ? vec3(.55,.62,1.) : (matched ? vec3(.31,.87,.76) : vec3(1.,.76,.34));
	vec3 base = hidden ? mix(vec3(.36,.35,.76),vec3(.20,.19,.52),UV.y)
			: (matched ? vec3(.80,.98,.93) : vec3(1.,.95,.82));
	if (p.y > 13. || (p.y > 10. && edge >= 15.)) base = rim * .52;
	else if (edge >= 15.) base = rim;
	else if (edge >= 14. && p.y < -11.) base = rim * 1.16;
	else if (hidden && abs(edge-12.5) < .6) base += vec3(.095);

	vec2 st = (p + vec2(0.,1.)) / (hidden ? 16. : 20.) + .5;
	vec4 icon = texture(TEXTURE, st);
	vec3 tint = hidden ? vec3(1.,.84,.43) : ink.rgb;
	if (all(greaterThanEqual(st,vec2(0.))) && all(lessThan(st,vec2(1.))))
		base = mix(base, mix(vec3(.105,.08,.24),tint,icon.r),icon.a);
	vec2 spark = abs(a - vec2(9.5));
	if (hidden && spark.x + spark.y <= (p.x*p.y < 0. ? 1. : 0.)) base = rim * 1.35;
	COLOR = vec4(base,1.);
}
