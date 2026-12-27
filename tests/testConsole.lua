local GLOBAL_IO_STDOUT = io.stdout
local GLOBAL_IO_STDERR = io.stderr

local mock = {
  handle = {}
}

local function mock_stream(name)
  mock.handle[name] = { lines = {}, flushes = 0 }
  return {
    write = function (_, s)
      table.insert(mock.handle[name].lines, s)
    end,
    flush = function (_)
      mock.handle[name].flushes = mock.handle[name].flushes + 1
    end,
  }
end

io.stdout = mock_stream("stdout")  --luacheck: ignore
io.stderr = mock_stream("stderr")  --luacheck: ignore

local log_console = require"logging.console"

local logger = log_console()

logger:info("logging.console test")
logger:debug("debugging...")
logger:error("error!")
logger:debug("string with %4")
logger:setLevel("INFO") -- test log level change warning.

assert(#mock.handle.stdout.lines == 4)
assert(mock.handle.stdout.flushes == #mock.handle.stdout.lines) -- every write is flushed

local logger_err = log_console({ destination = "stderr" })

logger_err:error("error to stderr")

assert(#mock.handle.stderr.lines == 1)
assert(mock.handle.stderr.flushes == 1)

io.stdout = GLOBAL_IO_STDOUT  --luacheck: ignore
io.stderr = GLOBAL_IO_STDERR  --luacheck: ignore

print("Console Logging OK")
