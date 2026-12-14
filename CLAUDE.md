# Suivi médical — notes pour Claude

PWA personnelle de suivi de santé (tension, glycémie, analyses, ordonnances, opérations) pour Mac, Linux et Android.
Interface et textes **en français**. Guide utilisateur : `LISEZMOI.md`.

## Architecture
- **Aucune étape de build, aucune dépendance** : tout est dans `index.html` (CSS + JS inline, ~900 lignes).
  Ne pas introduire de framework, bundler ou CDN (l'app doit fonctionner hors ligne).
- `sw.js` : cache réseau-d'abord. **Incrémenter `CACHE` (`suivi-medical-vN`)** quand la liste `ASSETS` change.
- `config.js` : `window.SUIVI_CONFIG.googleClientId` (ID client OAuth, non secret).
- `lancer.sh` : serveur local `http://localhost:8765` (l'origine fixe compte : les données IndexedDB y sont liées).
- Données : IndexedDB `suivi-medical`, stores `records` (keyPath `id`), `files` (blobs des pièces jointes), `meta` (clé/valeur : `profiles`, `settings`, `current`, `device`, `syncDir`).

## Modèle de données
- `records` : `{id, type:'bp'|'glu'|'lab'|'rx'|'op', profile, date, updatedAt, ...}`.
  Ajouter un type = vue `vX` dans `RENDER`, entrée `VIEWS`, branche dans `openForm` (formulaire + enregistrement).
  - Glycémie stockée **toujours en g/L** (`value`) ; conversion d'affichage via `GU` / `gDisp` / `gFrom`.
  - Résultats d'analyses : valeurs en **chaînes** (accepte `6,9`, `<0.5`) ; `num()` pour le numérique.
  - Pièces jointes : `files:[{id,name,mime}]` dans le record, blob dans le store `files`.
- **Suppression = pierre tombale** `{id,type,profile,date,deleted:true,updatedAt}` (jamais de delete réel),
  idem profils (`deleted:true`). Toujours filtrer via `recs()` / `profs()`.
- Toute écriture passe par `saveRec()` (met `updatedAt` et appelle `markDirty()` pour la synchro).

## Synchronisation (ne pas casser la compatibilité du format)
Dossier partagé : `appareils/<deviceId>.json` (chaque appareil n'écrit **que** le sien → pas de conflit Drive/Insync)
et `fichiers/<fileId><ext>`. Fusion `mergeData()` : le `updatedAt` le plus récent l'emporte.
Deux backends de même interface (`ready, listDevices, writeDevice, listFiles, putFile, removeFile`) :
- `FolderBE` : File System Access API (Chrome/Edge desktop), handle stocké dans `meta.syncDir`.
- `DriveBE` : API Drive v3 + Google Identity Services (token 1 h, scope `drive`). `gdConnect()` doit être
  appelé **sans `await` préalable** dans le gestionnaire de clic (sinon la popup Google est bloquée).
  Pas de jeton de rafraîchissement possible sans serveur : `gdAutoRenew` (écouteur `click` en capture) redemande
  le jeton avec `prompt:''` au premier appui si le jeton est expiré ou expire dans < 10 min (max 1 essai / 5 min).
  Le bandeau `syncNotice` n'apparaît en mode Drive que si ce renouvellement a échoué (`GD.fail`).

## Règles
- **Ne jamais committer ni publier `donnees/`** ni de `.json` d'export (données de santé) — cf. `.gitignore`.
- Échapper tout contenu utilisateur avec `esc()` dans les templates HTML.
- Saisie numérique : `inputmode="decimal"` + `num()` (virgule française), pas `type=number`.
- Classifications (`bpClass` ESH 2023, `gluClass`) indicatives ; garder la mention « ne remplace pas l'avis médical ».
- Traitement : `med` (`name`, `dose`, `times:['08:00']`, `date` = début, `end`) et `take` (une prise : `med`,
  `status` `pris`|`saute`, `takenAt`, `date` = jour+heure prévue). Id déterministe `take-<med>-<jour>-<HHMM>` pour la
  fusion entre appareils ; décocher = pierre tombale. Rappels = liens Google Agenda / `.ics`, sans nom de médicament.
- Carnet (`ct`) : **commun à tous les profils** (`profile:'*'` ; `recs('ct')` ignore le profil, la suppression d'un profil ne touche pas au carnet) ; contacts et notes (médecins, labos, pharmacies…), champs `cat` (clés de `CTCAT`), `name`, `specialty`, `phone`, `email`, `hours`, `address`, `map` (lien Google Maps collé, sinon recherche de l'adresse), `note`, pièces jointes ; `date` = date de création.
- Interface mobile (< 760 px) : en-tête = 🏠 `#homeBtn` + profil + ☁️ + ⚙️ `#setBtn`, titre miniature `.minibrand`
  dessous ; barre du bas sans Accueil ni Réglages (classes `home` / `set`). Au-delà de 760 px : titre complet et
  onglets en haut avec Accueil et Réglages. Le thème (auto / clair / sombre) se choisit dans Réglages › Apparence.
- Graphiques : SVG maison `drawChart()` ; couleurs via variables CSS (`--s1`, `--s2`), thème clair/sombre.

## Tests
Pas de suite de tests dans le dépôt. Vérification manuelle ou via Playwright (Chrome installé, `channel:'chrome'`)
sur `python3 -m http.server 8765` : saisie, export/import, synchro dossier (OPFS en guise de dossier),
synchro Drive (API simulée avec `page.route('https://www.googleapis.com/**')`).
