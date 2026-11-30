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
name=L("People on the Map"),
summary=L("Who is on the map, and what they sell, buy back and teach."),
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
