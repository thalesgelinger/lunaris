-- utils/colors.lua
-- ANSI color codes for terminal output

local M = {}

-- Detect if we're in a CI environment or non-TTY
local function is_ci()
    return os.getenv("CI") or os.getenv("CONTINUOUS_INTEGRATION")
end

-- Enable colors by default unless in CI or redirected
M.enabled = not is_ci()

-- ANSI escape codes
local codes = {
    reset = "\27[0m",
    bold = "\27[1m",
    dim = "\27[2m",
    -- Foreground colors
    black = "\27[30m",
    red = "\27[31m",
    green = "\27[32m",
    yellow = "\27[33m",
    blue = "\27[34m",
    magenta = "\27[35m",
    cyan = "\27[36m",
    white = "\27[37m",
    gray = "\27[90m",
    -- Bright colors
    bright_red = "\27[91m",
    bright_green = "\27[92m",
    bright_yellow = "\27[93m",
}

-- Apply color to text
local function colorize(code, text)
    if not M.enabled then
        return text
    end
    return code .. text .. codes.reset
end

-- Exported color functions
function M.red(text)
    return colorize(codes.red, text)
end

function M.green(text)
    return colorize(codes.green, text)
end

function M.yellow(text)
    return colorize(codes.yellow, text)
end

function M.gray(text)
    return colorize(codes.gray, text)
end

function M.cyan(text)
    return colorize(codes.cyan, text)
end

function M.bold(text)
    return colorize(codes.bold, text)
end

function M.dim(text)
    return colorize(codes.dim, text)
end

-- Composite helpers
function M.success(text)
    return M.green(text)
end

function M.error(text)
    return M.red(text)
end

function M.warning(text)
    return M.yellow(text)
end

function M.info(text)
    return M.cyan(text)
end

return M
