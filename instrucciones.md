# Logitech MX Master 3 - Proyecto mxmaster3juan

## Que es esto?

Backup portable de la configuracion del **Logitech MX Master 3** en **Linux con Pop!_OS / COSMIC**. Guarda las configs de Solaar e input-remapper para poder restaurar todo en un equipo nuevo (o despues de formatear) con un solo comando.

### Que hace la configuracion actual

La **rueda lateral (thumb wheel)** del MX Master 3 cambia de espacio de trabajo horizontal:
- Rueda lateral hacia adelante → **Ctrl+Super+Left** (workspace anterior)
- Rueda lateral hacia atras → **Ctrl+Super+Right** (workspace siguiente)

Esto funciona con **COSMIC desktop** en Pop!_OS.


## Estructura del proyecto

```
mxmaster3juan/
  config/
    solaar/
      config.yaml                    - Config de Solaar (DPI, smart shift, etc.)
    input-remapper-2/
      config.json                    - Config global (autoload del preset)
      xmodmap.json                   - Mapa de teclas del sistema
      presets/
        Logitech MX Master 3/
          mxJuanLinux.json           - Preset: rueda lateral -> cambiar workspace
  install.sh                         - Instalador automatico
  package.sh                         - Empaquetador (.tar.gz)
  instrucciones.md                   - Este archivo
```


## Requisitos previos

- **Distro**: Pop!_OS / Ubuntu / cualquier derivada de Debian con `apt`
- **Desktop**: COSMIC (Pop!_OS) — los atajos `Ctrl+Super+Left/Right` son especificos de COSMIC
- **Paquetes del sistema**: `rsync`, `bash`, `systemctl` (vienen preinstalados en Pop!_OS)
- **Hardware**: Logitech MX Master 3 + receptor Unifying USB (o Bluetooth, no testeado)
- **Permisos**: el instalador necesita `sudo` para instalar paquetes y habilitar servicios


## Instalacion rapida (equipo nuevo o despues de formatear)

### Opcion 1 — Desde el repositorio (recomendado)

```bash
git clone https://github.com/TU_USUARIO/mxmaster3juan.git ~/projects/mxmaster3juan
cd ~/projects/mxmaster3juan
./install.sh
```

### Opcion 2 — Desde un paquete tar.gz

```bash
tar xzf mxmaster3juan-FECHA.tar.gz
cd mxmaster3juan
./install.sh
```

El instalador hace todo automaticamente:
1. Instala **Solaar** via apt (si no esta instalado)
2. Instala **input-remapper** via apt (si no esta instalado)
3. Copia la config de Solaar a `~/.config/solaar/`
4. Copia la config de input-remapper a `~/.config/input-remapper-2/`
5. Habilita y reinicia el servicio `input-remapper-daemon`
6. Carga el preset `mxJuanLinux` automaticamente

**Despues de instalar**, cierra sesion y vuelve a entrar para que Solaar se auto-inicie.


## Comandos utiles

```bash
# Ver estado del mouse en Solaar
solaar show

# Ver estado de input-remapper
systemctl status input-remapper-daemon
journalctl -u input-remapper-daemon -n 20

# Recargar preset despues de editar el JSON
input-remapper-control --command autoload

# Abrir GUI de input-remapper (para editar visualmente)
input-remapper-gtk

# Abrir GUI de Solaar
solaar

# Crear paquete de backup
~/projects/mxmaster3juan/package.sh

# Desinstalar todo
~/projects/mxmaster3juan/install.sh --uninstall
```


## Como funciona

### Software involucrado

1. **Solaar** (paquete apt: `solaar`)
   - Administra dispositivos Logitech via receptor Unifying
   - Configura DPI, smart shift, scroll mode, etc.
   - Se auto-inicia via XDG autostart (`/etc/xdg/autostart/solaar.desktop`)
   - Config en: `~/.config/solaar/config.yaml`

2. **input-remapper** (paquete apt: `input-remapper`)
   - Remapea botones/ejes de cualquier dispositivo de entrada
   - Corre como daemon del sistema (`input-remapper-daemon.service`)
   - Autoload: al detectar el MX Master 3, carga el preset automaticamente
   - Config en: `~/.config/input-remapper-2/`

### Conexion del mouse

- El MX Master 3 se conecta via **receptor Unifying USB** (Logitech, USB ID `046d:C52B`)
- Tambien soporta Bluetooth, pero este proyecto usa el receptor USB
- Solaar lo detecta automaticamente en cualquier puerto USB
- input-remapper lo detecta por nombre: "Logitech MX Master 3"
- **No necesita configuracion de puerto** — ambos programas auto-detectan

### Datos del dispositivo

| Dato | Valor |
|------|-------|
| Nombre | MX Master 3 Wireless Mouse |
| Protocolo | HID++ 4.5 |
| WPID | 4082 |
| Model ID | B02340820000 |
| Serial | B110279B |
| DPI | 1000 |
| Smart Shift | Velocidad 10, Modo Ratchet |
| High-res scroll | Activado |
| Receptor | Logitech Unifying (046d:C52B) |


## Configuracion de Solaar (config.yaml)

La config de Solaar controla las propiedades del hardware del mouse:

| Propiedad | Valor | Descripcion |
|-----------|-------|-------------|
| dpi | 0x3e8 (1000) | Sensibilidad del mouse |
| smart-shift | 0xa (10) | Velocidad para cambiar a scroll libre |
| scroll-ratchet | 0x2 | Modo ratchet (con clics) |
| hires-scroll-mode | false | Scroll normal (no hi-res) |
| hires-smooth-resolution | true | Resolucion suave activada |
| thumb-scroll-invert | false | Rueda lateral sin invertir |
| thumb-scroll-mode | false | Rueda lateral modo normal |
| divert-keys | todos 0x0 | Ningun boton desviado |
| reprogrammable-keys | todos default | Botones en sus funciones originales |

### Como cambiar DPI u otras opciones

Opcion 1 — GUI:
```bash
solaar
```

Opcion 2 — Linea de comandos:
```bash
# Ver configuracion actual
solaar show

# Cambiar DPI (ejemplo: 1200)
solaar config "MX Master 3" dpi 1200
```

Opcion 3 — Editar `~/.config/solaar/config.yaml` directamente y reiniciar Solaar.

**Importante**: Si cambias la config de Solaar, actualiza tambien el backup:
```bash
cp ~/.config/solaar/config.yaml ~/projects/mxmaster3juan/config/solaar/
```


## Configuracion de input-remapper (mxJuanLinux.json)

### Que hace el preset

El preset `mxJuanLinux` tiene 2 mapeos:

| Input | Output | Descripcion |
|-------|--------|-------------|
| Thumb wheel scroll derecha (type:2, code:6 threshold:1 + code:12 threshold:1) | `Control_L+Super_L+Left` | Workspace anterior |
| Thumb wheel scroll izquierda (type:2, code:6 threshold:-1 + code:12 threshold:-1) | `Control_L+Super_L+Right` | Workspace siguiente |

Ambos mapeos usan:
- `target_uinput`: keyboard
- `mapping_type`: key_macro
- `release_timeout`: 0.3 segundos

### El origin_hash

El campo `origin_hash` (`b75c34fdf04807e56300126108f74e8f`) identifica el dispositivo de entrada especifico. Si input-remapper no reconoce el hash en un equipo nuevo:

1. Abrir `input-remapper-gtk`
2. Seleccionar "Logitech MX Master 3"
3. Recrear los mapeos manualmente (ver seccion siguiente)
4. Guardar con el nombre `mxJuanLinux`

### Como recrear los mapeos manualmente (si el hash cambia)

1. Abrir `input-remapper-gtk`
2. Seleccionar el dispositivo "Logitech MX Master 3"
3. Crear nuevo preset o editar `mxJuanLinux`
4. **Mapeo 1** (workspace anterior):
   - Click en "Record input", mueve la rueda lateral hacia adelante
   - Target: keyboard
   - Output: `Control_L+Super_L+Left`
   - Release timeout: 0.3
5. **Mapeo 2** (workspace siguiente):
   - Click en "Record input", mueve la rueda lateral hacia atras
   - Target: keyboard
   - Output: `Control_L+Super_L+Right`
   - Release timeout: 0.3
6. Click "Apply"
7. En config (icono engranaje), activar "Autoload" para este dispositivo

### Como editar el preset sin GUI

Editar directamente el JSON:
```bash
nano ~/.config/input-remapper-2/presets/Logitech\ MX\ Master\ 3/mxJuanLinux.json
```

Despues de editar, recargar:
```bash
input-remapper-control --command autoload
```

**Importante**: Si cambias la config de input-remapper, actualiza el backup:
```bash
cp -r ~/.config/input-remapper-2/* ~/projects/mxmaster3juan/config/input-remapper-2/
```


## Autoload (carga automatica)

El archivo `config.json` define que el preset `mxJuanLinux` se carga automaticamente cuando se detecta el MX Master 3:

```json
{
    "version": "2.0.1",
    "autoload": {
        "Logitech MX Master 3": "mxJuanLinux"
    }
}
```

El servicio `input-remapper-daemon` corre a nivel de sistema y se encarga de:
1. Detectar cuando se conecta el mouse
2. Cargar el preset asignado automaticamente
3. Inyectar los keycodes remapeados


## Atajos de teclado de COSMIC para workspaces

Los mapeos del mouse envian estas combinaciones, que COSMIC interpreta como:

| Atajo | Accion en COSMIC |
|-------|------------------|
| `Ctrl+Super+Left` | Ir al workspace de la izquierda |
| `Ctrl+Super+Right` | Ir al workspace de la derecha |

Si cambias de desktop environment, estos atajos pueden ser diferentes. Revisa la configuracion de tu DE y ajusta los `output_symbol` en el preset.


## Info del sistema original

- **Distro**: Pop!_OS con COSMIC desktop
- **Audio**: PipeWire
- **Python**: 3.12
- **Usuario**: juan
- **Solaar**: 1.1.11+dfsg-2 (apt)
- **input-remapper**: 2.0.1-1 (apt)
- **Receptor USB**: Logitech Unifying (046d:C52B)
- **Mouse**: MX Master 3 (HID++ 4.5, WPID 4082)


## Problemas comunes

**El mouse no se detecta en Solaar:**
- Verificar que el receptor Unifying esta conectado: `lsusb | grep Logitech`
- Reiniciar Solaar: cerrar y volver a abrir, o `killall solaar && solaar --window=hide &`

**La rueda lateral no cambia workspace:**
- Verificar que input-remapper esta corriendo: `systemctl status input-remapper-daemon`
- Verificar que el preset esta cargado: `input-remapper-control --command autoload`
- Abrir `input-remapper-gtk` y verificar que el preset `mxJuanLinux` esta activo
- Si el `origin_hash` cambio, recrear los mapeos (ver seccion arriba)

**input-remapper no detecta el mouse:**
- Puede que el nombre del dispositivo sea ligeramente diferente
- Abrir `input-remapper-gtk` para ver el nombre exacto
- Si es diferente, editar `config.json` con el nombre correcto

**Los atajos no funcionan en tu DE:**
- En COSMIC: `Ctrl+Super+Left/Right` cambia workspace. Si usas otro DE, busca los atajos correctos y edita el preset.

**Despues de formatear, Solaar no arranca:**
- Cierra sesion y vuelve a entrar (Solaar se auto-inicia via XDG autostart)
- O arrancalo manualmente: `solaar --window=hide &`


## Desarrollo en otro equipo

### Clonar el proyecto

```bash
git clone https://github.com/TU_USUARIO/mxmaster3juan.git ~/projects/mxmaster3juan
cd ~/projects/mxmaster3juan
```

### Instalar la configuracion

```bash
./install.sh
```

### Hacer cambios y sincronizar

Despues de modificar la configuracion via GUI (Solaar o input-remapper-gtk) o CLI, sincroniza los cambios al proyecto:

```bash
# Sincronizar Solaar
cp ~/.config/solaar/config.yaml ~/projects/mxmaster3juan/config/solaar/

# Sincronizar input-remapper
cp -r ~/.config/input-remapper-2/* ~/projects/mxmaster3juan/config/input-remapper-2/
```

### Guardar y subir cambios

```bash
cd ~/projects/mxmaster3juan
git add -A
git commit -m "Descripcion del cambio"
git push
```

### Crear un paquete portable (sin git)

```bash
./package.sh
# Genera mxmaster3juan-FECHA.tar.gz en el directorio del proyecto
```


## Cosas por hacer

- [ ] Agregar mapeos para los botones laterales (forward/back) si se quiere
- [ ] Agregar mapeos para el boton gesture (debajo del pulgar)
- [ ] Probar con Bluetooth (sin receptor Unifying)
- [ ] Agregar soporte para multiples perfiles (ej: uno para trabajo, otro para gaming)
