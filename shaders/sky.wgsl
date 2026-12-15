// World-space stars hold their positions through a launch and camera roll.
fn seed(v:vec2f)->f32 {
    var a=fract(v.xyx*vec3f(.1031,.103,.0973));
    a+=vec3f(dot(a,a.yzx+vec3f(33.33)));
    return fract((a.x+a.y)*a.z);
}
fn cloud(p:vec2f)->f32 {
    let b=floor(p);
    let f=smoothstep(vec2f(0.),vec2f(1.),fract(p));
    return mix(mix(seed(b),seed(b+vec2f(1,0)),f.x),
               mix(seed(b+vec2f(0,1)),seed(b+vec2f(1)),f.x),f.y);
}
fn stars(p:vec2f,t:f32,big:bool)->vec3f {
    let cell=floor(p);
    let k=seed(cell);
    if k< select(.69,.81,big) {return vec3f(0);}
    let d=abs(fract(p)-.24-vec2f(seed(cell+3.),seed(cell-8.))*.52);
    let r=length(d);
    let shimmer=.78+.21*sin(t*(1.+k)+k*560.);
    let core=1.-smoothstep(.004,.034,r);
    let rays=exp(-105.*min(d.x,d.y)-19.*r);
    let value=select(.5*core,core+.55*rays+.16*exp(-18.*r),big);
    return mix(vec3f(.36,.71,1.),vec3f(1.,.76,.48),seed(cell+51.))*shimmer*value;
}
fn sprite_shader(input:SpriteShaderInput)->vec4f {
    let p=input.world_position.xy;
    let t=input.time;
    let hue=input.params.xyz;
    let q=p*vec2f(.095,.155)+input.params.w+vec2f(.006,-.003)*t;
    let wisps=cloud(q)+.49*cloud(q*2.7)+.23*cloud(q*5.7)+.105*cloud(q*13.)+.05*cloud(q*30.);
    let belt=exp(-abs(sin(q.y*.86-q.x*.72+wisps*.81))*3.3);
    let tint=mix(hue*hue,vec3f(.035,.29,.81),cloud(q*.73+17.));
    let dust=belt*pow(.74*wisps,3.);
    var c=vec3f(.003,.005,.028)+.016*hue*hue+tint*dust*.52;
    c+=vec3f(.24,.052,.28)*pow(max(0.,wisps-1.),2.);
    c+=stars(p*2.35,t,false)+stars(p*.62,t,true);
    return vec4f(c,1.);
}
