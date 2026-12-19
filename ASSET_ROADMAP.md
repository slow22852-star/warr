# REAL WAR — art asset roadmap

This repository is being built in stages. The first import targets are non-functional visual assets for the environment and character presentation.

## Sources reviewed

- **Poly Haven** — CC0 models, PBR textures and HDRIs. Its license page explicitly permits commercial use, redistribution and modification without attribution. Source: https://polyhaven.com/license
- **Quaternius** — game-ready character and environment packs; the exact license is listed on each pack page and included in its download. Packs may use CC0 or QAL, so check the individual pack before importing. Source: https://quaternius.com/faq.html
- **Kenney** — useful stylized environment props; verify the exact pack's current license page and preserve its license file.

## Integration rules

1. Prefer GLB/glTF for Godot.
2. Keep original archive and license notice.
3. Import only visual assets appropriate for a fictional game.
4. Use LODs and reduced texture sizes for Android.
5. Keep original materials where possible; create mobile material variants when needed.
6. Do not mark an asset integrated until the project imports it and the scene has been checked.

## Art milestones

- Environment: trees, rocks, grass, terrain materials, modular structures.
- Character presentation: generic humanoid character model, team color accessories and idle/walk animations.
- Non-functional props: generic decorative vehicles and observation-device props.
- Audio: ambient wind, forest, footsteps and UI sounds from clearly licensed sources.
