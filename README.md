# Creativity

[![Fait avec ❤️, bienveillance & un brin de néon](https://img.shields.io/badge/Fait_avec-%E2%9D%A4%EF%B8%8F%2C_bienveillance_%26_un_brin_de_n%C3%A9on-FF2D95?style=flat-square&labelColor=0D0221)](https://github.com/lezardgraphique)

MVP de studio graphique cross-platform écrit en Flutter pour Android, iPadOS 15+ et Web. Le projet est une interface originale inspirée par les éditeurs par calques et les modèles créatifs, sans réutiliser le code ou les ressources d’Affinity ou de Canva.

## Fonctionnalités

- Canvas tactile avec panoramique et zoom par pincement.
- Documents en coordonnées logiques : carré 1080 × 1080, story 1080 × 1920 et présentation 1920 × 1080.
- Calques texte, rectangle, ellipse et image.
- Déplacement, redimensionnement par pincement ou poignées, couleur, visibilité et ordre des calques.
- Galerie de modèles avec aperçus rendus par le même moteur que le canvas.
- Import d’une image depuis le sélecteur système ou le navigateur, sans permission large.
- Export PNG à la résolution du document via la feuille de partage native ou un téléchargement Web.
- Interface adaptative : outils horizontaux sur téléphone, inspecteur et calques latéraux sur grand écran.
- PWA avec manifeste et icônes Creativity propres.

Les images et les documents restent sur l’appareil. Aucun compte, serveur ou service cloud n’est requis.

## Prérequis

- Flutter 3.50.3 et Dart 3.14.3.
- Android SDK configuré pour les builds Android.
- macOS avec Xcode pour les builds iOS/iPadOS. La cible de déploiement est iOS/iPadOS 15.0.
- Chrome ou un navigateur compatible pour exécuter la version Web.

## Commandes

```bash
flutter pub get
flutter analyze
flutter test
flutter run
flutter run -d chrome
```

Builds de publication :

```bash
flutter build apk --release
flutter build ios --release
flutter build web --release
```

La signature Android de release et les certificats Apple doivent être configurés avant une distribution hors test. Le build Web est généré dans `build/web`.

## Assistant Mistral

Le bouton **Mistral** de la barre d’outils ouvre un assistant qui peut :

- composer un visuel complet (fond et calques modifiables) à partir d’une description ;
- réécrire le calque texte sélectionné (plus court, plus percutant, autre langue…).

L’appli n’appelle jamais Mistral directement : elle passe par la fonction Netlify `netlify/functions/mistral.mjs`, qui garde la clé côté serveur. Pour l’activer, ajouter dans Netlify (*Project configuration › Environment variables*) :

- `MISTRAL_API_KEY` : clé créée sur console.mistral.ai ;
- `MISTRAL_MODEL` (facultatif) : modèle à utiliser, `mistral-small-latest` par défaut.

Sans clé, l’assistant affiche un message indiquant qu’il n’est pas encore configuré.

## Organisation

- `lib/src/models/` : documents, calques et modèles.
- `lib/src/controllers/` : état et opérations d’édition.
- `lib/src/widgets/` : rendu partagé, canvas, inspecteur, calques et galerie.
- `lib/src/services/` : implémentations conditionnelles natives et navigateur pour l’import et l’export.
- `android/` et `ios/` : sélecteur d’images et feuille de partage natifs.
- `web/` : point d’entrée, manifeste PWA et icônes.

Sur mobile, le canal `fr.lezardgraphique.creativity/editor` expose `pickImage` et `sharePng`. Android utilise `GetContent` et `FileProvider` ; iPadOS utilise `PHPickerViewController` et `UIActivityViewController`. Sur Web, l’import utilise `HTMLInputElement` et `Blob.arrayBuffer`, tandis que l’export crée un téléchargement PNG par `Blob` et `URL.createObjectURL`.

## Limites du MVP

- Pas de synchronisation cloud, de collaboration ou de gestion de projets multiples.
- Pas d’import de fichiers Affinity/PSD, de masques, de styles vectoriels avancés ou de gestion colorimétrique professionnelle.
- Appliquer un modèle ou créer un document remplace le document courant.
- Les images importées sont limitées à 20 Mo.
- Sur Web, l’export est un téléchargement plutôt qu’une feuille de partage native.
