#!/usr/bin/perl
# Installe (ou retire) le mod GSX-R1000 400 ch dans une copie du jeu.
#   perl installer.pl "C:\...\TT Isle of Man Ride on the Edge 3"            installe
#   perl installer.pl "C:\...\TT Isle of Man Ride on the Edge 3" --retirer  desinstalle
# Installe : copie GSXR1000R.DYN en vrac et masque l'entree du PKG (1 octet : 'C' -> '#').
use strict; use warnings; use File::Copy qw(copy); use File::Path qw(make_path); use File::Basename qw(dirname);

my ($game, $opt) = @ARGV;
die "usage: $0 DOSSIER_DU_JEU [--retirer]\n" unless $game && -d $game;
my $remove = defined $opt && $opt eq '--retirer';
my $name   = 'COMMON\TUNING\BIKES\1000\GSXR1000R.DYN';
(my $hidden = $name) =~ s/^./#/;
my $src = dirname(__FILE__) . '/Common/Tuning/BIKES/1000/GSXR1000R.DYN';

sub child { my ($dir, $n) = @_;           # sous-element, sans tenir compte de la casse
    return "$dir/$n" if -e "$dir/$n";
    opendir(my $dh, $dir) or return undef;
    my ($hit) = grep { lc $_ eq lc $n } readdir $dh; closedir $dh;
    return defined $hit ? "$dir/$hit" : undef }
sub path { my ($p, @parts) = @_;          # reprend les dossiers existants (Common, Tuning...)
    for my $c (@parts) { $p = (-d $p ? child($p, $c) : undef) // "$p/$c" } return $p }

my $pkg   = path($game, qw(WIN32 PKG CHUNK_0 CHUNK_0_PART0000.PKG));
my $loose = path($game, qw(Common Tuning BIKES 1000 GSXR1000R.DYN));
-f $pkg or die "PKG introuvable: $pkg\n";

open(my $fh, '+<:raw', $pkg) or die "$pkg: $!\n";
read($fh, my $h, 0x30); my ($magic, $ver, $count, $isize) = unpack('a4 V V V', $h);
die "$pkg: pas un PPKG\n" unless $magic eq 'PPKG';
read($fh, my $idx, $isize); my ($p, %off) = (0);
for (1 .. $count) { my $l = unpack('V', substr($idx, $p, 4)); $off{ substr($idx, $p + 4, $l) } = 0x30 + $p + 4; $p += 4 + $l + 80 }
my $o = $off{$name} // $off{$hidden} // die "entree introuvable dans le PKG: $name\n";

if ($remove) {
    seek($fh, $o, 0); print $fh 'C'; close $fh;
    unlink $loose if -f $loose;
    print "mod retire : entree du PKG restauree, $loose supprime\n";
} else {
    -f $src or die "fichier du mod introuvable: $src\n";
    make_path(dirname($loose)); copy($src, $loose) or die "copie vers $loose: $!\n";   # le fichier d'abord
    seek($fh, $o, 0); print $fh '#'; close $fh;                                         # puis le masquage
    printf "mod installe : %s copie, entree du PKG masquee (octet 0x%X)\n", $loose, $o;
}
