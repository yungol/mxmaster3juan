#!/bin/bash
# mxmaster3-autoload.sh
# Disparado por udev cuando el MX Master 3 se conecta (USB o Bluetooth).
# Espera un momento para que input-remapper-daemon registre el dispositivo,
# luego ejecuta autoload para activar los mapeos configurados.
#
# También lo usa el sleep hook al reanudar desde suspensión.

# Esperar a que el daemon esté listo y el dispositivo esté registrado
sleep 3

# Ejecutar autoload como el usuario que tiene la sesión gráfica activa
# (udev corre como root, necesitamos identificar al usuario de la sesión)
DISPLAY_USER=$(loginctl list-sessions --no-legend 2>/dev/null | awk '{print $3}' | grep -v root | head -1)

if [ -n "$DISPLAY_USER" ]; then
    sudo -u "$DISPLAY_USER" \
        DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u "$DISPLAY_USER")/bus" \
        input-remapper-control --command autoload 2>/dev/null || true
else
    # Fallback: intentar sin usuario específico
    input-remapper-control --command autoload 2>/dev/null || true
fi
