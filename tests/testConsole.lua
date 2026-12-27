local GLOBAL_IO_STDOUT = io.stdout
local GLOBAL_IO_STDERR = io.stderr

local buffer_mode do
  local dir_separator = _G.package.config:sub(1,1)
  local is_windows = dir_separator == '\\'
  if is_windows then
    -- Windows does not support "line" buffered mode, see
    -- https://github.com/lunarmodules/lualogging/pull/9
    buffer_mode = "no"
  else
    buffer_mode = "line"
  end
end

local mock = {
  handle = {}
}

local function mock_stream(name)
  mock.handle[name] = { lines = {} }
  return {
    setvbuf = function (_, s)
      mock.handle[name].setvbuf = s
    end,
    write = function (_, s)
      table.insert(mock.handle[name].lines, s)
    end,
  }
end

io.stdout = mock_stream("stdout")  --luacheck: ignore
io.stderr = mock_stream("stderr")  --luacheck: ignore

local log_console = require"logging.console"

local logger = log_console()

assert(mock.handle.stdout.setvbuf == buffer_mode)

logger:info("logging.console test")
logger:debug("debugging...")
logger:error("error!")
logger:debug("string with %4")
logger:setLevel("INFO") -- test log level change warning.

assert(#mock.handle.stdout.lines == 4)

local logger_err = log_console({ destination = "stderr" })

assert(mock.handle.stderr.setvbuf == buffer_mode)

logger_err:error("error to stderr")

assert(#mock.handle.stderr.lines == 1)

io.stdout = GLOBAL_IO_STDOUT  --luacheck: ignore
io.stderr = GLOBAL_IO_STDERR  --luacheck: ignore

print("Console Logging OK")
