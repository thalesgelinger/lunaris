-- reporters/default.lua
-- Default console reporter with colors

local colors = require("utils.colors")

local M = {}

-- Track current group for hierarchical output
local current_groups = {}

-- Extract group path from test path
local function get_groups(test_path)
    local parts = {}
    for part in test_path:gmatch("[^.]+") do
        table.insert(parts, part)
    end
    -- Remove last part (test name)
    table.remove(parts)
    return parts
end

-- Print group headers when entering new groups
local function print_groups(test_path)
    local groups = get_groups(test_path)
    local indent = 0

    -- Find where groups diverge from current
    for i = 1, #current_groups do
        if groups[i] ~= current_groups[i] then
            break
        end
        indent = i
    end

    -- Print new group headers
    for i = indent + 1, #groups do
        local spacing = string.rep("  ", i - 1)
        print(spacing .. groups[i])
    end

    current_groups = groups
end

-- Get test name from path
local function get_test_name(test_path)
    return test_path:match("[^.]+$") or test_path
end

-- Format duration
local function format_duration(duration)
    return string.format("%.3fs", duration)
end

-- Format error for display
local function format_error(err)
    local lines = {}

    if err.type == "assertion" then
        table.insert(lines, "")
        table.insert(lines, "    Assertion failed: " .. err.assertion)
        if err.message then
            table.insert(lines, "    " .. err.message)
        end
        if err.expected ~= nil then
            table.insert(lines, "    Expected: " .. tostring(err.expected))
        end
        if err.actual ~= nil then
            table.insert(lines, "    Actual:   " .. tostring(err.actual))
        end
    elseif err.type == "hook" then
        table.insert(lines, "")
        table.insert(lines, "    Hook error: " .. err.message)
    else
        table.insert(lines, "")
        table.insert(lines, "    Error: " .. err.message)
    end

    return table.concat(lines, "\n")
end

function M:on_start(suite_name, total_tests)
    print("")
    print(colors.bold(colors.cyan("🌙 Lunaris: " .. suite_name)))
    print("")
    current_groups = {}
end

function M:on_test_start(test_path)
    print_groups(test_path)
end

function M:on_test_pass(test_path, duration)
    local indent = #get_groups(test_path)
    local spacing = string.rep("  ", indent)
    local test_name = get_test_name(test_path)
    print(spacing .. "  " .. colors.green("✓") .. " " .. test_name .. " " .. colors.gray("(" .. format_duration(duration) .. ")"))
end

function M:on_test_fail(test_path, duration, error)
    local indent = #get_groups(test_path)
    local spacing = string.rep("  ", indent)
    local test_name = get_test_name(test_path)
    print(spacing .. "  " .. colors.red("✗") .. " " .. test_name .. " " .. colors.gray("(" .. format_duration(duration) .. ")"))
    print(colors.red(format_error(error)))
end

function M:on_finish(stats)
    print("")
    print(string.rep("─", 40))

    if stats.failed == 0 then
        print(colors.green(string.format(
            "✓ All tests passed! %d passed in %s",
            stats.passed,
            format_duration(stats.duration)
        )))
    else
        print(colors.red(string.format(
            "%d passed, %d failed in %s",
            stats.passed,
            stats.failed,
            format_duration(stats.duration)
        )))
    end

    print("")
end

return M
