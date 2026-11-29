local Events = require("src.core.events")

local particlesdata = require("src.data.particles")

local floor, sqrt, cos, sin, rad, atan2 =
    math.floor, math.sqrt, math.cos, math.sin, math.rad, math.atan2
local random = love.math.random

local LAYER = { ground = 1, air = 2 }
local SHAPE = { rect = true, circle = true, plus = true, ring = true }
local MAX = particlesdata.MAX
local JELLY = particlesdata.COLORS.jelly

local pool, freeNumber = {}, MAX
local live, liveNumber = {}, 0
local dropped = 0
local clock = 0

---@type World?
local world
local lastPX, lastPY, dustTimer = nil, nil, 0

local function range(value, where)
  if type(value) == "number" then return value, value end
  assert(type(value) == "table" and type(value[1]) == "number" and type(value[2]) == "number",
    where .. ": expected a number or { min, max }")
  assert(value[1] <= value[2], where .. ": min is greater than max")

  return value[1], value[2]
end

local effects = {}
for name, data in pairs(particlesdata.EFFECTS) do
  local where = "particle effect '" .. name .. "'"
  assert(LAYER[data.layer], where .. ": layer must be 'ground' or 'air'")
  assert(SHAPE[data.shape], where .. ": unkown shape '" .. tostring(data.shape) .. "'")

  local effect = {
    name = name,
    layer = LAYER[data.layer],
    shape = data.shape,
    cooldown = data.cooldown or 0,
    cap = data.cap,
    live = 0,
    last = -math.huge,
    drag = data.drag or 0,
    gravity = data.gravity or 0,
    offset = data.offset or 0,
    center = data.angle and data.angle.center,
    spread = data.angle and data.angle.spread or 360,
    hasAngle = data.angle ~= nil,
  }

  effect.countMin, effect.countMax = range(data.count, where .. " count")
  effect.speedMin, effect.speedMax = range(data.speed, where .. " speed")
  effect.lifeMin, effect.lifeMax = range(data.life, where .. " life")
  assert(effect.lifeMin > 0, where .. ": life must be above 0")

  effect.size0Min, effect.size0Max = range(data.size.from, where .. " size.from")
  effect.size1 = data.size.to
  local color = data.color
  if color.rgb then
    local rgb = assert(particlesdata.COLORS[color.rgb],
      where .. ": unknown color '" .. tostring(color.rgb) .. "'")
    effect.r0, effect.g0, effect.b0,
    effect.r1, effect.g1, effect.b1 =
        rgb[1], rgb[2], rgb[3],
        rgb[1], rgb[2], rgb[3]
    effect.a0, effect.a1 = color.a[1], color.a[2]
  else
    effect.r0, effect.g0, effect.b0, effect.a0 =
        color.from[1], color.from[2], color.from[3], color.from[4]
    effect.r1, effect.g1, effect.b1, effect.a1 =
        color.to[1], color.to[2], color.to[3], color.to[4]
  end

  effects[name] = effect
end

---Creates the pool one time
for i = 1, MAX do
  pool[i] = {
    x = 0,
    y = 0,
    vx = 0,
    vy = 0,
    age = 0,
    life = 1,
    size0 = 1,
    size1 = 0,
    r0 = 0,
    g0 = 0,
    b0 = 0,
    a0 = 0,
    r1 = 0,
    g1 = 0,
    b1 = 0,
    a1 = 0,
    fx = nil
  } --[[@as Particle]]
end

---@param taskId TaskId
local function findNpc(taskId)
  local list = world and world.entities
  if not list then return nil end
  for i = 1, #list do
    local entity = list[i] --[[@as Interactable]]
    if entity.kind == "interactable" and entity.taskId == taskId then return entity end
  end
end

---@class ParticlesSystem
local Particles = {}

---Starts an effect
---@param name string an effect from data/particles.lua
---@param x number
---@param y number
---@param scale? number multiplies the count (and a little the size). Default 1
---@param angle? number centre direction in degrees, for effects that have an `angle`
---@param r? number tint: replaces the effect's colour (alpha still comes from the effect)
---@param g? number
---@param b? number
function Particles.emit(name, x, y, scale, angle, r, g, b)
  local effect = effects[name] --[[@as Effect]]
  assert(effect, "unknown particle effect: " .. tostring(name))

  if effect.cooldown > 0 then
    if clock - effect.last < effect.cooldown then return end
    effect.last = clock
  end

  scale = scale or 1
  local count = floor(random(effect.countMin, effect.countMax) * scale + 0.5)
  local sizeScale = scale > 1 and sqrt(scale) or 1
  local center = angle or effect.center

  for _ = 1, count do
    if freeNumber == 0 then
      dropped = dropped + 1; return
    end
    if effect.cap and effect.live > effect.cap then return end

    local particle = pool[freeNumber] --[[@as Particle]]
    pool[freeNumber] = nil
    freeNumber = freeNumber - 1

    local finalAngle
    if center and (effect.hasAngle or angle) then
      finalAngle = rad(center + (random() * 2 - 1) * effect.spread * 0.5)
    else
      finalAngle = random() * 2 * math.pi
    end

    local speed = effect.speedMin + random() * (effect.speedMax - effect.speedMin)
    particle.x = x + (random() * 2 - 1) * effect.offset
    particle.y = y + (random() * 2 - 1) * effect.offset
    particle.vx, particle.vy = cos(finalAngle) * speed, sin(finalAngle) * speed
    particle.age = 0
    particle.life = effect.lifeMin + random() * (effect.lifeMax - effect.lifeMin)
    particle.size0 = (effect.size0Min + random() * (effect.size0Max - effect.size0Min)) * sizeScale
    particle.size1 = effect.size1 * sizeScale

    if r then
      particle.r0, particle.g0, particle.b0,
      particle.r1, particle.g1, particle.b1 =
          r --[[@as number]],
          g --[[@as number]],
          b --[[@as number]],
          r --[[@as number]],
          g --[[@as number]],
          b --[[@as number]]
    else
      particle.r0, particle.g0, particle.b0, particle.r1, particle.g1, particle.b1 =
          effect.r0, effect.g0, effect.b0, effect.r1, effect.g1, effect.b1
    end
    particle.a0, particle.a1 = effect.a0, effect.a1
    particle.fx = effect

    liveNumber = liveNumber + 1
    live[liveNumber] = particle
    effect.live = effect.live + 1
  end
end

local emit = Particles.emit

local reactions = {
  jelly_died = function(j)
    emit("splat", j.x, j.y, j.size, nil, JELLY[1], JELLY[2], JELLY[3])
    emit("stain", j.x, j.y, j.size, nil, JELLY[1], JELLY[2], JELLY[3])
  end,
  jelly_hit = function(j)
    emit("bit", j.x, j.y, 1, nil, JELLY[1], JELLY[2], JELLY[3])
  end,
  player_hurt = function()
    local p = world and world.player
    if p then emit("burst", p.x, p.y) end
  end,
  player_healed = function(_, x, y) emit("sparkle", x, y) end,
  player_attacked = function(x, y) emit("swish", x, y) end,
  task_target_hit = function(x, y, streak)
    emit("ring", x, y)
    emit("glint", x, y, 0.4 + 0.2 * math.min(streak or 1, 4))
  end,
  task_done = function(taskId)
    local npc = findNpc(taskId)
    if npc then
      emit("ring", npc.x, npc.y - 8, 2)
      emit("glint", npc.x, npc.y - 8, 1.5)
    end
  end,
  structure_built = function(x, y)
    emit("puff", x, y)
    emit("glint", x, y - 6, 0.6)
  end,
  structure_destroyed = function(s) emit("crumble", s.x, s.y) end,
  task_paint = function(x, y) emit("paint", x, y) end,
  task_saw = function(x, y, onLine)
    if onLine then
      emit("sawdust", x, y)
    else
      emit("sawdust", x, y, 1, nil, 1, 0.45, 0.45)
    end
  end,
}

function Particles.clear()
  for i = liveNumber, 1, -1 do
    local particle = live[i] --[[@as Particle]]
    live[i] = nil
    freeNumber = freeNumber + 1
    pool[freeNumber] = particle
  end

  liveNumber = 0
  for _, effect --[[@as Effect]]
  in pairs(effects) do effect.live, effect.last = 0, -math.huge end
  lastPX = nil
end

---@param wrld World
function Particles.init(wrld)
  world = wrld
  Particles.clear()
  dropped = 0
  Events.off_owner(Particles)
  for event, fn in pairs(reactions) do
    Events.on(event --[[@as GameEvent]], fn, Particles)
  end
end

function Particles.update(dt)
  clock = clock + dt

  for i = liveNumber, 1, -1 do
    local particle = live[i] --[[@as Particle]]
    particle.age = particle.age + dt
    if particle.age >= particle.life then
      particle.fx.live = particle.fx.live - 1
      live[i] = live[liveNumber]
      live[liveNumber] = nil
      liveNumber = liveNumber - 1
      freeNumber = freeNumber + 1
      pool[freeNumber] = particle
    else
      local effect = particle.fx --[[@as Effect]]
      local damp = 1 - effect.drag * dt
      if damp < 0 then damp = 0 end

      particle.vx = particle.vx * damp
      particle.vy = particle.vy * damp + effect.gravity * dt

      particle.x = particle.x + particle.vx * dt
      particle.y = particle.y + particle.vy * dt
    end
  end

  local player = world and world.player
  if player and not player.dead and dt > 0 then
    if lastPX then
      local dx, dy = player.x - lastPX, player.y - lastPY
      dustTimer = dustTimer - dt
      if dustTimer <= 0 and sqrt(dx * dx + dy * dy) / dt > particlesdata.DUST.minSpeed then
        dustTimer = particlesdata.DUST.interval
        emit("dust", player.x, player.y + particlesdata.DUST.footOffset, 1, math.deg(atan2(-dy, -dx)))
      end
    end
    lastPX, lastPY = player.x, player.y
  else
    lastPX = nil
  end
end

---@param layer integer
local function drawLayer(layer)
  local lg = love.graphics
  for i = 1, liveNumber do
    local particle = live[i] --[[@as Particle]]
    local effect = particle.fx --[[@as Effect]]

    if effect.layer == layer then
      local k = particle.age / particle.life
      local size = particle.size0 + (particle.size1 - particle.size0) * k
      local px, py = floor(particle.x + 0.5), floor(particle.y + 0.5)
      local shape = effect.shape
      lg.setColor(particle.r0 + (particle.r1 - particle.r0) * k,
        particle.g0 + (particle.g1 - particle.g0) * k,
        particle.b0 + (particle.b1 - particle.b0) * k, particle.a0 + (particle.a1 - particle.a0) * k)
      if shape == "rect" then
        local scale = floor(size + 0.5)
        if scale >= 1 then
          lg.rectangle("fill", px - floor(scale / 2), py - floor(scale / 2), scale,
            scale)
        end
      elseif shape == "plus" then
        local arm = floor(size + 0.5)
        if arm >= 1 then
          lg.rectangle("fill", px - arm, py, arm * 2 + 1, 1)
          lg.rectangle("fill", px, py - arm, 1, arm * 2 + 1)
        end
      elseif shape == "circle" then
        if size >= 0.5 then lg.circle("fill", px, py, size / 2) end
      else
        if size >= 1 then lg.circle("line", px + 0.5, py + 0.5, size) end
      end
    end
  end
  lg.setColor(1, 1, 1, 1)
end

function Particles.drawGround() drawLayer(LAYER.ground) end

function Particles.drawAir() drawLayer(LAYER.air) end

---@return integer, integer, integer
function Particles.stats() return liveNumber, MAX, dropped end

return Particles
