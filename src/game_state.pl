% Dynamic Facts untuk Game State

:- dynamic (game_state/2)
:- dynamic (battle_state/3)
:- dynamic (pokemon_party/2)
:- dynamic (inventory/2).
:- dynamic (active_effect/3).

% Format: game_state(State, TurnsLeft) --> State yang mungkin: explore, battle
game_state(explore, 20).

% Format: battle_state(player_pokemon, enemy_pokemon, status)
battle_state(none, none, none). % Di awal gak battle

% Format: pokemon_party(JumlahPokemon, [Poke1, Poke2],...)
pokemon_party(0, []).

% Format: inventory(Item, Amount)
inventory(pokeball, 20).

% Formati active_effect(Pokemon, Effect, TurnsLeft)
active_effect(none, none, 0).

