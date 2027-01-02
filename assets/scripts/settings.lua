local settings = {}

local boardRadius = false --Checks if the player is near the edge and moves the board accordingly if enabled
local mobileMode = false --Idk if i should but if i do, it'll probably be something aroudn the lines of just changing a few functions to utilize the 4th slot
local secondLife = true -- Setting it false turns off the second life you get automatically

function settings.getBoardRadius()
    return boardRadius
end

function settings.setBoardRadius(temp)
    boardRadius = temp
end

function settings.getMobile()
    return mobileMode
end

function settings.setMobile(temp)
    mobileMode = temp
end

function settings.getSecondLife()
    return secondLife
end

function settings.setSecondLife(temp)
    secondLife = temp 
end

return settings