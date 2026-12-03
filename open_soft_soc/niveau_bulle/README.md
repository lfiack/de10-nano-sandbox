# Niveau à bulle

NEORV32 lit un ADXL345 en I2C et affiche l'inclinaison sur les 10 LEDs de la carte TELECRAN.

```bash
make sim     # simulation GHDL, avec un modèle du capteur
make wave    # idem, avec chronogrammes dans build/wave.ghw
make fpga    # compilation Quartus
make prog    # configuration du FPGA
```

## Affichage

- À plat : les deux LEDs centrales (LED4 et LED5) sont allumées.
- La bulle prend 19 positions (une ou deux LEDs voisines) et arrive en butée vers 30° d'inclinaison.
- Toutes les LEDs clignotent : le capteur ne répond pas.

Selon l'orientation du capteur sur la carte, choisir l'axe et le sens :

```bash
make fpga AXE=1        # axe Y au lieu de X
make fpga INVERSE=1    # sens opposé
```

## Matériel

| Signal | Broche | Réglage |
|---|---|---|
| `adxl_ncs` | W14 | forcé à 1 : mode I2C |
| `adxl_sdo` | AB25 | forcé à 0 : adresse 0x53 |
| `adxl_scl` | Y11 | drain ouvert, tirage interne activé |
| `adxl_sda` | AB26 | drain ouvert, tirage interne activé |

## Fichiers

| Fichier | Contenu |
|---|---|
| `sw/main.c` | pilote I2C de l'ADXL345, filtre et affichage |
| `hdl/top.vhd` | SoC NEORV32 avec GPIO, UART0, CLINT et TWI |
| `hdl/de10_top.vhd` | broches de la carte et sorties à drain ouvert |
| `sim/adxl345_model.vhd` | modèle I2C simplifié du capteur, qui s'incline par paliers de 800 µs |
| `sim/tb_top.vhd` | testbench |
| `quartus/` | projet Quartus généré par script |

## Différences entre simulation et carte

| | Simulation | Carte |
|---|---|---|
| Horloge I2C | 390 kHz | 98 kHz |
| Filtre passe-bas (`FILTRE`) | aucun | constante de 8 échantillons |
| Période d'échantillonnage | au plus vite | 10 ms, plus la lecture |
| `printf` | console | UART non connectée |
