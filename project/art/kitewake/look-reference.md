# Reference for the new look: Zelda: Breath of the Wild

We take principles, never Nintendo's models, textures, symbols or designs.

Known, with how sure we are:

| What | Source | Trust |
|---|---|---|
| The picture is built in layers: near, middle, far, and "time and space", to make the air felt | CEDEC 2017, session of the art and technical directors (session description) | Developers |
| Background: ordinary 3D shading with smooth textures. People, items, monsters, animals: sharp toon shading, so that they are easy to find; attributed to producer Aonuma | Namuwiki (Japanese), seen as a search summary | Second hand |
| No outlines, two tones on characters, soft gradients, hand-painted textures, bloom | Style guides | Second hand |
| Simple textures, simplified models and textures far away | Texture case study | Second hand |
| Fog takes the light of the sun and is not volumetric; Mie scattering | Forum analysis, Zelda wiki | Observers |
| Light probes for bounced light, screen-space ambient occlusion | Forum analysis | Observers |
| Rim light only on lit sides, highlights broken into dabs, shading edge hard | Public recreation in Unity (ciro-unity/BotW-ToonShader) | A fan's rebuild |

Not found: the content of the CEDEC session itself.

Our engine (Godot, Compatibility renderer), after its manual: glow, fog with sun scatter and aerial perspective, colour adjustment, full-screen passes and, since 4.6, a simple ambient occlusion (radius and strength only) are supported. Volumetric fog, SDFGI, SSIL, screen-space reflections and compositor effects are not.
