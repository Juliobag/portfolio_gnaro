# Ajout de l'option de lien cloud pour les images

L'objectif est de permettre aux administrateurs de fournir un lien direct (URL) vers une image hébergée sur le cloud au lieu de devoir obligatoirement télécharger un fichier depuis leur appareil.

## Changements proposés

### [Utils]

#### [NEW] [image_picker_dialog.dart](file:///E:/iclones/portfolio_gnaro/lib/utils/image_picker_dialog.dart)
Création d'un utilitaire UI pour afficher un dialogue de sélection :
- Option "Galerie" (Upload)
- Option "Lien Cloud" (URL)

### [Views]

#### [MODIFY] [home_page.dart](file:///E:/iclones/portfolio_gnaro/lib/views/home_page.dart)
Mise à jour de `_changeAuthorImage` pour utiliser le nouveau dialogue. Si l'utilisateur choisit un lien, mettre à jour directement la base de données sans passer par Firebase Storage.

#### [MODIFY] [piece_form.dart](file:///E:/iclones/portfolio_gnaro/lib/views/admin/piece_form.dart)
Mise à jour de `_pickImage` (renommé éventuellement en `_selectImage`) pour proposer le choix entre upload et lien URL.

## Plan de vérification

### Tests manuels
- Tester le changement de l'image de l'auteur en fournissant une URL directe.
- Tester l'ajout/modification d'une pièce de théâtre en fournissant une URL d'image.
- Vérifier que l'option d'upload (galerie) fonctionne toujours correctement.
