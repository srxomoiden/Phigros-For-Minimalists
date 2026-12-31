-- what the tests are written with: T.test, T.eq, T.near, T.ok
local kit = {}
local tests = {}

local function show(v, depth)
  if type(v) == "string" then return ("%q"):format(v) end
  if type(v) ~= "table" then return tostring(v) end
  if (depth or 0) > 4 then return "{...}" end
  local keys, parts = {}, {}
  for k in pairs(v) do keys[#keys + 1] = k end
  table.sort(keys, function(a, b)
    if type(a) == type(b) and type(a) ~= "table" and type(a) ~= "boolean" then return a < b end
    return tostring(a) < tostring(b)
  end)
  for _, k in ipairs(keys) do
    parts[#parts + 1] = (type(k) == "number" and "" or tostring(k) .. " = ") .. show(v[k], (depth or 0) + 1)
  end
  return "{ " .. table.concat(parts, ", ") .. " }"
end

local function same(a, b)
  if type(a) ~= "table" or type(b) ~= "table" then return a == b end
  for k, v in pairs(a) do if not same(v, b[k]) then return false end end
  for k in pairs(b) do if a[k] == nil then return false end end
  return true
end

T = {}

function T.test(name, fn) tests[#tests + 1] = { name = name, fn = fn } end

function T.eq(got, want)
  if not same(got, want) then error(("got  %s\n    want %s"):format(show(got), show(want)), 2) end
end

function T.near(got, want, eps)
  if type(got) ~= "number" or math.abs(got - want) > eps then
    error(("got  %s\n    want %s, give or take %s"):format(show(got), want, eps), 2)
  end
end

function T.ok(value, message) if not value then error(message or "not so", 2) end end

local function json(s)
  return '"' .. s:gsub('[%c"\\]', function(c) return ("\\u%04x"):format(c:byte()) end) .. '"'
end

-- a global read or written that nothing declared is a slip: _G is closed while a file's tests run. what stands in for
-- the game is declared with rawset
function kit.run(file)
  local problems, passed = {}, 0
  setmetatable(_G, {
    __index = function(_, k) error("no global " .. tostring(k), 2) end,
    __newindex = function(_, k) error("sets the global " .. tostring(k), 2) end,
  })
  local ok, e = xpcall(dofile, debug.traceback, file)
  if not ok then tests, problems[1] = {}, json(file .. ": " .. e) end
  for _, t in ipairs(tests) do
    -- one that never ends is told, with where it was
    local start = os.clock()
    debug.sethook(function()
      if os.clock() - start > 15 then
        start = math.huge
        error("takes more than 15 seconds")
      end
    end, "", 1000000)
    ok, e = xpcall(t.fn, debug.traceback)
    debug.sethook()
    if ok then passed = passed + 1 else problems[#problems + 1] = json(("FAIL %s\n    %s"):format(t.name, e)) end
  end
  return ("[%d,[%s]]"):format(passed, table.concat(problems, ","))
end

return kit
