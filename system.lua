#!/usr/bin/env lua

local script = debug.getinfo(1, "S").source:sub(2)
local script_dir = script:match("(.*/)") or "./"

local lotus = dofile(script_dir .. "lotus.lua")

-- Utilities

local function command(cmd)
    local pipe = io.popen(cmd .. " 2>/dev/null")
    if not pipe then return "Unknown" end

    local result = pipe:read("*a")
    pipe:close()

    result = result:gsub("^%s*(.-)%s*$", "%1")
    return result ~= "" and result or "Unknown"
end

local function readfile(path)
    local file = io.open(path, "r")
    if not file then return nil end

    local data = file:read("*a")
    file:close()

    return data
end

local function trim(value)
    if not value then return "Unknown" end
    return value:gsub("^%s*(.-)%s*$", "%1")
end

local function gib(bytes)
    return string.format("%.2f GiB", bytes / 1073741824)
end

-- Operating system

local function detect_os()
    local release = readfile("/etc/os-release")

    if release then
        local name = release:match('PRETTY_NAME="([^"]+)"')
        if name then return name end
    end

    return command("uname -s")
end

local function detect_kernel()
    return "Linux " .. command("uname -r")
end

-- Host / hardware model

local function detect_host()
    local vendor = readfile(
        "/sys/devices/virtual/dmi/id/sys_vendor"
    )

    local model = readfile(
        "/sys/devices/virtual/dmi/id/product_name"
    )

    local version = readfile(
        "/sys/devices/virtual/dmi/id/product_version"
    )

    vendor = trim(vendor)
    model = trim(model)
    version = trim(version)

    if model ~= "Unknown" then
        local result = model

        if vendor ~= "Unknown"
            and not model:lower():find(vendor:lower(), 1, true)
        then
            result = vendor .. " " .. model
        end

        if version ~= "Unknown" and version ~= "1.0" then
            result = result .. " (" .. version .. ")"
        end

        return result
    end

    return command("hostname")
end

-- CPU

local function detect_cpu()
    local cpu = command(
        "grep -m1 'model name' /proc/cpuinfo"
    )

    cpu = cpu:match(":%s*(.+)") or cpu

    return cpu
end

-- GPU

local function detect_gpu()
    local gpu = command(
        "lspci | grep -iE 'VGA compatible controller|3D controller|Display controller' | head -1"
    )

    if gpu == "Unknown" then
        return "Unknown"
    end

    gpu = gpu:match(":%s*(.+)") or gpu

    -- Remove PCI revision information if present.
    gpu = gpu:gsub("%s*%([^)]*[Rr]ev[^)]*%)", "")

    return gpu
end

-- Memory

local function detect_memory()
    local mem = readfile("/proc/meminfo")
    if not mem then return "Unavailable" end

    local total = tonumber(
        mem:match("MemTotal:%s+(%d+)")
    )

    local available = tonumber(
        mem:match("MemAvailable:%s+(%d+)")
    )

    if not total or not available then
        return "Unavailable"
    end

    local used = (total - available) * 1024

    return gib(used) .. " / " .. gib(total * 1024)
        .. string.format(" (%.0f%%)", used / (total * 1024) * 100)
end

-- Swap

local function detect_swap()
    local mem = readfile("/proc/meminfo")
    if not mem then return "Unavailable" end

    local total = tonumber(
        mem:match("SwapTotal:%s+(%d+)")
    )

    local free = tonumber(
        mem:match("SwapFree:%s+(%d+)")
    )

    if not total or not free then
        return "Unavailable"
    end

    local used = (total - free) * 1024

    return gib(used) .. " / " .. gib(total * 1024)
        .. string.format(" (%.0f%%)",
            total > 0 and (total - free) / total * 100 or 0)
end

-- Uptime

local function detect_uptime()
    local uptime = readfile("/proc/uptime")
    if not uptime then return "Unknown" end

    local seconds = tonumber(uptime:match("^(%S+)"))
    if not seconds then return "Unknown" end

    local days = math.floor(seconds / 86400)
    local hours = math.floor(seconds % 86400 / 3600)
    local minutes = math.floor(seconds % 3600 / 60)

    if days > 0 then
        return string.format(
            "%d days, %d hours, %d mins",
            days, hours, minutes
        )
    end

    return string.format(
        "%d hours, %d mins",
        hours, minutes
    )
end

-- Disk

local function detect_disk()
    local disk = command("df -B1 /")

    local line = disk:match("[^\n]+\n([^\n]+)")
    if not line then return "Unknown" end

    local total, used, available = line:match(
        "%S+%s+(%d+)%s+(%d+)%s+(%d+)"
    )

    if not total then return "Unknown" end

    total = tonumber(total)
    used = tonumber(used)
    available = tonumber(available)

    return string.format(
        "%.2f GiB / %.2f GiB (%.0f%%) - ext4",
        used / 1073741824,
        total / 1073741824,
        used / total * 100
    )
end

-- Display (Sway / Wayland)

local function detect_display()
    local outputs = command("swaymsg -t get_outputs")

    if outputs == "Unknown" then
        return "Unavailable"
    end

    local name = outputs:match('"name"%s*:%s*"([^"]+)"')
    local make = outputs:match('"make"%s*:%s*"([^"]+)"')
    local model = outputs:match('"model"%s*:%s*"([^"]+)"')

    local width = tonumber(
        outputs:match('"width"%s*:%s*(%d+)')
    )

    local height = tonumber(
        outputs:match('"height"%s*:%s*(%d+)')
    )

    local refresh = tonumber(
        outputs:match('"refresh"%s*:%s*(%d+)')
    )

    local scale = tonumber(
        outputs:match('"scale"%s*:%s*([%d%.]+)')
    )

    local description = model or name or "Unknown"

    if make and make ~= "" and make ~= "Unknown" then
        description = make .. " " .. description
    end

    if width and height then
        description = description .. ": "
            .. width .. "x" .. height
    end

    if scale then
        description = description .. " @ "
            .. scale .. "x"
    end

    if refresh then
        description = description .. string.format(
            ", %.0f Hz", refresh / 1000
        )
    end

    return description
end

-- Network / local IP

local function detect_ip()
    local route = command("ip -o -4 route get 1.1.1.1")

    if route == "Unknown" then
        return "Unavailable"
    end

    local interface = route:match("dev%s+(%S+)")
    local address = route:match("src%s+(%S+)")

    if not interface or not address then
        return "Unavailable"
    end

    local addresses = command(
        "ip -o -4 addr show dev " .. interface
    )

    local cidr = addresses:match("inet%s+([%d%.]+/%d+)")

    return interface .. ": " .. (cidr or address)
end

-- Battery

local function detect_battery()
    local battery = command(
        "for d in /sys/class/power_supply/BAT*; do "
        .. "if [ -f \"$d/capacity\" ]; then "
        .. "echo \"$(basename \"$d\") "
        .. "$(cat \"$d/capacity\") "
        .. "$(cat \"$d/status\")\"; break; "
        .. "fi; done"
    )

    if battery == "Unknown" then
        return "Not detected"
    end

    local name, capacity, status = battery:match(
        "^(%S+)%s+(%d+)%s+(.+)$"
    )

    if not capacity then return "Unavailable" end

    return capacity .. "% [" .. status .. "]"
end

-- Terminal colors

local reset = "\27[0m"

-- Collect system information

local info = {
    { "OS",       detect_os() },
    { "Host",     detect_host() },
    { "Kernel",   detect_kernel() },
    { "Uptime",   detect_uptime() },
    { "Display",  detect_display() },
    { "CPU",      detect_cpu() },
    { "GPU",      detect_gpu() },
    { "Memory",   detect_memory() },
    { "Swap",     detect_swap() },
    { "Disk (/)", detect_disk() },
    { "Local IP", detect_ip() },
    { "Battery",  detect_battery() },
}

-- Display results

local indentation = 0

local function render()
    io.write("\27[2J\27[H")

    print("")

    local logo = [[
   ██████   █████  ███                 ███████     █████████
  ▒▒██████ ▒▒███  ▒▒▒                ███▒▒▒▒▒███  ███▒▒▒▒▒███
   ▒███▒███ ▒███  ████  █████ █████ ███     ▒▒███▒███    ▒▒▒
   ▒███▒▒███▒███ ▒▒███ ▒▒███ ▒▒███ ▒███      ▒███▒▒█████████
   ▒███ ▒▒██████  ▒███  ▒▒▒█████▒  ▒███      ▒███ ▒▒▒▒▒▒▒▒███
   ▒███  ▒▒█████  ▒███   ███▒▒▒███ ▒▒███     ███  ███    ▒███
   █████  ▒▒█████ █████ █████ █████ ▒▒▒███████▒  ▒▒█████████
  ▒▒▒▒▒    ▒▒▒▒▒ ▒▒▒▒▒ ▒▒▒▒▒ ▒▒▒▒▒    ▒▒▒▒▒▒▒     ▒▒▒▒▒▒▒▒▒
]]

    print("\27[" .. lotus.accent .. "m" .. logo .. reset)

    for _, item in ipairs(info) do
        io.write(
            "\27[" .. lotus.accent .. ";1m" ..
            "  "
            .. string.format("%-" .. indentation .. "s", item[1] .. ":")
            .. reset .. "  "
            .. item[2] .. " \n"
        )
    end
end

local function wait_for_key()
    local old_settings = command("stty -g")

    os.execute("stty -echo -icanon min 1 time 0")

    io.write("\n" .. "\27[" .. lotus.accent_2 .. ";1m" .. "  [press any key to continue]  " .. reset)
    io.flush()

    io.read(1)

    if old_settings ~= "Unknown" then
        os.execute("stty " .. old_settings)
    end

    io.write("\27[2J\27[H")
    io.flush()
end

local function main()
    render()
    wait_for_key()
end

main()
