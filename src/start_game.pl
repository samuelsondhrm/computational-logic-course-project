:- include('pokemon.pl').
:- include('game_state,pl').
:- include('rumus.pl').

start_game :-
    % Hapus semua data lama
    retractall(game_state(_,_)),
    retractall(battle_state(_,_,_)),
    retractall(pokemon_party(_,_)),
    retractall(inventory(_,_)),
    retractall(active_effect(_,_,_)),

    % Set state awal
    asserta(game_state(explore, 20)),
    
    % Tambahkan 2 Pokemon starter
    asserta(pokemon_party(2, [
        pokemon(charmander, 5, 35, 15, 10, [scratch]),
        pokemon(squirtle, 5, 40, 12, 15, [tackle])
    ])),
    
    % Set inventory awal
    asserta(inventory(pokeball, 20)),
    
    % Generate peta (contoh sederhana)
    asserta(map(4,4, player)),  % Posisi pemain
    asserta(map(3,3, grass)),    % Contoh rumput
    asserta(map(5,5, pokemon(pidgey,8))), % Pokemon liar


choose_starters :-
    write('Pilih 2 Pokemon starter (common):'), nl,
    find_common_pokemon(Pool),
    display_pokemon_list(Pool, 1),
    nl,
    get_two_valid_choices(Pool, Choices),
    create_starter_pokemon(Choices, StarterPokemons),
    retract(pokemon_party(_, _)),
    asserta(pokemon_party(2, StarterPokemons)).

% Mencari semua Pokemon common
find_common_pokemon(Pool) :-
    findall(pokemon(Species, Level, HP, ATK, DEF, Skills),
        (pokemon_species(Species, common, _, BaseStats, Skills, _),
         Level = 5,
         calculate_stats(BaseStats, Level, [HP, ATK, DEF])),
        Pool).

% Menampilkan list Pokemon dengan nomor
display_pokemon_list([], _).
display_pokemon_list([P|Rest], N) :-
    write(N), write('. '),
    print_pokemon_info(P),
    N1 is N + 1,
    display_pokemon_list(Rest, N1).

print_pokemon_info(pokemon(Species, Lv, HP, ATK, DEF, _)) :-
    write(Species), write(' (Lv '), write(Lv), write(')'),
    write(' [HP: '), write(HP), 
    write(' | ATK: '), write(ATK),
    write(' | DEF: '), write(DEF), write(']'), nl.

% Memvalidasi input 2 pilihan
get_two_valid_choices(Pool, [C1,C2]) :-
    length(Pool, Len),
    repeat,
        write('Masukkan 2 nomor (contoh: 1 3): '),
        read_line_to_string(user_input, Input),
        split_string(Input, " ", "", [S1,S2]),
        atom_number(S1, N1),
        atom_number(S2, N2),
        N1 =\= N2,
        N1 >= 1, N1 =< Len,
        N2 >= 1, N2 =< Len,
    !,
    nth1(N1, Pool, C1),
    nth1(N2, Pool, C2).

% Membuat instance Pokemon starter
create_starter_pokemon([P1,P2], [pokemon(S1,5,HP1,ATK1,DEF1,[Skill1]), 
                               pokemon(S2,5,HP2,ATK2,DEF2,[Skill2])]) :-
    pokemon_species(S1, common, _, [BHP1,BATK1,BDEF1], [Skill1|_], _),
    HP1 is BHP1 + 10,  % Base HP + (5*2)
    ATK1 is BATK1 + 5, % Base ATK + 5
    DEF1 is BDEF1 + 5, % Base DEF + 5
    pokemon_species(S2, common, _, [BHP2,BATK2,BDEF2], [Skill2|_], _),
    HP2 is BHP2 + 10,
    ATK2 is BATK2 + 5,
    DEF2 is BDEF2 + 5.
