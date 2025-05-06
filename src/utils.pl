% utils.pl

/************************************************************
 * Utility: reset_dadu/0
 *  - menghapus semua dadu_sudah_keluar/1 => memulai ronde baru
 ************************************************************/
reset_dadu :-
    retractall(dadu_sudah_keluar(_)),
    write('*** Dadu direset! ***\n').

/************************************************************
 * Utility: tambah_poin(Nama, Nilai)
 ************************************************************/
tambah_poin(Nama, Nilai) :-
    player(Nama, P, Kartu, TrapCount),
    Pbaru is P + Nilai,
    retract(player(Nama,P,Kartu,TrapCount)),
    asserta(player(Nama,Pbaru,Kartu,TrapCount)),
    format('Poin ~w bertambah +~w => total ~w\n',[Nama,Nilai,Pbaru]).

kurang_poin(Nama, Nilai) :-
    player(Nama, P, Kartu, TrapCount),
    Pbaru is P - Nilai,
    retract(player(Nama,P,Kartu,TrapCount)),
    asserta(player(Nama,Pbaru,Kartu,TrapCount)),
    format('Poin ~w berkurang -~w => total ~w\n',[Nama,Nilai,Pbaru]).

/************************************************************
 * Utility: tampilkan_peta/0
 *  - cetak board 5x5
 ************************************************************/
tampilkan_peta :-
    write('\n=== Peta Permainan (5x5) ===\n'),
    write('         1      2      3      4      5  \n'),
    write('  +---------------------------+---------------------------+---------------------------+---------------------------+---------------------------+ \n'),
    cetak_baris(1),
    write('  +---------------------------+---------------------------+---------------------------+---------------------------+---------------------------+ \n'),
    cetak_baris(2),
    write('  +---------------------------+---------------------------+---------------------------+---------------------------+---------------------------+ \n'),
    cetak_baris(3),
    write('  +---------------------------+---------------------------+---------------------------+---------------------------+---------------------------+ \n'),
    cetak_baris(4),
    write('  +---------------------------+---------------------------+---------------------------+---------------------------+---------------------------+ \n'),
    cetak_baris(5),
    write('  +---------------------------+---------------------------+---------------------------+---------------------------+---------------------------+ \n').

cetak_baris(Y) :-
    write(Y), write(' |'),
    cetak_kolom(Y,1),
    write('|'),
    cetak_kolom(Y,2),
    write('|'),
    cetak_kolom(Y,3),
    write('|'),
    cetak_kolom(Y,4),
    write('|'),
    cetak_kolom(Y,5),
    write('|'),
    nl.

cetak_kolom(Y,X) :-
    koordinat_ke_petak(X,Y,Petak),
    ( Petak = '' ->
        write('                           ')
    ; findall(U, posisi(U,Petak), Untas),
      findall((J,Pm), jebakan(Petak,J,Pm), Traps),
      tulis_konten(Untas, Traps)
    ).

/************************************************************
 * Mapping (X,Y) => Petak
 *   (1,1) -> S, (2,1)->A, (3,1)->B, ... (1,2)->O
 ************************************************************/
koordinat_ke_petak(1,1,'S').
koordinat_ke_petak(2,1,'A').
koordinat_ke_petak(3,1,'B').
koordinat_ke_petak(4,1,'C').
koordinat_ke_petak(5,1,'D').
koordinat_ke_petak(5,2,'E').
koordinat_ke_petak(5,3,'F').
koordinat_ke_petak(5,4,'G').
koordinat_ke_petak(5,5,'H').
koordinat_ke_petak(4,5,'I').
koordinat_ke_petak(3,5,'J').
koordinat_ke_petak(2,5,'K').
koordinat_ke_petak(1,5,'L').
koordinat_ke_petak(1,4,'M').
koordinat_ke_petak(1,3,'N').
koordinat_ke_petak(1,2,'O').
koordinat_ke_petak(_,_, '').

% Tulis isi petak: unta + trap
tulis_konten([], []) :-
    write('      ').
tulis_konten(Untas, []) :-
    write_untas(Untas), write(' ').
tulis_konten([], [(Jenis,_)|_]) :-
    trap_symbol(Jenis,Sym),
    write(Sym).
tulis_konten(Untas, [(Jenis,_)|_]) :-
    trap_symbol(Jenis,Sym),
    write_untas(Untas), write(' '), write(Sym).

% Tulis unta: UM, UY, UH, UB, UK, UP
write_untas([]).
write_untas([U|T]) :-
    unta_symbol(U, S),
    write(S),
    ( T \= [] -> write(',') ; true ),
    write_untas(T).

/************************************************************
 * tampilkan_info_pemain/0 => info detail
 ************************************************************/
tampilkan_info_pemain :-
    write('\n=== Info Pemain ===\n'),
    forall(player(Nama,Poin,Kartu,TrapCount), (
        format('Pemain ~w:\n',[Nama]),
        format('   Poin  = ~w\n',[Poin]),
        format('   Trap  = ~w\n',[TrapCount]),
        format('   Kartu = ~w\n',[Kartu]),
        findall(Wr,investasi(Nama,Wr,_), ListInv),
        ( ListInv=[] ->
            write('   Investasi: Tidak ada\n')
          ; format('   Investasi: ~w\n',[ListInv])
        )
    )),
    write('====================\n').
