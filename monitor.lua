#!/usr/bin/env lua

local interval = 1
local previous_cpu = {}
local cpu_count = 1

local selected = 1
local scroll = 1
local processes = {}

local help = "[↑↓] Navigate  [:q] Quit  [:esc] Exit"

local C = {
    reset = "\27[0m",
    bold = "\27[1m",
    accent = "\27[1;35m",
    selected = "\27[30;1;45m",
    green = "\27[32m",
    yellow = "\27[33m",
    red = "\27[31m",
    gray = "\27[90m"
}

local old_stty

-- Terminal configuration

local function terminal_setup()
    local f = io.popen("stty -g 2>/dev/null")

    if f then
        old_stty = f:read("*l")
        f:close()
    end

    os.execute("stty -echo -icanon min 0 time 1 2>/dev/null")
end

local function terminal_restore()
    if old_stty then
        os.execute("stty " .. old_stty .. " 2>/dev/null")
    else
        os.execute("stty sane 2>/dev/null")
    end

    io.write("\27[0m\27[?25h")
    io.flush()
end

local function terminal_size()
    local f = io.popen("stty size 2>/dev/null")

    if not f then return 24, 100 end

    local result = f:read("*l")
    f:close()

    local rows, cols = (result or ""):match("(%d+)%s+(%d+)")

    return tonumber(rows) or 24, tonumber(cols) or 100
end

-- File reader

local function read_file(path)
    local f = io.open(path, "r")

    if not f then return nil end

    local data = f:read("*a")
    f:close()

    return data
end

-- CPU count

local function get_cpu_count()
    local stat = read_file("/proc/stat") or ""
    local count = 0

    for line in stat:gmatch("[^\n]+") do
        if line:match("^cpu%d+") then
            count = count + 1
        end
    end

    return math.max(count, 1)
end

-- Total CPU ticks

local function get_total_cpu()
    local stat = read_file("/proc/stat")

    if not stat then return 0 end

    local line = stat:match("([^\n]+)")
    local total = 0

    for n in line:gmatch("%d+") do
        total = total + tonumber(n)
    end

    return total
end

-- Username lookup

local users = {}

local function load_users()
    local passwd = read_file("/etc/passwd")

    if not passwd then return end

    for line in passwd:gmatch("[^\n]+") do
        local name, _, uid =
            line:match("^([^:]+):([^:]*):(%d+):")

        if name and uid then
            users[uid] = name
        end
    end
end

local function get_username(uid)
    return users[tostring(uid)] or tostring(uid)
end

-- Process collection

local function get_processes()
    local result = {}
    local total_cpu = get_total_cpu()

    for pid in io.popen("ls -1 /proc 2>/dev/null"):lines() do
        if pid:match("^%d+$") then
            local base = "/proc/" .. pid

            local stat = read_file(base .. "/stat")
            local status = read_file(base .. "/status")
            local cmdline = read_file(base .. "/cmdline")

            if stat and status then
                local name = stat:match("%((.*)%)")
                local rest = stat:match("%)%s+(.+)$")

                local fields = {}

                if rest then
                    for value in rest:gmatch("%S+") do
                        fields[#fields + 1] = value
                    end
                end

                local utime = tonumber(fields[12])
                local stime = tonumber(fields[13])
                local threads = tonumber(fields[18])

                if utime and stime then
                    local proc_cpu = utime + stime
                    local old = previous_cpu[pid]
                    local cpu = 0

                    if old then
                        local delta_proc = proc_cpu - old.cpu
                        local delta_total = total_cpu - old.total

                        if delta_total > 0 and delta_proc >= 0 then
                            cpu = (delta_proc / delta_total)
                                * 100 * cpu_count
                        end
                    end

                    previous_cpu[pid] = {
                        cpu = proc_cpu,
                        total = total_cpu
                    }

                    local uid = status:match("Uid:%s+(%d+)")
                    local username = get_username(uid or "?")

                    local rss = tonumber(
                        status:match("VmRSS:%s+(%d+)")
                    ) or 0

                    local command = cmdline
                        and cmdline:gsub("%z", " "):gsub("%s+$", "")
                        or ""

                    if command == "" then
                        command = "[" .. (name or "?") .. "]"
                    end

                    result[#result + 1] = {
                        pid = tonumber(pid),
                        name = name or "?",
                        command = command,
                        threads = threads or 0,
                        user = username,
                        memb = rss / 1024,
                        cpu = cpu
                    }
                end
            end
        end
    end

    return result
end

-- Stable CPU sorting

local function sort_processes()
    table.sort(processes, function(a, b)
        return a.cpu > b.cpu
    end)
end

-- String formatting

local function truncate(str, width)
    str = tostring(str or "")

    if #str > width then
        if width > 1 then
            return str:sub(1, width - 1) .. "~"
        end

        return str:sub(1, width)
    end

    return str
end

local function pad(str, width)
    str = truncate(str, width)

    return str .. string.rep(
        " ",
        math.max(0, width - #str)
    )
end

-- Navigation

local function get_visible_rows()
    local rows = terminal_size()

    return math.max(1, rows - 9)
end

local function update_scroll()
    local visible = get_visible_rows()

    if #processes == 0 then
        selected = 1
        scroll = 1
        return
    end

    selected = math.max(1, math.min(selected, #processes))

    if selected < scroll then
        scroll = selected
    end

    if selected >= scroll + visible then
        scroll = selected - visible + 1
    end

    local max_scroll = math.max(1, #processes - visible + 1)

    scroll = math.max(1, math.min(scroll, max_scroll))
end

local function move_selection(amount)
    if #processes == 0 then return end

    selected = math.max(
        1,
        math.min(#processes, selected + amount)
    )

    update_scroll()
end

-- Input handling

local function read_key()
    local c = io.read(1)

    if not c then return nil end

    if c == "\27" then
        local b = io.read(1)

        if not b then
            return "ESC"
        end

        if b == "[" then
            local k = io.read(1)

            if k == "A" then return "UP" end
            if k == "B" then return "DOWN" end
        end

        return nil
    end

    if c == "q" or c == "Q" then
        return "QUIT"
    end

    return nil
end

-- Rendering

local function render()
    local rows, cols = terminal_size()

    local safe_width = math.max(1, cols - 4)
    local visible = math.max(1, rows - 9)

    update_scroll()

    io.write("\27[H\27[2J")

    local function print_at(row, content)
        io.write(
            "\27[" .. row .. ";1H\27[2K" ..
            "  " .. content
        )
    end

    local function separator(row)
        print_at(
            row,
            C.gray ..
            string.rep("─", safe_width) ..
            C.reset
        )
    end

    -- Header

    print_at(
        1,
        C.bold .. C.accent ..
        "LUATOP" .. C.reset ..
        C.gray .. "  Linux Process Monitor" .. C.reset
    )

    print_at(
        2,
        string.format(
            "Processes: %d | CPU cores: %d | Refresh: %ds | Selected: %d/%d",
            #processes,
            cpu_count,
            interval,
            selected,
            #processes
        )
    )

    separator(3)

    -- Column widths

    local pid_w = 8
    local name_w = 25
    local thread_w = 9
    local user_w = 16
    local memb_w = 11
    local cpu_w = 8

    local fixed = pid_w + name_w + thread_w
        + user_w + memb_w + cpu_w + 6

    local command_w = math.max(1, safe_width - fixed)

    -- Fixed table headings

    local headings = string.format(
        "%s %s %s %s %s %s %s",
        pad("PID", pid_w),
        pad("NAME", name_w),
        pad("THREADS", thread_w),
        pad("USER", user_w),
        pad("MEMB", memb_w),
        pad("CPU%", cpu_w),
        pad("COMMAND", command_w)
    )

    print_at(4, C.accent .. headings .. C.reset)

    separator(5)

    -- Fixed process viewport

    for line = 0, visible - 1 do
        local screen_row = 6 + line
        local index = scroll + line
        local p = processes[index]

        if p then
            local cpu_color = C.green

            if p.cpu >= 50 then
                cpu_color = C.red
            elseif p.cpu >= 20 then
                cpu_color = C.yellow
            end

            local prefix =
                pad(p.pid, pid_w) .. " " ..
                pad(p.name, name_w) .. " " ..
                pad(p.threads, thread_w) .. " " ..
                pad(p.user, user_w) .. " " ..
                pad(string.format("%.1f MB", p.memb), memb_w) .. " "

            local cpu_text = pad(
                string.format("%.2f", p.cpu),
                cpu_w
            )

            local command_text = " " .. pad(p.command, command_w)

            local row =
                prefix ..
                cpu_color .. cpu_text .. C.reset ..
                command_text

            -- Highlight the entire row, including COMMAND.
            -- Reset CPU color before applying the selection style.

            if index == selected then
                print_at(
                    screen_row,
                    C.selected ..
                    pad(
                        prefix ..
                        cpu_text ..
                        command_text,
                        safe_width
                    ) ..
                    C.reset
                )
            else
                print_at(screen_row, row)
            end
        else
            print_at(screen_row, "")
        end
    end

    -- Footer

    separator(rows - 2)

    print_at(
        rows - 1,
        C.accent .. help .. C.reset
    )

    io.flush()
end

-- Main program

local function main()
    terminal_setup()
    io.write("\27[?25l")

    load_users()
    cpu_count = get_cpu_count()

    processes = get_processes()
    sort_processes()

    selected = 1
    scroll = 1

    local last_refresh = os.time()

    render()

    while true do
        local key = read_key()

        if key == "ESC" or key == "QUIT" then
            break

        elseif key == "UP" then
            move_selection(-1)

        elseif key == "DOWN" then
            move_selection(1)
        end

        local now = os.time()

        if os.difftime(now, last_refresh) >= interval then
            local updated = get_processes()

            -- Update CPU values without continuously moving rows.
            local old_positions = {}

            for i, p in ipairs(processes) do
                old_positions[p.pid] = i
            end

            local updated_by_pid = {}

            for _, p in ipairs(updated) do
                updated_by_pid[p.pid] = p
            end

            local stable = {}

            for _, old in ipairs(processes) do
                local current = updated_by_pid[old.pid]

                if current then
                    stable[#stable + 1] = current
                    updated_by_pid[old.pid] = nil
                end
            end

            for _, p in ipairs(updated) do
                if updated_by_pid[p.pid] then
                    stable[#stable + 1] = p
                    updated_by_pid[p.pid] = nil
                end
            end

            processes = stable

            -- Preserve selection by PID.
            local selected_pid =
                processes[selected] and processes[selected].pid

            if selected_pid then
                for i, p in ipairs(processes) do
                    if p.pid == selected_pid then
                        selected = i
                        break
                    end
                end
            end

            update_scroll()
            last_refresh = now

            render()
        elseif key then
            render()
        end
    end
end

-- Safe execution and terminal restoration

local ok, err = xpcall(main, debug.traceback)

terminal_restore()

io.write("\27[2J\27[H")

if not ok then
    io.stderr:write(
        "\nLUATOP ERROR:\n" ..
        tostring(err) .. "\n"
    )
end