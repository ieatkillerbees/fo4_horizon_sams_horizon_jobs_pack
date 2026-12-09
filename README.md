# Sam's Horizon Jobs Pack

Adds ten themed settler jobs and a coordinated set of vanilla-art workshop props to
Horizon 1.9.4d. Four of the jobs are food vendors that buy and sell only their own goods when Workshop Framework is available (regular degular vendies otherwise).

## Requirements

- Fallout 4 with all DLC (the Fishmonger and Butcher mats use Far Harbor props)
- Horizon 1.9.4d (`Z_Architect.esm` + `Z_Horizon.esp`)
- Settlement Menu Manager is _recommended_ (The job stuff gets its own menu under Architect)
- Workshop Framework is _recommended_ (The four food vendors behave immersively)

## Jobs

- Preacher, adds entertainment to your settlement by preaching the good word(?)
- Church of Atom Preacher, adds entertainment while your settlers await Atom's Holy Division
- Schoolteacher, keeps the kids entertained!
- Barber, adds entertainment because bad haircuts are boring.
- Journalist, entertains your settlers with hardhitting gossip!
- Undertaker, adds sanitation through... obvious means.

## Vendors (without WSFW these are all regular food & drink vendors :())

- Baker: baked goods and other fancy foods at higher tiers.
- Butcher: raw meat and fish, scraps and salt. Higher tiers offer higher-level meats.
- Fishmonger: raw meat and fish. Higher tiers offer raw and prepared high-level fish/shellfish meats.
- Grocer: sells crops, fruit and vegetables, and prewar food

Fish carry the same raw-meat keyword as meat, so the Butcher and Fishmonger buy the same
goods but they differ in what they sell.

### How the vendors work

Each vendor has one buildable mat. Without Workshop Framework it is a standard Horizon bar
vendor. With Workshop Framework it sells its own stock: the basic stock is available as soon as a
settler is assigned, more unlocks at workshop trade level 3, and the rest at level 6. Unlocks
stack, so a fully unlocked vendor sells everything. The trade level is Horizon's own, raised by
its trade upgrades, and a new unlock can take up to a day to appear.

### Known limitations

- With Workshop Framework, vendors also carry some of Horizon's general vendor stock (food,
  drink, chems, clothes, junk) alongside the pack's items.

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

## Schoolroom System (Schoolteacher Job)

The Schoolteacher job is unique among the Entertainer jobs because it manages **child settlers** in addition to the assigned teacher. Here is the current implementation state.

### Teacher Behavior

The teacher uses the **vanilla assigned-work flow**, exactly like every other Horizon job station:

1. **Assignment**: `WorkshopObjectScript.AssignActor()` gives the teacher ownership of the station and its furniture marker, then calls `EvaluatePackage()`.
2. **Station marker**: A chair-sit marker (`AnimFurnChairSitAnims`, offset `0, 2, 0`, rotation `180°`, all entry types) positions the teacher at the desk chair.
3. **Keywords**: The station has `WorkshopLinkWork` as its `AssignedActorLinkKeyword` and carries only the chair-sit keyword (`030BB2`), not the standing-at-table keyword (`139F9E`).
4. **Script linking**: `SHJP_SchoolroomManagerScript.EnsureTeacher()` also sets `WorkshopLinkWork` on the teacher so the vanilla work packages target the station.
5. **No quest alias package**: The `TeacherPackage` alias in `SHJP_Quest_SchoolroomManager` has empty `PackageData: []`, so nothing overrides the vanilla flow.

Result: the teacher walks to the station at work hours through the vanilla work package stack, sits in the chair, and works until off-hours. This matches the Preacher, Barber, Journalist, and Undertaker stations.

### Child Settlers (Sandbox, Optional Sitting)

Child settlers are managed by `SHJP_SchoolroomManagerScript` through a reconciliation loop that runs during school hours (08:00–16:00):

1. **Discovery**: On init / load / workshop changes, the script finds the station, its child desks (via `SchoolroomDeskBases` + `SchoolroomDeskKeyword`), and available child actors in the workshop.
2. **Packages** (all Sandbox template `002CB1`, `Allow Sitting = True`):
   - **Student** (`SHJP_Package_SchoolroomStudent`): Sandbox radius 70 around the desk keyword. Assigned via `StudentPackage` alias.
   - **Fallback** (`SHJP_Package_SchoolroomFallback`): Sandbox radius 150 around the station keyword. Assigned via `StudentFallback` alias when a desk is unavailable.
   - **Travel** (`SHJP_Package_SchoolroomTravel`): Travel package used briefly to move a child to their assigned desk.
3. **Phases**:
   - Phase 1 (Travel): Child receives `Travel` alias, moves to desk.
   - Phase 2 (Seated): Child receives `Student` alias, sandbox idles at desk. Sitting is **opportunistic**: if a valid chair/desk furniture is nearby and the engine chooses the sit animation, the child sits. `OnSit`/`OnGetUp` events track state and extend a 30-second confirmation deadline.
   - Timeout (30 s): If the child hasn't sat or is too far, they move to Fallback.
4. **Desk ownership**: The script tracks per-child desk assignments and releases them on unload / off-hours / timeout.
5. **Logging**: `Papyrus.0.log` shows `SHJP school seating:` and `SHJP school teacher sat:` lines for debugging.

### Current Limitations

- **No guaranteed child sitting**: Children will sit *if* the engine selects a sit animation during sandbox, but there is no Sit package targeting a specific furniture ref (vanilla child-sit packages target explicit refs, not keywords). This is a known engine limitation with keyword-linked furniture.
- **No schedule-based transitions**: Children are in sandbox all day during school hours; there is no recess / lesson / lunch structure.
- **Teacher has no custom animations**: The teacher uses the vanilla work package stack; no unique "teaching" animations are hooked.

### Records Involved

| Type | EditorID | FormKey | Purpose |
|------|----------|---------|---------|
| FURN | `SHJP_Station_Schoolteacher` | `00080B` | Teacher station (chair marker, `WorkshopLinkWork` link keyword) |
| FURN | `SHJP_Furn_Schoolteacher_SchoolDesk` | `00081E` | Child desk (keyword `000B8D`) |
| FURN | `SHJP_Furn_Schoolteacher_SchoolChildDesk` | `000820` | Alternate child desk |
| QUST | `SHJP_Quest_SchoolroomManager` | `000B8C` | Manager quest (aliases, script props) |
| SCPT | `SHJP_SchoolroomManagerScript` | — | Reconciliation, teacher ensure, child phases |
| PACK | `SHJP_Package_SchoolroomStudent` | `000B8E` | Student sandbox |
| PACK | `SHJP_Package_SchoolroomFallback` | `000B91` | Fallback sandbox |
| PACK | `SHJP_Package_SchoolroomTravel` | `000B92` | Travel to desk |

### Debugging

Check `C:\Users\<user>\Documents\My Games\Fallout4\Logs\Script\Papyrus.0.log` for:

```
SHJP school discovery: initialized
SHJP school: teacher=<ref> station=<station> workshop=<ws>
SHJP school seating: travel child=<ref> desk=<desk>
SHJP school seating: sit child=<ref> desk=<desk> sitState=3
SHJP school teacher sat: teacher=<ref> furniture=<station>
```

## Credits

- **Horizon / Architect:** Zawinul
- **Settlement Menu Manager:** cadpnq
- **Workshop Framework:** kinggath
