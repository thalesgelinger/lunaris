-- examples/assertions.lua
-- Example demonstrating custom assertion library

local test = require("lunaris")("Assertion Examples")
local assert = require("assert")

function test.equal_assertions.should_pass_with_equal_values(ctx)
    assert.equal(5, 5)
    assert.equal("hello", "hello")
end

function test.equal_assertions.should_fail_with_unequal_values(ctx)
    -- This will fail and show nice error message
    -- Uncomment to see: assert.equal(5, 10)
end

function test.truthy_falsy.should_check_truthiness(ctx)
    assert.truthy(true)
    assert.truthy(1)
    assert.truthy("string")
    assert.falsy(false)
    assert.falsy(nil)
end

function test.type_checks.should_validate_types(ctx)
    assert.is_type("hello", "string")
    assert.is_type(42, "number")
    assert.is_type({}, "table")
    assert.is_type(function() end, "function")
end

function test.nil_checks.should_handle_nil(ctx)
    assert.is_nil(nil)
    assert.not_nil("something")
    assert.not_nil(0)
end

function test.table_matchers.should_work_with_tables(ctx)
    local tbl = {1, 2, 3, 4, 5}
    assert.contains(tbl, 3)
    assert.length(tbl, 5)
    assert.has_key({foo = "bar"}, "foo")
end

function test.string_matchers.should_match_patterns(ctx)
    assert.matches("hello world", "world")
    assert.matches("test@example.com", "@")
end

function test.error_handling.should_check_errors(ctx)
    assert.fails(function()
        error("boom")
    end)

    assert.succeeds(function()
        -- This should not error
        local x = 1 + 1
    end)

    assert.throws(function()
        error("specific error")
    end, "specific")
end

function test.deep_equality.should_compare_tables(ctx)
    local t1 = {a = 1, b = {c = 2}}
    local t2 = {a = 1, b = {c = 2}}
    assert.deep_equal(t1, t2)
end

test:run()
