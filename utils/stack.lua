-- utils/stack.lua
-- Stack trace parsing and formatting

local M = {}

-- Extract file, line, and function info from a traceback line
-- Example: "  example.lua:42: in function 'should_test'"
function M.parse_line(line)
    local file, linenum, func = line:match("([^:]+):(%d+): in (.+)")
    if file then
        return {
            file = file:match("^%s*(.-)%s*$"), -- trim
            line = tonumber(linenum),
            func = func
        }
    end
    return nil
end

-- Parse full traceback into structured frames
function M.parse(traceback)
    if not traceback then
        return {}
    end

    local frames = {}
    for line in traceback:gmatch("[^\r\n]+") do
        local frame = M.parse_line(line)
        if frame then
            table.insert(frames, frame)
        end
    end
    return frames
end

-- Format a single frame
function M.format_frame(frame)
    return string.format("  at %s (%s:%d)", frame.func or "?", frame.file or "?", frame.line or 0)
end

-- Format multiple frames
function M.format(frames)
    local lines = {}
    for _, frame in ipairs(frames) do
        table.insert(lines, M.format_frame(frame))
    end
    return table.concat(lines, "\n")
end

return M
