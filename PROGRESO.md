# Progreso: Sinclair QL con disquetera para la familia MiST

Organización: rwmist-devel. Submódulos: QL_MiSTer@1844a2a (20260603) y mist-modules@d239442.

## Qué había (22/12/2026)
- mist-devel/ql (MiST, SiDi): TG68K, 640 KB, dos microdrives en SDRAM, QL-SD con la SD entera. Sin disquetera.
- QL_MiSTer: fx68k, Gold Card sin disquetera, un microdrive, 160 KB de ROM y pantalla y 172 KB del
  microdrive en block RAM (no cabe en MiST ni SiDi).
- rampa069/QL_MiSTer, rama demistify: ese core en Poseidon (2024) y NeptUNO+. Sin disquetera.
- SiDi-FPGA tiene un QL_SiDi128.rbf sin fuentes. calypso-ports/ql es el de mist-devel.
- alvaroalea/sQLux (rama devel): emulación de la Trump Card (trump.c) y de la OS card (qict.c). Es la referencia.

## Hecho
- rtl/ql_core.sv: core común, todo en SDRAM. Trump Card (ROM en $10000 y ventana en $C0000 con P13/P16),
  OS card (1 KB, biestable en $3FE), Gold Card como en MiSTer (ROM en QL.R02).
- rtl/sdram_ql.sv: 84 MHz, CL2, operaciones de 8 ciclos; prioridad vídeo, refresco, ficheros/MDV, CPU.
  sim/run_sdram.sh: sin errores con el reloj del chip retrasado de 0 a 5 ns.
- rtl/trump_fdc.sv: WD1772 con la posición del disco real, búfer de una cara de pista (5 M9K), lectura
  adelantada, escritura inmediata y Write Track (FORMAT).
- Errores del core de MiSTer que afectaban al CP/M (rtl/zx8302_2mdv.v): el bit 5 de $18021 iba a 1 Hz en vez de
  32768 Hz; COMDATA quedaba a 0 tras el reset y el IPC no contestaba.
- CPU a QL, 16 y 21 MHz: los enables del fx68k van separados 2 ciclos o más, y el .sdc cuenta con ello. El modo de
  42 MHz de MiSTer (enables seguidos) no se ha puesto.
- HDMI en SiDi128: rtl/hdmi_sidi128.sv, clk42, ce_divider 3, 1344 relojes por línea.

## Comprobado en simulación
- test/test.c (bucles del BIOS de CP/M-68K): RAM, OS card, latches de la ROM, Restore/Seek, lectura simple y
  múltiple, escritura y relectura, Read Address con CRC, formato de una pista, sector inexistente, dos unidades,
  unidad vacía. Sectores cambiados en la imagen: solo los esperados.
- Minerva 1.98 arranca, con hora de la placa. CP/M-68K 1.3 arranca, DIR de A: (disco QL) y B: (disco CP/M).
  Cargador puesto en memoria por el banco de pruebas, no desde QDOS.
- QL-SD con QXL.WIN (driver 1.09) arranca de win1_. Microdrive: igual que el de MiSTer durante una vuelta
  entera (sim/run_mdv.sh). Gold Card: arranca hasta la pantalla de Minerva.

## Compilado (22/12/2026, versión b)
| Placa | LE | Setup | Hold |
|---|---|---|---|
| MiST (13.1) | 12.831 (52 %) | 0,572 | 0,141 |
| SiDi | 12.772 (57 %) | 1,249 | 0,137 |
| SiDi128 | 13.966 (12 %) | 0,574 | 0,140 |
| Poseidon | 12.817 (9 %) | 1,394 | 0,120 |

## 22/12, versión b (informe de Ron: `dir flp1_` no responde y no sale la ROM al arrancar)
- Una ROM de prueba en el sitio de la Trump Card se detecta con Minerva (y con TK2 en el puerto): la tarjeta va.
- El QL.CFG de los otros cores de QL (mismo nombre) apagaba la tarjeta (bit 10) o ponía 128K: opciones desde el bit 16.
- Trump Card con RAM en 128K: ahora pone sus 768 KB. QL.ROM de 96 KB = sistema + Trump Card.
- Sin la ROM, un aviso al arrancar: "No floppies: QL.R01 is missing".

## 22/12, versión c: QSound
- rtl/qsound.sv: MC6821 (puertos A y B, direcciones y controles; sin interrupciones) + JT49 (rtl/jt49, jotego/jt49,
  sin tocar). ROM QL.R06 (índice 6), en la SDRAM (R_QS = 3). Registros en $C2000 y directos en $C3000 (QSound2).
- En $C0000 estaría la RAM alta de la Trump Card: con la QSound, 640K. Con JS y Trump Card también en $C8000 (la JS ve
  la Trump Card en $C0000-$C7FFF). Con 128K sin tarjetas las direcciones se repetían cada 256 KB: con QSound, no.
- OSD: S (28) quitarla, T (29) 2 MHz, UV (30-31) mono/ABC/ACB.
- Simulado: Minerva + TC + V1.94, JS + TC + V1.94 (BELL), JS 128K + V1.31 con la demo Kizuna (música y gráficos).
- LE y holgura de setup/hold: MiST 13.726 (0,565/0,141), SiDi 13.603 (0,483/0,146), SiDi128 14.841 (0,039/0,101),
  Poseidon 13.699 (1,465/0,094).

## 24/12: lo que pidió Manuel Teira (port a Calypso)
- Parámetros de ql_core: SDRAM_ROWS, SDRAM_COLS, BANK_ROM, BANK_MDV (sdram_ql: ROWS, COLS). Con 12, 8, 2 y 3, los 8 MB de
  la Calypso; sim/run_sdram.sh (ROWS=12 COLS=8) y sim/build.sh (SDRAM8=1) lo prueban.
- El aviso "No floppies: QL.R01 is missing" sale también con las ROM JS: se ve en la ventana de $C0000, como la Trump
  Card, y la ventana se cierra cuando la ROM mira en $C4000.
- test/test.c: rd() y wr() no quitaban el bit del motor cuando la orden falla; la prueba 12 daba 3 con el core bien.
- trump_fdc: WIDE = 1 para la SD de 16 bits de MiSTer; wprot por unidad.
- Holgura de setup/hold: MiST 0,652/0,087, SiDi 0,509/0,141, SiDi128 0,342/0,135, Poseidon 1,597/0,083.

## Pendiente
- QSound en las placas. Demo Quantum Leap (ql68k.mdv) y CP/M-68K con la QSound puesta: sin probar.
- Con la ROM tc219: arranca y DIR va en simulación; el usuario confirma que ya le funciona (22/12).
- Probar en el resto de placas; SAVE y FORMAT desde QDOS; ROM JS.
- SMSQ/E con el modo de 4 MB.
- HDMI de la SiDi128.
- Disquetes de alta densidad y Gold Card con disquetera: no están.

## 31/12/2026: escrituras en la SD
- rtl/user_io_sd.v (el de SharpMZ800_MiST): fija la imagen y el bloque 3 relojes antes de dar la orden al ARM, convierte en
  lectura una escritura a una unidad sin fichero (el firmware escribiría en la propia tarjeta si es la 0) y anula la que
  esté esperando si cambia el disco.
- QL-SD: sin imagen montada no hay tarjeta (card_on en ql_core.sv). Antes daba acceso directo a la SD de la placa.
- Simulado con Minerva y el driver 0.07 de la QL-SD, 128K: sin imagen, `dir win1_` responde "not found"; con una imagen en
  blanco lee los mismos 2 bloques que antes. No simulado: escrituras por la QL-SD y arranque desde ella con este cambio.
- SiDi: SEED 3, con la 1 faltaban 0,03 ns.
- Compilación (31/12, Quartus 17.0.2; MiST con 13.1.4):

| | MiST | SiDi | SiDi128 | Poseidon |
|---|---|---|---|---|
| Elementos lógicos | 13.831 (56 %) | 13.660 (61 %) | 14.878 (12 %) | 13.769 (9 %) |
| Bloques de memoria M9K | 26 de 66 | 26 de 66 | 33 de 432 | 26 de 720 |
| Peor setup / hold | 0,61 / 0,12 ns | 0,25 / 0,12 ns | 0,06 / 0,12 ns | 1,66 / 0,10 ns |

## 2/1/2027: user_io_sd.v, montaje justo antes de la escritura
- `rtl/user_io_sd.v` pasa a ser el mismo que el de los demás cores (QX10_MiST, 1/1/2027): anula también una escritura pedida
  en los tres relojes que siguen al montaje de otro disco, antes de que el core pueda saberlo. Es un caso muy improbable.
- Sin prueba propia de la SD en este repositorio: el módulo está probado en los demás cores (`sim/sd/` de QX10_MiST).
- `boards/ql.sdc`: la línea de `status` seguía nombrando `user_io` y Quartus no la aplicaba desde el 31/12. Además, `qs_en`, `gc_en`,
  `ram_*`... llevan dos relojes, porque solo cambian con el ordenador en reset: la MiST no cumplía por ellos (-0,95 ns).

- Compilación (2/1/2027, Quartus 17.0.2; MiST con 13.1.4):

| | MiST | SiDi | SiDi128 | Poseidon |
|---|---|---|---|---|
| Elementos lógicos | 13.836 (56 %) | 13.729 (62 %) | 14.925 (13 %) | 13.719 (9 %) |
| Bloques de memoria M9K | 26 de 66 | 26 de 66 | 33 de 432 | 26 de 720 |
| Peor setup / hold | 0,98 / 0,09 ns | 1,57 / 0,10 ns | 1,08 / 0,12 ns | 2,05 / 0,07 ns |
