cat << 'EOF' > ~/.local/bin/python4
#!/usr/bin/env python3
import sys
import os
import code
from pathlib import Path

# S'assurer que le module python4 est dans sys.path
BASE_DIR = Path(__file__).resolve().parent.parent
if str(BASE_DIR) not in sys.path:
    sys.path.insert(0, str(BASE_DIR))

def lancer_invite_interactive():
    # Activer l'historique (flèches haut/bas) et la complétion Tab
    try:
        import readline
        import rlcompleter
        readline.parse_and_bind("tab: complete")
    except ImportError:
        pass

    banner = """==============================================================
  PYTHON 4 v4.0.0 — CONSOLE INTERACTIVE (REPL)
  Édition Fondateur — Aissa Mohammedi Dgk
==============================================================
Tapez du code Python ou 'exit()' pour quitter."""
    
    # Ouvrir l'invite interactive immédiatement et attendre la saisie
    code.interact(banner=banner)

if __name__ == "__main__":
    # 1. Sans argument (ou avec -i) : ouvrir directement l'invite >>>
    if len(sys.argv) == 1 or (len(sys.argv) == 2 and sys.argv[1] in ("-i", "repl")):
        lancer_invite_interactive()
    # 2. Avec argument (run, doctor, init, pipeline, about, etc.) : exécuter le CLI
    else:
        from python4.cli import main
        raise SystemExit(main())
EOF

chmod +x ~/.local/bin/python4
cp ~/.local/bin/python4 "$HOME/python4-test-lab/python4-devops/bin/python4" 2>/dev/null || true

export PATH="$HOME/.local/bin:$PATH"
python4
