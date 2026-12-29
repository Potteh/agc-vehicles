# SASP Supervisor S-01 | v0.7.2
VVS CyberTruckV base with AGC police conversion. Vehicle assets are unchanged from the working 0.6.0 conversion. Lighting has passed simulated Lua tests and needs a two-client test on FiveM.

The siren and lighting functions now load together in client.lua. Check F8 for the integrated siren startup message.

## Supplemental lighting
In agcsup, tap the driver's horn control (default E) to toggle the scripted siren and lights. /supsiren is the command fallback. Use /suphorn for a short horn blast. You can bind it in FiveM. Other vehicles keep their horn controls.

- /suplights on selects silent supplemental lights. /suplights off stops both added sound and lighting. /suplights auto restores native siren following.
- /supvisuals on restores locally hidden lights. /supstatus reports mode, pattern, saved visibility and native siren status in F8.
- Manual operation uses the stock game siren sound attached to the truck and leaves the electric engine audio intact. The native siren switch and third-party siren scripts are separate. Manual control clears on driver exit. OneSync is required.

 The driver selects a pattern with /suppattern followed by a name, or cycles with /suppattern alone. An optional binding is available in FiveM key bindings under SASP. No key is assigned by default.

| Name | Effect |
|---|---|
| response | Alternating red and blue double pulses on roof, grille and rear |
| pursuit | Alternating roof segments and staggered grille and rear lights |
| scene | Dim steady roof with slow rear alternating pulses |
| rear | Only rear supplemental lamps flash |
| off | Disable the added effects on this vehicle |

The server checks the driver seat and model. The pattern follows the networked vehicle via OneSync state. Normal siren audio and stock lighting are independent. Rear and off only affect the custom lights. /supvisuals toggles all extra SASP effects for the local player and remembers that preference. Flashing lights are enabled by default.

## Updating from v0.6 or v0.7
With the resource stopped, run git pull --ff-only origin sasp-vvs in the existing agc-sasp checkout. Run sha256sum -c SHA256SUMS. If models are missing run sh assemble.sh. Start agc-sasp. No Qbox or server.cfg edits are needed for an existing installation. On a test server, verify two clients see matching patterns, passenger commands are refused, and tapping E again stops both the added lights and sound. The previous working commit is c5da42bda0060c8d88503e9e4f9f7468585e6d3b.

![Studio approximation of both sides](preview.jpg)

## Installation on Linux
Clone the sasp-vvs branch into a fresh agc-sasp folder. Run `sh assemble.sh` inside that folder before starting it. All three files must pass the checksum test. On later updates use `git pull --ff-only && sh assemble.sh` with the resource stopped.

- Keep the older agc-supervisor and any other resources serving agcsup disabled. The civilian CyberTruckV can stay installed under its own name.
- If agcsup is already listed as automobile in qbx_core/shared/vehicles.lua, keep that entry. Otherwise use QBOX.txt once.
- On a staging server start agc-sasp after qbx_core. Run supregistry in the server console. Check for Registry OK. Run /supcheck in chat and confirm four seats. Neither check spawns the vehicle.
- With only the tester connected, use /car agcsup. Check doors, interior view, vehicle paint, steering, braking and the stock siren control. Check light pulses at night. Stop agc-sasp if spawning fails. Do not reactivate the older crashing builds.

## Scope
Uses the donor skeleton, physics and driving parameters. A skinned layer adds the SASP patch, lettering, tan upper panels, roof bar, auxiliary lights and push bar. The push bar is cosmetic. Lighting uses the normal siren state and local light effects. No custom siren audio or police computer is included. Paint is configured black by default. Garage paint overrides may change it. The preview uses the mesh with approximate studio materials. The assembly script does not install server configuration or edit Qbox.
