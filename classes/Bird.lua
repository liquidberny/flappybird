Bird = Class {}

local GRAVITY = 17
--Sprites
function Bird:init()
    self.x = VIRTUAL_WIDTH / 2 - 8
    self.y = VIRTUAL_HEIGHT / 2 - 8
    
    self.frames = {}
    local frame_width = 34
    local frame_height = 24
    
    local quad_width = SPRITE_SHEET:getWidth()
    local quad_height = SPRITE_SHEET:getHeight()

    for i = 0, 3 do
        table.insert(self.frames,
            love.graphics.newQuad(6 + i * frame_width + 22 * i, 982, frame_width, frame_height, quad_width, quad_height))
    end


    self.width = frame_width
    self.height = frame_height
    self.currentFrame = 1 
    self.dy = 0
end

--[[
    AABB collision that expects a pipe, which will have an X and Y and reference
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

function Bird:update(dt)
    self.dy = self.dy + GRAVITY * dt

    if love.keyboard.wasPressed('space') or love.mouse.wasPressed(1) then
        self.dy = -5
        gSounds['jump']:play()

    end
    self.y = self.y + self.dy
    
    self.currentFrame = self.currentFrame > 3 and 1 or self.currentFrame + dt * 10  
    
end

function Bird:render()
    love.graphics.draw(SPRITE_SHEET, self.frames[math.floor(self.currentFrame)], self.x, self.y)
end
