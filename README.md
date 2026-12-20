# Creativity

MVP de studio graphique cross-platform écrit en Flutter pour Android et iPadOS 15+. Le projet est une interface originale inspirée par les éditeurs par calques et les modèles créatifs, sans réutiliser le code ou les ressources d’Affinity ou de Canva.

## Fonctionnalités

- Canvas tactile avec panoramique et zoom par pincement.
- Documents en coordonnées logiques : carré 1080 × 1080, story 1080 × 1920 et présentation 1920 × 1080.
- Calques texte, rectangle, ellipse et image.
- Déplacement, redimensionnement par pincement ou poignées, couleur, visibilité et ordre des calques.
- Galerie de modèles avec aperçus rendus par le même moteur que le canvas.
- Import d’une image depuis le sélecteur système, sans permission large.
- Export PNG à la résolution du document via la feuille de partage native.
- Interface adaptative : outils horizontaux sur téléphone, inspecteur et calques latéraux sur grand écran.

Les images et les documents restent sur l’appareil. Aucun compte, serveur ou service cloud n’est requis.

## Prérequis

- Flutter 3.50.3 et Dart 3.14.3.
- Android SDK configuré pour les builds Android.
- macOS avec Xcode pour les builds iOS/iPadOS. La cible de déploiement est iOS/iPadOS 15.0.

## Commandes

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Builds de publication :

```bash
flutter build apk --release
flutter build ios --release
```

La signature Android de release et les certificats Apple doivent être configurés avant une distribution hors test.

## Organisation

- `lib/src/models/` : documents, calques et modèles.
- `lib/src/controllers/` : état et opérations d’édition.
- `lib/src/widgets/` : rendu partagé, canvas, inspecteur, calques et galerie.
- `lib/src/services/` : canal de plateforme pour l’import et l’export.
- `android/` et `ios/` : sélecteur d’images et feuille de partage natifs.

Le canal `fr.lezardgraphique.creativity/editor` expose `pickImage` et `sharePng`. Android utilise `GetContent` et `FileProvider` ; iPadOS utilise `PHPickerViewController` et `UIActivityViewController`.

## Limites du MVP

- Pas de synchronisation cloud, de collaboration ou de gestion de projets multiples.
- Pas d’import de fichiers Affinity/PSD, de masques, de styles vectoriels avancés ou de gestion colorimétrique professionnelle.
- Appliquer un modèle ou créer un document remplace le document courant.
- Les images importées sont limitées à 20 Mo.
