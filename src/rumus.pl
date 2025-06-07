:- dynamic(effectiveness/3).
:- dynamic(base_exp_level/2).
:- dynamic(base_exp_given/2).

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