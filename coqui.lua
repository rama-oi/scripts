-- User Data :: BEGIN
local list = {
    [0] = {
        { title = "Browsers" },
        {
            label = "Brave",
            cmd = "brave-origin"
        },
        {
            label = "Firefox",
            cmd = "firefox"
        },
        {
            label = "LibreWolf",
            cmd = "librewolf"
        },
        { title = "Utilities" },
        {
            label = "Disks",
            cmd = "gnome-disks"
        },
        {
            label = "86Box",
            cmd = "86Box"
        },
        {
            label = "Mousepad",
            cmd = "mousepad"
        },
        {
            label = "Gparted",
            cmd = "gparted"
        },
        {
            label = "Jaiba Slim",
            cmd = "foot --app-id=floating-terminal -e jaiba --slim"
        },
        {
            label = "Favnyr",
            cmd = "favnyr"
        },
        {
            label = "Luciole",
            cmd = "luciole"
        },
        {
            label = "Midnight Commander",
            cmd = "foot -e mc"
        },
        {
            label = "Impala",
            cmd = "foot -e impala"
        },
        {
            label = "Bluetui",
            cmd = "foot -e bluetui"
        },
        {
            label = "Wiremix",
            cmd = "foot -e wiremix"
        },
        {
            label = "Btop",
            cmd = "foot -e btop"
        },
        {
            label = "Caiman",
            cmd = "foot -e caiman"
        },
        {
            label = "Fastfetch",
            cmd = "foot -e fastfetch-launch"
        },
        {
            label = "Calcurse",
            cmd = "foot -e calcurse"
        },
        { title = "Development" },
        {
            label = "Alacritty",
            cmd = "alacritty"
        },
        {
            label = "Zed",
            cmd = "zeditor"
        },
        {
            label = "VSCodium",
            cmd = "codium"
        },
        {
            label = "Android Studio",
            cmd = "android-studio"
        },
        {
            label = "Universal Android Debloater",
            cmd = "uad-ng"
        },
        {
            label = "Github",
            cmd = "github-desktop"
        },
        {
            label = "ResTerm",
            cmd = "foot -e resterm"
        },
        {
            label = "Oxker",
            cmd = "foot -e oxker"
        },
        { title = "Multimedia" },
        {
            label = "Cmus",
            cmd = "foot -e cmus"
        },
        {
            label = "VLC",
            cmd = "vlc"
        },
        {
            label = "Video Downloader",
            cmd = "video-downloader"
        },
        {
            label = "Inkscape",
            cmd = "inkscape"
        },
        {
            label = "Blender",
            cmd = "blender"
        },
        {
            label = "Gimp",
            cmd = "gimp"
        },
        {
            label = "Kdenlive",
            cmd = "kdenlive"
        },
        {
            label = "Darktable",
            cmd = "darktable"
        },
        { title = "Games" },
        {
            label = "SuperTuxKart",
            cmd = "supertuxkart"
        },
        {
            label = "Unreal Tournament 1999",
            cmd = "ut1999"
        },
        {
            label = "OpenTTD",
            cmd = "openttd"
        },
        { title = "Extras" },
        {
            label = "Weathr",
            cmd = "foot -e weathr"
        },
        {
            label = "Asciiquarium",
            cmd = "foot -e asciiquarium"
        },
        {
            label = "Matrix",
            cmd = "foot -e matrix"
        },
        {
            label = "Polygon",
            cmd = "foot -e polygon"
        },
        { title = "System" },
        {
            label = "Sway Exit",
            cmd = "swaymsg exit",
            system = true
        },
        {
            label = "Reboot",
            cmd = "systemctl reboot",
            system = true
        },
        {
            label = "Shutdown",
            cmd = "systemctl poweroff",
            system = true
        },
    },
    [1] = {

        {
            label = "DOS :: Arkanoid",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_dos_arkanoid.conf"
        },
        {
            label = "DOS :: Billy",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_dos_billy.conf"
        },
        {
            label = "DOS :: Budo",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_dos_budo.conf"
        },
        {
            label = "DOS :: Commander Keen 1",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_dos_cmkeen1.conf"
        },
        {
            label = "DOS :: Commander Keen 4",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_dos_cmkeen4.conf"
        },
        {
            label = "DOS :: Commander Keen 6",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_dos_cmkeen6.conf"
        },
        {
            label = "DOS :: Doom II",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_dos_doom2.conf"
        },
        {
            label = "DOS :: Dune 2",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_dos_dune2.conf"
        },
        {
            label = "DOS :: Mario and Luigi",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_dos_mario.conf"
        },
        {
            label = "DOS :: Nibbles",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_dos_nibbles.conf"
        },
        {
            label = "DOS :: Prince of Persia",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_dos_pop.conf"
        },
        {
            label = "DOS :: Raptor",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_dos_raptor.conf"
        },
        {
            label = "DOS :: Skyroads",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_dos_skyroads.conf"
        },
        {
            label = "DOS :: Turbo Pascal 7",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_dos_tp.conf"
        },
        {
            label = "w21",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w21.conf"
        },
        {
            label = "w21 :: Taipei",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w21_taipei.conf"
        },
        {
            label = "w21 :: Reversi",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w21_reversi.conf"
        },
        {
            label = "w31",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w31.conf"
        },
        {
            label = "w31 :: Alien Force",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w31_aforce.conf"
        },
        {
            label = "w31 :: Attaxx",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w31_attaxx.conf"
        },
        {
            label = "w31 :: Blitzer",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w31_blitzer.conf"
        },
        {
            label = "w31 :: Boxworld",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w31_boxworld.conf"
        },
        {
            label = "w31 :: Castle 1",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w31_castle1.conf"
        },
        {
            label = "w31 :: Castle 2",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w31_castle2.conf"
        },
        {
            label = "w31 :: Goldhunt",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w31_goldhunt.conf"
        },
        {
            label = "w31 :: Jewel",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w31_jewel.conf"
        },
        {
            label = "w31 :: Minesweaper",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w31_minesweaper.conf"
        },
        {
            label = "w31 :: Missile",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w31_missile.conf"
        },
        {
            label = "w31 :: Monopoly",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w31_monopoly.conf"
        },
        {
            label = "w31 :: Python",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w31_python.conf"
        },
        {
            label = "w31 :: Solitaire",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w31_solitaire.conf"
        },
        {
            label = "w31 :: Visual Basic 1",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w31_vb.conf"
        },
        {
            label = "w95",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w95.conf"
        },
        {
            label = "w95 :: Command and Conquer 2",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w95_cnc2.conf"
        },
        {
            label = "w95 :: Commandos",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w95_commandos.conf"
        },
        {
            label = "w95 :: Dune 2000",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w95_dune2000.conf"
        },
        {
            label = "w95 :: MS Puzzle Collection",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w95_mspuzzle.conf"
        },
        {
            label = "w95 :: Starcraft",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w95_starcraft.conf"
        },
        {
            label = "w95 :: Worms World Party",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w95_wwp.conf"
        },
        {
            label = "w95 :: xTetris",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w95_xtetris.conf"
        },
        {
            label = "w98",
            cmd = "foot -e dosbox-x -conf ~/emu/config/dosbox_w98.conf"
        },
        {
            label = "wxp",
            cmd = "foot -e lua ~/emu/scripts/vm.lua ~/emu/config/qemu_wxp.conf"
        },
    },
}
-- User Data :: END

local function get_terminal_size()
    local handle = io.popen("stty size 2>/dev/null")
    if not handle then return nil, nil end

    local result = handle:read("*a")
    handle:close()

    if not result then return nil, nil end

    local height, width = result:match("(%d+)%s+(%d+)")

    return tonumber(height), tonumber(width)
end

local height, width = 0, 0
local separator = "─"
local show_about = false
local help = "[↑↓]  [:?]  [:esc]"
local current_index = 1
local scroll_offset = 0
local current_list = 0
local running = true
local query = ""
local expression_parser

local function update_terminal_size()
    local new_height, new_width = get_terminal_size()

    if new_height and new_width then
        height = new_height
        width = new_width
        return true
    end

    return false
end

local function get_list_indices()
    local indices = {}

    for index in pairs(list) do
        table.insert(indices, index)
    end

    table.sort(indices)

    return indices
end

local function calculate(expression)
    local tokens = {}
    local position = 1

    while position <= #expression do
        local char = expression:sub(position, position)

        if char:match("%s") then
            position = position + 1
        elseif char:match("[%d.]") then
            local number = expression:match(
                "^%d+%.?%d*",
                position
            )

            if not number then
                number = expression:match(
                    "^%.%d+",
                    position
                )
            end

            if not number then return nil end

            table.insert(tokens, tonumber(number))
            position = position + #number
        elseif char:match("[%+%-%*/%(%)%^]") then
            table.insert(tokens, char)
            position = position + 1
        else
            return nil
        end
    end

    local index = 1

    local function primary()
        local token = tokens[index]

        if token == "-" then
            index = index + 1
            return -primary()
        elseif token == "+" then
            index = index + 1
            return primary()
        elseif token == "(" then
            index = index + 1

            local value = expression_parser()

            if tokens[index] ~= ")" then
                error("Missing closing parenthesis")
            end

            index = index + 1
            return value
        elseif type(token) == "number" then
            index = index + 1
            return token
        end

        error("Invalid expression")
    end

    local function power()
        local value = primary()

        if tokens[index] == "^" then
            index = index + 1
            value = value ^ power()
        end

        return value
    end

    local function term()
        local value = power()

        while tokens[index] == "*" or tokens[index] == "/" do
            local operator = tokens[index]
            index = index + 1

            local right = power()

            if operator == "*" then
                value = value * right
            else
                if right == 0 then error("Division by zero") end
                value = value / right
            end
        end

        return value
    end

    expression_parser = function()
        local value = term()

        while tokens[index] == "+" or tokens[index] == "-" do
            local operator = tokens[index]
            index = index + 1

            local right = term()

            if operator == "+" then
                value = value + right
            else
                value = value - right
            end
        end

        return value
    end

    local ok, result = pcall(expression_parser)

    if not ok or index <= #tokens then
        return nil
    end

    if result ~= result or result == math.huge or result == -math.huge then
        return nil
    end

    return result
end

local function get_filtered_entries()
    local entries = list[current_list] or {}
    local filtered = {}
    local rows = {}

    local section = nil
    local last_section = nil

    local calculation = calculate(query)

    if calculation ~= nil then
        table.insert(rows, {
            label = "= " .. tostring(calculation),
            calculation = true
        })
    end

    for _, item in ipairs(entries) do
        if item.title then
            section = item.title
        elseif item.label and item.cmd then
            local matches = query == ""
                or item.label:lower():find(query:lower(), 1, true)

            if matches then
                table.insert(filtered, item)

                if section and section ~= last_section then
                    table.insert(rows, {
                        title = section
                    })

                    last_section = section
                end

                table.insert(rows, {
                    item = item,
                    entry_index = #filtered
                })
            end
        end
    end

    return filtered, rows
end

local function read_key()
    local key = io.read(1)

    if not key then
        return nil
    end

    if key == "\27" then
        local next_key = io.read(1)

        if next_key == "[" then
            local direction = io.read(1)

            if direction == "A" then return "UP" end
            if direction == "B" then return "DOWN" end
            if direction == "C" then return "RIGHT" end
            if direction == "D" then return "LEFT" end
        end

        return "ESC"
    end

    return key
end

local function clear()
    io.write("\27[2J\27[H")
end

local function clear_line(row)
    io.write("\27[" .. row .. ";1H\27[2K")
end


local function handle_input()
    local key = read_key()
    if not key then return end

    if show_about then
        if key ~= "?" then
            show_about = false
        end

        return
    end

    local _, rows = get_filtered_entries()
    local count = #rows

    if key == "ESC" then
        running = false
    elseif key == "?" then
        show_about = true
    elseif key == "UP" then
        current_index = current_index - 1
    elseif key == "DOWN" then
        current_index = current_index + 1
    elseif key == "LEFT" or key == "RIGHT" then
        local indices = get_list_indices()
        local position = 1

        for i, index in ipairs(indices) do
            if index == current_list then
                position = i
                break
            end
        end

        if key == "LEFT" then
            position = (position - 2) % #indices + 1
        else
            position = position % #indices + 1
        end

        current_list = indices[position]
        current_index = 1
        scroll_offset = 0
        query = ""
    elseif key == "\r" or key == "\n" then
        local row = rows[current_index]

        if row and row.item and row.item.cmd then
            os.execute("stty sane")
            clear()

            local quoted = "'" .. row.item.cmd:gsub("'", "'\\''") .. "'"

            os.execute("swaymsg exec -- " .. quoted .. " >/dev/null 2>&1")

            os.exit(0)
        end
    elseif #key == 1 then
        if key == "\127" or key == "\8" then
            query = query:sub(1, -2)
            current_index = 1
            scroll_offset = 0
        elseif key:match("%g") or key == " " then
            query = query .. key
            current_index = 1
            scroll_offset = 0
        end
    end

    local _, updated_rows = get_filtered_entries()
    count = #updated_rows

    if count > 0 then
        current_index = (current_index - 1) % count + 1
    else
        current_index = 1
    end
end

local function render_filter()
    local label = "Filter: "
    local padding = math.max(0, width - #label - #query - 6)

    clear_line(1)
    clear_line(2)
    io.write(" ┌" .. string.rep(separator, width - 4) .. "┐ ")

    clear_line(3)
    io.write(
        " │ " ..
        "\27[1;35m" .. label .. "\27[0m" .. query ..
        string.rep(" ", padding) ..
        " │ "
    )

    clear_line(4)
    io.write(" └" .. string.rep(separator, width - 4) .. "┘ ")
end

local function render_footer()
    clear_line(height - 2)
    io.write("  " .. string.rep("-", width - 4))

    io.write()

    clear_line(height - 1)
    io.write("  " .. "\27[1;35m" .. help .. "\27[0m")

    clear_line(height)
end

local function render_list()
    local filtered, rows = get_filtered_entries()

    local visible_rows = math.max(1, height - 7)
    local selected_row = current_index

    if selected_row then
        if selected_row > scroll_offset + visible_rows then
            scroll_offset = selected_row - visible_rows
        elseif selected_row <= scroll_offset then
            scroll_offset = selected_row - 1
        end
    else
        scroll_offset = 0
    end

    local first = scroll_offset + 1
    local last = math.min(first + visible_rows - 1, #rows)

    local screen_row = 5

    for index = first, last do
        local row = rows[index]

        clear_line(screen_row)

        local content
        local selected = index == current_index

        if row.calculation then
            content = "\27[32m" .. row.label .. "\27[0m"
        elseif row.title then
            content = string.rep("-", 6) .. " " .. row.title
        else
            content = row.item.label
        end

        local padding = math.max(0, width - #content - 3)

        if selected and not row.calculation then
            io.write(
                " " .. "\27[30;1;45m" ..
                " " .. content ..
                string.rep(" ", padding) ..
                "\27[0m"
            )
        elseif row.item and row.item.system then
            io.write(
                "  " .. "\27[1m" ..
                content ..
                "\27[0m" ..
                string.rep(" ", padding)
            )
        else
            io.write("  " .. content .. string.rep(" ", padding))
        end

        screen_row = screen_row + 1
    end

    while screen_row < height - 1 do
        clear_line(screen_row)
        screen_row = screen_row + 1
    end
end

local function set_filter()
    local cursor_col = math.min(4 + #("Filter: ") + #query, width - 2)

    io.write("\27[3;" .. cursor_col .. "H")
    io.write("\27[?25h")
end

local function render_about()
    local name_line = "COQUI"
    local author_line = "by Rama @ 2027"
    local instructions_line = "[press any key to continue]"

    clear_line(height / 2 - 2)
    io.write(string.rep(" ", (width / 2) - (#name_line / 2)) .. "\27[1;35m" .. name_line .. "\27[0m")

    clear_line(height / 2 - 1)
    io.write(string.rep(" ", (width / 2) - (#author_line / 2)) .. "\27[1;35m" .. author_line .. "\27[0m")

    clear_line(height / 2 + 1)
    io.write(string.rep(" ", (width / 2) - (#instructions_line / 2)) .. instructions_line)
end

local function render()
    update_terminal_size()

    if not height or not width or height < 8 or width < 20 then
        return
    end

    clear()

    if show_about then
        render_about()

        render_footer()
    else
        render_filter()

        render_list()

        render_footer()

        set_filter()
    end

    io.flush()
end

local function main()
    os.execute("stty -echo -icanon min 0 time 1")

    update_terminal_size()
    clear()

    while running do
        local old_height = height
        local old_width = width

        update_terminal_size()

        if height ~= old_height or width ~= old_width then
            clear()
        end

        render()
        handle_input()
    end

    os.execute("stty sane")
    clear()
end

main()
