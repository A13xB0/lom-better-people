local ADDON,P=...
local kGap=8
local kRow=22
local kIcon=18
local kPad=8
local list_scroll,detail_scroll,last_map=0,0,nil
local last_chosen=nil
local function region(x,y,width,height)
art.rect(x,y,width,height,{0,0,0,0.35})
window.art.plain_box(x,y,width,height)
end
local function draw_list(w,x,y,width,height,people,ctx)
region(x,y,width,height)
if#people==0 then
local lines=ui.wrap(P.filter_on()and L("Nobody here deals in what is ticked.")or L("Nobody is known on this map."),width-16)
local at=y+math.floor(height/2)-#lines*theme.line()
for _,line in ipairs(lines)do
art.centred(x,at,width,line,{0.45,0.40,0.28,1})
at=at+theme.line()
end
return
end
local top,room=y+4,height-8
local fits=math.max(1,math.floor(room/kRow))
if mouse.over(x,top,width,room,w.id)then
local turn=tlom.wheel()
if turn~=0 then list_scroll=list_scroll-(turn>0 and 1 or-1)end
end
list_scroll=math.max(0,math.min(list_scroll,#people-fits))
if#people>fits then
width=width-ui.scroll_width-2
list_scroll=ui.scrollbar({x=x+width,y=top,height=fits*kRow,
value=list_scroll,rows=#people,visible=fits,owner=w.id})
end
for i=list_scroll+1,math.min(#people,list_scroll+fits)do
local entry=people[i]
local at=top+(i-list_scroll-1)*kRow
if ui.row({x=x+2,y=at,width=width-4,height=kRow,
selected=entry.n==P.chosen and P.chosen_map==ctx.map.id,
index=i,owner=w.id})then
if mouse.clicked_on(x+2,at,width-4,kRow,w.id)then
P.choose(entry.n,ctx.map.id)
ctx.focus(entry.person.x,entry.person.y)
end
end
P.draw_icon(entry,x+6+kIcon/2,at+kRow/2,kIcon)
local services=P.service_words(entry.person)
local matched=P.matched_words(entry.person)
local right=matched[1]or services[1]
local right_w=right and(theme.measure(right)+8)or 0
local text_x=x+12+kIcon
local text_y=at+math.floor((kRow-theme.line())/2)
art.text(text_x,text_y,ui.elide(string.upper(entry.name),x+width-8-right_w-text_x),
entry.person.phased and theme.grey or theme.text)
if right then art.right(x,text_y,width-8,right,theme.inactive_tab)end
if mouse.over(x+2,at,width-4,kRow,w.id)and entry.person.phased then
tooltip.show({{entry.name,theme.white},{L("Here only at some points in a story."),theme.grey}})
end
end
end
local function pieces_for(w,entry,width,ctx)
local out={}
local line=theme.line()
local person=entry.person
local function text_lines(text,colour)
for _,l in ipairs(ui.wrap(text,width))do
out[#out+1]={height=line+2,draw=function(x,y)art.text(x,y,l,colour)end}
end
end
local function heading(text)
out[#out+1]={height=line+8,draw=function(x,y)
art.text(x,y+6,text,theme.goldenrod)
end}
end
local function cells(ids)
local size=items.cell_size
local across=math.max(1,math.floor((width+2)/(size+2)))
for from=1,#ids,across do
out[#out+1]={height=size+2,draw=function(x,y)
for i=from,math.min(#ids,from+across-1)do
local cx=x+(i-from)*(size+2)
local item=items.preview(ids[i])
if item.image==nil then
local it=P.db.item(ids[i])
item.image=it and it.image or nil
end
item.name=P.db.item_name(ids[i])
items.cell({x=cx,y=y,item=item,owner=w.id})
end
end}
end
end
out[#out+1]={height=line+4,draw=function(x,y)
local where=L("{x}, {y}",{x=person.x,y=person.y})
local where_w=theme.measure(where)+4
art.text(x,y,ui.elide(string.upper(entry.name),width-where_w),theme.white)
art.right(x,y,width,where,theme.inactive_tab)
end}
local services=P.service_words(person)
if#services>0 then text_lines(P.join(services),theme.text)end
if person.phased then text_lines(L("Here only at some points in a story."),theme.grey)end
if#person.sells>0 then
heading(L("Sells"))
cells(person.sells)
end
if#person.buys>0 then
heading(L("Buys back"))
local words={}
for i,kind in ipairs(person.buys)do words[i]=P.kind_word(kind)end
text_lines(P.join(words),theme.text)
end
if#person.teaches>0 then
heading(L("Teaches"))
cells(person.teaches)
end
if#person.sells==0 and#person.buys==0 and#person.teaches==0 and#services==0 then
text_lines(L("Somebody to talk to."),theme.grey)
end
return out
end
local function draw_detail(w,x,y,width,height,entry,ctx)
region(x,y,width,height)
if not entry then
local lines=ui.wrap(L("Choose somebody to see what they deal in."),width-16)
local at=y+math.floor(height/2)-#lines*theme.line()
for _,line in ipairs(lines)do
art.centred(x,at,width,line,{0.45,0.40,0.28,1})
at=at+theme.line()
end
return
end
if entry.n~=last_chosen then detail_scroll,last_chosen=0,entry.n end
local foot=0
if not ctx.other then
foot=26
local bw=math.min(width-kPad*2,120)
if ui.button({x=x+math.floor((width-bw)/2),y=y+height-foot+2,width=bw,
height=20,text=L("Walk there"),owner=w.id})then
ctx.walk(entry.person.x,entry.person.y)
end
end
local inner_x,inner_w=x+kPad,width-kPad*2
local top,room=y+6,height-10-foot
local pieces=pieces_for(w,entry,inner_w-ui.scroll_width-2,ctx)
local total=0
for _,piece in ipairs(pieces)do total=total+piece.height end
local spare=math.max(0,total-room)
if spare>0 then
if mouse.over(x,top,width,room,w.id)then
local turn=tlom.wheel()
if turn~=0 then detail_scroll=detail_scroll-(turn>0 and 1 or-1)*kRow end
end
detail_scroll=math.max(0,math.min(detail_scroll,spare))
detail_scroll=ui.scrollbar({x=x+width-ui.scroll_width-3,y=top,height=room,
value=detail_scroll,rows=total,visible=room,
owner=w.id})
else
detail_scroll=0
end
art.clip(inner_x,top,inner_w,room,function()
local at=top-detail_scroll
for _,piece in ipairs(pieces)do
if at+piece.height>=top and at<=top+room then piece.draw(inner_x,at,inner_w)end
at=at+piece.height
end
end)
end
local function draw(w,x,y,width,height,ctx)
if not P.db then
region(x,y,width,height)
local at=y+8
for _,line in ipairs(ui.wrap(L("Legendary Guide Data is not loaded. Switch it on in the Addons tab."),
width-16))do
art.text(x+8,at,line,theme.red)
at=at+theme.line()
end
return
end
local map=ctx.map
if not map then return end
if map.id~=last_map then list_scroll,last_map=0,map.id end
local people=P.shown(map.id)
if P.reveal then
P.reveal=nil
for i,entry in ipairs(people)do
if entry.n==P.chosen then
list_scroll=math.max(0,i-3)
break
end
end
end
local stale=P.db.current()==false
local note_h=0
if stale then
local lines=ui.wrap(L("The guide's data is older than this world: somebody may be missing."),width)
note_h=#lines*theme.line()+4
for i,line in ipairs(lines)do
art.text(x,y+(i-1)*theme.line(),line,theme.goldenrod)
end
end
note_h=note_h+P.draw_filter(w,x,y+note_h,width,ctx)
local list_h=math.floor((height-note_h-kGap)*0.42)
draw_list(w,x,y+note_h,width,list_h,people,ctx)
local detail_y=y+note_h+list_h+kGap
draw_detail(w,x,detail_y,width,y+height-detail_y,P.chosen_on(map.id),ctx)
end
if big_map and big_map.column then
big_map.column(ADDON,{title=function()return L("People")end,draw=draw})
else
tlom.log("better_people: this interface's big map takes no columns")
end
