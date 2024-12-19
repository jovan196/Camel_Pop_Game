% :- include('fakta.pl').
% :- include('loop.pl').
% :- include('action.pl').
% :- include('game.pl').

% Random permutation helper
randomPermutation([], []).
randomPermutation(List, [H|T]) :-
    randomSelect(H, List, Rest),
    randomPermutation(Rest, T).

randomSelect(X, [X|Xs], Xs).
randomSelect(R, [X|Xs], [X|Ys]) :-
    randomSelect(R, Xs, Ys).

randomBetween(L, U, R) :-
    random(L, U, R).

% Display the map
tampilkan_peta :-
    write('Posisi unta di papan 5x5:'), nl,
    write('              1                        2                       3                       4                       5'), nl,
    write('  +---------------------------+---------------------------+---------------------------+---------------------------+---------------------------+'), nl,
    tampilkan_baris(1),
    write('  +---------------------------+---------------------------+---------------------------+---------------------------+---------------------------+'), nl,
    tampilkan_baris(2),
    write('  +---------------------------+---------------------------+---------------------------+---------------------------+---------------------------+'), nl,
    tampilkan_baris(3),
    write('  +---------------------------+---------------------------+---------------------------+---------------------------+---------------------------+'), nl,
    tampilkan_baris(4),
    write('  +---------------------------+---------------------------+---------------------------+---------------------------+---------------------------+'), nl,
    tampilkan_baris(5),
    write('  +---------------------------+---------------------------+---------------------------+---------------------------+---------------------------+'), nl.

tampilkan_baris(Y) :-
    write(Y), write('  '),
    tampilkan_kolom(Y, 1),
    tampilkan_kolom(Y, 2),
    tampilkan_kolom(Y, 3),
    tampilkan_kolom(Y, 4),
    tampilkan_kolom(Y, 5),
    write(' '), nl.

tampilkan_kolom(Y, X) :-
    write('|'),
    (is_valid_position(X, Y) ->
        tampilkan_isi(X, Y);
        write('                         ')),
    write('').

tampilkan_isi(X, Y) :-
    findall(Unta, (posisi(Unta, Pos), konversi_koordinat(Pos, (X,Y))), Untas),
    (Untas = [] -> 
        write('                         ');
        format_untas_spaced(Untas)
    ),
    findall((Lok,Jenis), (jebakan(Lok,Jenis), konversi_koordinat(Lok,(X,Y))), Traps),
    (Traps = [] -> 
        write(' ');
        [(_, Jenis)|_] = Traps,
        (Jenis = maju -> write('(>)');
         Jenis = mundur -> write('(<)'))
    ).

% Format camels with spacing
format_untas_spaced([]).
format_untas_spaced([Unta|T]) :-
    unta_symbol(Unta, Symbol),
    write('['), write(Symbol), write(']'),
    (T = [] -> 
        write(' ');
        write('')
    ),
    format_untas_spaced(T).