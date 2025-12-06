-- examples/failing.lua
-- Example showing what failures look like

local test = require("lunaris")("Failing Tests Example")
local assert = require("assert")

function test.should_pass(ctx)
    assert.equal(5, 5)
end

function test.should_fail_equality(ctx)
    assert.equal(5, 10, "Numbers should be equal")
end

function test.nested.should_pass(ctx)
    assert.truthy(true)
end

function test.nested.should_fail_type(ctx)
    assert.is_type("hello", "number")
end

test:run()
