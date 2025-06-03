% Deklarasi fakta dinamis untuk nama pemain
:- dynamic(player_name/1).

% Deklarasi fakta dinamis untuk inventory Pokémon
:- dynamic(inventory_pokemon/8).

% Rule untuk menambahkan Pokémon ke inventory
add_to_inventory(Pokemon, Level, HP, MaxHP, ATK, DEF, Skills, EXP) :-
    assertz(inventory_pokemon(Pokemon, Level, HP, MaxHP, ATK, DEF, Skills, EXP)).

% Rule untuk menampilkan isi inventory
show_inventory_pokemon :-
    (inventory_pokemon(_, _, _, _, _, _, _, _) ->
    findall(Dump, inventory_pokemon(Dump, _, _, _, _, _, _, _), InvPkmnRes),
    length(InvPkmnRes, SumInvPkmn),
    format('~w/40 slot diisi pokemon~n', [SumInvPkmn]),
    (   inventory_pokemon(Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP),
        format(' - ~w (Lv ~d) [HP: ~d/~d | ATK: ~d | DEF: ~d | EXP: ~d | Skills: ~w]~n',
               [Species, Level, HP, MaxHP, ATK, DEF, EXP, Skills]),
        fail
    ;   true
    ) ;
    write('Tidak ada Pokemon dalam inventory Anda.'), nl).
	
show_items :-
	(inventory(_, _) ->
	findall(Qty, inventory(_, Qty), InvRes),
	sum_list(InvRes, SumItem),
	format('~w/40 slot diisi oleh item~n', [SumItem]),
    forall(inventory(Item, Qty), format('- ~w: ~w~n', [Item, Qty])) ;
	write('Tidak ada item dalam inventory Anda'), nl).
	
show_inventory :- 
	X is 40,
	findall(Qty, inventory(_, Qty), InvRes),
	sum_list(InvRes, SumItem),
	X1 is X - SumItem,
	findall(Dump, inventory_pokemon(Dump, _, _, _, _, _, _), InvPkmnRes),
	length(InvPkmnRes, SumInvPkmn),
	X2 is X1 - SumInvPkmn,
	format('~w/40 slot inventory bebas.~n', [X2]),
	write('=== Inventory ==='), nl,
	write('Items: '), nl,
	show_items,
	write('Pokemon: '), nl,
	show_inventory_pokemon.
	