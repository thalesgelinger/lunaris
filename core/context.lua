-- core/context.lua
-- Context creation, cloning, and merging for test isolation

local table_utils = require("utils.table")

local M = {}

-- Create context by running init function
-- Returns nil if init_fn is nil or doesn't exist
function M.create(init_fn)
    if not init_fn or type(init_fn) ~= "function" then
        return {}
    end

    local success, result = pcall(init_fn)
    if not success then
        error("init() failed: " .. tostring(result))
    end

    -- If init returns nothing, use empty table
    if result == nil then
        return {}
    end

    if type(result) ~= "table" then
        error("init() must return a table, got " .. type(result))
    end

    return result
end

-- Clone context for test isolation (deep copy)
function M.clone(ctx)
    if not ctx then
        return {}
    end
    return table_utils.deep_copy(ctx)
end

-- Merge parent context with child context
-- Child values override parent values
function M.merge(parent_ctx, child_ctx)
    return table_utils.merge(parent_ctx or {}, child_ctx or {})
end

return M
