% fakta.pl

/************************************************************
 * Fakta dan Predikat Dinamis
 ************************************************************/

 :- dynamic(started/1).            % started(true/false) - Status game
:- dynamic(player/4).             % player(Nama, Poin, ListKartu, TrapCount)
:- dynamic(posisi/2).             % posisi(WarnaUnta, Petak)
:- dynamic(unta_beres/1).         % unta_beres(Warna) -> menandakan unta ini sudah finish
:- dynamic(putaran_unta/2).       % putaran_unta(Warna, LapCount)
:- dynamic(jebakan/3).            % jebakan(Petak, Jenis, Pemilik)
:- dynamic(investasi/3).          % investasi(NamaPlayer, WarnaUnta, UrutanKe)
:- dynamic(dadu_sudah_keluar/1).  % dadu_sudah_keluar(WarnaUnta)
:- dynamic(urutan_player_sekarang/1).  % urutan_player_sekarang([player1,player2,...])

% Untuk menandai game sedang jalan / tidak.
started(false).

/************************************************************
 * Urutan Petak - Searah Jarum Jam (Unta Warna Maju)
 *   S -> A -> B -> C -> D -> E -> F -> G
 *       -> H -> I -> J -> K -> L -> M -> N -> O -> S
 ************************************************************/
next_pos('S','A').
next_pos('A','B').
next_pos('B','C').
next_pos('C','D').
next_pos('D','E').
next_pos('E','F').
next_pos('F','G').
next_pos('G','H').
next_pos('H','I').
next_pos('I','J').
next_pos('J','K').
next_pos('K','L').
next_pos('L','M').
next_pos('M','N').
next_pos('N','O').
next_pos('O','S').

/************************************************************
 * Urutan Petak - Berlawanan Arah Jarum Jam (Unta Putih & Hitam Mundur)
 ************************************************************/
prev_pos('A','S').
prev_pos('B','A').
prev_pos('C','B').
prev_pos('D','C').
prev_pos('E','D').
prev_pos('F','E').
prev_pos('G','F').
prev_pos('H','G').
prev_pos('I','H').
prev_pos('J','I').
prev_pos('K','J').
prev_pos('L','K').
prev_pos('M','L').
prev_pos('N','M').
prev_pos('O','N').
prev_pos('S','O').

/************************************************************
 * Pemetaan Petak ke Koordinat 5x5
 ************************************************************/
konversi_koordinat('S', (1,1)).
konversi_koordinat('A', (2,1)).
konversi_koordinat('B', (3,1)).
konversi_koordinat('C', (4,1)).
konversi_koordinat('D', (5,1)).
konversi_koordinat('E', (5,2)).
konversi_koordinat('F', (5,3)).
konversi_koordinat('G', (5,4)).
konversi_koordinat('H', (5,5)).
konversi_koordinat('I', (4,5)).
konversi_koordinat('J', (3,5)).
konversi_koordinat('K', (2,5)).
konversi_koordinat('L', (1,5)).
konversi_koordinat('M', (1,4)).
konversi_koordinat('N', (1,3)).
konversi_koordinat('O', (1,2)).

huruf('a','A').
huruf('b','B').
huruf('c','C').
huruf('d','D').
huruf('e','E').
huruf('f','F').
huruf('g','G').
huruf('h','H').
huruf('i','I').
huruf('j','J').
huruf('k','K').
huruf('l','L').
huruf('m','M').
huruf('n','N').
huruf('o','O').
huruf('s','S').

/************************************************************
 * Simbol Unta
 ************************************************************/
unta_symbol(merah, 'UM').
unta_symbol(kuning,'UY').
unta_symbol(hijau, 'UH').
unta_symbol(biru,  'UB').
unta_symbol(hitam, 'UK').
unta_symbol(putih, 'UP').

/************************************************************
 * Simbol Trap
 ************************************************************/
trap_symbol(maju,   '(Trap>)').
trap_symbol(mundur, '(<Trap)').

/************************************************************
 * Helper Sum List
 ************************************************************/

/************************************************************
 * Subset custom
 ************************************************************/
subset_custom([], _).
subset_custom([H|T], Set) :-
    member(H, Set),
    subset_custom(T, Set).


% Random between implementation for GNU Prolog
random_between(L, U, R) :- 
    random(X),
    Range is U - L + 1,
    R is L + floor(X * Range).


format_chars([], []).
format_chars(['~', 'w'|Rest], [Arg|Args]) :- !,
    write(Arg),
    format_chars(Rest, Args).
format_chars([C|Rest], Args) :-
    write(C),
    format_chars(Rest, Args).

% Petak bersebelahan
adjacent(X, Y) :-
    next_pos(X, Y).
adjacent(X, Y) :-
    next_pos(Y, X).
