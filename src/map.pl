:- include('shared.pl').
:- include('pokemon.pl').

/* FITUR TERSEDIA */
% Inisialisasi Map                   {initialize_map.}       -- UTAMA
% Melihat Map dengan Movement        {showMap.}              -- UTAMA
% Melihat isi rumput ada pokemon apa {check_location(X, Y).} -- Bisa dipakai untuk rules lain 

/* SHUFFLE HELPER */
shuffle(List, Shuffled) :-
    length(List, Len),
    shuffle_helper(List, Len, Shuffled).

shuffle_helper([], _, []).
shuffle_helper(List, Len, [Item|Shuffled]) :-
    Len > 0,
    random(0, Len, Index),
    nth0(Index, List, Item),
    delete(List, Item, Rest),
    Len1 is Len - 1,
    shuffle_helper(Rest, Len1, Shuffled).

/* INISIALISASI MAP */
initialize_map :-
    retractall(cell(_,_,_)),
    retractall(hidden_pokemon(_,_,_,_)),
    retractall(player_position(_, _)),
    retractall(movement_left(_)),
    assertz(movement_left(20)),  % Inisialisasi movement tersisa ke 20

    % Dapatkan semua koordinat (8x8 = 64 sel)
    findall((X,Y), (between(0,7,X), between(0,7,Y)), AllCoords),
    shuffle(AllCoords, Shuffled),

    % Pilih 32 koordinat untuk rumput
    length(GrassCoords, 32),
    append(GrassCoords, NonGrassCoords, Shuffled),

    % Tempatkan rumput
    place_grass(GrassCoords),

    % Tempatkan Pokémon
    place_pokemon(GrassCoords, NonGrassCoords),

    % Cari semua posisi kosong (bukan rumput '#' atau common Pokémon 'C')
    findall((X,Y), (
        between(0,7,X), between(0,7,Y),
        \+ cell(X,Y,'#'),  % Bukan rumput
        \+ cell(X,Y,'C')   % Bukan common Pokémon
    ), EmptyPositions),

    % Pastikan ada posisi kosong
    EmptyPositions \= [],

    % Acak posisi kosong dan pilih satu untuk player
    shuffle(EmptyPositions, ShuffledEmpty),
    ShuffledEmpty = [(PlayerX, PlayerY)|_],
    assertz(player_position(PlayerX, PlayerY)).  % Tempatkan player di posisi acak

/* PLACING GRASS */
place_grass([]).
place_grass([(X,Y)|Rest]) :-
    assertz(cell(X,Y,'#')),
    place_grass(Rest).

/* PLACING POKEMON */
place_pokemon(GrassCoords, NonGrassCoords) :-
    shuffle(GrassCoords, ShuffledGrass),
    place_pokemon_by_rarity([(legendary, 1), (epic, 3), (rare, 5)], ShuffledGrass, RemainingGrass),
    length(RemainingGrass, GrassLeft),
    length(NonGrassCoords, NonGrassLeft),
    TotalAvailable is GrassLeft + NonGrassLeft,
    MaxCommonInGrass is min(10, GrassLeft),
    UpperBound is MaxCommonInGrass + 1,
    random(0, UpperBound, CommonInGrass),
    CommonInNonGrass is 10 - CommonInGrass,
    (   CommonInGrass > 0
    ->  take(CommonInGrass, RemainingGrass, CommonGrassCoords, _),
        place_pokemon_by_rarity([(common, CommonInGrass)], CommonGrassCoords, _)
    ;   true
    ),
    (   CommonInNonGrass > 0
    ->  shuffle(NonGrassCoords, ShuffledNonGrass),
        take(CommonInNonGrass, ShuffledNonGrass, CommonNonGrassCoords, _),
        place_common_in_non_grass(CommonNonGrassCoords)
    ;   true
    ).

place_pokemon_by_rarity([], Coords, Coords).
place_pokemon_by_rarity([(Rarity, Count)|Rest], AvailableCoords, FinalCoords) :-
    take(Count, AvailableCoords, SelectedCoords, RemainingCoords),
    place_pokemon_of_rarity(Rarity, Count, SelectedCoords),
    place_pokemon_by_rarity(Rest, RemainingCoords, FinalCoords).

place_pokemon_of_rarity(_, 0, _).
place_pokemon_of_rarity(Rarity, Count, [(X,Y)|RestCoords]) :-
    Count > 0,
    get_rarity_pool(Rarity, Pool),
    random_member(Species, Pool),
    random(3, 16, Level),
    assertz(hidden_pokemon(X,Y,Species,Level)),
    NewCount is Count - 1,
    place_pokemon_of_rarity(Rarity, NewCount, RestCoords).

place_common_in_non_grass([]).
place_common_in_non_grass([(X,Y)|Rest]) :-
    get_rarity_pool(common, Pool),
    random_member(Species, Pool),
    random(3, 16, Level),
    assertz(cell(X,Y,'C')),
    assertz(hidden_pokemon(X,Y,Species,Level)),
    place_common_in_non_grass(Rest).

/* HELPER PREDICATES */
get_rarity_pool(Rarity, Pool) :-
    rarity_pool(Rarity, Pool).

random_member(Item, List) :-
    length(List, Length),
    random(0, Length, Index),
    nth0(Index, List, Item).

take(N, List, Taken, Rest) :-
    length(Taken, N),
    append(Taken, Rest, List).

/* SHOW MAP WITH GRID */
show_map :-
    write('       '), forall(between(0,7,X), (write(X), write('    '))), nl,
    write('   +'), forall(between(0,7,_), write('----+')), nl,
    forall(between(0,7,Y), (
        write(Y), write('  |'),
        forall(between(0,7,X), (
            write(' '),
            (player_position(X, Y) -> write('P')
            ; cell(X,Y,Symbol) -> write(Symbol)
            ; write(' ')),
            write('  |')
        )),
        nl,
        write('   +'), forall(between(0,7,_), write('----+')), nl
    )).


/* SHOW MAP WITH MOVEMENT LEFT */
showMap :-
    movement_left(Moves),
    format('Move left: ~d~n', [Moves]),
    write('       '), forall(between(0,7,X), (write(X), write('    '))), nl,
    write('   +'), forall(between(0,7,_), write('----+')), nl,
    forall(between(0,7,Y), (
        write(Y), write('  |'),
        forall(between(0,7,X), (
            write(' '),
            (player_position(X, Y) -> write('P')
            ; cell(X,Y,Symbol) -> write(Symbol)
            ; write(' ')),
            write('  |')
        )),
        nl,
        write('   +'), forall(between(0,7,_), write('----+')), nl
    )).

/* CHECK LOCATION */
check_location(X, Y) :-
    (   hidden_pokemon(X, Y, Species, Level)
    ->  format('Found a ~w (Level ~d) at (~d, ~d)!~n', [Species, Level, X, Y])
    ;   write('Nothing here.'), nl
    ).
	
/* SHOW MAP WITH ALTERNATE DISPLAY */
show_map_alt :-
    write('     '), forall(between(0,7,X), (write(X), write('   '))), nl,
    write('   +-'), forall(between(0,7,_), write('---+')), nl,
    forall(between(0,7,Y), (
        write(Y), write('  | '),
        forall(between(0,7,X), (
            (player_position(X, Y) -> write('P')
            ; cell(X,Y,Symbol) -> write(Symbol)
            ; write('.')),
            write(' | ')
        )),
        nl,
        write('   +-'), forall(between(0,7,_), write('---+')), nl
    )).