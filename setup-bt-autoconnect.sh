#!/bin/bash
# setup-bt-autoconnect.sh
# Instala el servicio de auto-conexion Bluetooth para el MX Master 3.
# Correr en el MacBook con: bash setup-bt-autoconnect.sh

set -e
MAC="E3:B2:9A:BC:53:B1"

echo "[1/4] Creando script de conexion..."
sudo tee /usr/local/bin/mxmaster3-bt-connect.sh > /dev/null << 'SCRIPT'
#!/bin/bash
MAC="${1:-E3:B2:9A:BC:53:B1}"
MAX_INTENTOS=30
ESPERA_ENTRE_INTENTOS=2
TIMEOUT_POR_INTENTO=5

log() { echo "[mxmaster3-bt] $1" | systemd-cat -t mxmaster3-bt -p info; echo "[mxmaster3-bt] $1"; }

log "Esperando adaptador Bluetooth..."
for i in $(seq 1 15); do
    if bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
        log "Adaptador listo."
        break
    fi
    sleep 2
done

if bluetoothctl info "$MAC" 2>/dev/null | grep -q "Connected: yes"; then
    log "MX Master 3 ya conectado. Nada que hacer."
    exit 0
fi

log "Intentando conectar MX Master 3 ($MAC)..."
for i in $(seq 1 $MAX_INTENTOS); do
    log "Intento $i/$MAX_INTENTOS..."
    timeout $TIMEOUT_POR_INTENTO bluetoothctl connect "$MAC" 2>/dev/null
    if bluetoothctl info "$MAC" 2>/dev/null | grep -q "Connected: yes"; then
        log "Conectado en el intento $i."
        sleep 2
        DISPLAY_USER=$(loginctl list-sessions --no-legend 2>/dev/null | awk '{print $3}' | grep -v root | head -1)
        if [ -n "$DISPLAY_USER" ]; then
            log "Cargando preset input-remapper..."
            sudo -u "$DISPLAY_USER" \
                DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u "$DISPLAY_USER")/bus" \
                input-remapper-control --command autoload 2>/dev/null || true
        fi
        log "Listo."
        exit 0
    fi
    sleep $ESPERA_ENTRE_INTENTOS
done

log "No se pudo conectar despues de $MAX_INTENTOS intentos."
exit 1
SCRIPT
sudo chmod +x /usr/local/bin/mxmaster3-bt-connect.sh
echo "    OK"

echo "[2/4] Creando servicio systemd..."
sudo tee /etc/systemd/system/mxmaster3-bt-connect.service > /dev/null << SERVICE
[Unit]
Description=Conectar automaticamente el MX Master 3 via Bluetooth
After=bluetooth.target network.target
Wants=bluetooth.target

[Service]
Type=simple
ExecStart=/usr/local/bin/mxmaster3-bt-connect.sh ${MAC}
Restart=on-failure
RestartSec=15s
StartLimitIntervalSec=120s
StartLimitBurst=3

[Install]
WantedBy=multi-user.target
SERVICE
echo "    OK"

echo "[3/4] Habilitando servicio..."
sudo systemctl daemon-reload
sudo systemctl enable mxmaster3-bt-connect.service
echo "    OK"

echo "[4/4] Iniciando servicio ahora..."
sudo systemctl start mxmaster3-bt-connect.service
echo "    OK"

echo ""
echo "Listo. Logs en tiempo real:"
echo "  journalctl -u mxmaster3-bt-connect.service -f"
echo ""
echo "Para verificar estado:"
echo "  systemctl status mxmaster3-bt-connect.service"
