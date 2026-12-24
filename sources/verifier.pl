#!/usr/bin/perl
# Copie en Perl de ../archive/setup.lua : applique les options au GSXR1000R.DYN d'origine.
# usage: verifier.pl ORIGINE.DYN [puissance_ch boite rapport_final vitesse_max_kmh] > RESULTAT.DYN
use strict; use warnings;
my ($f, $ch, $boite, $final, $vmax) = @ARGV;
die "usage: $0 GSXR1000R.DYN [ch boite finale vmax]\n" unless $f;
$ch //= 400; $boite //= 'decalee'; $final //= 3.52; $vmax //= 450;
my %BOITES = (decalee => '2.052,1.714,1.500,1.360,1.269,1',
              origine => '2.562,2.052,1.714,1.500,1.360,1.269');
die "boite inconnue: $boite\n" unless $BOITES{$boite};

open my $h, '<:raw', $f or die "$f: $!\n"; local $/; my $dyn = <$h>;

sub nombre { my $s = sprintf "%.$_[1]f", $_[0]; if ($s =~ /\./) { $s =~ s/0+$//; $s =~ s/\.$// } $s }
sub regler {
    my ($nom, $val) = @_;
    my $n = () = $dyn =~ /<prop name="\Q$nom\E" value="[^"]*"/g;
    if ($n) { $dyn =~ s/(<prop name="\Q$nom\E" value=")[^"]*(")/$1$val$2/g }
    else {
        $n = $dyn =~ s{(\r?\n)(\t*</props>\s*</GamePlay::GPVehicleSDK>)}
                      {$1\t\t<prop name="$nom" value="$val" />$1$2};
    }
    die "propriete $nom trouvee $n fois\n" unless $n == 1;
}
my $couple = nombre(117.6 * $ch / 198.9, 1);
regler('Engine Peak torque', $couple);
regler('Gearbox final ratio', nombre($final, 3));
regler('Gearbox ratios', $BOITES{$boite});
regler('Simulation Max Speed KMH', sprintf '%d', $vmax);
binmode STDOUT; print $dyn;
