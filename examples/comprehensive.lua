-- examples/comprehensive.lua
-- Comprehensive example showing all Lunaris features

local test = require("lunaris")("Comprehensive Demo")
local assert = require("assert")

-- Root level init - runs once
function test.init()
    return { 
        base_value = 100,
        app_name = "MyApp"
    }
end

-- Root level before_each - runs before every test
function test.before_each(ctx)
    ctx.timestamp = os.time()
end

-- Root level after_each - runs after every test
function test.after_each(ctx)
    -- Cleanup if needed
end

-- Simple root level tests
function test.should_have_base_context(ctx)
    assert.equal(ctx.base_value, 100)
    assert.equal(ctx.app_name, "MyApp")
    assert.not_nil(ctx.timestamp)
end

-- Nested group with own init
function test.database.init()
    return {
        connection = "connected",
        records = 0
    }
end

function test.database.before_each(ctx)
    -- Reset records before each database test
    ctx.records = 0
end

function test.database.should_connect(ctx)
    -- Has both root context and database context
    assert.equal(ctx.connection, "connected")
    assert.equal(ctx.base_value, 100)
end

function test.database.should_insert_records(ctx)
    ctx.records = ctx.records + 1
    assert.equal(ctx.records, 1)
end

-- Deeply nested groups
function test.api.users.init()
    return {
        user_id = 123,
        role = "admin"
    }
end

function test.api.users.should_fetch_user(ctx)
    assert.equal(ctx.user_id, 123)
    assert.equal(ctx.role, "admin")
end

function test.api.users.permissions.should_check_admin(ctx)
    assert.equal(ctx.role, "admin")
end

-- Testing all assertion types
function test.assertions.should_test_equality(ctx)
    assert.equal(1, 1)
    assert.not_equal(1, 2)
end

function test.assertions.should_test_truthiness(ctx)
    assert.truthy(true)
    assert.falsy(false)
end

function test.assertions.should_test_nil(ctx)
    assert.is_nil(nil)
    assert.not_nil("value")
end

function test.assertions.should_test_types(ctx)
    assert.is_type("hello", "string")
    assert.is_type(42, "number")
end

function test.assertions.should_test_tables(ctx)
    local t = {1, 2, 3}
    assert.contains(t, 2)
    assert.length(t, 3)
    assert.has_key({foo = "bar"}, "foo")
end

function test.assertions.should_test_errors(ctx)
    assert.fails(function() error("boom") end)
    assert.succeeds(function() return true end)
    assert.throws(function() error("specific") end, "specific")
end

print("\n🎯 Running comprehensive test suite...\n")
test:run()
