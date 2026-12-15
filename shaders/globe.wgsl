// Project the visible hemisphere into 3D terrain space. All styles share
// one sunlight direction, with cool bounce on the night side.
fn lattice(p:vec3f)->f32 {
    var q=fract(p*vec3f(.1031,.103,.0973));
    q+=vec3f(dot(q,q.yzx+vec3f(31.32)));
    return fract((q.x+q.y)*q.z);
}
fn field(p:vec3f)->f32 {
    let b=floor(p);
    let f=smoothstep(vec3f(0),vec3f(1),fract(p));
    let x=vec3f(1,0,0);
    let y=vec3f(0,1,0);
    let z=vec3f(0,0,1);
    let a=mix(lattice(b),lattice(b+x),f.x);
    let c=mix(lattice(b+y),lattice(b+y+x),f.x);
    let d=mix(lattice(b+z),lattice(b+z+x),f.x);
    let e=mix(lattice(b+z+y),lattice(b+z+y+x),f.x);
    return mix(mix(a,c,f.y),mix(d,e,f.y),f.z);
}
fn terrain(p:vec3f)->f32 {
    return .55*field(p)+.26*field(p*2.13)+.13*field(p*5.24)+.06*field(p*12.9);
}
fn sprite_shader(input:SpriteShaderInput)->vec4f {
    let v=input.local_uv*2.-1.;
    let radius=length(v);
    let kind=i32(input.params.x);
    let t=input.time;
    let coverage=1.-smoothstep(.99,1.,radius);
    if radius>1. {return vec4f(0);}
    let n=vec3f(v,sqrt(max(0.,1.-dot(v,v))));
    let p=n+vec3f(input.params.y,0.,0.);
    let lit=dot(n,vec3f(-.49,-.67,.56));
    let light=.18+.83*smoothstep(-.42,.96,lit);
    let rim=pow(1.-n.z,2.8);
    let h=terrain(p*3.4);
    var pigment=vec3f(.15,.5,.7);
    var air=vec3f(.18,.77,1.);
    if kind<=2 {
        // Grassy continents, archipelagos, and the pink home system.
        let altitude=h+select(.093,-.085,kind==1);
        let sea=mix(vec3f(.008,.075,.33),vec3f(.01,.71,.84),smoothstep(.22,.5,altitude));
        var land=mix(vec3f(.018,.35,.12),vec3f(.44,.88,.085),smoothstep(.5,.8,altitude));
        if kind==2 {
            land=mix(vec3f(.71,.036,.16),vec3f(1.,.45,.28),smoothstep(.5,.8,altitude));
            air=vec3f(1.,.35,.43);
        }
        let coast=mix(sea,vec3f(1.,.79,.36),smoothstep(.479,.504,altitude));
        pigment=mix(coast,land,smoothstep(.496,.519,altitude));
        let polar=smoothstep(.916,.98,abs(n.y)+.17*(h-.5));
        pigment=mix(pigment,vec3f(.91,.98,1.),polar);
        let cloud=terrain(p*vec3f(3.2,10.,4.)+vec3f(.052*t,h*.8,0.));
        pigment=mix(pigment,vec3f(.93,.98,1.),smoothstep(.61,.74,cloud)*.83);
    } else if kind==3 {
        // The bands bend around the globe with a small cyclonic disturbance.
        let storm=length((v-vec2f(.25,.18))*vec2f(1.,2.));
        let phase=(n.y+.18*n.z+.21*h+.027*sin(44.*storm-t)*exp(-storm*5.))*22.;
        let band=.5+.28*sin(phase)+.15*sin(phase*2.6)+.07*sin(phase*6.);
        pigment=mix(vec3f(.03,.09,.51),vec3f(.15,.75,1.),band);
        pigment=mix(pigment,vec3f(.96,.93,.74),smoothstep(.69,.9,band));
    } else if kind==4 || kind==5 {
        let facets=field(floor(p*13.+h*4.));
        let vein=exp(-abs(h-.49)*95.);
        if kind==4 {
            pigment=mix(vec3f(.127,.019,.42),vec3f(.75,.23,.98),.62*h+.38*facets);
            air=vec3f(.85,.25,1.);
        } else {
            pigment=mix(vec3f(.04,.35,.65),vec3f(.88,.99,1.),smoothstep(.3,.68,h));
        }
        pigment+=air*(.27*vein+.08*facets);
    } else if kind==6 {
        // Sand drifts around darker highlands on a rust-coloured surface.
        air=vec3f(1.,.39,.09);
        let dunes=.5+.5*sin(42.*(n.y+.35*n.z+h*.48)+.2*t);
        let sand=mix(vec3f(.75,.14,.035),vec3f(1.,.57,.15),.28*dunes+.72*h);
        pigment=mix(vec3f(.32,.036,.029),sand,smoothstep(.32,.52,h));
        pigment=mix(pigment,vec3f(1.,.83,.63),smoothstep(.92,.97,abs(n.y)+.12*h));
    } else if kind==7 {
        // Crater maps already contain local relief.
        pigment=sample_sprite(.5+v*.481).rgb;
        air=vec3f(.43,.47,.78);
    } else if kind==8 {
        let plasma=sample_sprite(.5+v*(.473+.011*sin(7.*h+t))).rgb;
        return vec4f(plasma+vec3f(.45,.09,.002)*(1.+sin(17.*h+t*1.6)),coverage);
    } else if kind==9 {
        let stripe=smoothstep(.41,.47,abs(sin(7.*n.y+2.1*n.z)));
        pigment=mix(vec3f(1.,.68,.085),vec3f(.88,.04,.12),stripe);
        pigment+=vec3f(pow(max(0.,dot(n,vec3f(-.4,-.45,.8))),38.));
    } else {
        air=vec3f(.93,.07,.74);
        pigment=air*(.18+.32*h+.45*pow(.5+.5*cos(radius*26.-t*3.),5.));
    }
    let edge=air*rim*(.31+.4*light);
    let shadow=vec3f(.02,.012,.095)*(1.-light);
    return vec4f(pigment*light+edge+shadow,coverage);
}
