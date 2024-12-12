% :- include('game.pl').
% :- include('loop.pl').
% :- include('action.pl').
% :- include('utils.pl').

% Facts and dynamic predicates
:- dynamic(posisi/2). % (Warna, Posisi)
:- dynamic(pemain/4). % (Nama, Poin, Kartu, Jebakan)
:- dynamic(investasi/3). % (Pemain, Warna, Urutan)
:- dynamic(jebakan/2). % (Lokasi, Jenis)
:- dynamic(sudah_mulai/1). % Flag to check if the game has started
:- dynamic(unta_beres/1). % List of camels that have finished
:- dynamic(putaran_unta/2). % Number of laps completed by each camel
:- dynamic(dadu_sudah_keluar/1). % List of camels that have moved in the current round
:- dynamic(urutan_player_sekarang/1). % List of players in order of turns

% Edge movement mapping - clockwise from 'S'
pos_next('S', 'O'). 
pos_next('O', 'N'). 
pos_next('N', 'M'). 
pos_next('M', 'L').
pos_next('L', 'K'). 
pos_next('K', 'J'). 
pos_next('J', 'I').
pos_next('I', 'H'). 
pos_next('H', 'G'). 
pos_next('G', 'F').
pos_next('F', 'E'). 
pos_next('E', 'D').
pos_next('D', 'C').
pos_next('C', 'B').
pos_next('B', 'A').
pos_next('A', 'S').

% Position to coordinate mapping (clockwise)
konversi_koordinat('S', (1,1)). 
konversi_koordinat('O', (2,1)). 
konversi_koordinat('N', (3,1)).
konversi_koordinat('M', (4,1)). 
konversi_koordinat('L', (5,1)). 
konversi_koordinat('K', (5,2)).
konversi_koordinat('J', (5,3)). 
konversi_koordinat('I', (5,4)). 
konversi_koordinat('H', (5,5)).
konversi_koordinat('G', (4,5)). 
konversi_koordinat('F', (3,5)). 
konversi_koordinat('E', (2,5)).
konversi_koordinat('D', (1,5)). 
konversi_koordinat('C', (1,4)). 
konversi_koordinat('B', (1,3)).
konversi_koordinat('A', (1,2)).

% Symbol representation for camels
unta_symbol(merah, 'UM').
unta_symbol(kuning, 'UK').
unta_symbol(hijau, 'UH').
unta_symbol(biru, 'UB').
unta_symbol(putih, 'UP').

% Valid positions on the board
is_valid_position(X, Y) :-
    (Y = 1; Y = 5; X = 1; X = 5).

% Helper predicates
sumList([], 0).
sumList([H|T], Sum) :-
    sumList(T, Rest),
    Sum is H + Rest.

% Custom subset predicate
subset_custom([], _).
subset_custom([H|T], Set) :-
    member(H, Set),
    subset_custom(T, Set).

% Helper predicate to rotate list
rotate_list([], []).
rotate_list([H|T], Rotated) :- 
    append(T, [H], Rotated).