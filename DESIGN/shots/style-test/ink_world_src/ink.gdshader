shader_type canvas_item;
uniform vec2 px = vec2(1920.0,1080.0);
uniform float sat = 0.5; uniform float haze = 0.1; uniform float warp = 2.2; uniform float ink = 1.0; uniform float wash = 1.0;
uniform float thin = 0.6; uniform float cut = -1.0; uniform float base_mist = 0.0; uniform float base_y = 0.6; uniform float seed = 0.0;
uniform vec3 paper = vec3(0.90,0.885,0.83);
float h2(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
float fbm(vec2 p){ float s=0.0,a=0.5; for(int i=0;i<5;i++){ s+=a*vn(p); p=p*2.03+17.1; a*=0.5; } return s; }
void fragment(){
	vec2 q=UV*px+seed*311.0;
	vec2 w=vec2(fbm(q/46.0)-0.48,fbm(q/46.0+91.0)-0.48)*warp*4.0+vec2(vn(q/9.0)-0.5,vn(q/9.0+33.0)-0.5)*warp*0.7;
	vec2 uv=UV+w/px; vec2 o=1.1/px;
	vec4 t=texture(TEXTURE,uv);
	vec4 a=texture(TEXTURE,uv+vec2(o.x,0)),b=texture(TEXTURE,uv-vec2(o.x,0)),c=texture(TEXTURE,uv+vec2(0,o.y)),d=texture(TEXTURE,uv-vec2(0,o.y));
	vec3 mx=max(t.rgb,max(max(a.rgb*step(.9,a.a),b.rgb*step(.9,b.a)),max(c.rgb*step(.9,c.a),d.rgb*step(.9,d.a))));
	vec3 col=mix(t.rgb,mx,thin);
	float l=dot(col,vec3(.3,.59,.11));
	float line=1.0-smoothstep(0.10,0.34,l);
	float red=smoothstep(0.18,0.45,col.r-max(col.g,col.b));
	col=mix(vec3(l),col,mix(sat,min(1.0,sat+0.28),red));
	col=mix(col,col*vec3(1.02,1.0,0.93),0.8);
	col=mix(col,vec3(0.5)+ (col-0.5)*0.82+0.045,0.8);
	float n=fbm(q/120.0),n2=fbm(q/34.0+7.0),g=vn(q/1.7);
	float pig=(n-0.48)*0.55+(n2-0.48)*0.28;
	col=mix(col,paper,clamp(0.10+pig*1.5,0.0,0.5)*wash);          // pigment thins out to paper
	col*=1.0-clamp(-pig*0.75,0.0,0.25)*wash;                       // and pools where it is wet
	vec3 inkc=vec3(0.135,0.13,0.145);
	float dry=smoothstep(0.26,0.52,n2+0.12*g);
	col=mix(col,inkc,line*ink*mix(0.45,0.95,dry));
	float m=base_mist*smoothstep(base_y-0.20,base_y+0.02,UV.y+(n-0.5)*0.16);
	col=mix(col,paper*vec3(0.985,1.0,1.01),clamp(haze+m,0.0,1.0));
	float al=t.a;
	if(cut>0.0) al*=1.0-smoothstep(cut-0.05,cut+0.05,UV.y+(n-0.5)*0.14);
	COLOR=vec4(col,al*COLOR.a);
}
