# Building, rigging and handing over a 3D character

Read this when a 3D character is modelled, rigged or repaired. It does not apply to drawn sprites. Numbers in brackets are those in `references.md`.

## 1. Give animation something early

Hand over a basic rig on a block mesh as soon as proportions are agreed. Animators find the problems you cannot see, and prefer speed to features. What they ask for first is a switch between IK and FK, and between spaces [26]. Expect joint positions to take several passes.

## 2. Block out

- Large shapes, proportions and outline only, checked from a distance. Include the thick clothing layers, belts and the gaps between them, because they change the outline [20].
- Look at the back. References often lack it [20].
- Break symmetry with one piece on a single shoulder or hip, unless the character must mirror [20].

## 3. Joints and rest pose

- Rest pose: scale 1, rotation 0. The middle joint of a limb moves along one axis and bends on one axis [26].
- **Anatomy is a start, not the answer.** A realistic collarbone position stretched the shoulder. Moving the joint back fixed it with no extra joints [26]. Move a joint before you add one.
- Share skeletons. *Just Cause 3* used two: the hero, and everyone else [26].
- Share topology too. With one head mesh, weights are painted once and copied, then corrected at the eyelids and lips [26].

## 4. Low mesh and bake

- The low mesh follows the outline of the high one. Spend edges where the body bends and save them where it does not [20].
- Look at the bake from several angles before texturing [20].
- Settle lightness and roughness first, then colour [20].

## 5. Changing a skeleton after skinning

1. Export the weights to a file.
2. Unbind the mesh.
3. Change the skeleton.
4. Bind again and import the weights.

Do not use the tool's "add influence" shortcut. The stored rest pose may then differ from the pose you bound in [26]. Afterwards, repeat the extreme poses on every mesh that shares the skeleton.

## 6. Rig quality

- Plays at 30 frames a second or more in the animation tool [26]
- Block, low and full mesh can be switched. The block mesh serves for judging the outline [26]
- Channels animators should not touch are locked, but never move and rotate on controls they use [26]
- Names say side and part in one fixed pattern [26]
- Every change has a note saying what moved and which clips to check [26]

## 7. Hand over

Rig file, block and final mesh, joint list with sides, pictures of extreme poses, known limits, and the note for the last change. `animation` should be able to start without a question.
