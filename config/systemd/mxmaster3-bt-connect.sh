#!/bin/bash
# mxmaster3-bt-connect.sh
# Conecta el MX Master 3 via Bluetooth al arrancar o reanudar.
# Usa timeout por intento para evitar que bluetoothctl se cuelgue.
# Una vez conectado, dispara input-remapper autoload.
#
# Uso: mxmaster3-bt-connect.sh <MAC>
# Ejemplo: mxmaster3-bt-connect.sh E3:B2:9A:BC:53:B1

MAC="${1:-E3:B2:9A:BC:53:B1}"
MAX_INTENTOS=30
ESPERA_ENTRE_INTENTOS=3   # segundos entre cada intento
TIMEOUT_POR_INTENTO=8     # segundos max que puede tardar cada bluetoothctl connect
ESPERA_INICIAL=15         # segundos a esperar antes del primer intento
                          # (deja que bluez intente primero; en T2 falla pero necesita tiempo)

log() { echo "[mxmaster3-bt] $1" | systemd-cat -t mxmaster3-bt -p info; echo "[mxmaster3-bt] $1"; }

# --- 1. Esperar a que el adaptador BT este activo ---
log "Esperando adaptador Bluetooth..."
for i in $(seq 1 15); do
    if bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
        log "Adaptador listo."
        break
    fi
    sleep 2
done

# --- 2. Espera inicial para que bluez intente auto-conectar primero ---
# El chip T2 de Apple no soporta RPA resolution, por lo que bluez falla
# al intentar auto-reconectar. Esperamos a que ese intento termine.
log "Esperando $ESPERA_INICIAL segundos antes del primer intento..."
sleep $ESPERA_INICIAL

# --- 3. Verificar que el mouse ya esta conectado ---
if bluetoothctl info "$MAC" 2>/dev/null | grep -q "Connected: yes"; then
    log "MX Master 3 ya conectado ($MAC). Nada que hacer."
    exit 0
fi

# --- 4. Loop de conexion con timeout por intento ---
log "Intentando conectar MX Master 3 ($MAC)..."
for i in $(seq 1 $MAX_INTENTOS); do
    log "Intento $i/$MAX_INTENTOS..."

    # timeout evita que bluetoothctl se cuelgue indefinidamente
    timeout $TIMEOUT_POR_INTENTO bluetoothctl connect "$MAC" 2>/dev/null
    EXIT_CODE=$?

    # Verificar conexion real (no confiar solo en el exit code de bluetoothctl)
    if bluetoothctl info "$MAC" 2>/dev/null | grep -q "Connected: yes"; then
        log "Conectado exitosamente en el intento $i."

        # --- 4. Disparar input-remapper autoload ---
        sleep 2
        DISPLAY_USER=$(loginctl list-sessions --no-legend 2>/dev/null | awk '{print $3}' | grep -v root | head -1)
        if [ -n "$DISPLAY_USER" ]; then
            log "Cargando preset input-remapper para usuario $DISPLAY_USER..."
            sudo -u "$DISPLAY_USER" \
                DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u "$DISPLAY_USER")/bus" \
                input-remapper-control --command autoload 2>/dev/null || true
        fi
        log "Listo."
        exit 0
    fi

    sleep $ESPERA_ENTRE_INTENTOS
done

log "No se pudo conectar el MX Master 3 despues de $MAX_INTENTOS intentos."
exit 1
