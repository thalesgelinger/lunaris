-- reporters/base.lua
-- Base reporter interface

local M = {}

-- Create a new base reporter
function M.new()
    return {
        -- Called when test run starts
        on_start = function(self, suite_name, total_tests)
        end,

        -- Called when a test starts
        on_test_start = function(self, test_path)
        end,

        -- Called when a test passes
        on_test_pass = function(self, test_path, duration)
        end,

        -- Called when a test fails
        on_test_fail = function(self, test_path, duration, error)
        end,

        -- Called when all tests finish
        on_finish = function(self, stats)
        end,
    }
end

return M
