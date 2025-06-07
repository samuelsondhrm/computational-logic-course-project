:- include('shared.pl').
:- include('battle_mechanics.pl').

boss_fight :-
    start_battle(mewtwo, 20),
    end_game.  % Akhiri permainan setelah pertarungan selesai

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
    pokemon_data(mewtwo, _, _, _, Skills, _),
    random_member(Skill, Skills),
    skill_data(Skill, _, Power, Effect),
    (   Effect = area_damage(Cooldown)
    ->  assertz(skill_cooldown(Skill, Cooldown)),
        apply_area_damage(Power)
    ;   active_pokemon(player, PlayerID),
        update_player_hp(PlayerID, Power),
        format('Mewtwo menggunakan ~w!~n', [Skill]),
        format('Damage: ~w~n', [Power]),
        apply_chance_effect(Effect, PlayerID, mewtwo, Skill)
    ).

apply_area_damage(Power) :-
    findall(PlayerID, active_pokemon(player, PlayerID), PlayerIDs),
    forall(member(PlayerID, PlayerIDs),
           (   update_player_hp(PlayerID, Power),
               party_pokemon(PlayerID, Species, _, _, _, _, _, _, _),
               format('Mewtwo menyerang ~w dengan Mind Shock! Damage: ~w~n', [Species, Power])
           )).

decrement_cooldowns :-
    forall(skill_cooldown(Skill, TurnsLeft),
           (   NewTurns is TurnsLeft - 1,
               (   NewTurns =< 0
               ->  retract(skill_cooldown(Skill, TurnsLeft))
               ;   retract(skill_cooldown(Skill, TurnsLeft)),
                   assertz(skill_cooldown(Skill, NewTurns))
               )
           )).

apply_effect(Effect, Target, Source, Skill) :-
    (   Target = mewtwo
    ->  format('Mewtwo immune terhadap efek status!~n')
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

end_battle :-
    active_pokemon(opponent, OpponentPokemon),
    pokemon_hp(OpponentPokemon, OpponentHP),
    active_pokemon(player, PlayerID),
    pokemon_hp(PlayerID, PlayerHP),
    (   OpponentHP =< 0
    ->  assertz(game_result(win)),
        format('Kamu menang melawan Mewtwo!~n')
    ;   PlayerHP =< 0
    ->  assertz(game_result(lose)),
        format('Kamu kalah melawan Mewtwo.~n')
    ),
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
    retractall(skill_cooldown(_, _)).