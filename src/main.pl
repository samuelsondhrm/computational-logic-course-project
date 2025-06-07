:- include('game.pl').
:- include('core.pl').
:- include('help.pl').

% Membuat alias untuk command-command penting
start :- start_game.
party :- show_party.
inventory :- show_inventory.