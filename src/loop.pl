% Include other necessary files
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
    retractall(pemain(_, _, _, _)), % Bersihkan pemain sebelumnya
    retractall(posisi(_, _)), % Bersihkan posisi unta sebelumnya
    retractall(dadu_sudah_keluar(_)), % Bersihkan status dadu
    inisiasi_pemain(Jumlah),
    tampilkan_urutan_pemain,
    tampilkan_atribut_pemain,
    buat_papan,
    nl, write('Permainan dimulai!'), nl,
    jalankan_putaran.

% Peta board permainan
peta([s, a, b, c, d, e, f, g, h, i, j, k, l, m, n, o]).

% Inisialisasi pemain
inisiasi_pemain(0) :- !.
inisiasi_pemain(N) :-
    write('Masukkan nama pemain '), write(N), write(': '),
    read(Nama),
    (   pemain(Nama, _, _, _) -> % Cek pemain duplikat
        (write('Pemain sudah ada! Silakan masukkan nama lain.'), nl,
        inisiasi_pemain(N));
        (asserta(pemain(Nama, 30, [merah, kuning, hijau, biru], 1)),
        N1 is N - 1,
        inisiasi_pemain(N1))).

% Tampilkan urutan pemain
tampilkan_urutan_pemain :-
    findall(Nama, pemain(Nama, _, _, _), DaftarPemain),
    write('Urutan pemain: '), write(DaftarPemain), nl.

% Tampilkan atribut pemain
tampilkan_atribut_pemain :-
    write('Setiap pemain mendapatkan 4 kartu, 30 poin, dan 1 trap.'), nl,
    forall(pemain(Nama, Poin, Kartu, Jebakan), (
        format('Kartu ~w: ~w~n', [Nama, Kartu]),
        format('Poin ~w: ~w~n', [Nama, Poin]),
        format('Trap ~w: ~w~n', [Nama, Jebakan])
    )).

% Buat papan permainan
buat_papan :-
    forall(member(Warna, [merah, kuning, hijau, biru, hitam, putih]), (
        asserta(posisi(Warna, 0))
    )).

% Jalankan putaran permainan
jalankan_putaran :-
    nl, write('--- Putaran Baru Dimulai ---'), nl,
    findall(Nama, pemain(Nama, _, _, _), DaftarPemain),
    jalankan_giliran(DaftarPemain),
    (   check_garis_finish -> true % Jika ada unta mencapai garis finish, permainan berhenti
    ;   jalankan_putaran      % Jika belum, lanjut ke putaran berikutnya
    ).

% Cek jika ada unta mencapai garis finish
check_garis_finish :-
    peta(Peta),
    length(Peta, Panjang),
    FinishIndex is Panjang - 1,
    (   (posisi(merah, FinishIndex), write('Unta merah melewati garis finish! Permainan berakhir.'), nl, !)
    ;   (posisi(kuning, FinishIndex), write('Unta kuning melewati garis finish! Permainan berakhir.'), nl, !)
    ;   (posisi(hijau, FinishIndex), write('Unta hijau melewati garis finish! Permainan berakhir.'), nl, !)
    ;   (posisi(biru, FinishIndex), write('Unta biru melewati garis finish! Permainan berakhir.'), nl, !)
    ).

% Jalankan giliran pemain
jalankan_giliran([]).
jalankan_giliran([Nama|Sisa]) :-
    format('Giliran pemain: ~w~n', [Nama]),
    write('Pilih aksi Anda: (1) Investasi, (2) Jalankan Unta, (3) Pasang Trap: '),
    read(Aksi),
    (   pilih_aksi(Aksi, Nama)
    ->  true
    ;   write('Aksi tidak valid! Silakan coba lagi.'), nl,
        jalankan_giliran([Nama])
    ),
    tampilkan_posisi_unta, % Tampilkan posisi unta setelah setiap giliran
    jalankan_giliran(Sisa).

% Pilih aksi pemain
pilih_aksi(1, Nama) :- investasi(Nama).
pilih_aksi(2, Nama) :- jalankan_unta(Nama).
pilih_aksi(3, Nama) :- pasang_trap(Nama).
pilih_aksi(_, _) :- fail.

% Aksi: jalankan unta
jalankan_unta(_) :-
    write('Mengocok dadu...'), nl,
    random(1, 7, AngkaMerah),
    random(1, 7, AngkaKuning),
    random(1, 7, AngkaHijau),
    random(1, 7, AngkaBiru),
    random(1, 7, AngkaHitamPutih),
    format('Dadu merah: ~w~n', [AngkaMerah]),
    format('Dadu kuning: ~w~n', [AngkaKuning]),
    format('Dadu hijau: ~w~n', [AngkaHijau]),
    format('Dadu biru: ~w~n', [AngkaBiru]),
    format('Dadu hitam-putih: ~w~n', [AngkaHitamPutih]),
    update_posisi_unta(merah, AngkaMerah),
    update_posisi_unta(kuning, AngkaKuning),
    update_posisi_unta(hijau, AngkaHijau),
    update_posisi_unta(biru, AngkaBiru),
    update_posisi_hitam_putih(AngkaHitamPutih).

% Update posisi unta
update_posisi_unta(Warna, Langkah) :-
    posisi(Warna, PosisiLama),
    peta(Peta),
    length(Peta, Panjang),
    NewIndex is min(PosisiLama + Langkah, Panjang - 1),
    retract(posisi(Warna, _)),
    asserta(posisi(Warna, NewIndex)),
    nth0(NewIndex, Peta, PosisiBaru),
    format('Unta ~w bergerak ~w langkah ke posisi ~w.~n', [Warna, Langkah, PosisiBaru]).

% Unta hitam-putih mundur
update_posisi_hitam_putih(Angka) :-
    peta(Peta),
    length(Peta, Panjang),
    (   Angka mod 2 =:= 1 -> % Hitam mundur jika ganjil
        posisi(hitam, PosisiLama),
        NewIndex is (PosisiLama - Angka + Panjang) mod Panjang,
        retract(posisi(hitam, _)),
        asserta(posisi(hitam, NewIndex)),
        format('Unta hitam mundur ~w langkah.~n', [Angka])
    ;   % Putih mundur jika genap
        posisi(putih, PosisiLama),
        NewIndex is (PosisiLama - Angka + Panjang) mod Panjang,
        retract(posisi(putih, _)),
        asserta(posisi(putih, NewIndex)),
        format('Unta putih mundur ~w langkah.~n', [Angka])
    ).

% Tampilkan posisi unta setelah setiap giliran
tampilkan_posisi_unta :-
    peta(Peta),
    write('Posisi unta saat ini: '), nl,
    forall(member(Warna, [merah, kuning, hijau, biru, hitam, putih]), (
        posisi(Warna, Posisi),
        nth0(Posisi, Peta, PosisiNama),
        format('Unta ~w berada di posisi ~w: ~w~n', [Warna, Posisi, PosisiNama])
    )).

% Aksi: pasang trap
pasang_trap(Nama) :-
    write('Pasang trap di posisi mana? '),
    read(Posisi),
    format('~w memasang trap di posisi ~w.~n', [Nama, Posisi]).

% Aksi: investasi
investasi(Nama) :-
    write('Pilih unta untuk diinvestasikan (merah/kuning/hijau/biru): '),
    read(WarnaUnta),
    format('~w berinvestasi pada unta ~w.~n', [Nama, WarnaUnta]).
