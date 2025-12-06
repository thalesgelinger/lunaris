-- core/collector.lua
-- Discover and collect all test functions from a suite

local M = {}

-- Reserved function names that are not tests
local RESERVED = {
    init = true,
    before_each = true,
    after_each = true,
    run = true,
    -- Internal metadata
    _name = true,
    _parent = true,
    _suite_name = true,
}

-- Check if a key is a test function (starts with "should_")
local function is_test(key)
    return type(key) == "string" and key:match("^should_")
end

-- Check if a key is reserved
local function is_reserved(key)
    return RESERVED[key]
end

-- Build the full path to a group or test
local function build_path(group)
    local parts = {}
    local current = group

    while current and current._name do
        if current._name ~= "" then
            table.insert(parts, 1, current._name)
        end
        current = current._parent
    end

    return table.concat(parts, ".")
end

-- Collect init functions from root to current group
local function collect_init_chain(group)
    local chain = {}
    local current = group

    while current do
        if current.init then
            table.insert(chain, 1, current.init)
        end
        current = current._parent
    end

    return chain
end

-- Collect hooks from root to current group (for before_each)
-- Or reverse for after_each
local function collect_hook_chain(group, hook_name, reverse)
    local chain = {}
    local current = group

    while current do
        if current[hook_name] then
            if reverse then
                table.insert(chain, 1, current[hook_name])
            else
                table.insert(chain, current[hook_name])
            end
        end
        current = current._parent
    end

    if reverse then
        -- Reverse the chain for after_each
        local reversed = {}
        for i = #chain, 1, -1 do
            table.insert(reversed, chain[i])
        end
        return reversed
    end

    return chain
end

-- Recursively collect all tests from a group
local function collect_tests_recursive(group, path_prefix, tests)
    tests = tests or {}

    for key, value in pairs(group) do
        -- Skip reserved keys
        if not is_reserved(key) then
            if is_test(key) and type(value) == "function" then
                -- Found a test function
                local test_path = path_prefix ~= "" and (path_prefix .. "." .. key) or key

                table.insert(tests, {
                    name = key,
                    path = test_path,
                    fn = value,
                    group = group,
                    init_chain = collect_init_chain(group),
                    before_each_chain = collect_hook_chain(group, "before_each", false),
                    after_each_chain = collect_hook_chain(group, "after_each", true),
                })
            elseif type(value) == "table" then
                -- Found a nested group, recurse
                local nested_path = path_prefix ~= "" and (path_prefix .. "." .. key) or key
                collect_tests_recursive(value, nested_path, tests)
            end
        end
    end

    return tests
end

-- Main entry point: collect all tests from a suite
function M.collect(suite)
    return collect_tests_recursive(suite, "", {})
end

return M
