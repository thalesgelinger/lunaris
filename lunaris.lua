-- lunaris.lua
-- Main entry point for Lunaris test framework

local suite_mod = require("core.suite")

-- Check if running in test mode
local TESTING = os.getenv("LUNARIS") == "true"

-- Factory function: require("lunaris")("Suite Name")
return function(suite_name)
    if TESTING then
        return suite_mod.new(suite_name)
    else
        return suite_mod.noop()
    end
end