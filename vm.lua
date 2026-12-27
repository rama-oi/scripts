#!/usr/bin/env lua

-- ==================================================
-- QEMU VM MANAGER
-- Single-file Lua configuration loader
-- Compatible with Lua 5.1+
-- ==================================================

-- ==================================================
-- CLI ARGUMENTS
-- ==================================================

local config_path
local dry_run = false
local print_args = false

for i = 1, #arg do
    local value = arg[i]

    if value == "--help" or value == "-h" then
        print("Usage: lua vm.lua <config.lua> [options]")
        print("")
        print("Options:")
        print("  --test          Generate command without executing")
        print("  --print-args    Print each argument separately")
        print("  --help          Show this help")
        os.exit(0)

    elseif value == "--test" then
        dry_run = true

    elseif value == "--print-args" then
        print_args = true

    elseif value:sub(1, 1) == "-" then
        io.stderr:write("Unknown option: " .. value .. "\n")
        os.exit(1)

    elseif not config_path then
        config_path = value

    else
        io.stderr:write("Unexpected argument: " .. value .. "\n")
        os.exit(1)
    end
end

if not config_path then
    io.stderr:write("Error: No configuration specified\n")
    os.exit(1)
end

-- ==================================================
-- HELPERS
-- ==================================================

local function fail(message)
    io.stderr:write("Error: " .. tostring(message) .. "\n")
    os.exit(1)
end

local function shell_quote(value)
    return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

local function is_integer(value)
    return type(value) == "number"
        and value >= 1
        and value == math.floor(value)
end

local function array_length(value, name)
    if type(value) ~= "table" then
        error(name .. " must be a table", 0)
    end

    local count = 0
    local maximum = 0

    for key in pairs(value) do
        if not is_integer(key) then
            error(name .. " must be an array", 0)
        end

        count = count + 1

        if key > maximum then
            maximum = key
        end
    end

    if count ~= maximum then
        error(name .. " contains missing array elements", 0)
    end

    return count
end

local function validate_value(value, name)
    local value_type = type(value)

    if value_type ~= "string" and value_type ~= "number" then
        error(name .. " must contain strings or numbers", 0)
    end

    if value_type == "number" and
        (value ~= value or value == math.huge or value == -math.huge) then
        error(name .. " contains an invalid number", 0)
    end

    return tostring(value)
end

-- ==================================================
-- CONFIGURATION PARSER
-- ==================================================

local function parse_option(name, value)

    if type(name) ~= "string" or name == "" then
        error("Invalid option name", 0)
    end

    -- Boolean flags.
    if type(value) == "boolean" then
        return {
            name = name,
            occurrences = value and { {} } or {}
        }
    end

    if type(value) ~= "table" then
        error(name .. " must be a boolean or table", 0)
    end

    local count = array_length(value, name)

    -- Empty table means a flag.
    if count == 0 then
        return {
            name = name,
            occurrences = { {} }
        }
    end

    local occurrences = {}

    -- Nested arrays represent repeated options.
    if type(value[1]) == "table" then

        for i = 1, count do
            local occurrence = value[i]

            local occurrence_name =
                name .. "[" .. i .. "]"

            local value_count =
                array_length(occurrence, occurrence_name)

            local values = {}

            for j = 1, value_count do
                values[#values + 1] = validate_value(
                    occurrence[j],
                    occurrence_name .. "[" .. j .. "]"
                )
            end

            occurrences[#occurrences + 1] = values
        end

    else
        -- Regular array means one occurrence.
        local values = {}

        for i = 1, count do
            values[#values + 1] = validate_value(
                value[i],
                name .. "[" .. i .. "]"
            )
        end

        occurrences[1] = values
    end

    return {
        name = name,
        occurrences = occurrences
    }
end

local function load_config(path)

    local chunk, err = loadfile(path)

    if not chunk then
        error("Cannot load configuration: " .. tostring(err), 0)
    end

    local ok, config = pcall(chunk)

    if not ok then
        error("Configuration execution failed: " .. tostring(config), 0)
    end

    if type(config) ~= "table" then
        error("Configuration must return a table", 0)
    end

    local emulator = config.emulator or "qemu-system-i386"

    if type(emulator) ~= "string" or emulator == "" then
        error("Invalid emulator", 0)
    end

    local arguments = config.arguments
    local order = config.order

    if type(arguments) ~= "table" then
        error("Missing arguments table", 0)
    end

    if type(order) ~= "table" then
        error("Missing order table", 0)
    end

    local order_count = array_length(order, "order")

    local options = {}
    local seen = {}

    for i = 1, order_count do
        local name = order[i]

        if type(name) ~= "string" or name == "" then
            error("Invalid option in order[" .. i .. "]", 0)
        end

        if seen[name] then
            error("Duplicate option in order: " .. name, 0)
        end

        if arguments[name] == nil then
            error("Unknown ordered option: " .. name, 0)
        end

        seen[name] = true

        options[#options + 1] =
            parse_option(name, arguments[name])
    end

    for name in pairs(arguments) do
        if type(name) ~= "string" then
            error("Argument names must be strings", 0)
        end

        if not seen[name] then
            error("Missing option in order: " .. name, 0)
        end
    end

    return {
        emulator = emulator,
        options = options
    }
end

-- ==================================================
-- QEMU ARGUMENT TRANSLATOR
-- ==================================================

local function build_arguments(config)

    local args = {
        config.emulator
    }

    for _, option in ipairs(config.options) do

        for _, occurrence in ipairs(option.occurrences) do

            args[#args + 1] = "-" .. option.name

            if #occurrence > 0 then
                args[#args + 1] = table.concat(
                    occurrence,
                    ","
                )
            end
        end
    end

    return args
end

-- ==================================================
-- OUTPUT
-- ==================================================

local function print_command(args)

    local output = {}

    for _, value in ipairs(args) do
        output[#output + 1] = shell_quote(value)
    end

    print(table.concat(output, " "))
end

local function print_argument_list(args)

    for i, value in ipairs(args) do
        print(string.format("[%03d] %s", i, value))
    end
end

-- ==================================================
-- LOAD AND BUILD
-- ==================================================

local ok, config = pcall(load_config, config_path)

if not ok then
    fail(config)
end

local args_ok, args = pcall(build_arguments, config)

if not args_ok then
    fail(args)
end

-- ==================================================
-- DRY RUN
-- ==================================================

if print_args then
    print_argument_list(args)
end

if dry_run then
    print_command(args)
    os.exit(0)
end

-- ==================================================
-- EXECUTION
-- ==================================================

local command_parts = {}

for _, value in ipairs(args) do
    command_parts[#command_parts + 1] =
        shell_quote(value)
end

local command = table.concat(command_parts, " ")

print("Starting virtual machine...")

local result, reason, code = os.execute(command)

if result ~= true and result ~= 0 then
    fail(
        "QEMU exited unsuccessfully: "
        .. tostring(reason or result)
        .. (code and (" (" .. tostring(code) .. ")") or "")
    )
end
