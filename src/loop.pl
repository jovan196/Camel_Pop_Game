% :- include('fakta.pl').
% :- include('game.pl').
% :- include('action.pl').
% :- include('utils.pl').

% Start the game
startGame :-
    write('Masukkan jumlah pemain (2-4): '),
    read(Jumlah),
    ((Jumlah < 2; Jumlah > 4) ->
        (write('Jumlah pemain tidak valid!'), nl, fail);
        true),
    retractall(pemain(_, _, _, _)),
    inisiasi_pemain(Jumlah),
    tampilkan_urutan_pemain,
    tampilkan_atribut_pemain,
    buat_papan,
    buat_jejak_dadu,
    nl, write('Permainan dimulai!'), nl,
    jalankan_giliran.

% Restart the game with the same players and data
restartGame :-
    tampilkan_urutan_pemain,
    tampilkan_atribut_pemain,
    buat_papan,
    buat_jejak_dadu,
    nl, write('Permainan dimulai!'), nl,
    jalankan_giliran.

% Initialize players
inisiasi_pemain(0) :- !.
inisiasi_pemain(N) :-
    write('Masukkan nama pemain '), write(N), write(': '),
    read(Nama),
    (pemain(Nama, _, _, _) ->
        (write('Pemain sudah ada! Silakan masukkan nama lain.'), nl,
        inisiasi_pemain(N));
        (asserta(pemain(Nama, 30, [merah, kuning, hijau, biru], 1)),
        N1 is N - 1,
        inisiasi_pemain(N1))).

tampilkan_urutan_pemain :-
    findall(Nama, pemain(Nama, _, _, _), DaftarPemain),
    write('Urutan pemain: '), write(DaftarPemain), nl.

tampilkan_atribut_pemain :-
    write('Setiap pemain mendapatkan 4 kartu, 30 poin dan 1 trap.'), nl,
    forall(pemain(Nama, Poin, Kartu, Jebakan), (
        write('Kartu '), write(Nama), write(': '), write(Kartu), nl,
        write('Poin '), write(Nama), write(': '), write(Poin), nl,
        write('Trap '), write(Nama), write(': '), write(Jebakan), nl
    )).

% Initialize game state
buat_papan :-
    retractall(posisi(_, _)),
    retractall(sudah_mulai(_)),
    retractall(unta_beres(_)),
    retractall(putaran_unta(_, _)),
    retractall(dadu_sudah_keluar(_)),
    asserta(sudah_mulai(true)),
    asserta(posisi(merah, 'S')),
    asserta(posisi(kuning, 'S')),
    asserta(posisi(hijau, 'S')),
    asserta(posisi(biru, 'S')),
    asserta(posisi(putih, 'S')),
    asserta(putaran_unta(merah, 0)),
    asserta(putaran_unta(kuning, 0)),
    asserta(putaran_unta(hijau, 0)),
    asserta(putaran_unta(biru, 0)),
    asserta(putaran_unta(putih, 0)).

buat_jejak_dadu :-
    retractall(jebakan(_, _)).

% Main game loop
jalankan_giliran :-
    (unta_beres(_) -> akhiri_permainan;
    (urutan_player_sekarang(DaftarPemain) ->
        true
    ;
        findall(Nama, pemain(Nama, _, _, _), InitialOrder),
        asserta(urutan_player_sekarang(InitialOrder)),
        DaftarPemain = InitialOrder
    ),
    jalankan_giliran_pemain(DaftarPemain),
    (semua_dadu_sudah_keluar -> 
        rotate_list(DaftarPemain, RotatedOrder),
        retractall(urutan_player_sekarang(_)),
        asserta(urutan_player_sekarang(RotatedOrder)),
        reset_dadu
    ; 
        true
    ),
    jalankan_giliran).

jalankan_giliran_pemain([]).
jalankan_giliran_pemain([Nama|T]) :-
    (unta_beres(_) -> true;
    giliran_pemain(Nama),
    jalankan_giliran_pemain(T)).

% End the game
akhiri_permainan :-
    findall(Warna, posisi(Warna, _), SemuaWarna),
    findall(W, unta_beres(W), FinishedCamels),
    (FinishedCamels \= [] ->
        write('Permainan berakhir! Unta-unta berikut telah mencapai finish: '), write(FinishedCamels), nl,
        hitung_pemenang,
        retractall(sudah_mulai(_));
        true).

% Calculate the winner
hitung_pemenang :-
    findall(Poin-Nama, (
        pemain(Nama, PoinAwal, _, _),
        findall(20, (
            investasi(Nama, Unta, _),
            unta_beres(Unta)
        ), Bonuses),
        sumList(Bonuses, TotalBonus),
        Poin is PoinAwal + TotalBonus
    ), Pairs),
    keysort(Pairs, Sorted),
    reverse(Sorted, [PoinMax-Pemenang|_]),
    write('Pemenangnya adalah '), write(Pemenang),
    write(' dengan '), write(PoinMax), write(' poin!'), nl.