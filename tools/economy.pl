#!/usr/bin/perl
# Simulation de l'économie. Lit les valeurs dans scripts/ReplicatedStorage/Config.
# Usage, depuis la racine du dépôt : perl tools/economy.pl
# Les temps de trajet et les risques ci-dessous sont des hypothèses, pas des mesures.
use strict; use warnings; use utf8; use List::Util qw(sum max min);
binmode STDOUT, ':utf8';
srand(42);

my %A = (
	findTarget => 12,    # trouver un passant et passer dans son dos (s)
	minigame => 3,       # durée d'un mini-jeu (s)
	sellTrip => 45,      # aller chez le receleur, vendre, revenir (s)
	houseTrip => 30,     # aller à la maison (s)
	lockSeconds => 9, searchSeconds => 6, containers => 3,
	seenInHouse => 0.35, # habitant qui donne l'alerte
	escapeSeconds => 45, # semer la police
	arrest => { theft => 0.15, burglary => 0.25, store => 0.35 }, # une fois signalé
	storeTrip => 30,
);
my @SKILLS = (['débutant', 0.5], ['moyen', 0.7], ['habile', 0.9]);

my $C = 'scripts/ReplicatedStorage/Config';
sub slurp { open my $h, '<:encoding(UTF-8)', "$C/$_[0].lua" or die "$_[0] : $!"; local $/; my $t = <$h>; $t =~ s/--.*//g; $t }
sub num { my ($t, $k) = @_; $t =~ /\b$k\s*=\s*([\d.]+)/ or die "valeur absente : $k"; $1 }
my ($balance, $levels, $shop, $stores, $police, $npcs) = map { slurp($_) } qw(Balance Levels Shop Stores Police Npcs);
my (%item, %table, %npc, %price);
{ my $t = slurp('Items'); $item{$1} = { value => $2, size => $3 } while $t =~ /(\w+) = \{ name = .*?value = (\d+), size = (\d+)/g }
{ my $t = slurp('LootTables'); while ($t =~ /^\t(\w+) = \{\n(.*?)^\t\}/msg) { my ($n, $b) = ($1, $2); push @{ $table{$n} }, [$1, $2] while $b =~ /itemId = "(\w+)", weight = (\d+)/g } }
$npc{$1} = $2 while $npcs =~ /^\t(\w+) = \{.*?reportChance = ([\d.]+)/msg;
$price{$1} = $2 while $shop =~ /id = "(\w+)".*?price = (\d+)/g;
my ($tMin, $tMax) = $stores =~ /TrancheAmount = NumberRange\.new\((\d+), (\d+)\)/;

sub roll { my $e = $table{$_[0]}; my $r = rand sum map { $_->[1] } @$e; for (@$e) { return $_->[0] if ($r -= $_->[1]) < 0 } $e->[-1][0] }
sub average { my $e = $table{$_[0]}; sum(map { $item{$_->[0]}{value} * $_->[1] } @$e) / sum map { $_->[1] } @$e }
sub levelOf { my $xp = shift; my $l = 1; while ($xp >= $l * num($levels, 'XpPerLevel')) { $xp -= $l * num($levels, 'XpPerLevel'); $l++ } $l }

my (%s, $noWait); # joueur simulé ; noWait : sans attendre la recharge
sub reset_ { %s = (t => 0, cash => 0, xp => 0, bag => [], cap => num($balance, 'SatchelCapacity'), actions => 0, storeAt => 0, houseAt => 0, arrests => 0, p => $_[0]) }
sub used { sum 0, map { $item{$_}{size} } @{ $s{bag} } }
sub sell { $s{t} += $A{sellTrip}; $s{cash} += sum 0, map { $item{$_}{value} } @{ $s{bag} }; $s{bag} = [] }
sub chased { my $kind = shift; $s{t} += $A{escapeSeconds};
	if (rand() < $A{arrest}{$kind}) { $s{cash} -= int($s{cash} * num($police, 'CashLossShare')); $s{bag} = []; $s{t} += num($police, 'JailSeconds'); $s{arrests}++ } }
sub theft { my @n = sort keys %npc; my $n = $n[rand @n]; $s{actions}++; $s{t} += $A{findTarget} + $A{minigame};
	my $i = roll($n); if (used() + $item{$i}{size} > $s{cap}) { sell() }
	if (rand() < $s{p}) { push @{ $s{bag} }, $i; $s{xp} += num($levels, 'TheftSucceeded') } elsif (rand() < $npc{$n}) { chased('theft') } }
sub burglary { $s{actions}++; sell() if @{ $s{bag} }; $s{t} = max($s{t} + $A{houseTrip}, $noWait ? 0 : $s{houseAt}) + $A{lockSeconds};
	return if rand() > $s{p} ** 0.5; $s{xp} += num($levels, 'DoorPicked');
	for my $n (1 .. $A{containers}) { my $i = roll($n == 1 ? 'default_container' : 'lch_house_modest'); # une armoire et deux objets posés
		 $s{t} += $A{searchSeconds}; next if used() + $item{$i}{size} > $s{cap}; push @{ $s{bag} }, $i; $s{xp} += num($levels, 'LootCollected') }
	$s{houseAt} = $s{t} + num($balance, 'LootContainerRefillSeconds');
	chased('burglary') if rand() < $A{seenInHouse}; sell() if @{ $s{bag} } }
sub store { $s{actions}++; $s{t} = max($s{t} + $A{storeTrip}, $noWait ? 0 : $s{storeAt}) + num($stores, 'PanicSeconds'); my $got = 0; my $max = num($stores, 'MaxTotal');
	while ($got < $max) { $got = min($max, $got + $tMin + int rand($tMax - $tMin + 1)); $s{t} += num($stores, 'TrancheSeconds') }
	$s{cash} += $got; $s{xp} += num($levels, 'StoreRobbed'); $s{storeAt} = $s{t} + num($stores, 'CooldownSeconds'); chased('store') }

print "## Valeur moyenne du butin\n\n| Source | Valeur moyenne |\n|---|---|\n";
printf "| %s | %.0f € |\n", $_, average($_) for (sort keys %npc), 'lch_house_modest', 'default_container';

my %act = (theft => ['Vol à la tire', \&theft], burglary => ['Cambriolage (1 maison)', \&burglary], store => ['Supérette (1 caisse)', \&store]);
for my $mode (0, 1) { $noWait = $mode;
print "\n## Gains par minute ", ($mode ? "hors attente (plusieurs maisons ou caisses)" : "avec attente (une seule maison, une seule caisse)")  , "\n\n| Activité | ", join(' | ', map { $_->[0] } @SKILLS), " |\n|---|---|---|---|\n";
for my $k (qw(theft burglary store)) { my @r;
	for (@SKILLS) { my ($g, $x) = (0, 0); for my $n (1 .. 400) { reset_($_->[1]); my $net = 0;
			while ($s{t} < 3600) { my $before = $s{cash}; $act{$k}[1]->(); } $g += ($s{cash} + sum 0, map { $item{$_}{value} } @{ $s{bag} }) / $s{t} * 60; $x += $s{xp} / $s{t} * 60 }
		push @r, sprintf('%.0f €, %.0f XP', $g / 400, $x / 400) }
	print "| $act{$k}[0] | ", join(' | ', @r), " |\n" } }
$noWait = 0;

print "\n## Progression (vols, puis achats dès que possible, 2000 parties)\n\n| Étape | ", join(' | ', map { $_->[0] } @SKILLS), " |\n|---|---|---|---|\n";
my (%m, @order); @order = ('Kit de crochetage', 'Niveau 3', 'Pistolet factice', 'Sacoche moyenne');
for my $k (@SKILLS) { for (1 .. 2000) { reset_($k->[1]); my ($tries, %done) = (0);
		while (keys %done < 4 && $s{actions} < 1000) { if ($done{'Kit de crochetage'} && $tries++ % 4 == 0) { burglary() } else { theft() }
			sell() if $s{cash} + sum(0, map { $item{$_}{value} } @{ $s{bag} }) >= (!$done{'Kit de crochetage'} ? $price{lockpick_kit} : 1e9) && @{ $s{bag} };
			my $mark = sub { my ($n, $p) = @_; return if $done{$n} || $s{cash} < $p; $s{cash} -= $p; $done{$n} = 1; push @{ $m{$n}{ $k->[0] } }, [$s{actions}, $s{t}] };
			$mark->('Kit de crochetage', $price{lockpick_kit}); next unless $done{'Kit de crochetage'};
			$mark->('Niveau 3', 0) if levelOf($s{xp}) >= 3;
			$mark->('Pistolet factice', $price{fake_pistol}) if $done{'Niveau 3'};
			$mark->('Sacoche moyenne', $price{satchel_medium}) if $done{'Pistolet factice'} } } }
for my $n (@order) { print "| $n | ", join(' | ', map { my $l = $m{$n}{ $_->[0] }; sprintf '%.0f actions, %.0f min', sum(map { $_->[0] } @$l) / @$l, sum(map { $_->[1] } @$l) / @$l / 60 } @SKILLS), " |\n" }
