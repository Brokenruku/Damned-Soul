# Damned-Soul
Un jeux Godot en vue de dessus qui parle de Dans un monde de souffrance et de condamnation, le joueur tente d’echapper / repentir de ses erreurs et de ne plus ressentir la culpabilité pour qu’il monte vers le paradis.

## Polices

Le thème `assets/font/theme_jeu.tres` utilise `TexteNormal.ttf` pour l'interface. Les noms utilisent `Nom.ttf` et les titres importants `FontTitreJeux.ttf`, configurés directement sur leurs nœuds dans les scènes.

## Voix des dialogues

Importer les enregistrements (par exemple `.ogg` ou `.wav`) dans le projet, puis associer chaque fichier à une réplique dans `dialogues/dialogues.json`. Exemple de dialogue à ajouter au fichier sans remplacer les autres :

```json
{
  "exemple_voix": {
    "nom": "Le Passeur",
    "lignes": [
      { "texte": "Bonjour.", "voix": "res://assets/audio/voix/bonjour.ogg" },
      { "texte": "Comment ça va ?", "voix": "res://assets/audio/voix/comment_ca_va.ogg" },
	  "Cette réplique n'a pas de voix."
    ]
  }
}
```

Le chemin commence par `res://` et doit correspondre au fichier importé. La voix démarre avec l'écriture ; la vitesse du texte reste indépendante de la durée audio. Pendant l'écriture, un appui sur E, Espace ou Entrée affiche tout le texte sans couper la voix ; une fois le texte affiché, un appui passe à la réplique suivante et fait disparaître progressivement la voix précédente. Les voix se croisent brièvement lors du changement de réplique ; la durée du fondu et le volume de référence se règlent respectivement sur la racine et sur le nœud `Voix` de `prefabs/interface/dialogue.tscn`. Une réplique peut rester une simple chaîne ou un objet sans `voix`. Un fichier manquant ou invalide est signalé dans le débogueur Godot.

## Animations du joueur

Les images et vitesses se règlent dans `assets/sprites/joueur/animations_joueur.tres`, partagé par les deux préfabriqués du joueur. Le monde ouvert utilise `idle` et `run`, l'esquive utilise `idle` et `runer`, et le runner utilise `runer`, `jump` et `down`.

La lanterne reste allumée entre les lieux une fois trouvée. Sa portée de base est réduite d'environ un tiers (`2.1`, au lieu de `3.2`) ; elle reste plus faible après le partage de la flamme (`1.4`, au lieu de `2.1`). Ces valeurs se règlent sur `prefabs/personnages/joueur.tscn` ; la lumière se configure dans `prefabs/eclairage/lumiere_lanterne.tscn`.

Les torches des lieux 1 et 3 émettent une lumière bleue locale ; leurs halos sont détectés depuis les cellules du TileSet. Le Marais ajoute huit instances de `prefabs/eclairage/torche_bleue.tscn`, chacune modifiable et dotée d'une flamme animée, d'une ombre douce, d'une lueur bleue additive et d'un scintillement réglable.

## Sauvegarde et chargement

Le bouton `CONTINUER` du menu principal charge l'autosauvegarde. `CHARGER / SAUVEGARDES` ouvre l'autosave et trois emplacements manuels. En jeu, Échap ou le petit bouton `II` en haut à droite ouvre le menu pause ; son écran de sauvegardes permet de sauver, charger ou effacer les quatre emplacements. Dans les mini-jeux, le bouton pause reste disponible mais la sauvegarde est masquée afin de ne pas enregistrer un défi incomplet.

L'autosave se lance à l'arrivée dans un lieu et après les événements de progression. Elle enregistre la scène, la position, l'inventaire, les drapeaux, les mini-jeux réussis et le compteur de boucles. Les fichiers versionnés sont écrits dans `user://sauvegardes` avec remplacement atomique et une copie `.bak` utilisée si le fichier principal est corrompu. Le format et l'état sont gérés par `scripts/save_system.gd` et `scripts/game_state.gd`.

## Les Cendres

Le premier lieu, `scenes/lieu_1_marche.tscn`, est un cimetière explorable de 4096 × 3072 pixels. Ses trois `TileMapLayer` sont modifiables dans l'éditeur : `SolCendres`, `DetailsAuSol` et `TombesEtRuines`. Ils partagent `assets/tilesets/cendres.tres` et utilisent une échelle de 2 ; les tombes et les parois possèdent des collisions dans le TileSet. Les torches, les âmes, les bassins et le portail utilisent les planches PNG animées du pack. Les lumières des torches sont regroupées sous `Lueurs`.

Les débris supplémentaires, sans collision, sont regroupés par zone dans les couches de `prefabs/environnement/vestiges_cendres.tscn`. Les marques au sol sont des instances de `marque_cendres.tscn` et les écoulements sont dessinés dans `veines_de_sang.tscn`. Les deux émetteurs de `cendres_ambiance.tscn` règlent les poussières et braises à l'écran, indépendamment de l'éclairage.

## Le Marais des Regrets

Le deuxième lieu, `scenes/lieu_2_riviere.tscn`, s'étend sur 2560 × 1920 pixels. Ses sols, berges et âmes utilisent les couches éditables de `prefabs/environnement/decor_marais.tscn` et le TileSet `assets/tilesets/marais.tres`. Les arbres morts ont une collision ; l'eau est traversable. La forme des mares et de la rivière se modifie dans `cours_eau_marais.tscn`, son animation dans `eau_marais.gdshader` et les particules vertes dans `brumes_marais.tscn`. Aucun nouvel éclairage n'est ajouté.

## Les Marches de la lumière

Le troisième lieu, `scenes/lieu_3_colline.tscn`, s'étend sur 2560 × 1920 pixels. Les couches éditables de `prefabs/environnement/decor_marches.tscn` utilisent les TileSets `marches.tres` et `cendres.tres` ; les colonnes ont une collision. Le parvis de roses est un extrait de `Lilith_Stage_Arena.png` ; il est décoratif et traversable. La porte animée, les escaliers, le sceau, le reflet et les particules ont chacun leur scène dans `prefabs/environnement`. Aucun nouvel éclairage n'est ajouté.

## Personnages non joueurs

Chaque personnage a son préfabriqué dans `prefabs/personnages` : `passeur.tscn`, `mila.tscn`, `gardienne.tscn`, `ame_perdue.tscn`, `ame_guide.tscn` et `juge.tscn`. Dans chacun, sélectionner `AnimatedSprite2D`, puis modifier ses `SpriteFrames` pour remplacer la silhouette provisoire par ses propres images. Les animations sont indépendantes : changer celles d'un personnage ne modifie pas les autres. Le Passeur conserve son sprite actuel ; les autres utilisent une silhouette provisoire. `pnj.tscn` fournit la base commune aux personnages ordinaires.

## Remords

Dans l'esquive, il faut survivre 32 secondes avec trois blessures au maximum. Jusqu'à deux remords peuvent annoncer une ruée par une barre rouge, puis disparaître. Les autres poursuivent le joueur ; les remords se bloquent entre eux sauf pendant leur ruée. La collision, la détection, les animations `course`, `chargement`, `attaque` et `mort` et l'avertissement sont modifiables dans `prefabs/minijeux/esquive/remords.tscn`. La vitesse et les délais de ruée sont réglables sur sa racine ; les règles d'apparition sont réglables sur la scène du mini-jeu. L'arène se modifie dans `prefabs/minijeux/esquive/arene_remords.tscn` : ses TileMapLayer sont sans collision et les arbres décoratifs ne bloquent pas les déplacements. Les tuiles de pierre des bordures utilisent `assets/tilesets/arene_remords.tres`.

## Démon du runner

Les animations `default`, `hurt`, `attack` et `death` se modifient dans `prefabs/minijeux/runner/runner_demon.tscn`. La vitesse de vol augmente à chaque éclat ; le démon grossit progressivement à chaque obstacle touché. Les incréments et la durée de transition se règlent sur la racine de `scenes/minijeux/minijeu_runner.tscn`.

Le décor du runner est éditable dans `prefabs/minijeux/runner/decor_runner.tscn` : deux plans de ruines défilent en parallaxe, le crâne et le portail reprennent les ressources du projet, et la chaussée utilise les tuiles de `assets/tilesets/marches.tres`. Les éléments décoratifs restent sans collision pour ne pas gêner les obstacles et les éclats.
