-- wcl: count lines, words and bytes (a small wc).

local USAGE = [[usage: wcl [-l] [-w] [-c] [FILE]
  -l  count lines
  -w  count words
  -c  count bytes
  -h  show this help
With no option all three counts are printed.
FILE defaults to standard input ("-" also means standard input).
]]

local function usage_error(msg)
  io.stderr:write("error: ", msg, "\n")
  io.stderr:write(USAGE)
  os.exit(2)
end

local function io_error(what)
  io.stderr:write("error: cannot read ", what, "\n")
  os.exit(1)
end

-- Returns lines, words, bytes (or nil, message on a read error).
local function count(f)
  local lines, words, bytes, in_word = 0, 0, 0, false
  while true do
    local chunk, err = f:read(65536)
    if chunk == nil then
      if err then return nil, err end
      break
    end
    bytes = bytes + #chunk
    local _, newlines = chunk:gsub("\n", "")
    lines = lines + newlines
    for i = 1, #chunk do
      local b = chunk:byte(i)
      if b == 32 or (b >= 9 and b <= 13) then
        in_word = false
      elseif not in_word then
        in_word = true
        words = words + 1
      end
    end
  end
  return lines, words, bytes
end

local want_l, want_w, want_c, path = false, false, false, nil
for i = 1, #arg do
  local a = arg[i]
  if a == "-h" or a == "--help" then
    io.stdout:write(USAGE)
    os.exit(0)
  elseif a == "-l" then want_l = true
  elseif a == "-w" then want_w = true
  elseif a == "-c" then want_c = true
  elseif #a > 1 and a:sub(1, 1) == "-" then
    usage_error("unknown option " .. a)
  elseif path ~= nil then
    usage_error("too many arguments")
  else
    path = a
  end
end
if not (want_l or want_w or want_c) then
  want_l, want_w, want_c = true, true, true
end

local use_stdin = path == nil or path == "-"
local f = io.stdin
if not use_stdin then
  local err
  f, err = io.open(path, "rb")
  if not f then io_error(path) end
end

local lines, words, bytes = count(f)
if not use_stdin then f:close() end
if lines == nil then io_error(use_stdin and "standard input" or path) end

local parts = {}
if want_l then parts[#parts + 1] = tostring(lines) end
if want_w then parts[#parts + 1] = tostring(words) end
if want_c then parts[#parts + 1] = tostring(bytes) end
if not use_stdin then parts[#parts + 1] = path end
io.write(table.concat(parts, " "), "\n")
