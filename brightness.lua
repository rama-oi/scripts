local brightness = {
    -- Lowest brightness range
    [0] = { cmd = 35, value = 102 },
    [1] = { cmd = 36, value = 104 },
    [2] = { cmd = 37, value = 106 },
    [3] = { cmd = 38, value = 109 },
    [4] = { cmd = 39, value = 111 },
    [5] = { cmd = 40, value = 114 },
    [6] = { cmd = 41, value = 116 },
    [7] = { cmd = 42, value = 118 },

    -- Normal brightness range
    -- [8]  = { cmd = 0,  value = 20 },
    -- [9]  = { cmd = 1,  value = 22 },
    -- [10] = { cmd = 2,  value = 25 },
    -- [11] = { cmd = 3,  value = 27 },
    -- [12] = { cmd = 4,  value = 29 },
    -- [13] = { cmd = 5,  value = 32 },
    -- [14] = { cmd = 6,  value = 34 },
    -- [15] = { cmd = 7,  value = 36 },
    -- [16] = { cmd = 8,  value = 39 },
    -- [17] = { cmd = 9,  value = 41 },
    -- [18] = { cmd = 10, value = 43 },
    -- [19] = { cmd = 11, value = 46 },
    -- [20] = { cmd = 12, value = 48 },
    -- [21] = { cmd = 13, value = 50 },
    -- [22] = { cmd = 14, value = 53 },
    -- [23] = { cmd = 15, value = 55 },
    -- [24] = { cmd = 16, value = 57 },
    -- [25] = { cmd = 17, value = 60 },
    -- [26] = { cmd = 18, value = 62 },
    -- [27] = { cmd = 19, value = 64 },
    -- [28] = { cmd = 20, value = 67 },
    -- [29] = { cmd = 21, value = 69 },
    -- [30] = { cmd = 22, value = 71 },
    -- [31] = { cmd = 23, value = 74 },
    -- [32] = { cmd = 24, value = 76 },
    -- [33] = { cmd = 25, value = 78 },
    -- [34] = { cmd = 26, value = 81 },
    -- [35] = { cmd = 27, value = 83 },
    -- [36] = { cmd = 28, value = 85 },
    -- [37] = { cmd = 29, value = 88 },
    -- [38] = { cmd = 30, value = 90 },
    -- [39] = { cmd = 31, value = 92 },
    -- [40] = { cmd = 32, value = 95 },
    -- [41] = { cmd = 33, value = 97 },
    -- [42] = { cmd = 34, value = 99 },
}

local direction = arg[1]
local state_file = os.getenv("HOME") .. "/.cache/monitor-brightness"

-- Read current brightness level
local file = io.open(state_file, "r")
local current = file and tonumber(file:read("*a")) or 20

if file then
    file:close()
end

-- Adjust brightness
if direction == "up" then
    current = math.min(current + 1, 42)
elseif direction == "down" then
    current = math.max(current - 1, 0)
else
    print("Usage: brightness.lua up|down")
    os.exit(1)
end

-- Retrieve mapped values
local level = brightness[current]

if not level then
    print("Invalid brightness level")
    os.exit(1)
end

-- Apply brightness through DDC/CI
local result = os.execute(
    "ddcutil setvcp 10 " .. level.cmd
)

-- Save state only if command succeeds
if result == true or result == 0 then
    os.execute("mkdir -p " .. os.getenv("HOME") .. "/.cache")

    file = io.open(state_file, "w")
    file:write(current)
    file:close()
end
