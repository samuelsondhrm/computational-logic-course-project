# Pokemon Adventure in Prolog

A text adventure in GNU Prolog where you explore a map, battle wild Pokemon and catch them for your party.

<p align="center"><img src="doc/preview.gif" alt="Choosing two starters, walking on the 8x8 map, winning a turn-based battle against a wild Charmander and catching it" width="860"></p>

## Deskripsi
Program Pokemon Adventure Game yang diimplementasikan menggunakan bahasa pemrograman Prolog. Game ini memungkinkan pemain untuk:
- Menjelajahi peta 8x8 untuk mencari Pokemon liar
- Menangkap Pokemon menggunakan Pokeball
- Bertarung dengan Pokemon liar
- Mengelola party Pokemon (maksimal 4)
- Menggunakan Pokecenter untuk menyembuhkan Pokemon
- Menghadapi Boss Fight ketika movement habis

## Struktur Proyek
```
src/
├── main.pl              # File utama untuk menjalankan game
├── game.pl              # Logic utama game dan starter Pokemon
├── core.pl              # Data Pokemon, skills, dan type effectiveness
├── movement.pl          # System pergerakan dan interaksi peta
├── battle_mechanics.pl  # System battle dan skill mechanics
├── inventory.pl         # System inventory dan Pokemon management
└── map.pl               # Generator dan display peta game
```

## Cara Menjalankan

### Prerequisites
- GNU Prolog harus terinstall di sistem

### Langkah-langkah
1. Clone atau download repository ini
2. Buka GNU Prolog
3. Change directory ke folder src
4. Load file utama (jika menggunakan gprolog):
   ```prolog
   ?- ['main.pl'].
   ```
5. Mulai game:
   ```prolog
   ?- start.
   ```

## Perintah Utama Game
- `start_game.` - Memulai game baru
- `moveUp.`, `moveDown.`, `moveLeft.`, `moveRight.` - Bergerak di peta
- `showMap.` - Menampilkan peta
- `pokecenter.` - Menyembuhkan semua Pokemon di party (-1 movement)
- `show_party.` - Melihat Pokemon di party
- `show_inventory.` - Melihat Pokemon di inventory

## Fitur Game
- **Exploration**: Peta 8x8 dengan Pokemon tersembunyi
- **Pokemon Collection**: Tangkap Pokemon dengan Pokeball (20 buah)
- **Battle System**: Battle system dengan damage calculation
- **Type Effectiveness**: Interaksi antar-type
- **Skill System**: Setiap Pokemon memiliki skill unik
- **Movement Limit**: 20 movement sebelum Boss Fight
- **Party Management**: Maksimal 4 Pokemon aktif di party

## Authors

Course project for IF1221 Computational Logic, ITB.

| Nama                            | NIM      |
| ------------------------------- | -------- |
| Nicholas Wise Saragih Sumbayak  | 13524037 |
| Miguel Rangga Deardo Sinaga     | 13524069 |
| Samuelson Dharmawan Tanuraharja | 13524001 |
| Nathanael Shane Bennet          | 13524119 |
