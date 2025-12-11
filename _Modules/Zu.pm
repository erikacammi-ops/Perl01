#!/usr/bin/perl -w

###########################################################################################################################################
# File:	Zu.pm
#
my $VERSION	=	151107.1	;
#
# History:
# Version	Date		Name			Comment
# 151107.1	07.11.15	E. Cammi		Initial version. Used to make available global subs (not methods(?)) and global variables for Zu
#
###########################################################################################################################################
# Assumptions:
# no check relevant string (values %Standard_Checks) contains ixixix, which at the moment is true. Pay attention when adding values to %
###########################################################################################################################################
# Notes:
# Check perl ethik: is it ok to have a class to be an Exporter? maybe not, that is why Zu.pm exists. Alternative, use Table.pm, and make it
#	available also in Segm.pm, Stripes.pm and Quad.pm (use Table;), even they don't strictly need it on a OO-hereditance logic.
###########################################################################################################################################

package _Modules::Zu;

use strict;
use Carp;
use _Modules::EC_Utils;
use _Modules::Func_Checks;


our (@ISA, @EXPORT, @EXPORT_OK);
our %EXPORT_TAGS=
(
	debug_utils_vars	=>	[qw($Debug_Level			$Dflt_Param_Numb	$CNTR					%Standard_Checks		)],
	global_utils		=>	[qw(Get_The_Ones_In_List	Orthogonal_Dir		Compile_Cumul_index		Delete_From_Cumul_Ix	)],
);

@ISA 			=	qw(Exporter);

Exporter::export_tags('debug_utils_vars');
Exporter::export_tags('global_utils');

our	$CNTR				=	0;
our $Trace_on_Exec		=	0;		# Debug Level for Func_Pre_Checks
our $Debug_Level		=	9;		# Debug Level for Debu
our $Dflt_Param_Numb	=	4;
our %Standard_Checks;

#	$Standard_Checks{'is_a_valid_chioce_ixixix'}	=> 'Are_Elems_Of( ixixix, [@valid_choices] )',
#	$Standard_Checks{'is_h_or_v_ixixix'}			=> 'Are_Elems_Of( ixixix, ["h", "v"] )',
#	$Standard_Checks{'is_q_or_s_ixixix'}			=> 'Are_Elems_Of( ixixix, ["q", "s"] )',
#	$Standard_Checks{'less_than_dimens_ixixix'}		=> 'Are_Elems_Of( ixixix, [0 .. $_[0] -> _dimens - 1] )',			# defined ($_[0] -> _dimens)
#	$Standard_Checks{'lol_elem_less_p2_ixixix'}		=> 'Are_Elems_Of( @{ixixix}, [0 .. ($_[0] -> _dimens) ** 2 - 1] )',	# defined ($_[0] -> _dimens)
#	$Standard_Checks{'less_than_power2_ixixix'}		=> 'Are_Elems_Of( ixixix, [0 .. ($_[0] -> _dimens) ** 2 - 1] )',	# defined ($_[0] -> _dimens)
#	$Standard_Checks{'is_a_letter_ixixix'}			=> 'Are_Elems_Of( ixixix, $_[0] -> _ck_prtt_letter_Xoo )',	# $_[0] is a Master_Table
#	$Standard_Checks{'name_of_cumul_ix_ixixix'}		=> 'ixixix =~ /^(?:_parttr)?(?:_segm)?_cumul_index$/',
#	$Standard_Checks{'re_parttr_ci_ixixix'}			=> 'ixixix =~ /^(?:\w\w?\.[qs]\.[hv]\.\d\d?)$/',
#	$Standard_Checks{'re_segm_ci_ixixix'}			=> 'ixixix =~ /^(?:\w\w?\.[hv]\.\d\d?)$/',

my %stand_chck_raw	=	(
							'is_a_valid_chioce_ixixix'	=>	'Are_Elems_Of( ixixix, [@valid_choices] )',
							'is_h_or_v_ixixix'			=>	'Are_Elems_Of( ixixix, ["h", "v"] )',
							'is_q_or_s_ixixix'			=>	'Are_Elems_Of( ixixix, ["q", "s"] )',
							'less_than_dimens_ixixix'	=>	'Are_Elems_Of( ixixix, [0 .. $_[0] -> _dimens - 1] )',				# defined ($_[0] -> _dimens)
							'lol_elem_less_p2_ixixix'	=>	'Are_Elems_Of( @{ixixix}, [0 .. ($_[0] -> _dimens) ** 2 - 1] )',	# defined ($_[0] -> _dimens)
							'less_than_power2_ixixix'	=>	'Are_Elems_Of( ixixix, [0 .. ($_[0] -> _dimens) ** 2 - 1] )',		# defined ($_[0] -> _dimens)
							'is_a_letter_ixixix'		=>	'Are_Elems_Of( ixixix, $_[0] -> _ck_prtt_letter_Xoo )',		# $_[0] is a Master_Table
							'name_of_cumul_ix_ixixix'	=>	'ixixix =~ /^(?:_parttr)?(?:_segm)?_cumul_index$/',
							're_parttr_ci_ixixix'		=>	'ixixix =~ /^(?:\w\w?\.[qs]\.[hv]\.\d\d?)$/',
							're_segm_ci_ixixix'			=>	'ixixix =~ /^(?:\w\w?\.[hv]\.\d\d?)$/',
						);
# not worthy:
	# too short		# 'dim_eq_dimens_ixixix'		=>	'$#{ixixix} = $_[0] -> _dimens - 1'
	# too seldom	#									'Are_Elems_Of( $#{$_[2]}, [1 .. ($_[0] -> _dimens) ** 2 - 1] )'		
	
my @standard_checks;						
for my $number (1 .. 5)
{
	for my $raw_elem (%stand_chck_raw)
	{
		my $parsed_elem	=	$raw_elem;
		$parsed_elem	=~	s/_ixixix/_$number/;
		$parsed_elem	=~	s/ixixix/\$_[$number]/;
		push @standard_checks, $parsed_elem;
	}
	
	%Standard_Checks	=	@standard_checks;
}


###########################################################################################################################################
###														SUB: Get_The_Ones_In_List
###########################################################################################################################################
# Version:			151227.1
# Description:		adds al the ones in a list and add them to the result-array @coord_ones_in_list. If only one one is found, returning its
#					index in the result-array, otherwise returning the result-array, which is undef in case of no ones
# Arguments:		[@input_list]
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		none
# Called by:		del_from_loop_ix
# Returns:			(1) coord of the only one -if only one one is in list or (2) coord of the found ones [@coord_ones_in_list] -otherwise-
# Notes:			-
# Assumptions:		-
# Nice to have:		Check if neutral naming is needed (check_values_in_ary ($value as argument)) / exclude the values already set!!!
###########################################################################################################################################

sub Get_The_Ones_In_List
{
	my $func_descr		=	'Given a list of valid values compiles the corresponding switch-hash: K: natural number	=>	V: valid value';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my $check_arg0		=	('ref $_[0] eq "ARRAY"');
	my @argum_details	=	([ 'm', 'e', [$check_arg0],	'1. The input array containing valid values for the index',	[eval $check_arg0],],);
	
	Func_Pre_Checks( [@_], 'Get_The_Ones_In_List', [1], $func_descr, [@argum_details], 151227.1, $caller, $Trace_on_Exec );
	
	my @input_list			=	@{+shift};
	my @coord_ones_in_list	=	[];

	for (my $counter = 0;		$counter<= $#input_list;		$counter++)
	{
		push @coord_ones_in_list, $counter if ($coord_ones_in_list[$counter] eq 1);
	}

	$#coord_ones_in_list == 0		?		return $coord_ones_in_list[0]		:		return [@coord_ones_in_list];
}

###########################################################################################################################################
###														SUB: Compile_Cumul_index
###########################################################################################################################################
# Version:			151224.2
# Description:		Given a list of valid values compiles the corresponding switch-hash (i.e. K: natural number	=>	V: valid value)
# Arguments:		$valid_values (array refererence)
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		all attributes containing valid values for cumulated indexes, e.g. Master_Table::_ck_prtt_letter_Xoo
# Returns:			%switch_hash		(i.e. K: natural number	=>	V: valid value for the cumulated index segment)
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub Compile_Cumul_index
{
	my $func_descr		=	'Given a list of valid values compiles the corresponding switch-hash: K: natural number	=>	V: valid value';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('ref $_[0] eq "ARRAY"', 1);
	my @argum_details	=(
							[ 'm', 'e', [$checks[0]],	'1. The input array containing valid values for the index',	[eval $checks[0]] ],
							[ 'o', 'w', [$checks[1]],	'2. Dummy value, will be ignored',							[eval $checks[1]] ],
						);
	
	Func_Pre_Checks( [@_], 'Compile_Cumul_index', [1, 2], $func_descr, [@argum_details], 151224.2, $caller, $Trace_on_Exec );
	
	my $valid_values	=	shift;
	
	my %switch_hash;
	
	for (my $ix = 0;	$ix <= $#$valid_values;		$ix++)
	{
		$switch_hash{$ix}	=	$valid_values	->	[$ix];
	}
	
	return {%switch_hash};
}

###########################################################################################################################################
###														SUB: Delete_From_Cumul_Ix
###########################################################################################################################################
# Version:			160102.1
# Description:		Given a list of values and a switch hash ( i.e. values of to delete from the compiles the corresponding switch-hash (i.e. K: natural number	=>	V: valid value)
# Arguments:		$valid_values (array refererence)
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		all attributes containing valid values for cumulated indexes, e.g. Master_Table::_ck_prtt_letter_Xoo
# Returns:			%switch_hash		(i.e. K: natural number	=>	V: valid value for the cumulated index segment)
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub Delete_From_Cumul_Ix
{
	my $func_descr		=	'Given a list of valid values compiles the corresponding switch-hash: K: natural number	=>	V: valid value';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks_arg2		=	(
								'ref $_[1] eq "HASH"',								# $_[1] must be an array
								'Are_Elems_Of( $_[0] -> [0], [values %{$_[1]}] )',	#	... with elements of the old switch_hash
							);
	
	my @argum_details	=(
							['m', 'e', ['ref $_[0] eq "ARRAY"'],	'1. The Letter Table object'									],
							['m', 'e', [@checks_arg2],	 			'2. The old switch hash, i.e. the actual content of the index'	],
						);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values;

		for ( @{$argum_details[$ix] -> [2]})
		{
			my $eval_result = eval $_;
			push @eval_values, $eval_result;
		}

		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Delete_From_Cumul_Ix', [2], $func_descr, [@argum_details], 160102.1, $caller, $Trace_on_Exec );
	
	my $values_to_delete=	shift;
	my $switch_hash		=	shift;
	
	my %values_to_delete;
	
	
	for my $value_to_delete (@$values_to_delete)
	{
		$values_to_delete{$value_to_delete}++;
	}
	
	for my $key (keys %$switch_hash)
	{	
		delete $switch_hash	->	{$key}		if (exists $values_to_delete{$switch_hash	->	{$key}});
	}
	
	return {%$switch_hash};
}

###########################################################################################################################################
###														SUB: Orthogonal_Dir
###########################################################################################################################################
# Version:			151218.7
# Description:		Returns the orthogonal direction of the given one (either "h" or "v")
# Arguments:		$input_direct
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks
# Called subs:		EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		all attributes containing valid values for cumulated indexes, e.g. Master_Table::_ck_prtt_letter_Xoo
# Returns:			'h' or 'v' according to the $input_direct
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub Orthogonal_Dir
{
	my $func_descr		=	'Returns the orthogonal direction of the given one (either "h" or "v")';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my $check_arg0		=	('_Modules::EC_Utils::Are_Elems_Of( $_[0], ["h", "v"] )');
	my @argum_details	=	(	[ 'm', 'e', [$check_arg0],	'1. The input direction',	[eval $check_arg0],	],	);
	
	Func_Pre_Checks( [@_], 'Orthogonal_Dir', [1], $func_descr, [@argum_details], 151218.7, $caller, $Trace_on_Exec );
	
	my $input_direct	=	shift;
	
	if ($input_direct eq 'h')
	{
		return 'v';
	}
	elsif ($input_direct eq 'v')
	{
		return 'h';
	}
}


1;

__END__
