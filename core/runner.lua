-- core/runner.lua
-- Test execution engine

local collector = require("core.collector")
local context_mod = require("core.context")
local hooks = require("core.hooks")

local M = {}

-- Format error for reporting
local function format_error(err)
    if type(err) == "table" then
        if err.type == "assertion_failed" then
            return {
                type = "assertion",
                assertion = err.assertion,
                message = err.message,
                expected = err.expected,
                actual = err.actual,
                traceback = err.traceback,
            }
        elseif err.type == "hook_error" then
            return {
                type = "hook",
                message = tostring(err.error),
                traceback = err.traceback,
            }
        end
    end

    return {
        type = "error",
        message = tostring(err),
        traceback = debug.traceback("", 2),
    }
end

-- Execute a single test
local function execute_test(test)
    local start_time = os.clock()

    -- Build context from init chain
    local ctx = {}
    for _, init_fn in ipairs(test.init_chain) do
        local init_ctx = context_mod.create(init_fn)
        ctx = context_mod.merge(ctx, init_ctx)
    end

    -- Clone context for isolation
    ctx = context_mod.clone(ctx)

    -- Execute before_each hooks
    local success, hook_err = hooks.execute_chain(test.before_each_chain, ctx)
    if not success then
        local duration = os.clock() - start_time
        return {
            status = "failed",
            duration = duration,
            error = format_error(hook_err),
        }
    end

    -- Execute the test
    local test_success, test_err = pcall(test.fn, ctx)

    -- Execute after_each hooks (even if test failed)
    local after_success, after_err = hooks.execute_chain(test.after_each_chain, ctx)

    local duration = os.clock() - start_time

    -- Determine final status
    if not test_success then
        return {
            status = "failed",
            duration = duration,
            error = format_error(test_err),
        }
    end

    if not after_success then
        return {
            status = "failed",
            duration = duration,
            error = format_error(after_err),
        }
    end

    return {
        status = "passed",
        duration = duration,
    }
end

-- Main test runner
function M.run(suite, options)
    options = options or {}

    -- Select reporter
    local reporter_name = options.reporter or "default"
    local reporter

    if type(reporter_name) == "string" then
        reporter = require("reporters." .. reporter_name)
    else
        -- Assume it's a reporter object
        reporter = reporter_name
    end

    -- Collect all tests
    local tests = collector.collect(suite)

    -- Notify reporter
    reporter:on_start(suite._suite_name or "Test Suite", #tests)

    -- Track stats
    local stats = {
        total = #tests,
        passed = 0,
        failed = 0,
        duration = 0,
        failures = {},
    }

    -- Execute each test
    for _, test in ipairs(tests) do
        reporter:on_test_start(test.path)

        local result = execute_test(test)

        stats.duration = stats.duration + result.duration

        if result.status == "passed" then
            stats.passed = stats.passed + 1
            reporter:on_test_pass(test.path, result.duration)
        else
            stats.failed = stats.failed + 1
            table.insert(stats.failures, {
                path = test.path,
                error = result.error,
                duration = result.duration,
            })
            reporter:on_test_fail(test.path, result.duration, result.error)
        end
    end

    -- Finish
    reporter:on_finish(stats)

    return stats
end

return M
