cat << 'EOF' > ~/etendre_python4.sh
#!/bin/bash
set -e

echo "=== 1. INSTALLATION DES DÉPENDANCES DEVOPS ==="
# Installation propre via APT (évite tout conflit PEP 668)
sudo apt update -y
sudo apt install -y python3-psutil python3-rich python3-pydantic python3-docker python3-pip

# Installation utilisateur des modules complémentaires PyPI
python3 -m pip install --user --break-system-packages --upgrade httpx pip-audit

echo "[+] Dépendances installées avec succès."

echo "=== 2. LOCALISATION DU MODULE CLI PYTHON 4 ==="
PY4_CLI="$HOME/python4-test-lab/python4-devops/python4/cli.py"

if [ ! -f "$PY4_CLI" ]; then
    PY4_CLI=$(find "$HOME" -maxdepth 4 -path "*/python4/cli.py" 2>/dev/null | head -n 1)
fi

if [ -z "$PY4_CLI" ]; then
    echo "[-] Fichier cli.py introuvable."
    exit 1
fi

echo "[*] Fichier cible : $PY4_CLI"
cp "$PY4_CLI" "${PY4_CLI}.avant_options.bak"

echo "=== 3. AJOUT DES COMMANDES TOP, PORT ET AUDIT ==="
python3 - "$PY4_CLI" << 'PYEOF'
import sys

target_file = sys.argv[1]
with open(target_file, "r", encoding="utf-8") as f:
    code = f.read()

fonctions_nouvelles = '''
def cmd_top():
    """Moniteur système direct."""
    try:
        import psutil
        cpu = psutil.cpu_percent(interval=0.5)
        mem = psutil.virtual_memory()
        disk = psutil.disk_usage('/')
        print("\033[1;32m[PYTHON 4 MONITOR SYSTEME]\033[0m")
        print(f" CPU Total : {cpu}%")
        print(f" RAM       : {mem.used // (1024*1024)} Mo / {mem.total // (1024*1024)} Mo ({mem.percent}%)")
        print(f" Disque /  : {disk.used // (1024*1024*1024)} Go / {disk.total // (1024*1024*1024)} Go ({disk.percent}%)")
    except Exception as err:
        print(f"Erreur top: {err}")
    return 0

def cmd_port(port_str):
    """Test rapide d'écoute socket."""
    import socket
    try:
        port = int(port_str)
        s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        s.settimeout(1.0)
        res = s.connect_ex(('127.0.0.1', port))
        s.close()
        if res == 0:
            print(f"\033[1;32m[PORT {port}] OUVERT / EN ÉCOUTE sur 127.0.0.1\033[0m")
        else:
            print(f"\033[1;31m[PORT {port}] FERMÉ / INACTIF sur 127.0.0.1\033[0m")
    except Exception as err:
        print(f"Erreur vérification port: {err}")
    return 0

def cmd_audit():
    """Audit sécurité CVE des dépendances."""
    import subprocess
    print("\033[1;34m[*] Lancement de pip-audit...\033[0m")
    return subprocess.run(["pip-audit"]).returncode
'''

# Insertion des fonctions au début si absentes
if "def cmd_top" not in code:
    code = fonctions_nouvelles + "\n" + code

# Branchement des arguments dans main()
hook = '''
    if len(sys.argv) > 1:
        c = sys.argv[1]
        if c == "top":
            return cmd_top()
        elif c == "port" and len(sys.argv) > 2:
            return cmd_port(sys.argv[2])
        elif c == "audit":
            return cmd_audit()
'''

if 'c == "top"' not in code:
    code = code.replace("def main():", "def main():" + hook, 1)

with open(target_file, "w", encoding="utf-8") as f:
    f.write(code)

print("[+] cli.py mis à jour et validé.")
PYEOF

python3 -m py_compile "$PY4_CLI"

echo "=== 4. TEST IMMÉDIAT ==="
python4 top
EOF
chmod +x ~/etendre_python4.sh
bash ~/etendre_python4.sh
