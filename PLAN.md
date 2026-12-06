# PLAN — Port de Endless Sky a PortMaster (TrimUI Brick Pro y similares)

**Fecha:** 2026-12-06 · **Estado:** plan aprobado pendiente; aún no se ha escrito código.
**Alcance (decidido por el usuario, 2026-12-06):** solo la release de PortMaster. **No habrá pak de NextUI.**
**Objetivo:** publicar Endless Sky en el catálogo oficial de PortMaster (`PortsMaster/PortMaster-New`) como port *Ready to Run* (RTR), jugable con mando, que funcione en la Brick Pro (1024×768, 1 GB) y en los demás dispositivos y CFW que exige la plantilla de PR.

Leyenda: ✅ verificado (código, repo o catálogo, 2026-12-06) · ⚠️ por verificar · 🔁 se reutiliza de 0rbe

---

## 0. Resumen en 10 líneas

1. **Base de código: el fork `thewierdnut/endless-mobile` (rama `android`, fijado a la release `64`)**, no upstream. Trae gamepad, cursor de mando, menú radial, zoom de UI por debajo del 100 % y texturas comprimidas ETC2 (`.ktx`). Upstream rechazó la integración de gamepad (PRs #7132 y #12016 cerrados sin fusionar).
2. **Compilación:** Docker arm64 nativo en Colima (🔁 como 0rbe), pero con **imagen Ubuntu 20.04 + `g++-10`** (la Brick llega hasta GLIBCXX_3.4.28, medido en la Fase 0), no la `tg5040-toolchain` (GCC 8.3 no compila C++20, que Endless Sky exige).
3. **Gráficos:** `ES_GLES=ON` (contexto GLES 3.0). Hay que parchear el CMake para enlazar `libGLESv2`/`libEGL` por SONAME en vez de GLVND (`libOpenGL`).
4. **Dependencias de terceros enlazadas estáticamente** (png, jpeg, mad, flac, minizip, avif, uuid, openal-soft). Solo SDL2, GLES/EGL y libc/libstdc++ quedan dinámicas, como exige PortMaster.
5. **Memoria (1 GB compartida CPU/GPU):** imágenes en ETC2 (4× menos VRAM que RGBA) + carga diferida de imágenes activada por defecto. Se mide en la Fase 3.
6. **Pantallas pequeñas:** el zoom de UI de endless-mobile baja al 50 %, así que 640×480 y 1280×720 caben (texto pequeño). Upstream ya solo **avisa** si la pantalla es menor de 1024×768; ya no se niega a arrancar.
7. **Controles:** API GameController de SDL con el `SDL_GAMECONTROLLERCONFIG` de PortMaster, y gptokeyb2 solo para salir. Todo jugable con cruceta (hay dispositivos sin sticks).
8. **Carpeta del port:** `endlesssky/`, binario `endlesssky.aarch64`, datos en `gamedata/`, partidas en `conf/` mediante `--config` (sin symlinks).
9. **De 0rbe se reutiliza** la infraestructura: Colima/Docker, la estructura del `Makefile`, el script de lanzamiento, `port.json`, `gameinfo.xml`, `tools/port_zip.py`, las comprobaciones de empaquetado, la plantilla del hilo de testing y los datos del hardware.
10. **Fase 0 medida (2026-12-06):** libstdc++ hasta GCC 10, GLES 3.2, texturas de hasta 8192 px, ETC2 y ASTC disponibles, unos 750 MB libres y el A de SDL = A física. Resultados en la Fase 0.

---

## 1. Hechos verificados que condicionan el plan

### 1.1 Endless Sky upstream (`endless-sky/endless-sky`, commit `24426e8`, 2026-12-05)

| Hecho | Consecuencia |
|---|---|
| ✅ `CMAKE_CXX_STANDARD 20`. Usa `<ranges>` (52 ficheros), `contains()`, `starts_with`/`ends_with`, `consteval`, `<numbers>`; no usa `<format>`. Los docs piden Ubuntu ≥ 22.04 / Debian 12 (o vcpkg en distros antiguas). | GCC 10 posiblemente basta (con algún parche menor); GCC 11 seguro. El GCC 8.3 de la toolchain de 0rbe no sirve. |
| ✅ Dependencias: SDL2, libpng, libjpeg, **libavif**, OpenAL, **libmad**, **FLAC++**, **minizip**, zlib, libuuid, Threads. | Más que lo que decía el plan anterior (faltaban avif, FLAC y minizip). |
| ✅ `ES_GLES` → `#include <GLES3/gl3.h>`, contexto **GLES 3.0**, y shaders `.gles` alternativos. CMake: `find_package(OpenGL REQUIRED OpenGL EGL)` → enlaza `OpenGL::OpenGL` (GLVND). | Parche: enlazar `GLESv2` + `EGL` directamente (los CFW de handhelds no suelen traer GLVND ⚠️). |
| ✅ Hay preset oficial `linux-gles-ci` (vcpkg + `ES_GLES=ON`). | Hay un camino probado en CI para compilar las dependencias con vcpkg. |
| ✅ `GameWindow.cpp`: `minWidth = 1024; minHeight = 768`, pero hoy **solo registra un WARNING** y sigue. | 640×480 ya no es imposible; el problema es que la UI quepa. |
| ✅ Ya **no hay sprites `@2x`** en el repo (0 ficheros). `images/` = 344 MB (6266 PNG + 659 JPG), `sounds/` = 45 MB (wav), `data/` = 11 MB. | La palanca "quitar @2x" del plan viejo ya no existe. |
| ✅ Preferencia `"Defer loading images"` (off por defecto): difiere `land`, `thumbnail`, `outfit`, `scene`, `star`, `planet`. Los paisajes (`land`) siempre se difieren (máximo 20 en memoria). | Activarla por defecto en el port. |
| ✅ Argumentos `--resources <dir>` y `--config <dir>` (`source/Files.cpp`). | Datos y partidas dentro de la carpeta del port sin symlinks (regla de PortMaster). |
| ✅ El sprite más alto mide **42×8000 px** (`images/effect/dragonflame+0.png`). | ⚠️ Puede superar `GL_MAX_TEXTURE_SIZE` de la GE8300. Se mide en la Fase 0. |
| ✅ Upstream no tiene soporte de GameController (no aparece `SDL_GameController` en `source/`). | El gamepad tiene que venir de endless-mobile. |

### 1.2 endless-mobile (`thewierdnut/endless-mobile`, rama `android`, release `64` del 2026-11-25; último commit `e5c9024f` del 2026-12-06)

| Hecho | Consecuencia |
|---|---|
| ✅ GPL-3.0, muy activo (178★, publicado en F-Droid). Basado en ES **0.11.4** (la última release estable). Va 439 commits por delante y 99 por detrás de upstream `master`. | Partimos de contenido estable (0.11.4) y no de la 0.11.5-dev. |
| ✅ `source/GamePad.{h,cpp}` (805 líneas): API GameController, zona muerta, umbral de eje como botón, remapeo, calibración y mappings extra en `Files::Config()`. Llama a `SDL_Init(SDL_INIT_GAMECONTROLLER)` en `main.cpp`, así que SDL lee solo `SDL_GAMECONTROLLERCONFIG`. | El mapping de PortMaster debería funcionar sin código extra ⚠️ (comprobar en la Fase 4). |
| ✅ `GamepadCursor` (cursor que salta entre opciones de la UI), `GamepadPanel` (configurar el mando en el juego), `RadialSelectionPanel` (menú radial), `Command::FromTrigger`/`controller_button` en `keys.txt`. | La navegación de menús con mando ya está resuelta. |
| ✅ `Screen::SetZoom`: zoom mínimo **50 %** (upstream: 100 %). La UI lógica es `RAW × 100 / zoom`. | 640×480 con zoom 60 % → 1066×800 lógicos ≥ 1024×768. |
| ✅ `source/image/KtxFile.cpp` + `Etc2RGBA.h`: carga `.ktx` (ETC2 RGBA, `0x9278`) en todas las plataformas, no solo Android. Herramienta `android/app/jni/src/texture_tool/` (etc2comp) para convertir PNG → KTX. El repo ya trae **3394 `.ktx` = 299 MB** en `android/app/src/main/assets/endless-sky-data/images/`, y los sonidos en **mp3 (3,4 MB** frente a 45 MB en wav). | Reutilizamos el pipeline de assets de Android: menos VRAM y un paquete más pequeño. |
| ✅ La build Android no usa avif ni FLAC (su `jni/CMakeLists.txt` compila png, jpeg, openal-soft 1.22, SDL2 2.0.20 y minizip). | Se puede quitar avif/FLAC del port si molestan. |
| ✅ No hay teclado en pantalla (Android usa el IME del sistema). | Hay que resolver la entrada de texto (nombre del piloto, renombrar naves). Ver la Fase 4. |

### 1.3 PortMaster (AGENTS.md y plantilla de PR, leídos el 2026-12-06)

- ✅ Endless Sky **no está** en el catálogo (1537 ports; `./tools/verificar_catalogo.sh "endless sky"`).
- ✅ Layout: `endlesssky/` (minúsculas, **sin guiones ni guiones bajos**), binario `endlesssky.aarch64`, `endlesssky.ini` (gptokeyb2), `libs.aarch64/` (solo lo que `ldd` diga que falta), `licenses/` plano con `LICENSE.<componente>.txt`, datos en `gamedata/` o `assets/`.
- ✅ **Prohibido empaquetar o enlazar estáticamente** `libSDL2`, `libc`/`libstdc++`/`libpthread`/`librt` y `libGL`/`libEGL`/mesa. El resto de librerías se puede enlazar estáticamente.
- ✅ **gptokeyb2 con `.ini`** (el gptokeyb clásico con `.gptk` es solo para ports antiguos). `$GPTOKEYB2 "$BINARY" &` da la salida con Select+Start, y `-x` sirve para juegos que leen el mando.
- ✅ **Nada puede ir antes de la cabecera de PortMaster** en el `.sh`: la línea 1 es `#!/bin/bash` y lo siguiente es directamente el bloque `XDG_DATA_HOME=…` / `controlfolder`. No se permiten comentarios (tampoco firma de autor), variables ni `cd` antes de ella. *(Regla indicada por el usuario el 2026-12-06. El `0RBE.sh` de 0rbe la incumple: lleva `# Orbe — Developed by @mandresve` justo después del shebang.)*
- ✅ Script: cabecera estándar, `get_controls`, `$ESUDO`, `pm_platform_helper`, `pm_finish`, `bind_directories` para partidas. Nada de `trap`/`pkill`, ni `SDL_VIDEODRIVER`, ni ramas por `CFW_NAME`. `shellcheck -S error`, finales de línea LF, el `.sh` en 644.
- ✅ Captura y cover de **640×480, < 100 KB, tomadas en un dispositivo real** (ya no vale renderizarlas en el Mac, como hacía 0rbe con `make port-shots`).
- ✅ Ningún fichero de más de **90 MB** (se parten con `tools/build_data.py`). Sin symlinks ni `.gitkeep`.
- ✅ Pruebas: CFW AmberELEC, dArkOS, muOS, Knulli y ROCKNIX (Libmali/Panfrost); resoluciones **640×480** (obligatoria), 480×320 y 720×720 (opcionales) y ≥ 1280×720. CPUs: rk3326, rk3566, h700, **a133p**, sd865, sd662. **Se rechazan los ports pensados para un solo dispositivo.**
- ✅ El PR debe indicar qué partes escribió una IA, y el porter tiene que poder explicar cada línea no estándar.

### 1.4 Hardware objetivo (de 0rbe, verificado en el dispositivo el 2026-11-15) 🔁

- Brick Pro: Allwinner **A133P** (4× A53 @ 1,8 GHz), **PowerVR GE8300** (GLES 3.2), **1 GB** compartido CPU/GPU, 1024×768 @ 60 Hz, dos sticks (L3/R3), L1/L2/R1/R2, motor de vibración.
- Firmware de stock (TinaLinux 4.9.191): **glibc 2.33** (`ld-2.33.so`), **SDL2 2.30.8** en `/usr/trimui/lib` (también SDL2_image/mixer/ttf). libstdc++ hasta **GLIBCXX_3.4.28** (GCC 10) y OpenAL Soft 1.20.1 en NXRedux ✅ (detalle en los resultados de la Fase 0).
- Botones en crudo (NextUI `platform.h`): A=1 B=0 X=3 Y=2 L1=4 R1=5 SELECT=6 START=7 MENU=8 L3=9 R3=10 MENU_ALT=15; L2/R2 son los ejes 2/5; sticks en los ejes 0/1 y 3/4; cruceta = hat 0.

---

## 2. Qué se reutiliza de 0rbe

Origen: `~/Library/CloudStorage/OneDrive-uptc.edu.co/Documentos/R&D Personal/Trimui_Orbe/`

| De 0rbe | Para qué en Endless Sky | Adaptación |
|---|---|---|
| `Makefile` (objetivos `tg5040`, `port`; `docker run … make X-native`) | Esqueleto del `Makefile` del port: `image`, `build`, `assets`, `port`, `probe` | Imagen Ubuntu 20.04 propia en vez de `tg5040-toolchain`; build con CMake + Ninja |
| `docs/BUILD.md` (Colima: `colima start --cpu 4 --memory 4 --vm-type vz`) | El mismo flujo en el Mac | Subir a `--cpu 6 --memory 8` (ES con LTO necesita más RAM ⚠️) |
| `port/0RBE.sh` | Plantilla del `Endless Sky.sh` | **Quitar el comentario de firma** (nada antes de la cabecera), gptokeyb2 + `.ini`, `LD_LIBRARY_PATH` a `libs.aarch64` (si hace falta), `--resources`/`--config` |
| `port/port.json`, `port/gameinfo.xml`, `port/README.md` | Metadatos del port | Género `simulation`/`adventure` ⚠️ (validar contra `util.py`), `rtr: true`, `min_glibc` medido |
| `tools/port_zip.py` | Zip de release con el layout de `build_release.py` | Sin cambios (ya genérico por nombre de carpeta). Añadir la partición de > 90 MB con `build_data.py` de PortMaster |
| Comprobaciones de `make port` (CRLF, JSON válido, layout del zip, permisos 644/755) | Igual | Añadir `shellcheck -S error`, `find -type l`, tamaño de la captura < 100 KB, ningún fichero > 90 MB, `ldd` del binario |
| `src/pak/launch.sh` (log de diagnóstico, `ls` de librerías, `uname`) | Comandos de `probe/probe.sh` (Fase 0, por SSH) | Volcar libstdc++, librerías GL/AL e info GLES |
| `src/input_sdl.c`: detecta `SDL_GAMECONTROLLERCONFIG`, recurre a la tabla cruda tg5040 y a `ORBE_RAW_JOYSTICK` | Solo si el mapping de PortMaster falla en la Brick: **generar una línea de mapping SDL para la Brick** a partir de la tabla de botones y pasarla con `SDL_GameControllerAddMapping` | Portar la tabla a la línea de mapping SDL (no hace falta el código C) |
| `src/input.c`: zona muerta 0,18, stick como cruceta con histéresis 0,6/0,4, autorepetición 0,35/0,08 s, salida de emergencia START+SELECT 1 s | Valores de partida para el `GamePad` de endless-mobile (`DeadZone`, `AxisIsButtonPressThreshold`) | Solo constantes y criterio; la lógica la pone endless-mobile |
| `src/cursor.c`: curva analógica (exponente 1,6), rampa de la cruceta 420→900 px/s, modo lento ×0,35 | Si en el mapa o en los paneles hace falta un **cursor libre** analógico además del cursor con saltos de endless-mobile | Reescribir en C++ dentro de `GamepadCursor` ⚠️ (solo si la Fase 4 lo pide) |
| `src/haptics_dev.c` (motor por sysfs en la Brick, rumble SDL en el resto) | **Opcional P3:** vibración al recibir daño o al saltar | Fuera del alcance de la v1 |
| `ORBE_DEBUG_INPUT` | Lo mismo: registrar los eventos de mando en `log.txt` para diagnosticar el mapeo | endless-mobile ya tiene `GamePad::DebugEvents`; exponerlo con una variable de entorno |
| `docs/PORTMASTER.md`, `testing-discord.md`, `readme_testing.md` | Plantillas del hilo de testing en Discord y de la tabla de reglas comprobadas | Cambiar contenido; mantener la estructura |
| CLAUDE.md de 0rbe (reglas, "antes de decir que está hecho", trampas) | `CLAUDE.md` del port (se crea en la Fase 1) | Solo el formato; reglas propias |
| Trampas ya vividas: timestamps de OneDrive que dejan binarios viejos, zip con carpeta envolvente que rompe el autoinstall, viewport de SDL en 16:9 | Evitarlas desde el principio | El código fuente y la build van **fuera de OneDrive** (ver §3) |

**Lo que no se reutiliza:** el código del juego de 0rbe (C99 con renderer SDL; Endless Sky es C++20 con OpenGL), la toolchain `tg5040-toolchain` (GCC 8.3) y `make port-shots` (PortMaster exige capturas tomadas en el dispositivo).

---

## 3. Estructura de trabajo

**Repositorio git: `EndlessSky-ARM-Port`** (decidido 2026-12-06): público en GitHub, cuenta `mandresve`, licencia GPL-3.0. La copia local es **esta carpeta de OneDrive**. Para que OneDrive no sincronice cientos de MB, el repo solo guarda lo ligero (plan, empaquetado, parches, scripts). El código de endless-mobile y la build viven **fuera de OneDrive**, en `~/dev/endlesssky-port/`, y el commit exacto del que se parte queda fijado en `UPSTREAM`.

```
~/Library/CloudStorage/OneDrive-uptc.edu.co/Desktop/test/   ← REPO git EndlessSky-ARM-Port (GitHub: mandresve)
├── PLAN.md                             este fichero (solo lo pendiente, como en 0rbe, cuando empiece la ejecución)
├── README.md                           presentación del repo (inglés)
├── LICENSE                             GPL-3.0
├── UPSTREAM                            repo, rama, release y commit de endless-mobile (release 64 = e97bd6d0)
├── CLAUDE.md                           reglas y comandos (se crea en la Fase 1)
├── Makefile                            image | build | assets | port | check | clean
├── docker/Dockerfile                   imagen de build (Ubuntu 20.04 arm64)
├── patches/                            serie `git format-patch` sobre UPSTREAM: los cambios del port al juego
├── port/                               Endless Sky.sh, port.json, gameinfo.xml, README.md, endlesssky.ini,
│                                       screenshot.png, cover.png, licenses/
├── probe/probe.sh                      sondeo de la plataforma por SSH (Fase 0; solo lee)
├── tools/                              port_zip.py (🔁 de 0rbe), verificar_catalogo.sh, check_port.sh
└── docs/                               BUILD.md, PORTMASTER.md, CHANGELOG.md, logs/ (decisiones y logs del dispositivo)

~/dev/endlesssky-port/                  ← LOCAL, fuera de OneDrive y fuera del repo
├── endless-mobile/                     clon de endless-mobile en el commit de UPSTREAM, rama local `portmaster`
│                                       (`make patches` exporta sus commits a patches/; `make src` los vuelve a aplicar)
├── build/                              salida de CMake (en el contenedor)
└── out/                                port armado: out/endlesssky/ (carpeta del PR) y out/endlesssky.zip
```

Flujo: los cambios al juego se hacen como commits en la rama `portmaster` del clon local. `make patches` los exporta al repo y `make src` reconstruye el clon desde `UPSTREAM` + `patches/` (sirve también para la sección "Compile" del README de PortMaster). Las rutas de `~/dev` se pueden cambiar con variables del `Makefile`.

Idioma: documentación interna en español; todo lo que va a PortMaster (script, README, port.json, PR, hilo de Discord) en **inglés**.

---

## 4. Fases

Cada fase termina en algo que se puede comprobar. Las casillas son las tareas; "**Hecho cuando**" es el criterio de aceptación.

### Fase 0 — Sondeo y contacto (½–1 día)

Objetivo: medir en la Brick Pro lo que el plan da por supuesto, antes de elegir la toolchain.

**Estado (2026-12-06):** medición en el dispositivo y prueba de botones hechas; falta el contacto.

- [x] **Sondeo por SSH** (`probe/probe.sh`): `ssh root@<ip> 'cat > /tmp/es-probe.sh' < probe/probe.sh && ssh root@<ip> 'sh /tmp/es-probe.sh [--pm] </dev/null'` → `docs/logs/brick-probe.txt` y `docs/logs/brick-portmaster-env.txt`. Hay que pasar el script como fichero y no por stdin: en BusyBox, `grep -q` corre dentro del propio shell y le cierra stdout, y `control.txt` es bash.
- [x] **`probe/glesinfo.c`** (C99, SDL2 + GLES 3.0, compilado con la `tg5040-toolchain` de 0rbe) → `docs/logs/brick-glesinfo.txt`. El binario se compila en `~/dev/endlesssky-port/bin/`: Colima solo comparte `$HOME`, no `/private/tmp`.
- [x] **Prueba de botones** desde Ports con un port temporal (`probe/padtest/ES Pad Test.sh` + `espadtest/glesinfo.aarch64`, 45 s; ya borrado de la SD) → `docs/logs/brick-padtest.txt`. Se lanza desde Ports y no por SSH porque, por SSH, el menú de NextUI sigue activo y también recibe las pulsaciones.
- [ ] **Contacto:** preguntar en el Discord de PortMaster (`#porting` / `#testing-n-dev`) si alguien lo está portando. Escribir a thewierdnut (issue o discussion en endless-mobile) para contarle el port y preguntar por los defaults de mando y por `texture_tool`. Avisar en el Discord de Endless Sky. *(Lo publica el usuario; yo preparo los textos.)*
- [ ] Reverificar el catálogo justo antes de la Fase 1: `./tools/verificar_catalogo.sh "endless sky"` (✅ el 2026-12-06 no está).

#### Resultados en la Brick Pro (✅ medidos el 2026-12-06, firmware NXRedux v2.5.1, PortMaster 2026.11.17)

| Qué | Resultado | Consecuencia |
|---|---|---|
| libstdc++ | `libstdc++.so.6.0.28`: **hasta `GLIBCXX_3.4.28`** (GCC 10), `CXXABI_1.3.12`. No hay 3.4.29. `libgcc_s` hasta `GCC_7.0.0` | **Decidido: Ubuntu 20.04 + `g++-10`.** GCC 11 o superior pediría `GLIBCXX_3.4.29` y no arrancaría aquí. Hay que parchear lo que GCC 10 no compile de C++20 |
| glibc | 2.33 (`CFW_GLIBC=233`) | Ubuntu 20.04 (2.31) vale |
| GPU | PowerVR Rogue GE8300, **OpenGL ES 3.2** (DDK 1.19), driver de vídeo SDL `mali` (propio de TrimUI), drawable 1024×768 | El contexto ES 3.0 de ES funciona |
| `GL_MAX_TEXTURE_SIZE` | **8192**; `GL_MAX_ARRAY_TEXTURE_LAYERS` 2048; textura 2D-array de 42×8000 creada sin error | El sprite más alto (42×8000) entra; no hace falta partir sprites en la Brick ⚠️ (otros GPU de la lista pueden tener 4096) |
| Texturas comprimidas | **ETC2 RGBA8 (`0x9278`) sí**; también ETC1, PVRTC y **ASTC** (`0x93b0`–`0x93dd`) | Los `.ktx` ETC2 de endless-mobile sirven. ASTC queda como opción (PortMaster trae `astcenc.aarch64`) |
| VSync adaptativo | `SDL_GL_SetSwapInterval(-1)` falla | Usar VSync normal (1) |
| Librerías GL | `libGLESv2.so.2` y `libEGL.so.1` en `/usr/lib` (no hay GLVND: ni `libOpenGL` ni `libGLdispatch`) | Confirma el parche CMake de la Fase 1 (enlazar `GLESv2`/`EGL` por SONAME) |
| Otras librerías del sistema | OpenAL Soft 1.20.1, libmad 0, FLAC 8, **libpng 1.2.56** (antigua), libjpeg 9, zlib 1.2.8, libuuid 1, ALSA; no hay PulseAudio, minizip ni avif | Se mantiene enlazar **estáticamente** todas las dependencias (otros CFW no las traen y las versiones no coinciden). OpenAL usará el backend ALSA o SDL2 |
| RAM | 998 MB totales; **~750–770 MB disponibles** con NextUI en reposo. Sin swap ni zram (`DEVICE_HAS_SWAP=N`). CMA 64 MB | Presupuesto del juego ≈ 650 MB (CPU + texturas). Fase 3 crítica |
| CPU | 4× Cortex-A53 (`0xd03`), frecuencias de 408 MHz a 2,0 GHz; governor `schedutil`, **tope actual de 600 MHz–1,0 GHz** (lo cambia el firmware) | Fase 6: medir la frecuencia real mientras corre el port; puede ser el cuello de botella ⚠️ |
| Mando | Se presenta como **"Xbox 360 Controller"** (VID `045e` PID `028e`, versión `0114`; GUID `0300a3845e0400008e02000014010000`). SDL lo reconoce como game controller con mapping propio de TrimUI: **`a:b1,b:b0,x:b3,y:b2`**. **Confirmado pulsando** (ver la tabla siguiente) | "Aceptar" (SDL A) = A física, a la derecha |
| Entorno PortMaster | `CFW_NAME=TrimUI` (NXRedux se presenta así), `ESUDO` vacío (root), **`sdl_controllerconfig` vacío**; el mapping llega por `SDL_GAMECONTROLLERCONFIG_FILE=…/gamecontrollerdb.txt`; `GPTOKEYB2` con `LD_PRELOAD=libinterpose`; `get_controls` es solo `sleep 0.5`. `control.txt` dice `ANALOG_STICKS=0` y `DEVICE_NAME=TrimUI Smart Pro`, pero `device_info_*.env` dice `ANALOG_STICKS=2` y `TrimUI Brick Pro` | **No basarse en `ANALOG_STICKS`** para decidir controles. `export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"` aquí exporta vacío (inocuo) |
| Rutas | PortMaster en `/mnt/SDCARD/Emus/shared/PortMaster`; scripts en `Roms/Ports (PORTS)/`, carpetas de los ports en `Roms/Ports (PORTS)/.ports/`; `directory=mnt/SDCARD/.ports_temp` (lo monta el firmware al lanzar). El `mod_TrimUI.txt` de NXRedux redefine `ln` para exFAT y pone `HOME=/mnt/SDCARD/.userdata/shared/PORTS-portmaster` | `GAMEDIR="/$directory/ports/endlesssky"` funciona. Las partidas con `--config "$GAMEDIR/conf"` no dependen de `HOME` |
| Almacenamiento | SD exFAT de 57,8 GB (39 GB libres) | Sin problema de espacio. exFAT: nada de symlinks |

**Mapping del mando confirmado pulsando (2026-12-06, lanzado desde Ports con el entorno de PortMaster):**

| Físico | SDL GameController | Joystick crudo | Nota |
|---|---|---|---|
| A (derecha) / B (abajo) / X (arriba) / Y (izquierda) | `a` / `b` / `x` / `y` | b1 / b0 / b3 / b2 | Los nombres de SDL coinciden con lo impreso en la Brick |
| L1 / R1 | `leftshoulder` / `rightshoulder` | b4 / b5 | |
| L2 / R2 | `lefttrigger` / `righttrigger` | ejes 2 / 5 (reposo −32768, a fondo +32767) | **Gatillos analógicos**: en endless-mobile se usan con `controller_trigger` y el umbral `AxisIsButtonPressThreshold` |
| Select / Start | `back` / `start` | b6 / b7 | |
| **Menu** | **ninguno** | b15 (el mapping dice `guide:b8`, que no existe) | **No asignar nada a Guide/Menu.** Además en NXRedux es el botón del menú del sistema |
| Cruceta | `dpup` / `dpdown` / `dpleft` / `dpright` | hat 0 (1 / 4 / 8 / 2) | |
| L3 / R3 | `leftstick` / `rightstick` | b9 / b10 | |
| Stick izquierdo | `leftx` / `lefty` | ejes 0 / 1 | Recorrido real ≈ ±31 000–32 700, sin deriva en reposo |
| Stick derecho | `rightx` / `righty` | ejes 3 / 4 | Igual |

### Fase 1 — Entorno de build (1–2 días)

- [ ] `docker/Dockerfile` (`arm64v8/ubuntu:20.04`, glibc 2.31): `build-essential`, **`g++-10`** (decidido en la Fase 0: la Brick llega hasta `GLIBCXX_3.4.28`; además hay que verificar con `objdump -T` que el binario no pida nada por encima), `cmake` ≥ 3.21 (desde pip o Kitware), `ninja-build`, `git`, `pkg-config`, `nasm`, cabeceras de SDL2 (**compilar SDL2 2.0.x desde las fuentes solo para cabeceras e import lib**; en ejecución se usa el SDL2 del CFW), cabeceras de GLES/EGL (`libgles2-mesa-dev`, `libegl1-mesa-dev`: solo cabeceras y stubs de enlace).
- [ ] Dependencias **estáticas** (`-fPIC`, `.a`): zlib, libpng, libjpeg-turbo, libmad, FLAC/FLAC++, minizip, libuuid, openal-soft (backends ALSA, PulseAudio y **SDL2** ⚠️; preferir el de SDL2 para usar el audio del CFW) y libavif (sin códecs, o quitarlo con un parche si no hay assets avif: ✅ hoy no hay ninguno). Dos opciones:
  - **A (recomendada):** vcpkg con un triplet `arm64-linux-portmaster` (`VCPKG_LIBRARY_LINKAGE static`, `VCPKG_CRT_LINKAGE dynamic`), reutilizando el `vcpkg.json` del repo con `ES_USE_VCPKG=ON`. Es el camino del CI oficial (`linux-gles-ci`).
  - **B:** compilar cada librería a mano en el Dockerfile (más control y menos tiempo de build).
- [ ] Parche CMake (rama `portmaster`): con `ES_GLES`, enlazar `GLESv2` y `EGL` por nombre (`find_library`) en vez de `OpenGL::OpenGL`/`OpenGL::EGL` (GLVND). Mantener el resto del CMake intacto para que los rebases sean fáciles.
- [ ] Flags: `-O2 -march=armv8-a -mtune=cortex-a53` (compatible con todos los SoC de la lista), `-DCMAKE_BUILD_TYPE=Release`, `-DBUILD_TESTING=OFF`, LTO (ya activado en Release), `-Wl,--as-needed`, `strip`.
- [ ] `Makefile`: `make image` (construye la imagen), `make build` (configura y compila en el contenedor), `make shell`.
- [ ] `CLAUDE.md` del port (reglas, comandos, trampas) y `docs/BUILD.md`.

**Hecho cuando:** `make build` produce `endlesssky.aarch64` y `readelf -d` muestra como `NEEDED` **solo** `libSDL2-2.0.so.0`, `libGLESv2.so.2`, `libEGL.so.1`, `libstdc++.so.6`, `libm.so.6`, `libgcc_s.so.1`, `libc.so.6` (+ `libpthread`/`libdl` si la glibc lo pide). Además, `objdump -T | grep GLIBC_` da el `min_glibc` (objetivo ≤ 2.31) y `GLIBCXX_` ≤ lo medido en la Fase 0.

### Fase 2 — Primer arranque en la Brick Pro (1–3 días)

- [ ] Armar a mano `endlesssky/` con el binario y `gamedata/` = `data/`, `images/` (PNG originales todavía), `sounds/`, `shaders/`, `credits.txt` y `keys.txt` del árbol de endless-mobile.
- [ ] Lanzar con un `.sh` mínimo (🔁 `0RBE.sh`): `./endlesssky.aarch64 --resources "$GAMEDIR/gamedata" --config "$GAMEDIR/conf"`.
- [ ] Registrar en `docs/logs/`: tiempo de carga, RSS máxima (`/proc/<pid>/status` → `VmHWM`), `conf/errors.txt`, FPS (comando "Toggle performance info", tecla F3 en `keys.txt`; mapearlo a un botón temporal).
- [ ] Revisar que no aparezca ningún error de shader GLES en el log. La GE8300 es estricta con `precision`.

**Hecho cuando:** llega al menú principal y se puede empezar una partida (aunque sea con OOM más adelante). Si muere antes, el log dice por qué.

### Fase 3 — Memoria y assets (2–4 días; fase crítica)

- [ ] Compilar `texture_tool` (etc2comp) para el host (Mac o contenedor) y generar `.ktx` ETC2 de **todas** las imágenes del árbol fijado. Alternativa rápida: copiar los 3394 `.ktx` ya generados de `android/app/src/main/assets/endless-sky-data/images/`, comprobando que corresponden al mismo commit.
- [ ] Sonidos: usar los mp3 de la build Android (3,4 MB) en lugar de los wav (45 MB), si el cargador de escritorio de endless-mobile los acepta ⚠️ (libmad está enlazada).
- [ ] Sprites que superen `GL_MAX_TEXTURE_SIZE` (Fase 0): partirlos o reescalarlos en el paso de assets.
- [ ] Preferencias por defecto del port (parche en código, no en el script): `Defer loading images` = on, VSync on, zoom de UI según la resolución (Fase 5), sin efectos caros ⚠️ (revisar la lista de opciones gráficas de `Preferences.cpp`).
- [ ] Medir otra vez: RSS + memoria de GPU (en la A133P la VRAM sale de la RAM; mirar `MemAvailable` antes y durante la partida) en cuatro escenarios: menú, sistema con muchas naves, aterrizar (paisaje + tienda) y mapa abierto.
- [ ] Si sigue justo: reducir el número de paisajes precargados (20 → 5) y la caché de miniaturas, y adelantar `CullOldImages`.
- [ ] `make assets`: script reproducible (PNG → KTX, wav → mp3 si hace falta, copiar `data/`, `shaders/` y `credits.txt`) que genera `out/endlesssky/gamedata/`.

**Hecho cuando:** 30 minutos de juego en la Brick Pro (varios saltos, aterrizajes, tienda, mapa) sin OOM, con `MemAvailable` > 100 MB en el peor momento, y el paquete de datos ≤ ~320 MB.

### Fase 4 — Controles (3–5 días)

Base: el `GamePad`/`GamepadCursor`/`RadialSelectionPanel` de endless-mobile, alimentado por el `SDL_GAMECONTROLLERCONFIG` de PortMaster.

- [ ] Comprobar que, con `export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"`, la Brick Pro aparece como game controller y que A es el botón de la derecha (🔁 checklist de 0rbe).
- [ ] Revisar los bindings por defecto de endless-mobile para mando (`keys.txt` / `Command.cpp`, `controller_button` y `controller_trigger`) y fijar el **mapeo del port** (propuesta, a validar jugando):

  | Botón | En vuelo | En menús y paneles |
  |---|---|---|
  | Stick izquierdo / **cruceta** | girar (izq/der), empuje (arriba), invertir (abajo) | mover el cursor de mando (con saltos) |
  | Stick derecho | ⚠️ zoom de la vista / mirar | desplazar listas |
  | A | aterrizar / interactuar | aceptar |
  | B | postcombustión | atrás / cancelar |
  | X | salto hiperespacial | — |
  | Y | **menú radial** (escanear, hablar, abordar, órdenes de flota, cloak, cazas) | — |
  | R2 | arma primaria | — |
  | L2 | arma secundaria | — |
  | R1 | siguiente objetivo / hostil más cercano (pulsación larga) | pestaña siguiente |
  | L1 | elegir arma secundaria | pestaña anterior |
  | Select | mapa estelar | — |
  | Start | menú principal / pausa | — |
  | Menu (Guide) | **no usar**: SDL no lo ve en la Brick (botón crudo 15 sin mapping) | — |
  | L3 / R3 | auto-pilotaje / desplegar cazas | — |
  | Select + Start | salir (gptokeyb2) | salir |

  Requisito: **todo jugable sin sticks**, porque muchos dispositivos de la lista (rk3326, h700) solo tienen cruceta o un stick. L3/R3 y MENU no pueden ser imprescindibles.
- [ ] **Entrada de texto** (nombre del piloto al empezar, renombrar nave, búsquedas). Opciones, en orden:
  1. Prefijar nombres por defecto aleatorios para que baste con "aceptar" ⚠️ (comprobar qué hace el diálogo de la conversación inicial).
  2. Panel de teclado en pantalla para mando (C++, un `Panel` de endless-mobile que se abre cuando un campo de texto pide entrada y no hay teclado). Es una buena contribución para devolver a endless-mobile.
  3. Teclado en pantalla del CFW, si existe (no es portable; solo como último recurso).
- [ ] `endlesssky.ini` de gptokeyb2: solo la salida (Select+Start, modo `-x` ⚠️ leer la documentación y el código de gptokeyb2), sin emular teclas, para que no haya entradas duplicadas.
- [ ] Respaldo para firmwares sin mapping (o con mapping erróneo): `GamePad` ya permite remapear dentro del juego (`GamepadPanel`). Documentarlo en el README.
- [ ] Depuración: variable `ES_DEBUG_INPUT=1` que vuelque `GamePad::DebugEvents` al log (🔁 `ORBE_DEBUG_INPUT`).
- [ ] Ocultar el cursor del ratón del sistema cuando se usa el mando.

**Hecho cuando:** se completa la primera misión del juego (desde crear el piloto hasta cobrar la recompensa) en la Brick Pro **solo con cruceta y botones**, sin teclado ni ratón, y otra vez usando los sticks.

### Fase 5 — Resoluciones y escalado (1–2 días)

- [ ] Elegir el zoom de UI por defecto a partir del tamaño de pantalla al primer arranque: 1024×768 → 100 %; 640×480 → 60 %; 1280×720 → 90 %; 720×720 → 70 % (cuadrada: comprobar paneles); 480×320 → 50 % (opcional, probablemente ilegible).
- [ ] Comprobar en el Mac con ventanas de esos tamaños (build GLES o GL de escritorio) que ningún panel se corta: tienda, equipamiento, mapa, misiones, info del jugador, conversación, preferencias.
- [ ] Pantalla completa: `SDL_WINDOW_FULLSCREEN_DESKTOP` y `pm_platform_helper` (sway/ROCKNIX). Lección de 0rbe: probar 16:9 y 1:1 contra **SDL2 real**, no contra `sdl2-compat` del Mac.
- [ ] Texto legible a 640×480: valorar subir el tamaño de fuente en lugar de bajar tanto el zoom ⚠️ (las fuentes de ES son bitmap: `images/font`).

**Hecho cuando:** capturas de los paneles principales a 640×480, 1024×768, 1280×720 y 720×720 sin cortes, guardadas en `docs/shots/`.

### Fase 6 — Rendimiento (1–3 días)

- [ ] Medir los FPS en la Brick Pro: sistema vacío, combate con más de 10 naves, nebulosas y muchos proyectiles.
- [ ] Palancas, de menos a más invasiva: quitar el fondo animado del menú, reducir la densidad de estrellas/polvo, bajar la calidad de efectos (preferencias existentes), limitar el zoom de la vista, usar `--tq-threads` (hilos de la TaskQueue) según los núcleos.
- [ ] Leer `scaling_max_freq` mientras corre el port: en reposo NXRedux limita la CPU a 600 MHz–1,0 GHz (de 2,0 GHz posibles). Ver si PortMaster o el firmware la suben, o si el port debe pedirlo (y cómo hacerlo sin ramas por CFW).
- [ ] Objetivo: ≥ 50 FPS en vuelo normal y ≥ 30 FPS en combates grandes en la A133P. ES escala con la velocidad de la lógica: si va lento, el juego se ralentiza (no se salta frames).

**Hecho cuando:** los FPS de los cuatro escenarios están en `docs/logs/` y se cumplen los objetivos o hay una decisión documentada.

### Fase 7 — Empaquetado PortMaster (1–2 días)

- [ ] `port/Endless Sky.sh` (borrador; no añadir más líneas sin motivo; **línea 1 el shebang y a continuación la cabecera de PortMaster, sin nada en medio**):
  ```bash
  #!/bin/bash

  XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

  if [ -d "/opt/system/Tools/PortMaster/" ]; then
    controlfolder="/opt/system/Tools/PortMaster"
  elif [ -d "/opt/tools/PortMaster/" ]; then
    controlfolder="/opt/tools/PortMaster"
  elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
    controlfolder="$XDG_DATA_HOME/PortMaster"
  else
    controlfolder="/roms/ports/PortMaster"
  fi

  source $controlfolder/control.txt
  [ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
  get_controls

  GAMEDIR="/$directory/ports/endlesssky"
  BINARY="endlesssky.${DEVICE_ARCH}"

  cd "$GAMEDIR"
  > "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

  mkdir -p "$GAMEDIR/conf"
  export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
  $ESUDO chmod +x "$GAMEDIR/$BINARY"

  $GPTOKEYB2 "$BINARY" -c "./endlesssky.ini" &
  pm_platform_helper "$GAMEDIR/$BINARY"
  ./$BINARY --resources "$GAMEDIR/gamedata" --config "$GAMEDIR/conf"

  pm_finish
  ```
  Si hay que bundlear librerías: `export LD_LIBRARY_PATH="$GAMEDIR/libs.${DEVICE_ARCH}:$LD_LIBRARY_PATH"`. Antes de fijar el script, compararlo con un port nativo reciente (p. ej. uno de C++/GLES) del repo de PortMaster.
- [ ] Layout final:
  ```
  endlesssky/                         (carpeta del PR: ports/endlesssky/)
  ├── Endless Sky.sh                  644, LF
  ├── port.json                       v4: rtr true, arch [aarch64], min_glibc medido, runtime []
  ├── README.md                       Notes (créditos a Endless Sky y endless-mobile), Controls, Saves, Compile
  ├── gameinfo.xml
  ├── screenshot.png                  640×480, < 100 KB, tomada en el dispositivo
  ├── cover.png                       640×480, < 100 KB
  └── endlesssky/
      ├── endlesssky.aarch64
      ├── endlesssky.ini              gptokeyb2
      ├── gamedata/                   data/ images/(.ktx) sounds/ shaders/ credits.txt keys.txt
      ├── licenses/                   LICENSE.endlesssky.txt (GPL-3.0), LICENSE.endlesssky-assets.txt (fichero
      │                               `copyright` de upstream: CC-BY-SA 4.0, CC-BY 4.0, CC0, PD…), LICENSE.openal-soft.txt,
      │                               LICENSE.libmad.txt, LICENSE.flac.txt, LICENSE.minizip.txt, LICENSE.libpng.txt,
      │                               LICENSE.libjpeg-turbo.txt, LICENSE.zlib.txt, LICENSE.libuuid.txt, LICENSE.libavif.txt
      └── libs.aarch64/               solo si ldd en algún CFW lo pide
  ```
  Las partidas van en `endlesssky/conf/` (`saves/`, `preferences.txt`, `keys.txt`, `errors.txt`).
- [ ] Ficheros > 90 MB: comprobar `gamedata/`. Los `.ktx` son ficheros sueltos (ninguno pasa de 90 MB ⚠️), así que en principio no hace falta `build_data.py`.
- [ ] `make port` (🔁): arma `out/endlesssky/`, valida (CRLF, JSON, **que la primera línea no vacía tras el shebang empiece por `XDG_DATA_HOME=`**, `shellcheck -S error`, `find -type l`, tamaño de las imágenes, ficheros > 90 MB, `readelf` NEEDED) y genera `out/endlesssky.zip` con `tools/port_zip.py`.
- [ ] Ejecutar las comprobaciones oficiales en un clon de PortMaster-New (🔁 como en 0rbe): `python3 tools/build_release.py --do-check` y `--quick-build endlesssky`, y `build_gameinfo.py`.
- [ ] Captura y cover tomadas **en la Brick Pro**, reescaladas a 640×480 y comprimidas por debajo de 100 KB (`pngquant`).

**Hecho cuando:** `build_release.py --do-check` sale limpio, y el zip instalado por `autoinstall` en la Brick Pro arranca, guarda partida y sale con Select+Start.

### Fase 8 — Pruebas en varios CFW y PR (1–3 semanas, depende de los testers)

- [ ] Probar en la Brick Pro con PortMaster en los firmwares que tenga el usuario (stock de TrimUI, Knulli, muOS…). Ojo: no presentar como probado lo que no se ha probado.
- [ ] Hilo de testing en `#testing-n-dev` (🔁 plantilla de `testing-discord.md`), pidiendo expresamente: rk3326 (640×480, GLES de Mali G31: **¿le llega la RAM con 1 GB?**), h700 (RG35XX: 640×480, Mali G31), rk3566 (Mali G52, Panfrost y Libmali), sd865 (ROCKNIX, Adreno/Wayland) y cuadradas 720×720.
- [ ] Decidir según los resultados si el port lleva una restricción en `reqs` de `port.json` (p. ej. RAM mínima ⚠️ comprobar si PortMaster admite algo así) o una nota en el README.
- [ ] Fork de `PortsMaster/PortMaster-New`, rama `endlesssky`, copiar la carpeta, PR con la plantilla, marcando con honestidad qué partes escribió una IA. **Lo abre el usuario** (o yo con su permiso explícito).
- [ ] Mantener el PR: los arreglos se suben al mismo PR, nunca cerrar y volver a abrir.

**Hecho cuando:** el PR está fusionado.

### Fase 9 (opcional) — Devolver mejoras a upstream y a endless-mobile

Parche CMake GLES sin GLVND, teclado en pantalla para mando, zoom por resolución y defaults para handhelds: proponerlos a endless-mobile. Reduce el coste de mantener el port en cada release.

---

## 5. Riesgos y planes B

| Riesgo | Señal temprana | Plan B |
|---|---|---|
| libstdc++ del CFW demasiado vieja para C++20 | ✅ Brick: 3.4.28 → `g++-10`. Otros CFW (AmberELEC, dArkOS) pueden tener menos ⚠️ | Si algún CFW de la lista tiene < 3.4.28: consultar en Discord si se acepta bundlear `libstdc++.so.6` para él |
| OOM con 1 GB | Fase 3: `MemAvailable` < 100 MB | Bajar los paisajes precargados, culling más agresivo, reducir la resolución de los sprites grandes en el paso de assets (½ en `land`/`scene`) |
| Sprites > `GL_MAX_TEXTURE_SIZE` | Fase 0 | Partir o reescalar en `make assets` |
| Rendimiento en la GE8300 o el A53 | Fase 6: < 30 FPS en combate | Bajar efectos y densidad; si no alcanza, documentarlo como limitación |
| UI ilegible a 640×480 | Fase 5 | Fuentes más grandes en lugar de zoom 60 %; marcar 640×480 como "jugable con limitaciones" |
| GLES estricto de PowerVR (shaders) | Fase 2: errores de compilación de shaders | Ajustar `precision` en los `.gles`; endless-mobile ya corre en PowerVR de móviles ⚠️ |
| endless-mobile cambia mucho entre releases | Rebase doloroso | Rama `portmaster` con pocos commits y pequeños; patches exportados en `patches/`; fijar siempre una release |
| Alguien lo porta antes | Respuesta en Discord (Fase 0) | Colaborar con esa persona o pasar a DDNet (siguiente en el ranking RTR) |
| Revisores de PortMaster rechazan algo "hecho por IA" | Comentarios en el PR | Script corto copiado de un port aceptado; que el usuario entienda y pueda explicar cada línea no estándar |
| Tamaño del paquete (~300 MB+) | Fase 3 | KTX ya ahorra; mp3 en vez de wav; comprobar que no hay assets duplicados |

---

## 6. Decisiones abiertas (para el usuario)

1. **Base:** endless-mobile release 64 (recomendado) frente a upstream + portar a mano el gamepad. → Recomiendo endless-mobile.
2. ~~Dónde vive el código~~ → **decidido:** el repo git `EndlessSky-ARM-Port` está en esta carpeta de OneDrive; el código fuente y la build en `~/dev/endlesssky-port/` (ver §3).
3. ~~Alcance~~ → **decidido:** solo la release de PortMaster, sin pak de NextUI.
4. ~~Acceso al dispositivo~~ → **decidido:** hay SSH a la Brick. El usuario ejecuta `probe/probe.sh` o yo directamente si me da la IP. Falta saber el firmware que corre.
5. ~~Git/GitHub~~ → **decidido:** repo público propio `mandresve/EndlessSky-ARM-Port` con `patches/`. Un fork de endless-mobile solo hará falta si se proponen mejoras al autor (Fase 9).
6. **Contacto previo:** ¿publicas tú los mensajes en el Discord de PortMaster y en endless-mobile antes de empezar la Fase 1? (Yo los redacto.)

---

## 7. Checklist "antes de decir que algo está hecho" (como en 0rbe)

- `make build` sin warnings nuevos · `readelf -d` con solo las NEEDED permitidas · `min_glibc` medido y anotado en `port.json`
- Probado en la Brick Pro (lo que depende del dispositivo queda como "no verificado" hasta que el usuario lo confirme) · log del dispositivo guardado en `docs/logs/`
- `make port` + `build_release.py --do-check` limpios
- Documentación al día: `docs/CHANGELOG.md`, este PLAN.md (se borran las tareas hechas) y `CLAUDE.md` si cambia algún comando o trampa

---

## 8. Fuentes

- Endless Sky: https://github.com/endless-sky/endless-sky (`CMakeLists.txt`, `CMakePresets.json`, `docs/readme-developer.md`, `source/GameWindow.cpp`, `source/Files.cpp`, `source/opengl.h`, `source/image/SpriteLoadManager.cpp`, `source/Preferences.cpp`). PRs de gamepad #7132 y #12016 (cerrados sin fusionar).
- endless-mobile: https://github.com/thewierdnut/endless-mobile (rama `android`: `source/GamePad.*`, `GamepadCursor.*`, `GamepadPanel.*`, `RadialSelectionPanel.*`, `Screen.cpp`, `Command.cpp`, `main.cpp`, `source/image/KtxFile.*`, `ImageBuffer.cpp`, `android/app/jni/src/texture_tool/`, `android/app/jni/src/CMakeLists.txt`). Releases `63` y `64`.
- PortMaster: https://github.com/PortsMaster/PortMaster-New (`AGENTS.md`, `.github/PULL_REQUEST_TEMPLATE.md`), https://portmaster.games/ (packaging guide), catálogo `ports.json` de la última release.
- 0rbe: `Documentos/R&D Personal/Trimui_Orbe/` (`CLAUDE.md`, `Makefile`, `docs/BUILD.md`, `docs/PORTMASTER.md`, `port/`, `src/pak/launch.sh`, `src/input_sdl.c`, `src/input.c`, `src/cursor.c`, `src/haptics_dev.c`, `testing-discord.md`, `docs/logs/2026-11-15-brick-pro-orbe-log.txt`).
- Por qué Endless Sky (resumen de la investigación del 2026-12-05, cuyos documentos se borraron): es popular (~7,8k★, en Steam), totalmente libre (RTR), no está en PortMaster, tiene opción GLES oficial y un fork con gamepad, y su resolución de diseño (1024×768) coincide con la de la Brick y la Brick Pro. Alternativas si se cae: DDNet, Hedgewars y Techmino.
