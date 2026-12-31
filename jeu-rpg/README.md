# Arcanes : Les Deux Âges

RPG d'action 3D pour Android (pensé pour la Galaxy Tab A9+, SM-X210). Moteur : Godot 4.8, rendu Vulkan Mobile.

La « quatrième dimension » est le Temps : chaque lieu existe dans deux époques, le Passé et le Présent, et le joueur bascule de l'une à l'autre à tout moment.

- `projet/` : projet Godot (ouvrir `project.godot` avec Godot 4.8)
- `projet/scripts/` : tout le code (GDScript)
- `projet/tools/bot.gd` : robot qui joue l'histoire entière, utilisé comme test
- `outils/` : scripts Python/Blender qui génèrent terrain, bâtiments, personnages, icônes et bande-son
- `projet/credits.txt` : auteurs et licences des ressources tierces

## Tester sans écran

```bash
godot --headless --path projet --import
godot --headless --fixed-fps 30 --path projet res://tools/bot.tscn -- histoire 5
```

Le robot affiche `ECHECS : 0 []` quand les 55 vérifications passent (deuxième fin : `histoire2`).

## Construire l'APK

Il faut les modèles d'export Godot 4.8, un SDK Android et ta propre clé de signature (jamais versionnée) :

```bash
godot --headless --path projet --export-release "Android" arcanes.apk
```
