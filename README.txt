CyberTruckV by VVS | private baseline for Qbox
Run sh assemble.sh from this folder before starting the resource. It joins the model parts and verifies all three stream files.
Keep agc-supervisor stopped. Only one copy of CyberTruckV should be active.
The original stream assets, handling, variations, names.lua and vehicles.meta are unchanged.
The manifest now references only supplied files. The added registry check never spawns a vehicle.
This baseline contains the civilian truck. It has no SASP skin or police scripts.

Use only on an isolated test server. Back up qbx_core/shared/vehicles.lua.
If cybertruckv is missing, add the following inside the existing vehicle table.
The price is a placeholder. Keep it out of public dealerships.

cybertruckv = {
    name = 'Cybertruck',
    brand = 'Tesla',
    model = 'cybertruckv',
    price = 95000,
    category = 'offroad',
    type = 'automobile',
    hash = `cybertruckv`,
},

Place CyberTruckV in resources. Add ensure CyberTruckV after qbx_core.
Restart the staging server. Run ctregistry in the server console.
Only after Registry OK, use /car cybertruckv with a single tester.
Confirm that the driver enters, the truck drives, and doors and wheels work.
If it crashes, stop CyberTruckV. Do not repeatedly spawn it.
To remove, disable the ensure line and revert only the new registry entry.
