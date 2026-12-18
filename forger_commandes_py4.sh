cat << 'EOF' > ~/forger_commandes_py4.sh
#!/bin/bash
set -e

echo "=== 1. LOCALISATION DU BINAIRE ET DU MODULE ==="
BIN_PY4="$HOME/.local/bin/python4"
CLI_PY4="$HOME/python4-test-lab/python4-devops/python4/cli.py"

if [ ! -f "$CLI_PY4" ]; then
    CLI_PY4=$(find "$HOME" -maxdepth 4 -path "*/python4/cli.py" 2>/dev/null | head -n 1)
fi

echo "[*] Binaire : $BIN_PY4"
echo "[*] CLI     : $CLI_PY4"

echo "=== 2. INJECTION DIRECTE DANS LE LANCEUR EXÉCUTABLE ==="
# On injecte l'interception directement dans ~/.local/bin/python4 pour une priorité absolue
python3 - << 'PYEOF'
import sys
from pathlib import Path

bin_path = Path.home() / ".local/bin/python4"
if not bin_path.exists():
    print("[-] Binaire ~/.local/bin/python4 introuvable.")
    sys.exit(0)

code = bin_path.read_text(encoding="utf-8")

intercepteur = '''
# --- INTERCEPTION FORGE PYTHON 4 : TOP, PORT, AUDIT ---
import sys

def _exec_forge_cmds():
    if len(sys.argv) > 1:
        c = sys.argv[1]
        if c == "top":
            try:
                import psutil
                cpu = psutil.cpu_percent(interval=0.5)
                mem = psutil.virtual_memory()
                disk = psutil.disk_usage('/')
                print("\033[1;32m=== [PYTHON 4 v4.0.0] MONITEUR SYSTÈME ===\033[0m")
                print(f" CPU Total : {cpu}%")
                print(f" RAM       : {mem.used // (1024*1024)} Mo / {mem.total // (1024*1024)} Mo ({mem.percent}%)")
                print(f" Disque /  : {disk.used // (1024*1024*1024)} Go / {disk.total // (1024*1024*1024)} Go ({disk.percent}%)")
            except ImportError:
                print("[-] psutil manquant. Installez avec: sudo apt install python3-psutil")
            except Exception as e:
                print(f"Erreur top: {e}")
            sys.exit(0)
            
        elif c == "port":
            p_str = sys.argv[2] if len(sys.argv) > 2 else "8088"
            import socket
            try:
                p = int(p_str)
                s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
                s.settimeout(1.0)
                res = s.connect_ex(('127.0.0.1', p))
                s.close()
                if res == 0:
                    print(f"\033[1;32m⚡ [PORT {p}] ACTIF / EN ÉCOUTE sur 127.0.0.1\033[0m")
                else:
                    print(f"\033[1;31m✖ [PORT {p}] FERMÉ / AUCUN SERVICE ACTIF sur 127.0.0.1\033[0m")
            except Exception as e:
                print(f"Erreur test port: {e}")
            sys.exit(0)
            
        elif c == "audit":
            import subprocess
            print("\033[1;34m[*] Lancement de pip-audit sur les paquets DevOps...\033[0m")
            sys.exit(subprocess.run(["pip-audit"]).returncode)

_exec_forge_cmds()
# ------------------------------------------------------
'''

if "_exec_forge_cmds()" not in code:
    # Inséré juste après les imports initiaux ou le shebang
    lines = code.splitlines()
    insert_idx = 1 if lines and lines[0].startswith("#!") else 0
    lines.insert(insert_idx, intercepteur)
    bin_path.write_text("\n".join(lines), encoding="utf-8")
    print("[+] Intercepteur forgé avec succès dans ~/.local/bin/python4.")
else:
    print("[*] Intercepteur déjà présent.")
PYEOF

chmod +x "$BIN_PY4"

echo "=== 3. VÉRIFICATION FORGE EN DIRECT ==="
echo "--- TEST 1 : python4 top ---"
python4 top

echo ""
echo "--- TEST 2 : python4 port 8088 (iPhoxus QEMU) ---"
python4 port 8088

echo ""
echo "--- TEST 3 : python4 port 3001 (AK Phone) ---"
python4 port 3001
EOF
bash ~/forger_commandes_py4.sh
