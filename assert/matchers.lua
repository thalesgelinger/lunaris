-- assert/matchers.lua
-- Advanced assertion matchers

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
    else
        return tostring(value)
    end
end

-- Assert that table contains a value
function M.contains(tbl, value, msg)
    if type(tbl) ~= "table" then
        error("assert.contains() requires a table as first argument")
    end

    for _, v in pairs(tbl) do
        if v == value then
            return
        end
    end

    local err_msg = msg or string.format(
        "Expected table to contain %s",
        format_value(value)
    )
    assertion_error("contains", value, "not found", err_msg)
end

-- Assert that table has a key
function M.has_key(tbl, key, msg)
    if type(tbl) ~= "table" then
        error("assert.has_key() requires a table as first argument")
    end

    if tbl[key] == nil then
        local err_msg = msg or string.format(
            "Expected table to have key %s",
            format_value(key)
        )
        assertion_error("has_key", key, "not found", err_msg)
    end
end

-- Assert that string matches pattern
function M.matches(str, pattern, msg)
    if type(str) ~= "string" then
        error("assert.matches() requires a string as first argument")
    end

    if not str:match(pattern) then
        local err_msg = msg or string.format(
            "Expected %s to match pattern %s",
            format_value(str),
            format_value(pattern)
        )
        assertion_error("matches", pattern, str, err_msg)
    end
end

-- Assert that table has a specific length
function M.length(tbl, expected_len, msg)
    if type(tbl) ~= "table" then
        error("assert.length() requires a table as first argument")
    end

    local actual_len = #tbl
    if actual_len ~= expected_len then
        local err_msg = msg or string.format(
            "Expected table length %d but got %d",
            expected_len,
            actual_len
        )
        assertion_error("length", expected_len, actual_len, err_msg)
    end
end

-- Assert that function throws an error matching a pattern
function M.throws(fn, expected_pattern, msg)
    if type(fn) ~= "function" then
        error("assert.throws() requires a function as first argument")
    end

    local success, err = pcall(fn)

    if success then
        local err_msg = msg or "Expected function to throw an error"
        assertion_error("throws", "error", "success", err_msg)
        return
    end

    -- If pattern provided, check if error matches
    if expected_pattern then
        local err_str = tostring(err)
        if type(err) == "table" and err.message then
            err_str = err.message
        end

        if not err_str:match(expected_pattern) then
            local err_msg = msg or string.format(
                "Expected error matching %s but got: %s",
                format_value(expected_pattern),
                format_value(err_str)
            )
            assertion_error("throws", expected_pattern, err_str, err_msg)
        end
    end
end

-- Deep equality check for tables (recursive)
local function deep_equals(a, b)
    if type(a) ~= type(b) then
        return false
    end

    if type(a) ~= "table" then
        return a == b
    end

    -- Check if both tables have same keys and values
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

-- Assert deep equality for tables
function M.deep_equal(actual, expected, msg)
    if not deep_equals(actual, expected) then
        local err_msg = msg or "Tables are not deeply equal"
        assertion_error("deep_equal", expected, actual, err_msg)
    end
end

return M
