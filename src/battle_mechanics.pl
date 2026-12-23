% HELPER FUNCTIONS
show_border :- format('================================================~n', []).
show_divider :- format('------------------------------------------------~n', []).

% BATTLE INITIALIZATION
start_battle(_, _) :-
    \+ party_pokemon(_, _, _, _, _, _, _, _, _), !,
    write('Tidak ada Pokemon di party! Pertarungan tidak bisa dimulai.'), nl.
start_battle(Species, Level) :-
	retractall(active_pokemon(_, _)),
    retractall(pokemon_hp(_, _)),
    end_battle,
    pokemon_data(Species, _, Type, [BaseHP, ATK, DEF], Skills, _),
    MaxHP is BaseHP + (Level * 2),  % Hitung MaxHP
    HP is MaxHP,  % Current HP = MaxHP di awal
    retractall(in_battle(_)),
    retractall(opponent_level(_)),
    assertz(in_battle(Species)),
    assertz(opponent_level(Level)),
    assertz(active_pokemon(opponent, Species)),
    assertz(pokemon_hp(Species, HP)),
    assertz(pokemon_max_hp(Species, MaxHP)),  % Simpan MaxHP 
    show_border,
    format('           WILD ~w (Level ~d) MUNCUL!           ~n', [Species, Level]),
    show_border,
    format('HP: ~w/~w | Level: ~w~n~n', [HP, MaxHP, Level]),  % Format HP
    
    write('Pilih Pokemon aktif dengan choose_active_pokemon(ID).'), nl,
    write('Daftar Pokemon di party:'), nl,
    show_available_party_pokemon,
    nl,
    write('Masukkan ID Pokemon yang ingin digunakan: '),
    read(PokemonID),

    choose_active_pokemon(PokemonID).

show_available_party_pokemon :-
    forall(
        (party_pokemon(ID, Species, Level, HP, MaxHP, _, _, _, _), HP > 0),
        format('- ID:~w ~w (Lv ~w) [HP: ~w/~w]~n', [ID, Species, Level, HP, MaxHP])
    ).

% PLAYER ACTIONS
choose_active_pokemon(ID) :-
    ( \+ in_battle(_) ->
        write('Error: Belum memulai pertarungan! Gunakan start_battle terlebih dahulu.'), nl,
        fail
    ; \+ integer(ID) ->
        write('Error: ID harus berupa angka!'), nl,
        retry_pokemon_selection
    ; \+ player_pokemon(ID) ->
        write('Error: Pokemon dengan ID tersebut tidak ada di tim kamu!'), nl,
        retry_pokemon_selection
    ; \+ party_pokemon(ID, _, _, _, _, _, _, _, _) ->
        write('Error: Pokemon dengan ID tersebut tidak ada di party!'), nl,
        retry_pokemon_selection
    ; party_pokemon(ID, Species, _, HP, _, _, _, _, _),
      HP =< 0 ->
        format('Error: ~w (ID:~w) sudah pingsan! Pilih Pokemon lain.~n', [Species, ID]),
        retry_pokemon_selection
    ; send_to_arena(ID)
    ).

send_to_arena(ID) :-
    party_pokemon(ID, Species, _, HP, _, _, _, _, _),
    retractall(active_pokemon(player, _)),
    retractall(pokemon_hp(ID, _)), % Clear data
    retractall(current_player_party(_)),
    retractall(current_active_pokemon(_)),
    assertz(active_pokemon(player, ID)), % Store ID 
    assertz(pokemon_hp(ID, HP)), % ID untuk HP tracking
    assertz(current_active_pokemon(1)),
    format('~w (ID:~w) dikirim ke arena!~n', [Species, ID]),
    battle_loop.

retry_pokemon_selection :-
    nl,
    write('Pokemon di party:'), nl,
    show_available_party_pokemon,
    nl,
    write('Masukkan ID Pokemon yang ingin digunakan: '),
    read(NewID),
    choose_active_pokemon(NewID).

use_skill_action(Species, Skill, Power) :-
    skill_data(Skill, _, Power, Effect),
    (Effect = [heal(_), sleep(_)] ->
        % Healing effect
        active_pokemon(opponent, OpponentP),
        apply_chance_effect(Effect, OpponentP, Species, Skill)
    ;   % Efek damage dll.
        active_pokemon(opponent, OpponentP),
		active_pokemon(player, PlayerID),
		type_mod(PlayerID, OpponentP, 1, TypeMod),
		(   defending(opponent) 
			-> Damage is max(1, floor(Power * 0.7 * TypeMod)),
			retract(defending(opponent))
			;  Damage is max(1, floor(Power * 1.0 * TypeMod))
		),
        update_opponent_hp(OpponentP, Damage),
        format('~w menggunakan ~w!~n', [Species, Skill]),
        format('Damage: ~w~n', [Damage]),
        apply_chance_effect(Effect, OpponentP, Species, Skill)
    ).

apply_chance_effect(none, _, _, _).
apply_chance_effect(chance_effect(Chance, Effect), Target, Source, Skill) :-
    random(0, 100, Roll),     % RNG 0 sampai 100
    ChancePercent is Chance * 100,
    (Roll < ChancePercent ->  % Compare sama % chance
        apply_effect(Effect, Target, Source, Skill),
        format('Efek ~w berhasil diaktifkan!~n', [Skill])
    ; 
        format('Efek ~w gagal diaktifkan.~n', [Skill])
    ).
apply_chance_effect([heal(Percent), sleep(Turns)], _, Source, _) :-
    active_pokemon(player, PlayerID),
    pokemon_hp(PlayerID, CurrentHP),
    party_pokemon(PlayerID, _, _, _, MaxHP, _, _, _, _),
    HealAmount is round(MaxHP * Percent),
    NewHP is min(MaxHP, CurrentHP + HealAmount),
    retractall(pokemon_hp(PlayerID, _)),
    assertz(pokemon_hp(PlayerID, NewHP)),
    assertz(sleeping(PlayerID, Turns)),
    format('~w pulih ~w HP dan tertidur selama ~w giliran!~n', [Source, HealAmount, Turns]).

apply_effect(Effect, Target, Source, Skill) :-
    (   Target = mewtwo
    ->  format('Mewtwo immune terhadap efek status!~n', [])
    ;   (   Effect = dot(Damage, Turns)
        ->  assertz(dot_effect(Target, Damage, Turns, Skill)),
            format('~w terkena efek damage berkelanjutan!~n', [Target])
        ;   Effect = atk_down(Amount)
        ->  assertz(atk_down(Target, Amount)),
            format('~w kehilangan ~w ATK!~n', [Target, Amount])
        ;   Effect = paralyze
        ->  assertz(paralyzed(Target)),
            format('~w terkena paralysis!~n', [Target])
        ;   Effect = sleep(Turns)
        ->  assertz(sleeping(Target, Turns)),
            format('~w tertidur selama ~w giliran!~n', [Target, Turns])
        ;   Effect = confuse(Turns)
        ->  assertz(sleeping(Target, Turns)),  % Gunakan sleeping untuk confuse
            format('~w menjadi bingung selama ~w giliran!~n', [Target, Turns])
        )
    ).
process_turn_effects(PokemonID) :-
    % Efek DoT
    forall(dot_effect(PokemonID, Damage, TurnsLeft, Skill),
           update_dot_effect(PokemonID, Damage, TurnsLeft, Skill)),
    
    % Paralysis
    (paralyzed(PokemonID) ->
        random(0.0, 1.0, ParaRoll),
        (ParaRoll < 0.5 ->  % 50% chance to skip turn if paralyzed
            format('~w terlalu lumpuh untuk bergerak!~n', [PokemonID]),
            fail
        ; true)
    ; true),
    
    % Sleep
    (sleeping(PokemonID, TurnsLeft) ->
        NewTurns is TurnsLeft - 1,
        (NewTurns =< 0 ->
            retractall(sleeping(PokemonID, _)),
            format('~w terbangun!~n', [PokemonID])
        ;
            retractall(sleeping(PokemonID, _)),
            assertz(sleeping(PokemonID, NewTurns)),
            format('~w masih tertidur...~n', [PokemonID]),
            fail
        )
    ; true).

% BATTLE DISPLAY
print_battle_status :-
    active_pokemon(player, PlayerID),
    active_pokemon(opponent, OpponentP),
    pokemon_hp(PlayerID, PHP),
    pokemon_hp(OpponentP, OHP),

    % Get player Pokemon data dari ID
    party_pokemon(PlayerID, PlayerSpecies, PlayerLevel, _, PMaxHP, _, _, _, _),
    
    % Get opponent Pokemon MaxHP dari data yg disimpan
    (   pokemon_max_hp(OpponentP, OMaxHP)  
    ->  true
    ;   pokemon_data(OpponentP, _, _, [BaseOHP|_], _, _),
        (   opponent_level(OpponentLevel)
        ->  OMaxHP is BaseOHP + (OpponentLevel * 2)  
        ;   OMaxHP is BaseOHP + (5 * 2)
        )
    ),
    
    show_border,
    format('               STATUS PERTARUNGAN               ~n', []),
    show_border,
    format(" POKEMON PEMAIN~n", []),
    format(" ~w (ID:~w) (~w/~w HP)~n", [PlayerSpecies, PlayerID, PHP, PMaxHP]),
    (defending(PlayerID) -> format(" [BERTAHAN]~n", []) ; true), % Use ID for defending check
    show_divider,
    format(" POKEMON LAWAN~n", []),
    format(" ~w (~w/~w HP)~n", [OpponentP, OHP, OMaxHP]),
    (defending(opponent) -> format(" [BERTAHAN]~n", []) ; true),
    show_border.


% BATTLE MECHANICS
decrement_cooldowns :-
	forall(skill_cooldown(Skill, TurnsLeft),
            (   NewTurns is TurnsLeft - 1,
                (   NewTurns =< 0
                ->  retract(skill_cooldown(Skill, TurnsLeft))
                ;   retract(skill_cooldown(Skill, TurnsLeft)),
                    assertz(skill_cooldown(Skill, NewTurns))
                )
    )).

battle_loop :-
    (in_battle(_) ->  % Only continue if still in battle
        print_battle_status,
        % (skip_turn(
		show_action_menu,
        read(Action),
        handle_action(Action),
        (check_if_battle_over ->
            true  % Battle ended, exit loop
        ;   
            enemy_turn,
            decrement_cooldowns,
            (check_if_battle_over ->
                true  % Battle ended after enemy turn
            ;   
                battle_loop  % Continue battle
            )
        )
    ;   
        true  % Battle already ended, exit
    ).
show_action_menu :-
    format('PILIH AKSI:~n',[]),
    format('1. Serang~n',[]),
    format('2. Bertahan~n',[]),
    format('3. Gunakan Skill~n',[]),
    format('Masukkan pilihan (1-3): ',[]).

handle_action(1) :- !, attack.
handle_action(2) :- !, defend.
handle_action(3) :- !, use_skill.
handle_action(_) :- 
    format('Input tidak valid!~n',[]),
    show_action_menu,
    read(Action),
    handle_action(Action).

attack :-
    get_combatants(PlayerID, OpponentP),
    calculate_damage(PlayerID, OpponentP, Damage),
    update_opponent_hp(OpponentP, Damage),
    party_pokemon(PlayerID, PlayerSpecies, _, _, _, _, _, _, _),
    show_attack_result(PlayerSpecies, OpponentP, Damage).

get_combatants(PlayerID, OpponentP) :-
    active_pokemon(player, PlayerID),
    active_pokemon(opponent, OpponentP).

chek_eff(_, [], 1).
chek_eff(DefType, [[L, X]|Res], Out) :-
	(member(DefType, L) ->
		Out is X ;
		chek_eff(DefType, Res, Out)
	).

check_eff(AtkType, DefType, Out) :-
	(effectiveness(AtkType, _, _) ->
		findall([L, X], effectiveness(AtkType, L, X), Res),
		chek_eff(DefType, Res, Out);
		Out is 1
	).

type_mod(PlayerID, OpponentP, X, Out) :-
	party_pokemon(PlayerID, Species, _, _, _, _, _, _, _),
	pokemon_data(Species, _, PlayerType, [_,_,_], _, _),
	pokemon_data(OpponentP, _, OpponentType, [_,_,_], _, _),
	(X is 1 ->
		check_eff(PlayerType, OpponentType, Out) ;
		check_eff(OpponentType, PlayerType, Out)
	).

calculate_damage(PlayerID, OpponentP, Damage) :-
    party_pokemon(PlayerID, _, _, _, _, ATK, _, _, _),
    pokemon_data(OpponentP, _, _, [_,_,BaseDEF], _, _),
    (   opponent_level(OpponentLevel)
    ->  DEF is BaseDEF + OpponentLevel
    ;   DEF is BaseDEF + 5  % fallback
    ),
    type_mod(PlayerID, OpponentP, 1, TypeMod),
    (   defending(opponent) 
        -> Damage is max(1, floor((ATK - DEF) * 0.7 * TypeMod)),
           retract(defending(opponent))
        ;  Damage is max(1, floor((ATK - DEF) * 1.0 * TypeMod))
    ).

update_opponent_hp(OpponentP, Damage) :-
    pokemon_hp(OpponentP, CurrentHP),
    NewHP is CurrentHP - Damage,
    retractall(pokemon_hp(OpponentP, _)),
    assertz(pokemon_hp(OpponentP, NewHP)).

show_attack_result(PlayerSpecies, OpponentP, Damage) :-
    pokemon_hp(OpponentP, NewHP),
    (   pokemon_max_hp(OpponentP, MaxHP)
    ->  true
    ;   pokemon_data(OpponentP, _, _, [BaseHP|_], _, _),
        (   opponent_level(Level)
        ->  MaxHP is BaseHP + (Level * 2)
        ;   MaxHP is BaseHP + (5 * 2)
        )
    ),
    format('~w menyerang ~w!~n', [PlayerSpecies, OpponentP]),
    format('Damage: ~w | HP tersisa: ~w/~w~n~n', [Damage, NewHP, MaxHP]).

% DEFEND MECHANIC   
defend :-
    active_pokemon(player, PlayerID),
    (   defending(PlayerID) 
        -> format('Sudah dalam posisi bertahan!~n', [])
        ;  assertz(defending(PlayerID)), % Use ID for defending
           party_pokemon(PlayerID, Species, _, _, _, _, _, _, _),
           format('~w bersiap bertahan!~n', [Species])
    ).

% SKILL SYSTEM
use_skill :-
    active_pokemon(player, PlayerID),
    party_pokemon(PlayerID, Species, _, _, _, _, _, Skills, _),
    length(Skills, SkillCount),
    (   SkillCount > 0 ->
        show_skills(Skills),
        format('Pilih skill (1-~w): ', [SkillCount]),
        read(N),
        (   integer(N),
            between(1, SkillCount, N),
            nth1(N, Skills, Skill),
            skill_data(Skill, _, Power, _)
        ->  use_skill_action(Species, Skill, Power)
        ;   format('Skill tidak valid! Silakan pilih nomor 1-~w.~n', [SkillCount]),
            use_skill  % Retry skill selection
        )
    ;   format('Pokemon ini tidak memiliki skill!~n', []),
        battle_loop  % Return to main battle menu
    ).
    
show_skills([]) :-
    format('Tidak ada skill tersedia.~n', []).
show_skills([Skill]) :-
    format('SKILL YANG TERSEDIA:~n', []),
    format('1. ~w~n', [Skill]).
show_skills([Skill1, Skill2]) :-
    format('SKILL YANG TERSEDIA:~n', []),
    format('1. ~w~n', [Skill1]),
    format('2. ~w~n', [Skill2]).
show_skills([Skill1, Skill2, Skill3]) :-
    format('SKILL YANG TERSEDIA:~n', []),
    format('1. ~w~n', [Skill1]),
    format('2. ~w~n', [Skill2]),
    format('3. ~w~n', [Skill3]).
show_skills([Skill1, Skill2, Skill3, Skill4]) :-
    format('SKILL YANG TERSEDIA:~n', []),
    format('1. ~w~n', [Skill1]),
    format('2. ~w~n', [Skill2]),
    format('3. ~w~n', [Skill3]),
    format('4. ~w~n', [Skill4]).

% ENEMY AI
enemy_turn :-
    active_pokemon(opponent, OpponentPokemon),
    (   OpponentPokemon = mewtwo
    ->  boss_turn
    ;
        show_enemy_turn_header,
        random(1, 4, Action),
        (   Action = 1 -> enemy_attack
        ;   Action = 2 -> defend_opponent
        ;   skill_opponent
        )
    ).

show_enemy_turn_header :-
    format('~n================ GILIRAN LAWAN ================~n',[]).

enemy_attack :-
    get_combatants(PlayerID, OpponentP),
    calculate_enemy_damage(OpponentP, PlayerID, Damage),
    update_player_hp(PlayerID, Damage),
    party_pokemon(PlayerID, PlayerSpecies, _, _, _, _, _, _, _),
    show_enemy_attack_result(OpponentP, PlayerSpecies, Damage).

calculate_enemy_damage(OpponentP, PlayerID, Damage) :-
    pokemon_data(OpponentP, _, _, [_,BaseOATK,_], _, _),
    (   opponent_level(OpponentLevel)
    ->  ATK is BaseOATK + OpponentLevel
    ;   ATK is BaseOATK + 5  % fallback
    ),

    party_pokemon(PlayerID, _, _, _, _, _, DEF, _, _),
    type_mod(PlayerID, OpponentP, 2, TypeMod),
    (   defending(PlayerID)
        -> Damage is max(1, floor((ATK - DEF) * 0.7 * TypeMod)),
           retract(defending(PlayerID))
        ;  Damage is max(1, floor((ATK - DEF) * 1.0 * TypeMod))
    ).

defend_opponent :-
    retractall(defending(opponent)),
    assertz(defending(opponent)),
    active_pokemon(opponent, OpponentPokemon),
    format('~w mengambil sikap bertahan, siap menahan serangan!~n', [OpponentPokemon]).
    
handle_opponent_attack_skill(OpponentPokemon, Skill, Power) :-
    active_pokemon(player, PlayerID),
    pokemon_hp(PlayerID, PlayerHP),
	type_mod(PlayerID, OpponentPokemon, 2, TypeMod),
	(   defending(PlayerID)
        -> Damage is max(1, floor(Power * 0.7 * TypeMod)),
           retract(defending(PlayerID))
        ;  Damage is max(1, floor(Power * 1.0 * TypeMod))
    ),
    NewPlayerHP is PlayerHP - Damage,
    retractall(pokemon_hp(PlayerID, _)),
    assertz(pokemon_hp(PlayerID, NewPlayerHP)),
    party_pokemon(PlayerID, PlayerSpecies, _, _, _, _, _, _, _),
    format('~w melancarkan ~w!~n', [OpponentPokemon, Skill]),
    format('Damage: ~w~n', [Damage]),
    format('HP ~w tersisa: ~w~n', [PlayerSpecies, NewPlayerHP]).
skill_opponent :-
    active_pokemon(opponent, OpponentPokemon),
    pokemon_data(OpponentPokemon, _, _, _, AllSkills, _),
    opponent_level(Level),
    get_skills_for_level(AllSkills, Level, Skills),
    length(Skills, NumSkills),
    (   NumSkills > 0 ->
        random_member(Skill, Skills),
        skill_data(Skill, _, Power, Effect),
        (Effect = [heal(Percent), sleep(Turns)] ->
            % Handle healing for opponent
            pokemon_hp(OpponentPokemon, CurrentHP),
            pokemon_max_hp(OpponentPokemon, MaxHP),
            HealAmount is round(MaxHP * Percent),
            NewHP is min(MaxHP, CurrentHP + HealAmount),
            retractall(pokemon_hp(OpponentPokemon, _)),
            assertz(pokemon_hp(OpponentPokemon, NewHP)),
            assertz(sleeping(OpponentPokemon, Turns)),
            format('~w menggunakan Rest!~n', [OpponentPokemon]),
            format('~w pulih ~w HP dan tertidur selama ~w giliran!~n', 
                   [OpponentPokemon, HealAmount, Turns])
        ;   % Handle normal attack skills
            handle_opponent_attack_skill(OpponentPokemon, Skill, Power)
        )
    ;   format('Tidak ada skill untuk ~w, beralih ke serangan!~n', [OpponentPokemon]),
        enemy_attack
    ).

update_player_hp(PlayerID, Damage) :-
    pokemon_hp(PlayerID, CurrentHP),
    NewHP is CurrentHP - Damage,
    retractall(pokemon_hp(PlayerID, _)),
    assertz(pokemon_hp(PlayerID, NewHP)),
    % Also update the party_pokemon data
    party_pokemon(PlayerID, Species, Level, _, MaxHP, ATK, DEF, Skills, EXP),
    retract(party_pokemon(PlayerID, Species, Level, _, MaxHP, ATK, DEF, Skills, EXP)),
    assertz(party_pokemon(PlayerID, Species, Level, NewHP, MaxHP, ATK, DEF, Skills, EXP)).

show_enemy_attack_result(OpponentP, PlayerSpecies, Damage) :-
    active_pokemon(player, PlayerID),
    pokemon_hp(PlayerID, NewHP),
    party_pokemon(PlayerID, _, _, _, MaxHP, _, _, _, _),
    format('~w menyerang ~w!~n', [OpponentP, PlayerSpecies]),
    format('Damage diterima: ~w | HP tersisa: ~w/~w~n~n', [Damage, NewHP, MaxHP]).

% BATTLE END CHECK
check_battle_status :-
    (check_active_pokemon_fainted ; check_opponent_fainted).

check_battle_status :-
    active_pokemon(opponent, OpponentPokemon),
    pokemon_hp(OpponentPokemon, OpponentHP),
    (   OpponentHP =< 0 ->
        format('Kamu mengalahkan ~w!~n', [OpponentPokemon]),
        format('========= Pertarungan Selesai! =========~n', []),
        retractall(in_battle(_)),
        retractall(active_pokemon(opponent, _)),
        retractall(pokemon_hp(OpponentPokemon, _)),
        retractall(defending(_)),
        retractall(current_opponent(_)),
        fail
    ;   check_active_pokemon_fainted
    ).

check_active_pokemon_fainted :-
    active_pokemon(player, PlayerID),
    pokemon_hp(PlayerID, PlayerHP),
    (PlayerHP =< 0 ->
        party_pokemon(PlayerID, Species, _, _, _, _, _, _, _),
        format('~w pingsan!~n', [Species]),
        
        % Remove fainted Pokemon
        retract(party_pokemon(PlayerID, _, _, _, _, _, _, _, _)),
        retract(player_pokemon(PlayerID)),
        format('~w telah dihapus dari party.~n', [Species]),
        
        % Check remaining Pokemon
        findall([ID, Spec, Lvl, HP, MaxHP], 
            (party_pokemon(ID, Spec, Lvl, HP, MaxHP, _, _, _, _), HP > 0), 
            PartyPokemon),
        
        (PartyPokemon = [] ->
            % No party Pokemon, check inventory
            findall([ID, Spec, Lvl, HP, MaxHP], 
                (inventory_pokemon(ID, Spec, Lvl, HP, MaxHP, _, _, _, _), HP > 0), 
                InventoryPokemon),
            
            (InventoryPokemon = [] ->
                % Game Over condition
                write('Tidak ada Pokemon yang tersisa di party maupun inventory!'), nl,
                write('Game Over.'), nl,
                write('========= Pertarungan Selesai! ========='), nl,
                end_battle,
                retractall(in_battle(_)),  % Make sure to clear battle state
                !,  % Cut to prevent backtracking
                fail
            ;   
                % Show inventory Pokemon
                write('Party kosong! Pilih Pokemon dari inventory:'), nl,
                forall(
                    member([ID, Spec, Lvl, HP, MaxHP], InventoryPokemon),
                    format('ID:~w ~w (Lv ~w) [HP: ~w/~w]~n', [ID, Spec, Lvl, HP, MaxHP])
                ),
                repeat,
                write('Masukkan ID Pokemon dari inventory: '),
                read(NewID),
                (member([NewID, _, _, _, _], InventoryPokemon) ->
                    move_pokemon_to_party(NewID),
                    !  % Cut after successful move
                ;   
                    write('ID Pokemon tidak valid! Pilih kembali.'), nl,
                    fail
                )
            )
        ;   
            % Show party Pokemon
            write('Pilih Pokemon untuk melanjutkan pertarungan:'), nl,
            forall(
                member([ID, Spec, Lvl, HP, MaxHP], PartyPokemon),
                format('ID:~w ~w (Lv ~w) [HP: ~w/~w]~n', [ID, Spec, Lvl, HP, MaxHP])
            ),
            repeat,
            write('Masukkan ID Pokemon: '),
            read(NewID),
            (member([NewID, NewSpecies, _, NewHP, _], PartyPokemon) ->
                switch_active_pokemon(NewID, NewSpecies, NewHP),
                !  % Cut after successful switch
            ;   
                write('ID Pokemon tidak valid! Pilih kembali.'), nl,
                fail
            )
        )
    ;   true
    ).
check_if_battle_over :-
    active_pokemon(player, PlayerID),
    pokemon_hp(PlayerID, PlayerHP),
    (   PlayerHP =< 0 ->
        check_active_pokemon_fainted
    ;   active_pokemon(opponent, OpponentPokemon),
        pokemon_hp(OpponentPokemon, OpponentHP),
        (   OpponentHP =< 0 ->
            format('Kamu mengalahkan ~w!~n', [OpponentPokemon]),
            (   OpponentPokemon = mewtwo
            ->  % Boss defeated - END GAME
                show_victory_screen,
                end_game
            ;   % Regular Pokemon
                sync_hp_to_party,
                give_exp_to_party(OpponentPokemon),
                nl,
                offer_capture(OpponentPokemon),
                write('========= Pertarungan Selesai! ========='), nl,
				retractall(active_pokemon(_, _)),
                retractall(pokemon_hp(_, _)),
                end_battle,
                !,
                true
            )
        ;   false
        )
    ).

show_final_stats :-
    findall(ID, party_pokemon(ID, _, _, _, _, _, _, _, _), PartyIDs),
    length(PartyIDs, PartyCount),
    format('Total Pokemon di party: ~w~n', [PartyCount]).

end_game :-
    write('Permainan selesai!'), nl.

switch_active_pokemon(NewID, NewSpecies, NewHP) :-
    retractall(active_pokemon(player, _)),
    retractall(pokemon_hp(NewID, _)),
    assertz(active_pokemon(player, NewID)),
    assertz(pokemon_hp(NewID, NewHP)),
    format('~w dikirim ke arena!~n', [NewSpecies]),
    battle_loop.

% Helper predicate for moving Pokemon from inventory to party
move_pokemon_to_party(NewID) :-
    inventory_pokemon(NewID, NewSpecies, Level, HP, MaxHP, ATK, DEF, Skills, EXP),
    retract(inventory_pokemon(NewID, NewSpecies, Level, HP, MaxHP, ATK, DEF, Skills, EXP)),
    assertz(party_pokemon(NewID, NewSpecies, Level, HP, MaxHP, ATK, DEF, Skills, EXP)),
    assertz(player_pokemon(NewID)),
    retractall(active_pokemon(player, _)),
    retractall(pokemon_hp(NewID, _)),
    assertz(active_pokemon(player, NewID)),
    assertz(pokemon_hp(NewID, HP)),
    format('~w dipindahkan ke party dan dikirim ke arena!~n', [NewSpecies]),
    battle_loop.

offer_capture(Pokemon) :-
    write('Apakah kamu ingin menangkap '), 
    write(Pokemon), 
    write('? (y/n): '),
    read(Choice),
    (   Choice = y ->
        capture_with_full_hp(Pokemon)
    ;   format('~w dibiarkan pergi.~n', [Pokemon])
    ).

capture(Pokemon) :-
    (   inventory(pokeball, Count), Count > 0 ->
        NewCount is Count - 1,
        retract(inventory(pokeball, Count)),
        assertz(inventory(pokeball, NewCount)),
        format('Menggunakan Pokeball! Tersisa: ~w~n', [NewCount]),
		format('Berhasil menangkap ~w!~n', [Pokemon]),
        add_captured_pokemon(Pokemon)
    ;   write('Tidak ada Pokeball! Tidak bisa menangkap Pokemon!'), nl
    ).

capture_with_full_hp(Pokemon) :-
    (   inventory(pokeball, Count), Count > 0 ->
        NewCount is Count - 1,
        retract(inventory(pokeball, Count)),
        assertz(inventory(pokeball, NewCount)),
        format('Menggunakan Pokeball! Tersisa: ~w~n', [NewCount]),
        format('Berhasil menangkap ~w!~n', [Pokemon]),
        add_captured_pokemon(Pokemon)  % Gunakan fungsi yang sudah ada

    ;   write('Tidak ada Pokeball! Tidak bisa menangkap Pokemon!'), nl
    ).

add_captured_pokemon(Pokemon) :-
    get_next_pokemon_id(NextID),
    opponent_level(Level),
    pokemon_data(Pokemon, _, _, [BaseHP, BaseATK, BaseDEF], AllSkills, _),
    MaxHP is BaseHP + (Level * 2),
    ATK is BaseATK + Level,
    DEF is BaseDEF + Level,
    get_skills_for_level(AllSkills, Level, Skills),
    
    % Check party space first
    findall(PartyID, party_pokemon(PartyID, _, _, _, _, _, _, _, _), PartyIDs),
    length(PartyIDs, PartySize),
    
    (   PartySize < 4 ->
        assertz(party_pokemon(NextID, Pokemon, Level, MaxHP, MaxHP, ATK, DEF, Skills, 0)),
        assertz(player_pokemon(NextID)),
        format('~w bergabung dengan party-mu dengan ID: ~w!~n', [Pokemon, NextID])
    ;   % Try inventory
        calculate_inventory_usage(ItemCount, PokemonCount),
        TotalUsed is ItemCount + PokemonCount,
        (   TotalUsed < 40 ->
            assertz(inventory_pokemon(NextID, Pokemon, Level, MaxHP, MaxHP, ATK, DEF, Skills, 0)),
            format('~w dikirim ke inventory dengan ID: ~w!~n', [Pokemon, NextID])
        ;   format('Inventory penuh! ~w dibiarkan pergi.~n', [Pokemon])
        )
    ).

calculate_capture_success(Rarity, Level, SuccessRate) :-
    base_catch_rate(Rarity, BaseRate),
    random(0, 36, RandomBonus),  % random(0, 36) gives 0-35
    SuccessRate is BaseRate + RandomBonus.

give_exp_to_party(OpponentPokemon) :-
    pokemon_data(OpponentPokemon, OpponentRarity, _, _, _, _),
    opponent_level(OpponentLevel),
    
    % Calculate EXP gained
    base_exp_given(OpponentRarity, BaseEXP),
    EXPGained is BaseEXP + (OpponentLevel * 2),
    
    format('~nSemua Pokemon di party mendapat ~w EXP!~n', [EXPGained]),
    
    forall(
        party_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, CurrentEXP),
        give_exp_to_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, CurrentEXP, EXPGained)
    ).

give_exp_to_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, CurrentEXP, EXPGained) :-
    NewEXP is CurrentEXP + EXPGained,
    
    % Get Pokemon rarity for EXP calculation
    pokemon_data(Species, Rarity, _, [BaseHP, BaseATK, BaseDEF], AllSkills, _),
    base_exp_level(Rarity, BaseExpLevel),
    
    % Calculate EXP needed for NEXT level
    NextLevel is Level + 1,
    EXPNeeded is BaseExpLevel * NextLevel,
    
    format('~w (ID:~w): ~w EXP -> ~w EXP (Need ~w for Lv~w)~n', [Species, ID, CurrentEXP, NewEXP, EXPNeeded, NextLevel]),
    
    % Check if level up
    (   NewEXP >= EXPNeeded ->
        % Level up!
        RemainingEXP is NewEXP - EXPNeeded,
        
        % Calculate new stats
        NewMaxHP is BaseHP + (NextLevel * 2),
        NewATK is BaseATK + NextLevel,
        NewDEF is BaseDEF + NextLevel,
        
        % Heal Pokemon on level up (optional)
        HPIncrease is NewMaxHP - MaxHP,
        NewCurrentHP is HP + HPIncrease,
        
        % Check if Pokemon learns new skills at level 10
        length(Skills, OldSkillCount), 
        get_skills_for_level(AllSkills, NextLevel, NewSkills),
        length(NewSkills, NewSkillCount), 
        
        % Update Pokemon data
        retract(party_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, CurrentEXP)),
        assertz(party_pokemon(ID, Species, NextLevel, NewCurrentHP, NewMaxHP, NewATK, NewDEF, NewSkills, RemainingEXP)),
        
        format('~w (ID:~w) NAIK LEVEL! Lv~w -> Lv~w~n', [Species, ID, Level, NextLevel]),
        format('Stats baru: HP ~w/~w | ATK ~w | DEF ~w~n', [NewCurrentHP, NewMaxHP, NewATK, NewDEF]),
        nl,
        
        % Check if learned new skill at level 10
        (   NextLevel =:= 10, NewSkillCount > OldSkillCount ->
            length(AllSkills, TotalSkills), 
            (   TotalSkills >= 2 ->
                nth1(2, AllSkills, SecondSkill),
                format('~w (ID:~w) mempelajari skill baru: ~w!~n', [Species, ID, SecondSkill])
            ;   true
            )
        ;   true
        ),
        
        % Check for another level up 
        (   RemainingEXP >= (BaseExpLevel * (NextLevel + 1)) ->
            give_exp_to_pokemon(ID, Species, NextLevel, NewCurrentHP, NewMaxHP, NewATK, NewDEF, NewSkills, RemainingEXP, 0)
        ;   true
        )
    ;   % No level up, just update EXP
        retract(party_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, CurrentEXP)),
        assertz(party_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, NewEXP))
    ).
    
show_battle_result(win, Pokemon) :-
    format('~n================================================~n',[]),
    format('   ~w KALAH! ANDA MENANG!   ~n', [Pokemon]),
    format('================================================~n~n',[]).

show_battle_result(lose, Pokemon) :-
    format('~n================================================~n',[]),
    format('   ~w PINGSAN! ANDA KALAH!   ~n', [Pokemon]),
    format('================================================~n~n',[]).

boss_fight :-
    write('Mewtwo, Pokemon Legendaris muncul!'), nl,
    write('Ini adalah pertarungan terakhir!'), nl,
    nl,
    start_battle(mewtwo, 20).  % Akhiri permainan setelah pertarungan selesai

boss_turn :-
    (   can_use_skill(mewtwo)
    ->  use_boss_skill
    ;   enemy_attack
    ).

can_use_skill(Pokemon) :-
    pokemon_data(Pokemon, _, _, _, Skills, _),
    member(Skill, Skills),
    \+ skill_cooldown(Skill, _).  % Skill tidak dalam cooldown

use_boss_skill :-
    active_pokemon(opponent, mewtwo),
    pokemon_data(mewtwo, _, _, _, AllSkills, _),
    findall(S, (member(S, AllSkills), \+ skill_cooldown(S, _)), Skills),
    random_member(Skill, Skills),
    skill_data(Skill, _, Power, Effect),
    (   Effect = area_damage(Cooldown)
    ->  assertz(skill_cooldown(Skill, Cooldown)),
        apply_area_damage(Power)
    ;   active_pokemon(player, PlayerID),
        boss_damage(PlayerID, Power, Damage),
        update_player_hp(PlayerID, Damage),
        format('Mewtwo menggunakan ~w!~n', [Skill]),
        format('Damage: ~w~n', [Damage]),
        apply_chance_effect(Effect, PlayerID, mewtwo, Skill)
    ).

apply_area_damage(Power) :-
    findall(PlayerID, active_pokemon(player, PlayerID), PlayerIDs),
    forall(member(PlayerID, PlayerIDs),
           (   boss_damage(PlayerID, Power, Damage),
               update_player_hp(PlayerID, Damage),
               party_pokemon(PlayerID, Species, _, _, _, _, _, _, _),
               format('Mewtwo menyerang ~w dengan Mind Shock! Damage: ~w~n', [Species, Damage])
           )).

boss_damage(PlayerID, Power, Damage) :-
    (   retract(defending(PlayerID))
    ->  Damage is floor(Power * 0.7)
    ;   Damage = Power
    ).

show_victory_screen :-
    nl,
    write('================================================'), nl,
    write('              SELAMAT!                          '), nl,
    write('================================================'), nl,
    write('Anda telah mengalahkan Mewtwo!'), nl,
    write('================================================'), nl.

show_defeat_screen :-
    nl,
    write('================================================'), nl,
    write('              GAME OVER                         '), nl,
    write('================================================'), nl,
    write('Semua Pokemon pingsan...'), nl,
    write('================================================'), nl.

sync_hp_to_party :-
    forall(
        (active_pokemon(player, PlayerID), pokemon_hp(PlayerID, CurrentHP)),
        update_party_hp(PlayerID, CurrentHP)
    ).

update_party_hp(PlayerID, CurrentHP) :-
    (   party_pokemon(PlayerID, Species, Level, _, MaxHP, ATK, DEF, Skills, EXP)
    ->  retract(party_pokemon(PlayerID, Species, Level, _, MaxHP, ATK, DEF, Skills, EXP)),
        assertz(party_pokemon(PlayerID, Species, Level, CurrentHP, MaxHP, ATK, DEF, Skills, EXP))
    ;   true  % Pokemon not in party (maybe in inventory)
    ).

end_battle :-
	sync_hp_to_party,
    retractall(in_battle(_)),
    retractall(active_pokemon(_, _)),
    retractall(pokemon_hp(_, _)),
    retractall(pokemon_max_hp(_, _)),
    retractall(opponent_level(_)),
    retractall(defending(_)),
    retractall(dot_effect(_, _, _, _)),
    retractall(atk_down(_, _)),
    retractall(paralyzed(_)),
    retractall(sleeping(_, _)),
    retractall(skill_cooldown(_, _)),
	retractall(current_player_party(_)),
    retractall(current_active_pokemon(_)),
    retractall(current_opponent(_)),
    !.