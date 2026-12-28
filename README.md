# AGC Supervisor 0.5.1 diagnostic only
Keep 0.4 and 0.5 off live servers. This is an unverified isolation build for an empty test server. The previous client loaded the model and reported four seats but failed during spawn. Both dumps report the same GTA build 3258 access violation. No confirmed root cause.

Stop agc-supervisor. Move the previous resource completely outside resources. Install this folder fresh. Do not merge files. In particular there must be no agcsup_hi.yft or handling.meta in this build. Keep only one resource serving agcsup. Keep your existing Qbox entry if registered. Restart and reconnect.
The base model SHA-1 is f8ae7201fdae4bf48695501b104f2361fdf7cf6b.

Use supregistry in txAdmin. Require automobile. On a private isolated instance with one tester, check a stock /car granger first. Stop if that fails. Check the F8 startup line for 0.5.1 and run /supcheck. Require four seats. Only if you accept the risk of another client crash, try /car agcsup once on that instance. If it fails, stop the resource. Capture the new dump, console and last completed check. Do not change qbx_core timeouts.

This uses only the base YFT with revised hierarchy and extra attachment points. It requests rear plates, uses Granger handling and audio, and temporarily drops emergency behavior, supplemental lighting and the HD model. These variables changed together, so success does not identify which was responsible. No visible plate mesh was added. This is not a production release.
