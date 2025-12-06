-- examples/nested.lua
-- Example with nested groups (matches README example)

local test = require("lunaris")("Nested Groups Example")

function test.init()
    return { base = 5 }
end

function test.before_each(ctx)
    ctx.value = ctx.base
end

function test.math.should_double(ctx)
    ctx.value = ctx.value * 2
    assert(ctx.value == 10)
end

function test.auth.init()
    return { user = "admin" }
end

function test.auth.should_login(ctx)
    assert(ctx.user == "admin")
end

function test.auth.jwt.should_validate_token(ctx)
    ctx.token = "valid"
    assert(ctx.token == "valid")
end

test:run()
