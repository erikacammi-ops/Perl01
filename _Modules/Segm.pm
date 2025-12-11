#!/usr/bin/perl -w

###########################################################################################################################################
# File:	Segm.pm
#
my $VERSION	=	151002.1	;
#
# History:
# Version	Date		Name			Comment
# 151002.1	01.10.15	E. Cammi		Initial version
#
###########################################################################################################################################
# Assumptions:
#
###########################################################################################################################################
# Notes:
# Who is the owner of the values? I suggest Lett_Table and the Segment calculates its values knowing his coordinates.
# Does Semn need to know his Lett_Table? Probably. ( only manovrating from the top (from Lett_Table looks cumbersome). Let us see.
# Analogiacally I can ask: does Segm need to know his letter?
# NO: if his Lett_Table cannot manage all alone, then he will need to know his Lett_Table and through Lett_Table, Segm can get its letter
# If Lett_Table can manage all alone, then no worries: Lett_Table knows its letter
# la Lett_Table conosce i valori ma la manipulazioen dei valori dovrebbe andare direttamente dal Segm. Mi chiedo quasi quasi perch' non
# metterci  anche i valori: a hi dati e i metadati. No perche' ci sono sia i segmenti orizontali e quelli verticali intrecciati e le celle
# devono avere in tutte e due i casi lo stesso valore
###########################################################################################################################################

package Segm;

use strict;
use Carp;
use Class::Struct;
use FindBin qw/$Bin/;
use lib "$Bin";
use _Modules::Zu;
use _Modules::EC_Utils;
use _Modules::Func_Checks;

###########################################################################################################################################
###														SUB: new
###########################################################################################################################################
# Version:			151100
# Description:		Creator for new Segm
# Arguments:		$invocant, $coord, $direct, $list_segms, $table_o
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		Table, _Modules::Func_Checks, _Modules::Zu
# Called subs:		Table::_dimens, Func_Checks::Func_Pre_Checks
# Called by:		Table::initialize_quads_and_stripes
# Returns:			$self (the new Segm object)
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub new
{
	my $func_descr		=	'Creator for new Segm';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks_arg2		=
	(
		'ref $_[1] eq "ARRAY"',																# $_[1] must be an array
		'$#{$_[1]} == 1',																	#	... with 2 elements
		# 'Are_Elems_Of( $_[1], [map $_ * $_[0] -> _dimens, (0 .. $_[0] -> _dimens - 1)] )',	#	... which elements can only be one multiple of _dimens
	);
	
	my @argum_details	=	(
								['m', 'e', ['$_[0] eq "Segm" || ref $_[0] eq "Segm"'],	'1. The invocant: class Segm or object of it'	],
								['m', 'e', [@checks_arg2],								'2. The coordinates of the Segment'				],
								['m', 'e', ['$Standard_Checks{'is_h_or_v_2'}'],			'3. The direction of the Segment'				],
								['m', 'e', ['$_[3] -> isa("Table")'],					'4. The related Table object'					],
							);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values;

		for ( @{$argum_details[$ix] -> [2]})
		{
			my $eval_result = eval eval $_;
			push @eval_values, $eval_result;
		}

		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'new', [4], $func_descr, [@argum_details], 151100, $caller, $Zu::Trace_on_Exec );
	
	my $invocant	=	shift;
	my $coord		=	shift;
	my $direct		=	shift;
	my $table_o		=	shift;

	my $dimens		=	$table_o	->	_dimens;
	my $class		=	ref( $invocant) || $invocant;

	my $self		=
	{
		_coord					=>	$coord,
		_direct					=>	$direct,
		_segm_open_possib		=>	$dimens,
		_table_o				=>	$table_o,
	};

 	return bless $self, $class;
}

sub _coord
{
	my $segm_o	=	shift;

	if (@_)
	{
			$segm_o	->	{_coord}	=	shift;
	}

 	return	$segm_o	->	{_coord};
}

sub _direct
{
	my $segm_o	=	shift;

	if (@_)
	{
			$segm_o	->	{_direct}	=	shift;
	}

 	return	$segm_o	->	{_direct};
}

###########################################################################################################################################
###														SUB: _segm_open_possib
###########################################################################################################################################
# Version:			151117.1
# Description:		Getter for _segm_open_possib
# Arguments:		$segm_o
# Glob vars used:	none
# Used modules:		_Modules::Func_Checks, _Modules::Zu
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			$master_table_o	->	{_segm_open_possib}
# Notes:			No setter, since it must be calculated using calculate_segm_open_possib
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub _segm_open_possib
{
	my $segm_o	=	shift;

 	return	$segm_o	->	{_segm_open_possib};
}

sub _table_o
{
	my $segm_o	=	shift;

	if (@_)
	{
			$segm_o	->	{_table_o}	=	shift;
	}

 	return	$segm_o	->	{_table_o};
}


###########################################################################################################################################
###														SUB: reduce_segm_open_possib
###########################################################################################################################################
# Version:			151117.1
# Description:		Reduces of one $segm_o	->	{_segm_open_possib} and returns it
# Arguments:		$segm_o
# Glob vars used:	none
# Used modules:		_Modules::Func_Checks, _Modules::Zu
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			--$segm_o	->	{_segm_open_possib}
# Notes:			Attention: one Segm is in common between two orthogonal Partitioner (between h-Quad and h-Stripe and between v-Quad and
#					v-Stripe). Make sure to use reduce_segm_open_possib only once.
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub reduce_segm_open_possib
{
	my $segm_o	=	shift;

	# Debugging alternative
	my $direct	=	$segm_o	->	_direct;		# needed only for debugging reasons
	--$segm_o	->	{_segm_open_possib};
	# Debu([@{$segm_o	->	_coord}, $direct], [], "SEGMENT FINISHED, no more open possibilities", $Dflt_Param_Numb, 5, $Debug_Level)	unless $segm_o	->	{_segm_open_possib};
	return $segm_o	->	{_segm_open_possib};

 	# return --$segm_o	->	{_segm_open_possib};
}


1;

__END__

