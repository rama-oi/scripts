#!/usr/bin/env lua

local options = {
    sides = nil,
    radius = 25,
    speed = 5
}

local function usage()
    print([[
Usage: lua polygon.lua [options]

  --sides SIDES       Number of polygon sides
  --radius RADIUS     Polygon radius (default: 25)
  --speed MS          Milliseconds between frames (default: 20)
  -h, --help          Show this help
]])
end

-- Parse arguments
local i = 1

while i <= #arg do
    local a = arg[i]

    if a == "-h" or a == "--help" then
        usage()
        return
    end

    local key = ({
        ["--sides"] = "sides",
        ["--radius"] = "radius",
        ["--speed"] = "speed"
    })[a]

    if not key then
        io.stderr:write("Unknown option: " .. a .. "\n")
        usage()
        os.exit(1)
    end

    i = i + 1

    local value = tonumber(arg[i])

    if not value or value % 1 ~= 0 then
        io.stderr:write("Invalid value for " .. a .. "\n")
        os.exit(1)
    end

    options[key] = value
    i = i + 1
end

if options.sides and options.sides < 3 then
    io.stderr:write("Error: --sides must be 3 or greater.\n")
    os.exit(1)
end

if options.radius < 1 then
    io.stderr:write("Error: --radius must be greater than 0.\n")
    os.exit(1)
end

if options.speed < 1 then
    io.stderr:write("Error: --speed must be greater than 0.\n")
    os.exit(1)
end

-- Terminal dimensions
local function terminal_size()
    local p = io.popen("stty size 2>/dev/null")

    if not p then
        return 80, 24
    end

    local result = p:read("*a")
    p:close()

    local rows, cols = result:match("(%d+)%s+(%d+)")

    return tonumber(cols) or 80, tonumber(rows) or 24
end

-- ANSI colors
local RESET = "\27[0m"
local WHITE = "\27[37m"
local YELLOW = "\27[33m"

local colors = {
    "\27[31m",
    "\27[32m",
    "\27[33m",
    "\27[34m",
    "\27[35m",
    "\27[36m",
    "\27[90m",
    "\27[91m",
    "\27[92m",
    "\27[93m",
    "\27[94m",
    "\27[95m",
    "\27[96m"
}

local function random_color()
    return colors[math.random(#colors)]
end

local function round(n)
    return math.floor(n + 0.5)
end

-- Bresenham line algorithm
local function line(x1, y1, x2, y2, char, color)
    char = char or "·"
    color = color or YELLOW

    local sx = x1 < x2 and 1 or -1
    local sy = y1 < y2 and 1 or -1

    local dx = math.abs(x2 - x1)
    local dy = math.abs(y2 - y1)

    local err = dx - dy

    local start_x = x1
    local start_y = y1

    while true do
        io.write(string.format(
            "\27[%d;%dH%s%s%s",
            y1, x1, color, char, RESET
        ))

        if x1 == x2 and y1 == y2 then
            break
        end

        local e2 = 2 * err

        if e2 > -dy then
            err = err - dy
            x1 = x1 + sx
        end

        if e2 < dx then
            err = err + dx
            y1 = y1 + sy
        end
    end

    io.write(string.format(
        "\27[%d;%dH%s●%s",
        start_y, start_x, WHITE, RESET
    ))

    io.write(string.format(
        "\27[%d;%dH%s●%s",
        y2, x2, WHITE, RESET
    ))
end

-- Animation
local function render()
    local width, height = terminal_size()

    local mx = width
    local my = height - 1

    local x = math.floor(mx / 2)
    local y = math.floor(my / 2)

    local angle = 0
    local radius = options.radius

    local fixed_sides = options.sides
    local sides = fixed_sides or 3

    local max_sides = 15
    local min_sides = 3

    local side_direction = 1
    local rotation = 1.5

    local mov_x = 1
    local mov_y = 1

    local current_color = random_color()

    local was_hit_x = false
    local was_hit_y = false

    local frame_delay = options.speed / 1000

    while true do
        -- Check for ESC without blocking
        local key = io.stdin:read(1)

        if key == "\27" then
            break
        end

        -- Detect terminal resizing
        local new_width, new_height = terminal_size()

        if new_width ~= width or new_height ~= height then
            width, height = new_width, new_height

            mx = width
            my = height - 1

            -- Keep polygon within terminal bounds
            x = math.max(2, math.min(x, mx - 2))
            y = math.max(2, math.min(y, my - 2))

            io.write("\27[2J\27[H")
        end

        angle = angle + rotation

        x = x + mov_x
        y = y + mov_y

        local difference = 360 / sides

        local cx = {}
        local cy = {}

        local hit_x = false
        local hit_y = false

        for c = 0, sides - 1 do
            local radians =
                (angle + difference * c) * math.pi / 180

            cx[c] = round(
                x + math.cos(radians) * radius
            )

            cy[c] = round(
                y + math.sin(radians) * radius * 0.5
            )

            if cx[c] >= mx or cx[c] <= 1 then
                hit_x = true
            end

            if cy[c] >= my or cy[c] <= 1 then
                hit_y = true
            end
        end

        io.write("\27[2J\27[H")

        -- Draw spokes
        for c = 0, sides - 1 do
            line(x, y, cx[c], cy[c])
        end

        -- Draw polygon edges
        for c = 0, sides - 2 do
            line(
                cx[c], cy[c],
                cx[c + 1], cy[c + 1],
                "•", current_color
            )
        end

        -- Close polygon
        line(
            cx[sides - 1], cy[sides - 1],
            cx[0], cy[0],
            "•", current_color
        )

        -- Horizontal collision
        if hit_x and not was_hit_x then
            mov_x = -mov_x

            current_color = random_color()
            rotation = -rotation

            if not fixed_sides then
                sides = sides + side_direction

                if sides >= max_sides then
                    sides = max_sides
                    side_direction = -1
                elseif sides <= min_sides then
                    sides = min_sides
                    side_direction = 1
                end
            end
        end

        -- Vertical collision
        if hit_y and not was_hit_y then
            mov_y = -mov_y
        end

        was_hit_x = hit_x
        was_hit_y = hit_y

        io.flush()

        os.execute("sleep " .. frame_delay)
    end
end

-- Terminal cleanup
local p = io.popen("stty -g")
local original_tty = p:read("*l")
p:close()

local function cleanup()
    if original_tty then
        os.execute("stty " .. original_tty)
    end

    io.write("\27[?25h\27[2J\27[H")
    io.flush()
end

local function main()
    math.randomseed(os.time())

    os.execute("stty -echo -icanon min 0 time 0")

    io.stdin:setvbuf("no")

    io.write("\27[2J\27[H\27[?25l")
    io.flush()

    local ok, err = pcall(render)

    cleanup()

    if not ok then
        io.stderr:write(tostring(err), "\n")
        os.exit(1)
    end
end

main()
