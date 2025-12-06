-- reporters/json.lua
-- JSON reporter for CI/tooling

local M = {}

-- Simple JSON encoder (basic implementation for v1)
local function encode_value(value)
    if value == nil then
        return "null"
    elseif type(value) == "boolean" then
        return value and "true" or "false"
    elseif type(value) == "number" then
        return tostring(value)
    elseif type(value) == "string" then
        -- Escape special chars
        local escaped = value:gsub('\\', '\\\\'):gsub('"', '\\"'):gsub('\n', '\\n'):gsub('\r', '\\r'):gsub('\t', '\\t')
        return '"' .. escaped .. '"'
    elseif type(value) == "table" then
        -- Check if array or object
        local is_array = #value > 0
        if is_array then
            local items = {}
            for _, v in ipairs(value) do
                table.insert(items, encode_value(v))
            end
            return "[" .. table.concat(items, ",") .. "]"
        else
            local items = {}
            for k, v in pairs(value) do
                table.insert(items, encode_value(k) .. ":" .. encode_value(v))
            end
            return "{" .. table.concat(items, ",") .. "}"
        end
    else
        return '"' .. tostring(value) .. '"'
    end
end

-- Store results for final output
local suite_name_store = ""
local results = {}

function M:on_start(suite_name, total_tests)
    suite_name_store = suite_name
    results = {}
end

function M:on_test_start(test_path)
    -- No-op
end

function M:on_test_pass(test_path, duration)
    table.insert(results, {
        path = test_path,
        status = "passed",
        duration = duration,
    })
end

function M:on_test_fail(test_path, duration, error)
    table.insert(results, {
        path = test_path,
        status = "failed",
        duration = duration,
        error = {
            type = error.type,
            message = error.message,
            assertion = error.assertion,
            expected = error.expected,
            actual = error.actual,
        },
    })
end

function M:on_finish(stats)
    local output = {
        suite = suite_name_store,
        stats = {
            total = stats.total,
            passed = stats.passed,
            failed = stats.failed,
            duration = stats.duration,
        },
        tests = results,
    }

    print(encode_value(output))
end

return M
