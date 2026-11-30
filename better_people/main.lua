local ADDON,P=...
local function open()
if big_map and big_map.show_column then
big_map.show_column(ADDON)
elseif big_map then
window.open("big_map")
end
end
commands.register("people",function()open()end,
{use="people",
about="Open the big map on its People tab: who is on the map and what they deal in.",
L=L})
addons.register({
id=ADDON,
name=L("Better People"),
summary=L("Who is on the map, what they deal in, and only those you tick."),
panel=function(w,x,y,width,height)
local line=theme.line()
local at=y
if P.db==nil then
art.text(x,at,L("Legendary Guide Data is not loaded. Switch it on in the Addons tab."),theme.red)
at=at+line*2
end
local rows={
{key="big",text=L("Show people on the big map")},
{key="minimap",text=L("Show people on the minimap")},
{key="talkers",text=L("Show people with nothing to trade")},
{key="filter_buys",text=L("Count what their shop buys back when filtering")},
}
for _,row in ipairs(rows)do
if ui.checkbox({x=x,y=at,checked=P.settings[row.key],text=row.text,owner=w.id})then
P.settings[row.key]=not P.settings[row.key]
P.save()
end
at=at+line*2
end
if ui.button({x=x,y=at,width=160,height=20,text=L("Open the People tab"),
owner=w.id})then
open()
end
art.text(x,at+line*2,L("/people opens it too."),theme.grey)
end,
})
addons.api(ADDON,{
settings=P.settings,
save=P.save,
on=function(map)return P.on(map)end,
choose=function(n,map)P.choose(n,map)end,
chosen=function()return P.chosen,P.chosen_map end,
label=function(entry)return P.label(entry)end,
open=open,
})

-- Better People replaces People on the Map: with both on, everyone is drawn
-- twice. The first time it runs it switches that one off and reloads the
-- interface once. It remembers having done so, so switching People on the
-- Map back on by hand is left alone after that.
local kReplaces="map_people"
local replace_store=saved.open(ADDON)
local function replace_original()
if replace_store==nil or replace_store:get("replaced_"..kReplaces,false)==true then return end
local running=false
for _,row in ipairs(tlom.addons and tlom.addons()or{})do
if row.name==kReplaces and row.enabled then running=true end
end
replace_store:set("replaced_"..kReplaces,true)
if running and tlom.set_addon then
tlom.set_addon(kReplaces,false)
tlom.notice(L("Better People switched People on the Map off: the two would show everyone twice. Switch it back on in the Addons tab if you want it."))
if tlom.reload_ui then tlom.reload_ui()end
end
end
local replaced_checked=false
panels[#panels+1]=function()
if replaced_checked then return end
replaced_checked=true
replace_original()
end
