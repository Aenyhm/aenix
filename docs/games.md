# Games

The config sets what applies to every game, through MangoHud (`modules/system/gaming.nix`): vsync forced on, and a frame rate cap 3 under the refresh rate, so that VRR shows each frame as it comes. Each game still has its own options, which no config reaches. The values below follow Blur Busters' G-SYNC 101, which measured the input lag of each combination.

| Game option | Value | Why |
|---|---|---|
| Display mode | Fullscreen, or Borderless in a DirectX 12 game | the compositor then hands the game's frames straight to the screen |
| Vertical Sync, V-SYNC, Double or Triple Buffer | off | MangoHud already forces vsync. A game's own can add a queue of frames, and the lag that comes with it |
| Frame rate limit | 3 under the refresh rate, as MangoHud's cap | Blur Busters puts the game's own limiter first. MangoHud's cap then never engages |
| NVIDIA Reflex | On, not On + Boost | when the GPU cannot reach the cap, it stops the CPU from preparing frames ahead. Boost keeps the GPU clocks up, and the heat with them |
