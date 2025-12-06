-- lunaris.lua
-- Main entry point for Lunaris test framework

local suite = require("core.suite")

-- Factory function: require("lunaris")("Suite Name")
return function(suite_name)
    return suite.new(suite_name)
end