-- utils/table.lua
-- Table utilities: deep copy, merge, keys, etc.

local M = {}

-- Deep copy a table (handles nested tables)
-- Does not handle circular references in v1
function M.deep_copy(orig)
    if type(orig) ~= 'table' then
        return orig
    end

    local copy = {}
    for key, value in pairs(orig) do
        if type(value) == 'table' then
            copy[key] = M.deep_copy(value)
        else
            copy[key] = value
        end
    end

    -- Copy metatable if exists
    local mt = getmetatable(orig)
    if mt then
        setmetatable(copy, M.deep_copy(mt))
    end

    return copy
end

-- Merge two tables (shallow merge, second table wins on conflicts)
function M.merge(t1, t2)
    local result = {}

    -- Copy first table
    for k, v in pairs(t1 or {}) do
        result[k] = v
    end

    -- Override/add from second table
    for k, v in pairs(t2 or {}) do
        result[k] = v
    end

    return result
end

-- Get all keys from a table
function M.keys(t)
    local keys = {}
    for k, _ in pairs(t) do
        table.insert(keys, k)
    end
    return keys
end

-- Check if table is empty
function M.is_empty(t)
    return next(t) == nil
end

-- Count table entries
function M.count(t)
    local count = 0
    for _ in pairs(t) do
        count = count + 1
    end
    return count
end

return M
