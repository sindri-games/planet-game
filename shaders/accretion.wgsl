// The black silhouette underneath is the capture radius. Wrap the far
// side of the disk over its upper edge and keep the foreground translucent.
fn sprite_shader(input: SpriteShaderInput) -> vec4f {
    let p = (input.local_uv - .5) * 8.;
    let r = length(p);
    let t = input.time;
    let edge = abs(r - 1.);
    let bent = p.y + .94 * exp(-1.6 * p.x * p.x) * smoothstep(-.15, .7, -p.y);
    let q = vec2f(p.x, bent * 4.5);
    let d = length(q);
    let phase = atan2(q.y, q.x) - 2.5 * t / max(d, 1.);
    let spiral = 27. * d + 3. * phase + 1.3 * sin(5. * phase + 8. * d);
    let streak = .65 + .22 * cos(spiral) + .13 * sin(2.7 * d + 8. * phase);
    let disk = smoothstep(.62, 1.24, d) * (1. - smoothstep(1.4, 3.9, d)) * streak;
    let glow = exp(-edge * 5.) * smoothstep(.94, 1.05, r);
    let ring = exp(-edge * 34.);
    let visible = smoothstep(.96, 1., r);
    let light = disk * visible + ring + .4 * glow;
    let fire = mix(vec3f(.34, .035, .95), vec3f(1., .22, .035), smoothstep(.08, .58, light));
    let color = mix(fire, vec3f(1., .9, .54), smoothstep(.55, 1.25, light));
    return vec4f(color, min(1., light * 1.45));
}
