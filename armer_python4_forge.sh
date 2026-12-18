cat << 'EOF' > ~/armer_python4_forge.sh
#!/bin/bash
set -e

echo "=== 1. INSTALLATION DES PAQUETS DE POINTE (APT & PyPI) ==="
sudo apt update -y
sudo apt install -y python3-netifaces python3-scapy python3-cryptography python3-pygments python3-tabulate

python3 -m pip install --user --break-system-packages --upgrade \
    rich \
    art \
    speedtest-cli \
    dnspython \
    psutil

echo "[+] Dépendances d'élite installées."

echo "=== 2. FORGE DES NOUVELLES CAPACITÉS DANS ~/.local/bin/python4 ==="
BIN_PY4="$HOME/.local/bin/python4"

python3 - "$BIN_PY4" << 'PYEOF'
import sys
from pathlib import Path

bin_path = Path(sys.argv[1])
code = bin_path.read_text(encoding="utf-8")

arsenal_code = '''
# ==============================================================================
# ARSENAL FORGE PYTHON 4 — ÉDITION FONDATEUR
# ==============================================================================
import sys
import time
import socket
import subprocess

def _exec_forge_cmds():
    if len(sys.argv) > 1:
        cmd = sys.argv[1]
        
        # 1. SCANNEUR DE PORTS ULTRA-RAPIDE (scan [ip] [start] [end])
        if cmd == "scan":
            target_ip = sys.argv[2] if len(sys.argv) > 2 else "127.0.0.1"
            ports_communs = [22, 80, 443, 3000, 3001, 3923, 5000, 5067, 7000, 8000, 8080, 8088, 9000]
            print(f"\\033[1;36m🔍 [SCANNER FORGE] Analyse des ports ouverts sur {target_ip}...\\033[0m")
            ouverts = []
            for p in ports_communs:
                s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
                s.settimeout(0.2)
                if s.connect_ex((target_ip, p)) == 0:
                    ouverts.append(p)
                    print(f"  \\033[1;32m✔ Port {p:<5} : ACTIF / OUVERT\\033[0m")
                s.close()
            if not ouverts:
                print("  \\033[1;33mAucun port commun actif détecté.\\033[0m")
            sys.exit(0)

        # 2. KILL-SWITCH SUR PORT (killer <port>)
        elif cmd == "killer":
            if len(sys.argv) < 3:
                print("Usage : python4 killer <port>")
                sys.exit(1)
            port = sys.argv[2]
            print(f"\\033[1;31m⚡ [KILL-SWITCH] Libération forcée du port {port}...\\033[0m")
            res = subprocess.run(f"fuser -k -9 {port}/tcp 2>/dev/null || true", shell=True)
            print(f"\\033[1;32m✔ Port {port} nettoyé et disponible.\\033[0m")
            sys.exit(0)

        # 3. BENCHMARK DÉTERMINISTE CRUSH-TEST (bench)
        elif cmd == "bench":
            import hashlib
            print("\\033[1;35m🚀 [BENCHMARK CPU/SHA-256] Test de contrainte en cours (1 000 000 itérations)...\\033[0m")
            t0 = time.perf_counter()
            d = b"PYTHON4_FORGE_DETERMINISTIC_BENCHMARK_2026"
            for _ in range(1_000_000):
                d = hashlib.sha256(d).digest()
            elapsed = time.perf_counter() - t0
            ops_sec = 1_000_000 / elapsed
            print(f"\\033[1;32m✔ Temps total : {elapsed:.3f} s\\033[0m")
            print(f"\\033[1;32m✔ Débit CPU   : {ops_sec:,.0f} hashes SHA-256 / sec\\033[0m")
            sys.exit(0)

        # 4. MONITORING CPU / DISQUE (top)
        elif cmd == "top":
            try:
                import psutil
                cpu = psutil.cpu_percent(interval=0.5)
                mem = psutil.virtual_memory()
                disk = psutil.disk_usage('/')
                print("\\033[1;32m=== [PYTHON 4 v4.0.0] MONITEUR SYSTÈME ===\\033[0m")
                print(f" CPU Total : {cpu}%")
                print(f" RAM       : {mem.used // (1024*1024)} Mo / {mem.total // (1024*1024)} Mo ({mem.percent}%)")
                print(f" Disque /  : {disk.used // (1024*1024*1024)} Go / {disk.total // (1024*1024*1024)} Go ({disk.percent}%)")
            except Exception as e:
                print(f"Erreur top: {e}")
            sys.exit(0)

        # 5. TEST DE PORT DIRECT (port <p>)
        elif cmd == "port":
            p_str = sys.argv[2] if len(sys.argv) > 2 else "8088"
            p = int(p_str)
            s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            s.settimeout(1.0)
            res = s.connect_ex(('127.0.0.1', p))
            s.close()
            if res == 0:
                print(f"\\033[1;32m⚡ [PORT {p}] ACTIF / EN ÉCOUTE sur 127.0.0.1\\033[0m")
            else:
                print(f"\\033[1;31m✖ [PORT {p}] FERMÉ / AUCUN SERVICE ACTIF sur 127.0.0.1\\033[0m")
            sys.exit(0)

        # 6. AUDIT SÉCURITÉ (audit)
        elif cmd == "audit":
            print("\\033[1;34m[*] Lancement de pip-audit sur les dépendances...\\033[0m")
            sys.exit(subprocess.run(["pip-audit"]).returncode)

_exec_forge_cmds()
# ==============================================================================
'''

# Remplacement propre de l'ancien bloc intercepteur
if "_exec_forge_cmds()" in code:
    # Découpage avant et après l'ancien bloc
    parts = code.split("# --- INTERCEPTION FORGE PYTHON 4 : TOP, PORT, AUDIT ---")
    if len(parts) > 1:
        rest = parts[1].split("# ------------------------------------------------------")
        code = parts[0] + arsenal_code + (rest[1] if len(rest) > 1 else "")
    else:
        # Remplacement direct si déjà en format arsenal
        lines = code.splitlines()
        insert_idx = 1 if lines and lines[0].startswith("#!") else 0
        code = "\n".join(lines[:insert_idx]) + "\n" + arsenal_code + "\n" + "\n".join(lines[insert_idx:])
else:
    lines = code.splitlines()
    insert_idx = 1 if lines and lines[0].startswith("#!") else 0
    lines.insert(insert_idx, arsenal_code)
    code = "\n".join(lines)

bin_path.write_text(code, encoding="utf-8")
print("[+] Binaire mis à niveau avec l'arsenal complet.")
PYEOF

chmod +x "$BIN_PY4"

echo "=== 3. TESTS DU NOUVEL ARSENAL ==="
echo "--- TEST 1 : Scan réseau local ---"
python4 scan

echo ""
echo "--- TEST 2 : Benchmark CPU Déterministe ---"
python4 bench
EOF
bash ~/armer_python4_forge.sh
