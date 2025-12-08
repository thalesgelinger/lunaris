local test = require("lunaris")("Test alongside impl")
local assert = require "assert"

local function add(a, b)
    return a + b
end

local function sub(a, b)
    return a - b
end

print("add: " .. add(1, 1))
print("sub: " .. sub(1, 1))

function test.should_add()
    assert.equal(2, add(1, 1))
end

function test.should_sub()
    assert.equal(0, sub(1, 1))
end

test:run()
