:- dynamic battle_state/3.
:- dynamic game_state/1.

% Struktur Pokemon: pkmn(Species, CurrentHP)
% Effect: list efek aktif [defend, burn, dll]

% Attack command
attack :-
    battle_state(pkmn(PlayerSpecies, PlayerHP), 
        pkmn(EnemySpecies, EnemyHP), Effects),
    PlayerHP > 0,
    EnemyHP > 0,
    
    % Ambil data stat pemain
    pokemon_data(PlayerSpecies, _, _, [_, Atk, _], [Skill|_], _),
    skill_data(Skill, Type, Power, _),
    
    % Ambil data pertahanan musuh
    pokemon_data(EnemySpecies, _, DefenseType, [_, _, Def], _, _),
    
    % Hitung damage
    get_effectiveness(Type, DefenseType, Multiplier),
    Damage is ((Atk * Power) / Def) * Multiplier,
    round(Damage, RoundedDamage),
    NewEnemyHP is EnemyHP - RoundedDamage,
    
    % Update state
    retract(battle_state(_,_,_)),
    (NewEnemyHP > 0 ->
        assertz(battle_state(pkmn(PlayerSpecies, PlayerHP), 
                pkmn(EnemySpecies, NewEnemyHP), Effects)),
        format('~w menggunakan ~w!~nDamage: ~d~nHP ~w tersisa: ~d/~d~n', 
              [PlayerSpecies, Skill, RoundedDamage, EnemySpecies, NewEnemyHP, _]),
        enemy_turn
    ;
        assertz(battle_state(pkmn(PlayerSpecies, PlayerHP), 
                pkmn(EnemySpecies, 0), Effects)),
        format('~w kalah! Kamu menang!~n', [EnemySpecies]),
        retract(game_state(battle))
    ).

% Defend command
defend :-
    battle_state(Player, Enemy, Effects),
    % Tambah efek defend dengan durasi 1 turn
    NewEffects = [defend(0.7)|Effects],
    retract(battle_state(_,_,_)),
    assertz(battle_state(Player, Enemy, NewEffects)),
    Player = pkmn(Species, _),
    format('~w bertahan! Serangan berikutnya dikurangi 30%~n', [Species]),
    enemy_turn.

% Enemy turn handler
enemy_turn :-
    battle_state(pkmn(PlayerSpecies, PlayerHP), 
        pkmn(EnemySpecies, EnemyHP), Effects),
    EnemyHP > 0,
    
    % Ambil data serangan musuh
    pokemon_data(EnemySpecies, _, _, [_, EAtk, _], [ESkill|_], _),
    skill_data(ESkill, EType, EPower, _),
    
    % Ambil data pertahanan pemain
    pokemon_data(PlayerSpecies, _, PType, [_, _, PDef], _, _),
    
    % Hitung damage
    get_effectiveness(EType, PType, EMultiplier),
    BaseDamage is ((EAtk * EPower) / PDef) * EMultiplier,
    
    % Apply efek defend
    (member(defend(Reduction), Effects) -> 
        ActualDamage is BaseDamage * Reduction,
        NewEffects = delete(Effects, defend(Reduction), % Hapus efek setelah dipakai
        format('(Efek bertahan aktif!) ')
    ; 
        ActualDamage = BaseDamage,
        NewEffects = Effects
    ),
    
    round(ActualDamage, RoundedDamage),
    NewPlayerHP is PlayerHP - RoundedDamage,
    
    % Update state
    retract(battle_state(_,_,_)),
    (NewPlayerHP > 0 ->
        assertz(battle_state(pkmn(PlayerSpecies, NewPlayerHP), 
                pkmn(EnemySpecies, EnemyHP), NewEffects)),
        format('~w menggunakan ~w!~nDamage: ~d~nHP ~w tersisa: ~d/~d~n', 
              [EnemySpecies, ESkill, RoundedDamage, PlayerSpecies, NewPlayerHP, _])
    ;
        assertz(battle_state(pkmn(PlayerSpecies, 0), 
                pkmn(EnemySpecies, EnemyHP), NewEffects)),
        format('~w kalah! Kamu kalah!~n', [PlayerSpecies]),
        retract(game_state(battle))
    ).

% Helper predicate untuk menghitung efektivitas tipe
get_effectiveness(AttackType, DefenseType, Multiplier) :-
    (effectiveness(AttackType, DefenseTypes, Multiplier), 
    member(DefenseType, DefenseTypes)) -> true ; Multiplier = 1.0.



:- assertz(battle_state(
    pkmn(charmander, 35),  % Pokemon pemain
    pkmn(pidgey, 30),      % Pokemon liar
    []                     % Efek awal (kosong)
)).

:- assertz(game_state(battle)).  % Set state game ke mode pertarungan