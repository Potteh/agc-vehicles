# SASP Supervisor v0.5.0 | Staging only
The previous release crashed a build 3258 client on spawn. This candidate has not run in GTA. Do not put it on a public server yet.

1. Stop agc-supervisor. Move the old folder outside resources. Install this folder as agc-supervisor. Avoid duplicate agcsup models. Apply QBOX.txt manually. Keep ensure agc-supervisor after qbx_core. Restart the staging server and reconnect with one tester.
2. In txAdmin's server console run supregistry. Stop if the automobile check fails. No entity is created.
3. Run /supcheck in chat. This streams the model without spawning. Stop if it fails or reports an unexpected seat count (expected 4).
4. Only on the isolated server, with no other players connected, try /car agcsup once. If it crashes, stop the resource and save the new crash ZIP, the last successful step, and the server console output. Do not keep retrying. If successful, check all wheels, seats, doors, steering, brakes and siren before any further rollout.
5. Rollback by stopping the resource, disabling its ensure line and reverting just the added vehicle entry. Leave the crashing version disabled.

Changes: four wheel physics groups, disc bounds, wheel drawable moved to left front physics child, revised physics limits and damping. Both YFTs round-tripped through CodeWalker. The stock Qbox registry is separate from vehicles.meta. Only the startup check runs automatically. Body collision remains approximate. No runtime crash fix has been confirmed.
