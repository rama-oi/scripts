#!/usr/bin/env lua

---------------------------------------------------------------------
-- iwd network manager
---------------------------------------------------------------------

local script = debug.getinfo(1, "S").source:sub(2)
local script_dir = script:match("(.*/)") or "./"

local lotus = dofile(script_dir .. "lotus.lua")

---------------------------------------------------------------------
-- Configuration
---------------------------------------------------------------------

local DEVICE = os.getenv("WIFI_DEVICE") or "wlan0"

local height = 0
local width = 0

local running = true
local current_index = 1
local scroll_offset = 0

local networks = {}
local connected_network = nil

local message = ""
local message_time = 0

local separator = "─"

local help =
    "[↑↓] Navigate  [enter] Connect  [s] Save  " ..
    "[d] Delete  [x] Scan  [a] Autoconnect  [esc] Exit"

---------------------------------------------------------------------
-- Utilities
---------------------------------------------------------------------

local function shell_quote(value)
    return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

local function trim(value)
    return value:match("^%s*(.-)%s*$")
end

local function color(value)
    return "\27[" .. value .. "m"
end

local function accent(value)
    return color("1;" .. lotus.accent) ..
        value ..
        color("0")
end

local function clear()
    io.write("\27[2J\27[H")
end

local function clear_line(row)
    io.write("\27[" .. row .. ";1H\27[2K")
end

local function get_terminal_size()
    local handle = io.popen("stty size 2>/dev/null")

    if not handle then
        return nil, nil
    end

    local result = handle:read("*a")
    handle:close()

    if not result then
        return nil, nil
    end

    local h, w = result:match("(%d+)%s+(%d+)")

    return tonumber(h), tonumber(w)
end

local function update_terminal_size()
    local h, w = get_terminal_size()

    if h and w then
        height = h
        width = w
        return true
    end

    return false
end

local function set_message(value)
    message = value
    message_time = os.time()
end

---------------------------------------------------------------------
-- Shell
---------------------------------------------------------------------

local function shell_capture(command)
    local handle = io.popen(command .. " 2>/dev/null")

    if not handle then
        return ""
    end

    local result = handle:read("*a") or ""

    handle:close()

    return result
end

local function execute(command)
    return os.execute(command .. " >/dev/null 2>&1")
end

local function iwctl(arguments)
    return "iwctl " .. arguments
end

---------------------------------------------------------------------
-- Terminal
---------------------------------------------------------------------

local function restore_terminal()
    os.execute("stty sane")
end

local function prepare_terminal()
    os.execute("stty -echo -icanon min 0 time 1")
end

---------------------------------------------------------------------
-- iwd :: Device
---------------------------------------------------------------------

local function get_device()
    local output = shell_capture(
        iwctl("device list")
    )

    for line in output:gmatch("[^\r\n]+") do
        local name = line:match(
            "^%s*(%S+)%s+[%x:]+%s+%S+%s+%S+%s+%S+"
        )

        if name and name ~= "Name" then
            return name
        end
    end

    return DEVICE
end

---------------------------------------------------------------------
-- iwd :: Connection status
---------------------------------------------------------------------

local function get_connected_network()
    local output = shell_capture(
        iwctl(
            "station " ..
            shell_quote(DEVICE) ..
            " show"
        )
    )

    for line in output:gmatch("[^\r\n]+") do
        local key, value = line:match(
            "^%s*([^:]+):%s*(.-)%s*$"
        )

        if key and value then
            key = trim(key):lower()

            if key == "connected network" then
                if value ~= "" and value ~= "n/a" then
                    return value
                end
            end
        end
    end

    return nil
end

---------------------------------------------------------------------
-- iwd :: Saved networks
---------------------------------------------------------------------

local function get_saved_networks()
    local output = shell_capture(
        iwctl("known-networks list")
    )

    local saved = {}

    local security_types = {
        "8021x",
        "psk",
        "open",
        "none"
    }

    for line in output:gmatch("[^\r\n]+") do
        local name, security

        for _, security_type in ipairs(security_types) do
            local pattern =
                "^(.-)%s+" .. security_type .. "%s+"

            local parsed_name = line:match(pattern)

            if parsed_name then
                name = trim(parsed_name)
                security = security_type
                break
            end
        end

        if name and name ~= "" then
            table.insert(saved, {
                name = name,
                security = security,
                saved = true,
                hidden = "No",
                autoconnect = "Unknown",
                signal = "--"
            })
        end
    end

    return saved
end

---------------------------------------------------------------------
-- iwd :: Network properties
---------------------------------------------------------------------

local function get_network_properties(name)
    local output = shell_capture(
        iwctl(
            "known-networks " ..
            shell_quote(name) ..
            " show"
        )
    )

    local properties = {
        autoconnect = "Unknown",
        hidden = "No"
    }

    for line in output:gmatch("[^\r\n]+") do
        local key, value = line:match(
            "^%s*([%w_]+)%s*:%s*(.-)%s*$"
        )

        if not key then
            key, value = line:match(
                "^%s*([%w_]+)%s+(.+)%s*$"
            )
        end

        if key and value then
            key = key:lower()
            value = trim(value):lower()

            if key == "autoconnect" then
                if value == "yes" or value == "true" then
                    properties.autoconnect = "Yes"
                elseif value == "no" or value == "false" then
                    properties.autoconnect = "No"
                end
            elseif key == "hidden" then
                properties.hidden =
                    (value == "yes" or value == "true")
                    and "Yes" or "No"
            end
        end
    end

    return properties
end

---------------------------------------------------------------------
-- iwd :: Available networks
---------------------------------------------------------------------

local function get_available_networks()
    local output = shell_capture(
        iwctl(
            "station " ..
            shell_quote(DEVICE) ..
            " get-networks"
        )
    )

    local available = {}

    local security_types = {
        "8021x",
        "psk",
        "open",
        "none"
    }

    for line in output:gmatch("[^\r\n]+") do
        local name, security, signal

        for _, security_type in ipairs(security_types) do
            local pattern =
                "^(.-)%s+" ..
                security_type ..
                "%s+(%S+)%s*$"

            local parsed_name, parsed_signal =
                line:match(pattern)

            if parsed_name then
                name = trim(parsed_name)
                security = security_type
                signal = parsed_signal
                break
            end
        end

        if name and name ~= "" then
            name = trim(name:gsub("^>%s*", ""))

            table.insert(available, {
                name = name,
                security = security,
                saved = false,
                hidden = "No",
                autoconnect = "No",
                signal = signal
            })
        end
    end

    return available
end

---------------------------------------------------------------------
-- iwd :: Scan
---------------------------------------------------------------------

local function scan_networks()
    execute(
        iwctl(
            "station " ..
            shell_quote(DEVICE) ..
            " scan"
        )
    )

    return get_available_networks()
end

---------------------------------------------------------------------
-- Network list :: Refresh
---------------------------------------------------------------------

local function refresh_networks()
    local saved = get_saved_networks()
    local available = scan_networks()

    local merged = {}
    local saved_lookup = {}

    connected_network = get_connected_network()

    -- Saved connections first.

    for _, network in ipairs(saved) do
        local properties = get_network_properties(
            network.name
        )

        network.autoconnect = properties.autoconnect
        network.hidden = properties.hidden

        if network.name == connected_network then
            network.connected = true
        end

        saved_lookup[network.name] = network

        table.insert(merged, network)
    end

    -- Discovered networks afterward.

    for _, network in ipairs(available) do
        local existing = saved_lookup[network.name]

        if existing then
            existing.signal = network.signal
            existing.security = network.security
        else
            if network.name == connected_network then
                network.connected = true
            end

            table.insert(merged, network)
        end
    end

    networks = merged

    if current_index > #networks then
        current_index = math.max(1, #networks)
    end
end

---------------------------------------------------------------------
-- Interactive commands
---------------------------------------------------------------------

local function run_interactive(command)
    restore_terminal()
    clear()

    os.execute(command)

    io.write("\nPress any key to continue...")
    io.read(1)

    prepare_terminal()

    refresh_networks()
end

---------------------------------------------------------------------
-- Network actions :: Connect
---------------------------------------------------------------------

local function connect_network(network)
    if not network then
        return
    end

    if network.connected then
        execute(
            iwctl(
                "station " ..
                shell_quote(DEVICE) ..
                " disconnect"
            )
        )

        set_message("Disconnected from " .. network.name)

        refresh_networks()
        return
    end

    run_interactive(
        iwctl(
            "station " ..
            shell_quote(DEVICE) ..
            " connect " ..
            shell_quote(network.name)
        )
    )

    connected_network = get_connected_network()

    if connected_network == network.name then
        set_message("Connected to " .. network.name)
    else
        set_message("Connection unsuccessful")
    end
end

---------------------------------------------------------------------
-- Network actions :: Save
---------------------------------------------------------------------

local function save_network(network)
    if not network then
        return
    end

    if network.saved then
        set_message("Network is already saved")
        return
    end

    -- iwd saves the network profile after a
    -- successful connection.

    connect_network(network)

    refresh_networks()

    for _, item in ipairs(networks) do
        if item.name == network.name and item.saved then
            set_message("Saved " .. network.name)
            return
        end
    end

    set_message("Network was not saved")
end

---------------------------------------------------------------------
-- Network actions :: Delete
---------------------------------------------------------------------

local function delete_network(network)
    if not network then
        return
    end

    if not network.saved then
        set_message("Network is not saved")
        return
    end

    execute(
        iwctl(
            "known-networks " ..
            shell_quote(network.name) ..
            " forget"
        )
    )

    set_message("Forgot " .. network.name)

    refresh_networks()
end

---------------------------------------------------------------------
-- Network actions :: Autoconnect
---------------------------------------------------------------------

local function toggle_autoconnect(network)
    if not network then
        return
    end

    if not network.saved then
        set_message("Save the network first")
        return
    end

    local enabled = network.autoconnect == "Yes"
    local value = enabled and "no" or "yes"

    execute(
        iwctl(
            "known-networks " ..
            shell_quote(network.name) ..
            " set-property AutoConnect " ..
            value
        )
    )

    refresh_networks()

    set_message(
        "Autoconnect " ..
        (enabled and "disabled" or "enabled")
    )
end

---------------------------------------------------------------------
-- Keyboard :: Read
---------------------------------------------------------------------

local function read_key()
    local key = io.read(1)

    if not key then
        return nil
    end

    if key == "\27" then
        local next_key = io.read(1)

        -- Standalone Escape exits immediately.
        if not next_key then
            return "ESC"
        end

        if next_key == "[" then
            local direction = io.read(1)

            if direction == "A" then
                return "UP"
            elseif direction == "B" then
                return "DOWN"
            elseif direction == "C" then
                return "RIGHT"
            elseif direction == "D" then
                return "LEFT"
            end
        end

        return "ESC"
    end

    return key
end

---------------------------------------------------------------------
-- Keyboard :: Handle input
---------------------------------------------------------------------

local function handle_input()
    local key = read_key()

    if not key then
        return
    end

    local selected = networks[current_index]

    if key == "ESC" then
        running = false
    elseif key == "UP" then
        current_index = current_index - 1
    elseif key == "DOWN" then
        current_index = current_index + 1
    elseif key == "\r" or key == "\n" then
        connect_network(selected)
    elseif key == "s" or key == "S" then
        save_network(selected)
    elseif key == "d" or key == "D" then
        delete_network(selected)
    elseif key == "x" or key == "X" then
        refresh_networks()
        set_message("Networks refreshed")
    elseif key == "a" or key == "A" then
        toggle_autoconnect(selected)
    end

    local count = #networks

    if count > 0 then
        current_index =
            (current_index - 1) % count + 1
    else
        current_index = 1
    end
end

---------------------------------------------------------------------
-- Rendering :: Header
---------------------------------------------------------------------

local function render_header()
    clear_line(1)

    io.write(
        " " ..
        accent("Network Manager") ..
        color("0")
    )

    clear_line(2)

    io.write(
        " " ..
        string.rep(separator, math.max(1, width - 4))
    )

    clear_line(3)

    io.write(
        " " ..
        color("1;" .. lotus.accent) ..
        string.format(
            "%-24s %-10s %-8s %-14s %s",
            "NAME",
            "SECURITY",
            "HIDDEN",
            "AUTOCONNECT",
            "SIGNAL"
        ) ..
        color("0")
    )

    clear_line(4)

    io.write(
        " " ..
        string.rep("-", math.max(1, width - 4))
    )
end

---------------------------------------------------------------------
-- Rendering :: Network row
---------------------------------------------------------------------

local function render_network(network, index, row)
    clear_line(row)

    local marker = "( )"

    if network.connected then
        marker = "(*)"
    end

    local name = network.name

    if #name > 24 then
        name = name:sub(1, 21) .. "..."
    end

    local content = string.format(
        "%-24s %-10s %-8s %-14s %s",
        name,
        network.security,
        network.hidden,
        network.autoconnect,
        network.signal
    )

    local prefix = marker .. " "

    if index == current_index then
        io.write(
            " " ..
            color(
                "1;" ..
                lotus.accent_text ..
                ";" ..
                lotus.accent_bk
            ) ..
            prefix ..
            content ..
            color("0")
        )
    elseif network.connected then
        io.write(
            " " ..
            color("1;" .. lotus.accent) ..
            prefix ..
            content ..
            color("0")
        )
    else
        io.write(
            " " ..
            prefix ..
            content
        )
    end
end

---------------------------------------------------------------------
-- Rendering :: Network list
---------------------------------------------------------------------

local function render_list()
    local rows = {}

    for index, network in ipairs(networks) do
        if network.saved then
            table.insert(rows, {
                network = network,
                index = index
            })
        end
    end

    local saved_count = #rows

    if saved_count > 0 and saved_count < #networks then
        table.insert(rows, {
            divider = true
        })
    end

    for index, network in ipairs(networks) do
        if not network.saved then
            table.insert(rows, {
                network = network,
                index = index
            })
        end
    end

    local available_rows = math.max(1, height - 8)

    if current_index > scroll_offset + available_rows then
        scroll_offset = current_index - available_rows
    elseif current_index <= scroll_offset then
        scroll_offset = current_index - 1
    end

    local first = scroll_offset + 1
    local last = math.min(
        #rows,
        first + available_rows - 1
    )

    local row = 5

    for index = first, last do
        local item = rows[index]

        if item.divider then
            clear_line(row)

            io.write(
                " " ..
                string.rep("-", math.max(1, width - 4))
            )
        else
            render_network(
                item.network,
                item.index,
                row
            )
        end

        row = row + 1
    end

    while row < height - 2 do
        clear_line(row)
        row = row + 1
    end
end

---------------------------------------------------------------------
-- Rendering :: Footer
---------------------------------------------------------------------

local function render_footer()
    clear_line(height - 2)

    io.write(
        " " ..
        string.rep("-", math.max(1, width - 4))
    )

    clear_line(height - 1)

    io.write(
        " " ..
        color("1;" .. lotus.accent) ..
        help ..
        color("0")
    )

    clear_line(height)

    if message ~= "" and os.time() - message_time < 4 then
        io.write(
            "\27[" .. height .. ";1H" ..
            color("1;" .. lotus.accent_2) ..
            message ..
            color("0")
        )
    end
end

---------------------------------------------------------------------
-- Rendering :: Main
---------------------------------------------------------------------

local function render()
    update_terminal_size()

    if height < 10 or width < 60 then
        clear()

        io.write(
            "Terminal too small. Minimum: 60x10.\n"
        )

        return
    end

    clear()

    render_header()
    render_list()
    render_footer()

    io.flush()
end

---------------------------------------------------------------------
-- Main
---------------------------------------------------------------------

local function main()
    DEVICE = get_device()

    prepare_terminal()

    update_terminal_size()

    refresh_networks()

    while running do
        render()
        handle_input()
    end
end

---------------------------------------------------------------------
-- Entry point
---------------------------------------------------------------------

local success, error_message = xpcall(
    main,
    debug.traceback
)

restore_terminal()
clear()

if not success then
    io.stderr:write(
        "TUI error:\n" ..
        tostring(error_message) ..
        "\n"
    )

    os.exit(1)
end

os.exit(0)
