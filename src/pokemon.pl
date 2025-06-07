:- dynamic(pokemon_data/6).
:- dynamic(skill_data/4).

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