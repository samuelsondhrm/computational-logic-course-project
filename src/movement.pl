:- include('battle_mechanics.pl').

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
    ;   % Cek lokasi sebelumnya dan hapus simbol jika interaksi selesai
        (   interaction_completed(X, Y)
        ->  remove_cell(X, Y),
            retract(interaction_completed(X, Y))
        ;   true
        ),
        retract(player_position(X, Y)),
        assertz(player_position(NewX, NewY)),
        movement_left(Moves),
        NewMoves is Moves - 1,
        retract(movement_left(Moves)),
        assertz(movement_left(NewMoves))
    ).

/* REMOVE ICON AFTER MOVEMENT IF SUCCESS */
remove_cell(X, Y) :-
    (   cell(X, Y, _)
    ->  retract(cell(X, Y, _))
    ;   true
    ),
    (   hidden_pokemon(X, Y, _, _)
    ->  retract(hidden_pokemon(X, Y, _, _))
    ;   true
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
    movement_left(Moves),
    (   Moves =< 0
    ->  write('Movement habis! Boss Fight dimulai!'), nl,
        boss_fight  
    ;   
        move_player(Direction),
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
pokecenter :-
    movement_left(Moves),
    (   Moves =< 0
    ->  write('Movement habis! Tidak bisa menggunakan Pokecenter!'), nl,
        write('Boss Fight dimulai!'), nl,
        boss_fight
    ;   % Heal semua Pokemon di party ke MaxHP
        heal_all_party_pokemon,
        
        % Kurangi movement sebanyak 1
        NewMoves is Moves - 1,
        retract(movement_left(Moves)),
        assertz(movement_left(NewMoves)),
        nl,
        % Show results
        write('=== POKECENTER ==='), nl,
        write('Semua Pokemon di party telah disembuhkan ke MaxHP!'), nl,
        format('Movement tersisa: ~w~n', [NewMoves]),
        write('=================='), nl
    ).

heal_pokemon :-
    % Party Pokemon
    forall(
        party_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP),
        heal_single_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP, party)
    ),
    % Inventory Pokemon  
    forall(
        inventory_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP),
        heal_single_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP, inventory)
    ).

heal_single_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP, Location) :-
    NewHP is min(MaxHP, HP + floor(MaxHP * 0.2)),
    (   Location = party ->
        retract(party_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP)),
        assertz(party_pokemon(ID, Species, Level, NewHP, MaxHP, ATK, DEF, Skills, EXP))
    ;   Location = inventory ->
        retract(inventory_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP)),
        assertz(inventory_pokemon(ID, Species, Level, NewHP, MaxHP, ATK, DEF, Skills, EXP))
    ).

heal_all_party_pokemon :-
    forall(
        party_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP),
        (   retract(party_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP)),
            assertz(party_pokemon(ID, Species, Level, MaxHP, MaxHP, ATK, DEF, Skills, EXP)),
            format('~w (ID:~w) disembuhkan dari ~w/~w ke ~w/~w HP!~n', 
                   [Species, ID, HP, MaxHP, MaxHP, MaxHP])
        )
    ).

/* GRASS INTERACTION */
handle_grass(X, Y) :-
    write('Kamu memasuki semak-semak!'), nl,
    (   hidden_pokemon(X, Y, Species, Level)
    ->  pokemon_data(Species, Rarity, _, _, _, _),
        format('Kamu menemukan ~w (Rarity: ~w, Level: ~d)!~n', [Species, Rarity, Level]),
        battle_options(Species, Rarity, Level, X, Y)
    ;   write('Sepertinya tidak ada tanda-tanda kehidupan disini...'), nl,
        assertz(interaction_completed(X, Y))
    ).

handle_common_pokemon(X, Y) :-
    hidden_pokemon(X, Y, Species, Level),
    pokemon_data(Species, common, _, _, _, _),
    format('Kamu menemukan Pokemon common (~w, Level: ~d)!~n', [Species, Level]),
    battle_options(Species, common, Level, X, Y).

/* BATTLE OPTIONS */
battle_options(Species, Rarity, Level, X, Y) :-
    write('Pilih opsi:'), nl,
    write('1. Bertarung'), nl,
    write('2. Tangkap'), nl,
    write('3. Kabur (Noob)'), nl,
    read(Choice),
    process_choice(Choice, Species, Rarity, Level, X, Y).

process_choice(1, Species, _, Level, X, Y) :-
    start_battle(Species, Level),
    assertz(interaction_completed(X, Y)).

process_choice(2, Species, Rarity, Level, X, Y) :-
    catch_pokemon(Species, Rarity, Level), 
    assertz(interaction_completed(X, Y)). 

process_choice(3, _, _, _, X, Y) :-
    write('Kamu memilih kabur! Cupu banget masa kabur! Tambah satu kesalahan MAS!'), nl,
    assertz(interaction_completed(X, Y)). 

catch_pokemon(Species, Rarity, Level) :- 
    (   inventory(pokeball, Count), Count > 0 ->
        % Use pokeball
        NewCount is Count - 1,
        retract(inventory(pokeball, Count)),
        assertz(inventory(pokeball, NewCount)),
        format('Menggunakan Pokeball! Tersisa: ~w~n', [NewCount]),
        
        % Calculate catch rate
        base_catch_rate(Rarity, BaseRate),
        random(0, 36, RandomBonus),
        CatchRate is BaseRate + RandomBonus,
        random(0, 100, Roll),

        format('Catch Rate: ~w~n', [CatchRate]),  

        
        (   Roll < CatchRate ->
            write('Berhasil menangkap '), write(Species), write('!'), nl,  
            add_caught_pokemon(Species, Level)
        ;   write('Gagal menangkap '), write(Species), write('! '), 
            write(Species), write(' marah dan menyerang!'), nl,
            nl,
            write('Pertarungan dimulai!'), nl,
            start_battle(Species, Level)
        )
    ;   write('Pokeball habis! Tidak bisa menangkap Pokemon!'), nl
    ).
    
/* MOVE COMMANDS */
moveRight :- process_move(right).
moveLeft :- process_move(left).
moveUp :- process_move(up).
moveDown :- process_move(down).