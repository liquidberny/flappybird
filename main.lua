local push = require "lib.push"
Class = require "lib.class"

require "classes.Bird"
require "classes.Pipe"
require "classes.PipePair"

local background = love.graphics.newImage("images/background.png")
local backgroundScroll = 0

local ground = love.graphics.newImage("images/ground.png")
local groundScroll = 0

local BACKGROUND_SCROLL_SPEED = 30
local GROUND_SCROLL_SPEED = 60

local BACKGROUND_LOOPING_POINT = 413

VIRTUAL_WIDTH = 512
VIRTUAL_HEIGHT = 288

local WINDOW_WIDTH = 1280
local WINDOW_HEIGHT = 720

local bird = Bird()

math.randomseed(os.time())
local pipePairs = {}

local spawnTimer = 0

local lastY = -PIPE_HEIGHT + math.random(80) + 20

local scrolling = true

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  love.window.setTitle("Flappy Bird!")
  love.window.setMode(WINDOW_WIDTH, WINDOW_HEIGHT, {
    resizable = true,
    vsync = true,
    fullscreen = false
  })
  push:setupScreen(VIRTUAL_WIDTH, VIRTUAL_HEIGHT, WINDOW_WIDTH, WINDOW_HEIGHT, { upscale = "normal" })

  --input table
  love.keyboard.keysPressed = {}
end

function love.keypressed(key)
  --add to our table of keys pressed this frame
  love.keyboard.keysPressed[key] = true
  if key == "escape" then
    love.event.quit()
  end
end

--[[
  New function used to check our global input table for keys activated during this frame
]]
function love.keyboard.wasPressed(key)
  if love.keyboard.keysPressed[key] then
    return true
  else
    return false
  end
end

function love.update(dt)
  spawnTimer = spawnTimer + dt

  if spawnTimer > 2 then
    local y = math.max(-PIPE_HEIGHT + 10,
      math.min(lastY + math.random(-20, 20), VIRTUAL_HEIGHT - 90 - PIPE_HEIGHT))

    lastY = y
    table.insert(pipePairs, PipePair(y))
    spawnTimer = 0
  end

  if scrolling == true then
    backgroundScroll = (backgroundScroll + BACKGROUND_SCROLL_SPEED * dt) % BACKGROUND_LOOPING_POINT
    groundScroll = (groundScroll + GROUND_SCROLL_SPEED * dt) % VIRTUAL_WIDTH
    bird:update(dt)

    for k, pair in pairs(pipePairs) do
      pair:update(dt)

      for l, pipe in pairs(pair.pipes) do
        if bird:collides(pipe) then
          scrolling = false
        end
      end

      if pair.x < -PIPE_WIDTH then
        pair.remove = true
      end
    end
  end

  for k, pair in pairs(pipePairs) do
    if pair.remove then
      table.remove(pipePairs, k)
    end
  end

  love.keyboard.keysPressed = {}
end

function love.draw()
  push:start()

  love.graphics.draw(background, -backgroundScroll, 0)
  bird:render()

  for k, pair in pairs(pipePairs) do
    pair:render()
  end

  love.graphics.draw(ground, -groundScroll, VIRTUAL_HEIGHT - 16)
  push:finish()
end
