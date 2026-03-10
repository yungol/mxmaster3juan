#!/bin/bash
# ============================================================
# Instalador para MX Master 3 - Configuracion de Juan
# Instala Solaar + input-remapper y restaura las configs
# Soporta: Pop!_OS / COSMIC (USB Unifying)
#          Linux Mint / Cinnamon (Bluetooth, ej: MacBook T2)
#
# Incluye reconexion automatica:
#   - Al encender el equipo (udev hook)
#   - Al reanudar desde suspension (systemd sleep hook)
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

    info "Eliminando hooks de reconexion automatica..."
    sudo systemctl disable mxmaster3-resume.service 2>/dev/null || true
    sudo systemctl stop mxmaster3-resume.service 2>/dev/null || true
    sudo rm -f /etc/systemd/system/mxmaster3-resume.service
    sudo systemctl disable mxmaster3-bt-connect.service 2>/dev/null || true
    sudo systemctl stop mxmaster3-bt-connect.service 2>/dev/null || true
    sudo rm -f /etc/systemd/system/mxmaster3-bt-connect.service
    sudo udevadm control --reload-rules 2>/dev/null || true
    sudo rm -f /etc/udev/rules.d/99-mxmaster3-autoload.rules
    sudo rm -f /usr/local/bin/mxmaster3-autoload.sh
    sudo systemctl daemon-reload 2>/dev/null || true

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

# --- 1b. Detectar Desktop Environment ---
detect_de() {
    local de="${XDG_CURRENT_DESKTOP:-}"
    # Tambien revisar DESKTOP_SESSION como fallback
    if [ -z "$de" ]; then
        de="${DESKTOP_SESSION:-}"
    fi
    # Normalizar a minusculas
    de="$(echo "$de" | tr '[:upper:]' '[:lower:]')"

    if echo "$de" | grep -q "cinnamon"; then
        echo "cinnamon"
    elif echo "$de" | grep -q "cosmic"; then
        echo "cosmic"
    elif echo "$de" | grep -q "pop"; then
        echo "cosmic"
    else
        echo "unknown"
    fi
}

DETECTED_DE="$(detect_de)"

case "$DETECTED_DE" in
    cinnamon)
        # Cinnamon usa Ctrl+Alt+Left/Right para workspaces
        # Soporta tanto USB Unifying como Bluetooth (nombre distinto en cada caso)
        PRESET_FILE="mxJuanLinux-mint"
        PRESET_FILE_BT="mxJuanLinux-mint-bt"
        WORKSPACE_SHORTCUT="Ctrl+Alt+Left/Right"
        DE_LABEL="Linux Mint / Cinnamon"
        ;;
    cosmic)
        # COSMIC usa Ctrl+Super+Left/Right, solo USB Unifying
        PRESET_FILE="mxJuanLinux"
        PRESET_FILE_BT=""
        WORKSPACE_SHORTCUT="Ctrl+Super+Left/Right"
        DE_LABEL="Pop!_OS / COSMIC"
        ;;
    *)
        warn "No se pudo detectar el Desktop Environment (XDG_CURRENT_DESKTOP='${XDG_CURRENT_DESKTOP:-}')."
        warn "Usando preset por defecto: mxJuanLinux (COSMIC / Pop!_OS)"
        warn "Si tu DE es Cinnamon (Linux Mint), edita el preset manualmente."
        PRESET_FILE="mxJuanLinux"
        PRESET_FILE_BT=""
        WORKSPACE_SHORTCUT="Ctrl+Super+Left/Right"
        DE_LABEL="Desconocido (usando COSMIC como default)"
        ;;
esac

# MAC del MX Master 3 para auto-conexion Bluetooth
# Si no se provee como argumento, usar la MAC conocida del MacBook de Juan
# Para encontrar la MAC: bluetoothctl devices
MX_BT_MAC="${MX_BT_MAC:-E3:B2:9A:BC:53:B1}"

info "Desktop Environment detectado: $DE_LABEL"
info "Preset USB a instalar:        $PRESET_FILE"
[ -n "$PRESET_FILE_BT" ] && info "Preset Bluetooth a instalar:  $PRESET_FILE_BT"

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
cp "$INSTALL_DIR/config/input-remapper-2/xmodmap.json" "$HOME/.config/input-remapper-2/xmodmap.json"

# Copiar preset para receptor USB Unifying
cp "$INSTALL_DIR/config/input-remapper-2/presets/Logitech MX Master 3/${PRESET_FILE}.json" \
   "$HOME/.config/input-remapper-2/presets/Logitech MX Master 3/${PRESET_FILE}.json"
info "Preset USB copiado: $PRESET_FILE"

# Si hay preset para Bluetooth, copiarlo tambien
# Via BT el mouse aparece como "Logitech Wireless Mouse MX Master 3" (nombre diferente)
if [ -n "$PRESET_FILE_BT" ]; then
    mkdir -p "$HOME/.config/input-remapper-2/presets/Logitech Wireless Mouse MX Master 3"
    cp "$INSTALL_DIR/config/input-remapper-2/presets/Logitech Wireless Mouse MX Master 3/${PRESET_FILE_BT}.json" \
       "$HOME/.config/input-remapper-2/presets/Logitech Wireless Mouse MX Master 3/${PRESET_FILE_BT}.json"
    info "Preset Bluetooth copiado: $PRESET_FILE_BT"
fi

# Generar config.json con autoload para todos los modos de conexion disponibles
if [ -n "$PRESET_FILE_BT" ]; then
    # Cinnamon: registrar tanto USB como Bluetooth
    cat > "$HOME/.config/input-remapper-2/config.json" <<EOF
{
    "version": "2.0.1",
    "autoload": {
        "Logitech MX Master 3": "$PRESET_FILE",
        "Logitech Wireless Mouse MX Master 3": "$PRESET_FILE_BT"
    }
}
EOF
else
    # COSMIC: solo USB Unifying
    cat > "$HOME/.config/input-remapper-2/config.json" <<EOF
{
    "version": "2.0.1",
    "autoload": {
        "Logitech MX Master 3": "$PRESET_FILE"
    }
}
EOF
fi
info "Config de input-remapper restaurada."

# --- 7. Instalar hooks de reconexion automatica ---
# Problema: al encender o reanudar desde suspension, el daemon arranca antes
# de que el mouse Bluetooth se conecte, y los mapeos no se activan solos.
# Solucion: udev hook (conectar mouse) + systemd sleep hook (reanudar).

info "Instalando hook udev para reconexion automatica al conectar el mouse..."
sudo cp "$INSTALL_DIR/config/udev/mxmaster3-autoload.sh" /usr/local/bin/mxmaster3-autoload.sh
sudo chmod +x /usr/local/bin/mxmaster3-autoload.sh
sudo cp "$INSTALL_DIR/config/udev/99-mxmaster3-autoload.rules" /etc/udev/rules.d/99-mxmaster3-autoload.rules
sudo udevadm control --reload-rules
info "Regla udev instalada: el mouse se activara automaticamente al conectarse."

info "Instalando hook systemd para reconexion al reanudar desde suspension..."
sudo cp "$INSTALL_DIR/config/systemd/mxmaster3-resume.service" /etc/systemd/system/mxmaster3-resume.service
sudo systemctl daemon-reload
sudo systemctl enable mxmaster3-resume.service
info "Servicio de reanudacion instalado: los mapeos se restauraran al salir de suspension."

# Si es Bluetooth (Cinnamon), instalar tambien el servicio de auto-conexion BT
if [ -n "$PRESET_FILE_BT" ]; then
    info "Instalando script de auto-conexion Bluetooth (MAC: $MX_BT_MAC)..."
    # Copiar el script de conexion y sustituir la MAC
    sed "s/E3:B2:9A:BC:53:B1/$MX_BT_MAC/g" \
        "$INSTALL_DIR/config/systemd/mxmaster3-bt-connect.sh" \
        | sudo tee /usr/local/bin/mxmaster3-bt-connect.sh > /dev/null
    sudo chmod +x /usr/local/bin/mxmaster3-bt-connect.sh
    # Copiar el servicio y sustituir la MAC
    sed "s/E3:B2:9A:BC:53:B1/$MX_BT_MAC/g" \
        "$INSTALL_DIR/config/systemd/mxmaster3-bt-connect.service" \
        | sudo tee /etc/systemd/system/mxmaster3-bt-connect.service > /dev/null
    sudo systemctl daemon-reload
    sudo systemctl enable mxmaster3-bt-connect.service
    sudo systemctl start mxmaster3-bt-connect.service
    info "Servicio BT instalado y arrancado: el mouse se conectara automaticamente."
fi

# --- 8. Habilitar y reiniciar servicios ---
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

# --- 9. Cargar el preset en input-remapper ---
info "Cargando preset $PRESET_FILE en input-remapper..."
sleep 2
input-remapper-control --command autoload 2>/dev/null || true
info "Preset cargado."

# --- 10. Verificar ---
echo ""
echo "========================================="
echo " Instalacion completa!"
echo "========================================="
echo ""
info "Resumen:"
info "  Solaar:          $(solaar --version 2>&1 | head -1)"
info "  input-remapper:  $(input-remapper-control --version 2>&1 | head -1)"
info "  Desktop:         $DE_LABEL"
info "  Preset USB:      $PRESET_FILE  ->  Logitech MX Master 3"
if [ -n "$PRESET_FILE_BT" ]; then
    info "  Preset BT:       $PRESET_FILE_BT  ->  Logitech Wireless Mouse MX Master 3"
fi
info "  Accion:          Rueda lateral -> $WORKSPACE_SHORTCUT (cambiar workspace)"
info "  Auto-reconexion: udev hook + systemd sleep hook instalados"
if [ -n "$PRESET_FILE_BT" ]; then
    info "  Auto-BT:         conexion Bluetooth automatica (MAC: $MX_BT_MAC)"
fi
echo ""
info "El mouse ahora se reconectara automaticamente:"
info "  - Al encender el equipo: se conecta via Bluetooth y activa los mapeos"
info "  - Al reanudar desde suspension: reconecta BT y recarga los mapeos"
echo ""
info "Si acabas de instalar, cierra sesion y vuelve a entrar para que"
info "Solaar se inicie automaticamente."
echo ""
if [ -n "$PRESET_FILE_BT" ]; then
    warn "IMPORTANTE (Bluetooth): el origin_hash en el preset BT puede no coincidir"
    warn "con este equipo. Si la rueda lateral no responde, abri input-remapper-gtk,"
    warn "selecciona 'Logitech Wireless Mouse MX Master 3', re-graba los inputs"
    warn "y guarda el preset como: $PRESET_FILE_BT"
    echo ""
fi
info "Para verificar que funciona:"
info "  input-remapper-control --command autoload"
info "  journalctl -u input-remapper-daemon -n 20"
echo ""
info "Para desinstalar: $INSTALL_DIR/install.sh --uninstall"
