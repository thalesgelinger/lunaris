-- examples/basic.lua
-- Basic example of Lunaris usage

local test = require("lunaris")("Basic Tests")

function test.init()
    return { value = 10 }
end

function test.should_pass(ctx)
    assert(ctx.value == 10)
end

function test.should_also_pass(ctx)
    assert(true)
end

function test.math.should_add(ctx)
    local result = ctx.value + 5
    assert(result == 15)
end

function test.math.should_multiply(ctx)
    local result = ctx.value * 2
    assert(result == 20)
end

test:run()
