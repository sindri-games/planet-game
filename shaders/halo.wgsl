// The sprite covers twice the diameter. The true limb is at radius 1.
fn sprite_shader(input:SpriteShaderInput)->vec4f {
    let p=(input.local_uv-.5)*4.;
    let r=length(p);
    let d=max(r-1.,0.);
    let hot=input.params.w;
    let a=atan2(p.y,p.x);
    let tongues=sin(19.*a+input.time)*sin(28.*a-input.time*.67);
    let glow=exp(-d*(16.-hot*(10.+3.*tongues)));
    let alpha=(.34+.46*hot)*glow*(1.-smoothstep(1.6,1.98,r));
    return vec4f(input.params.rgb,alpha);
}
