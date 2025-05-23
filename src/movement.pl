:- dynamic(player_position/2, movement_left/1, party_pokemon/7, inventory_pokemon/7, inventory/2).
:- include('map.pl').          % Mengakses cell/3 dan hidden_pokemon/5 dari map.pl
:- include('battle_mechanics.pl').  % Mengakses start_battle/2 dari battle_mechanics.pl
:- include('inventory.pl').    % Mengakses inventory/2 dari inventory.pl

/* FITUR TERSEDIA */
% Menggerakkan Player ke kanan {moveRight.}
% Menggerakkan Player ke kiri  {moveLeft.}
% Menggerakkan Player ke atas  {moveUp.}
% Menggerakkan Player ke bawah {moveDown.}

/* MOVE PLAYER */
move_player(Direction) :-
    player_position(X, Y),
    new_position(Direction, X, Y, NewX, NewY),
    (   \+ valid_move(NewX, NewY)
    ->  format('Gagal bergerak ke ~w!~n', [Direction]),
        write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl,
        fail
    ;   retract(player_position(X, Y)),
        assertz(player_position(NewX, NewY)),
        movement_left(Moves),
        NewMoves is Moves - 1,
        retract(movement_left(Moves)),
        assertz(movement_left(NewMoves))
    ).

/* NEW POSITION */
new_position(up, X, Y, X, NewY) :- NewY is Y - 1.
new_position(down, X, Y, X, NewY) :- NewY is Y + 1.
new_position(right, X, Y, NewX, Y) :- NewX is X + 1.
new_position(left, X, Y, NewX, Y) :- NewX is X - 1.

/* VALID MOVE CHECK */
valid_move(X, Y) :- X >= 0, X =< 7, Y >= 0, Y =< 7.

/* CORE MOVEMENT MECHANICS */
process_move(Direction) :-
    % Cek sisa movement
    movement_left(Moves),
    (   Moves =< 0
    ->  write('Permainan selesai! Kamu kehabisan move.'), nl,
        fail  % Nanti disesuaikan dengan logika EndGame jika ada
    ;   move_player(Direction),
        heal_pokemon,
        write('HP Pokemon dipulihkan sebanyak 20% dari total max HP masing-masing.'), nl,
        player_position(X, Y),
        (   cell(X, Y, '#')
        ->  handle_grass(X, Y)
        ;   cell(X, Y, 'C')
        ->  handle_common_pokemon(X, Y)
        ;   true
        )
    ).

/* HEAL MECHANICS */
heal_pokemon :-
    % Party Pokemon
    forall(
        party_pokemon(Species, Level, HP, MaxHP, ATK, DEF, Skills),
        heal_single_pokemon(Species, Level, HP, MaxHP, ATK, DEF, Skills)
    ),
    % Inventory Pokemon
    forall(
        inventory_pokemon(Species, Level, HP, MaxHP, ATK, DEF, Skills),
        heal_single_pokemon(Species, Level, HP, MaxHP, ATK, DEF, Skills)
    ).

heal_single_pokemon(Species, Level, HP, MaxHP, ATK, DEF, Skills) :-
    NewHP is min(MaxHP, HP + (MaxHP * 0.2)),  % Menambahkan 20% dari MaxHP ke HP saat ini
    (   retract(party_pokemon(Species, Level, HP, MaxHP, ATK, DEF, Skills)),
        assertz(party_pokemon(Species, Level, NewHP, MaxHP, ATK, DEF, Skills))
    ;   retract(inventory_pokemon(Species, Level, HP, MaxHP, ATK, DEF, Skills)),
        assertz(inventory_pokemon(Species, Level, NewHP, MaxHP, ATK, DEF, Skills))
    ).

/* GRASS INTERACTION */
handle_grass(X, Y) :-
    write('Kamu memasuki semak-semak!'), nl,
    (   hidden_pokemon(X, Y, Species, Rarity, Level)
    ->  format('Kamu menemukan Pokemon dengan rarity ~w!~n', [Rarity]),
        battle_options(Species, Rarity, Level)
    ;   write('Sepertinya tidak ada tanda-tanda kehidupan disini...'), nl
    ).

handle_common_pokemon(X, Y) :-
    hidden_pokemon(X, Y, Species, common, Level),
    format('Kamu menemukan Pokemon common (~w)!~n', [Species]),
    battle_options(Species, common, Level).

/* BATTLE OPTIONS */
battle_options(Species, Rarity, Level) :-
    write('Pilih opsi:'), nl,
    write('1. Bertarung'), nl,
    write('2. Tangkap'), nl,
    write('3. Kabur (Noob)'), nl,
    read(Choice),
    process_choice(Choice, Species, Rarity, Level).

process_choice(1, Species, _, Level) :- start_battle(Species, Level).
process_choice(2, Species, Rarity, Level) :- catch_pokemon(Species, Rarity, Level).
process_choice(3, _, _, _) :- write('Kamu memilih kabur! Cupu banget masa kabur, tambah satu kesalahan MAS!~n').

/* CATCH MECHANICS */
catch_pokemon(Species, Rarity, Level) :-
    (   inventory(pokeball, Count), Count > 0
    ->  calculate_catch_rate(Rarity, CatchRate),
        (   CatchRate > 50
        ->  format('Berhasil menangkap ~w!~n', [Species]),
            add_to_inventory(Species, Level),
            update_pokeball_count
        ;   format('Gagal menangkap ~w!~nPersiapkan dirimu! Pertarungan epik baru saja dimulai!~n', [Species]),
            start_battle(Species, Level)
        )
    ;   write('Pokeball habis!~nPersiapkan dirimu! Pertarungan epik baru saja dimulai!~n'),
        start_battle(Species, Level)
    ).

calculate_catch_rate(Rarity, CatchRate) :-
    rarity_value(Rarity, Base),
    random(0, 35, Rand),
    CatchRate is Base + Rand,
    format('Catch Rate: ~w~n', [CatchRate]).

rarity_value(common, 40).
rarity_value(rare, 30).
rarity_value(epic, 25).
rarity_value(legendary, 20).

update_pokeball_count :-
    inventory(pokeball, Count),
    NewCount is Count - 1,
    retract(inventory(pokeball, Count)),
    assertz(inventory(pokeball, NewCount)).

/* INVENTORY MANAGEMENT */
add_to_inventory(Species, Level) :-
    pokemon_data(Species, _, _, [MaxHP, ATK, DEF], [Skill1, Skill2], _),
    assertz(inventory_pokemon(Species, Level, MaxHP, MaxHP, ATK, DEF, [Skill1, Skill2])).  % HP awal = MaxHP

show_inventory :-
    write('=== Inventory ==='), nl,
    forall(inventory(Item, Qty), format('- ~w: ~w~n', [Item, Qty])).

/* MOVE COMMANDS */
moveRight :- process_move(right).
moveLeft :- process_move(left).
moveUp :- process_move(up).
moveDown :- process_move(down).