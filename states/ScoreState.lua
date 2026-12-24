ScoreState = Class { __includes = BaseState }

local medals = {
    bronze = love.graphics.newQuad(224, 954, 44, 44, SPRITE_SHEET),
    silver = love.graphics.newQuad(224, 906, 44, 44, SPRITE_SHEET),
    gold = love.graphics.newQuad(242, 564, 44, 44, SPRITE_SHEET),
    platinum = love.graphics.newQuad(242, 516, 44, 44, SPRITE_SHEET)
}


--[[
    When we enter the score state, we expect to receive the score
    from the play state so we know what to render to the State.
]]
function ScoreState:enter(params)
    self.score = params.score

    if self.score < 5 then
        self.medal = "bronze"
    elseif self.score < 10 then
        self.medal = "silver"
    elseif self.score >= 10 then
        self.medal = "gold"
    end
end

function ScoreState:update(dt)
    -- go back to play if enter is pressed
    if love.keyboard.wasPressed('enter') or love.keyboard.wasPressed('return') then
        gStateMachine:change('count')
    end
end

function ScoreState:render()
    -- simply render the score to the middle of the screen
    love.graphics.setFont(flappyFont)
    love.graphics.printf('You lost!', 0, 64, VIRTUAL_WIDTH, 'center')

    love.graphics.setFont(mediumFont)
    love.graphics.printf('Score: ' .. tostring(self.score), 0, 100, VIRTUAL_WIDTH, 'center')
    love.graphics.printf("Medal: " .. self.medal, 0, 120,VIRTUAL_WIDTH, "center"  )
    love.graphics.draw(SPRITE_SHEET, medals[self.medal],VIRTUAL_WIDTH /2 - 22 , 140  )

    love.graphics.printf('Press Enter to Play Again!', 0, 190, VIRTUAL_WIDTH, 'center')
end
