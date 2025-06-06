:- include('shared.pl').
:- include('rumus.pl').
:- include('map.pl').
:- include('movement.pl').
:- include('game_state.pl').
:- include('inventory.pl').

% Buatkan skill untuk pokemon berdasarkan skill
get_skills_for_level(AllSkills, Level, Skills) :-
    (   Level >= 10 ->
        Skills = AllSkills  % Give all skills at level 10+
    ;   AllSkills = [FirstSkill|_] ->
        Skills = [FirstSkill]  % Only first skill below level 10
    ;   Skills = []  % No skills if none available
    ).

show_pokemon_logo :-
    write('                                  ,\'\\                               '), nl,
    write('    _.----.        ____         ,\'  _\\   ___    ___     ____      '), nl,
    write('_,-\'       `.     |    |  /`.   \\,-\'    |   \\  /   |   |    \\  |`.'), nl,
    write('\\      __    \\    \'-. | /   `.  ___    |    \\/    |   \'-. \\ |  |'), nl,
    write(' \\.    \\ \\   |  __  |  |/    ,\',\'_  `.  |          | __  |    \\|  |'), nl,
    write('   \\    \\/   /,\' _`.|      ,\' / / / /   |          ,\' _`.|     |  |'), nl,
    write('    \\     ,-\'/  /   \\    ,\'   | \\/ / ,`.|         /  /   \\  |     |'), nl,
    write('     \\    \\ |   \\_/  |   `-.  \\    `\'  /|  |    ||   \\_/  | |\\    |'), nl,
    write('      \\    \\ \\      /       `-.\`.___,-\' |  |\\  /| \\      /  | |   |'), nl,
    write('       \\    \\ `.__,\'|  |`-._    `|      |__| \\/ |  `.__,\'|  | |   |'), nl,
    write('        \\_.-\'       |__|    `-._|              \'-.|     \'-. | |   |'), nl,
    write('                                `\'                            \'-._|'), nl,
    write('                    -=- PROLOG EDITION -=-                         '), nl,
    nl.

show_trainer_art :-
    write('░▒▓████████▓▒░▒▓██████▓▒░░▒▓█▓▒░░▒▓█▓▒░▒▓████████▓▒░       ░▒▓██████▓▒░░▒▓█▓▒░░▒▓█▓▒░▒▓████████▓▒░'), nl,
    write('░▒▓█▓▒░     ░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░             ░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░  ░▒▓█▓▒░    '), nl,
    write('░▒▓█▓▒░     ░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░             ░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░  ░▒▓█▓▒░    '), nl,
    write('░▒▓██████▓▒░░▒▓████████▓▒░▒▓███████▓▒░░▒▓██████▓▒░        ░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░  ░▒▓█▓▒░'), nl,
    write('░▒▓█▓▒░     ░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░             ░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░  ░▒▓█▓▒░ '), nl,
    write('░▒▓█▓▒░     ░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░             ░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░  ░▒▓█▓▒░'), nl,
    write('░▒▓█▓▒░     ░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓████████▓▒░       ░▒▓██████▓▒░ ░▒▓██████▓▒░   ░▒▓█▓▒░ '), nl,
    nl,
    nl,
    write('░▒▓███████▓▒░ ░▒▓██████▓▒░░▒▓███████▓▒░▒▓████████▓▒░▒▓█▓▒░▒▓███████▓▒░ ░▒▓██████▓▒░        ░▒▓███████▓▒░▒▓█▓▒░░▒▓█▓▒░░▒▓██████▓▒░▒▓████████▓▒░ '), nl,
    write('░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░   ░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░      ░▒▓█▓▒░      ░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░     '), nl,
    write('░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░   ░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░             ░▒▓█▓▒░      ░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░     '), nl,
    write('░▒▓███████▓▒░░▒▓████████▓▒░▒▓███████▓▒░  ░▒▓█▓▒░   ░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒▒▓███▓▒░       ░▒▓██████▓▒░░▒▓████████▓▒░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░     '), nl,
    write('░▒▓█▓▒░      ░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░   ░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░             ░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░     '), nl,
    write('░▒▓█▓▒░      ░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░   ░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░             ░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░     '), nl,
    write('░▒▓█▓▒░      ░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░   ░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░░▒▓██████▓▒░       ░▒▓███████▓▒░░▒▓█▓▒░░▒▓█▓▒░░▒▓██████▓▒░  ░▒▓█▓▒░     '), nl,
    nl,
    nl,
    write('                                     -=- PROLOG EDITION -=-                         '), nl,
    nl.
   
    
  
    
    
    
    nl,
    nl,
    write('                                     -=- PROLOG EDITION -=-                         '), nl,
    nl.

init_pokemon_id_counter :-
    retractall(next_pokemon_id(_)),
    assertz(next_pokemon_id(1)).

get_next_pokemon_id(ID) :-
    next_pokemon_id(ID),
    NextID is ID + 1,
    retract(next_pokemon_id(ID)),
    assertz(next_pokemon_id(NextID)).

% Inisialisasi permainan
start_game :-
clear_screen,
    show_pokemon_logo,
    sleep(2),  % Pause to show logo
    clear_screen,
    show_trainer_art,
    sleep(1),  % Pause to show trainer
    write('========================================================'), nl,
    write('                 PETUALANGAN DIMULAI!                    '), nl,
    write('========================================================'), nl,
    nl,
	% inisialisasi rng
	randomize,

    % inisialisasi id
    init_pokemon_id_counter,

    % Meminta input nama pemain
    write('Masukkan nama pemain: '), nl,
    read(PlayerName),
    assertz(player_name(PlayerName)),
    
    % Hapus semua data lama
    retractall(game_state(_,_)),
    retractall(battle_state(_,_,_)),
    retractall(pokemon_party(_,_)),
    retractall(party_pokemon(_,_,_,_,_,_,_,_)),
    retractall(inventory_pokemon(_,_,_,_,_,_,_,_)),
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
    retractall(pokemon_max_hp(_, _)),
    retractall(opponent_level(_)),
    
    % Set state awal
    assertz(game_state(explore, 20)),
    
    % Inisialisasi inventory dengan 20 Poké Ball
    assertz(inventory(pokeball, 40)),
    
    % Generate peta
    initialize_map,
    
    % Memilih Pokémon starter (langsung ke party)
    choose_starters,
    
    % Tampilkan party final
    write('Pokemon di party kamu:'), nl,
    show_party,
    
    % Tampilkan peta awal
    showMap,
    
    % Tambahkan panduan untuk pemain
    write('Gunakan perintah seperti moveRight, moveLeft, moveUp, moveDown untuk bergerak.'), nl,
    write('Gunakan showMap untuk melihat peta kapan saja.'), nl.



% Mencari Pokémon starter (hanya Charmander, Squirtle, Pidgey)
find_common_pokemon(Pool) :-
    findall(pokemon(Species, Level, HP, MaxHP, ATK, DEF, Skills),
        (member(Species, [charmander, squirtle, pidgey]),
         pokemon_data(Species, common, _, [BaseHP,BaseATK,BaseDEF], AllSkills, _),
         Level = 5,
         MaxHP is BaseHP + (Level * 2),
         HP is MaxHP,
         ATK is BaseATK + Level,
         DEF is BaseDEF + Level,
         get_skills_for_level(AllSkills, Level, Skills)),
        Pool).

% Pilih Pokémon starter (langsung masuk ke party)
choose_starters :-
    write('Pilih 2 Pokémon starter (common):'), nl,
    find_common_pokemon(Pool),
    display_pokemon_list(Pool, 1),
    nl,
    get_two_valid_choices(Pool, Choices),
    create_starter_pokemon(Choices, StarterPokemons),
    % Langsung tambahkan ke party (bukan inventory)
    add_starters_to_party(StarterPokemons).

% Menambahkan starter Pokémon langsung ke party
add_starters_to_party([]).
add_starters_to_party([pokemon(Species, Level, HP, MaxHP, ATK, DEF, Skills)|Rest]) :-
    get_next_pokemon_id(ID), % Get unique ID
    assertz(party_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, 0)),
    assertz(player_pokemon(ID)), % Store ID instead of species
    add_starters_to_party(Rest).


% Menampilkan party
show_party :-
    findall(ID, party_pokemon(ID, _, _, _, _, _, _, _, _), PtyPkmnRes),
    length(PtyPkmnRes, SumPtyPkmn),
    format('~w/4 slot party diisi.~n', [SumPtyPkmn]),
    forall(party_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, _, EXP),
           (format('- ID:~w ~w (Lv ~w) [HP: ~w/~w | ATK: ~w | DEF: ~w | EXP: ~w]~n', 
                   [ID, Species, Level, HP, MaxHP, ATK, DEF, EXP]))).
            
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

% Membuat instance Pokémon starter dari pilihan
create_starter_pokemon([pokemon(S1,_,_,_,_,_,_), pokemon(S2,_,_,_,_,_,_)], 
                       [pokemon(S1,5,HP1,MaxHP1,ATK1,DEF1,Skills1), 
                        pokemon(S2,5,HP2,MaxHP2,ATK2,DEF2,Skills2)]) :-
    pokemon_data(S1, common, _, [BHP1,BATK1,BDEF1], AllSkills1, _),
    get_skills_for_level(AllSkills1, 5, Skills1), % Level 5 = only first skill
    MaxHP1 is BHP1 + (5 * 2),
    HP1 is MaxHP1,
    ATK1 is BATK1 + 5,
    DEF1 is BDEF1 + 5,
    pokemon_data(S2, common, _, [BHP2,BATK2,BDEF2], AllSkills2, _),
    get_skills_for_level(AllSkills2, 5, Skills2), % Level 5 = only first skill
    MaxHP2 is BHP2 + (5 * 2),
    HP2 is MaxHP2,
    ATK2 is BATK2 + 5,
    DEF2 is BDEF2 + 5.