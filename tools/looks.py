"""How each kind of planet is drawn: its surface, its features and its air.

A planet's `style` (from its look in levels.py) picks one of the painters
here. Everything is a child of the planet, measured in its own unit circle
(radius 0.5), so a moon carries its features round and a spinning world turns
them. Sizes meant in world units are divided by the planet's diameter.
Only the look changes; the flight and the walking see a plain circle.
"""

import math

from scene import script, shape, sprite, transform

# Numeric material IDs match shaders/globe.wgsl.
STYLES = ("meadow", "ocean", "home", "giant", "crystal", "ice", "desert",
          "moon", "sun", "bouncy", "repel")


def surface(b, rng):
    if b.get("hole"):
        return shape("ellipse", (0.006, 0.002, 0.04), layer=2)
    style = "sun" if b.get("sun") else b.get("style", "meadow")
    texture = style if style in ("moon", "sun") else "dot"
    return sprite(texture, 2, "globe", [STYLES.index(style), round(rng.uniform(1, 81), 4), 0, 0])


class Painter:
    def __init__(self, s, rng, pid, name, b):
        self.s, self.rng, self.pid, self.name, self.b = s, rng, pid, name, b
        self.d = 2 * b["r"]
        self.n = 0

    def add(self, part, tf, look, **more):
        self.n += 1
        if look is not None:
            more["look"] = look
        return self.s.add(f"{self.pid}-{part.lower().replace(' ', '-')}-{self.n}",
                          f"{self.name} {part}", tf, parent=self.pid, **more)

    def around(self, count, jitter=0.12):
        """Angles spread round the surface, a little uneven."""
        return [j / count * math.tau + self.rng.uniform(-jitter, jitter) for j in range(count)]

    def standing(self, a, w, h, lift=0.0):
        """A transform for something `w` by `h` world units standing on the surface at `a`."""
        rr = 0.5 + (h * 0.5 + lift) / self.d
        return transform(math.cos(a) * rr, math.sin(a) * rr, 0.0, w / self.d, h / self.d,
                         a - math.pi / 2)


def hole(p):
    """A black hole: a dark heart in a bright, turning swirl of hot gas."""
    for j, (k, rgba) in enumerate([(4.2, (0.5, 0.25, 0.95, 0.10)),
                                   (2.8, (1.0, 0.5, 0.25, 0.16)),
                                   (1.8, (1.0, 0.8, 0.5, 0.28))]):
        p.add(f"Swirl {j}", transform(0, 0, 0, k, k * 0.55, j * 0.9),
                      shape("ellipse", (0, 0, 0, 0), rgba[:3] + (rgba[3] * 3,), 0.06 / k,
                            layer=1, blend="add"),
                      spin=script("scripts/world.decay", "Swirl", speed=1.8 - j * 0.5))
    p.add("Halo", transform(0, 0, 0, 2.2, 2.2),
          shape("ellipse", (0.45, 0.2, 0.9, 0.18), layer=1, blend="add"))
    p.add("Rim", transform(0, 0, 0, 1.08, 1.08),
          shape("ellipse", (0, 0, 0, 0), (1.0, 0.85, 0.55, 0.9), 0.05, layer=3))


def repel(p):
    """A pushback world: it pushes rockets away. Arrows point outwards round a
    slowly turning ring."""
    p.add("Field", transform(0, 0, 0, 1 + 3.0 / p.d, 1 + 3.0 / p.d),
          shape("ellipse", (1.0, 0.4, 0.8, 0.10), (1.0, 0.5, 0.85, 0.5), 0.01, layer=1,
                blend="add"))
    ring = p.add("Arrows", transform(0, 0, 0, 1, 1), None,
                 spin=script("scripts/world.decay", "Swirl", speed=-0.4))
    for k in range(10):
        a = k / 10 * math.tau
        rr = 0.5 + 0.55 / p.d
        p.s.add(f"{p.pid}-arrow-{k}", f"{p.name} Arrow",
                transform(math.cos(a) * rr, math.sin(a) * rr, 0, 0.32 / p.d, 0.28 / p.d,
                          a - math.pi / 2),
                parent=ring, look=shape("polygon", (1.0, 0.6, 0.9, 0.85), layer=2, count=3.0))


def paint(s, rng, pid, name, b):
    p = Painter(s, rng, pid, name, b)
    if b.get("hole"):
        hole(p)
        return
    style = "sun" if b.get("sun") else b.get("style", "meadow")
    hue = [round(c*c, 4) for c in b["fill"][:3]]
    if style == "sun":
        hue = [1., .22, .015]
    p.add("Atmosphere", transform(0, 0, 0, 2, 2),
          sprite("dot", 1, "halo", [*hue, int(style == "sun")]))
    if style == "giant":
        p.add("Rings", transform(0, 0, 0, 1.82, .49, -.35), sprite("dot", 3, "rings"))
    if style == "repel":
        repel(p)
    props = {"meadow": ("pines", 9), "crystal": ("gems", 7), "home": ("house", 5)}
    if style not in props:
        return
    art, count = props[style]
    for a in p.around(count, .17):
        if abs(math.cos(a)) < .21 and math.sin(a) > 0:
            continue  # space for the home flag and Pip
        h = min(.84, p.d*.165) * rng.uniform(.62, 1.)
        p.add(art, p.standing(a, h, h, lift=-.08*h), sprite(art, 3))
