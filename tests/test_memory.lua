local memory = require("logic.memory")
local browse = require("logic.browse")

local function with(t)
  local f = browse.empty()
  for k, v in pairs(t) do f[k] = v end
  return f
end

T.test("tệp nhớ hỏng hay thiếu thì về mặc định", function()
  for _, text in ipairs({ "", "{", "[]", '{"sort":"size","stars":5}', "sort size\ndifficulty XX\nstar", "\0\255" }) do
    T.eq(memory.read(text), { sort = "level", stars = {}, difficulty = "IN" })
  end
end)
T.test("ghi rồi đọc lại như cũ", function()
  local mem = { chapter = "c4", sort = "name", stars = { ["B.0"] = true, ["Spasmodic.姜米條.0"] = true, ["a b.0"] = true }, difficulty = "AT" }
  T.eq(memory.read(memory.write(mem)), mem)
end)
T.test("bỏ sao thì không ghi bài đó", function()
  T.eq(memory.read(memory.write({ sort = "level", stars = { ["B.0"] = false }, difficulty = "IN" })).stars, {})
end)
T.test("tệp viết trên Windows, hay có dòng lạ của bản sau, vẫn đọc được", function()
  T.eq(memory.read("sort grade\r\nnew thing\r\nstar B.0\r\n"), { sort = "grade", stars = { ["B.0"] = true }, difficulty = "IN" })
end)
T.test("chơi xong quay lại cùng chapter thì giữ bộ lọc, chapter khác thì bỏ", function()
  local session = { view = { code = "c4", filter = with({ nofc = true }), key = "A.0/IN", first = 6 } }
  memory.enter(session, "c4"); T.eq({ session.view.key, session.view.first }, { "A.0/IN", 6 })
  memory.enter(session, "c5"); T.eq({ session.view.code, session.view.key, session.view.filter.nofc }, { "c5", nil, nil })
  local fresh = {}; memory.enter(fresh, "c4"); T.eq(fresh.view, { code = "c4", filter = browse.empty() })
end)
