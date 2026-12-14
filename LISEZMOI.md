# Suivi médical

Application de suivi de santé : **tension artérielle, glycémie, analyses médicales, ordonnances**
(avec photos/PDF joints), graphiques, plusieurs profils, export CSV et impression.

- Fonctionne **hors ligne**, sur **Mac, Linux et Android** (une seule application web installable — PWA).
- Les données restent **uniquement sur l'appareil** (stockage du navigateur). Rien n'est envoyé sur Internet.
- **Synchronisation automatique Mac ⇄ Linux** via un dossier Google Drive / Insync (voir plus bas).
- Android : export / import manuel (*Réglages → Exporter tout*, puis *Importer*).

## Traitement et suivi journalier
Onglet **⏰ Traitement** : ajoutez chaque médicament avec ses heures de prise, puis touchez **✓ Pris**
(ou **Sauté**) au fil de la journée. Les prises en retard sont signalées à l'accueil, on peut compléter les
jours précédents, et le bilan des 30 derniers jours s'affiche en bas.
L'application ne sonne pas quand elle est fermée : utilisez les boutons **📅** (un rappel quotidien dans
Google Agenda par heure de prise).

## Mac / Linux
Double-cliquez sur `lancer.sh` (ou `./lancer.sh` dans un terminal), puis dans Chrome/Edge :
menu ⋮ → *Caster, enregistrer et partager → Installer la page en tant qu'application*.
L'application a alors sa propre fenêtre et son icône.

> Les données sont liées à l'adresse `http://localhost:8765` : utilisez toujours `lancer.sh`.

## Synchronisation automatique (Mac ⇄ Linux)
1. Sur chaque ordinateur : *Réglages → Choisir le dossier de synchronisation* → sélectionner
   **le même dossier** synchronisé, par ex. `Medical/SuiviMedical/donnees`.
2. Quand Chrome le propose, choisir **« Autoriser à chaque visite »** (sinon, cliquer sur ☁️ ⚠ au démarrage).
3. C'est tout : synchro à l'ouverture, à chaque modification et toutes les 30 s.
   L'icône ☁️ ✓ dans l'en-tête indique l'état.

Contenu du dossier : `appareils/<appareil>.json` (un fichier par ordinateur, jamais écrit par un autre →
aucun conflit Drive/Insync) et `fichiers/` (pièces jointes). Ne pas modifier ces fichiers à la main.
Nécessite Chrome, Edge ou Chromium (pas Firefox).

Sur Linux, si `lancer.sh` n'est pas exécutable après la synchro Insync : `bash lancer.sh`.

## Android : synchronisation par l'API Google Drive
Android ne permet pas l'accès direct à un dossier : l'app y parle directement à Google Drive,
dans **le même dossier** `donnees` (mêmes fichiers) → Mac, Linux et Android restent synchronisés.

### 1. Créer l'identifiant Google (une seule fois, ~10 min)
1. https://console.cloud.google.com → créer un projet (ex. « Suivi médical »).
2. *API et services → Bibliothèque* → activer **Google Drive API**.
3. *API et services → Écran de consentement OAuth* → type **Externe** → nom de l'app + votre e-mail.
   Dans *Utilisateurs test*, **ajoutez votre adresse Gmail**. Laissez l'app en mode « Test ».
4. *Identifiants → Créer des identifiants → ID client OAuth* → type **Application Web**.
   *Origines JavaScript autorisées* :
   - `http://localhost:8765` (Mac / Linux via `lancer.sh`)
   - l'adresse HTTPS où l'app est hébergée (ex. `https://votrecompte.github.io`)
5. Copiez l'**ID client** (`….apps.googleusercontent.com`) dans `config.js`.

### 2. Héberger l'application en HTTPS (obligatoire pour Android)
Publier **uniquement** : `index.html`, `config.js`, `sw.js`, `manifest.webmanifest`, `icon*.{svg,png}`.
⚠️ **Jamais le dossier `donnees/`** (vos données de santé). Ex. : GitHub Pages, Netlify, Cloudflare Pages.

### 3. Sur le téléphone
Ouvrir l'adresse dans Chrome → ⋮ → *Installer l'application*. Puis *Réglages → Google Drive en direct* :
dossier `Medical/SuiviMedical/donnees` (ou collez le lien du dossier copié depuis drive.google.com)
→ *Se connecter à Google Drive*. Google affichera « application non validée » : c'est votre propre app,
cliquez *Continuer*.

La connexion Google dure 1 h (limite de Google pour les applications sans serveur) : ensuite
l'icône passe à ☁️ ⚠ et un toucher sur *Se reconnecter* relance la synchro (sans ressaisir le mot de passe).

## Sauvegardes
Exportez régulièrement (un rappel s'affiche après 30 jours). Sur ordinateur, Chrome permet
d'enregistrer directement le fichier dans ce dossier Google Drive. Le fichier contient des
données de santé : ne le partagez pas.

## Fichiers
`index.html` (toute l'application) · `sw.js` (mode hors ligne) · `manifest.webmanifest` + icônes.

*Les classifications affichées sont indicatives (tension : ESH 2023 ; glycémie : seuils usuels)
et ne remplacent pas l'avis de votre médecin.*
