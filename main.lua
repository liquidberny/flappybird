local push = require "lib.push"
Class = require "lib.class"

require "classes.Bird"
require "classes.Pipe"
require "classes.PipePair"

-- all code related to game state and state machines
require 'StateMachine'
require 'states/BaseState'
require 'states/PlayState'
require 'states/TitleScreenState'
require "states.ScoreState"
require "states.CountdownState"

SPRITE_SHEET = love.graphics.newImage("images/sprite_sheet.png")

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

  smallFont = love.graphics.newFont('font.ttf', 8)
  mediumFont = love.graphics.newFont('flappy.ttf', 14)
  flappyFont = love.graphics.newFont('flappy.ttf', 28)
  hugeFont = love.graphics.newFont('flappy.ttf', 56)
  love.graphics.setFont(flappyFont)

  -- initialize our table of sounds
  gSounds = {
    ['jump'] = love.audio.newSource('jump.wav', 'static'),
    ['explosion'] = love.audio.newSource('explosion.wav', 'static'),
    ['hurt'] = love.audio.newSource('hurt.wav', 'static'),
    ['score'] = love.audio.newSource('score.wav', 'static'),

    -- https://freesound.org/people/xsgianni/sounds/388079/
    ['music'] = love.audio.newSource('marios_way.mp3', 'static')
  }

  -- kick off music
  gSounds['music']:setLooping(true)
  gSounds['music']:play()

  love.window.setMode(WINDOW_WIDTH, WINDOW_HEIGHT, {
    resizable = true,
    vsync = true,
    fullscreen = false
  })
  push:setupScreen(VIRTUAL_WIDTH, VIRTUAL_HEIGHT, WINDOW_WIDTH, WINDOW_HEIGHT, { upscale = "normal" })


  -- initialize state machine with all state-returning functions
  gStateMachine = StateMachine {
    ['title'] = function() return TitleScreenState() end,
    ['play'] = function() return PlayState() end,
    ['score'] = function() return ScoreState() end,
    ["count"] = function() return CountdownState() end,
  }

  gStateMachine:change('title')

  --input table
  love.keyboard.keysPressed = {}

  -- initialize mouse input table
  love.mouse.buttonsPressed = {}
end

function love.keypressed(key)
  --add to our table of keys pressed this frame
  love.keyboard.keysPressed[key] = true
  if key == "escape" then
    love.event.quit()
  end
end

--[[
    LÖVE2D callback fired each time a mouse button is pressed; gives us the
    X and Y of the mouse, as well as the button in question.
]]
function love.mousepressed(x, y, button)
    love.mouse.buttonsPressed[button] = true
end

function love.keyboard.wasPressed(key)
    return love.keyboard.keysPressed[key]
end
--[[
    Equivalent to our keyboard function from before, but for the mouse buttons.
]]
function love.mouse.wasPressed(button)
    return love.mouse.buttonsPressed[button]
end

function love.update(dt)
  --update background
  backgroundScroll = (backgroundScroll + BACKGROUND_SCROLL_SPEED * dt) % BACKGROUND_LOOPING_POINT
  groundScroll = (groundScroll + GROUND_SCROLL_SPEED * dt) % VIRTUAL_WIDTH

  gStateMachine:update(dt)

  love.keyboard.keysPressed = {}
  love.mouse.buttonsPressed = {}
end

function love.draw()
  push:start()

  love.graphics.draw(background, -backgroundScroll, 0)
  gStateMachine:render()
  love.graphics.draw(ground, -groundScroll, VIRTUAL_HEIGHT - 16)

  push:finish()
end
