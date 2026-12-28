# AGC Supervisor S-01 v0.4.0
Experimental FiveM add-on. Test on a staging server first. No framework dependency.
Extract agc-supervisor into resources, add `ensure agc-supervisor` to server.cfg and restart.
Run /supcheck in chat. This requests the model without creating an entity. Look in F8 for the result.
Spawn agcsup through your existing admin vehicle menu. No public spawn command is added.

## Test checklist
- Confirm all four wheels, markings, ride height, steering, braking and curb clearance.
- Check all four seats, door entry and exit, interior view, and distant rendering.
- Toggle the normal emergency siren. Confirm the red and blue light pulses from a second client. The client script draws supplemental light effects. No custom siren audio is bundled.
- Check resource conflicts with other emergency lighting scripts and siren preset 1.
- If streaming fails, stop agc-supervisor, collect F8 and server logs and note your game build. Despawn test vehicles before stopping the resource.

## Scope
SASP S-01 uses a black body, sand roof and gold lettering. Both front door seals sample the supplied logo in the agcpaint texture atlas. Replace both YFTs and the YTD together. The windows use one-sided faces. Wheels use a single front-left mesh and four bone locations. Collision is a single body box. Separate breakable glass, articulated damage, custom door physics, functional dispatch computer and dashboard instruments are not included. The Blender preview animation is not embedded in the game files.
CodeWalker reloaded both YFT files and YTD. Checked 22 bones, mesh indices, 27,084 base and 56,150 high-detail triangles, collision box, XML syntax and Lua compilation. These checks do not certify game compatibility. No FiveM runtime test was available.
