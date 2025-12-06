-- core/hooks.lua
-- Hook chain execution (before_each, after_each)

local M = {}

-- Execute a chain of hooks in order
-- Each hook receives the context
-- Hooks are executed with pcall for safety
function M.execute_chain(hooks, context)
    if not hooks or #hooks == 0 then
        return true, nil
    end

    for i, hook in ipairs(hooks) do
        local success, err = pcall(hook, context)
        if not success then
            return false, {
                type = "hook_error",
                hook_index = i,
                error = err,
                traceback = debug.traceback("", 2),
            }
        end
    end

    return true, nil
end

return M
