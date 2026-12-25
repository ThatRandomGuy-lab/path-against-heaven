shader_type canvas_item;
uniform sampler2D scr : hint_screen_texture; uniform vec2 px = vec2(1920.0,1080.0);
float h2(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
void fragment(){ vec3 c=texture(scr,SCREEN_UV).rgb; vec2 q=UV*px;
	float g=vn(q/1.6)*.5+vn(q*vec2(.05,.9))*.25+vn(q*vec2(.9,.05))*.25; c*=mix(.945,1.035,g);
	vec2 v=UV-.5; c=mix(c,c*vec3(.83,.82,.80),smoothstep(.36,.78,length(v))); COLOR=vec4(c,1.0); }
