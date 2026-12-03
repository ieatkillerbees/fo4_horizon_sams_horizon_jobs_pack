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

## Vendors (without WSFW these are all regular food & drink vendors :()

- Baker: baked goods and other fancy foods at higher tiers.
- Butcher: raw meat and fish, scraps and salt. Higher tiers offer higher-level meats.
- Fishmonger: raw meat and fish. Higher tiers offer raw and prepared high-level fish/shellfish meats.
- Grocer: sells crops, fruit and vegetables, and prewar food

Fish carry the same raw-meat keyword as meat, so the Butcher and Fishmonger buy the same
goods but they differ in what they sell.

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
- **Settlement Menu Manager:** cadpnq
- **Workshop Framework:** kinggath
