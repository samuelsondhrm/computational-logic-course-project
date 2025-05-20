:- dynamic(in_battle/1).
:- dynamic(active_pokemon/2).
:- dynamic(pokemon_hp/2).
:- dynamic(defending/1).
:- dynamic(player_pokemon/1).
:- dynamic(current_player_party/1).
:- dynamic(current_active_pokemon/1).
:- dynamic(current_opponent/1).

:- include('pokemon.pl').

% HELPER FUNCTIONS
show_border :- format('================================================~n', []).
show_divider :- format('------------------------------------------------~n', []).
player_pokemon(pikachu).
player_pokemon(pidgey).
clear_screen :- 
    format('~n~n', []).

% BATTLE INITIALIZATION
start_battle :-
    clear_screen,
    get_random_wild_pokemon(WildPokemon),
    pokemon_data(WildPokemon, _, Type, [HP, ATK, DEF], Skills, _),
    retractall(in_battle(_)),
    assertz(in_battle(WildPokemon)),
    assertz(active_pokemon(opponent, WildPokemon)),
    assertz(pokemon_hp(WildPokemon, HP)),
    show_border,
    format('           WILD ~w MUNCUL!           ~n', [WildPokemon]),
    show_border,
    format('HP: ~w | Level: ~w~n~n', [HP, 5]),  % Asumsi level 5
    write('Pilih Pokemon aktif dengan choose_active_pokemon(nama_pokemon).'), nl.

get_random_wild_pokemon(Pokemon) :-
    findall(Name, pokemon_data(Name, _, _, _, _, _), AllPokemon),
    random_member(Pokemon, AllPokemon).

% PLAYER ACTIONS
choose_active_pokemon(Pokemon) :-
    ( \+ in_battle(_) ->
        write('Error: Belum memulai pertarungan! Gunakan start_battle terlebih dahulu.'), nl,
        fail
    ;
        true
    ),
    ( \+ player_pokemon(Pokemon) ->
        write('Error: Pokemon tidak ada di timmu!'), nl,
        fail
    ;
        true
    ),
    ( \+ pokemon_data(Pokemon, _, Type, [HP, ATK, DEF], Skills, _) ->
        write('Error: Data Pokemon tidak ditemukan di pokemon.pl!'), nl,
        fail
    ;
        true
    ),
    findall(pokemon(P, T, H, H, A, D, S, []),
            (player_pokemon(P),
             pokemon_data(P, _, T, [H, A, D], S, _)),
            PlayerParty),
    member(pokemon(Pokemon, Type, HP, HP, ATK, DEF, Skills, []), PlayerParty),
    retractall(active_pokemon(player, _)),
    retractall(pokemon_hp(Pokemon, _)),
    retractall(current_player_party(_)),
    retractall(current_active_pokemon(_)),
    assertz(active_pokemon(player, Pokemon)),
    assertz(pokemon_hp(Pokemon, HP)),
    assertz(current_player_party(PlayerParty)),
    assertz(current_active_pokemon(1)),
    format('~w dikirim ke arena!~n', [Pokemon]),
    battle_loop.

% BATTLE DISPLAY
print_battle_status :-
    active_pokemon(player, PlayerP),
    active_pokemon(opponent, OpponentP),
    pokemon_hp(PlayerP, PHP),
    pokemon_hp(OpponentP, OHP),
    pokemon_data(PlayerP, _, _, [PMaxHP|_], _, _),
    pokemon_data(OpponentP, _, _, [OMaxHP|_], _, _),
    
    show_border,
    format('               STATUS PERTARUNGAN               ~n', []),
    show_border,
    format(" PEMILIHAN POKEMON~n", []),
    format(" ~w (~w/~w HP)~n", [PlayerP, PHP, PMaxHP]),
    (defending(player) -> format(" [BERTAHAN]~n") ; true),
    show_divider,
    format(" LAWAN~n", []),
    format(" ~w (~w/~w HP)~n", [OpponentP, OHP, OMaxHP]),
    (defending(opponent) -> format(" [BERTAHAN]~n") ; true),
    show_border.

% BATTLE MECHANICS
battle_loop :-
    print_battle_status,
    show_action_menu,
    read(Action),
    handle_action(Action),
    check_battle_status,
    (in_battle(_) -> enemy_turn, battle_loop ; true).

show_action_menu :-
    format('PILIH AKSI:~n',[]),
    format('1. Serang~n',[]),
    format('2. Bertahan~n',[]),
    format('3. Gunakan Skill~n',[]),
    format('Masukkan pilihan (1-3): ',[]).

handle_action(1) :- attack, !.
handle_action(2) :- defend, !.
handle_action(3) :- use_skill, !.
handle_action(_) :- 
    format('Input tidak valid!~n',[]),
    battle_loop.

attack :-
    get_combatants(PlayerP, OpponentP),
    calculate_damage(PlayerP, OpponentP, Damage),
    update_opponent_hp(OpponentP, Damage),
    show_attack_result(PlayerP, OpponentP, Damage).

get_combatants(PlayerP, OpponentP) :-
    active_pokemon(player, PlayerP),
    active_pokemon(opponent, OpponentP).

calculate_damage(PlayerP, OpponentP, Damage) :-
    pokemon_data(PlayerP, _, _, [_,ATK,_], _, _),
    pokemon_data(OpponentP, _, _, [_,_,DEF], _, _),
    (   defending(opponent) 
        -> Damage is max(1, floor((ATK - DEF) * 0.7)),
           retract(defending(opponent))
        ;  Damage is max(1, ATK - DEF)
    ).

update_opponent_hp(OpponentP, Damage) :-
    pokemon_hp(OpponentP, CurrentHP),
    NewHP is CurrentHP - Damage,
    retractall(pokemon_hp(OpponentP, _)),
    assertz(pokemon_hp(OpponentP, NewHP)).

show_attack_result(PlayerP, OpponentP, Damage) :-
    pokemon_hp(OpponentP, NewHP),
    pokemon_data(OpponentP, _, _, [MaxHP|_], _, _),
    format('~w menyerang ~w!~n', [PlayerP, OpponentP]),
    format('Damage: ~w | HP tersisa: ~w/~w~n~n', [Damage, NewHP, MaxHP]).

% DEFEND MECHANIC
defend :-
    active_pokemon(player, P),
    (   defending(P) 
        -> format('Sudah dalam posisi bertahan!~n',[])
        ;  assertz(defending(P)),
           format('~w bersiap bertahan!~n', [P])
    ).

% SKILL SYSTEM
use_skill :-
    active_pokemon(player, P),
    pokemon_data(P, _, _, _, Skills, _),
    show_skills(Skills),
    format('Pilih skill (1-2): ',[]),
    read(N),
    (   between(1, 2, N),
        nth1(N, Skills, Skill),
        skill_data(Skill, _, Power, _)
        -> use_skill_action(P, Skill, Power)
        ;  format('Skill tidak valid!~n',[]),
           fail
    ).

show_skills(Skills) :-
    format('SKILL YANG TERSEDIA:~n',[]),
    nth1(1, Skills, S1), format('1. ~w~n', [S1]),
    nth1(2, Skills, S2), format('2. ~w~n', [S2]).

use_skill_action(P, Skill, Power) :-
    active_pokemon(opponent, OpponentP),
    update_opponent_hp(OpponentP, Power),
    format('~w menggunakan ~w!~n', [P, Skill]),
    format('Damage: ~w~n~n', [Power]).

% ENEMY AI
enemy_turn :-
    show_enemy_turn_header,
    random(1, 4, Action),
    (   Action = 1 -> enemy_attack
    ;   Action = 2 -> defend_opponent
    ;   skill_opponent
    ).

show_enemy_turn_header :-
    format('~n================ GILIRAN LAWAN ================~n',[]).

enemy_attack :-
    get_combatants(PlayerP, OpponentP),
    calculate_enemy_damage(OpponentP, PlayerP, Damage),
    update_player_hp(PlayerP, Damage),
    show_enemy_attack_result(OpponentP, PlayerP, Damage).

calculate_enemy_damage(OpponentP, PlayerP, Damage) :-
    pokemon_data(OpponentP, _, _, [_,ATK,_], _, _),
    pokemon_data(PlayerP, _, _, [_,_,DEF], _, _),
    (   defending(player)
        -> Damage is max(1, floor((ATK - DEF) * 0.7)),
           retract(defending(player))
        ;  Damage is max(1, ATK - DEF)
    ).
defend_opponent :-
    retractall(defending(opponent)),
    assertz(defending(opponent)),
    active_pokemon(opponent, OpponentPokemon),
    format('~w mengambil sikap bertahan, siap menahan serangan!~n', [OpponentPokemon]).

skill_opponent :-
    active_pokemon(opponent, OpponentPokemon),
    current_opponent(pokemon(OpponentPokemon, _, _, _, _, _, Skills, _)),
    length(Skills, NumSkills),
    (   NumSkills > 0 ->
        random(1, 3, SkillIndex),
        nth1(SkillIndex, Skills, Skill),
        (   skill_data(Skill, _, Damage, _) ->
            active_pokemon(player, PlayerPokemon),
            pokemon_hp(PlayerPokemon, PlayerHP),
            NewPlayerHP is PlayerHP - Damage,
            retractall(pokemon_hp(PlayerPokemon, _)),
            assertz(pokemon_hp(PlayerPokemon, NewPlayerHP)),
            format('~w melancarkan ~w dengan kekuatan dahsyat!~n', [OpponentPokemon, Skill]),
            format('Damage: ~w~n', [Damage]),
            format('HP ~w tersisa: ~w~n', [PlayerPokemon, NewPlayerHP])
        ;   format('Skill "~w" tidak valid untuk ~w, beralih ke serangan!~n', [Skill, OpponentPokemon]),
            attack_opponent
        )
    ;   format('Tidak ada skill untuk ~w, beralih ke serangan!~n', [OpponentPokemon]),
        attack_opponent
    ).
update_player_hp(PlayerP, Damage) :-
    pokemon_hp(PlayerP, CurrentHP),
    NewHP is CurrentHP - Damage,
    retractall(pokemon_hp(PlayerP, _)),
    assertz(pokemon_hp(PlayerP, NewHP)).

show_enemy_attack_result(OpponentP, PlayerP, Damage) :-
    pokemon_hp(PlayerP, NewHP),
    pokemon_data(PlayerP, _, _, [MaxHP|_], _, _),
    format('~w menyerang ~w!~n', [OpponentP, PlayerP]),
    format('Damage diterima: ~w | HP tersisa: ~w/~w~n~n', [Damage, NewHP, MaxHP]).

% BATTLE END CHECK
check_battle_status :-
    (check_player_fainted ; check_opponent_fainted).

check_battle_status :-
    active_pokemon(opponent, OpponentPokemon),
    pokemon_hp(OpponentPokemon, OpponentHP),
    (   OpponentHP =< 0 ->
        format('Kamu mengalahkan ~w!~n', [OpponentPokemon]),
        format('========= Pertarungan Selesai! =========~n'),
        retractall(in_battle(_)),
        retractall(active_pokemon(opponent, _)),
        retractall(pokemon_hp(OpponentPokemon, _)),
        retractall(defending(_)),
        retractall(current_opponent(_)),
        fail
    ;   check_active_pokemon_fainted
    ).

check_active_pokemon_fainted :-
    active_pokemon(player, PlayerPokemon),
    pokemon_hp(PlayerPokemon, PlayerHP),
    (   PlayerHP =< 0 ->
        format('~w pingsan!~n', [PlayerPokemon]),
        format('Game Over.~n'),
        format('========= Pertarungan Selesai! =========~n'),
        retractall(in_battle(_)),
        retractall(active_pokemon(_, _)),
        retractall(pokemon_hp(_, _)),
        retractall(defending(_)),
        retractall(current_player_party(_)),
        retractall(current_active_pokemon(_)),
        retractall(current_opponent(_)),
        fail
    ;   true
    ).

show_battle_result(win, Pokemon) :-
    format('~n================================================~n',[]),
    format('   ~w KALAH! ANDA MENANG!   ~n', [Pokemon]),
    format('================================================~n~n',[]).

show_battle_result(lose, Pokemon) :-
    format('~n================================================~n',[]),
    format('   ~w PINGSAN! ANDA KALAH!   ~n', [Pokemon]),
    format('================================================~n~n',[]).

end_battle :-
    retractall(in_battle(_)),
    retractall(active_pokemon(_, _)),
    retractall(pokemon_hp(_, _)),
    retractall(defending(_)).