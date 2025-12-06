# Lunaris

A lightweight, declarative testing framework for Lua.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Lua 5.1+](https://img.shields.io/badge/Lua-5.1+-blue.svg)](https://www.lua.org/)

## Installation

```bash
git clone https://github.com/thalesgelinger/lunaris.git
```

Add to your `LUA_PATH`:

```bash
export LUA_PATH="./lunaris/?.lua;./lunaris/?/init.lua;$LUA_PATH"
```

## Quick Start

```lua
local test = require("lunaris")("My Suite")

function test.init()
    return { value = 10 }
end

function test.should_pass(ctx)
    assert(ctx.value == 10)
end

test:run()
```

## Usage

### Creating a Test Suite

```lua
local test = require("lunaris")("Suite Name")
```

### Defining Tests

Tests are functions prefixed with `should_`:

```lua
function test.should_add_numbers(ctx)
    assert(2 + 2 == 4)
end
```

### Context

The `init()` function returns context available to all tests:

```lua
function test.init()
    return { db = connect(), config = load_config() }
end

function test.should_query(ctx)
    local result = ctx.db:query("SELECT 1")
    assert(result ~= nil)
end
```

Each test receives a deep clone for isolation.

### Hooks

```lua
function test.before_each(ctx)
    ctx.timestamp = os.time()
end

function test.after_each(ctx)
    cleanup(ctx.temp_file)
end
```

### Nested Groups

```lua
function test.api.users.should_create(ctx)
    -- test
end

function test.api.posts.should_create(ctx)
    -- test
end
```

Groups can have their own `init()` and hooks:

```lua
function test.init()
    return { base = 5 }
end

function test.database.init()
    return { conn = "connected" }
end

function test.database.should_have_both(ctx)
    assert(ctx.base == 5)
    assert(ctx.conn == "connected")
end
```

### Assertions

```lua
local assert = require("assert")

-- Equality
assert.equal(actual, expected)
assert.not_equal(actual, expected)
assert.deep_equal(table1, table2)

-- Truthiness
assert.truthy(value)
assert.falsy(value)

-- Nil
assert.is_nil(value)
assert.not_nil(value)

-- Type
assert.is_type(value, "string")

-- Errors
assert.fails(fn)
assert.succeeds(fn)
assert.throws(fn, "pattern")

-- Tables
assert.contains(tbl, value)
assert.has_key(tbl, key)
assert.length(tbl, 3)

-- Strings
assert.matches(str, "pattern")
```

### Reporters

```lua
-- Default (console with colors)
test:run()
test:run({ reporter = "default" })

-- JSON (for CI)
test:run({ reporter = "json" })

-- Custom
test:run({ reporter = my_reporter })
```

## API

### Suite

| Method | Description |
|--------|-------------|
| `require("lunaris")(name)` | Create suite |
| `test:run([opts])` | Run tests |
| `test.init()` | Return initial context |
| `test.before_each(ctx)` | Run before each test |
| `test.after_each(ctx)` | Run after each test |
| `test.should_*(ctx)` | Define test |

### Options

```lua
{
    reporter = "default" | "json" | reporter_object
}
```

## Project Structure

```
lunaris/
├── lunaris.lua          # Entry point
├── core/                # Framework core
│   ├── suite.lua        # Suite factory
│   ├── collector.lua    # Test discovery
│   ├── context.lua      # Context management
│   ├── hooks.lua        # Hook execution
│   └── runner.lua       # Test runner
├── assert/              # Assertion library
│   ├── init.lua
│   ├── core.lua
│   └── matchers.lua
├── reporters/           # Output reporters
│   ├── base.lua
│   ├── default.lua
│   └── json.lua
└── utils/               # Utilities
    ├── table.lua
    ├── colors.lua
    └── stack.lua
```

## Examples

See [`examples/`](examples/) for working examples.

## License

MIT
