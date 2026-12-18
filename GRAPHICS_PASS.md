# Graphics pass — Les Cendres

## Étape 0 — Audit initial

- Branche `graphics-pass` créée depuis `main` (HEAD de départ : `49b1c2f`) ; arbre propre. Commit de référence : l'état initial est déjà enregistré dans `49b1c2f` ; le commit `graphics: audit Les Cendres` consigne le rapport.
- Scène de départ du projet : `scenes/MainMenu.tscn`. Scène de jeu ciblée exclusivement : `scenes/lieu_1_marche.tscn` (`LesCendres`, 4096 × 3072). Les autres scènes sont `lieu_2_riviere.tscn`, `lieu_3_colline.tscn` et les mini-jeux `esquive`, `runner` et `tri`.
- Style : pixel art ; atlas `Caves.png` (1440 × 1210), tuiles de 32 px, sprites du joueur en planches distinctes, `texture_filter = 1` sur les TileMapLayers et le joueur, échelle 2 pour le décor. Les autres scènes ne seront pas modifiées.
- Déjà présents : trois TileMapLayers (`SolCendres`, `DetailsAuSol`, `TombesEtRuines`), HUD `CadreLieu/Interface`, un `CanvasModulate` clair, plusieurs torches avec lumières et une lanterne joueur. La caméra est limitée et lissée à 2. Aucun post-processing global, aucune couche de parallaxe, ni normal maps détectées avant ce travail.
- Rendu : GL Compatibility ; fenêtre 1280 × 720 en `canvas_items`, pas de HDR, de MSAA ni d'options de snapping explicites.
- Périmètre : pas de modification des scripts de gameplay, des scènes des autres lieux ou des règles de jeu. Les réglages globaux de rendu seront conservateurs et compatibles avec les autres scènes.

## Étape 1 — Configuration

- `project.godot` : filtre Nearest par défaut, snapping des transformations et des sommets, couleur de fond sombre. `canvas_items` conservé : le jeu utilise une fenêtre 1280 × 720 et les tuiles sont déjà à l'échelle 2 ; `viewport` dégraderait le HUD et la lisibilité sur les résolutions non entières.
- Pas de MSAA (pixel art), ni de HDR global : le projet utilise `GL Compatibility`, et les ressources/couches ne sont pas linéaires. Le bloom est donc un effet contrôlé en shader de scène, pas un bloom HDR global ; cela évite de modifier le rendu des autres lieux.

## Étape 2 — Éclairage et ombres

- `prefabs/eclairage/cendres_graphics.tscn` / `.gd` : lumière directionnelle lunaire, ombres bleutées et occluders créés depuis les polygones physiques du TileMap (sans modifier ces collisions). Les murs sont échantillonnés en damier pour limiter les ombres superposées.
- `scenes/lieu_1_marche.tscn` : ambiance locale assombrie à `(0.60, 0.56, 0.67)` ; le préfabriqué global reste inchangé. Les torches existantes sont activées localement (leur prefab était désactivé) et la lanterne existante est conservée.

## Étape 3 — Normal maps

- `assets/lights/cendres_normal.png` : normal map générée à partir des variations de luminance de `Caves.png` ; filtre Nearest, sans inversion Y.
- `assets/tilesets/cendres_graphics.tres` : copie locale du TileSet partagé, avec `CanvasTexture` pour les sources 0 (sol) et 1 (murs). Les autres sources et les collisions sont inchangées. Seule la scène des Cendres référence cette copie.
- Les torches et la lune réagissent au relief du sol ; les sprites d’objets indépendants restent inchangés.

## Étape 4 — Couches et profondeur

- `prefabs/environnement/cendres_profondeur.tscn` : fond sombre et deux plans `Parallax2D` (0.16 et 0.30), répétés en 1280 × 720.
- `scenes/lieu_1_marche.tscn` : sol à `-10`, détails à `-5`, tombes et entités sur le plan `0` avec Y-sort ; HUD `CanvasLayer` existant conservé. La couche des ombres s’appelle `OccluderLayer`.

## Étape 5 — Post-processing

- `scenes/effects/PostProcess.tscn` et `shaders/post_process.gdshader` : vignette 0.20, grain 0.012, aberration chromatique 0.001, contraste 1.04, saturation 0.92 et halo doux sur les zones claires.
- Bloom local par voisinage de pixels (seuil 0.65, intensité 0.12) : pas de HDR global, compatible GL Compatibility et pixel art. Le HUD local et les dialogues sont temporairement au-dessus du post-process (110), la transition à 120 ; les valeurs globales sont restaurées à la sortie.

## Étape 6 — Shaders et effets

- `shaders/hit_flash.gdshader`, `dissolve.gdshader`, `outline.gdshader`, `water.gdshader`, `foliage_sway.gdshader` et `HitFlash.gd` (utilitaires `flash(node, duration)` et `dissolve(node, duration)`).
- `prefabs/environnement/cendres_effets.tscn` : herbes animées et eau de bassin en shader. `prefabs/eclairage/cendres_graphics.gd` applique le contour aux sprites des PNJ et un contour vectoriel aux souvenirs géométriques.
- Aucun ennemi ni signal de mort n’existe dans Les Cendres ; le dissolve est immédiatement utilisable par appel, sans inventer de comportement ou toucher au gameplay.

## Étape 7 — Caméra

- `prefabs/eclairage/cendres_camera.gd` : lissage 6, marges de drag 0.08, limites déjà existantes (0–4096, 0–3072) conservées. L’utilitaire `shake(intensite, duree)` est disponible et déclenché légèrement sur le drapeau existant `lanterne_trouvee`.
- Aucun événement de dégâts ou d’impact n’existe dans ce lieu ; les scripts de gameplay et les autres caméras restent inchangés.

## Étape 8 — Vérification finale

- Godot 4.7.2, rendu GL Compatibility/OpenGL sur NVIDIA GeForce RTX 2060 ; import et chargement sans erreur shader.
- Captures visuelles : départ, Passeur et lanterne. 277 occluders de tuiles ; torches activées avec ombres ; normal map, contours, post-processing, hit flash, dissolve, caméra et tremblement vérifiés (zéro échec).
- Réglages artistiques : ambiance locale, énergie lunaire et intensité des torches dans `prefabs/eclairage/cendres_graphics.tscn` et `.gd` ; post-processing dans `scenes/effects/PostProcess.tscn` ; profondeur dans `prefabs/environnement/cendres_profondeur.tscn`.
- Limites : pas de HDR global ni de MSAA (pixel art/Compatibility) ; les normal maps sont procédurales et peuvent être retouchées manuellement ; aucun ennemi ou événement de dégâts n’existe dans Les Cendres.
- Prochaines options : 1. Peindre des normal maps spécifiques pour les tombes et les piliers ; 2. Ajouter une météo de cendres plus dense par zone ; 3. Ajouter des god rays 2D subtils autour des torches.
