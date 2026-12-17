shader_type spatial;
render_mode unshaded,cull_disabled;
void fragment(){
	float mark=1.0-smoothstep(.12,.19,abs(UV.y-.36-.42*abs(UV.x-.5)));
	ALBEDO=vec3(.04,1.,.63);
	ALPHA=mark*(.69+.23*sin(7.*TIME));
}
