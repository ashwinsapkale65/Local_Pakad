shader_type spatial;
uniform float wetness = 0.0;
varying vec2 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
	float pool=smoothstep(0.03,0.67,sin(world.y*.72+sin(world.x*3.))*cos(world.x*.8+sin(world.y*1.12))*.8);
	float sheen=wetness*(.29+.71*pool);
	ALBEDO=mix(vec3(.088,.122,.183),vec3(.038,.066,.112),wetness);
	ROUGHNESS=mix(.86,.095,sheen);
	SPECULAR=.25+sheen*.67;
	float ripple=sin(world.y*32.+sin(world.x*7.+TIME*3.))*.016;
	NORMAL_MAP=vec3(.5,.5+ripple*sheen,1.);
}
