-- Better People against stand-ins for the game and the guide's data.
local dir = arg[1]
local P = {}
local itemsdb = {
  ["book-fireball"] = {kind = 7, image = 1}, ["book-heal"] = {kind = 7, image = 2},
  ["plate"] = {kind = 2, image = 3}, ["helm"] = {kind = 3, image = 4}, ["gem"] = {kind = 30, image = 5},
}
local npcs = {
  [1] = {x = 1, y = 1, sells = {"book-fireball", "book-heal"}, buys = {}, services = {}, teaches = {}},
  [2] = {x = 2, y = 2, sells = {"plate", "helm", "gem"}, buys = {7}, services = {}, teaches = {}},
  [3] = {x = 3, y = 3, sells = {}, buys = {}, services = {"Repairs"}, teaches = {}},
  [4] = {x = 4, y = 4, sells = {}, buys = {}, services = {}, teaches = {}},
}
local names = {"Isaac", "Smith", "Mender", "Gossip"}
local db = {npcs_on = function() return {1, 2, 3, 4} end, npc = function(n) return npcs[n] end,
            npc_name = function(n) return names[n] end, item = function(id) return itemsdb[id] end,
            item_name = function(id) return id end, current = function() return true end}
local apis, cmds, panels_run = {legendary_db = db}, {}, {}
local store = {}
addons = {use = function(id) return apis[id] end, api = function(id, t) apis[id] = t end, register = function() end}
saved = {open = function() return {get = function(_, k, d) if store[k] ~= nil then return store[k] end return d end,
                                   set = function(_, k, v) store[k] = v end} end}
locale = {current = function() return {language = "en"} end}
item_kind = {book = 7, armour = 2, helmet = 3, socket_gem = 30}
tooltip = {kind_name = function(n) return ({[7] = "Book", [2] = "Armour", [3] = "Helmet"})[n] end}
items = {preview = function() return {} end}
L = function(s, t) return (s:gsub("{(%w+)}", function(k) return tostring((t or {})[k]) end)) end
local addon_on = {map_people = true}
local reloaded = false
tlom = {now = function() return 0 end, log = print, notice = function(t) print("NOTICE", t) end,
        addons = function() return {{name = "map_people", enabled = addon_on.map_people}} end,
        set_addon = function(n, on) addon_on[n] = on end, reload_ui = function() reloaded = true end}
commands = {register = function(n, f) cmds[n] = f end}
panels = {}
mapplot = {layer = function(_, f) P.layer_fn = f end}
big_map = {column = function(_, def) P.column = def end, show_column = function() end}
local SH = P
for _, f in ipairs({"people.lua", "filter.lua", "layer.lua", "column.lua", "main.lua"}) do
  assert(loadfile(dir .. "/" .. f))("better_people", SH)
end
local function who(list) local o = {} for _, e in ipairs(list) do o[#o + 1] = e.name end return table.concat(o, ", ") end
print("no ticks:            ", who(SH.shown(1)))
print("choices:             ", table.concat((function() local o = {} for _, k in ipairs(SH.choices(1)) do o[#o+1] = SH.word(k) end return o end)(), ", "))
SH.settings.filter["kind:7"] = true
print("tick Book:           ", who(SH.shown(1)))
SH.settings.filter_buys = true
print("+ buys back:         ", who(SH.shown(1)))
SH.settings.filter_buys = false
SH.settings.filter["kind:2"] = true
print("tick Book + Armour:  ", who(SH.shown(1)))
SH.settings.filter = {["service:Repairs"] = true}
print("tick Repairs:        ", who(SH.shown(1)))
print("matched word, Mender:", table.concat(SH.matched_words(npcs[3]), ","))
-- first frame: switches map_people off once and reloads
for _, p in ipairs(panels) do p() end
print("map_people on:", tostring(addon_on.map_people), "reloaded:", tostring(reloaded))
addon_on.map_people, reloaded = true, false          -- the player turns it back on
panels = {}
local SH2 = {}
for _, f in ipairs({"people.lua", "filter.lua", "layer.lua", "column.lua", "main.lua"}) do
  assert(loadfile(dir .. "/" .. f))("better_people", SH2)
end
for _, p in ipairs(panels) do p() end
print("after they re-enable it, left on:", tostring(addon_on.map_people), "reloaded again:", tostring(reloaded))

-- The filter bar, closed then open, with Book ticked by clicking it.
local texts, boxes = {}, {}
art = {text = function(_, _, s) texts[#texts + 1] = s end}
theme = {line = function() return 12 end, goldenrod = 1, text = 2, grey = 3}
local click = nil
ui = {elide = function(s) return s end,
      button = function(d) return d.text == click end,
      checkbox = function(d) boxes[#boxes + 1] = d.text .. (d.checked and "[x]" or "[ ]"); return d.text == click end}
SH.settings.filter = {}
local ctx = {map = {id = 1}}
local h1 = SH.draw_filter({id = "big_map"}, 0, 0, 250, ctx)
click = "Filter"; SH.draw_filter({id = "big_map"}, 0, 0, 250, ctx); click = nil
click = "Book"; local h2 = SH.draw_filter({id = "big_map"}, 0, 0, 250, ctx); click = nil
boxes, texts = {}, {}
SH.draw_filter({id = "big_map"}, 0, 0, 250, ctx)
print("closed height", h1, "open height", h2)
print("bar:", texts[1])
print("ticks:", table.concat(boxes, "  "))
print("shown now:", who(SH.shown(1)))
