# Black Figure — Roblox experience scripts

A creator-controlled, server-validated scare-effect demo for your own Roblox experience.

## Files
- `BlackFigure.client.lua` — admin target picker and the recipient-side figure/message overlay.
- `BlackFigure.server.lua` — validates the sender and relays the effect only to selected online players.
- `black-figure-preview.svg` — visual reference.

## Install (Roblox Studio)
1. Add `BlackFigure.server.lua` as a **Script** under `ServerScriptService`.
2. Add `BlackFigure.client.lua` as a **LocalScript** under `StarterPlayer > StarterPlayerScripts`.
3. Publish and test with multiple players using Roblox Studio's **Test** tab.

## Use
The experience creator can open the BLACK FIGURE panel, select one or more players, set a duration (1–15 seconds), then press SHOW FIGURE or HIDE. Only selected players receive the overlay and “I SEE YOU...” message.

For group-owned experiences, add trusted Roblox UserIds to `ADMIN_USER_IDS` in **both** Lua scripts. Do not put admin checks only in the LocalScript: the server validates every request.

This is for an experience you own or are authorized to edit. It is not a Delta/executor script and cannot force UI into unrelated games.
