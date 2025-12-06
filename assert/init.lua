-- assert/init.lua
-- Main assertion module entry point

local core = require("assert.core")
local matchers = require("assert.matchers")

-- Merge core and matchers into one module
local M = {}

-- Core assertions
M.equal = core.equal
M.not_equal = core.not_equal
M.truthy = core.truthy
M.falsy = core.falsy
M.is_nil = core.is_nil
M.not_nil = core.not_nil
M.is_type = core.is_type
M.fails = core.fails
M.succeeds = core.succeeds

-- Advanced matchers
M.contains = matchers.contains
M.has_key = matchers.has_key
M.matches = matchers.matches
M.length = matchers.length
M.throws = matchers.throws
M.deep_equal = matchers.deep_equal

return M
