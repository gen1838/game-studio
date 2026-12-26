# Skerry Light: the Harbour at Grayle

A walking game about photographing places people have left. The players who love it are photographers, so
light, rock, plants and weather have to be true to the place and the date.

## The place
Grayle is an island at 61 degrees north. The scene is set at noon on 21 December.
The rock is red sandstone. Its beds dip gently to the east across the whole island.
The wind blows from the south-west almost all year.
Heights are in metres above the tide datum. Low water is 0.3 and high water is 2.1.
The jetty deck is at 2.4. The house terrace is at 6.9.

## The story
Everyone says the harbour has been empty since the storm eight winters ago. The keeper is still here.
Players should start to suspect it on the way to the door, from three things: a lit window, chimney smoke
and a swept doorstep. The lit window is the first of the three, and it is seen on the walk from the jetty.
The lighthouse is the landmark. It is first seen from the jetty, 180 m away.

## The camera
The walking camera always faces north, looks slightly down and follows directly behind the player.
At 1080 lines, one metre at a distance of d metres covers 1484 / d pixels on screen.
`nearest_camera_m` in the kit is the closest the photo camera can get to each piece.

## House rules
1. After fog, a landmark differs from the sky behind it by at least 0.15 in value. Values run from 0 to 1.
2. The modelled land ends 260 m from the nearest point of the path. No more than 5% of its own colour may be
   left there, or players see the edge.
3. Fog leaves e^(-density x (distance - start)) of an object's own value. The rest is the fog value.
   Nothing changes nearer than `start_m`.
4. In the greyscale view, a hazard differs from the surface it lies on by at least 3 steps, and a path
   differs from the ground beside it by at least 2.
5. A texture has at least half a texel for each screen pixel at the nearest camera distance.
6. The walker can step up 0.25 m at most.
7. Budget for the busiest view: 500 draw calls and 1,200,000 triangles. Each material on each object is one
   draw call. An instanced piece counts as one object however many are placed. A piece that casts a shadow is
   drawn twice, for both counts.

## The ferry crossing
The way to the island is a side-on 2D scene. The screen is 1920 x 1080 and the camera travels 6400 px to the
right. A layer moves by its factor times the camera travel. The player steers between ice floes.
