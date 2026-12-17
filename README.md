# Damned-Soul
Un jeux Godot en vue de dessus qui parle de Dans un monde de souffrance et de condamnation, le joueur tente d’echapper / repentir de ses erreurs et de ne plus ressentir la culpabilité pour qu’il monte vers le paradis.

## Polices

Le thème `assets/font/theme_jeu.tres` utilise `TexteNormal.ttf` pour l'interface. Les noms utilisent `Nom.ttf` et les titres importants `FontTitreJeux.ttf`, configurés directement sur leurs nœuds dans les scènes.

## Animations du joueur

Les images et vitesses se règlent dans `assets/sprites/joueur/animations_joueur.tres`, partagé par les deux préfabriqués du joueur. Le monde ouvert utilise `idle` et `run`, l'esquive utilise `idle` et `runer`, et le runner utilise `runer`, `jump` et `down`.

## Remords

Dans l'esquive, il faut survivre 32 secondes avec un seul droit à l'erreur. Jusqu'à deux remords peuvent annoncer une ruée par une barre rouge, puis disparaître. Les autres poursuivent le joueur ; les remords se bloquent entre eux sauf pendant leur ruée. La collision, la détection, les animations `course`, `chargement`, `attaque` et `mort` et l'avertissement sont modifiables dans `prefabs/minijeux/esquive/remords.tscn`. La vitesse et les délais de ruée sont réglables sur sa racine ; les règles d'apparition sont réglables sur la scène du mini-jeu.

## Démon du runner

Les animations `default`, `hurt`, `attack` et `death` se modifient dans `prefabs/minijeux/runner/runner_demon.tscn`. La vitesse de vol augmente à chaque éclat ; le démon grossit progressivement à chaque obstacle touché. Les incréments et la durée de transition se règlent sur la racine de `scenes/minijeux/minijeu_runner.tscn`.
