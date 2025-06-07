% Deklarasi fakta dinamis untuk nama pemain
:- dynamic(player_name/1).

% Deklarasi fakta dinamis untuk inventory Pokémon
:- dynamic(inventory_pokemon/9).

% Rule untuk menambahkan Pokémon ke inventory
add_to_inventory(Pokemon, Level, HP, MaxHP, ATK, DEF, Skills, EXP) :-
    assertz(inventory_pokemon(Pokemon, Level, HP, MaxHP, ATK, DEF, Skills, EXP)).

% Rule untuk menampilkan semua pokemon dalam inventory
show_inventory_pokemon :-
    (inventory_pokemon(_, _, _, _, _, _, _, _, _) ->
    findall(ID, inventory_pokemon(ID, _, _, _, _, _, _, _, _), InvPkmnRes),
    length(InvPkmnRes, InvPkmnCount),
    format('~w/40 slot diisi pokemon~n', [InvPkmnCount]),
    (   inventory_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP),
        format(' - [ID: ~w] ~w (Lv ~d) [HP: ~d/~d | ATK: ~d | DEF: ~d | EXP: ~d | Skills: ~w]~n',
               [ID, Species, Level, HP, MaxHP, ATK, DEF, EXP, Skills]),
        fail
    ;   true
    ) ;
    write('Tidak ada Pokemon dalam inventory Anda.'), nl).

% Rule untuk menampilkan semua item dalam inventory
show_items :-
    (inventory(_, _) ->
        findall(Qty, inventory(_, Qty), InvRes),
        sum_list(InvRes, ItemCount),
        format('~w/40 slot diisi oleh item~n', [ItemCount]),
        forall(inventory(Item, Qty), format('- ~w: ~w~n', [Item, Qty])) ;
        write('Tidak ada item dalam inventory Anda'), nl).

% Rule untuk menampilkan inventory dalam bentuk list
show_inventory :- 
    X is 40,
    findall(Qty, inventory(_, Qty), InvRes),
    sum_list(InvRes, ItemCount),
    findall(ID, inventory_pokemon(ID, _, _, _, _, _, _, _, _), InvPkmnRes),
    length(InvPkmnRes, InvPkmnCount),
    X1 is X - InvPkmnCount - ItemCount,
    format('~w/40 slot inventory bebas.~n', [X1]),
    write('=== Inventory ==='), nl,
    write('Items: '), nl,
    show_items,
    write('Pokemon: '), nl,
    show_inventory_pokemon.
	
% Rule untuk mengubah integer ke bentuk atom
% atom mirip dengan string tapi tidak sama (tidak ada string dalam GNU prolog)
int_to_atom(Int, Atom) :-
	number_codes(Int, Codes),
	atom_codes(Atom, Codes).

% Rule untuk menambahkan [Lv n] ke akhir semua string dari sebuah list dengan argumen [Name, Level]
append_lvl_to_name([], []).
append_lvl_to_name([[Species, Level]|T], [MdfSpecies|T2]) :-
	int_to_atom(Level, Lvl),
	atom_concat('[Lv ', Lvl, Temp),
	atom_concat(Temp, ']', LvlAtom),
	atom_concat(Species, LvlAtom, MdfSpecies),
	append_lvl_to_name(T, T2).

% Rule untuk menambahkan sebuah elemen secara beberapa kali kepada sebuah list dengan argumen [Elmt, N]
process_item_list([], []).
process_item_list([[Item, Qty]|T], [Item|T2]) :-
	Qty > 0,
	Qty1 is Qty - 1,
	process_item_list([[Item, Qty1]|T], T2).
process_item_list([[_, 0]|T], T2) :-
	process_item_list(T, T2).

% Rule untuk mencari panjang atom terpanjang di dalam sebuah list
max_list_atlen([], 0).
max_list_atlen([H|T], Len) :-
	max_list_atlen(T, Len1),
	atom_length(H, Cur),
	Len is max(Len1, Cur).

% Rule untuk menampilkan inventory dalam bentuk grid
show_inventory_grid :- 
    findall([Item, Qty], inventory(Item, Qty), InvInter),
    process_item_list(InvInter, InvRes),
    findall([Species, Level], inventory_pokemon(_, Species, Level, _, _, _, _, _, _), InvPkmnInter),
    append_lvl_to_name(InvPkmnInter, InvPkmnRes),
    append(InvRes, InvPkmnRes, TotalRes),
    length(TotalRes, TotalCount),
    format('~w/40 slot inventory diisi.~n', [TotalCount]),
    max_list_atlen(TotalRes, MaxLen),
	(MaxLen > 12 ->
		MaxCol is 5,
		MaxRow is 8 ;
		MaxCol is 8,
		MaxRow is 5
	),
    show_inventory_grid(0, 0, TotalRes, MaxLen, MaxRow, MaxCol).
show_inventory_grid(0, 0, TotalRes, MaxLen, MaxRow, MaxCol) :-
    write('+'),
    Len is MaxLen + 2,
    forall(between(1,MaxCol,_), (
        forall(between(1,Len,_), write('-')),
        write('+')
    )), nl,
    show_inventory_grid(0, 1, TotalRes, MaxLen, MaxRow, MaxCol).
show_inventory_grid(Y, 1, TotalRes, MaxLen, MaxRow, MaxCol) :-
	Y < MaxRow,
    write('|'),
    Len is MaxLen + 2,
    forall(between(1,MaxCol,_), (
        forall(between(1,Len,_), write(' ')),
        write('|')
    )), nl,
    show_inventory_grid(0, Y, 2, TotalRes, MaxLen, MaxRow, MaxCol).
show_inventory_grid(Y, 3, TotalRes, MaxLen, MaxRow, MaxCol) :-
    write('|'),
    Len is MaxLen + 2,
    forall(between(1,MaxCol,_), (
        forall(between(1,Len,_), write(' ')),
        write('|')
    )), nl,
    write('+'),
    forall(between(1,MaxCol,_), (
        forall(between(1,Len,_), write('-')),
        write('+')
    )), nl,
    Y1 is Y + 1,
    show_inventory_grid(Y1, 1, TotalRes, MaxLen, MaxRow, MaxCol).
show_inventory_grid(X, Y, 2, [H|T], MaxLen, MaxRow, MaxCol) :-
    X < MaxCol,
    (X =:= 0 ->
        write('| ') ;
        write(' ')
	),
    format('~w', [H]),
    atom_length(H, StrLen),
    Rem is MaxLen - StrLen,
    forall(between(1,Rem,_), write(' ')),
    write(' |'),
    X1 is X + 1,
    show_inventory_grid(X1, Y, 2, T, MaxLen, MaxRow, MaxCol).
show_inventory_grid(X, Y, 2, [], MaxLen, MaxRow, MaxCol) :-
    X < MaxCol,
    (X =:= 0 ->
        write('| ') ;
        write(' ')
	),
    forall(between(1,MaxLen,_), write(' ')),
    write(' |'),
    X1 is X + 1,
    show_inventory_grid(X1, Y, 2, [], MaxLen, MaxRow, MaxCol).
show_inventory_grid(MaxCol, Y, 2, T, MaxLen, MaxRow, MaxCol) :-
    nl,
    show_inventory_grid(Y, 3, T, MaxLen, MaxRow, MaxCol).

move_to_party(ID) :-
    % Cek jika pokemon ada
    (   inventory_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP)
    ->  % Check kapasitas party
        findall(PartyID, party_pokemon(PartyID, _, _, _, _, _, _, _, _), PartyIDs),
        length(PartyIDs, PartySize),
        (   PartySize < 4
        ->  % Pindah to party
            retract(inventory_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP)),
            assertz(party_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP)),
            assertz(player_pokemon(ID)),
            format('~w (ID:~w) moved to party!~n', [Species, ID])
        ;   % Party full
            write('Party sudah penuh! (maksimal 4 Pokemon)'), nl,
            fail
        )
    ;   % Pokemon not found 
        format('Pokemon dengan ID ~w tidak ditemukan di inventory!~n', [ID]),
        fail
    ).

move_to_inventory(ID) :-
    (   party_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP)
    ->  % Cek kapasitas inventory
        calculate_inventory_usage(ItemCount, PokemonCount),
        TotalUsed is ItemCount + PokemonCount,
        (   TotalUsed < 40
        ->  % Pindahin inventory
            retract(party_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP)),
            retract(player_pokemon(ID)),
            assertz(inventory_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP)),
            format('~w (ID:~w) moved to inventory!~n', [Species, ID])
        ;   % Inventory full
            write('Inventory sudah penuh! (maksimal 40 slot total)'), nl,
            fail
        )
    ;   % Pokemon not found 
        format('Pokemon dengan ID ~w tidak ditemukan di party!~n', [ID]),
        fail
    ).

calculate_inventory_usage(ItemCount, PokemonCount) :-
    % Count items
    findall(Qty, inventory(_, Qty), ItemQtys),
    sum_list(ItemQtys, ItemCount),
    % Count Pokemon
    findall(ID, inventory_pokemon(ID, _, _, _, _, _, _, _, _), PokemonIDs),
    length(PokemonIDs, PokemonCount).

get_pokemon_info(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP) :-
    (   party_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP)
    ;   inventory_pokemon(ID, Species, Level, HP, MaxHP, ATK, DEF, Skills, EXP)
    ).

transfer_pokemon :-
	write('===== Party ====='), nl,
	show_party,
	write('=== Inventory ==='), nl,
	show_inventory_pokemon,
	findall(Qty, inventory(_, Qty), InvRes),
    sum_list(InvRes, ItemCount),
    findall(ID, inventory_pokemon(ID, _, _, _, _, _, _, _, _), InvPkmnRes),
    length(InvPkmnRes, InvPkmnCount),
	InvTotal is ItemCount + InvPkmnCount,
	findall(ID, party_pokemon(ID, _, _, _, _, _, _, _, _), PtyPkmnRes),
    length(PtyPkmnRes, PtyPkmnCount),
	write('Pilih ID pokemon yang akan ditransfer: '),
	read(TargetID),
	(party_pokemon(TargetID, _, _, _, _, _, _, _, _) ->
		(InvTotal < 40 ->
			move_to_inventory(TargetID) ;
			write('Inventory sudah penuh!'), nl
		) ;
		(inventory_pokemon(TargetID, _, _, _, _, _, _, _, _) ->
			(PtyPkmnCount < 4 ->
				move_to_party(TargetID) ;
				write('Party sudah penuh!'), nl
			) ;
			format('Pokemon dengan ID ~w tidak ditemukan!~n', [TargetID])
		)
	).

handle_full_inventory(ID, Species, Level, MaxHP, MaxHP, ATK, DEF, Skills) :-
	write('Inventory sudah penuh!'), nl,
	write('Apakah Anda ingin membebaskan slot? [y/n]'), nl,
	read(Choice),
	(Choice = y ->
		write('===== Party ====='), nl,
		show_party,
		write('=== Inventory ==='), nl,
		show_inventory,
		handle_full_inventory_direct(ID, Species, Level, MaxHP, MaxHP, ATK, DEF, Skills) ;
		format('~w dibiarkan pergi.~n', [Species])
	).

handle_full_inventory_direct(ID, Species, Level, MaxHP, MaxHP, ATK, DEF, Skills) :-
	write('Tuliskan nama item atau ID Pokemon yang akan dibebaskan: '),
	read(Input),
	(inventory(Input, Qty) ->
		NewQty is Qty - 1,
		retract(inventory(Input, Qty)),
		format('~w dibuang.~n', [Input]),
		(NewQty > 0 ->
			assertz(inventory(Input, NewQty)) ;
			true
		) ;
		true
	),
	(inventory_pokemon(Input, Species1, Level1, HP1, MaxHP1, ATK1, DEF1, Skills1, EXP1) ->
		retract(inventory_pokemon(Input, Species1, Level1, HP1, MaxHP1, ATK1, DEF1, Skills1, EXP1)),
		format('~w dilepaskan.~n', [Species1]) ;
		true
	),
	(party_pokemon(Input, Species2, Level2, HP2, MaxHP2, ATK2, DEF2, Skills2, EXP2) ->
		retract(party_pokemon(Input, Species2, Level2, HP2, MaxHP2, ATK2, DEF2, Skills2, EXP2)),
		format('~w dilepaskan.~n', [Species2]) ;
		true
	),
	findall(Qty, inventory(_, Qty), InvRes),
	sum_list(InvRes, ItemCount),
	findall(D, inventory_pokemon(D, _, _, _, _, _, _, _, _), InvPkmnRes),
	length(InvPkmnRes, InvPkmnCount),
	InvTotal is ItemCount + InvPkmnCount,
	findall(PartyID, party_pokemon(PartyID, _, _, _, _, _, _, _, _), PartyIDs),
    length(PartyIDs, PartySize),
	(InvTotal < 40 ->
		assertz(inventory_pokemon(ID, Species, Level, MaxHP, MaxHP, ATK, DEF, Skills, 0)),
		format('~w bergabung dengan party-mu dengan ID: ~w!~n', [Species, ID]) ;
		(PartySize < 4 ->
			assertz(party_pokemon(ID, Species, Level, MaxHP, MaxHP, ATK, DEF, Skills, 0)),
			format('~w dikirim ke inventory dengan ID: ~w!~n', [Species, ID]) ;
			handle_full_inventory_direct(ID, Species, Level, MaxHP, MaxHP, ATK, DEF, Skills)
		)
	).

handle_full_inventory(Item, Qty) :-
	write('Inventory sudah penuh!'), nl,
	write('Apakah Anda ingin membebaskan slot? [y/n]'), nl,
	read(Choice),
	(Choice = y ->
		write('===== Party ====='), nl,
		show_party,
		write('=== Inventory ==='), nl,
		show_inventory,
		handle_full_inventory_direct(Item, Qty) ;
		format('~w ~w dibuang.~n', [Qty, Item])
	).

handle_full_inventory_direct(Item, Qty) :-
	write('Tuliskan nama item atau ID Pokemon yang akan dibebaskan: '),
	read(Input),
	(inventory(Input, Qty1) ->
		NewQty is Qty1 - 1,
		retract(inventory(Input, Qty1)),
		format('~w dibuang.~n', [Input]),
		(NewQty > 0 ->
			assertz(inventory(Input, NewQty)) ;
			true
		) ;
		true
	),
	(inventory_pokemon(Input, Species1, Level1, HP1, MaxHP1, ATK1, DEF1, Skills1, EXP1) ->
		retract(inventory_pokemon(Input, Species1, Level1, HP1, MaxHP1, ATK1, DEF1, Skills1, EXP1)),
		format('~w dibiarkan pergi.~n', [Species1]) ;
		true
	),
	findall(Qty2, inventory(_, Qty2), InvRes),
	sum_list(InvRes, ItemCount),
	findall(D, inventory_pokemon(D, _, _, _, _, _, _, _, _), InvPkmnRes),
	length(InvPkmnRes, InvPkmnCount),
	FreeInv is 40 - ItemCount - InvPkmnCount,
	(FreeInv >= Qty ->
		(inventory(Item, Qty3) ->
			retract(inventory(Item, Qty3)),
			FinalQty is Qty3 + Qty,
			assertz(inventory(Item, FinalQty)) ;
			assertz(inventory(Item, Qty))
		),
		format('~w ~w dimasukkan ke dalam inventory!~n', [Qty, Item]), nl ;
		format('~w ~w tidak dapat dimasukkan ke dalam inventory!~n', [Qty, Item]), nl,
		handle_full_inventory_direct(Item, Qty)
	).
	
add_caught_pokemon(Species, Level) :-
    pokemon_data(Species, _, _, [BaseHP, BaseATK, BaseDEF], AllSkills, _),
    MaxHP is BaseHP + (Level * 2),
    ATK is BaseATK + Level,
    DEF is BaseDEF + Level,
    get_next_pokemon_id(ID),
    get_skills_for_level(AllSkills, Level, Skills),
    
    % Check space
    calculate_inventory_usage(ItemCount, PokemonCount),
    TotalUsed is ItemCount + PokemonCount,
    
    (   TotalUsed < 40 ->
        assertz(inventory_pokemon(ID, Species, Level, MaxHP, MaxHP, ATK, DEF, Skills, 0)),
        write(Species), write(' assigned ID: '), write(ID), 
        write(' dan ditambahkan ke inventory!'), nl  % PERBAIKI INI
    ;   ask_to_make_space(Species, Level)
    ).

ask_to_make_space(Species, Level) :-
    write('Inventory penuh! Buang sesuatu? [y/n]: '),
    read(Choice),
    (   Choice = y ->
        show_inventory,
        write('Tulis nama item atau ID Pokemon yang mau dibuang: '),
        read(Input),
        simple_remove(Input),
        add_caught_pokemon(Species, Level)
    ;   write(Species), write(' dibiarkan pergi karena inventory penuh.'), nl  % PERBAIKI INI
    ).

remove_item(Input) :-
    % Try item first
    (   inventory(Input, Qty) ->
        retract(inventory(Input, Qty)),
        write(Input), write(' dibuang.'), nl  
    % Try Pokemon
    ;   inventory_pokemon(Input, PokemonSpecies, _, _, _, _, _, _, _) ->
        retract(inventory_pokemon(Input, PokemonSpecies, _, _, _, _, _, _, _)),
        write(PokemonSpecies), write(' (ID:'), write(Input), write(') dilepas.'), nl  % PERBAIKI INI
    ;   write('Tidak ditemukan.'), nl
    ).

set_party(IdParty, IdInventory) :-
    % Cek Pokemon di party
    (   party_pokemon(IdParty, _, _, _, _, _, _, _, _)
    ->  % Cek Pokemon di inventory  
        (   inventory_pokemon(IdInventory, _, _, _, _, _, _, _, _)
        ->  % Keduanya ada - lakukan swap
            do_swap(IdParty, IdInventory)
        ;   % Pokemon inventory tidak ada
            write('Gagal: Pokemon dengan ID '), write(IdInventory), 
            write(' tidak ditemukan di inventory!'), nl,
            fail
        )
    ;   % Pokemon party tidak ada
        write('Gagal: Pokemon dengan ID '), write(IdParty), 
        write(' tidak ditemukan di party!'), nl,
        fail
    ).

do_swap(IdParty, IdInventory) :-
    % Simpan data sementara
    party_pokemon(IdParty, PartySpecies, PartyLevel, PartyHP, PartyMaxHP, PartyATK, PartyDEF, PartySkills, PartyEXP),
    inventory_pokemon(IdInventory, InvSpecies, InvLevel, InvHP, InvMaxHP, InvATK, InvDEF, InvSkills, InvEXP),
    
    move_to_inventory(IdParty),
    
    move_to_party(IdInventory),
    
    write('Berhasil menukar Pokemon!'), nl,
    write('Party: '), write(PartySpecies), write(' -> '), write(InvSpecies), nl,
    write('Inventory: '), write(InvSpecies), write(' -> '), write(PartySpecies), nl.