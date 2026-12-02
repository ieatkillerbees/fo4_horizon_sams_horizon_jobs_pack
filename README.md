# Sam's Horizon Jobs Pack

Adds ten themed settler jobs and a coordinated set of vanilla-art workshop props to
Horizon 1.9.4d. Four of the jobs are food vendors that buy and sell only their own goods.

## Requirements

- Fallout 4 with all DLC (the Fishmonger and Butcher mats use Far Harbor props)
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
| Baker | Trader/vendor | Baker vendor mat (flour sacks, bread box, sweet roll, eggs, milk) | Prewar shirt and slacks, chef's hat |
| Butcher | Trader/vendor | Butcher Shop vendor mat (scale, cutting board, meat) | Utility coveralls, newsboy cap |
| Fishmonger | Trader/vendor | Fish Market vendor mat (fish scale, cutting board, fish) | Fisherman's overalls and hat |
| Grocer | Trader/vendor | Grocery Stand vendor mat (cash register, shopping basket) | Prewar shirt and slacks, newsboy cap |

All outfits are settler-only. The Entertainer jobs use Horizon's Entertainer cap, production
and rank progression; the Undertaker provides Sanitation when assigned. The Undertaker is
limited to one per settlement. Scrap existing Undertaker stations before updating, then rebuild
and assign them afterward.

### Vendor mats

The four vendors are vendor mats, like Horizon's own Vendor Mats (Basic): a floor mat the
vendor stands on, placed in front of any counter. They use Horizon's bar-mat recipe and
behaviour, with job-themed props, outfit and stock.

- **Requires:** Leadership 20 and Trading 20. Mats are listed but locked until both are met.
- **Limit:** 2 per settlement.
- **Cost:** 14 steel, 22 wood, 6 cloth, 5 kitchen tools, 10 kitchen tableware, 1 vendor contract.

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

The workshop menu offers whichever mat variant matches the current game: the custom vendor
with Workshop Framework, the bar vendor without. A quest checks for Workshop Framework on
every load. Mats already built keep their vendor type until they are rebuilt.

## Workshop menu

Job stations and vendor mats are in their Horizon job menus:

- **Architect > Entertainment > Jobs - Entertainer (Missions):** Preacher, Church of Atom
  Preacher, Schoolteacher, Barber, Journalist
- **Architect > Trading and Vendors (Trading Market) > Vendor Mats (Basic):** Baker, Butcher,
  Fishmonger, Grocer
- **Architect > Water and Town Services > Maintenance and Services:** Undertaker

**Architect > Sam's Horizon Jobs Pack** (installed by SMM) has one submenu per job, each split
in two:

- **Vendors** (Baker, Butcher, Fishmonger, Grocer) or **Stations** (the other six): the job's
  vendor mat or station and its functional furniture
- **Decor:** the job's props, 383 recipes in all (Baker 19, Barber 9, Butcher 18, Church of
  Atom Preacher 44, Fishmonger 101, Grocer 53, Journalist 9, Preacher 13, Schoolteacher 51,
  Undertaker 66)

Functional furniture props keep their vanilla animation/interaction with the Architect
workshop script attached. Static props are workshop-built decorations.

## Installation

Install and enable `Z_Horizon_Sams_Horizon_Jobs_Pack_Addon.esp` with
`Z_Horizon_Sams_Horizon_Jobs_Pack_Addon - Main.ba2` (meshes and scripts), which loads with the
plugin. It is a light `.esp`: place it after `Z_Horizon.esp`.

## Credits

- **Horizon / Architect:** Zawinul
- **Settlement Menu Manager / Workshop Framework:** kinggath
