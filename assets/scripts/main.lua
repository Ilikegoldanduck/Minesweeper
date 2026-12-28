local main = {}

local board = {}
local boardChecked = {}
local firstCheck = false
local x, y = 10, 10 -- Length and Width
local nonMines = 0
local timer = 300

local mineSize = 64 --in Pixels

--Mine percent
-- 1, -1, 2, -2 etc...
local minePercent = {.01, 0, 0, 0}

local function checkSurrounding(w, h, i, j)
    return w <= i + 1 and w >= i - 1 and h <= j + 1 and h >= j - 1
end

function main.generateBoard()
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
    local mineAmt = {math.floor(area * minePercent[1]), math.floor(area * minePercent[2]), math.floor(area * minePercent[3]), math.floor(area * minePercent[4])}

    local minesStuff = 0

    for i, v in ipairs(mineAmt) do
        local temp = 0
        while temp < v do
            local width = math.random(1, x)
            local height = math.random(1, y)
            if board[width][height] == 0 then
                if i == 1 then
                    board[width][height] = 1
                elseif i == 2 then
                    board[width][height] = -1
                elseif i == 3 then
                    board[width][height] = 2
                elseif i == 4 then
                    board[width][height] = -2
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

function main.select(i)
    --Huge if table just because I can heh
    if i == 1 then
        x = x + 1
        y = y + 1
    elseif i == 2 then
        timer = timer - 60
        minePercent[1] = minePercent[1] - .01
    elseif i == 3 then
        minePercent[2] = minePercent[2] + .01 
    elseif i == 4 then
        minePercent[3] = minePercent[1] / 2
        minePercent[1] = minePercent[1] / 2
    elseif i == 5 then

    end
end

return main