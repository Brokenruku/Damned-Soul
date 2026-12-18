# Graphics Pass Realism — Le Marais des Regrets (`scenes/lieu_2_riviere.tscn`)

## Étape 0 — Audit initial

- **Branche** : `graphics-pass-realism` (commit initial `b17b8ef`).
- **Version Godot** : `4.7` (`GL Compatibility`, `project.godot`).
- **Scène racine** : `scenes/MainMenu.tscn`. **Scène ciblée exclusivement** : `scenes/lieu_2_riviere.tscn` (`Marais`, 2560 × 1920).
- **Style visuel détecté** : **Pixel art** (tuiles 32×32 à l'échelle 2, `default_texture_filter=0` Nearest, `snap_2d_transforms_to_pixel=true`, `snap_2d_vertices_to_pixel=true`, sprites de personnages pixel art comme `Mila` 48×32 et `Joueur`).
  - *Adaptation* : MSAA 2D reste désactivé, filtrage Nearest conservé, shaders et post-processing dosés pour préserver la netteté des pixels et la lisibilité du jeu.
- **Inventaire des assets du lieu 2** :
  - `prefabs/environnement/decor_marais.tscn` (`TileSet` `marais.tres` et `cendres.tres`, `arbre_marais.tscn`).
  - `prefabs/environnement/cours_eau_marais.tscn` (rivière et mares `Polygon2D` avec `eau_marais.gdshader`).
  - `prefabs/environnement/pont_marais.tscn`, `barque_marais.tscn`, `sceau_marais.tscn`, `brumes_marais.tscn`.
  - `prefabs/personnages/mila.tscn`, `prefabs/personnages/joueur.tscn` (lanterne `PointLight2D`).
- **Diagnostic du rendu actuel** :
  - Captures avant : `docs/screenshots/marais_avant_depart.png`, `marais_avant_sceau.png`, `marais_avant_mare.png`.
  - Aucun `WorldEnvironment` 2D ni HDR 2D activé.
  - Aucune lumière directionnelle ni `PointLight2D` environnementale (l'eau, le sceau et les souvenirs n'émettent pas de lumière réelle), aucun `LightOccluder2D` sur les arbres morts.
  - `marais.tres` utilise des textures brutes sans `CanvasTexture` (pas de normal map, pas de specular map, pas de roughness).
  - Pas de fog 2D volumétrique, pas de god rays, pas de parallaxe multi-plans avec perspective atmosphérique.
  - Pas de post-processing cinématique dédié sur le lieu 2, ni de réfraction/Fresnel sur l'eau.
- **Plan adapté au style pixel art** :
  1. Pipeline HDR 2D + `WorldEnvironment2D.tscn` (tonemap ACES + Glow dosé).
  2. Éclairage 2D crédible (CanvasModulate nocturne, DirectionalLight2D lunaire avec ombres douces PCF5, PointLight2D sur les souvenirs/sceau/mares + lumière fill douce, LightOccluder2D sur les arbres).
  3. Matériaux réactifs (`marais_graphics.tres` local avec `CanvasTexture` : normal map procédurale douce, specular map et roughness).
  4. Atmosphère & profondeur (fog 2D animé, god rays lunaires, parallaxe multi-plans `Parallax2D` avec perspective atmosphérique et léger flou lointain).
  5. Post-processing cinématique (`cinematic_pp.gdshader` : vignette, grain, aberration chromatique légère, color grading 3-way lift/gamma/gain, distorsion très subtile).
  6. Shaders réalistes par matériau (`water_realistic.gdshader` avec réfraction écran, vagues croisées et Fresnel ; `foliage_sway.gdshader` ; `skin_sss_2d.gdshader` sur Mila ; `metal_pbr_2d.gdshader`).
  7. Feedback & juice (`outline.gdshader` sur Mila et les souvenirs, `glow_aura.gdshader` sur le sceau, `HitFlash.gd`).
  8. Caméra cinématique (smoothing, drag, micro-parallaxe souris, `shake` pondéré, `zoom_punch`, `focus_on`).
  9. Particules & FX (`AmbientParticles.tscn` avec poussières/spores et luciole `PointLight2D`).
  10. Organisation propre des couches (`CanvasLayer` ordonnés : GodRays 40, Fog 50, HUD 90, PostProcess 100, Dialogue 110, Transition 120).

## Étape 1 — Pipeline HDR 2D + tonemap ACES

- `project.godot` : `viewport/hdr_2d=true`, `anti_aliasing/quality/msaa_2d=0` (pixel art), `default_clear_color=Color(0.045, 0.055, 0.085, 1)`, filtrage Nearest et snapping pixel conservés.
- `scenes/effects/WorldEnvironment2D.tscn` : `WorldEnvironment` en mode `Canvas` (`background_mode = 3`), `tonemap_mode = 3` (ACES), `tonemap_exposure = 1.05`, `tonemap_white = 6.0`, `glow_enabled = true` (intensité `0.45`, bloom `0.12`, seuil `0.95` pour un glow HDR maîtrisé sans écraser les pixels), ajustements contraste `1.06` / saturation `0.95`.
- Instancié uniquement dans `scenes/lieu_2_riviere.tscn`.

## Étape 2 — Éclairage 2D physiquement crédible

- `assets/lights/light_radial_soft.png` : gradient radial gaussien doux (256×256) généré procéduralement.
- `prefabs/eclairage/marais_graphics.tscn` / `.gd` :
  - `CanvasModulate` local réglé sur `Color(0.24, 0.27, 0.36, 1)` (nuit humide du marais).
  - `DirectionalLight2D` lunaire (`#C8D8FF`, `energy = 0.42`, `shadow_enabled = true`, `shadow_color = Color(0.165, 0.227, 0.353, 0.58)`, `PCF5`, `shadow_filter_smooth = 2.5`).
  - `PointLight2D` dédiées avec températures de couleur crédibles : Sceau violet (`#AD80FF`, `1.25`), Ruban doré (`#FFD685`, `1.05`), Voix spectrale (`#73EBB8`, `1.05`), Mila (`#B8E0FF`, `0.85`), Sortie vers les Marches (`#FFE4B5`, `1.15`), miasmes sur la rivière (`0.55`).
  - `FillDouce` (`energy = 0.22`, sans ombre) pour éviter les noirs purs.
  - `LightOccluder2D` générés automatiquement sur chaque arbre mort (`StaticBody2D`) de `DecorMarais` et sur `BarqueAbandonnee`.

## Étape 3 — Matériaux PBR-like sur les tilesets

- `assets/tilesets/marais/rocks_normal.png`, `rocks_specular.png`, `caves_specular.png` : générés procéduralement à partir des luminances de `Tileset_Mountain3-Rocks.png` et `Caves.png` (normal map douce à force `1.8` pour préserver le style pixel art).
- `assets/tilesets/marais_graphics.tres` : copie locale dédiée au Marais, avec `CanvasTexture` (`diffuse_texture`, `normal_texture`, `specular_texture`, `specular_color`, `specular_shininess` `0.35` sur roche et `0.55` sur vase/boue humide).
- `prefabs/environnement/decor_marais.tscn` : basculé sur `marais_graphics.tres` (aucun autre lieu affecté ; `marais.tres` reste intact).

## Étape 4 — Atmosphère et profondeur (fog 2D, god rays, parallaxe)

- `shaders/atmosphere/fog_2d.gdshader` : brouillard FBM animé en espace écran (`density = 0.20`, `speed = 0.08`, teinte marécageuse `Color(0.18, 0.34, 0.34)`), sur `CanvasLayer` (`layer = 50`).
- `shaders/atmosphere/god_rays.gdshader` : rayons lunaires radiaux (`light_position = (0.2, 0.1)`, `intensity = 0.16`, `decay = 0.94`), sur `CanvasLayer` (`layer = 40`).
- `shaders/post/blur.gdshader` : flou gaussien disponible pour les couches lointaines.
- `prefabs/environnement/marais_profondeur.tscn` : 4 plans `Parallax2D` (`0.12`, `0.30`, `0.60`, `1.25`) avec perspective atmosphérique (fond désaturé bleuté, avant-plan subtil). Instancié dans `scenes/lieu_2_riviere.tscn`.

## Étape 5 — Post-processing cinématique

- `shaders/post/cinematic_pp.gdshader` : vignette (`0.30`), grain filmique (`0.025`), aberration chromatique (`0.0012`), distorsion de lentille (`0.008`), netteté (`0.08`) et colorimétrie 3-way (lift bleu-vert froid, gain lunaire chaud).
- `shaders/post/depth_of_field_2d.gdshader` : flou de profondeur de champ 2D réutilisable.
- `scenes/effects/CinematicPostProcess.tscn` (`CanvasLayer` `layer = 100`) instancié dans `scenes/lieu_2_riviere.tscn`.
- Le HUD local (`CadreLieu/Interface`) et `Dialogue` passent temporairement au `layer = 110`, `Transition` au `layer = 120`, puis sont restaurés à la sortie du Marais pour garantir la lisibilité du texte.

## Étape 6 — Shaders réalistes par matériau

- `shaders/materials/water_realistic.gdshader` : réfraction de l'écran, vagues croisées, reflet miroir atténué, Fresnel et reflet spéculaire lunaire. Appliqué dans `prefabs/environnement/cours_eau_marais.tscn` sur la rivière et les deux mares.
- `shaders/materials/foliage_sway.gdshader` : oscillation sinusoïdale basée sur la position monde et `seed` par instance.
- `shaders/materials/metal_pbr_2d.gdshader` : shader métallique avec anisotropie.
- `shaders/materials/skin_sss_2d.gdshader` : subsurface scattering simulé dans les zones d'ombre des personnages. Appliqué localement dans le Marais sur le sprite du joueur.

## Étape 7 — Hit flash, dissolve, outline, aura (feedback & juice)

- `shaders/effects/hit_flash.gdshader`, `dissolve.gdshader`, `outline.gdshader`, `glow_aura.gdshader` et `scripts/utils/HitFlash.gd` (`HitFlashEffects.flash`).
- `prefabs/eclairage/marais_graphics.gd` applique `outline.gdshader` sur `Mila/AnimatedSprite2D`, un contour lumineux sur `Ruban` et `Voix`, et `glow_aura.gdshader` sur les tracés du `SceauAncien`. Aucun ennemi avec signal de mort n'est présent dans ce lieu calme ; `dissolve.gdshader` reste prêt à l'emploi.

## Étape 8 — Caméra cinématique

- `scripts/GameCamera.gd` et `scenes/camera/GameCamera.tscn` : pilote `Joueur/Camera2D` avec `position_smoothing_speed = 6.0`, `drag_margin = 0.15`, `zoom_base = Vector2(0.95, 0.95)`, `micro_parallaxe_souris` (`8.0` px), `shake` pondéré (décroissance quadratique), `zoom_punch` et `focus_on`.
- Déclenche un léger `shake` + `zoom_punch` lors de la découverte d'un souvenir (`souvenir_ruban`, `souvenir_voix`) sans toucher aux scripts de gameplay.

## Étape 9 & 10 — Particules et organisation en couches

- `scenes/effects/AmbientParticles.tscn` (`CanvasLayer` `layer = 35`) : 3 systèmes `GPUParticles2D` (poussière volumétrique, spores lumineuses HDR et pluie nocturne fine cohérente avec la lumière lunaire).
- `Luciole` (`PointLight2D`) ajoutée dans `marais_graphics.tscn`.
- Ordre des couches vérifié : `FondLointain` (`z_index = -30`), `Boue` (`-10`), `VaseMouillee` (`-9`), `CoursEauMarais` (`-8`), `Pont`/`Sceau`/`Barque` (`-7`/`-6`), `OccluderLayer` & entités Y-sort (`0`), `AmbientParticles` (`35`), `GodRays` (`40`), `Fog2D` (`50`), `CinematicPostProcess` (`100`), `HUD`/`Dialogue` (`110`), `Transition` (`120`).

## Étape 11 — Vérification finale, captures et recommandations

- **Captures avant/après** :
  - Avant : `docs/screenshots/marais_avant_depart.png`, `marais_avant_sceau.png`, `marais_avant_mare.png`.
  - Après : `docs/screenshots/marais_apres_depart.png`, `marais_apres_sceau.png`, `marais_apres_mare.png`.
- **Tests Godot 4.7.2** : `verifier_marais_realism.gd` exécuté avec **0 échec** (WorldEnvironment ACES + Glow, 24 occluders d'arbres + barque, ombres lunaires et PointLight2D, CanvasTexture PBR-like, eau réaliste, god rays, fog, post-process, SSS, outline, caméra cinématique et HitFlash).
- **Réglages artistiques à ajuster si besoin** :
  - Ambiance et ombres : `scenes/lieu_2_riviere.tscn` (`Ambiance.color`) et `prefabs/eclairage/marais_graphics.tscn` (`Lune`, `FillDouce`, `PointLight2D`).
  - Atmosphère : `prefabs/environnement/marais_profondeur.tscn` (`MatRays/intensity`, `MatFog/density`).
  - Colorimétrie et lentille : `scenes/effects/CinematicPostProcess.tscn` / `shaders/post/cinematic_pp.gdshader`.
- **Assets manuels / outils recommandés** :
  - Les normal et specular maps actuelles sont générées procéduralement depuis la luminance ; pour des reliefs sculptés à la main, utiliser **Laigter** (spécialisé pixel art 2D), **Materialize**, ou une passe **ControlNet depth-to-normal** puis placer les fichiers dans `assets/tilesets/marais/`.
  - Pour des LUT filmiques personnalisées : exporter une LUT 3D/2D depuis **DaVinci Resolve** ou **GIMP** et l'assigner dans `WorldEnvironment2D.tscn`.
- **Signalement 2.5D / 3D** : le projet reste en pixel art top-down 2D ; un passage en 2.5D n'est pas nécessaire pour ce style, mais reste une piste intéressante pour obtenir un vrai Depth of Field et des reflets SSR natifs.
- **5 Next Steps proposés** :
  1. **Passage en 2.5D** : placer les sprites pixel art et tuiles dans un monde 3D Godot (`Sprite3D` / `GridMap`) pour bénéficier d'un vrai DoF optique, SSAO et reflets SSR sur la rivière.
  2. **Cycle atmosphérique progressif** : faire varier `Lune`, `Fog2D` et `WorldEnvironment` au fil de l'avancée dans le Marais (de l'arrivée à l'éveil des remords).
  3. **Météo dynamique** : intensifier la pluie nocturne, le vent (`foliage_sway.gdshader`) et ajouter des éclairs temporaires illuminant les occluders.
  4. **Normal maps peintes / générées par IA** : affiner les normal maps des sprites de personnages (`Mila`, `Joueur`) et des arbres morts via Laigter ou ControlNet.
  5. **CompositorEffects (Godot 4.4+)** : regrouper le fog, les god rays et le post-process cinématique dans un pipeline `CompositorEffect` unique sur Forward+ si le projet migre hors `GL Compatibility`.

# Lieu 3 — Les Marches de la lumière

## Étape 0 — Audit initial

- Branche `graphics-pass-realism`, arbre propre avant le début de cette passe. Godot 4.7, rendu `GL Compatibility`, pixel art 32 px, Nearest et snapping actifs.
- Scène ciblée : `scenes/lieu_3_colline.tscn`, carte 2560 × 1920. Décor existant : `decor_marches.tscn` (TileMapLayer de pavés, colonnes et vestiges), parvis découpé dans `Lilith_Stage_Arena.png`, porte animée, escaliers, sceau, reflet, poussières dorées, PNJ Gardienne et Juge.
- Diagnostic : aucun éclairage local dynamique, aucun occluder explicite, pas de normal/specular map sur `marches.tres`, pas de `WorldEnvironment` dédié, pas de fog/god rays spécifiques, post-processing cinématique absent dans cette scène.
- Captures avant : `docs/screenshots/marches_avant_depart.png`, `marches_avant_sceau.png`, `marches_avant_porte.png`.
- Direction adaptée : pixel art monumental et fausse lumière du paradis. Les effets resteront dorés/ivoire au centre et violet-froid en périphérie, avec ombres douces et hautes lumières modérées pour ne pas effacer les contours.

## Étape 1 & 2 — HDR, tonemap, éclairage et ombres

- `WorldEnvironmentMarches.tscn` : ACES, exposition 1.03, blanc 6, glow dosé (intensité 0.42, bloom 0.13, seuil 1.0), contraste 1.07 et saturation 0.94.
- `marches_graphics.tscn` / `.gd` : ambiance violette, lune froide PCF5, fill large sans ombre, lumières dorées sur la Porte/Seuil et lumières secondaires sur le Sceau, la Gardienne et le Juge.
- 11 occluders rectangulaires sont dérivés des collisions monumentales existantes ; aucune collision ni logique de déplacement n'est modifiée. Le HUD local reste au-dessus des couches écran.

## Étape 3 — Matériaux réactifs des Marches

- `marches_normal.png`, `marches_specular.png` et `marches_ao.png` ont été générés procéduralement depuis `Lilith_Stage_Arena.png`. La normal map est volontairement douce (force 1.25) pour ne pas faire vibrer les tuiles pixel art.
- `marches_graphics.tres` utilise un `CanvasTexture` local avec normal map, specular map, teinte ivoire chaude et shininess 0.42. `decor_marches.tscn` est le seul décor qui référence ce TileSet.
- La map AO est conservée comme asset de matériau prêt pour une future teinture shader ; `CanvasTexture` 2D n'expose pas une couche AO indépendante en GL Compatibility.

## Étape 4 à 6 — Atmosphère, profondeur, post-processing et matériaux

- `marches_profondeur.tscn` : quatre plans `Parallax2D` (0.10, 0.30, 0.60, 1.20), perspective bleu-violet froide, god rays dorés depuis la Porte (intensité 0.18) et fog violet basse (0.14).
- `MarchesPostProcess.tscn` : vignette 0.31, grain 0.018, aberration 0.001, distorsion 0.006, lift violet, gain ivoire chaud. Le HUD local est à la couche 110.
- `MarchesParticles.tscn` : 76 particules dorées et 32 pétales rouges en GPU, sur le layer 35, compatibles avec le post-processing.
- Les shaders réalistes communs sont réutilisés : contour sur Gardienne/Juge, SSS léger sur le joueur, eau non applicable à ce parvis. Le portail reste animé en pixel art natif, avec sa lumière dorée séparée.

## Étape 7 à 10 — Feedback, caméra et couches

- `HitFlash.gd` et les shaders `dissolve.gdshader`, `outline.gdshader`, `glow_aura.gdshader` sont déjà disponibles et testables. Les Marches appliquent l'outline à Gardienne/Juge, l'aura au Sceau/Reflet et le shader métallique aux ornements dorés du portail.
- `GameCamera.tscn` / `GameCamera.gd` sont instanciés dans la scène : zoom 0.95, smoothing 6, drag 0.15, micro-parallaxe souris, shake quadratique. Les drapeaux `indice_excuse`, `indice_aveu` et `minijeu_tri_reussi` déclenchent un zoom punch et un shake discrets.
- Ordre des couches : décor/sol `-20` à `-10`, Parvis `-15`, Portail/Sceau/Reflet `-5` à `-1`, entités Y-sort `0`, particules `35`, god rays `40`, fog `50`, post-process `100`, HUD/Dialogue `110`, transition `120`.

## Étape 11 — Vérification finale et réglages

- Captures avant : `marches_avant_depart.png`, `marches_avant_sceau.png`, `marches_avant_porte.png`.
- Captures après : `marches_apres_depart.png`, `marches_apres_sceau.png`, `marches_apres_porte.png`.
- Vérification Godot 4.7.2 : 17 contrôles automatiques, zéro échec — ACES, ombres, 11 occluders, CanvasTexture normal/specular, god rays, fog, post-process, outline, SSS, métal, aura, caméra, particules et priorité du HUD.
- Réglages artistiques : énergie de la Porte dans `marches_graphics.tscn`, fog/rays dans `marches_profondeur.tscn`, color grading dans `MarchesPostProcess.tscn`.
- Aucun script de gameplay n'a été modifié pour cette passe. Les shaders de hit flash et dissolve sont disponibles mais il n'existe pas d'ennemi dans ce lieu.

### Assets à peindre manuellement pour aller plus loin

- Repeindre une normal map dédiée aux roses, colonnes et pavés avec Laigter ou Materialize pour différencier les matériaux au lieu de la seule luminance procédurale.
- Peindre une normal/specular dédiée au Juge et à la Gardienne ; appliquer ensuite un CanvasTexture ou les mêmes shaders de personnage avec des masques.
- Ajouter une LUT 3D personnalisée depuis DaVinci Resolve si un étalonnage final plus cinématographique est souhaité.

### 5 pistes réalistes et modernes

1. Migrer progressivement les Marches vers un décor 2.5D pour un vrai DoF optique, SSAO et reflets SSR sur le portail.
2. Introduire un cycle de lumière dramatique pendant la progression vers la Porte.
3. Ajouter des god rays animés par masque lorsque le Juge apparaît ou que le runner est terminé.
4. Générer des maps de matériaux par IA/ControlNet pour les personnages et les ornements.
5. Regrouper fog, rays et post-process dans des `CompositorEffect` si le projet passe de GL Compatibility à Forward+.
