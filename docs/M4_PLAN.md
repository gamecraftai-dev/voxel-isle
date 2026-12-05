# Module 4 plan (not started in code)
- Edit layer: Dictionary per chunk of block overrides (key = local x,y,z). Unedited chunks use the heightmap mesher; edited chunks use a voxel mesher (culled faces over the 16x16 column). Edits saved per chunk (GDD 11.5).
- Block type list from GDD 11.3 in a data file; atlas up to 1024x1024 (11.4) from the Poly Haven pack.
- Raycast block select (tap), hold to break (tool speed), build mode with ghost preview (7.3), hotbar of 8 slots, floating blocks collapse after 0.5 s (11.5).
- Tests: break/place round trip, mesh rebuild, save/load of edits, hotbar selection, floating-block collapse.
