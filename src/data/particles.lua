local particlesdata = {
  MAX = 600,

  DUST = { minSpeed = 25, interval = 0.08, footOffset = 7 },

  COLORS = {
    jelly = { 0.42, 0.28, 0.64 },
    pink  = { 1.00, 0.45, 0.65 },
    cream = { 0.97, 0.93, 0.85 },
    wall  = { 0.49, 0.21, 0.51 },
    hurt  = { 0.90, 0.25, 0.30 },
    heal  = { 0.45, 1.00, 0.60 },
    white = { 1.00, 1.00, 1.00 },
    dust  = { 0.88, 0.80, 0.68 },
  },

  EFFECTS = {
    dust = {
      layer = "ground",
      shape = "rect",
      count = { 1, 2 },
      offset = -2,
      speed = { 6, 16 },
      angle = { spread = 70 },
      life = { 0.25, 0.45 },
      drag = 4,
      size = { from = 3, to = 1 },
      color = { rgb = "dust", a = { 0.6, 0 } }
    },

    puff = {
      layer = "ground",
      shape = "rect",
      count = { 7, 9 },
      offset = 4,
      speed = { 10, 35 },
      life = { 0.3, 0.55 },
      drag = 5,
      size = { from = 4, to = 1 },
      color = { rgb = "dust", a = { 0.7, 0 } }
    },

    splat = {
      layer = "air",
      shape = "rect",
      count = { 7, 10 },
      offset = 3,
      speed = { 40, 110 },
      life = { 0.3, 0.55 },
      drag = 2.5,
      gravity = 170,
      size = { from = 3, to = 1 },
      color = { rgb = "jelly", a = { 0.95, 0 } }
    },

    stain = {
      layer = "ground",
      shape = "rect",
      count = { 3, 5 },
      offset = 5,
      cap = 150,
      speed = { 0, 22 },
      life = { 3, 5 },
      drag = 8,
      size = { from = { 3, 5 }, to = 2 },
      color = { rgb = "jelly", a = { 0.55, 0 } }
    },

    bit = {
      layer = "air",
      shape = "rect",
      count = { 3, 4 },
      offset = 2,
      speed = { 30, 75 },
      life = { 0.15, 0.3 },
      drag = 3,
      gravity = 120,
      size = { from = 2, to = 1 },
      color = { rgb = "jelly", a = { 1, 0 } }
    },

    burst = {
      layer = "air",
      shape = "rect",
      count = { 8, 10 },
      speed = { 40, 100 },
      life = { 0.2, 0.4 },
      drag = 3,
      size = { from = 3, to = 1 },
      color = { rgb = "hurt", a = { 1, 0 } }
    },

    sparkle = {
      layer = "air",
      shape = "plus",
      count = { 4, 6 },
      offset = 6,
      speed = { 8, 28 },
      angle = { center = -90, spread = 100 },
      life = { 0.5, 0.85 },
      drag = 1,
      gravity = -10,
      size = { from = 3, to = 1 },
      color = { rgb = "heal", a = { 1, 0 } }
    },

    glint = {
      layer = "air",
      shape = "plus",
      count = { 8, 12 },
      offset = 3,
      speed = { 30, 80 },
      life = { 0.4, 0.7 },
      drag = 3,
      size = { from = 4, to = 1 },
      color = { from = { 1.0, 0.85, 0.35, 1 }, to = { 1.0, 1.0, 1.0, 0 } }
    },

    ring = {
      layer = "air",
      shape = "ring",
      count = 1,
      speed = 0,
      life = { 0.25, 0.35 },
      size = { from = 2, to = 13 },
      color = { rgb = "white", a = { 0.9, 0 } }
    },

    swish = {
      layer = "air",
      shape = "rect",
      count = { 2, 7 },
      offset = 14,
      speed = { 25, 64 },
      life = { 0.1, 0.2 },
      drag = 5,
      size = { from = 2, to = 1 },
      color = { rgb = "white", a = { 0.9, 0 } }
    },

    paint = {
      layer = "air",
      shape = "rect",
      count = { 1, 2 },
      offset = 2,
      cooldown = 0.04,
      speed = { 10, 40 },
      angle = { center = -90, spread = 160 },
      life = { 0.25, 0.5 },
      gravity = 130,
      size = { from = 2, to = 1 },
      color = { rgb = "pink", a = { 0.95, 0 } }
    },

    sawdust = {
      layer = "air",
      shape = "rect",
      count = { 1, 2 },
      offset = 2,
      cooldown = 0.05,
      speed = { 15, 45 },
      angle = { center = -90, spread = 140 },
      life = { 0.3, 0.5 },
      gravity = 140,
      size = { from = 2, to = 1 },
      color = { rgb = "cream", a = { 1, 0 } }
    },

    crumble = {
      layer = "air",
      shape = "rect",
      count = { 12, 16 },
      offset = 5,
      speed = { 30, 95 },
      life = { 0.4, 0.8 },
      drag = 2,
      gravity = 150,
      size = { from = 3, to = 1 },
      color = { rgb = "wall", a = { 1, 0 } }
    },
  },
}

return particlesdata
