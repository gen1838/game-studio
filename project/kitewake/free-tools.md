# Free tools and resources: what helps Kitewake

By the studio lead, 29 December 2026, after the owner's link to a video by CG Vortex about TreeGen Studio. The video itself could not be played from the cloud; its title, chapters and description were read, and the tool was run from its source.

## Rules

- Only licences that allow a paid game: MIT, Apache, BSD, CC0. No "non-commercial", no unclear licence, no ripped files. Read the licence at the source, not on a list.
- Every outside file goes into `project/assets.md` with source, licence and what was changed; the licence text goes into the game's credits.
- Nothing goes in as it comes: it gets our shapes, palette and shader (D44, D45), our budgets, and a reason to be there (D27).
- Programs on the owner's PC only after the owner's yes. The tools below run in the cloud.

## Use now

| Tool | Licence | For | Limits measured or read here |
|---|---|---|---|
| [TreeGen Studio](https://github.com/SamG-Coder/ProcThreeTree) 2.31 | MIT, plants made with it included | Props: trunks and branches of trees, ivy on walls, far pictures of trees | Scots pine 144,416 triangles as it comes; at the lowest step tried (0.01) 4,226 to 6,442. Our tree has 592, the far one 48. Its Godot add-on is tested in Forward+; we use Compatibility. A name it does not know silently gives an English oak. Tried 29 December for hawthorn, pine and oak, not used: trunks and branches better than ours, but the crowns set on them looked like loaves and were not better; the old trees stay |
| [glTF-Transform](https://github.com/donmccurdy/glTF-Transform) with [meshoptimizer](https://github.com/zeux/meshoptimizer) | MIT | Props, houses, art: simpler far shapes, joining, cleaning GLB files | Not tried yet. Check vertex colours and seams afterwards |

## Only when there is a gap

| Resource | Licence | For | Note |
|---|---|---|---|
| Poly Haven, ambientCG | CC0 by their pages as search results quote them | Bark, stone and cloth as reference or base for painting | Photographs; never straight into the painted look. Sites closed from the cloud |
| Kenney, Quaternius | CC0, same | Stand-ins for tests | Recognisable, another style: not in the finished game |
| [Material Maker](https://github.com/RodZill4/material-maker) | MIT | Art: painted textures | Our own `textures.py` already does this |

## Not for us

- [EZ-Tree](https://github.com/dgreenheck/ez-tree) (MIT): 3,616 to 22,566 triangles for its trees, less choice than TreeGen.
- [Terrain3D](https://github.com/TokisanGames/Terrain3D) (MIT): for wide landscapes from a height map; our islands have undersides and overhangs.
- Scatter add-ons for Godot (ProtonScatter, Spatial Gardener, MultiMesh Scatter, all MIT): for placing by hand in the editor; our islands are planted by script.
- [Modular Tree](https://github.com/MaximeHerpin/modular_tree) (GPL): same job as TreeGen.
