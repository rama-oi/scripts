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

local function detect_os()
    local release = readfile("/etc/os-release")

    if release then
        local name = release:match('PRETTY_NAME="([^"]+)"')
        if name then return name end
    end

    local result = command("uname -s")

    if result == "Unknown" then
        return command("ver")
    end

    return result
end

local function detect_kernel()
    return command("uname -r")
end

local function detect_cpu()
    local cpu = command(
        "grep -m1 'model name' /proc/cpuinfo"
    )

    cpu = cpu:match(":%s*(.+)") or cpu

    if cpu == "Unknown" then
        cpu = command(
            "sysctl -n machdep.cpu.brand_string"
        )
    end

    return cpu
end

local function detect_gpu()
    local gpu = command(
        "lspci 2>/dev/null | grep -iE 'vga|3d|display'"
    )

    if gpu == "Unknown" then
        return "Unknown"
    end

    return gpu:match(":%s*(.+)") or gpu
end

local function detect_memory()
    local mem = readfile("/proc/meminfo")

    if not mem then
        return "Unavailable"
    end

    local total = tonumber(
        mem:match("MemTotal:%s+(%d+)")
    )

    local available = tonumber(
        mem:match("MemAvailable:%s+(%d+)")
    )

    if not total or not available then
        return "Unavailable"
    end

    local used = total - available

    return string.format(
        "%.2f GiB / %.2f GiB",
        used / 1048576,
        total / 1048576
    )
end

local function detect_uptime()
    local uptime = readfile("/proc/uptime")

    if not uptime then
        return command("uptime")
    end

    local seconds = tonumber(
        uptime:match("^(%S+)")
    )

    if not seconds then
        return "Unknown"
    end

    local days = math.floor(seconds / 86400)
    local hours = math.floor(seconds % 86400 / 3600)
    local minutes = math.floor(seconds % 3600 / 60)

    return string.format(
        "%dd %dh %dm",
        days,
        hours,
        minutes
    )
end

local function detect_disk()
    local disk = command("df -h /")

    if disk == "Unknown" then
        return "Unknown"
    end

    local line = disk:match("[^\n]+\n([^\n]+)")

    if not line then
        return "Unknown"
    end

    local total, used, available = line:match(
        "%S+%s+(%S+)%s+(%S+)%s+(%S+)"
    )

    if total then
        return used .. " / " .. total
            .. " (" .. available .. " free)"
    end

    return "Unknown"
end

-- Terminal colors

local reset = "\27[0m"
local cyan = "\27[36m"
local green = "\27[32m"
local bold = "\27[1m"

-- System information list

local info = {
    {"OS", detect_os()},
    {"Kernel", detect_kernel()},
    {"CPU", detect_cpu()},
    {"GPU", detect_gpu()},
    {"Memory", detect_memory()},
    {"Disk", detect_disk()},
    {"Uptime", detect_uptime()}
}

-- Display

for _, item in ipairs(info) do
    io.write(cyan .. reset)

    io.write(
        green
        .. string.format("%-10s", item[1] .. ":")
        .. reset
    )

    io.write(item[2] .. "\n")
end

print()
