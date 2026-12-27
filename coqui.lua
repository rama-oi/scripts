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
            cmd = "swaymsg exit"
        },
        {
            label = "Reboot",
            cmd = "systemctl reboot"
        },
        {
            label = "Shutdown",
            cmd = "systemctl poweroff"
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
    local handle = io.popen("stty size")
    local result = handle:read("*a")
    handle:close()

    local height, width = result:match("(%d+)%s+(%d+)")

    return tonumber(height), tonumber(width)
end

local height, width = get_terminal_size()
local separator = "─"
local help = "[↑↓]  [←→]  [:esc]"
local current_index = 1
local scroll_offset = 0
local current_list = 0
local running = true
local query = ""

local function get_list_indices()
    local indices = {}

    for index in pairs(list) do
        table.insert(indices, index)
    end

    table.sort(indices)

    return indices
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

    local byte = key:byte()

    if byte >= 0 and byte <= 9 then
        return "CTRL_" .. tostring(byte)
    end

    return key
end

local function handle_input()
    local key = read_key()
    if not key then return end

    if key == "ESC" then
        running = false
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
    elseif #key == 1 then
        if key == "\127" then
            query = query:sub(1, -2)
        elseif key:match("%g") or key == " " then
            query = query .. key
        end
    end

    local entries = list[current_list] or {}
    local count = #entries
    local visible_rows = math.max(1, height - 7)

    if count > 0 then
        current_index = (current_index - 1) % count + 1

        if current_index > scroll_offset + visible_rows then
            scroll_offset = current_index - visible_rows
        elseif current_index <= scroll_offset then
            scroll_offset = current_index - 1
        end
    else
        current_index = 1
        scroll_offset = 0
    end
end

local function clear()
    io.write("\27[2J\27[H")
end

local function clear_line(row)
    io.write("\27[" .. row .. ";1H\27[2K")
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
        "\27[35m" .. label .. "\27[0m" .. query ..
        string.rep(" ", padding) ..
        " │ "
    )

    clear_line(4)
    io.write(" └" .. string.rep(separator, width - 4) .. "┘ ")
end

local function render_footer()
    clear_line(height - 1)
    io.write("  " .. string.rep(separator, width - 4))

    io.write()

    clear_line(height)
    io.write("  " .. "\27[34m" .. help .. "\27[0m")
end

local function render()
    render_filter()

    local row = 5
    local entries = list[current_list] or {}

    local visible_rows = height - 7
    local first = scroll_offset + 1
    local last = math.min(first + visible_rows - 1, #entries)

    for index = first, last do
        local item = entries[index]

        clear_line(row)

        local selected = index == current_index
        local content

        if item.title then
            content = string.rep("-", 6) .. " " .. item.title
        else
            content = item.label
        end

        local padding = math.max(0, width - #content - 3)
        content = content .. string.rep(" ", padding)

        if selected then
            io.write(" " .. "\27[30;1;45m" .. " " .. content .. "\27[0m")
        else
            io.write("  " .. content)
        end

        row = row + 1
    end

    while row < height - 1 do
        clear_line(row)
        row = row + 1
    end

    render_footer()

    local cursor_col = math.min(4 + #("Filter: ") + #query, width - 2)

    io.write("\27[3;" .. cursor_col .. "H")
    io.write("\27[?25h")

    io.flush()
end

local function main()
    clear()

    os.execute("stty -echo -icanon min 0 time 1")

    while running do
        render()
        handle_input()
    end

    os.execute("stty sane")
    clear()
end

main()
