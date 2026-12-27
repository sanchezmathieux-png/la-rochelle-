# La Rochelle RP

Projet Roblox : carte de roleplay inspirée de La Rochelle.

## Objectifs

- Reconstituer l’ambiance du Vieux Port, de la Tour de la Lanterne, du port et du centre-ville.
- Privilégier des proportions réalistes et des bâtiments optimisés pour Roblox.
- Fournir une map générée par script, facile à modifier dans Roblox Studio.

## Carte générée

Le script `src/LaRochelleMap.server.lua` génère :

- le centre-ville avec rues, trottoirs, bâtiments colorés, toits et parcs ;
- le Vieux Port avec bassin, quais et bateaux ;
- la Tour de la Lanterne avec son illumination ;
- trois points d’apparition.

### Installation dans Roblox Studio

1. Ouvre ton expérience Roblox.
2. Dans `ServerScriptService`, insère un `Script` et nomme-le `LaRochelleMap`.
3. Copie le contenu de `src/LaRochelleMap.server.lua` dans ce script.
4. Lance le jeu : la carte apparaît dans `Workspace > LaRochelle`.

Pour régénérer la carte, supprime `Workspace > LaRochelle` puis relance le script.

## Personnalisation

Les couleurs, les routes et la disposition des îlots sont modifiables dans le script. La carte est une interprétation optimisée de La Rochelle, pas une reproduction au mètre près.
