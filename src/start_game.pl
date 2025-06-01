:- include('shared.pl').
:- include('rumus.pl').
:- include('map.pl').
:- include('movement.pl').
:- include('game_state.pl').
:- include('inventory.pl'). % Tambahkan ini untuk menyertakan inventory.pl

% Inisialisasi permainan
start_game :-
	% inisialisasi rng
	randomize,
    % Meminta input nama pemain
    write('Masukkan nama pemain: '), nl,
    read(PlayerName),
    assertz(player_name(PlayerName)),
    
    % Hapus semua data lama
    retractall(game_state(_,_)),
    retractall(battle_state(_,_,_)),
    retractall(pokemon_party(_,_)),
    retractall(party_pokemon(_,_,_,_,_,_,_)),
    retractall(inventory_pokemon(_,_,_,_,_,_,_)),
    retractall(inventory(_,_)),
    retractall(active_effect(_,_,_)),
    retractall(player_name(_)),
    retractall(cell(_,_,_)),
    retractall(hidden_pokemon(_,_,_,_)),
    retractall(player_position(_, _)),
    retractall(movement_left(_)),
    retractall(in_battle(_)),
    retractall(active_pokemon(_, _)),
    retractall(pokemon_hp(_, _)),
    retractall(defending(_)),
    retractall(player_pokemon(_)),
    retractall(current_player_party(_)),
    retractall(current_active_pokemon(_)),
    retractall(current_opponent(_)),
    
    % Set state awal
    assertz(game_state(explore, 20)),
    
    % Inisialisasi inventory dengan 20 Poké Ball
    assertz(inventory(pokeball, 20)),
    
    % Generate peta
    initialize_map,
    
    % Memilih Pokémon starter
    choose_starters,
    
    % Tampilkan peta awal
    showMap,
    
    % Tambahkan panduan untuk pemain
    write('Gunakan perintah seperti moveRight, moveLeft, moveUp, moveDown untuk bergerak.'), nl,
    write('Gunakan showMap untuk melihat peta kapan saja.'), nl.

% Mencari Pokémon starter (hanya Charmander, Squirtle, Pidgey)
find_common_pokemon(Pool) :-
    findall(pokemon(Species, Level, HP, MaxHP, ATK, DEF, [Skill]),
        (member(Species, [charmander, squirtle, pidgey]),
         pokemon_data(Species, common, _, [BaseHP,BaseATK,BaseDEF], [Skill|_], _),
         Level = 5,
         MaxHP is BaseHP + (Level * 2),
         HP is MaxHP,
         ATK is BaseATK + Level,
         DEF is BaseDEF + Level),
        Pool).

% Pilih Pokémon starter
choose_starters :-
    write('Pilih 2 Pokémon starter (common):'), nl,
    find_common_pokemon(Pool),
    display_pokemon_list(Pool, 1),
    nl,
    get_two_valid_choices(Pool, Choices),
    create_starter_pokemon(Choices, StarterPokemons),
    % Tambahkan Pokémon starter ke inventory
    add_starters_to_inventory(StarterPokemons),
    % Tampilkan inventory
    show_inventory,
    % Pilih Pokémon dari inventory untuk party
    select_pokemon_for_party.

% Menambahkan starter Pokémon ke inventory
add_starters_to_inventory([]).
add_starters_to_inventory([pokemon(Species, Level, HP, MaxHP, ATK, DEF, Skills)|Rest]) :-
    add_to_inventory(Species, Level, HP, MaxHP, ATK, DEF, Skills),
    add_starters_to_inventory(Rest).

% Pilih Pokémon dari inventory untuk dimasukkan ke party
select_pokemon_for_party :-
    write('Pilih 2 Pokémon dari inventory untuk dimasukkan ke party:'), nl,
    show_inventory,
    get_two_valid_choices_from_inventory(Choices),
    move_to_party(Choices).

% Memvalidasi input 2 pilihan dari inventory
get_two_valid_choices_from_inventory(Choices) :-
    findall(Species, inventory_pokemon(Species, _, _, _, _, _, _), Pool),
    length(Pool, Len),
    repeat,
        write('Masukkan 2 nomor dalam format [N1, N2]. (contoh: [1, 3].): '),
        read(Input),
        (   Input = [N1, N2],
            N1 =\= N2,
            N1 >= 1, N1 =< Len,
            N2 >= 1, N2 =< Len
        ->  nth1(N1, Pool, C1),
            nth1(N2, Pool, C2),
            Choices = [C1, C2]
        ;   write('Input tidak valid. Silakan coba lagi.'), nl,
            fail
        ),
    !.

% Memindahkan Pokémon dari inventory ke party
move_to_party([Pokemon1, Pokemon2]) :-
    retract(inventory_pokemon(Pokemon1, Level1, HP1, MaxHP1, ATK1, DEF1, Skills1)),
    assertz(party_pokemon(Pokemon1, Level1, HP1, MaxHP1, ATK1, DEF1, Skills1)),
    retract(inventory_pokemon(Pokemon2, Level2, HP2, MaxHP2, ATK2, DEF2, Skills2)),
    assertz(party_pokemon(Pokemon2, Level2, HP2, MaxHP2, ATK2, DEF2, Skills2)),
    % Update player_pokemon untuk battle_mechanics.pl
    assertz(player_pokemon(Pokemon1)),
    assertz(player_pokemon(Pokemon2)).

% Menampilkan list Pokémon dengan nomor
display_pokemon_list([], _).
display_pokemon_list([P|Rest], N) :-
    write(N), write('. '),
    print_pokemon_info(P),
    N1 is N + 1,
    display_pokemon_list(Rest, N1).

print_pokemon_info(pokemon(Species, Lv, HP, MaxHP, ATK, DEF, _)) :-
    write(Species), write(' (Lv '), write(Lv), write(')'),
    write(' [HP: '), write(HP), write('/'), write(MaxHP), 
    write(' | ATK: '), write(ATK),
    write(' | DEF: '), write(DEF), write(']'), nl.

% Memvalidasi input 2 pilihan
get_two_valid_choices(Pool, Choices) :-
    length(Pool, Len),
    repeat,
        write('Masukkan 2 nomor dalam format [N1, N2]. (contoh: [1, 3].): '),
        read(Input),
        (   Input = [N1, N2],
            N1 =\= N2,
            N1 >= 1, N1 =< Len,
            N2 >= 1, N2 =< Len
        ->  nth1(N1, Pool, C1),
            nth1(N2, Pool, C2),
            Choices = [C1, C2]
        ;   write('Input tidak valid. Silakan coba lagi.'), nl,
            fail
        ),
    !.

% Membuat instance Pokémon starter
create_starter_pokemon([P1,P2], [pokemon(S1,5,HP1,MaxHP1,ATK1,DEF1,[Skill1]), 
                               pokemon(S2,5,HP2,MaxHP2,ATK2,DEF2,[Skill2])]) :-
    pokemon_data(S1, common, _, [BHP1,BATK1,BDEF1], [Skill1|_], _),
    MaxHP1 is BHP1 + (5 * 2),
    HP1 is MaxHP1,
    ATK1 is BATK1 + 5,
    DEF1 is BDEF1 + 5,
    pokemon_data(S2, common, _, [BHP2,BATK2,BDEF2], [Skill2|_], _),
    MaxHP2 is BHP2 + (5 * 2),
    HP2 is MaxHP2,
    ATK2 is BATK2 + 5,
    DEF2 is BDEF2 + 5.
	
show_party :-
	(party_pokemon(_, _, _, _, _, _, _) ->
	print_party ;
	write('Tidak ada Pokemon dalam party Anda.'), nl).

print_party :- 
	current_predicate(party_pokemon/7),
	party_pokemon(Species, Level, HP, MaxHP, ATK, DEF, [_]),
    print_pokemon_info(pokemon(Species, Level, HP, MaxHP, ATK, DEF, _)),
	fail.
print_party.

show_inventory_pkmn :-
	(inventory_pokemon(_, _, _, _, _, _, _) ->
	print_inventory_pokemon ;
	write('Tidak ada Pokemon dalam inventory Anda.'), nl).

print_inventory_pkmn :- 
	current_predicate(inventory_pokemon/7),
	inventory_pokemon(Species, Level, HP, MaxHP, ATK, DEF, [_]),
    print_pokemon_info(pokemon(Species, Level, HP, MaxHP, ATK, DEF, _)),
	fail.
print_inventory_pkmn.
