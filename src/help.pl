help :-
    show_help_header,
    show_help_categories,
    show_help_footer.

show_help_header :-
    write('========================================================'), nl,
    write('                    POKEMON HELP MENU                   '), nl,
    write('========================================================'), nl,
    nl.

show_help_categories :-
    write('Pilih kategori bantuan yang ingin Anda lihat:'), nl,
    nl,
    write('help(basic).             - Perintah dasar permainan'), nl,
    write('help(movement).          - Perintah gerakan dan navigasi'), nl,
    write('help(inventory).         - Perintah inventory dan party'), nl,
    write('help(tips).              - Tips dan trik bermain'), nl,
    nl.

show_help_footer :-
    write('========================================================'), nl,
    write('Contoh: Ketik "help(movement)." untuk bantuan gerakan'), nl,
    write('        Ketik "help." untuk kembali ke menu utama'), nl,
    write('========================================================'), nl,
    nl.

help(basic) :-
    write('========================================================'), nl,
    write('                    PERINTAH DASAR                      '), nl,
    write('========================================================'), nl,
    nl,
    write('start.                   - Mulai permainan baru'), nl,
    write('help.                    - Tampilkan menu bantuan'), nl,
    write('help(kategori).          - Bantuan kategori spesifik'), nl,
    nl,
    write('CATATAN: Semua perintah harus diakhiri dengan titik (.)'), nl,
    nl.

help(movement) :-
    write('========================================================'), nl,
    write('                   PERINTAH GERAKAN                     '), nl,
    write('========================================================'), nl,
    nl,
    write('=== GERAKAN DASAR ==='), nl,
    write('moveUp.             - Bergerak ke atas'), nl,
    write('moveLeft.           - Bergerak ke kiri'), nl,
    write('moveDown.           - Bergerak ke bawah'), nl,
    write('moveRight.          - Bergerak ke kanan'), nl,
    write('Tips: Peta berukuran 8x8, setiap gerakan mengurangi movement'), nl,
    nl.

help(inventory) :-
    write('========================================================'), nl,
    write('                PERINTAH INVENTORY & PARTY              '), nl,
    write('========================================================'), nl,
    nl,
    write('=== TAMPILAN ==='), nl,
    write('party.                       - Tampilkan party Pokemon'), nl,
    write('inventory.                   - Tampilkan inventory'), nl,
    write('showAll.                     - Tampilkan semua pokemon'), nl,
    write('pokecenter.                  - Heal semua pokemon'), nl,
    nl,
    write('=== MANAJEMEN ==='), nl,
    write('transferPokemon.                     - Pindahkan Pokemon party <-> inventory'), nl,
    write('setParty(IdParty, IdInventory)        - Tukar posisi pokemon dalam party dengan inventory'), nl,
    write('=== KAPASITAS ==='), nl,
    write('Party: Maksimal 4 Pokemon'), nl,
    write('Inventory: Maksimal 40 slot (items + Pokemon)'), nl,
    nl.

help(tips) :-
    write('========================================================'), nl,
    write('                 TIPS & TRICKS RAJA PROLOG              '), nl,
    write('========================================================'), nl,
    nl,
    write('=== TIPS BATTLE ==='), nl,
    write('• Gunakan type effectiveness (Fire > Grass > Water > Fire)!'), nl,
    write('• Defend saat HP rendah untuk mengurangi damage!'), nl,
    write('• Level up Pokemon dengan sering battle!'), nl,
    nl,
    write('=== TIPS EXPLORATION ==='), nl,
    write('• Simpan movement untuk situasi darurat!'), nl,
    write('• Cari Pokemon di area yang berbeda!'), nl,
    nl,
    write('=== TYPE EFFECTIVENESS ==='), nl,
    write('Fire    -> Ice, Grass         Water   -> Fire, Rock'), nl,
    write('Grass   -> Water, Rock        Electric-> Water, Flying'), nl,
    write('Ice     -> Grass, Flying      Flying  -> Grass'), nl,
    write('Rock    -> Fire, Flying       Normal  -> (netral)'), nl,
    nl.