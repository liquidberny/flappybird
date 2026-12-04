Bird = Class {}

local GRAVITY = 20

function Bird:init()
  self.image = love.graphics.newImage("images/bird.png")
  self.width = self.image:getWidth()
  self.height = self.image:getHeight()

  self.x = VIRTUAL_WIDTH / 2 - (self.width / 2)
  self.y = VIRTUAL_HEIGHT / 2 - (self.height / 2)

  self.dy = 0
end

function Bird:update(dt)
  self.dy = self.dy + GRAVITY * dt

  --negative gravity when we hit space
  if love.keyboard.wasPressed("space") then
    self.dy = -5
  end

  if (self.y + self.dy) > (VIRTUAL_HEIGHT - (self.height + 16)) then
    self.y = VIRTUAL_HEIGHT - (self.height + 16)
  elseif (self.y + self.dy) < 0 then
    self.y = 0
  else
    self.y = self.y + self.dy
  end
end

function Bird:render()
  love.graphics.draw(self.image, self.x, self.y)
end

--[[
  AABB collision thant expects a pipe, which awill have an X and Y reference
  global pipe width and height values.
]]
function Bird:collides(pipe)
  -- the 2's are left and top offsets
  -- the 4's are right and bottom offsets
  -- both offsets are used to shrink the bounding box to give the player
  -- a little bit of leeway with the collision
  if (self.x + 2) + (self.width - 4) >= pipe.x and self.x + 2 <= pipe.x + PIPE_WIDTH then
    if (self.y + 2) + (self.height - 4) >= pipe.y and self.y + 2 <= pipe.y + PIPE_HEIGHT then
      return true
    end
  end

  return false
end
