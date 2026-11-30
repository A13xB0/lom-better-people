# Better People for Legendary Mir

TLOM's **People on the Map** (the catalogue addon `map_people` 1.0.0, imported unchanged in the
first commit), plus a filter for **what each person deals in**.

Open the big map's **People** tab (`/people`). A bar at the top says what you're filtering for
("Deals in: anything"); **Filter** opens ticks for everything traded on that map, goods first
(Book, Armour, Weapon, Helmet...) and then services (Repairs, Teleports, Refining...). Tick
Book, or Armour, or several, and only the people who deal in them are shown, both on the big
map (and the minimap, if that's on) and in the list, where the right-hand word becomes what
they matched. **Clear** shows everyone again. A tick can also count what a shop **buys back**.
Ticks are remembered, and one ticked on another map stays in the list.

Everything else is as People on the Map does it: pictures of what they deal in on the map, the
list beside the quests, a click for their shelf (sells, buys back, teaches) and Walk there.

## Replacing People on the Map

The two would draw everyone twice, so the first time Better People runs it switches
`map_people` off (`tlom.set_addon`) and reloads the interface once, with a line in chat saying
so. It remembers doing it: switch People on the Map back on in the Addons tab and it's left on.

## Install

```sh
./install.sh             # then /reload in the game
lua5.4 test/sim.lua better_people
```
