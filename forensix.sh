#!/usr/bin/env bash

set -Eeuo pipefail

VERSION="1.0"
LOGFILE="/var/log/forensix.log"
REPORT_DIR="./reports"
DRY_RUN=false

mkdir -p "$REPORT_DIR"

# ===== COLORES =====
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# ===== LOG =====
exec > >(tee -a "$LOGFILE") 2>&1

# ===== ERROR HANDLER =====
trap 'echo -e "${RED}[ERROR] Línea $LINENO${NC}"' ERR

# ===== VALIDACIÓN ROOT =====
[[ "$EUID" -ne 0 ]] && echo "Usa sudo" && exit 1

# ===== DETECTAR DISTRO =====
source /etc/os-release
DISTRO=$ID

case "$DISTRO" in
    ubuntu|debian|kali|parrot) PKG="apt-get" ;;
    *) echo "Distro no soportada"; exit 1 ;;
esac

# ===== FUNCIONES BASE =====
log() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

run_cmd() {
    if $DRY_RUN; then
        echo "[DRY-RUN] $*"
    else
        eval "$@"
    fi
}

install_pkgs() {
    log "Instalando: $*"
    run_cmd "$PKG install -y $*"
}

verify() {
    echo -e "\n[INFO] Verificando herramientas instaladas...\n"

    for tool in "$@"; do
        if command -v "$tool" &>/dev/null; then
            path=$(command -v "$tool")
            echo -e "\033[0;32m✔ $tool\033[0m -> $path"
        else
            echo -e "\033[0;31m✖ $tool NO instalado\033[0m"
        fi
    done

    echo ""
}

# ===== MÓDULOS =====
install_memory() {
    log "Instalando Volatility3"
    install_pkgs python3 python3-pip git

    run_cmd "cd /opt && git clone https://github.com/volatilityfoundation/volatility3.git || true"
    run_cmd "cd /opt/volatility3 && pip3 install --break-system-packages -r requirements.txt || true"
    run_cmd "ln -sf /opt/volatility3/vol.py /usr/local/bin/volatility3"

    verify volatility3
}

install_network() {
    install_pkgs wireshark tcpdump nmap tshark
    verify nmap wireshark
}

install_disk() {
    install_pkgs autopsy sleuthkit testdisk scalpel
    verify autopsy testdisk photorec scalpel
}

install_system() {
    install_pkgs chkrootkit rkhunter lynis
    verify lynis
}

install_acquisition() {
    install_pkgs dc3dd guymager exfat-fuse exfatprogs
    verify dc3dd guymager
}

# ===== PERFILES =====
profile_minimal() {
    install_network
    install_system
}

profile_lab() {
    install_memory
    install_disk
    install_network
}

profile_full() {
    install_acquisition
    install_disk
    install_network
    install_system
    install_memory
}

# ===== REPORTE =====
generate_report() {
    local file="$REPORT_DIR/report_$(date +%s).json"

    echo "{" > "$file"
    echo "\"timestamp\":\"$(date)\"," >> "$file"
    echo "\"distro\":\"$DISTRO\"," >> "$file"
    echo "\"status\":\"completed\"" >> "$file"
    echo "}" >> "$file"

    log "Reporte generado: $file"
}

# ===== HELP =====
help() {
    echo "Forensix v$VERSION"
    echo ""
    echo "Uso:"
    echo "  forensix install [modulo]"
    echo "  forensix profile [minimal|lab|full]"
    echo "  forensix --dry-run"
    echo ""
}

# ===== CLI =====
case "${1:-}" in

    install)
        case "${2:-}" in
            memory) install_memory ;;
            network) install_network ;;
            disk) install_disk ;;
            system) install_system ;;
            acquisition) install_acquisition ;;
            *) echo "Módulo inválido" ;;
        esac
        ;;

    profile)
        case "${2:-}" in
            minimal) profile_minimal ;;
            lab) profile_lab ;;
            full) profile_full ;;
            *) echo "Perfil inválido" ;;
        esac
        ;;

    --dry-run)
        DRY_RUN=true
        log "Modo simulación activado"
        ;;

    *)
        help
        ;;
esac

generate_report
log "✔ Finalizado"
