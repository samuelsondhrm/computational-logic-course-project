% Deklarasi fakta dinamis untuk nama pemain
:- dynamic(player_name/1).

% Deklarasi fakta dinamis untuk inventory Pokémon
:- dynamic(inventory_pokemon/7).

% Rule untuk menambahkan Pokémon ke inventory
add_to_inventory(Pokemon, Level, HP, MaxHP, ATK, DEF, Skills) :-
    assertz(inventory_pokemon(Pokemon, Level, HP, MaxHP, ATK, DEF, Skills)).

% Rule untuk menampilkan isi inventory
show_inventory :-
    write('Inventory Pokémon:'), nl,
    (   inventory_pokemon(Species, Level, HP, MaxHP, ATK, DEF, Skills),
        format(' - ~w (Lv ~d) [HP: ~d/~d | ATK: ~d | DEF: ~d | Skills: ~w]~n',
               [Species, Level, HP, MaxHP, ATK, DEF, Skills]),
        fail
    ;   true
    ).