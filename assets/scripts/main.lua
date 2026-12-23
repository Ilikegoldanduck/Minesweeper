local main = {}

local board = {}
local x, y = 0, 0 -- Length and Width

--Mine percent
-- 1, -1, 2, -2 etc...
local minePercent = {.2, 0, 0, 0}

function generateBoard()
    for i = 0, x do
        board[i] = {}
        for j = 0, y do
            board[i][j] = 0
        end
    end
    local area = x * y
    local mineAmt = {math.floor(area * minePercent[1]), math.floor(area * minePercent[2]), math.floor(area * minePercent[3]) ,math.floor(area * minePercent[4])}

    for i, v in ipairs(mineAmt) do
        local temp = 0
        while temp < v do
            local width = math.random(0, x)
            local height = math.random(0, y)
            if board[width][height] ~= 0 or (width ~= 0 and height ~= 0) then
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
            end
        end
    end
end

function newDimensions(w, h)
    if w ~= 0 then
        x = w
    end
    if h ~= 0 then
        y = h
    end
end

return main