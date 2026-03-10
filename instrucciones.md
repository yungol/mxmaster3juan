# Logitech MX Master 3 - Proyecto mxmaster3juan

## Que es esto?

Backup portable de la configuracion del **Logitech MX Master 3** en Linux. Guarda las configs de Solaar e input-remapper para poder restaurar todo en un equipo nuevo (o despues de formatear) con un solo comando.

Soporta multiples equipos y Desktop Environments — el instalador detecta automaticamente el DE y aplica el preset correcto.

### Equipos soportados

| Equipo | Distro / DE | Conexion | Nombre del dispositivo en Linux | Preset |
|--------|-------------|----------|---------------------------------|--------|
| PC con 12400F | Pop!_OS / COSMIC | USB Unifying | `Logitech MX Master 3` | `mxJuanLinux` |
| MacBook Pro 2019 (T2) | Linux Mint / Cinnamon | Bluetooth | `Logitech Wireless Mouse MX Master 3` | `mxJuanLinux-mint-bt` |

> El nombre del dispositivo cambia segun el modo de conexion. input-remapper usa ese nombre exacto para el autoload.

### Que hace la configuracion

La **rueda lateral (thumb wheel)** del MX Master 3 cambia de espacio de trabajo horizontal. El atajo exacto depende del Desktop Environment:

**COSMIC (Pop!_OS) — USB Unifying:**
- Rueda lateral hacia adelante → **Ctrl+Super+Left** (workspace anterior)
- Rueda lateral hacia atras → **Ctrl+Super+Right** (workspace siguiente)

**Cinnamon (Linux Mint) — Bluetooth:**
- Rueda lateral hacia adelante → **Ctrl+Alt+Left** (workspace anterior)
- Rueda lateral hacia atras → **Ctrl+Alt+Right** (workspace siguiente)

El instalador detecta el DE automaticamente via `$XDG_CURRENT_DESKTOP` y configura los presets correctos para todos los modos de conexion disponibles (USB y/o Bluetooth segun el equipo).


## Estructura del proyecto

```
mxmaster3juan/
  config/
    solaar/
      config.yaml                              - Config de Solaar (DPI, smart shift, etc.)
    input-remapper-2/
      config.json                              - Config global (autoload de presets)
      xmodmap.json                             - Mapa de teclas del sistema
      presets/
        Logitech MX Master 3/                  - Nombre via USB Unifying
          mxJuanLinux.json                     - Preset COSMIC/Pop!_OS: Ctrl+Super+Left/Right
          mxJuanLinux-mint.json                - Preset Cinnamon/Mint USB: Ctrl+Alt+Left/Right
        Logitech Wireless Mouse MX Master 3/   - Nombre via Bluetooth
          mxJuanLinux-mint-bt.json             - Preset Cinnamon/Mint BT: Ctrl+Alt+Left/Right
  install.sh                                   - Instalador automatico (detecta DE)
  package.sh                                   - Empaquetador (.tar.gz)
  instrucciones.md                             - Este archivo
```

> El directorio del preset debe coincidir exactamente con el nombre que Linux le asigna
> al dispositivo. Via USB Unifying y via Bluetooth el nombre es diferente.


## Requisitos previos

- **Distro**: Pop!_OS, Linux Mint, Ubuntu o cualquier derivada de Debian con `apt`
- **Desktop**: COSMIC (Pop!_OS) o Cinnamon (Linux Mint) — detectado automaticamente
- **Paquetes del sistema**: `rsync`, `bash`, `systemctl` (vienen preinstalados)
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


## Configuracion de input-remapper (presets)

### Que hace cada preset

| Preset | Dispositivo | Input | Output | Descripcion |
|--------|-------------|-------|--------|-------------|
| `mxJuanLinux` | USB Unifying (COSMIC) | Rueda derecha | `Ctrl+Super+Left` | Workspace anterior |
| `mxJuanLinux` | USB Unifying (COSMIC) | Rueda izquierda | `Ctrl+Super+Right` | Workspace siguiente |
| `mxJuanLinux-mint` | USB Unifying (Cinnamon) | Rueda derecha | `Ctrl+Alt+Left` | Workspace anterior |
| `mxJuanLinux-mint` | USB Unifying (Cinnamon) | Rueda izquierda | `Ctrl+Alt+Right` | Workspace siguiente |
| `mxJuanLinux-mint-bt` | Bluetooth (Cinnamon) | Rueda derecha | `Ctrl+Alt+Left` | Workspace anterior |
| `mxJuanLinux-mint-bt` | Bluetooth (Cinnamon) | Rueda izquierda | `Ctrl+Alt+Right` | Workspace siguiente |

Todos los presets usan `target_uinput: keyboard`, `mapping_type: key_macro`, `release_timeout: 0.3s`.

### Por que hay presets separados para USB y Bluetooth

Via **USB Unifying** el mouse se llama `Logitech MX Master 3`.
Via **Bluetooth** se llama `Logitech Wireless Mouse MX Master 3`.

input-remapper usa el nombre del dispositivo para el autoload, y el preset debe estar
en un directorio con ese nombre exacto. Por eso son directorios y presets separados.

### El origin_hash y Bluetooth

El campo `origin_hash` en cada mapeo identifica el nodo de entrada especifico del dispositivo en ese equipo. **Es distinto en cada maquina** y en cada modo de conexion.

Al instalar en el Mac via Bluetooth, el hash del preset `mxJuanLinux-mint-bt` no va a coincidir. Para actualizarlo:

1. Conectar el mouse via Bluetooth (ya emparejado)
2. Abrir `input-remapper-gtk`
3. Seleccionar el dispositivo **"Logitech Wireless Mouse MX Master 3"**
4. Abrir el preset `mxJuanLinux-mint-bt` (o crear uno nuevo con ese nombre)
5. Para cada mapeo: click en "Record input" y mover la rueda lateral en la direccion correcta
6. Verificar que el output sea `Control_L+Alt_L+Left` o `Control_L+Alt_L+Right`
7. Click "Apply"
8. Sincronizar el preset actualizado al repo:
   ```bash
   cp -r ~/.config/input-remapper-2/presets/Logitech\ Wireless\ Mouse\ MX\ Master\ 3/ \
       ~/projects/mxmaster3juan/config/input-remapper-2/presets/
   ```

### Como recrear los mapeos manualmente

#### Para USB Unifying (COSMIC o Cinnamon)

1. Abrir `input-remapper-gtk`
2. Seleccionar el dispositivo **"Logitech MX Master 3"**
3. Crear o editar el preset (`mxJuanLinux` o `mxJuanLinux-mint` segun el DE)
4. **Mapeo 1** (workspace anterior):
   - Click en "Record input", mover la rueda lateral hacia adelante
   - Output: `Control_L+Super_L+Left` (COSMIC) o `Control_L+Alt_L+Left` (Cinnamon)
   - Release timeout: 0.3
5. **Mapeo 2** (workspace siguiente):
   - Click en "Record input", mover la rueda lateral hacia atras
   - Output: `Control_L+Super_L+Right` (COSMIC) o `Control_L+Alt_L+Right` (Cinnamon)
   - Release timeout: 0.3
6. Click "Apply"
7. En config (icono engranaje), activar "Autoload" para este dispositivo

#### Para Bluetooth (Cinnamon — MacBook T2)

1. Asegurarse que el mouse esta conectado via Bluetooth
2. Abrir `input-remapper-gtk`
3. Seleccionar el dispositivo **"Logitech Wireless Mouse MX Master 3"**
4. **Mapeo 1** (workspace anterior):
   - Click en "Record input", mover la rueda lateral hacia adelante
   - Output: `Control_L+Alt_L+Left`
   - Release timeout: 0.3
5. **Mapeo 2** (workspace siguiente):
   - Click en "Record input", mover la rueda lateral hacia atras
   - Output: `Control_L+Alt_L+Right`
   - Release timeout: 0.3
6. Click "Apply", guardar como `mxJuanLinux-mint-bt`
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


## Atajos de teclado para workspaces por DE

### COSMIC (Pop!_OS) — preset `mxJuanLinux`

| Atajo | Accion |
|-------|--------|
| `Ctrl+Super+Left` | Ir al workspace de la izquierda |
| `Ctrl+Super+Right` | Ir al workspace de la derecha |

### Cinnamon (Linux Mint) — preset `mxJuanLinux-mint`

| Atajo | Accion |
|-------|--------|
| `Ctrl+Alt+Left` | Ir al workspace de la izquierda |
| `Ctrl+Alt+Right` | Ir al workspace de la derecha |

> Para verificar o cambiar estos atajos en Cinnamon: Menu > Preferencias del sistema > Teclado > Atajos > Espacios de trabajo

Si cambias de desktop environment, estos atajos pueden ser diferentes. Revisa la configuracion de tu DE y ajusta los `output_symbol` en el preset correspondiente.


## Info de los sistemas

### PC principal (12400F)
- **Distro**: Pop!_OS con COSMIC desktop
- **Conexion mouse**: USB Unifying (046d:C52B)
- **Nombre dispositivo**: `Logitech MX Master 3`
- **Preset**: `mxJuanLinux` (Ctrl+Super+Left/Right)
- **Python**: 3.12
- **Solaar**: 1.1.11+dfsg-2 (apt)
- **input-remapper**: 2.0.1-1 (apt)
- **Mouse**: MX Master 3 (HID++ 4.5, WPID 4082)

### MacBook Pro 2019 (chip T2)
- **Distro**: Linux Mint con Cinnamon (kernel T2 para Apple T2)
- **Conexion mouse**: Bluetooth (E3:B2:9A:BC:53:B1)
- **Nombre dispositivo**: `Logitech Wireless Mouse MX Master 3`
- **Preset**: `mxJuanLinux-mint-bt` (Ctrl+Alt+Left/Right)
- **Nota Solaar**: via Bluetooth, Solaar no gestiona el mouse. Solo input-remapper es necesario.


## Problemas comunes

**El mouse no se detecta en Solaar:**
- Verificar que el receptor Unifying esta conectado: `lsusb | grep Logitech`
- Reiniciar Solaar: cerrar y volver a abrir, o `killall solaar && solaar --window=hide &`
- Via Bluetooth, Solaar no gestiona el mouse (es solo para Unifying). Esto es normal.

**La rueda lateral no cambia workspace:**
- Verificar que input-remapper esta corriendo: `systemctl status input-remapper-daemon`
- Verificar que el preset esta cargado: `input-remapper-control --command autoload`
- Abrir `input-remapper-gtk` y verificar que el preset correcto esta activo
- Si el `origin_hash` cambio, re-grabar los mapeos (ver seccion arriba)

**Via Bluetooth el preset no carga (MacBook T2):**
- Verificar el nombre exacto del dispositivo: `cat /proc/bus/input/devices | grep -A2 "MX Master"`
- El nombre via BT es `Logitech Wireless Mouse MX Master 3` — debe coincidir con el directorio del preset
- Verificar que el `config.json` tiene la entrada BT:
  ```bash
  cat ~/.config/input-remapper-2/config.json
  ```
  Debe tener: `"Logitech Wireless Mouse MX Master 3": "mxJuanLinux-mint-bt"`
- Si la rueda lateral no funciona, re-grabar el origin_hash via `input-remapper-gtk` (ver seccion "origin_hash y Bluetooth")

**input-remapper no detecta el mouse:**
- Puede que el nombre del dispositivo sea ligeramente diferente
- Abrir `input-remapper-gtk` para ver el nombre exacto
- Si es diferente, ajustar el `config.json` y el nombre del directorio del preset

**Los atajos no funcionan en Cinnamon:**
- Verificar que `Ctrl+Alt+Left/Right` esta asignado a cambiar workspace
- Menu > Preferencias del sistema > Teclado > Atajos > Espacios de trabajo
- Si usa otros atajos, editar `output_symbol` en el preset correspondiente

**Despues de formatear, Solaar no arranca:**
- Cierra sesion y vuelve a entrar (Solaar se auto-inicia via XDG autostart)
- O arrancalo manualmente: `solaar --window=hide &`
- En el Mac via Bluetooth, Solaar no es necesario para que funcione el mouse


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
