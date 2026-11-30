local ADDON,P=...
local kSlop=4
local kMinimapSize=10
local kBigSize,kBigLeast,kBigMost=16,10,28
local press=nil
local function size_for(plot)
if plot.which~="big"then return kMinimapSize end
return math.max(kBigLeast,math.min(kBigMost,math.floor(kBigSize*plot.scale+0.5)))
end
if not(mapplot and mapplot.layer)then
tlom.log("better_people: this interface's maps take no layers; update the game")
return
end
mapplot.layer(ADDON,function(plot)
local big=plot.which=="big"
if big and not P.settings.big then return end
if not big and not P.settings.minimap then return end
if not plot.map then return end
local people=P.shown(plot.map.id)
if#people==0 then return end
local size=size_for(plot)
local half=size/2
local hit=nil
for _,entry in ipairs(people)do
local px,py=plot.at(entry.person.x,entry.person.y)
if px then
if big and entry.n==P.chosen and P.chosen_map==plot.map.id then
P.ring(px,py,size)
end
P.draw_icon(entry,px,py,size)
plot.name(px,py,size,P.label(entry),
entry.person.phased and theme.grey or theme.primary)
if big and not hit and mouse.inside(px-half,py-half,size,size)then hit=entry end
end
end
if not big then return end
if hit and mouse.clicked and not mouse.taken and
mouse.over(mouse.x,mouse.y,1,1,plot.owner)then
press={n=hit.n,map=plot.map.id,x=mouse.x,y=mouse.y}
end
if press and mouse.released then
local dx,dy=mouse.x-press.x,mouse.y-press.y
if press.map==plot.map.id and dx*dx+dy*dy<=kSlop*kSlop then
P.choose(press.n,press.map)
P.reveal=true
tlom.sound("ButtonA")
big_map.show_column(ADDON)
end
press=nil
end
end)
