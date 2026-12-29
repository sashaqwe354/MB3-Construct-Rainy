# MB3D 3.0 QA
- LuaJIT: 26/26 final offline checks (8 syntax, 9 selection/token, 9 fixed roof).
- Live: Ran Construct Rainy; ran Construct but drawn in paint through the revised menu chooser and verified the owner/ready token.
- The live Paint report matches the authored Rainy camera and pelvis coordinates exactly. No random spawn-area placement.
- Base, Rainy, Twilight and Paint installed BSP geometry has the same 2848-unit roof surface at the authored coordinates.
- A failed earlier client scene returned to the ordinary menu without a crash.
- Not every Construct remaster or player model has been live checked. Unknown remasters must match the rooftop; otherwise they fall back to the stock menu.
- Loader.zip contains only garrysmod menu/config files and README, no installer or executable. Previous releases are retained in Git history.