fn sprite_shader(input:SpriteShaderInput)->vec4f {
    let p=(input.local_uv-.5)*2.;
    // The far half disappears behind the sphere.
    if p.y<0. && length(p*vec2f(1.82,.49))<1. {return vec4f(0);}
    let r=length(p);
    let grain=.62+.17*cos(r*94.)+.16*sin(r*227.);
    let gap=smoothstep(.007,.017,abs(r-.85));
    let coverage=smoothstep(.675,.698,r)*(1.-smoothstep(.96,.977,r));
    return vec4f(mix(vec3f(.22,.55,.94),vec3f(1.,.88,.51),r*r),grain*coverage*gap);
}
