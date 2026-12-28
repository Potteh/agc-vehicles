# SASP Supervisor S-01 | v0.6.0 staging
VVS CyberTruckV base, AGC police conversion. Retain the original creator credit. The civilian model was confirmed working on Qbox. The police version still requires in-game validation.

![Studio approximation of both sides](preview.jpg)

## Installation on Linux
Clone the sasp-vvs branch into a fresh agc-sasp folder. Run `sh assemble.sh` inside that folder before starting it. All three files must pass the checksum test. On later updates use `git pull --ff-only && sh assemble.sh` with the resource stopped.

- Keep the older agc-supervisor and any other resources serving agcsup disabled. The civilian CyberTruckV can stay installed under its own name.
- If agcsup is already listed as automobile in qbx_core/shared/vehicles.lua, keep that entry. Otherwise use QBOX.txt once.
- On a staging server start agc-sasp after qbx_core. Run supregistry in the server console. Check for Registry OK. Run /supcheck in chat and confirm four seats. Neither check spawns the vehicle.
- With only the tester connected, use /car agcsup. Check doors, interior view, vehicle paint, steering, braking and the stock siren control. Check light pulses at night. Stop agc-sasp if spawning fails. Do not reactivate the older crashing builds.

## Scope
Uses the donor skeleton, physics and driving parameters. A skinned layer adds the SASP patch, lettering, tan upper panels, roof bar, auxiliary lights and push bar. The push bar is cosmetic. Lighting uses the normal siren state and local light effects. No custom siren audio or police computer is included. Paint is configured black by default. Garage paint overrides may change it. The preview uses the mesh with approximate studio materials. The assembly script does not install server configuration or edit Qbox.
