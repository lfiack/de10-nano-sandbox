# Test autour du neorv32

Objectif : évaluer [NEORV32](https://github.com/stnolting/neorv32) (soft-processeur RISC-V en VHDL) pour les TD/TP de soft-processeurs, avec une simulation sous GHDL, sans Quartus.

## Installation des paquets (Manjaro)

Compilateur RISC-V et bibliothèque C, depuis les dépôts officiels :

```bash
yay -S riscv64-elf-gcc riscv64-elf-newlib
```

Simulateur GHDL, depuis l'AUR :

```bash
yay -S ghdl
```

Pour les chronogrammes : GTKWave (`yay -S gtkwave`).

Versions utilisées :

| Paquet | Version |
|---|---|
| riscv64-elf-gcc | 16.2.0 |
| riscv64-elf-newlib | 4.6.0 |
| ghdl (backend mcode) | 6.0.0 |
| gtkwave | 3.3.128 |

Malgré son nom, `riscv64-elf-gcc` produit aussi du code 32 bits. La commande suivante doit lister `rv32i/ilp32` :

```bash
riscv64-elf-gcc -print-multi-lib
```

Le paquet AUR `riscv32-elf-gcc` (9.3.0) est à éviter : trop ancien.

## Récupération de NEORV32

NEORV32 est un sous-module git (`neorv32/`), figé sur le commit `cae8666` (29/11/2026). Après un clone de ce dépôt :

```bash
git submodule update --init open_soft_soc/neorv32
```

## Tests

```bash
export RISCV_PREFIX=riscv64-elf-

cd neorv32/sw/example/hello_world

# Vérification de la chaîne de compilation
make check

# Compilation, installation de l'image mémoire et simulation
make USER_FLAGS+=-DUART0_SIM_MODE clean_all install sim
```

Les deux commandes passent, et la simulation affiche `Hello world! :)`.

- `RISCV_PREFIX=riscv64-elf-` est nécessaire car les Makefiles attendent `riscv-none-elf-` par défaut.
- `make sim` utilise GHDL, via le script `sim/ghdl.sh` et le testbench `sim/neorv32_tb.vhd`.
- La sortie de la simulation est enregistrée dans `sim/ghdl.log`.
- `-DUART0_SIM_MODE` affiche directement dans la console ce qui est écrit sur l'UART0 (dont `printf`). **À retirer pour un binaire destiné à la carte.**
- `make install` modifie `rtl/core/neorv32_imem_image.vhd` dans le clone.

## Chronogrammes

Toujours depuis `neorv32/sw/example/hello_world` :

```bash
make USER_FLAGS+=-DUART0_SIM_MODE GHDL_RUN_FLAGS="--stop-time=2ms --wave=neorv32.ghw" clean_all install sim
gtkwave ../../../sim/neorv32.ghw
```

Le fichier `sim/neorv32.ghw` s'ouvre avec GTKWave ou avec Surfer dans VS Code. 2 ms suffisent pour voir les `printf`, et au-delà la simulation devient longue.

## Projet de TD (`td_hello/`)

Projet séparé de l'arborescence NEORV32 : les étudiants ne modifient que ces fichiers.

| Fichier | Contenu |
|---|---|
| `hdl/top.vhd` | SoC : NEORV32, 16 ko d'IMEM, 8 ko de DMEM, GPIO, UART0, CLINT |
| `sim/tb_top.vhd` | testbench : horloge 50 MHz, reset, récepteur UART |
| `sw/main.c` | programme : message puis compteur sur l'UART et les GPIO |
| `sw/Makefile` | compilation du programme et génération de l'image mémoire |
| `Makefile` | compilation et simulation GHDL |

```bash
cd td_hello
make sim                                   # printf direct dans la console
make wave                                  # idem, avec build/wave.ghw
make wave SIM_MODE=0 BAUD=1000000          # vraie liaison série
make clean
```

| Option | Défaut | Rôle |
|---|---|---|
| `SIM_MODE` | 1 | 1 : `UART0_SIM_MODE` ; 0 : trames série sur `uart0_txd_o` |
| `BAUD` | 19200 | débit, transmis au programme C et au testbench |
| `DELAY_MS` | 0 | attente entre deux affichages |
| `STOP_TIME` | 2ms | durée simulée |

- Le préfixe du compilateur est détecté : `riscv-none-elf-` (xPack) s'il est présent, sinon `riscv64-elf-`.
- L'image mémoire est générée dans `sw/` et remplace celle de NEORV32 à la compilation VHDL.
- Les tailles mémoire sont à garder identiques dans `hdl/top.vhd` et `sw/Makefile`.
- Dans les chronogrammes, le bus de l'UART0 est dans `tb_top / dut / neorv32_inst / io_system / uart0_enabled / uart0_inst`.
- En mode série, la sortie décodée est aussi écrite dans `build/uart0_rx.log`.

## À tester

- Synthèse sur DE10-Nano et bootloader UART
- Débogage JTAG (sonde externe sur le shield, ou USB-Blaster intégré)
- Installation sur les machines des étudiants (macOS, Windows)
