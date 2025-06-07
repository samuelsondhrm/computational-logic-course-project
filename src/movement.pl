:- include('shared.pl').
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


/* GRASS INTERACTION */
handle_grass(X, Y) :-
    write('Kamu memasuki semak-semak!'), nl,
    (   hidden_pokemon(X, Y, Species, Level)
    ->  pokemon_data(Species, Rarity, _, _, _, _),
        format('Kamu menemukan ~w (Rarity: ~w, Level: ~d)!~n', [Species, Rarity, Level]),
        battle_options(Species, Rarity, Level, X, Y)
    ;   write('Sepertinya tidak ada tanda-tanda kehidupan disini...'), nl,
        assertz(interaction_completed(X, Y))  % Tandai semak kosong untuk dihapus nanti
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
    (   check_if_battle_over
    ->  assertz(interaction_completed(X, Y))  % Tandai untuk dihapus nanti
    ;   true
    ).

process_choice(2, Species, Rarity, Level, X, Y) :-
    catch_pokemon(Species, Rarity, Level, X, Y).

process_choice(3, _, _, _, _, _) :-
    write('Kamu memilih kabur! Cupu banget masa kabur, tambah satu kesalahan MAS!~n').

/* CATCH MECHANICS */
catch_pokemon(Species, Rarity, Level) :-
    (   inventory(pokeball, Count), Count > 0 ->
        % Use a pokeball
        NewCount is Count - 1,
        retract(inventory(pokeball, Count)),
        assertz(inventory(pokeball, NewCount)),
        format('Menggunakan Pokeball! Tersisa: ~w~n', [NewCount]),
        
        % Calculate catch rate using formula from rumus.pl
        base_catch_rate(Rarity, BaseRate),
        random(0, 36, RandomBonus),  % random(0, 36) gives 0-35
        CatchRate is BaseRate + RandomBonus,
        random(0, 100, Roll),
        format('Catch Rate: ~w%~n', [CatchRate]),
        
        (   Roll < CatchRate ->
            format('Berhasil menangkap ~w!~n', [Species]),
            add_to_inventory_caught(Species, Level)
        ;   format('Gagal menangkap ~w!~n', [Species])
        )
    ;   write('Pokeball habis! Tidak bisa menangkap Pokemon!'), nl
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
add_to_inventory_caught(Species, Level) :-
    pokemon_data(Species, _, _, [BaseHP, BaseATK, BaseDEF], AllSkills, _),
    MaxHP is BaseHP + (Level * 2),
    ATK is BaseATK + Level,
    DEF is BaseDEF + Level,
    get_next_pokemon_id(ID),
    get_skills_for_level(AllSkills, Level, Skills),
	findall(Qty, inventory(_, Qty), InvRes),
    sum_list(InvRes, ItemCount),
    findall(D, inventory_pokemon(D, _, _, _, _, _, _, _, _), InvPkmnRes),
    length(InvPkmnRes, InvPkmnCount),
	InvTotal is ItemCount + InvPkmnCount,
	(InvTotal < 40 ->
		assertz(inventory_pokemon(ID, Species, Level, MaxHP, MaxHP, ATK, DEF, Skills, 0)),
		format('~w assigned ID: ~w~n', [Species, ID]) ;
		handle_full_inventory(ID, Species, Level, MaxHP, MaxHP, ATK, DEF, Skills)
	).
    

/* MOVE COMMANDS */
moveRight :- process_move(right).
moveLeft :- process_move(left).
moveUp :- process_move(up).
moveDown :- process_move(down).
	