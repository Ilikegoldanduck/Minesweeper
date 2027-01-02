local main = {}

local board = {}
local boardChecked = {}
local firstCheck = false
local x, y = 10, 10 -- Length and Width
local nonMines = 0
local mineCount = 0
local timers = 300

local mineSize = 64 --in Pixels

local flagDisable = false
local flagDisappear = false
local timerDisable = false
local secondLife = true
local error = 0
local calculatedError = 0

local settings = require("assets.scripts.settings")

--Mine percent
-- 1, -1, 2, -2 etc...
local minePercent = {.15, 0, 0}

local function checkSurrounding(w, h, i, j)
    return w <= i + 1 and w >= i - 1 and h <= j + 1 and h >= j - 1
end

function main.reset()
    error = 0
    flagDisable = false
    timerDisable = false
    flagDisappear = false
    minePercent = {.15, 0, 0}
    x, y = 10, 10
    timers = 300
    calculatedError = 0
end

function main.generateBoard()
    secondLife = settings.getSecondLife()
    local now = os.date("*t")
    mineCount = 0
    math.randomseed((now.sec + 1) * (now.min + 1) * (now.hour + 1))

    if error > 0 then
        if math.random(0, 1) == 1 then
            calculatedError = math.random(0, error)
        else
            calculatedError = -1 * math.random(0, error)
        end
    else
        calculatedError = 0
    end
    firstCheck = false
    for i = 1, x do
        board[i] = {}
        boardChecked[i] = {}
        for j = 1, y do
            board[i][j] = 0
            boardChecked[i][j] = false
        end
    end
    local area = x * y
    local mineAmt = {math.floor(area * minePercent[1]), math.floor(area * minePercent[2]), math.floor(area * minePercent[3])}

    local minesStuff = 0

    for i, v in ipairs(mineAmt) do
        local temp = 0
        while temp < v do
            local width = math.random(1, x)
            local height = math.random(1, y)
            if board[width][height] == 0 then
                if i == 1 then
                    board[width][height] = 1
                    mineCount = mineCount + 1
                elseif i == 2 then
                    board[width][height] = -1
                    mineCount = mineCount - 1
                elseif i == 3 then
                    board[width][height] = 2
                    mineCount = mineCount + 2
                end
                temp = temp + 1
                minesStuff = minesStuff + 1
            end
        end
    end 

    nonMines = x * y - minesStuff
end

function main.getMines()
    return x * y - nonMines
end

function main.getDensity()
    return minePercent
end

function main.hasError()
    if error ~= 0 then
        return "±" .. error
    end
    return "None"
end

function main.getMineCount()
    return mineCount
end

function main.removeSurrounding(w, h)
    local mines = {}

    for i = -1, 1 do
        for j = -1, 1 do
            if (w + i > 0 and w + i <= #board and h + j > 0 and h + j < #board[1]) and board[w + i][h + j] ~= 0 then
                table.insert(mines, board[w + i][h + j])
                board[w + i][h + j] = 0
            end
        end
    end

    while #mines > 0 do
        local width = math.random(1, x)
        local height = math.random(1, y)
        if board[width][height] == 0 and not checkSurrounding(width, height, w, h) then
            board[width][height] = table.remove(mines)
        end
    end
end 

function main.getMineList(w, h)
    local temp = 0
    local hasNegative = false
    for i = -1, 1 do
        for j = -1, 1 do
            if (w + i > 0 and h + j > 0 and w + i <= x and h + j <= y) and (board[w + i][h + j] ~= 0) then
                if board[w + i][h + j] < 0 then
                    hasNegative = true
                end
                temp = temp + board[w + i][h + j]
            end
        end
    end
    return {temp, hasNegative}
end 

function main.getnonMines()
    return nonMines
end

function main.getCurrMine(w, h)
    return board[w][h]
end

function main.changeDistribution(r, n, dr, dn)
    for i, v in ipairs({r, n, dr, dn}) do
        if v ~= -1 then
            minePercent[i] = v
        end
    end
end

function main.newDimensions(w, h)
    if w ~= 0 then
        x = w
    end
    if h ~= 0 then
        y = h
    end
end

function main.getTileChecked(w, h)
    return boardChecked[w][h] 
end

function main.setTileChecked(w, h)
    if not firstCheck then
        firstCheck = true
        main.removeSurrounding(w, h)
    end
    boardChecked[w][h] = true
end

function main.setTileSize(s)
    mineSize = s
end

function main.getTileSize()
    return mineSize
end

function main.getSize()
    return {x, y}
end

local maxAnimFrames = 48

function main.getMaxAnims()
    return maxAnimFrames
end

function main.convert(str)
    if string.len(str) > 3 then
        local mod = string.sub(str, 1, -5)
        local type = string.sub(str, -4)
        local frame = 0
        if mod == "regular" then
            frame = 2
        elseif mod == "double" then
            frame = 3
        elseif mod == "negative" then
            frame = 4
        end
        if type == "Mine" then
            return (frame + 3)
        elseif type == "Flag" then
            return frame
        end
    elseif tonumber(str) == nil then
        local frame = tonumber(str:match("%d+"))
        if frame == 0 then
            return 25
        else
            return (33 + frame)
        end
    else
        if tonumber(str) >= 0 then 
            return (tonumber(str) + 8)
        else
            return (25 - tonumber(str))
        end
    end
end

local function reduceDensity(mineType, reduceAmt)
    if minePercent[mineType] - reduceAmt < 0 then
        minePercent[mineType] = 0
    else
        minePercent[mineType] = minePercent[mineType] - reduceAmt
    end
end

local cardInventory = {}

local maxCards = 15

function main.restockCards()
    for i = 1, maxCards do
        cardInventory[i] = i
    end
end

function main.getRandomCard()
    return table.remove(cardInventory, math.random(1, #cardInventory))
end

function main.returnCard(num)
    table.insert(cardInventory, num)
end

function main.returnMaxCards()
    return maxCards
end

function main.getCardsAvail()
    return #cardInventory
end

local function removeCard(num)
    for i, v in ipairs(cardInventory) do
        if v == num then
            table.remove(cardInventory, i)
        end
    end
end

function main.select(i)
    --Huge if table just because I can heh
    if i == 1 then
        x = x + 3
        y = y + 3
        reduceDensity(1, .01)
    elseif i == 2 then
        timers = timers - 60
        reduceDensity(1, .01)
        reduceDensity(2, .01)
        reduceDensity(3, .01)
    elseif i == 3 then
        minePercent[2] = minePercent[2] + .03
    elseif i == 4 then
        minePercent[3] = minePercent[3] + minePercent[1] / 2
        minePercent[1] = minePercent[1] / 2
    elseif i == 5 then
        minePercent[1] = minePercent[1] + .06
        timers = timers + 60
    elseif i == 6 then
        temp = minePercent[1]
        minePercent[1] = minePercent[3]
        minePercent[3] = minePercent[2]
        minePercent[2] = temp
    elseif i == 7 then
        minePercent[1] = minePercent[1] + minePercent[2] / 2
        minePercent[2] = minePercent[2] / 2
    elseif i == 8 then
        if not flagDisable then
            flagDisable = true
            removeCard(11)
            reduceDensity(1, .06)
        end
    elseif i == 9 then
        if not timerDisable then
            timerDisable = true
            timers = timers + 120        
        end
    elseif i == 10 then
        error = error + 5
        timers = timers + 60
    elseif i == 11 then
        flagDisappear = true
        timer = timer + 60
    elseif i == 12 then
        timer = timer - 120
        reduceDensity(1, .02)
        reduceDensity(2, .02)
        reduceDensity(3, .02)
    elseif i == 13 then
        minePercent[2] = minePercent[2] + .02
        minePercent[1] = minePercent[1] + .02
        reduceDensity(3, .04)
    elseif i == 14 then
        minePercent[1] = minePercent[1] + .02
    elseif i == 15 then
        x = x + 2
        y = y + 2
    elseif i == 16 then
    elseif i == 17 then
    elseif i == 18 then
    elseif i == 19 then
    elseif i == 20 then

    end
end

function main.returnTimerDisable()
    return timerDisable
end

function main.returnFlagDisable()
    return flagDisable
end

function main.returnFlagDisappear()
    return flagDisappear
end

function main.returnError()
    return calculatedError
end

function main.returnTimer()
    return timers
end

function main.returnModifiers()
    local temp = {}
    if timerDisable then
        temp[1] = "Disabled"
    else
        temp[1] = "Enabled"
    end
    if flagDisable then
        temp[2] = "Disabled"
    else
        temp[2] = "Enabled"
    end
    if flagDisappear and not flagDisable then
        temp[3] = "Enabled"
    else
        temp[3] = "Disabled"
    end
    if secondLife then
        temp[4] = "Enabled"
    else
        temp[4] = "Disabled"
    end
    return temp
end

return main