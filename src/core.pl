% Dynamic rules yang akan digunakan
:- dynamic(effectiveness/3).
:- dynamic(base_exp_level/2).
:- dynamic(base_exp_given/2).
:- dynamic(base_catch_rate/2).
:- dynamic(pokemon_data/6).
:- dynamic(skill_data/4).
:- dynamic(rarity_pool/2).
:- dynamic(next_pokemon_id/1).
:- dynamic(player_name/1).
:- dynamic(inventory_pokemon/9).
:- dynamic(party_pokemon/9).
:- dynamic(inventory/2).
:- dynamic(player_pokemon/1).
:- dynamic(game_state/2).
:- dynamic(battle_state/3).
:- dynamic(cell/3).
:- dynamic(hidden_pokemon/4).
:- dynamic(player_position/2).
:- dynamic(movement_left/1).
:- dynamic(in_battle/1).
:- dynamic(active_pokemon/2).
:- dynamic(pokemon_hp/2).
:- dynamic(pokemon_max_hp/2).
:- dynamic(defending/1).
:- dynamic(opponent_level/1).
:- dynamic(interaction_completed/2).
:- dynamic(pokemon_party/2).
:- dynamic(active_effect/3).
:- dynamic(current_player_party/1).
:- dynamic(current_active_pokemon/1).
:- dynamic(current_opponent/1).
:- dynamic(sleeping/2).
:- dynamic(skill_cooldown/2).
:- dynamic(game_result/1).
:- dynamic(dot_effect/4).      % dot_effect(PokemonID, DamagePerTurn, TurnsLeft, EffectSource)
:- dynamic(atk_down/2).        % atk_down(PokemonID, Amount)
:- dynamic(paralyzed/1).       % paralyzed(PokemonID)
:- dynamic(sleeping/2).        % sleeping(PokemonID, TurnsLeft)


% Format: pokemon_data(Species, Rarity, Type, [BaseStats], [Skill1, Skill2], Evolusi)
pokemon_data(charmander, common, fire, [35, 15, 10], [scratch, ember], evolusi(charmeleon, 15)).
pokemon_data(squirtle, common, water, [40, 12, 15], [tackle, water_gun], evolusi(wartortle, 15)).
pokemon_data(pidgey, common, flying, [30, 14, 10], [tackle, gust], none).
pokemon_data(charmeleon, common, fire, [65, 30, 25], [ember, fire_spin], none).
pokemon_data(wartortle, common, water, [70, 27, 30], [water_gun, bubble], none).
pokemon_data(pikachu, rare, electric, [30, 16, 10], [thunder_shock, quick_attack], none).
pokemon_data(geodude, rare, rock, [30, 20, 25], [tackle, rock_throw], none).
pokemon_data(snorlax, epic, normal, [70, 30, 20], [tackle, rest], none).
pokemon_data(articuno, legendary, ice, [60, 28, 35], [gust, ice_shard], none).
pokemon_data(mewtwo, legendary, pyschic, [250, 300, 250], [pyschic_blast, mind_shock], none). % asumsi bos memakai battle_mechanics.pl

% Format: skill_data(SkillName, Type, Power, BonusEffect)
skill_data(tackle, normal, 35, none).
skill_data(scratch, normal, 35, none).
skill_data(ember, fire, 40, chance_effect(0.3, dot(3, 2))).       % 30% chance to apply DoT
skill_data(water_gun, water, 40, none).
skill_data(gust, flying, 30, none).
skill_data(fire_spin, fire, 35, chance_effect(0.5, dot(5, 2))).   % 50% chance to apply DoT
skill_data(bubble, water, 30, chance_effect(0.4, atk_down(3))).    % 40% chance to lower ATK
skill_data(thunder_shock, electric, 40, chance_effect(0.2, paralyze)). % 20% chance to paralyze
skill_data(quick_attack, normal, 30, none).
skill_data(rock_throw, rock, 50, none).
skill_data(rest, normal, 0, [heal(0.4), sleep(1)]).               % Always applies effect
skill_data(ice_shard, ice, 40, none).
skill_data(psychic_blast, psychic, 25, chance_effect(0.2, confuse(1))).
skill_data(mind_shock, psychic, 20, area_damage(2)).

% Pool rarity dengan starter
rarity_pool(common, [charmander, squirtle, pidgey, charmeleon, wartortle]).
rarity_pool(rare, [pikachu, geodude]).
rarity_pool(epic, [snorlax]).
rarity_pool(legendary, [articuno]).

% Format: effectiveness(TipeSerangan, [TipeDefend], Multiply).
effectiveness(fire, [ice], 1.5).
effectiveness(fire, [water, rock, fire], 0.5).
effectiveness(water, [fire, rock], 1.5).
effectiveness(water, [electric, water], 0.5).
effectiveness(electric, [water, flying], 1.5).
effectiveness(electric, [electric, rock], 0.5).
effectiveness(flying, [electric, rock, ice], 0.5).
effectiveness(rock, [fire, flying, ice], 1.5).
effectiveness(rock, [water, rock], 0.5).
effectiveness(ice, [flying], 1.5).
effectiveness(ice, [fire, rock, water, ice], 0.5).
effectiveness(normal, [rock], 0.5).

% Format: base_exp_level(Rarity, BaseExp)
base_exp_level(common, 20).
base_exp_level(rare, 30).
base_exp_level(epic, 40).
base_exp_level(legendary, 50).

% Format: base_exp_given(Rarity, BaseExp)
base_exp_given(common, 10).
base_exp_given(rare, 20).
base_exp_given(epic, 30).
base_exp_given(legendary, 40).

% Rumus Catch Rate: CatchRate = BaseRate + random(0, 35)
base_catch_rate(common, 40).
base_catch_rate(rare, 30).
base_catch_rate(epic, 25).
base_catch_rate(legendary, 20).

% Fungsi utility
get_skills_for_level(AllSkills, Level, Skills) :-
    (   Level >= 10 ->
        Skills = AllSkills
    ;   AllSkills = [FirstSkill|_] ->
        Skills = [FirstSkill]
    ;   Skills = []
    ).

init_pokemon_id_counter :-
    retractall(next_pokemon_id(_)),
    assertz(next_pokemon_id(1)).

get_next_pokemon_id(ID) :-
    next_pokemon_id(ID),
    NextID is ID + 1,
    retract(next_pokemon_id(ID)),
    assertz(next_pokemon_id(NextID)).