shader_type canvas_item;
void fragment(){ COLOR=vec4(.015,.012,.025,smoothstep(0.,.55,UV.y)*.90); }
