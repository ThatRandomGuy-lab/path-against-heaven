shader_type canvas_item;
uniform vec2 px = vec2(1920.0,1080.0); uniform float hor = 0.44; uniform float cx = 0.53;
float h2(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
float fbm(vec2 p){ float s=0.0,a=0.5; for(int i=0;i<5;i++){ s+=a*vn(p); p=p*2.03+17.1; a*=0.5; } return s; }
void fragment(){
	vec2 q=UV*px; float d=clamp((UV.y-hor)/(1.0-hor),0.0,1.0);
	float z=mix(0.22,1.0,d);
	vec2 p=vec2((UV.x-cx)*px.x/z,(log(z))*620.0);
	float n=fbm(p*vec2(1.0/330.0,1.0/120.0)),n2=fbm(p*vec2(1.0/90.0,1.0/26.0)+9.0),n3=fbm(q/70.0);
	vec3 col=mix(vec3(.86,.845,.79),vec3(.735,.70,.625),smoothstep(.2,.75,n)*mix(.45,1.0,d));
	float edge=abs(UV.x-cx-0.05*sin(d*3.0))-mix(.13,.25,d)+(n3-.5)*.16;
	float grass=smoothstep(.0,.12,edge);
	col=mix(col,mix(vec3(.64,.67,.54),vec3(.74,.75,.63),n2),grass*.8*smoothstep(.25,.6,n3+.12));
	float str=smoothstep(.60,.72,n2)*(1.0-smoothstep(.72,.80,n2)); col=mix(col,vec3(.36,.34,.33),str*.20*d);
	// worn flagstones: a few broken ink joints in the street
	vec2 k=vec2(p.x/150.0,p.y/74.0); k.x+=floor(k.y)*.43+(fbm(p/60.0)-.5)*.25; k.y+=(fbm(p/70.0+4.)-.5)*.22; vec2 f=abs(fract(k)-.5);
	float j=max(smoothstep(.484,.498,f.x),smoothstep(.468,.494,f.y))*(1.0-grass)*smoothstep(.46,.60,fbm(q/85.0+30.0));
	col=mix(col,vec3(.30,.28,.28),j*.55);
	col=mix(col,vec3(.90,.89,.845),(1.0-smoothstep(0.0,.22,d))*.8);
	COLOR=vec4(col,1.0);
}
