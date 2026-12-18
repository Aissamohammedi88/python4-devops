# python4-devops
La présente certifie que l'édition « Python 4 — DevOps Edition · Édition Fondateur » a été construite et signée pour Aissa Mohammedi Dgk, qui en est l'auteur désigné.
Python 4 — DevOps Edition · Édition Fondateur

Produit signé : Aissa Mohammedi Dgk · version 4.0.0, nom de code « Fondateur »
Ce que c'est (et ce que ce n'est pas)

python4 est un lanceur + boîte à outils DevOps bâti au-dessus du vrai
interpréteur python3 (CPython 3 installé sur votre machine). Transparence
totale sur ce point : Python 4 officiel n'existe pas (aucune version du
langage ne s'appelle Python 4 à ce jour), et cette édition n'est pas un fork
du CPython. C'est un produit d'outillage qui porte le nom Python 4 et qui
rend chaque minute de DevOps plus rapide, avec une signature d'auteur
vérifiable partout.
Ce qu'il apporte par rapport à python3 seul
Commande	Ce que ça fait
python4 script.py [args…]	Exécute comme python3 + rapport d'erreur enrichi (fichier:ligne, code source, variables locales de chaque frame), temps d'exécution, mémoire crête, codes de sortie propagés.
python4 run	Idem, en commande explicite.
python4 doctor [--strict]	Diagnostics DevOps : Python hôte, système, CPU, mémoire, disque, réseau (1.1.1.1:443), présence de git/docker/make/curl/kubectl/terraform/ssh. --strict = code 1 en CI si avertissement.
python4 init NOM [--target DIR]	Échafaude un projet DevOps complet signé : Makefile, pipeline.yml, docker-compose.yml, .env.example, README, src/, tests/ (pytest), deploy/.
python4 pipeline FILE	Exécuteur CI/CD crash-proof : journal SQLite (WAL), timeouts par étape, allow_fail, sortie journalisée, reprise exacte après échec ou crash.
python4 pipeline FILE --resume [RUN_ID] --skip A,B	Reprend un run : les étapes déjà validées ne sont jamais ré-exécutées ; celles marquées --skip sont sautées proprement.
python4 env [DIR]	Compare .env à .env.example : clés manquantes, clés en trop. Bloque avant un déploiement risqué.
python4 about · python4 --version	Fiche d'identité et version, toutes deux signées.
Installation
bash

cd python4-devops
bash install.sh          # installe `python4` dans /usr/local/bin (ou ~/.local/bin)
python3 scripts/selftest.py   # 6 tests, ~1 minute
bash scripts/demo.sh          # démo guidée complète

La promesse crash-proof, démontrée

Journal SQLite à côté du pipeline (.python4_journal.db) : chaque étape est
committée avant de passer à la suivante.

Résultat réel de la démo (scripts/demo.sh) :
text

> [4/5] package : echo "artefact projet-fondateur construit"
  [OK] (0.0s)
> [5/5] deploiement : exit 7
  [ÉCHEC] (0.0s) — détail journalisé
[python4 pipeline] bloqué sur l'étape 'deploiement'.
  Reprendre : python4 pipeline pipeline.yml --resume 1797558314-... --skip deploiement

→ reprise :
  = [1/5] env-check : déjà validée dans le journal, on passe
  = [2/5] lint      : déjà validée dans le journal, on passe
  = [3/5] tests     : déjà validée dans le journal, on passe
  = [4/5] package   : déjà validée dans le journal, on passe
  - [5/5] deploiement : sautée (--skip)
[python4 pipeline] TERMINÉ — run complet.

Échec isolé, reprise exacte, zéro ré-exécution inutile, zéro perte :
c'est la même philosophie crash-proof que RDX-Agent, appliquée à la CI/CD.
Le rapport d'erreur enrichi (signature visuelle du lanceur)
text

=== RAPPORT D'ERREUR — Python 4 4.0.0 (DevOps Edition) ===
/home/demo/casse.py:2 — dans <module>
    z = 1 / 0
    # variables locales
    ma_variable = 42
ZeroDivisionError: division by zero

Fini le décodage mental de tracebacks : fichier, ligne, code incriminé et
valeurs des variables au moment du crash, pour chaque frame.
Format pipeline.yml
yaml

pipeline: mon-pipeline
steps:
  - name: tests
    cmd: python3 -m pytest -q tests
    timeout: 300          # secondes (défaut : 300)
  - name: audit-lourd
    cmd: make audit
    allow_fail: true      # l'échec ne bloque pas le pipeline

Parseur : PyYAML si installé, sinon parseur interne équivalent sur ce schéma
(les deux sont comparés par le selftest T5).
Selftest : 6/6 PASS
text

PASS  T1 signature (version + about signés Aissa Mohammedi Dgk)
PASS  T2 runner (timing/mémoire + rapport d'erreur enrichi)
PASS  T3 doctor (diagnostics complètes)
PASS  T4 init (échafaudage complet + dry-run pipeline)
PASS  T5 pipeline (échec isolé, reprise --skip, parseur YAML)
PASS  T6 env (détection clés manquantes puis conforme)

Structure du projet
text

python4-devops/
├── bin/python4          # lanceur exécutable (symlink-safe via realpath)
├── python4/
│   ├── branding.py      # identité, version, signature (Aissa Mohammedi Dgk)
│   ├── runner.py        # lanceur enrichi : rapport d'erreur + timing + mémoire
│   ├── doctor.py        # diagnostics DevOps
│   ├── scaffold.py      # python4 init : projet complet signé
│   ├── pipeline.py      # exécuteur CI/CD crash-proof + journal SQLite
│   ├── envtools.py      # .env vs .env.example
│   └── cli.py           # CLI (run/doctor/init/pipeline/env/about/version)
├── scripts/
│   ├── selftest.py      # 6 tests automatisés
│   └── demo.sh          # démo guidée (doctor, traceback, pipeline, reprise)
├── install.sh           # installe la commande `python4`
├── SIGNATURE.md         # certificat de signature produit
└── README.md

Signature

Produit : Python 4 4.0.0 — DevOps Edition · Édition Fondateur
Auteur et propriétaire de la signature : Aissa Mohammedi Dgk
La signature apparaît dans : --version, about, doctor, init, le
rapport d'erreur, le pipeline, chaque fichier scaffoldé, SIGNATURE.md et ce
README.
