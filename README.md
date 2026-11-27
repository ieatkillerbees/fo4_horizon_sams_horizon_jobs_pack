# Sam's Horizon Jobs Pack

Adds ten themed settler jobs and a coordinated set of vanilla-art workshop props to
Horizon 1.9.4d. Four of the jobs are food vendors that buy and sell only their own goods.

## Requirements

- Fallout 4 with all DLC
- Horizon 1.9.4d (`Z_Architect.esm` + `Z_Horizon.esp`)
- Settlement Menu Manager is _recommended_ (The job stuff gets its own menu under Architect)
- Workshop Framework is _recommended_ (The four
  food vendors behave immersively)

## Jobs

| Job | Architect family | Station | Outfit |
| --- | --- | --- | --- |
| Preacher | Entertainer | Lectern | Pastor vestments |
| Church of Atom Preacher | Entertainer | Lectern | Child of Atom long rags |
| Schoolteacher | Entertainer | Teaching station | Vault-Tec scientist outfit |
| Barber | Entertainer | Barber station | Work jumpsuit |
| Journalist | Entertainer | Writer's desk | Black suit |
| Undertaker | Sanitation | Sanitation station | Dirty black suit |
| Baker | Trader/vendor | Bakery stall | Prewar shirt and slacks, chef's hat |
| Butcher | Trader/vendor | Butcher Shop (basic food stall) | Utility coveralls, newsboy cap |
| Fishmonger | Trader/vendor | Fish Market (Far Harbor fish scale) | Fisherman's overalls and hat |
| Grocer | Trader/vendor | Grocery Stand (basic food stall) | Prewar shirt and slacks, newsboy cap |

All outfits are settler-only. The Entertainer jobs use Horizon's Entertainer cap, production
and rank progression; the Undertaker uses Sanitation. Every vendor and the Undertaker are
limited to one per settlement.

Vendor stations require Leadership 10, Trading 20 and Workshop: Commerce II, plus:

- **Butcher:** a Hunter (Butcher) job in the settlement
- **Fishmonger:** a Hunter (Fisherman) job, a fishing trap or a fishing station
- **Grocer / Baker:** a farming workbench

## Food vendors

With Workshop Framework, each vendor uses its own faction and stock:

| Vendor | Buys | Sells (by vendor level) |
| --- | --- | --- |
| Butcher | raw meat (including fish) | scraps and salt; brahmin, molerat, radstag; yao guai, deathclaw, radscorpion |
| Fishmonger | raw meat (including fish) | fish; mirelurk and softshell mirelurk; mirelurk queen, mirelurk jerky |
| Grocer | crops, fruit and vegetables, prewar food | crop packs; eggs; prewar packaged food |
| Baker | crops | Fancy Lads, sweet rolls; preserved pie, pizza, pot pie; Buzz Bites, funnel cake |

Fish carry the same raw-meat keyword as meat, so the Butcher and Fishmonger buy the same
goods; they differ in what they sell.

The workshop menu offers whichever station variant matches the current game: the custom
vendor with Workshop Framework, the bar vendor without. A quest checks for Workshop Framework
on every load. Stations already built keep their vendor type until they are rebuilt.

## Workshop menu

Job stations are in their Horizon job menus:

- **Architect > Entertainment > Jobs - Entertainer (Missions):** Preacher, Church of Atom
  Preacher, Schoolteacher, Barber, Journalist
- **Architect > Trading and Vendors:** Baker (Vendor Stalls, Full Sized); Butcher, Fishmonger,
  Grocer (basic vendor stalls)
- **Architect > Water and Town Services > Maintenance and Services:** Undertaker

**Architect > Sam's Horizon Jobs Pack** (installed by SMM) has one category per job with that
job's station and props: 364 decor recipes in all (Baker 15, Barber 9, Butcher 18, Church of
Atom Preacher 44, Fishmonger 101, Grocer 53, Journalist 6, Preacher 12, Schoolteacher 49,
Undertaker 62; a few props appear in two categories).

Functional furniture props keep their vanilla animation/interaction with the Architect
workshop script attached. Static props are workshop-built decorations.

## Installation

Install and enable `Z_Horizon_Sams_Horizon_Jobs_Pack_Addon.esp` with its `Scripts` folder. It
is a light `.esp`: place it after `Z_Horizon.esp`.

## Credits

- **Horizon / Architect:** Zawinul
- **Settlement Menu Manager / Workshop Framework:** kinggath
