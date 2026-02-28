# mxmaster3juan

Backup portable de la configuración del **Logitech MX Master 3** en **Linux con Pop!_OS / COSMIC**.

Guarda las configs de [Solaar](https://pwr-solaar.github.io/Solaar/) e [input-remapper](https://github.com/sezanzeb/input-remapper) para poder restaurar todo en un equipo nuevo (o después de formatear) con un solo comando.

## Qué hace

La **rueda lateral (thumb wheel)** del MX Master 3 cambia de espacio de trabajo:

| Acción | Atajo generado | Resultado en COSMIC |
|--------|---------------|---------------------|
| Rueda lateral → adelante | `Ctrl+Super+Left` | Workspace anterior |
| Rueda lateral → atrás | `Ctrl+Super+Right` | Workspace siguiente |

## Instalación rápida

```bash
git clone https://github.com/TU_USUARIO/mxmaster3juan.git ~/projects/mxmaster3juan
cd ~/projects/mxmaster3juan
./install.sh
```

El instalador:
1. Instala **Solaar** e **input-remapper** via apt
2. Copia las configs a `~/.config/`
3. Habilita el daemon de input-remapper
4. Carga el preset automáticamente

> Después de instalar, cierra sesión y vuelve a entrar para que Solaar se auto-inicie.

## Desinstalación

```bash
./install.sh --uninstall
```

## Requisitos

- Pop!_OS / Ubuntu (o derivada de Debian con `apt`)
- COSMIC desktop (los atajos son específicos de COSMIC)
- Logitech MX Master 3 + receptor Unifying USB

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
