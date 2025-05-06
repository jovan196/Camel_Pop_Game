% loop.pl

/************************************************************
 * Memulai Game: startGame/0
 *  - Input jumlah pemain
 *  - Inisiasi data pemain
 *  - Inisialisasi posisi unta
 *  - Mulai loop giliran
 ************************************************************/
startGame :-
    retractall(player(_,_,_,_)),
    retractall(posisi(_,_)),
    retractall(jebakan(_,_,_)),
    retractall(investasi(_,_,_)),
    retractall(urutan_player_sekarang(_)),
    retractall(dadu_sudah_keluar(_)),
    retractall(unta_beres(_)),
    retractall(putaran_unta(_,_)),
    retractall(started(_)),

    write('Masukkan jumlah pemain (2..4): '),
    read(Jum),
    ( Jum < 2 ; Jum > 4 ->
        write('Jumlah pemain tidak valid!\n'), fail
    ; inisiasi_pemain(Jum),
      inisiasi_urutan_pemain,
      inisiasi_unta,
      asserta(started(true)),
      write('\n=== Permainan Dimulai! ===\n'),
      game_loop
    ).

/************************************************************
 * Inisiasi N pemain
 ************************************************************/
inisiasi_pemain(0) :- !.
inisiasi_pemain(N) :-
    format('Masukkan nama pemain ~w: ', [N]),
    read(Nama),
    ( player(Nama,_,_,_) ->
        write('Nama ini sudah terdaftar. Masukkan nama lain.\n'),
        inisiasi_pemain(N)
    ; asserta(player(Nama, 30, [merah,kuning,hijau,biru], 1)),
      N2 is N-1,
      inisiasi_pemain(N2)
    ).

/************************************************************
 * Buat urutan pemain
 ************************************************************/
inisiasi_urutan_pemain :-
    findall(P, player(P,_,_,_), List),
    asserta(urutan_player_sekarang(List)),
    write('Pemain dalam game: '), write(List), nl,
    forall(member(Pl,List), tampilkan_info_singkat(Pl)).

tampilkan_info_singkat(Nama) :-
    player(Nama,Poin,Kartu,TrapCount),
    format(' - ~w: ~w poin, trap=~w, kartu=~w\n',
           [Nama,Poin,TrapCount,Kartu]).

/************************************************************
 * Inisiasi posisi unta => semua di 'S'
 * Inisiasi putaran_unta(Warna, 0)
 ************************************************************/
inisiasi_unta :-
    forall(member(Warna, [merah,kuning,hijau,biru,hitam,putih]),
           (asserta(posisi(Warna,'S')),
            asserta(putaran_unta(Warna,0))
           )).

/************************************************************
 * game_loop => jalankan giliran
 ************************************************************/
game_loop :-
    started(Status),
    ( Status = false ->
        write('Permainan sudah berakhir.\n')
    ; urutan_player_sekarang(ListPlayer),
      putar_giliran(ListPlayer),
      game_loop
    ).

/************************************************************
 * putar_giliran/1 => iterasi giliran tiap pemain
 ************************************************************/
putar_giliran([]).
putar_giliran([Nama|Sisa]) :-
    ( \+ started(true) -> true   % Cek jika game sudah ended
    ; giliran_pemain(Nama, Action),
      ( Action = exit ->
          % Game diakhiri
          retractall(started(_)), asserta(started(false))
        ; Action = next ->
          % Pindah ke pemain berikut
          append(Sisa,[Nama],NewOrder),
          retractall(urutan_player_sekarang(_)),
          asserta(urutan_player_sekarang(NewOrder))
        ; Action = stay ->
          % Tetap di pemain yang sama
          retractall(urutan_player_sekarang(_)),
          asserta(urutan_player_sekarang([Nama|Sisa]))
      ),
      % Setelah giliran 1x, cek apakah unta (merah,kuning,hijau,biru) ada yg finish
      check_finish,
      putar_giliran([])
    ).

/************************************************************
 * check_finish => Jika unta merah/kuning/hijau/biru
 *                 sudah kembali ke 'S', game selesai
 ************************************************************/
check_finish :-
  % Apakah ada unta normal (merah/biru/kuning/hijau) yang finish?
  findall(Warna, (unta_beres(Warna), member(Warna,[merah,kuning,hijau,biru])), Finished),
  (   Finished \= []
  ->  format('\n=== Permainan berakhir! Unta berikut finish: ~w ===\n',[Finished]),
      scoring_final,
      retractall(started(_)),
      asserta(started(false))
  ;   true
  ).


/************************************************************
 * is_fresh_unta(Warna) => Apakah unta ini belum bergerak?
 *   (Atau definisi lain jika diinginkan)
 ************************************************************/
is_fresh_unta(Warna) :-
    putaran_unta(Warna,0),
    posisi(Warna,'S').

/************************************************************
 * scoring_final => tentukan pemenang
 *   + perhitungan bonus investasi: misal +20 untuk unta_beres
 ************************************************************/
scoring_final :-
    write('=== Menghitung Skor Akhir ===\n'),
    findall(FinishUnta, unta_beres(FinishUnta), CompletedList), 
    % Boleh juga cek unta-unta berwarna yang finish
    forall(player(Nama,PoinAwal,Kartu,TrapCount), (
        % Kalkulasi bonus investasi
        findall(20, (investasi(Nama,Warna,_), member(Warna,CompletedList)), BonusList),
        sum_list(BonusList, BonusSum),
        PoinAkhir is PoinAwal + BonusSum,
        retract(player(Nama,PoinAwal,Kartu,TrapCount)),
        asserta(player(Nama,PoinAkhir,Kartu,TrapCount))
    )),
    % Tentukan pemenang
    findall(Poin-Nm, player(Nm,Poin,_,_), Pairs),
    sort(Pairs, Sorted),               % ascending
    reverse(Sorted, [MaxPoin-PWinner|_]),
    format('Pemenang = ~w dengan ~w poin!\n',[PWinner,MaxPoin]),
    write('\n=== Rincian Akhir ===\n'),
    forall(member(Sc-Pl,Sorted),
           format(' ~w : ~w poin\n',[Pl,Sc])).

