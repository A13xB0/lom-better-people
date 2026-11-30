-- Better People: what each person deals in, and showing only who deals in
-- what is ticked.
--
-- A tick is a key: "kind:<item kind>" for something they sell (or buy back,
-- when that is ticked too), or "service:<name>" for what they do (Repairs,
-- Teleports, Refining...). Nothing ticked shows everybody, as before.

local ADDON, P = ...

if type(P.settings.filter) ~= "table" then P.settings.filter = {} end
for key, on in pairs(P.settings.filter) do
  if type(key) ~= "string" or on ~= true then P.settings.filter[key] = nil end
end
if type(P.settings.filter_buys) ~= "boolean" then P.settings.filter_buys = false end

P.filter_open = false

function P.filter_on()
  return next(P.settings.filter) ~= nil
end

function P.word(key)
  local kind = key:match("^kind:(.+)$")
  if kind then return P.kind_word(kind) end
  local service = key:match("^service:(.+)$")
  if service then return L(service) end
  return key
end

-- Every key one person deals in, once each.
function P.deals(person)
  local out, seen = {}, {}
  local function add(key)
    if not seen[key] then seen[key] = true; out[#out + 1] = key end
  end
  for _, id in ipairs(person.sells or {}) do
    local it = P.db.item(id)
    if it and it.kind then add("kind:" .. tostring(it.kind)) end
  end
  if P.settings.filter_buys then
    for _, kind in ipairs(person.buys or {}) do add("kind:" .. tostring(kind)) end
  end
  for _, service in ipairs(person.services or {}) do add("service:" .. service) end
  return out
end

-- The ticked things this person deals in, as words (empty when none).
function P.matched_words(person)
  local out = {}
  if not P.filter_on() then return out end
  for _, key in ipairs(P.deals(person)) do
    if P.settings.filter[key] then out[#out + 1] = P.word(key) end
  end
  return out
end

local shown_cache = {}   -- map id -> {from = P.on's table, sig, list}

local function signature()
  local keys = {}
  for key in pairs(P.settings.filter) do keys[#keys + 1] = key end
  table.sort(keys)
  return table.concat(keys, "|") .. (P.settings.filter_buys and "+buys" or "")
end

-- P.on, filtered by the ticks.
function P.shown(map)
  local all = P.on(map)
  if not P.filter_on() then return all end
  local sig = signature()
  local hit = shown_cache[map]
  if hit and hit.from == all and hit.sig == sig then return hit.list end
  local list = {}
  for _, entry in ipairs(all) do
    if #P.matched_words(entry.person) > 0 then list[#list + 1] = entry end
  end
  shown_cache[map] = {from = all, sig = sig, list = list}
  return list
end

-- What can be ticked on this map: everything anybody here deals in, plus
-- whatever is ticked already (so a tick never vanishes on another map).
function P.choices(map)
  local seen, out = {}, {}
  for _, entry in ipairs(P.on(map)) do
    for _, key in ipairs(P.deals(entry.person)) do
      if not seen[key] then seen[key] = true; out[#out + 1] = key end
    end
  end
  for key in pairs(P.settings.filter) do
    if not seen[key] then seen[key] = true; out[#out + 1] = key end
  end
  table.sort(out, function(a, b)
    local sa, sb = a:sub(1, 5) == "kind:", b:sub(1, 5) == "kind:"
    if sa ~= sb then return sa end                -- goods first, then services
    return P.word(a) < P.word(b)
  end)
  return out
end

local function changed()
  shown_cache = {}
  P.save()
end

-- The bar at the top of the People tab, and the ticks under it when open.
-- Returns the height it took.
function P.draw_filter(w, x, y, width, ctx)
  local line = theme.line()
  local bar = 22
  local bw = 60
  local summary
  if P.filter_on() then
    local words = {}
    for _, key in ipairs(P.choices(ctx.map.id)) do
      if P.settings.filter[key] then words[#words + 1] = P.word(key) end
    end
    summary = L("Deals in: {what}", {what = P.join(words)})
  else
    summary = L("Deals in: anything")
  end
  art.text(x, y + math.floor((bar - line) / 2),
           ui.elide(summary, width - bw * 2 - 12),
           P.filter_on() and theme.goldenrod or theme.text)
  if P.filter_on() and ui.button({x = x + width - bw * 2 - 4, y = y + 2, width = bw, height = 18,
                                  text = L("Clear"), owner = w.id}) then
    P.settings.filter = {}
    changed()
  end
  if ui.button({x = x + width - bw, y = y + 2, width = bw, height = 18,
                text = P.filter_open and L("Done") or L("Filter"), owner = w.id,
                tip = L("Show only people who deal in what you tick")}) then
    P.filter_open = not P.filter_open
  end
  if not P.filter_open then return bar + 4 end

  local keys = P.choices(ctx.map.id)
  local col_w = math.floor((width - 8) / 2)
  local row_h = math.floor(line * 1.5)
  local at = y + bar + 4
  if #keys == 0 then
    art.text(x, at, L("Nobody here trades in anything."), theme.grey)
    return bar + 4 + row_h
  end
  for i, key in ipairs(keys) do
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    local cx, cy = x + col * (col_w + 8), at + row * row_h
    if ui.checkbox({x = cx, y = cy, checked = P.settings.filter[key] == true,
                    text = ui.elide(P.word(key), col_w - 20), owner = w.id}) then
      P.settings.filter[key] = (not P.settings.filter[key]) or nil
      changed()
    end
  end
  at = at + math.ceil(#keys / 2) * row_h + 2
  if ui.checkbox({x = x, y = at, checked = P.settings.filter_buys,
                  text = L("Count what their shop buys back too"), owner = w.id}) then
    P.settings.filter_buys = not P.settings.filter_buys
    changed()
  end
  at = at + row_h
  return at - y + 4
end
