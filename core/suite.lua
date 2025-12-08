-- core/suite.lua
-- Suite factory with metatable magic for auto-creating nested groups

local M = {}

-- Noop suite: swallows all operations when not in test mode
function M.noop()
    local noop = {}
    setmetatable(noop, {
        __index = function(t, k)
            return function() end
        end,
        __newindex = function(t, k, v)
            -- Silently ignore all assignments
        end,
    })
    return noop
end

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

-- Create a new group with metatable for auto-creating nested groups
local function create_group(name, parent)
    local group = {
        _name = name,
        _parent = parent,
    }

    setmetatable(group, {
        __index = function(t, k)
            -- Don't auto-create for reserved keys or if already exists
            if is_reserved(k) or rawget(t, k) ~= nil then
                return rawget(t, k)
            end

            -- Auto-create nested group on first access
            local nested = create_group(k, t)
            rawset(t, k, nested)
            return nested
        end
    })

    return group
end

-- Create a new test suite
-- Returns a suite table with metatable magic
function M.new(suite_name)
    local suite = create_group("", nil)
    suite._suite_name = suite_name or "Test Suite"

    -- Add the run method
    suite.run = function(self, options)
        local runner = require("core.runner")
        return runner.run(self, options or {})
    end

    return suite
end

return M
