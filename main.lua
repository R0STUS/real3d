local function clamp(n)
    return math.max(1, math.min(mapSize, n))
end

local function checkVal(n)
    if (n > 1.25) then
        return 1
    else
        return 0
    end
end

function remap()
    for xx = 1, mapSize do
        if Map[xx] == nil then
            Map[xx] = {}
            for yy = 1, mapSize do
                Map[xx][yy] = checkVal(love.math.random() * 2)
            end
        end
    end
end

local function get_direction(cx, cy, cz, x, y, z)
    local dx = x - cx
    local dy = y - cy
    local dz = z - cz
    local yaw = math.atan2(dx, dz)
    local pitch = math.asin(-dy / math.sqrt(dx*dx + dy*dy + dz*dz));
    return yaw, pitch
end

local deg2rad = math.pi / 100

local function move(dx, dri)
    local a = (dir[1] + dri) * deg2rad
    camPos[1] = camPos[1] + (math.sin(a) * dx)
    camPos[3] = camPos[3] + (math.cos(a) * dx)
end

local function turn(tox, toy)
    dir[1] = (dir[1] + tox)
    dir[2] = (dir[2] + toy)
    if dir[1] < -180 then
        dir[1] = 180
    end
    if dir[1] > 180 then
        dir[1] = -180
    end
    print(dir[1], dir[2])
end

function love.load()
    Resl = {love.graphics.getWidth(), love.graphics.getHeight()}
    if Resl[1] < Resl[2] then
        sqs = Resl[1]
    else
        sqs = Resl[2]
    end
    Map = {}
    mapSize = 16
    fov = 90
    remap()
    time = 0
    speed = 0.25
    dir = {0, 0}
    camPos = {0,0,0}
    accur = 1920
    moveSpeed = 0.1
    rotSpeed  = 2.5
    walkK = 1 / (256 / mapSize)
    Keys = {
        {"w", function() move(moveSpeed, 0) end},
        {"s", function() move(-moveSpeed, 0) end},
        {"a", function() move(-moveSpeed, 45) end},
        {"d", function() move(moveSpeed, 45) end},
        {"up",    function() turn(0, -rotSpeed) end},
        {"down",  function() turn(0, rotSpeed) end},
        {"left",  function() turn(-rotSpeed, 0) end},
        {"right", function() turn(rotSpeed, 0) end}
    }
    Polygons = {
        {
            { -0.5, -0.5, 3 },
            {  0.5, -0.5, 3 },
            {  0.5,  0.5, 3 }
        },
        {
            { -0.5, -0.5, 3 },
            {  0.5,  0.5, 3 },
            { -0.5,  0.5, 3 }
        },
        {
            { -0.5, -0.5, 3 },
            {  0.5, -0.5, 3 },
            {  0.0,  0.0, 4 }
        },
        {
            {  0.5, -0.5, 3 },
            {  0.5,  0.5, 3 },
            {  0.0,  0.0, 4 }
        },
        {
            {  0.5,  0.5, 3 },
            { -0.5,  0.5, 3 },
            {  0.0,  0.0, 4 }
        },
        {
            { -0.5,  0.5, 3 },
            { -0.5, -0.5, 3 },
            {  0.0,  0.0, 4 }
        }
    }
end

function love.draw()
    local v = Resl[2] / Resl[1]
    local reslFovX = (fov * deg2rad) / Resl[1]
    local reslFovY = ((fov * v) * deg2rad) / Resl[2]
    for _, p in ipairs(Polygons) do
        local pDirs = {}
        local render = true
        for i = 1, 3 do
            local yw, pc = get_direction(camPos[1], camPos[2], camPos[3], p[i][1], p[i][2], p[i][3])
            table.insert(pDirs, {yw, pc})
        end
        if render then
            local rendering = {}
            for i = 1, 3 do
                local sx = (pDirs[i][1] - (dir[1] * deg2rad)) / reslFovX + Resl[1] / 2
                local sy = (pDirs[i][2] - (dir[2] * deg2rad)) / reslFovY + Resl[2] / 2
                table.insert(rendering, {sx, sy})
                print(pDirs[i][1], pDirs[i][2])
            end
            love.graphics.polygon("line", rendering[1][1], rendering[1][2], rendering[2][1], rendering[2][2], rendering[3][1], rendering[3][2])
        end
    end
end

function love.update(dt)
    for i, k in ipairs(Keys) do
        if (love.keyboard.isDown(k[1])) then
            k[2]()
        end
    end
end

function love.resize(x, y)
    Resl = {x, y}
    if x < y then
        sqs = x
    else
        sqs = y
    end
end

function love.keypressed(key, scancode, isrepeat)
    if key == "escape" or key == "q" then
        os.exit(0)
    end
end
