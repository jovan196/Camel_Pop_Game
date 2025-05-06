% action.pl

% Helper predicate for random member selection
random_member(X, List) :-
    length(List, Length),
    Length > 0,
    random(R),  % GNU Prolog's random gives float between 0 and 1
    Index is floor(R * Length) + 1,
    nth(Index, List, X).

/************************************************************
 * giliran_pemain(Nama, Action)
 *  - Tampilkan menu (1..6)
 *  - Kembalikan Action=next/stay/exit
 ************************************************************/
giliran_pemain(Nama, Action) :-
    write('\n--- Giliran '), write(Nama), write(' ---\n'),
    write('1. Jalankan unta\n'),
    write('2. Pasang jebakan\n'),
    write('3. Investasi\n'),
    write('4. Tampilkan peta\n'),
    write('5. Tampilkan info semua pemain\n'),
    write('6. Keluar giliran\n'),
    write('Pilih aksi Anda: (1) Jalankan Unta, (2) Pasang Trap, (3) Investasi, (4) Tampilkan Peta, (5) Info Pemain, (6) Keluar:  '),
    read(Pil),
    ( Pil=1 -> jalankan_unta(Nama), Action=next
    ; Pil=2 -> pasang_jebakan(Nama), Action=next
    ; Pil=3 -> investasi_action(Nama), Action=stay
    ; Pil=4 -> tampilkan_peta, Action=stay
    ; Pil=5 -> tampilkan_info_pemain, Action=stay
    ; Pil=6 -> write('Giliran berakhir.\n'), Action=next
    ; Pil=7 -> tampilkan_investasi(merah), Action=stay
    ; write('Pilihan tidak valid.\n'), Action=stay
    ).

/************************************************************
 * jalankan_unta(Nama)
 *  - Pilih warna unta random yang belum bergerak di ronde ini
 *  - Pilih angka random 1..6
 *  - Gerakkan unta (maju/mundur)
 *  - +10 poin untuk Nama
 *  - If unta warna normal (merah/biru/hijau/kuning) => jika S maka asserta(unta_beres(Warna))
 *    (untuk final scoring)
 ************************************************************/
jalankan_unta(Nama) :-
    % Cari unta warna yg belum dadu_sudah_keluar
    findall(W, (member(W,[merah,kuning,hijau,biru,hitam,putih]),
                \+ dadu_sudah_keluar(W)), Available),
    (   Available = []
    ->  reset_dadu,
        jalankan_unta(Nama)
    ;   random_member(Warna, Available),
        random_between(1,6,Langkah),
        format('Dadu: Unta ~w bergerak ~w langkah.\n',[Warna,Langkah]),
        move_unta(Warna, Langkah),
        asserta(dadu_sudah_keluar(Warna)),
        tambah_poin(Nama, 10),
        % Cek finish
        posisi(Warna, Pos),
        (   member(Warna,[merah,kuning,hijau,biru]),
            Pos = 'S'
        ->  ( \+ unta_beres(Warna) ->
              asserta(unta_beres(Warna)),
              format('Unta ~w finish!\n',[Warna])
            ; true
            )
        ; true
        )
    ).

/************************************************************
 * move_unta(Warna, Langkah)
 *  - Unta normal (merah,kuning,hijau,biru) => maju
 *  - Unta putih, hitam => mundur
 *  - Cek trap => jika ada, unta maju/mundur 1 langkah lagi
 ************************************************************/
move_unta(Warna, 0) :- !, % no move
    posisi(Warna,Pos),
    format('Unta ~w tetap di ~w.\n',[Warna,Pos]).

move_unta(Warna, Langkah) :-
    posisi(Warna, OldPos),
    ( member(Warna,[merah,kuning,hijau,biru]) ->
        step_maju(OldPos, Langkah, NewPos)
      ; step_mundur(OldPos, Langkah, NewPos)
    ),
    retract(posisi(Warna,OldPos)),
    asserta(posisi(Warna,NewPos)),
    format('Unta ~w sekarang di ~w.\n',[Warna,NewPos]),
    % Cek trap di NewPos
    cek_trap(Warna, NewPos).

step_maju(Pos, 0, Pos).
step_maju(Pos, N, Hasil) :-
    N>0,
    next_pos(Pos, Next),
    N2 is N-1,
    step_maju(Next,N2,Hasil).

step_mundur(Pos, 0, Pos).
step_mundur(Pos, N, Hasil) :-
    N>0,
    prev_pos(Pos, Prev),
    N2 is N-1,
    step_mundur(Prev,N2,Hasil).

/************************************************************
 * cek_trap(Warna, Petak)
 *  - jebakan(Petak, Jenis, Pemilik)
 *  - maju => unta maju 1 langkah
 *  - mundur => unta mundur 1 langkah
 *  - Trap dihapus
 ************************************************************/
cek_trap(Warna, P) :-
    ( jebakan(P, Jenis, Pemilik) ->
        format('Unta ~w terkena trap "~w" milik ~w!\n',[Warna,Jenis,Pemilik]), tambah_poin(Pemilik, 10),
        ( Jenis=maju ->
            step_maju(P,1,PosAkhir),
            retract(posisi(Warna,P)),
            asserta(posisi(Warna,PosAkhir)),
            write('Unta terdorong maju 1 langkah.\n')
          ; Jenis=mundur ->
            ( member(Warna,[hitam,putih]) ->
                % Unta putih/hitam => "mundur" adalah step_maju(1)
                step_maju(P,1,PosAkhir)
              ; % unta normal => step_mundur
                step_mundur(P,1,PosAkhir)
            ),
            retract(posisi(Warna,P)),
            asserta(posisi(Warna,PosAkhir)),
            write('Unta terdorong mundur 1 langkah.\n')
        ),
        retract(jebakan(P,Jenis,Pemilik)),
        write('Trap terhapus.\n')
    ; true
    ).

valid_trap_placement(Lokasi) :-
    % Tidak ada trap di Lokasi itu sendiri
    \+ jebakan(Lokasi, _, _),
    % Tidak ada trap di Lokasi yang bersebelahan
    \+ ( adjacent(Lokasi, Tetangga),
         jebakan(Tetangga, _, _) ).
    
pasang_jebakan(Nama) :-
    player(Nama, _, _, TrapCount),
    ( TrapCount < 1 ->
        write('Anda tidak punya trap lagi.\n'),
        giliran_pemain(Nama, _)
    ; write('Masukkan lokasi jebakan (s,a,b,...,o): '),
      read(LokasiLower),
        huruf(LokasiLower, Lokasi),
      (   % 1) Cek apakah Lokasi valid
          member(Lokasi, ['S','A','B','C','D','E','F','G','H','I','J','K','L','M','N','O'])
      ->  write('Jenis jebakan (maju/mundur): '),
          read(Jenis),
          ( (Jenis = maju ; Jenis = mundur)
          ->  ( % 2) Cek apakah Lokasi boleh dipasang trap
                valid_trap_placement(Lokasi)
              ->  % 3) Pasang trap
                  asserta(jebakan(Lokasi, Jenis, Nama)),
                  TrapBaru is TrapCount - 1,
                  retract(player(Nama, Poin, Kartu, TrapCount)),
                  asserta(player(Nama, Poin, Kartu, TrapBaru)),
                  format('Trap berhasil dipasang di petak ~w dengan jenis ~w.\n',[Lokasi, Jenis]),
                  format('Sisa trap: ~w.\n', [TrapBaru])
              ;   % Gagal valid_trap_placement
                  write('Tidak bisa pasang trap di petak '), write(Lokasi), 
                  write(' karena sudah ada trap atau bersebelahan dengan trap lain.\n')
            )
          ; % Jenis bukan maju/mundur
            write('Jenis trap tidak valid! (harus maju/mundur)\n'),
            pasang_jebakan(Nama)
          )
      ; write('Lokasi petak tidak valid! (harus salah satu S,A,B,...,O)\n'),
        pasang_jebakan(Nama)
      )
    ).


/************************************************************
 * investasi_action(Nama)
 *  - Investasi di unta merah/kuning/hijau/biru
 ************************************************************/
investasi_action(Nama) :-
    write('Unta yang bisa diinvest: (merah, kuning, hijau, biru).\n'),
    write('Siapa saja yang sudah investasi?\n'),
    forall(investasi(Pl, Wr, Ur), (
        format(' - ~w berinvest di ~w (urutan ~w)\n', [Pl, Wr, Ur])
    )),
    % 1. Cek apakah pemain sudah pernah investasi unta apa pun
    ( investasi(Nama, _, _) ->
        write('Anda sudah pernah investasi unta. Setiap pemain hanya bisa berinvestasi satu kali.\n')
    ;   % Belum pernah investasi, lanjutkan
        write('Pilih unta (masukkan merah/kuning/hijau/biru): '),
        read(Warna),  % Baca input user (huruf kecil pun oke)
        (   
            % 2. Validasi warna unta
            member(Warna, [merah, kuning, hijau, biru])
        ->  
            % 3. Cek apakah pemain punya kartu warna ini
            player(Nama, Poin, Kartu, TrapCount),
            (   
                select(Warna, Kartu, KartuBaru)  % coba hapus warna dari Kartu
            ->  % Warna ditemukan di Kartu -> hapus dan lanjut investasi
                findall(Ur, investasi(_, Warna, Ur), ListUr),
                length(ListUr, Len),
                Urutan is Len + 1,
                asserta(investasi(Nama, Warna, Urutan)),
                % Update kartu pemain tanpa Warna
                retract(player(Nama, Poin, Kartu, TrapCount)),
                asserta(player(Nama, Poin, KartuBaru, TrapCount)),

                format('~w berhasil investasi di unta ~w (urutan ~w)\n', [Nama, Warna, Urutan]),
                format('Kartu ~w telah dihapus dari daftar kartu ~w.\n', [Warna, Nama])
            ;   % Gagal select -> pemain tidak punya kartu warna itu
                format('Anda tidak mempunyai kartu warna ~w untuk diinvestasi.\n', [Warna])
            )
        ;   write('Warna unta tidak valid atau tidak bisa diinvest.\n')
        )
    ).


tampilkan_investasi(Warna) :-
    findall((Urutan, Nama), investasi(Nama, Warna, Urutan), DaftarInvestasi),
    sort(DaftarInvestasi, DaftarInvestasiTerurut),  % Mengurutkan daftar berdasarkan Urutan
    format('Papan investasi pada unta ~w:~n', [Warna]),
    write('+---------------------+'), nl,
    write('|   INVESTASI UNTA    |'), nl,
    write('+---------------------+'), nl,
    (   DaftarInvestasiTerurut = [] ->
        write('Belum ada investasi'), nl
    ;
        forall(member((Urutan, Nama), DaftarInvestasiTerurut),
               format('~w. ~w~n', [Urutan, Nama]))
    ),
    nl.