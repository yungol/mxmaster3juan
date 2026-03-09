# mxmaster3juan

Backup portable de la configuración del **Logitech MX Master 3** en Linux.

Guarda las configs de [Solaar](https://pwr-solaar.github.io/Solaar/) e [input-remapper](https://github.com/sezanzeb/input-remapper) para poder restaurar todo en un equipo nuevo (o después de formatear) con un solo comando. El instalador detecta automáticamente el Desktop Environment y aplica el preset correcto.

## Equipos soportados

| Equipo | Distro / DE | Conexion | Nombre en Linux | Preset |
|--------|-------------|----------|-----------------|--------|
| PC 12400F | Pop!_OS / COSMIC | USB Unifying | `Logitech MX Master 3` | `mxJuanLinux` |
| MacBook Pro 2019 (T2) | Linux Mint / Cinnamon | Bluetooth | `Logitech Wireless Mouse MX Master 3` | `mxJuanLinux-mint-bt` |

> Via USB Unifying y via Bluetooth el mouse tiene nombres distintos en Linux. El instalador crea las entradas correctas para cada caso.

## Qué hace

La **rueda lateral (thumb wheel)** del MX Master 3 cambia de espacio de trabajo. El atajo depende del DE, detectado automáticamente:

| DE | Conexion | Rueda → adelante | Rueda → atrás |
|----|----------|-----------------|---------------|
| COSMIC (Pop!_OS) | USB Unifying | `Ctrl+Super+Left` | `Ctrl+Super+Right` |
| Cinnamon (Linux Mint) | Bluetooth | `Ctrl+Alt+Left` | `Ctrl+Alt+Right` |

## Instalación rápida

```bash
git clone https://github.com/TU_USUARIO/mxmaster3juan.git ~/projects/mxmaster3juan
cd ~/projects/mxmaster3juan
./install.sh
```

El instalador:
1. Detecta el Desktop Environment automáticamente
2. Instala **Solaar** e **input-remapper** via apt
3. Copia las configs a `~/.config/`
4. Habilita el daemon de input-remapper
5. Carga el preset correcto automáticamente

> Después de instalar, cierra sesión y vuelve a entrar para que Solaar se auto-inicie.

## Desinstalación

```bash
./install.sh --uninstall
```

## Requisitos

- Pop!_OS, Linux Mint o cualquier derivada de Debian con `apt`
- COSMIC o Cinnamon desktop (detectado automáticamente)
- Logitech MX Master 3 via USB Unifying o Bluetooth

## Documentación completa

Ver [instrucciones.md](instrucciones.md) para:
- Configuración detallada de Solaar e input-remapper
- Cómo recrear mapeos si cambia el `origin_hash`
- Desarrollo y sincronización de cambios
- Troubleshooting y problemas comunes

## Desarrollo

```bash
# Después de cambiar la config via GUI, sincronizar al proyecto:
cp ~/.config/solaar/config.yaml ~/projects/mxmaster3juan/config/solaar/
cp -r ~/.config/input-remapper-2/* ~/projects/mxmaster3juan/config/input-remapper-2/

# Guardar cambios:
git add -A && git commit -m "Descripción del cambio" && git push
```

## Licencia

Uso personal. Configuración específica para el setup de Juan.
