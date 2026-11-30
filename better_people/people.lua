local ADDON,P=...
P.db=addons.use("legendary_db")
P.chosen,P.chosen_map=nil,nil
function P.choose(n,map)
P.chosen,P.chosen_map=n,map
end
local store=saved.open(ADDON)
local kDefaults={
big=true,
minimap=false,
talkers=true,
}
P.settings=store and store:get("settings",nil)or nil
if type(P.settings)~="table"then P.settings={}end
for key,value in pairs(kDefaults)do
if type(P.settings[key])~=type(value)then P.settings[key]=value end
end
local cache,cache_language={},nil
function P.save()
if store then store:set("settings",P.settings)end
cache={}
end
local kServiceItem={
["Teleports"]="scroll-of-town-portal",
["Teleport"]="scroll-of-town-portal",
["Repairs"]="armour-repair-oil",
["Disassembling"]="epic-essence",
}
local kTeaching={["Teaches crafting"]=true,["Weapon crafting"]=true}
function P.image_of(id)
local preview=items.preview(id)
if preview.image then return preview.image end
local it=P.db.item(id)
return it and it.image or nil
end
local function has_picture(id)
local it=P.db.item(id)
return it~=nil and(it.image or 0)>0
end
local function icon_for(person)
local count,first,order={},{},{}
for _,id in ipairs(person.sells)do
local it=P.db.item(id)
if it and has_picture(id)then
local kind=it.kind or 0
if not count[kind]then
count[kind],first[kind]=0,id
order[#order+1]=kind
end
count[kind]=count[kind]+1
end
end
local best=nil
for _,kind in ipairs(order)do
if not best or count[kind]>count[best]then best=kind end
end
if best then return first[best]end
for _,service in ipairs(person.services)do
local id=kServiceItem[service]
if id and has_picture(id)then return id end
if kTeaching[service]then
for _,recipe in ipairs(person.teaches)do
if has_picture(recipe)then return recipe end
end
end
end
return nil
end
local function rank_of(person)
if#person.sells>0 then return 1 end
if#person.services>0 then return 2 end
return 3
end
function P.on(map)
if not P.db or map==nil then return{}end
local language=(locale.current()or{}).language
if language~=cache_language then cache,cache_language={},language end
local have=cache[map]
if have then return have end
have={}
for _,n in ipairs(P.db.npcs_on(map))do
local person=P.db.npc(n)
local rank=rank_of(person)
if rank<3 or P.settings.talkers then
have[#have+1]={n=n,person=person,icon=icon_for(person),rank=rank,
name=P.db.npc_name(n)}
end
end
table.sort(have,function(a,b)
if a.rank~=b.rank then return a.rank<b.rank end
if a.name~=b.name then return a.name<b.name end
return a.n<b.n
end)
cache[map]=have
return have
end
function P.chosen_on(map)
if P.chosen==nil or P.chosen_map~=map then return nil end
for _,entry in ipairs(P.on(map))do
if entry.n==P.chosen then return entry end
end
return nil
end
function P.join(words)
local out=words[1]or""
for i=2,#words do out=L("{a}, {b}",{a=out,b=words[i]})end
return out
end
function P.service_words(person)
local out={}
for i,service in ipairs(person.services)do out[i]=L(service)end
return out
end
function P.kind_word(kind)
local number=item_kind and item_kind[kind]
local word=number and tooltip.kind_name and tooltip.kind_name(number)
if word and word~=""then return word end
return kind
end
function P.label(entry)
local services=P.service_words(entry.person)
if#services==0 then return entry.name end
return L("{name} - {services}",{name=entry.name,services=P.join(services)})
end
function P.draw_icon(entry,cx,cy,size)
local alpha=entry.person.phased and 0.55 or 1
local image=entry.icon and P.image_of(entry.icon)
local library=image and items.picture(image)
local found=library and art.size(library,image)
if found and found.ready then
local x,y=math.floor(cx-size/2),math.floor(cy-size/2)
art.halo(library,image,x,y,theme.black,{fit=size,a=alpha})
art.draw(library,image,x,y,{fit=size,a=alpha})
return
end
local r=math.max(2,math.floor(size/4))
art.circle(cx,cy,r+1,{0,0,0,0.8*alpha})
local c=theme.primary
art.circle(cx,cy,r,{c[1],c[2],c[3],alpha})
end
function P.ring(cx,cy,size)
local pulse=(math.sin(tlom.now()/180)+1)/2
local r=math.floor(size/2+3+pulse*3)
local colour={1,1,0.4,0.6+0.4*pulse}
for _,t in ipairs({0,1})do
local s=r+t
art.rect(cx-s,cy-s,s*2,1,colour)
art.rect(cx-s,cy+s,s*2+1,1,colour)
art.rect(cx-s,cy-s,1,s*2,colour)
art.rect(cx+s,cy-s,1,s*2,colour)
end
end
