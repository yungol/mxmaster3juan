#!/bin/bash
# ============================================================
# Instalador para MX Master 3 - Configuracion de Juan
# Instala Solaar + input-remapper y restaura las configs
# ============================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_NAME="mxmaster3juan"
INSTALL_DIR="$HOME/projects/$PROJECT_NAME"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

# ===================== DESINSTALAR =====================
if [ "$1" = "--uninstall" ]; then
    echo "=============================="
    echo " Desinstalando MX Master 3"
    echo "=============================="

    info "Deteniendo input-remapper..."
    sudo systemctl stop input-remapper-daemon 2>/dev/null || true
    input-remapper-control --command stop-all 2>/dev/null || true

    info "Removiendo paquetes..."
    sudo apt remove -y input-remapper solaar 2>/dev/null || true
    sudo apt autoremove -y 2>/dev/null || true

    info "Limpiando configs..."
    rm -rf "$HOME/.config/input-remapper-2"
    rm -rf "$HOME/.config/solaar"

    info "Desinstalacion completa."
    info "El directorio del proyecto ($INSTALL_DIR) NO se elimino."
    exit 0
fi

# ===================== INSTALAR =====================
echo "========================================="
echo " Instalador MX Master 3 - Juan"
echo " Instala Solaar + input-remapper"
echo " y restaura la configuracion"
echo "========================================="
echo ""

# --- 1. Verificar que estamos en Linux ---
if [ "$(uname)" != "Linux" ]; then
    error "Este script solo funciona en Linux."
    exit 1
fi

# --- 2. Copiar archivos al destino si es necesario ---
if [ "$SCRIPT_DIR" != "$INSTALL_DIR" ]; then
    info "Copiando proyecto a $INSTALL_DIR..."
    mkdir -p "$INSTALL_DIR"
    rsync -a --exclude='.git' "$SCRIPT_DIR/" "$INSTALL_DIR/"
    info "Proyecto copiado. Ejecutando desde $INSTALL_DIR..."
    exec "$INSTALL_DIR/install.sh"
fi

# --- 3. Instalar Solaar ---
info "Instalando Solaar..."
if dpkg -l solaar &>/dev/null 2>&1 && dpkg -l solaar | grep -q '^ii'; then
    info "Solaar ya esta instalado: $(solaar --version 2>&1 | head -1)"
else
    sudo apt update
    sudo apt install -y solaar
    info "Solaar instalado: $(solaar --version 2>&1 | head -1)"
fi

# --- 4. Instalar input-remapper ---
info "Instalando input-remapper..."
if dpkg -l input-remapper &>/dev/null 2>&1 && dpkg -l input-remapper | grep -q '^ii'; then
    info "input-remapper ya esta instalado: $(input-remapper-control --version 2>&1 | head -1)"
else
    sudo apt update
    sudo apt install -y input-remapper
    info "input-remapper instalado: $(input-remapper-control --version 2>&1 | head -1)"
fi

# --- 5. Restaurar configuracion de Solaar ---
info "Restaurando configuracion de Solaar..."
mkdir -p "$HOME/.config/solaar"
cp "$INSTALL_DIR/config/solaar/config.yaml" "$HOME/.config/solaar/config.yaml"
info "Config de Solaar restaurada."

# --- 6. Restaurar configuracion de input-remapper ---
info "Restaurando configuracion de input-remapper..."
mkdir -p "$HOME/.config/input-remapper-2/presets/Logitech MX Master 3"
cp "$INSTALL_DIR/config/input-remapper-2/config.json" "$HOME/.config/input-remapper-2/config.json"
cp "$INSTALL_DIR/config/input-remapper-2/xmodmap.json" "$HOME/.config/input-remapper-2/xmodmap.json"
cp "$INSTALL_DIR/config/input-remapper-2/presets/Logitech MX Master 3/mxJuanLinux.json" \
   "$HOME/.config/input-remapper-2/presets/Logitech MX Master 3/mxJuanLinux.json"
info "Config de input-remapper restaurada."

# --- 7. Habilitar y reiniciar servicios ---
info "Habilitando input-remapper-daemon..."
sudo systemctl enable input-remapper-daemon
sudo systemctl restart input-remapper-daemon
info "input-remapper-daemon activo."

# Solaar se auto-inicia via XDG autostart (/etc/xdg/autostart/solaar.desktop)
# Verificar que el archivo existe
if [ -f /etc/xdg/autostart/solaar.desktop ]; then
    info "Solaar se auto-inicia via XDG autostart (OK)."
else
    warn "No se encontro /etc/xdg/autostart/solaar.desktop"
    warn "Puede que necesites iniciar Solaar manualmente: solaar --window=hide &"
fi

# --- 8. Cargar el preset en input-remapper ---
info "Cargando preset mxJuanLinux en input-remapper..."
sleep 2
input-remapper-control --command autoload 2>/dev/null || true
info "Preset cargado."

# --- 9. Verificar ---
echo ""
echo "========================================="
echo " Instalacion completa!"
echo "========================================="
echo ""
info "Resumen:"
info "  Solaar:          $(solaar --version 2>&1 | head -1)"
info "  input-remapper:  $(input-remapper-control --version 2>&1 | head -1)"
info "  Preset:          mxJuanLinux (autoload para Logitech MX Master 3)"
info "  Accion:          Rueda lateral -> Ctrl+Super+Left/Right (cambiar workspace)"
echo ""
info "Si acabas de instalar, cierra sesion y vuelve a entrar para que"
info "Solaar se inicie automaticamente."
echo ""
info "Para verificar que funciona:"
info "  solaar show"
info "  input-remapper-control --command autoload"
info "  journalctl -u input-remapper-daemon -n 20"
echo ""
info "Para desinstalar: $INSTALL_DIR/install.sh --uninstall"
