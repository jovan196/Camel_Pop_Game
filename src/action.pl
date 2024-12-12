% :- include('fakta.pl').
% :- include('loop.pl').
% :- include('game.pl').
% :- include('utils.pl').

% Player's turn
giliran_pemain(Nama) :-
    giliran_pemain_loop(Nama).

giliran_pemain_loop(Nama) :-
    write('Giliran '), write(Nama), write('. Pilih aksi:'), nl,
    write('1. Jalankan unta'), nl,
    write('2. Pasang jebakan'), nl,
    write('3. Investasi'), nl,
    write('4. Cek peta'), nl,
    write('5. Tampilkan pemain'), nl,
    write('6. Keluar'), nl,
    read(Pilihan),
    (integer(Pilihan), between(1, 6, Pilihan) ->
        aksi(Nama, Pilihan),
        ((Pilihan = 1; Pilihan = 2; Pilihan = 5) ->
            true;
            giliran_pemain_loop(Nama)
        )
    ;
        write('Pilihan tidak valid!'), nl,
        giliran_pemain_loop(Nama)
    ).

% Action handlers
aksi(Nama, 1) :- jalankan_unta(Nama).
aksi(Nama, 2) :- pasang_jebakan(Nama).
aksi(Nama, 3) :- lakukan_investasi(Nama).
aksi(_, 4) :- tampilkan_peta.
aksi(_, 5) :- tampilkan_atribut_pemain.
aksi(_, 6) :- write('Keluar dari permainan.'), nl, halt.

% Camel movement
jalankan_unta(Nama) :-
    (kocok_dadu(Warna, Langkah) ->
        posisi(Warna, PosisiAwal),
        write('Unta '), write(Warna), write(' di posisi '), write(PosisiAwal),
        write(' bergerak '), write(Langkah), write(' langkah.'), nl,
        pindahkanUnta(PosisiAwal, Langkah, PosisiBaru, PassedS),
        putaran_unta(Warna, LapCount),
        ( PassedS, LapCount = 0 ->
            LapCount1 is LapCount + 1,
            retract(putaran_unta(Warna, LapCount)),
            asserta(putaran_unta(Warna, LapCount1)),
            write('Unta '), write(Warna), write(' telah menyelesaikan 1 putaran.'), nl,
            asserta(unta_beres(Warna))
        ;
            true
        ),
        ( unta_beres(Warna), PosisiBaru \= 'S', PassedS ->
            NewPosisiBaru = 'S'
        ;
            NewPosisiBaru = PosisiBaru
        ),
        retract(posisi(Warna, PosisiAwal)),
        asserta(posisi(Warna, NewPosisiBaru)),
        tambahkan_poin(Nama, 10),
        write('Unta '), write(Warna), write(' sekarang di posisi '), write(NewPosisiBaru), nl
    ;
        write('Tidak ada unta yang tersedia untuk dijalankan.'), nl
    ).

% Move camel and check if 'S' was passed
pindahkanUnta(CurrentPos, 0, CurrentPos, false).
pindahkanUnta(CurrentPos, Steps, FinalPos, PassedS) :-
    Steps > 0,
    pos_next(CurrentPos, NextPos),
    Steps1 is Steps - 1,
    pindahkanUnta(NextPos, Steps1, FinalPos, PassedSRest),
    (NextPos = 'S' -> PassedS = true; PassedS = PassedSRest).

% Dice roll mechanism ensuring no camel moves twice per round
kocok_dadu(Warna, Langkah) :-
    findall(W, (posisi(W, _), \+ unta_beres(W), \+ dadu_sudah_keluar(W)), DaftarWarna),
    (DaftarWarna \= [] ->
        randomPermutation(DaftarWarna, WarnaAcak),
        WarnaAcak = [Warna|_],
        asserta(dadu_sudah_keluar(Warna)),
        randomBetween(1, 7, Langkah)
    ;
        reset_dadu,
        kocok_dadu(Warna, Langkah)
    ).

% Check if all camels have moved in the round
semua_dadu_sudah_keluar :-
    findall(Warna, posisi(Warna, _), SemuaWarna),
    findall(W, dadu_sudah_keluar(W), WarnaKeluar),
    subset_custom(SemuaWarna, WarnaKeluar).

% Reset the dice for a new round
reset_dadu :-
    retractall(dadu_sudah_keluar(_)),
    write('Semua dadu telah dilempar. Memulai ronde baru.'), nl.

% Update player's points
tambahkan_poin(Nama, Poin) :-
    pemain(Nama, PoinSekarang, Kartu, Jebakan),
    PoinBaru is PoinSekarang + Poin,
    retract(pemain(Nama, PoinSekarang, Kartu, Jebakan)),
    asserta(pemain(Nama, PoinBaru, Kartu, Jebakan)).

% Place trap
pasang_jebakan(Nama) :-
    pemain(Nama, Poin, Kartu, Jebakan),
    Jebakan > 0 ->
        write('Masukkan lokasi jebakan: '),
        read(Lokasi),
        write('Jenis jebakan (maju/mundur): '),
        read(Jenis),
        asserta(jebakan(Lokasi, Jenis)),
        JebakanBaru is Jebakan - 1,
        retract(pemain(Nama, Poin, Kartu, Jebakan)),
        asserta(pemain(Nama, Poin, Kartu, JebakanBaru)),
        write('Jebakan berhasil dipasang.'), nl
    ;
        write('Anda tidak memiliki jebakan.'), nl.

% Make investment
lakukan_investasi(Nama) :-
    write('Pilih unta untuk investasi (merah, kuning, hijau, biru): '),
    read(Warna),
    (\+ investasi(Nama, Warna, _) ->
        findall(Urutan, investasi(_, Warna, Urutan), Daftar),
        length(Daftar, Panjang),
        Urutan is Panjang + 1,
        asserta(investasi(Nama, Warna, Urutan)),
        write('Investasi pada '), write(Warna), write(' berhasil!'), nl;
        write('Anda sudah berinvestasi pada unta ini.'), nl).
