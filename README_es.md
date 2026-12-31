# Sinclair QL con disquetera para MiST, SiDi, SiDi128 y Poseidon

[English version](README.md)

El Sinclair QL de 1984 para las placas de la familia MiST, con una Trump Card de Miracle
Systems: 768 KB de RAM y tres disqueteras de 720 KB que se leen, se escriben y se formatean.
También lleva la tarjeta de sonido QSound (AY-3-8910) y la "OS card" de QICT, que necesita el CP/M-68K de Álvaro Alea.

Parte del core de MiSTer ([QL_MiSTer](https://github.com/MiSTer-devel/QL_MiSTer), de Till
Harbaum, Sorgelig, Marcel Kilgus y Daniele Terdina), que ya había llevado a la Poseidon Ramón
Martínez ([rampa069/QL_MiSTer](https://github.com/rampa069/QL_MiSTer)). Ninguno de los cores
de QL para estas placas tenía disquetera.

| | Poseidon | SiDi128 | MiST | SiDi |
|---|---|---|---|---|
| FPGA | EP4CGX150 | 10CL120 | EP3C25 | EP4CE22 |
| Elementos lógicos | 13.674 (9 %) | 14.848 (12 %) | 13.765 (56 %) | 13.631 (61 %) |
| Vídeo | VGA 6 bits | VGA 8 bits | VGA 6 bits | VGA 6 bits |
| Audio | I2S | I2S | sigma-delta | sigma-delta |
| HDMI | – | sí, con sonido | – | – |

## Estado

Compila y cumple tiempos en las cuatro placas. Las disqueteras funcionan en placa con la versión
2.19 de la ROM de la Trump Card. No se han probado todas las placas: se agradecen los informes.

En simulación, con el core entero: Minerva arranca, la QL-SD arranca de un
fichero `.WIN` y CP/M-68K 1.3 arranca y lee dos disquetes, uno de QL y otro de CP/M.
Un programa de prueba (`test/`) comprueba la controladora con los bucles de lectura y escritura del BIOS de
ese CP/M: lectura, escritura, formato, dos unidades y errores. Con la versión 2.19 de la ROM de la
Trump Card, la tarjeta arranca y `DIR` lista un disco de QL desde QDOS. La QSound arranca con Minerva y
con la ROM JS, `BELL` suena, y la demo Kizuna se carga de su microdrive y toca su música. Falta probarla
en las placas.

## Ficheros

En la raíz de la SD:

| Fichero | Contenido |
|---|---|
| `QL.ROM` | El sistema operativo: 48 KB (JS, Minerva...) o 64 KB, con una ROM de 16 KB para el puerto de cartuchos (QL-SD, Toolkit II...). Vale el que ya usabas |
| `QL.R01` | La ROM de la Trump Card, 32 KB. Sin ella no hay disqueteras. No va incluida; la versión 2.19 (`tc219`) lleva Toolkit II |
| `QL.R02` | Opcional: la ROM de la "MiSTer Gold Card", para el modo de 4 MB. Está en `releases/` |
| `QL.R06` | Opcional: la ROM de la QSound, 8 KB. No va incluida, ver [QSound](#qsound) |
| `QL.HD1`, `QL.HD2`, `QL.HD3` | Opcional: imágenes de disquete que se montan solas en FLP1, FLP2 y FLP3 |

### Cómo conseguir `QL.R01`

La ROM de la Trump Card tiene derechos de autor y no está en este repositorio. Dilwyn Jones guarda
una copia en sus páginas del QL:

1. Abre <https://www.sinclairql.net/djw/qlrom/index.html> y descarga `tc219.zip`, en el apartado
   "Assorted ROM Images". No pide registrarse.
2. Extrae `tc219_bin` (32.768 bytes, MD5 `5b293218f719cfeef34c51dd6be77ba5`).
3. Cámbiale el nombre a `QL.R01`, sin ninguna otra extensión, y cópialo a la raíz de la SD, junto a
   `QL.ROM`.
4. Carga el core. Arriba salen "Miracle Systems V2.19" y "Trump Card 896K RAM". Si sale "No floppies:
   QL.R01 is missing", elige el fichero con *Load Trump Card ROM* en el menú: los firmwares anteriores
   a septiembre de 2022 no lo cargan solos.

`QL.ROM` y `QL.R01` también se cargan desde el menú. Que `QL.R01` se cargue solo exige un firmware
de septiembre de 2022 o posterior. Con cualquiera vale un `QL.ROM` de 96 KB: los 64 KB del sistema (con ceros
desde los 48 KB si no hay ROM de cartucho) y detrás los 32 KB de la Trump Card.

Si al arrancar sale `No floppies: QL.R01 is missing`, la ROM de la Trump Card no ha llegado al core.

## Disqueteras

*Mount FLP1*, *FLP2* y *FLP3* montan imágenes de 720 KB sin cabecera (`.IMG`, `.FLP`, `.DSK`): 80
cilindros, 2 caras, 9 sectores de 512 bytes, cilindro a cilindro. Es el formato de sQLux,
Q-emuLator y Greaseweazle.

- La Trump Card necesita más de 256 KB de RAM: *RAM* en 896K (por defecto) o 640K. Con 128K
  elegidos, la tarjeta pone la suya igualmente; para un QL de 128K hay que quitar la tarjeta.
- Si hay un disco en FLP1 al arrancar, la ROM de la tarjeta lo llama `MDV1_`, para arrancar de él. Con
  `FLP_USE flp` vuelve a ser `FLP1_`.
- Un disco nuevo: copia `releases/BLANK720.IMG`, móntalo y usa `FORMAT flp1_nombre`. El firmware no
  puede agrandar un fichero, así que la imagen ya debe tener 737.280 bytes.
- Lo que se escribe va a la tarjeta sector a sector, en el momento.
- *Protect Floppies* protege las tres unidades contra escritura.
- Los discos de alta densidad no valen, como en la tarjeta original.
- La velocidad es la real: una vuelta (200 ms) por cara de pista.

## CP/M-68K

Para [QL_CPM68K](https://github.com/alvaroalea/QL_CPM68K), de Álvaro Alea:

1. Pon `QL.ROM` y `QL.R01`, y deja *RAM* en 896K.
2. Conecta *Hardware > OS Card (CP/M)*.
3. Monta `cpm68k_boot.img` en FLP1 y reinicia. Sale `A>`.

La "OS card" pone 1 KB de RAM sobre los vectores de la ROM (`$000-$3FF`) y se conmuta al escribir en
`$3FE`. Déjala apagada para lo demás.

Con la QSound puesta, la RAM es de 640K: para CP/M-68K hay que quitarla (*QSound*: Off).

## QSound

La tarjeta de sonido de ABC Elektronik: un AY-3-8910, el chip del Spectrum 128, detrás de una MC6821. La
usan las demos de QL con música.

1. Descarga `Qsound_V1.94.rom` (8.192 bytes) del
   [clon de la tarjeta de Álvaro Alea](https://github.com/alvaroalea/QL_QsoundQprint_clone/tree/main/ROM).
2. Cámbiale el nombre a `QL.R06` y cópialo a la raíz de la SD, o elígelo con *Load QSound ROM*.
3. Al arrancar sale el nombre de la QSound. Desde BASIC van `BELL`, `EXPLODE`, `SHOOT` y `PLAY`.

- La tarjeta está en `$C0000`, donde irían los últimos 256 KB de la Trump Card: con su ROM cargada hay 640K
  de RAM. *QSound*: Off devuelve los 896K. No está con la Gold Card (4096K).
- Con una ROM JS y la Trump Card, está también en `$C8000`: la JS encuentra la Trump Card en `$C0000`.
- Para las demos hechas para un QL sin ampliar: ROM JS, *RAM* en 128K, *Trump Card* en Off y *CPU Speed* en
  QL. Carga el `.MDV` con *Load MDV1*, reinicia y pulsa F1.
- El AY va a 750 kHz, como en la tarjeta. Los 2 MHz de *QSound Clock* son los de la
  [QSound2](https://github.com/alvaroalea/QL_Qsound2), cuyos registros directos (`$C3000`) también están,
  sin el FM de su YM2203.
- El puerto de impresora (QPrint) no está.

## Microdrives y QL-SD

- *Load MDV1* y *Load MDV2* cargan imágenes MDV en formato QLAY (174.930 bytes), de solo lectura.
  *MDV Direction* las recorre al revés si tienen los sectores en orden ascendente.
- Con el driver de la QL-SD en `QL.ROM`, tras pulsar F1 el QL arranca de la tarjeta SD y no del microdrive: escribe
  `LRUN mdv1_boot`.
- *Mount QL-SD* monta un fichero `.WIN` o la imagen de una tarjeta SD entera. Sin fichero, la QL-SD no tiene tarjeta.
  Hace falta su driver en los 16 KB altos de `QL.ROM`.

## OSD

| Opción | Notas |
|---|---|
| CPU Speed | QL (con las esperas de la RAM de vídeo), 16 o 21 MHz |
| RAM | 896K, 640K, 128K o 4096K con la Gold Card. Con 4096K no hay Trump Card ni disqueteras |
| Trump Card | la quita, para el software que solo va en un QL sin ampliar |
| OS Card (CP/M) | 1 KB de RAM sobre los vectores |
| Protect Floppies | protege las tres unidades |
| QSound | quita la tarjeta |
| QSound Clock, QSound Stereo | 750 kHz o 2 MHz; mono (como la tarjeta), ABC o ACB |
| MDV Direction, Eject MDV1 and MDV2 | microdrives |
| Video Mode, Scanlines | PAL o NTSC; líneas |

Los cambios de RAM, Trump Card, OS Card y QSound valen desde el siguiente reset. El LED se enciende con los
microdrives, las disqueteras y la SD.

## HDMI (SiDi128)

En la SiDi128 el core también saca vídeo y sonido por el conector HDMI (transmisor ITE IT6613),
siempre a 31 kHz: 624 líneas a 50 Hz, reloj de 42 MHz.

- El ARM de la placa configura el transmisor por I2C 1 o 2 s después de cargar el core. El core
  espera en reset 2,5 s al encender (no tras el reset del OSD), para que su primera pantalla se vea.
- La salida HDMI tiene su propia cadena de vídeo (`rtl/hdmi_sidi128.sv`). La temporización del vídeo
  nunca se para, así que la tele no pierde el sincronismo con un reset. La pierde al pasar de PAL
  a NTSC, porque cambia la imagen.

## Cambios respecto al core de MiSTer

- Escritura segura en la SD (`rtl/user_io_sd.v`): ninguna escritura va a una unidad sin imagen, y la que esté esperando al
  cambiar de disco no se hace en el nuevo.
- Sin una imagen en *Mount QL-SD*, la QL-SD no tiene tarjeta. Antes veía la SD entera de la placa, con escritura.
- Trump Card: `rtl/trump_fdc.sv` (WD1772, latch de unidades, tres disqueteras y búfer de pista) y,
  en `rtl/ql_core.sv`, su ROM y los latches que la muestran en `$C0000` para las ROM JS. Sigue
  la emulación de Álvaro Alea en [sQLux](https://github.com/alvaroalea/sQLux).
- QSound: `rtl/qsound.sv` (los registros de la MC6821 y los directos), con el AY de
  [JT49](https://github.com/jotego/jt49) en `rtl/jt49/`. Su ROM está en la SDRAM.
- Todas las memorias están en la SDRAM (`rtl/sdram_ql.sv`): RAM, pantalla, ROM y microdrives. El
  core de MiSTer necesita más de 400 KB de block RAM, que la MiST y la SiDi no tienen.
- Dos microdrives.
- El bit 5 de `$18021` es la señal de 32.768 Hz del ZX8302. En MiSTer cambia cada segundo, y CP/M-68K
  mide con él sus esperas: la disquetera se quedaba parada.
- La línea del IPC queda en alto tras el reset; si no, no respondía hasta que el sistema escribía en `$18002`.
- Solo la RAM de vídeo, los 128 KB internos y la E/S tienen esperas; la RAM de las tarjetas va sin
  ellas, como en la real. El WD1772 lo necesita.
- Velocidades de 16 y 21 MHz en lugar de 16, 24 y 42 MHz.
- La hora de la placa, si tiene reloj.
- Las opciones del OSD empiezan en el bit 16: los otros cores de QL usan el mismo `QL.CFG` con otro
  significado en los bits bajos.

## Compilar

```
git clone --recursive https://github.com/rwmist-devel/QL_MiST.git
```

Cada placa tiene su proyecto en `boards/<placa>/` (`ql_<placa>.qpf`):

- Poseidon, SiDi128, SiDi: Quartus Prime Lite 17.0.
- MiST: Quartus II 13.1 (el último con Cyclone III).

Los `pll.v` y los `.qsf` los genera `tools/mkboards.py`; las restricciones de tiempos son comunes
(`boards/ql.sdc`). GitHub Actions (`.github/workflows/build.yml`) compila las cuatro placas.

`ql_core` recibe el tamaño de la SDRAM como parámetros, para placas con otro chip: `SDRAM_ROWS` y `SDRAM_COLS`
(bits de las filas y las columnas; 13 y 9, 32 MB, por defecto), `BANK_ROM` y `BANK_MDV` (bancos de las ROM y de
los microdrives; 1 y 2). Con 8 MB: 12, 8, 2 y 3. El [port a la Calypso](https://github.com/teiram/calypso-ports)
de Manuel Teira lleva un chip así.

`sim/run_sdram.sh` prueba el controlador de SDRAM contra un modelo del chip. `test/build.sh` y
`sim/build.sh` preparan la simulación del core entero (Verilator y GHDL).

## Créditos

- **Till Harbaum**, **Sorgelig**, **Marcel Kilgus** y **Daniele Terdina**: el core de QL.
- **Ramón Martínez (rampa069)**: el port del core de MiSTer a la Poseidon.
- **squidrpi** y **Gyorgy Szombathelyi**: las mejoras del core de MiST, con los dos microdrives.
- **Álvaro Alea**: la emulación de la Trump Card en sQLux, el estudio de la tarjeta, CP/M-68K, y
  el clon de la QSound y su documentación.
- **Jose Tejada (jotego)**: JT49, el AY-3-8910.
- **Jorge Cwik** (fx68k) y **Arnim Läuger** (T48).
- **mist-devel** y **Manuel Teira (teiram)**: mist-modules y el firmware. Manuel también ha llevado este core a la
  Calypso, y encontró el error de una prueba y el aviso que faltaba con la ROM JS.

## Agradecimientos

- Al **[Retro-Wiki](https://www.retrowiki.es) FPGA-dev Team**.
- A **Ron (RetroCripta)**, por sus ideas y por probar las versiones.

## Ayuda de IA y recursos

Partes de este port se han desarrollado con la ayuda de Claude (Anthropic): código, simulación y
documentación. El acceso lo ha proporcionado [Advanced Computer Trading,
S.L.](https://www.actsl.com), que ha autorizado su publicación. Las decisiones de diseño, la
integración, las pruebas en hardware y la revisión final son del autor.

## Licencia

Este programa es software libre: puedes redistribuirlo y/o modificarlo bajo los términos de la
Licencia Pública General GNU publicada por la Free Software Foundation, en su versión 3 o (a tu
elección) cualquier versión posterior. Ver [LICENSE](LICENSE). Los ficheros de terceros mantienen
sus propios avisos. La ROM `QL.R02` es de Marcel Kilgus y viene del repositorio QL_MiSTer.

## Exención de responsabilidad

Este proyecto se ofrece "tal cual", sin garantía de ningún tipo. Los autores no serán responsables
de ningún daño derivado de su uso; úsalo bajo tu propia responsabilidad.
