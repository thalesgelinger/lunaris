-- assert/core.lua
-- Core assertion functions with rich error reporting

local M = {}

-- Create assertion error object
local function assertion_error(assertion_name, expected, actual, message)
    local err = {
        type = "assertion_failed",
        assertion = assertion_name,
        expected = expected,
        actual = actual,
        message = message,
        traceback = debug.traceback("", 3),
    }
    error(err, 0)
end

-- Format value for display
local function format_value(value)
    if type(value) == "string" then
        return '"' .. value .. '"'
    elseif type(value) == "nil" then
        return "nil"
    elseif type(value) == "table" then
        -- Simple table formatting (not recursive)
        local parts = {}
        for k, v in pairs(value) do
            table.insert(parts, tostring(k) .. "=" .. format_value(v))
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    else
        return tostring(value)
    end
end

-- Deep equality check for tables
local function deep_equals(a, b)
    if type(a) ~= type(b) then
        return false
    end

    if type(a) ~= "table" then
        return a == b
    end

    -- Check if both tables have same keys
    for k in pairs(a) do
        if not deep_equals(a[k], b[k]) then
            return false
        end
    end

    for k in pairs(b) do
        if a[k] == nil then
            return false
        end
    end

    return true
end

-- Assert that actual equals expected
function M.equal(actual, expected, msg)
    if not deep_equals(actual, expected) then
        local err_msg = msg or string.format(
            "Expected %s to equal %s",
            format_value(actual),
            format_value(expected)
        )
        assertion_error("equal", expected, actual, err_msg)
    end
end

-- Assert that actual does not equal expected
function M.not_equal(actual, expected, msg)
    if deep_equals(actual, expected) then
        local err_msg = msg or string.format(
            "Expected %s to not equal %s",
            format_value(actual),
            format_value(expected)
        )
        assertion_error("not_equal", expected, actual, err_msg)
    end
end

-- Assert that value is truthy
function M.truthy(value, msg)
    if not value then
        local err_msg = msg or string.format(
            "Expected %s to be truthy",
            format_value(value)
        )
        assertion_error("truthy", true, value, err_msg)
    end
end

-- Assert that value is falsy
function M.falsy(value, msg)
    if value then
        local err_msg = msg or string.format(
            "Expected %s to be falsy",
            format_value(value)
        )
        assertion_error("falsy", false, value, err_msg)
    end
end

-- Assert that value is nil
function M.is_nil(value, msg)
    if value ~= nil then
        local err_msg = msg or string.format(
            "Expected %s to be nil",
            format_value(value)
        )
        assertion_error("is_nil", nil, value, err_msg)
    end
end

-- Assert that value is not nil
function M.not_nil(value, msg)
    if value == nil then
        local err_msg = msg or "Expected value to not be nil"
        assertion_error("not_nil", "non-nil value", nil, err_msg)
    end
end

-- Assert that value is of a specific type
function M.is_type(value, expected_type, msg)
    local actual_type = type(value)
    if actual_type ~= expected_type then
        local err_msg = msg or string.format(
            "Expected type %s but got %s",
            expected_type,
            actual_type
        )
        assertion_error("is_type", expected_type, actual_type, err_msg)
    end
end

-- Assert that function throws an error
function M.fails(fn, msg)
    if type(fn) ~= "function" then
        error("assert.fails() requires a function as first argument")
    end

    local success = pcall(fn)
    if success then
        local err_msg = msg or "Expected function to throw an error"
        assertion_error("fails", "error", "success", err_msg)
    end
end

-- Assert that function does not throw an error
function M.succeeds(fn, msg)
    if type(fn) ~= "function" then
        error("assert.succeeds() requires a function as first argument")
    end

    local success, err = pcall(fn)
    if not success then
        local err_msg = msg or string.format(
            "Expected function to succeed but it failed: %s",
            tostring(err)
        )
        assertion_error("succeeds", "success", "error", err_msg)
    end
end

return M
