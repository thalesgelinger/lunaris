-- examples/json_test.lua
-- Example using JSON reporter

local test = require("lunaris")("JSON Reporter Test")
local assert = require("assert")

function test.should_pass(ctx)
    assert.equal(5, 5)
end

function test.should_fail(ctx)
    assert.equal(5, 10)
end

test:run({ reporter = "json" })
