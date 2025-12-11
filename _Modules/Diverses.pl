#!/usr/bin/perl -w

###########################################################################################################################################
# File:	EC_Utils.pm
#
our $VERSION	=	151212.2	;
#
#
###########################################################################################################################################
# Assumptions:
#
###########################################################################################################################################
# Notes:
#
# Debugging tracking to be inproved (more extensive usage of STDERR)
###########################################################################################################################################


sub add_lett_table_to_master_list
{
	my $func_descr		=	'Used to add a Letter Table to the list of related Letter Tables';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(	['m', 'e', ['ref $_[0] eq "Master_Table"'],		'1. The Master_Table object'	],	);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'add_lett_table_to_master_list', [1], $func_descr, [@argum_details], 151100, $caller, $Trace_on_Exec );

	my $master_table_o	=	shift;

	if (@_ && ref $_[0] eq 'Lett_Table')
	{
		$master_table_o	->	_list_lett_tables	-> {$_[0]	->	_letter}	=	$_[0];
		return	$master_table_o	->	_list_lett_tables	-> {$_[0]	->	_letter}
	}
	else
	{
		print "$Error\n. Elements of list of letter table must be Lett_Table objects!\n";
		print sort keys %{$master_table_o	->	_list_lett_tables};
	}

}

###########################################################################################################################################
###														SUB: Table::get_coord_delta_segm
###########################################################################################################################################
# Version:			151119.1
# Description:		Returns the coordinates of the Segm with index $delta_segm inside $partitioer_o (for example as _found_segm)
# Arguments:		$table_o, $partitioner_o, $delta_segm
# Glob vars used:	none
# Used modules:		Partitioner, _Modules::Func_Checks
# Called subs:		Partitioner::_direct, Partitioner::_table_o, Partitioner::_coord, Table::_dimens
# Called by:		?
# Returns:			$deltas{"${parttr_type}_$direct"} (i. e. [$row_segm, $col_segm])
# Notes:			-
# Assumptions:		ref $partitioner_o	->	_coord	eq 'ARRAY'
# Nice to have:		-
###########################################################################################################################################

sub get_coord_delta_segm
{
	my $table_o			=	shift;
	my $partitioner_o	=	shift;
	my $delta_segm		=	shift;

	my $parttr_type		=	(ref $partitioner_o eq 'Quad')	?	'q'	:	's';
	my $direct			=	$partitioner_o	->	_direct;
	my $dimens			=	$table_o	->	_dimens;
	my ($row_p, $col_p)	=	@{$partitioner_o	->	_coord};	##td##checks

	my %segm_coord	=
	(
		'q_h'	=>	[	$row_p + $delta_segm,		$col_p					],
		'q_v'	=>	[	$row_p,						$col_p + $delta_segm	],
		's_h'	=>	[	$row_p,						$delta_segm * $dimens	],
		's_v'	=>	[	$delta_segm * $dimens,		$col_p					],
	);

	return $segm_coord{"${parttr_type}_$direct"};
}

###########################################################################################################################################
###														SUB: Table::get_segm_values
###########################################################################################################################################
# Version:			151119.2
# Description:		Returns the values of the Segm with $direct and $coord
# Arguments:		$table_o, $partitioner_o, $delta_segm
# Glob vars used:	none
# Used modules:		Partitioner, _Modules::Func_Checks
# Called subs:		_dimens, get_coord_delta_segm, get_set_data_values
# Called by:		?
# Returns:			[@segm_values]
# Notes:			-
# Assumptions:		-
# Nice to have:		optimize usage of get_segm_values and get_segm_values_direct
###########################################################################################################################################

sub get_segm_values
{
	my $table_o			=	shift;
	my $partitioner_o	=	shift;
	my $delta_segm		=	shift;

	my $dimens			=	$table_o	->	_dimens;
	my $direct			=	$partitioner_o	->	_direct;
	my %deltas			=	(	'h'		=>		[0, $dimens - 1],		'v'		=>		[$dimens - 1, 0]);
	my $segm_coord		=	$table_o	->	get_coord_delta_segm( $partitioner_o, $delta_segm);

	return $table_o ->	get_set_data_values( $direct, $segm_coord, $deltas{$direct});
}

###########################################################################################################################################
###														SUB: Table::get_segm_values_direct
###########################################################################################################################################
# Version:			151121.3
# Description:		Returns the values of the Segm with $direct and $coord
# Arguments:		$table_o, $partitioner_o, $delta_segm
# Glob vars used:	none
# Used modules:		Partitioner, _Modules::Func_Checks
# Called subs:		_dimens, get_coord_delta_segm, get_set_data_values
# Called by:		?
# Returns:			[@segm_values]
# Notes:			useless, I have anyway to get the partitioner to check _found_segm and _found_posit_in_segm
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub get_segm_values_direct
{
	my $table_o		=	shift;
	my $parttr_type	=	shift;
	my $direct		=	shift;
	my $index		=	shift;
	my $delta_segm	=	shift;

	my $dimens		=	$table_o	->	_dimens;
	my $partitioner_o;

	if ($parttr_type eq 'q')
	{
		$partitioner_o	=	$table_o	->	_quads		->	{$direct}	->	[$index];
	}
	else
	{
		$partitioner_o	=	$table_o	->	_stripes	->	{$direct}	->	[$index];
	}

	my %deltas			=	(	'h'		=>		[0, $dimens - 1],		'v'		=>		[$dimens - 1, 0]);
	my $segm_coord		=	$table_o	->	get_coord_delta_segm( $partitioner_o, $delta_segm);

	return $table_o ->	get_set_data_values( $direct, $segm_coord, $deltas{$direct});
}
###########################################################################################################################################
###														SUB: Partitioner::calculate_coord
###########################################################################################################################################
# Version:			151109.1
# Description:		Given $partitioner_o calculate the $row and $col of the foundings (if available)
# Arguments:		$partitioner_o
# Glob vars used:	none
# Used modules:		Table
# Called subs:		_direct, _index, _table_o, _found_segm, _found_posit_in_segm, Table::_dimens
# Called by:		?
# Returns:			[$row, $col]
# Notes:			Used to call Table::get_set_data_values
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub calculate_coord
{
	my $func_descr		=	'Calculate the row and column of the only left possibility';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(	[ 'm', 'e', ['$_[0] -> isa("Partitioner")'],	'1. The object (Partitioner or subclass of it)'],	);
	
	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	# Func_Pre_Checks( [@_], 'get_coord_of_only_one', [1], $func_descr, [@argum_details], 151109.2, $caller, $Trace_on_Exec );

	my $partitioner_o	=	shift;

	my $direct				=	$partitioner_o	->	_direct;
	my $index				=	$partitioner_o	->	_index;
	my $dimens				=	$partitioner_o	->	_table_o	->	_dimens;
	my $found_segm			=	$partitioner_o	->	_found_segm;
	my $found_posit_in_segm	=	$partitioner_o	->	_found_posit_in_segm;

	if ($direct eq 'h')
	{
		return [($dimens * $found_segm + $found_posit_in_segm), $index];
	}
	elsif ($direct eq 'v')
	{
		return [$index, ($dimens * $found_segm + $found_posit_in_segm)];
	}
}

###########################################################################################################################################
###														SUB: Partitioner::get_coord_of_only_one
###########################################################################################################################################
# Version:			151109.2
# Description:		Given $partitioner_o calculate the $row and $col of the foundings (if available)
# Arguments:		$partitioner_o
# Glob vars used:	none
# Used modules:		_Modules::Func_Checks
# Called subs:		none
# Called by:		?
# Returns:			[$row, $col]
# Notes:			Used to call Table::get_set_data_values
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub get_coord_of_only_one
{
	my $func_descr		=	'Calculate the row and column of the only left possibility';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(	[ 'm', 'e', ['$_[0] -> isa("Partitioner")'],	'1. The object (Partitioner or subclass of it)'],	);
	
	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'get_coord_of_only_one', [1], $func_descr, [@argum_details], 151109.2, $caller, $Trace_on_Exec );

	my $partitioner_o	=	shift;

	my $found_segm			=	$partitioner_o	->	_found_segm;
	my $found_posit_in_segm	=	$partitioner_o	->	_found_posit_in_segm;
	my $index				=	$partitioner_o	->	_index;

	my $letter	=	$partitioner_o	->	_table_o	->	_letter;
	my $direct	=	$partitioner_o	->	_direct;

	my @foundings	=	();

	# Debu([$letter, $direct, $index, $found_segm, $found_posit_in_segm], ['Letter', 'Direct', 'Partitioner index', 'Fuond Segm', 'Posit in Segm'], "CHECK_STRIPES_OR_QUADS for Partitioner", $Dflt_Param_Numb, 7, $Debug_Level );
	# if (defined $found_posit_in_segm)
	# {
		# Debu([$letter, $direct, $index, $found_segm, $found_posit_in_segm], ['Letter', 'Direct', 'Partitioner index', 'Fuond Segm', 'Posit in Segm'], "In check_stripes_or_quads. Skipping found elements", $Dflt_Param_Numb, 7, $Debug_Level );
		# return;
	# }
	my $ones_in_stripe	=	Get_The_Ones_In_List( $partitioner_o	->	get_data_values);		##td##
	# Debu( $partitioner_o	->	find_the_one, [qw( Letter Row Column)], 'Results of _find_the_one', $Dflt_Param_Numb, 1, $Debug_Level );
	# Debu([@{$partitioner_o	->	find_the_one}, $direct], [qw( E Row Column Direct)], 'Results of _find_the_one for E-Partitioners', $Dflt_Param_Numb, 4, $Debug_Level)if ($letter eq 'E');


	print @{$partitioner_o	->	find_the_one} if ($ones_in_stripe eq 1); #p#
	push @foundings,	$partitioner_o	->	find_the_one	if ($ones_in_stripe == 1);

	return [@foundings];

}

###########################################################################################################################################
###														SUB: Switch_Values
###########################################################################################################################################
# Version:			151106.1
# Description:		It contains list of parameter values which are adressed by $index, a natural number. Return the next set of parameters
#					increasing of one $index (or the first set of parameters if $index already reached the last possible value
# Arguments:		%values (k: natural numbers -> v: set of parameter values)		$index is one of keys of %values (natural numbers)
# Glob vars used:	none
# Used modules:		_Modules::Func_Checks
# Called subs:		none
# Called by:		?
# Returns:			$values{$index},	$index
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub Switch_Values	##td##candidate for _EC_Utils
{
	my $index	=	shift;		##td##deve essere minore o uguale delle dimensioni di %values
	my %values	=	%{+shift};

	$index++;
	$index = 0	if $index > $#{[keys %values]};

	return [$values{$index},$index];
}

###########################################################################################################################################
###														Experiment with parametric $_[x] as basis for Func_Pre_Checks
###########################################################################################################################################
# pro:		advantage for many paramaters with the same check
# contra:	too complex preprocessing directly in executing sub
###########################################################################################################################################

sub _table
{
	my $func_descr		=	'Getter and setter for _table';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my $check_valid_dim	=	'ref #@#@# eq "ARRAY"';
	my $check_1_level_1	=	'ref $_[1]->[0] eq "ARRAY" && $#{$_[1]->[0]} = $_[0] -> _dimens - 1';
	my @argum_details	=	(
								['m', 'e', ['$_[0] -> isa("Table")'],					'1. The object (of type Table or one of its subclasses)'	],
								['o', 'e', ['ref #@#@# eq "ARRAY"', '$#{#@#@#} = $_[0] -> _dimens - 1', 'ref $_[1]->[0] eq "ARRAY"', '$#{$_[1]->[0]} = $_[0] -> _dimens - 1'],		'2. The data table'				],
							);

	for (my $arg = 0;	$arg <= $#argum_details;		$arg++)
	{
		my @eval_values;
		
		last unless (defined $_[$arg] && ref $argum_details[$arg]->[2] eq 'ARRAY');
		for my $check (@{$argum_details[$arg]->[2]})
		{
			$check	=~	s/#@#@#/\$_[$arg]/;
			push @eval_values, eval $check;
		}

		push @{$argum_details[$arg]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], '_table', [1, 2], $func_descr, [@argum_details], 151100, $caller, $Trace_on_Exec );

	my $lett_table_o	=	shift;

	if (@_)
	{
			$lett_table_o	->	{_table}	=	shift;
	}

 	return	$lett_table_o	->	{_table};
}


###########################################################################################################################################
###														SUB: Partitioner::reduce_master_open_possib
###########################################################################################################################################
# Version:			151117.1
# Description:		Reduces of one $partitioner_o	->	{_master_open_possib} and returns it
# Arguments:		$partitioner_o
# Glob vars used:	none
# Used modules:		_Modules::Func_Checks, _Modules::Zu
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			--$partitioner_o	->	{_master_open_possib}
# Notes:			It is used when one letter is found. It makes only sense if done in Master_Partitioner
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub reduce_master_open_possib
{
	my $func_descr		=	'Reduces of one _master_open_possib';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(	[ 'm', 'e', ['$_[0] -> isa("Partitioner")'],	'1. The object (Partitioner or subclass of it)'],	);
	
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
	
	# Func_Pre_Checks( [@_], 'reduce_master_open_possib', [1], $func_descr, [@argum_details], 151117.1, $caller, $Zu::Trace_on_Exec );

	my $partitioner_o	=	shift;

	# Debugging alternative
	# --$partitioner_o	->	{_master_open_possib};
	# Debu([@{$partitioner_o	->	_coord}], [], "PARTITIONER FINISHED, no more open possibilities", $Dflt_Param_Numb, 5, $Debug_Level)	unless $partitioner_o	->	{_master_open_possib};
	# return $partitioner_o	->	{_master_open_possib};

 	return --$partitioner_o	->	{_master_open_possib};
}



###########################################################################################################################################
###														Smartmatch
###########################################################################################################################################

my @a = (1,2,3); 
my @b=(2,3,1); 
print "Equal" if grep { $_ ~~ @b } @a == @b;
print "Equal" if grep { $_ ~~ @b }@a && @a == @b;


###########################################################################################################################################
###														Copy and replace in a run
###########################################################################################################################################
###	without it
###########################################################################################################################################
	my @checks_arg3		=	my @checks_arg4	=	(
													'ref $_[2] eq "ARRAY"',					# $_[2] must be an array
													'$#{$_[2]} == 1',						#	... with 2 elements
													$Standard_Checks{'lol_elem_less_p2_2'},	#	... with elements between 0 and _dimens * _dimens - 1
												);
	
	map $_ =~ s/\$_\[2\]/\$_[3]/, @checks_arg4;


###########################################################################################################################################
###	with it
###########################################################################################################################################
#	pro:	compact
#	contra:	with use strict pragma I still need my declaration: I do not save a line
###########################################################################################################################################
for (@checks_arg4_with = @checks_arg2) { s/\$_\[2\]/\$_[3]/ }

###########################################################################################################################################
###														SUB: Ribbon_Table::_dimens 		OBSOLETE!!!
###########################################################################################################################################


sub _dimens
{
	my $func_descr		=	'Getter for _dimens';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(	['m', 'e', ['ref $_[0] eq "Ribbon_Table"'],	'1. The Ribbon_Table object'	],	);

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
	
	Func_Pre_Checks( [@_], '_dimens', [1], $func_descr, [@argum_details], 151211.2, $caller, $Trace_on_Exec );
	
 	return	$_[0]	->	_lett_table_o	->	_master_table_o	->	_dimens;
}

###########################################################################################################################################
###														SUB: Ribbon_Table::_letter 		OBSOLETE!!!
###########################################################################################################################################

sub _letter
{
	my $func_descr		=	'Getter for _letter';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(	['m', 'e', ['ref $_[0] eq "Ribbon_Table"'],	'1. The Ribbon_Table object'	],	);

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
	
	Func_Pre_Checks(@_], '_letter', [1], $func_descr, [@argum_details], 151211.2, $caller, $Trace_on_Exec );
	
 	return	$_[0]	->	_lett_table_o	->	_letter;
}

###########################################################################################################################################
###														SUB: Table::get_set_data_values
###########################################################################################################################################
# Version:			151115.1
# Description:		Getter and setter for the values in the rectangle included between $row and $row + $delta_row and $col + $delta_col,
#					ordered considering also the needed direction. If $new_value is given is a setter, otherwise a getter.
# Arguments:		$table_o, $direct, [$row, $col], [$delta_row, $delta_col], (optional) $new_value
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		_data_table, EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			[@values]
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub get_set_data_values
{
	my $func_descr		=	'Getter and setter for data in the data table';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks_arg3		=	my @checks_arg4	=	(
													'ref $_[2] eq "ARRAY"',					# $_[2] must be an array
													'$#{$_[2]} == 1',						#	... with 2 elements
													$Standard_Checks{'lol_elem_less_p2_2'},	#	... with elements between 0 and _dimens * _dimens - 1
												);
												
	map $_ =~ s/\$_\[2\]/\$_[3]/, @checks_arg4;
	
	my @argum_details	=(
							['m', 'e', ['$_[0] -> isa("Table")'],				'1. The object (Table or subclass of it)'				],
							['m', 'e', [$Standard_Checks{'is_h_or_v_1'}],		'2. The direction along with values are getted/setted'	],
							['m', 'e', [@checks_arg3], 							'3. The starting coordinates'							],
							['m', 'e', [@checks_arg4],							'4. The delta coordinates'								],
							['o', 'e', ['$_[4] =~ /^[\*\w]{1,2}$/'], 			'5. The value(s) to assign'								],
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
						
	Func_Pre_Checks( [@_], 'get_set_data_values', [4, 5], $func_descr, [@argum_details], 151115.1, $caller, $Trace_on_Exec );
	
	my $table_o					=	shift;
	my $direct					=	shift;
	my ($row, $col)				=	@{+shift};
	my ($delta_row, $delta_col)	=	@{+shift};
	my $new_value				=	shift;

	my $table_wip	=	$table_o	->	_data_table;
	my @values		=	();
	my @values_lols	=	();

	for my $row_values (@$table_wip[$row .. $row + $delta_row])
	{
		map $_ = $new_value, 	@$row_values[$col .. $col + $delta_col]		if (defined $new_value);
		push @values, 			@$row_values[$col .. $col + $delta_col];
		push @values_lols, 		[@$row_values[$col .. $col + $delta_col]]	if ($delta_row && $direct eq 'v');
	}

	# In case of vertical quad I have transpose the quad direction
	if ($delta_row && $direct eq 'h')
	{
		@values	=	();

		for my $col_index (0 .. $delta_col)
		{
			for my $aref (@values_lols)
			{
				push @values, $aref->[$col_index];
			}
		}
	}

	return [@values];
}


###########################################################################################################################################
###														SUB: Lett_Table::_ribbon_queue
###########################################################################################################################################
# Version:			151222.2
# Description:		Getter and setter for _ribbon_queue
#					(i.e. hashes in the form:	K: $ribbon_direct-$ribbon_ix-$ribbon_row-$ribbon_col	=>	V: quantity to reduce)
# Arguments:		$lett_table_o, _lol_ in form of [[$row, $col, $letter], [$row, $col, $letter], ... [$row, $col, $letter]] (*optional)
# Glob vars used:	$Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		add_to_ribbon_queue
# Returns:			$lett_table_o	->	{_ribbon_queue}
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub _ribbon_queue
{
	my $func_descr		=	'Getter and setter for _ribbon_queue';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks_arg1		= 	
	(	
		'ref $_[1] eq "HASH"',											# $_[1] is an hash
		'[keys %{$_[1]}] -> [0] =~ /^[hv]-\d{1,2}-\d{1,2}-\d{1,2}$/',	# ... whose keys are in the form "direct-index-row-col" (checking only the first one)
		'Are_Elems_Of( values %{$_[1]}, [0 .. $_[0] -> _dimens] )',		# ... and values are numbers smaller or equals than dimens
	);
	
	my @argum_details	=	(
								['m', 'e', ['ref $_[0] eq "Lett_Table"'],	'1. The Lett_Table object'								],
								['o', 'e', [@checks_arg1],					'2. New queue (list of those lists: $row, $col, $letter)'	],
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
	
	Func_Pre_Checks( [@_], '_ribbon_queue', [1, 2], $func_descr, [@argum_details], 151222.2, $caller, $Trace_on_Exec );

	my $lett_table_o	=	shift;

	if (@_)
	{
			$lett_table_o	->	{_ribbon_queue}	=	shift;
	}

 	return	$lett_table_o	->	{_ribbon_queue};
}


###########################################################################################################################################
###														SUB: Lett_Table::process_ribb_queue
###########################################################################################################################################
# Version:			151222.5
# Description:		Process the queue of cells of Ribbon_Table to be reduced
# Arguments:		$master_table_o
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::Func_Checks, _Modules::Zu
# Called subs:		prioritz_lett_tables, Lett_Table::process_ribb_queue, Func_Checks::Func_Pre_Checks
# Called by:		Master_Table::process_ribb_queues
# Returns:			none
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub process_ribb_queue
{
	my $func_descr		=	'Process the queue of cells of Ribbon_Table to be reduced';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my $check_arg0		=	('ref $_[0] eq "Lett_Table"');
	my @argum_details	=	(	[ 'm', 'e', [$check_arg0],	'1. The Letter Table object',	[eval $check_arg0],	],	);
	
	Func_Pre_Checks( [@_], 'process_ribb_queue', [1], $func_descr, [@argum_details], 151222.5, $caller, $Trace_on_Exec );
	
	my $lett_table_o	=	shift;
	
	my %ribbon_queue	=	%{$lett_table_o	->	_ribbon_queue};
	for my $dir_ix_row_col (sort keys %ribbon_queue)
	{
		my ($ribbon_direct, $ribbon_ix, $ribbon_row, $ribbon_col)	=	split /-/, $dir_ix_row_col;
		$lett_table_o	->		reduce_value_ri_cell($ribbon_direct, $ribbon_ix, [$ribbon_row, $ribbon_col], $ribbon_queue{$dir_ix_row_col});
	}
}

###########################################################################################################################################
###														SUB: Lett_Table::add_to_ribbon_queue
###########################################################################################################################################
# Version:			151222.3
# Description:		Add elements to the _ribbon_queue attribute
#					(i.e. hashes in the form:	K: $ribbon_direct-$ribbon_ix-$ribbon_row-$ribbon_col	=>	V: quantity to reduce)
# Arguments:		$lett_table_o, $ribbon_direct, [$row, $col]
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		Table, _Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		_dimens, _ribbon_queue, get_ribbon_coord, EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		eureka
# Returns:			$lett_table_o	->	_ribbon_queue
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub add_to_ribbon_queue
{
	my $func_descr		=	'Add elements to _ribbon_queue (i.e. queue of cells of Ribbon_Table to be reduced)';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks_arg3		=	(
								'ref $_[2] eq "ARRAY"',													# $_[2] must be an array
								'ref $_[2] -> [0] eq "ARRAY"',											#	... whose elements are arrays
								'$#{$_[2] -> [0]} == 1',												#	... with two elements
								'Are_Elems_Of(@{$_[2] -> [0]}, [0 .. ($_[0] -> _dimens) ** 2 - 1])',	#	... smaller than power2
							);
							
	my @argum_details	=	(
								['m', 'e', ['ref $_[0] eq "Lett_Table"'],		'1. The Letter Table object'			],
								['m', 'e', [$Standard_Checks{'is_h_or_v_1'}],	'2. The direction of the Ribbon_Table'	],
								['m', 'e', [@checks_arg3],					'2. The coordinates of the founding'	],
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
	
	Func_Pre_Checks( [@_], 'add_to_ribbon_queue', [3], $func_descr, [@argum_details], 151222.3, $caller, $Trace_on_Exec );
	
	my $lett_table_o	=	shift;
	my $ribbon_direct	=	shift;
	my @queue			=	@{+shift};
	
	my %new_redu_rib_cells	=	%{$lett_table_o	->	_ribbon_queue};
	
	while (@queue)
	{
		my ($row, $col)	=	@{shift @queue};
		
		my $ribbon_coord	=	$lett_table_o	->	get_ribbon_coord( $row, $col)	->	{$ribbon_direct};
		my ($ribbon_ix, $ribbon_row, $ribbon_col)	=	@$ribbon_coord;

		$new_redu_rib_cells{"$ribbon_direct-$ribbon_ix-$ribbon_row-$ribbon_col"}++;
	}

	return $lett_table_o	->	_ribbon_queue( {%new_redu_rib_cells} );
}

###########################################################################################################################################
###														SUB: Master_Table::process_ribb_queues
###########################################################################################################################################
# Version:			151222.5
# Description:		For each prioritized Lett_Table call process_ribb_queue to process the queue of cells of Ribbon_Table to be reduced
# Arguments:		$master_table_o
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		Lett_Table, _Modules::Func_Checks, _Modules::Zu
# Called subs:		prioritz_lett_tables, Lett_Table::process_ribb_queue, Func_Checks::Func_Pre_Checks
# Called by:		new_from_file
# Returns:			none
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub process_ribb_queues
{
	my $func_descr		=	'For each prioritized Lett_Table process the queue of cells of Ribbon_Table to be reduced';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my $check_arg0		=	('ref $_[0] eq "Master_Table"');
	my @argum_details	=	(	[ 'm', 'e', [$check_arg0],	'1. The Master_Table object',	[eval $check_arg0],	],	);
	
	Func_Pre_Checks( [@_], 'process_ribb_queues', [1], $func_descr, [@argum_details], 151222.5, $caller, $Trace_on_Exec );
	
	my $master_table_o	=	shift;
	
	my @priortzd_lett_tables	=	@{$master_table_o	->	prioritz_lett_tables};
	
	for my $lett_table_o (@priortzd_lett_tables)
	{
		$lett_table_o	->	process_ribb_queue;
	}
}

###########################################################################################################################################
###														SUB: Master_Table::calc_ch3_for_part_ci
###########################################################################################################################################
# Version:			151216.1
# Description:		Given the arguments for the sub _parttr_cumul_index it calculates the checks to be used in the Func_Pre_Checks inside
#					the sub _parttr_cumul_index
# Arguments:		$master_table_o, $index_of_ci_attrib, optionally $master_table_o	->	{_parttr_cumul_index}
# Glob vars used:	$Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils
# Called subs:		_dimens, _list_letters, EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		_parttr_cumul_index
# Returns:			{%checks_arg3} (K: desired elements of the array {_parttr_cumul_index}	V: array of the checks to be performed)
# Notes:			Excluded checks since it is the input as needed by $argum_details[2]->[2] in Func_Pre_Checks in _parttr_cumul_index
# Assumptions:		Failures are handled by Func_Pre_Checks called inside _parttr_cumul_index.	/	Not changing of the @_ array
# Nice to have:		-
###########################################################################################################################################

sub calc_ch3_for_part_ci
{
	my @checks_arg3_ix0	=	('$_[2] =~ /^\d{1,2}\.[01]\.[01]\.\d{1,2}$/');
	my @checks_arg3_ix1	=
	(
		'ref $_[2] eq "ARRAY"',													# $_[2] must be an array
		'$#{$_[2]} == 3',														#	... with 4 elements
		'ref $_[2]->[0] eq "ARRAY"',											#	$_[2]->[0] must be an array
		'Are_Elems_Of( $#{$_[2]->[0]}, [1 .. ($_[0] -> _dimens) ** 2 - 1] )',	#	... with dimension power2 (or less, if some letter is already finished)
		'Are_Elems_Of( @{$_[2]->[0]}, $_[0] -> _list_letters( 0 ) )',			#	... which elements are letters
		'ref $_[2]->[1] eq "ARRAY"',											#	$_[2]->[1] must be an array
		'$#{$_[2]->[1]} == 1',													#	... with 2 elements
		'Are_Elems_Of( @{$_[2]->[1]}, ["q", "s"] )',							#	... "q" and "s"
		'ref $_[2]->[2] eq "ARRAY"',											#	$_[2]->[2] must be an array
		'$#{$_[2]->[2]} == 1',													#	... with 2 elements
		'Are_Elems_Of( @{$_[2]->[2]}, ["h", "v"] )',							#	... "h" and "v"
		'ref $_[2]->[3] eq "ARRAY"',											#	$_[2]->[2] must be an array
		'$#{$_[2]->[3]} == ($_[0] -> _dimens) ** 2 - 1',						#	... with dimension _dimens
		'Are_Elems_Of( @{$_[2]->[3]}, [0 .. ($_[0] -> _dimens) ** 2 - 1] )',	#	... "h" and "v"
	);
	
	my @checks_arg3_ix2	=	
	(
		'ref $_[2] eq "ARRAY"',							# $_[2] must be an array
		'$#{$_[2]} == 3',								#	... with 4 elements
		'ref $_[2]->[0] eq "HASH"',						#	... whose elements are hashes (cheking only the first one, assuming the rest is OK)
		'Are_Elems_Of( @{[keys %{$_[2]->[0]}]}, [0 .. ($_[0] -> _dimens) ** 2 - 1] )',	#	... whose keys are numbers (smaller than power2)
		'[values %{$_[2]->[0]}]->[0] =~ /^\w{1,2}$/',	#	... whose values are numbers or "h" or "v" or the letters (cheking only the first one)
	);
	
	my @checks_arg3_all =(	'ref $_[2] eq "ARRAY"');
	
	my %checks_arg3		=	(
								0	=>	[@checks_arg3_ix0],
								1	=>	[@checks_arg3_ix1],
								2	=>	[@checks_arg3_ix2],
							);
	for my $ix (0 .. 2)
	{
		my @ch_argX_level_2;
		for (@ch_argX_level_2 = @{$checks_arg3{$ix}}) { s/\$_\[2\]/\$[2]->[$ix]/ }
		push @checks_arg3_all, @ch_argX_level_2;
	}
	
	$checks_arg3{'@'}	=	[@checks_arg3_all];
	
	return {%checks_arg3};
}

###########################################################################################################################################
###														SUB: Master_Table::calc_ch3_for_segm_ci
###########################################################################################################################################
# Version:			151216.1
# Description:		Given the arguments for the sub _segm_cumul_index it calculates the checks to be used in the Func_Pre_Checks inside
#					the sub _segm_cumul_index
# Arguments:		$master_table_o, $index_of_ci_attrib, optionally $master_table_o	->	{_segm_cumul_index}
# Glob vars used:	$Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks
# Called subs:		_dimens, _list_letters, EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		_segm_cumul_index
# Returns:			{%checks_arg3} (K: desired elements of the array {_segm_cumul_index}	V: array of the checks to be performed)
# Notes:			Excluded checks since it is the input as needed by $argum_details[2]->[2] in Func_Pre_Checks in_segm_cumul_index
# Assumptions:		Failures are handled by Func_Pre_Checks called inside _segm_cumul_index.	/	Not changing of the @_ array
# Nice to have:		-
###########################################################################################################################################

sub calc_ch3_for_segm_ci
{
	my @checks_arg3_ix0	=	('$_[2] =~ /^\d{1,2}\.[01]\.\d{1,2}$/');
	my @checks_arg3_ix1	=
	(
		'ref $_[2] eq "ARRAY"',													# $_[2] must be an array
		'$#{$_[2]} == 2',														#	... with 3 elements
		'ref $_[2]->[0] eq "ARRAY"',											#	$_[2]->[0] must be an array
		'Are_Elems_Of( $#{$_[2]->[0]}, [1 .. ($_[0] -> _dimens) ** 2 - 1] )',	#	... with dimension power2 (or less, if some letter is already finished)
		'Are_Elems_Of( @{$_[2]->[0]}, $_[0] -> _list_letters ( 0 ) )',			#	... which elements are letters
		'ref $_[2]->[1] eq "ARRAY"',											#	$_[2]->[1] must be an array
		'$#{$_[2]->[1]} == 1',													#	... with 2 elements
		'Are_Elems_Of( @{$_[2]->[1]}, ["h", "v"] )',								#	... "h" and "v"
		'ref $_[2]->[2] eq "ARRAY"',											#	$_[2]->[2] must be an array
		'$#{$_[2]->[2]} == $_[0] -> _dimens - 1',								#	... with dimension _dimens
		'Are_Elems_Of( @{$_[2]->[2]}, [0 .. $_[0] -> _dimens - 1] )',			#	... "h" and "v"
	);
	
	my @checks_arg3_ix2	=	
	(
		'ref $_[2] eq "ARRAY"',							# $_[2] must be an array
		'$#{$_[2]} == 2',								#	... with 3 elements
		'ref $_[2]->[0] eq "HASH"',						#	... whose elements are hashes (cheking only the first one, assuming the rest is OK)
		'Are_Elems_Of( @{[keys %{$_[2]->[0]}]}, [0 .. ($_[0] -> _dimens) ** 2 - 1] )',	#	... whose keys are numbers (smaller than power2)
		'[values %{$_[2]->[0]}]->[0] =~ /^\w{1,2}$/',	#	... whose values are numbers or "h" or "v" or the letters (cheking only the first one)
	);
	my @checks_arg3_all =(	'ref $_[2] eq "ARRAY"');
	
	my %checks_arg3		=	(
								0	=>	[@checks_arg3_ix0],
								1	=>	[@checks_arg3_ix1],
								2	=>	[@checks_arg3_ix2],
							);
	for my $ix (0 .. 2)
	{
		my @ch_argX_level_2;
		for (@ch_argX_level_2 = @{$checks_arg3{$ix}}) { s/\$_\[2\]/\$[2]->[$ix]/ }
		push @checks_arg3_all, @ch_argX_level_2;
	}
	
	$checks_arg3{'@'}	=	[@checks_arg3_all];
	
	return {%checks_arg3};
}


###########################################################################################################################################
###														SUB: Master_Table::_parttr_cumul_index
###########################################################################################################################################
# Version:			151126.1
# Description:		Getter and setter for _parttr_cumul_index for the $index-th index of the attribute-array. (if $index = '@', then all
#					the attribute-array is processed.) With the optional argument ia a setter. Without is a getter
# Arguments:		$master_table_o, $index_of_ci_attrib, _values to set_ (*optionally) 
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		initialz_lett_tables - ?
# Returns:			$master_table_o	->	{_parttr_cumul_index} -> [$index_of_ci_attrib]
#							or (if $index_of_ci_attrib =='@') $master_table_o	->	{_parttr_cumul_index}
# Notes:			Used to remember which partitioner was actually processed as a relevant one was found
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub _parttr_cumul_index
{
	my @valid_choices	=	( 0, 1, 2, '@');
	my $func_descr		=	'Getter and setter for the elements of _parttr_cumul_index';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my %checks_arg3		=	%{calc_ch3_for_part_ci( @_ )};
	my @argum_details	=	(
								['m', 'e', ['ref $_[0] eq "Master_Table"'],					'1. The Master_Table object'				],
								['m', 'e', [$Standard_Checks{'is_a_valid_chioce_1'}],	'2. Index in the attribute-array to get/set'	],
								['o', 'w', $checks_arg3{$_[1]},		'3. New value for the attribute-array or for one of its indexes'	],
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
	
	Func_Pre_Checks( [@_], '_parttr_cumul_index', [2, 3], $func_descr, [@argum_details], 151126.1, $caller, $Trace_on_Exec );

	my $master_table_o	=	shift;
	my $index			=	shift;

	if ($index =~ /\d+/)
	{
		if (@_)
		{


			$master_table_o	->	{_parttr_cumul_index}	->	[$index]	=	shift;	##td##checks

		}

		return $master_table_o	->	{_parttr_cumul_index}	->	[$index];
	}
	else
	{
		if (@_)
		{
			$master_table_o	->	{_parttr_cumul_index}	=	shift;
		}
		return $master_table_o	->	{_parttr_cumul_index}
	}
}

###########################################################################################################################################
###														SUB: Master_Table::_segm_cumul_index
###########################################################################################################################################
# Version:			151126.1
# Description:		Getter and setter for _segm_cumul_index for the $index_of_ci_attrib-th index of the attribute-array. With the optional
#					argument ia a setter. Without is a getter. If $index_of_ci_attrib = '@', then the whole attribute-array is processed.
# Arguments:		$master_table_o, $index_of_ci_attrib, _values to set_ (*optionally) 
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		calc_ch3_for_segm_ci, EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		initialz_lett_tables - ?
# Returns:			$master_table_o	->	{_segm_cumul_index} -> [$index_of_ci_attrib]
#							or (if $index_of_ci_attrib =='@') $master_table_o	->	{_segm_cumul_index}
# Notes:			Used to remember which partitioner was actually processed as a relevant one was found
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub _segm_cumul_index
{
	my @valid_choices	=	( 0, 1, 2, '@');
	my $func_descr		=	'Getter and setter for the elements of _segm_cumul_index';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my %checks_arg3		=	%{calc_ch3_for_segm_ci( @_ )};
	my @argum_details	=	(
								['m', 'e', ['ref $_[0] eq "Master_Table"'],				'1. The Master_Table object'					],
								['m', 'e', [$Standard_Checks{'is_a_valid_chioce_1'}],	'2. Index in the attribute-array to get/set'	],
								['o', 'w', $checks_arg3{$_[1]},		'3. New value for the attribute-array or for one of its indexes'	],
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
	
	Func_Pre_Checks( [@_], '_segm_cumul_index', [2, 3], $func_descr, [@argum_details], 151126.1, $caller, $Trace_on_Exec );

	my $master_table_o	=	shift;
	my $index_of_ci_attrib			=	shift;

	if ($index_of_ci_attrib =~ /\d+/)
	{
		if (@_)
		{
			$master_table_o	->	{_segm_cumul_index}	->	[$index_of_ci_attrib]	=	shift;
		}

		return $master_table_o	->	{_segm_cumul_index}	->	[$index_of_ci_attrib];
	}
	else
	{
		if (@_)
		{
			$master_table_o	->	{_segm_cumul_index}	=	shift;
		}

		return $master_table_o	->	{_segm_cumul_index}
	}
}

###########################################################################################################################################
###														SUB: Master_Table::process_partitioners
###########################################################################################################################################
# Version:			151116.3
# Description:		Loops through $letter, partitioner type (quad or stripe), $direct and $index. For each one calls
#					Lett_Table::check_partitioners. It stops after an entire loop finished without new foundings
# Arguments:		$master_table_o
# Glob vars used:	$Zu::Trace_on_Exec
# Used modules:		_Modules::Func_Checks, Lett_Table, _Modules::Zu
# Called subs:		_parttr_cumul_index, _switch_values_parttr, get_lett_table, increase_cumul_index, _openings
#					get_cumul_index, Lett_Table::check_partitioners, Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			none
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub process_partitioners
{
	my $func_descr		=	'Loop trough all partitioners. If only one open possibility is left, write the letter in the master table';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my $check_arg0		=	('ref $_[0] eq "Master_Table"');
	my @argum_details	=	(	[ 'm', 'e', [$check_arg0],	'1. The Master_Table object',	[eval $check_arg0],	],	);
	
	Func_Pre_Checks( [@_], 'process_partitioners', [1], $func_descr, [@argum_details], 151116.3, $caller, $Trace_on_Exec );

	my $master_table_o	=	shift;

	my $foundings		=	my $old_openings			=	$master_table_o		->	_openings;
	my $old_cumul_ix	=	$master_table_o	->	_parttr_cumul_index( 0 );
	my $need_processing	=	1;
	my @new_queue		=	();
	my ($loop_letter, $loop_partitioner, $loop_direct, $loop_index)	=
		@{$master_table_o	->	get_cumul_index( '_parttr_cumul_index', 'list' )};

$master_table_o	->	increase_cumul_index( '_parttr_cumul_index');
	while ($master_table_o	->	get_cumul_index( '_parttr_cumul_index', 'id' )	eq $old_cumul_ix)
	{
		
		##td## come faccio a notare che la lettera e' gia' finita???
		my $lett_table_o		=	$master_table_o	->	get_lett_table( $loop_letter );

		# check_partirioners returns undef or the [@foundings]. Excluding the case of undef returns
		my $results_check_parttr	= $lett_table_o	->	check_partitioners( $loop_partitioner, $loop_direct, $loop_index );
		push @new_queue, @$results_check_parttr		if ($results_check_parttr);

		$master_table_o	->	increase_cumul_index( '_parttr_cumul_index' );
		($loop_letter, $loop_partitioner, $loop_direct, $loop_index)	=
			@{$master_table_o	->	get_cumul_index( '_parttr_cumul_index', 'list' )};


		if ($master_table_o	->	get_cumul_index( '_parttr_cumul_index', 'id' )	eq $old_cumul_ix)
		{
			$need_processing--	if ($master_table_o	->	_openings == $old_openings);
			$old_openings = $master_table_o	->	_openings;
		}
	}
				if (@new_queue)
			{
				$master_table_o	->	set_queue_values([@new_queue]);
				@new_queue	=	();
			}
			
		# $master_table_o	-> process_partitioners	if ($need_processing);
}

###########################################################################################################################################
###														SUB: Master_Table::process_segments
###########################################################################################################################################
# Version:			151113.5
# Description:		For each Lett_Table loops alternatively over quads, horizontal and vertical stripes (NOOOOOOOO DONEIN LETT_TABLEskipping the ones with already
#					known foundings) and if only one possible position is left, then it push the array with the coordinates and $letter
#					into @new_queue. This will be used as input for set_queue_values. The loop will be ended if no changes are there in
#					no one of the checks. Finnally it prints the $master_table_o
# Arguments:		$master_table_o
# Glob vars used:	$Zu::Trace_on_Exec
# Used modules:		_Modules::Func_Checks, _Modules::_EC_Utils, _Modules::Zu
# Called subs:		get_all_lett_tables, Lett_Table::check_stripes_or_quads, set_queue_values, to_string, Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			none
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub process_segments
{
	my $func_descr		=	'Look for the only Segms with possibilities in Partitione to perform exclusions from orthogonal partitioner';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my $check_arg0		=	('ref $_[0] eq "Master_Table"');
	my @argum_details	=	(	[ 'm', 'e', [$check_arg0],	'1. The Master_Table object',	[eval $check_arg0],	],	);
	
	Func_Pre_Checks( [@_], 'process_segments', [1], $func_descr, [@argum_details], 151113.5, $caller, $Trace_on_Exec );

	my $master_table_o	=	shift;

	my $old_cumul_ix	=	$master_table_o	->	_segm_cumul_index( 0 );
	my $need_processing	=	1;
	my @new_queue		=	();
	my ($loop_letter, $loop_direct, $loop_ribbon_ix)	=
		@{$master_table_o	->	get_cumul_index( '_segm_cumul_index', 'list' )};

	my $start_letter	=	$loop_letter;
	my $lett_table_o		=	$master_table_o -> get_lett_table( $loop_letter );
	my $results_check_segms	= $lett_table_o	->	check_segments( $loop_direct, $loop_ribbon_ix );
	
	while ($loop_letter	== $start_letter)	# testbetrieb: ertsmal für A
	{
		my $lett_table_o		=	$master_table_o ->	get_lett_table( $loop_letter );
		my $results_check_segms	=	$lett_table_o	->	check_segments( $loop_direct, $loop_ribbon_ix);

		# # return $master_table_o	->	set_queue_values( @$results_check_segms )		if ($results_check_segms);
		
		$master_table_o	->	increase_cumul_index( '_segm_cumul_index' );
		($loop_letter, $loop_direct, $loop_ribbon_ix)	=	@{$master_table_o	->	get_cumul_index( '_segm_cumul_index', 'list' )};
	}
}


###########################################################################################################################################
###														SUB: Lett_Table::check_partitioners
###########################################################################################################################################
# Version:			151116.2
# Description:		Called by Master_Table::process_partitionerss, which loops through $letter, partitioner type (quad or stripe), $direct
#					and $index. It skips (by returning undef) the partitioners for which the founding is already known and the vertical
#					quads (which have the same foundings as the horizontal ones). For each partitioner checks if there is only one possible
#					position (value == 1) and calculates the coordinates of the new founding, adds [$row, $col, $letter] to @foundings.
#					This can be used as input for Master_Table::set_values
# Arguments:		$lett_table_o, $parttr_type, $direct, $index
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::Func_Checks, Stripe, Quad, _Modules::EC_Utils, _Modules::Zu
# Called subs:		_letter, _stripes, _quads, Stripe::_index, Quad::_coord,	::Func_Pre_Checks
#					Stripe::/Quad::_found_posit_in_segm, ::_found_segm, ::get_data_values, ::find_the_one, Zu::Get_The_Ones_In_List
# Called by:		?
# Returns:			[@foundings] (i.e.: lol of [$row, $col, $letter]) or undef (in case the check is useless or no founding is there)
# Notes:			called by a switch in Master_Table::process_partitioners
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub check_partitioners
{
	my $func_descr		=	'Check the partitioner. If there is only one possib., call sub to write letter and coords in the Master_Table';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks	= ('$_[0] -> isa("Lett_Table")', $Standard_Checks{'is_q_or_s_1'}, $Standard_Checks{'is_h_or_v_2'}, '$_[3] =~ /^\d{1,2}$/');
	my @argum_details	=	(
								['m', 'e', [$checks[0]],	'1. The object (Letter Table or subclass of it)',		[eval $checks[0]],	],
								['m', 'e', [$checks[1]],	'2. The kind of partitioner (q = Quad, s = Stripe)',	[eval $checks[1]],	],
								['m', 'e', [$checks[2]],	'3. The direction (h = horizontal, v = vertical)',		[eval $checks[2]],	],
								['m', 'e', [$checks[3]],	'4. The index of the partitioner',						[eval $checks[3]],	],
							);
	Func_Pre_Checks( [@_], 'check_partitioners', [4], $func_descr, [@argum_details], 151116.2, $caller, $Trace_on_Exec );
	
	my $lett_table_o	=	shift;
	my $parttr_type		=	shift;
	my $direct			=	shift;
	my $index			=	shift;

	my $master_table_o	=	$lett_table_o	->	_master_table_o;
	my $letter			=	$lett_table_o	->	_letter;

	return if ($parttr_type eq 'q' && $direct eq 'v');	# same foundings in vertical quads as in horizontal quads. skipping them


	return unless ( defined $lett_table_o	->	_stripes	&&	defined $lett_table_o	->	_quads);	##td##vuoi avere un errore o basta cosi'?

	my @foundings		=	();
	my @quads			=	@{$lett_table_o		->	_quads		->	{$direct}};
	my @stripes			=	@{$lett_table_o		->	_stripes	->	{$direct}};
	my @master_quads	=	@{$master_table_o	->	_quads		->	{$direct}};
	my @master_stripes	=	@{$master_table_o	->	_stripes	->	{$direct}};

	my @partitioners	=	($parttr_type eq 'q')	?	@quads			:	@stripes;
	my @master_parttr	=	($parttr_type eq 'q')	?	@master_quads	:	@master_stripes;

	my $partitioner_o 		=	$partitioners[$index];
	my $master_parttr_o		=	$master_parttr[$index];
	my $found_segm			=	$partitioner_o	->	_found_segm;			# only for debugging reasons
	my $found_posit_in_segm	=	$partitioner_o	->	_found_posit_in_segm;
	my $coord				=	$partitioner_o	->	_coord;					# only for debugging reasons




	return 			if (defined $found_posit_in_segm);


	my $ones_in_partittr	=	Get_The_Ones_In_List( $partitioner_o	->	get_data_values);
	if ($ones_in_partittr == 1)
	{
		push @foundings, $partitioner_o	->	find_the_one		if ($ones_in_partittr == 1);



		return [@foundings];		##td## why I cannot return $partitioner_o	->	find_the_one ????
	}

	return;
}

###########################################################################################################################################
###														SUB: Lett_Table::check_segments
###########################################################################################################################################
# Version:			151112.4
# Description:		According to the choosen kind of checks (possible checks done navigating through the four possible partitioners: (quad
#					'q' complementary to stripe 's') * (horizonal 'h' or vertical 'v') into which the letter table is divided). Loops
#					though the $dimens * $dimens partitioners, skipping the ones for which the founding is already known. For each
#					partitioner checks if the founding can only be in one unic segment. Checks the segment. If only one possibility in segm
#					is left, than is a classic founding and will have to start the process_partitioners loops. If one unic segm is
#					possible but more than one possibilities are left, then also in the complementary partitioner (respectively 'q'
#					complementary to 's' and viceversa all in the same direction) the founding is in the same segment and all the position
#					in the other segments of the comeplementary partitioner have to be set to 0. On both complementary partitioner the
#					index of the founding segment is entered in _found_segm. Continue the loop till the end. If no changes are detected,
#					then check_cohabitation is started. If changes are detected then call the process_partitioners loops. If nothing changes
#					again: call check_cohabitation. If in process_partitioners new foundings are found, then check_segments from beginning.
# Arguments:
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			
# Notes:			After the process_partitioners loop called because in the only segment only one possiblity is left, call check_segments
#					the point you left (using attribute Master_Table?::_segm_switch_index
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub check_segments
{
	my $func_descr		=	'Check the Segms. If there is only one with open possib, call sub to exclude possib from orthogonal partit.';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('$_[0] -> isa("Lett_Table")', $Standard_Checks{'is_h_or_v_1'}, '$_[2] =~/^\d{1,2}$/');
	my @argum_details	=	( # it makes definitely no sense for Ribbon_Table. But still working on it!
								['m', 'e', [$checks[0]],	'1. The object (Letter Table or subclass of it)',	[eval $checks[0]],	],
								['m', 'e', [$checks[1]],	'2. The direction (h = horizontal, v = vertical)',	[eval $checks[1]],	],
								['m', 'e', [$checks[2]],	'3. The index of the ribbon',						[eval $checks[2]],	],
							);
	
	Func_Pre_Checks( [@_], 'check_segments', [3], $func_descr, [@argum_details], 151116.2, $caller, $Trace_on_Exec );

	my $lett_table_o		=	shift;
	my $initial_direct		=	my $direct		=	shift;
	my $initial_ribbon_ix	=	my $ribbon_ix	=	shift;
	
	my $initial_quad_in_rib	=	my $quad_in_rib	=	0;
	my $letter				=	$lett_table_o	->	_letter;
	my $dimens				=	$lett_table_o	->	_dimens;
	my $master_table_o		=	$lett_table_o	->	_master_table_o;

	my $actual_not_letter_ix;
	my $max_not_letter_ix	=	$master_table_o	->	min_max_cumul_ix( '_segm_cumul_index' )->[1];	# using ids comparison [1]. with names whould have been [3]
		$max_not_letter_ix	=~ s/^\w+\.//;


		for my $delta_stripe_index (0 .. $dimens)
		{
			my $stripe_index		=	$ribbon_ix * $dimens + $delta_stripe_index;
			my $stripe_o			=	$lett_table_o	->	get_partitioner( 's', $direct, $stripe_index );
			my $found_posit_in_segm	=	$stripe_o	->	_found_posit_in_segm;
			my @segm_counter		=	();
			
			for my $quad_in_rib (0 .. $dimens - 1)
			{
				my $ones_in_segm	=	Get_The_Ones_In_List( $lett_table_o	->	get_segm_values( $stripe_o, $ribbon_ix ));
				push @segm_counter, $quad_in_rib		if ($ones_in_segm);
				
				last if ($#segm_counter > 0);
			}
			
			if ($#segm_counter	==	0)
			{
				print "for letter $letter in ribbon $ribbon_ix, Stripe $stripe_index found single segment with possib $segm_counter[0]";
			}
		}
}


###########################################################################################################################################
###														SUB: Partitioner::_found_segm
###########################################################################################################################################
# Version:			151100
# Description:		Getter and setter for _found_segm
# Arguments:		$partitioner_o, $found_segm, $found_posit_in_segm
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		_found_posit_in_segm, EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		found_segm_a_posit - ?
# Returns:			$partitioner_o	->	{_found_segm}
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub _found_segm
{
	my $func_descr		=	'Getter and setter for _found_segm';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('$_[0] -> isa("Partitioner")',	$Standard_Checks{'less_than_dimens_1'});
	my @argum_details	=	(
								[ 'm', 'e', [$checks[0]],	'1. The object (Partitioner or subclass of it)',	[eval $checks[0]],	],
								[ 'o', 'e', [$checks[1]],	'2. The index of the segment with the founding',	[eval $checks[1]],	],
							);
	
	Func_Pre_Checks( [@_], '_found_segm', [1, 2], $func_descr, [@argum_details], 151100, $caller, $Trace_on_Exec );

	my $partitioner_o	=	shift;

	if (@_)
	{
			$partitioner_o	->	{_found_segm}	=	shift;
	}

 	return	$partitioner_o	->	{_found_segm};
}

###########################################################################################################################################
###														SUB: Partitioner::_found_segm
###########################################################################################################################################
# Version:			151100
# Description:		Getter and setter for _found_posit_in_segm
# Arguments:		$partitioner_o, $found_segm, $found_posit_in_segm
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		_found_posit_in_segm, EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		found_segm_a_posit - ?
# Returns:			$partitioner_o	->	{_found_posit_in_segm}
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub _found_posit_in_segm
{
	my $func_descr		=	'Getter and setter for _found_posit_in_segm';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('$_[0] -> isa("Partitioner")',	$Standard_Checks{'less_than_dimens_1'});
	my @argum_details	=	(
								[ 'm', 'e', [$checks[0]],	'1. The object (Partitioner or subclass of it)',		[eval $checks[0]],	],
								[ 'o', 'e', [$checks[1]],	'2. The position of the founding inside the segment',	[eval $checks[1]],	],
							);

	Func_Pre_Checks( [@_], '_found_posit_in_segm', [1, 2], $func_descr, [@argum_details], 151100, $caller, $Trace_on_Exec );

	my $partitioner_o	=	shift;


	if (@_)
	{
			$partitioner_o	->	{_found_posit_in_segm}	=	shift;
	}

 	return	$partitioner_o	->	{_found_posit_in_segm};
}

###########################################################################################################################################
###														SUB: Partitioner::found_segm_a_posit
###########################################################################################################################################
# Version:			151100
# Description:		Used to populate _found_segm and _found_posit_in_segm
# Arguments:		$partitioner_o, $found_segm, $found_posit_in_segm
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		_found_segm, _found_posit_in_segm, EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		Lett_Table::eureka - ?
# Returns:			$partitioner_o	->	_found_segm, $partitioner_o	->	_found_posit_in_segm
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub found_segm_a_posit
{
	my $func_descr		=	'Used to populate _found_segm and _found_posit_in_segm';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('$_[0] -> isa("Partitioner")',	$Standard_Checks{'less_than_dimens_1'}, $Standard_Checks{'less_than_dimens_2'});
	my @argum_details	=(
							[ 'm', 'e', [$checks[0]],	'1. The object (Partitioner or subclass of it)',		[eval $checks[0]],	],
							[ 'm', 'e', [$checks[1]],	'2. The index of the segment with the founding',		[eval $checks[1]],	],
							[ 'm', 'e', [$checks[2]],	'3. The position of the founding inside the segment',	[eval $checks[2]],	],
						);

	my $partitioner_o		=	shift;
	my $found_segm			=	shift;
	my $found_posit_in_segm	=	shift;


	return [$partitioner_o	->	_found_segm( $found_segm), $partitioner_o	->	_found_posit_in_segm( $found_posit_in_segm)];
}


###########################################################################################################################################
###														SUB: Lett_Table::check_partitioners
###########################################################################################################################################
# Version:			151116.2
# Description:		Called by Master_Table::process_partitionerss, which loops through $letter, partitioner type (quad or stripe), $direct
#					and $index. It skips (by returning undef) the partitioners for which the founding is already known and the vertical
#					quads (which have the same foundings as the horizontal ones). For each partitioner checks if there is only one possible
#					position (value == 1) and calculates the coordinates of the new founding, adds [$row, $col, $letter] to @foundings.
#					This can be used as input for Master_Table::set_values
# Arguments:		$lett_table_o, $parttr_type, $direct, $index
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::Func_Checks, Stripe, Quad, _Modules::EC_Utils, _Modules::Zu
# Called subs:		_letter, _stripes, _quads, Stripe::_index, Quad::_coord,	::Func_Pre_Checks
#					Stripe::/Quad::_found_posit_in_segm, ::_found_segm, ::get_data_values, ::find_the_one, Zu::Get_The_Ones_In_List
# Called by:		?
# Returns:			[@foundings] (i.e.: lol of [$row, $col, $letter]) or undef (in case the check is useless or no founding is there)
# Notes:			called by a switch in Master_Table::process_partitioners
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub check_partitioners
{
	my $func_descr		=	'Check the partitioner. If there is only one possib., call sub to write letter and coords in the Master_Table';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks	= ('$_[0] -> isa("Lett_Table")', $Standard_Checks{'is_q_or_s_1'}, $Standard_Checks{'is_h_or_v_2'}, '$_[3] =~ /^\d{1,2}$/');
	my @argum_details	=	(
								['m', 'e', [$checks[0]],	'1. The object (Letter Table or subclass of it)',		[eval $checks[0]],	],
								['m', 'e', [$checks[1]],	'2. The kind of partitioner (q = Quad, s = Stripe)',	[eval $checks[1]],	],
								['m', 'e', [$checks[2]],	'3. The direction (h = horizontal, v = vertical)',		[eval $checks[2]],	],
								['m', 'e', [$checks[3]],	'4. The index of the partitioner',						[eval $checks[3]],	],
							);
	Func_Pre_Checks( [@_], 'check_partitioners', [4], $func_descr, [@argum_details], 151116.2, $caller, $Trace_on_Exec );
	
	my $lett_table_o	=	shift;
	my $parttr_type		=	shift;
	my $direct			=	shift;
	my $index			=	shift;

	my $master_table_o	=	$lett_table_o	->	_master_table_o;
	my $letter			=	$lett_table_o	->	_letter;

	return if ($parttr_type eq 'q' && $direct eq 'v');	# same foundings in vertical quads as in horizontal quads. skipping them


	return unless ( defined $lett_table_o	->	_stripes	&&	defined $lett_table_o	->	_quads);	##td##vuoi avere un errore o basta cosi'?

	my @foundings		=	();
	my @quads			=	@{$lett_table_o		->	_quads		->	{$direct}};
	my @stripes			=	@{$lett_table_o		->	_stripes	->	{$direct}};
	my @master_quads	=	@{$master_table_o	->	_quads		->	{$direct}};
	my @master_stripes	=	@{$master_table_o	->	_stripes	->	{$direct}};

	my @partitioners	=	($parttr_type eq 'q')	?	@quads			:	@stripes;
	my @master_parttr	=	($parttr_type eq 'q')	?	@master_quads	:	@master_stripes;

	my $partitioner_o 		=	$partitioners[$index];
	my $master_parttr_o		=	$master_parttr[$index];
	my $found_segm			=	$partitioner_o	->	_found_segm;			# only for debugging reasons
	my $found_posit_in_segm	=	$partitioner_o	->	_found_posit_in_segm;
	my $coord				=	$partitioner_o	->	_coord;					# only for debugging reasons




	return 			if (defined $found_posit_in_segm);


	my $ones_in_partittr	=	Get_The_Ones_In_List( $partitioner_o	->	get_data_values);
	if ($ones_in_partittr == 1)
	{
		push @foundings, $partitioner_o	->	find_the_one		if ($ones_in_partittr == 1);



		return [@foundings];		##td## why I cannot return $partitioner_o	->	find_the_one ????
	}

	return;
}

###########################################################################################################################################
###														SUB: Lett_Table::check_segments
###########################################################################################################################################
# Version:			151112.4
# Description:		According to the choosen kind of checks (possible checks done navigating through the four possible partitioners: (quad
#					'q' complementary to stripe 's') * (horizonal 'h' or vertical 'v') into which the letter table is divided). Loops
#					though the $dimens * $dimens partitioners, skipping the ones for which the founding is already known. For each
#					partitioner checks if the founding can only be in one unic segment. Checks the segment. If only one possibility in segm
#					is left, than is a classic founding and will have to start the process_partitioners loops. If one unic segm is
#					possible but more than one possibilities are left, then also in the complementary partitioner (respectively 'q'
#					complementary to 's' and viceversa all in the same direction) the founding is in the same segment and all the position
#					in the other segments of the comeplementary partitioner have to be set to 0. On both complementary partitioner the
#					index of the founding segment is entered in _found_segm. Continue the loop till the end. If no changes are detected,
#					then check_cohabitation is started. If changes are detected then call the process_partitioners loops. If nothing changes
#					again: call check_cohabitation. If in process_partitioners new foundings are found, then check_segments from beginning.
# Arguments:
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			
# Notes:			After the process_partitioners loop called because in the only segment only one possiblity is left, call check_segments
#					the point you left (using attribute Master_Table?::_segm_switch_index
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub check_segments
{
	my $func_descr		=	'Check the Segms. If there is only one with open possib, call sub to exclude possib from orthogonal partit.';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('$_[0] -> isa("Lett_Table")', $Standard_Checks{'is_h_or_v_1'}, '$_[2] =~/^\d{1,2}$/');
	my @argum_details	=	( # it makes definitely no sense for Ribbon_Table. But still working on it!
								['m', 'e', [$checks[0]],	'1. The object (Letter Table or subclass of it)',	[eval $checks[0]],	],
								['m', 'e', [$checks[1]],	'2. The direction (h = horizontal, v = vertical)',	[eval $checks[1]],	],
								['m', 'e', [$checks[2]],	'3. The index of the ribbon',						[eval $checks[2]],	],
							);
	
	Func_Pre_Checks( [@_], 'check_segments', [3], $func_descr, [@argum_details], 151116.2, $caller, $Trace_on_Exec );

	my $lett_table_o		=	shift;
	my $initial_direct		=	my $direct		=	shift;
	my $initial_ribbon_ix	=	my $ribbon_ix	=	shift;
	
	my $initial_quad_in_rib	=	my $quad_in_rib	=	0;
	my $letter				=	$lett_table_o	->	_letter;
	my $dimens				=	$lett_table_o	->	_dimens;
	my $master_table_o		=	$lett_table_o	->	_master_table_o;

	my $actual_not_letter_ix;
	my $max_not_letter_ix	=	$master_table_o	->	min_max_cumul_ix( '_segm_cumul_index' )->[1];	# using ids comparison [1]. with names whould have been [3]
		$max_not_letter_ix	=~ s/^\w+\.//;


		for my $delta_stripe_index (0 .. $dimens)
		{
			my $stripe_index		=	$ribbon_ix * $dimens + $delta_stripe_index;
			my $stripe_o			=	$lett_table_o	->	get_partitioner( 's', $direct, $stripe_index );
			my $found_posit_in_segm	=	$stripe_o	->	_found_posit_in_segm;
			my @segm_counter		=	();
			
			for my $quad_in_rib (0 .. $dimens - 1)
			{
				my $ones_in_segm	=	Get_The_Ones_In_List( $lett_table_o	->	get_segm_values( $stripe_o, $ribbon_ix ));
				push @segm_counter, $quad_in_rib		if ($ones_in_segm);
				
				last if ($#segm_counter > 0);
			}
			
			if ($#segm_counter	==	0)
			{
				print "for letter $letter in ribbon $ribbon_ix, Stripe $stripe_index found single segment with possib $segm_counter[0]";
			}
		}
}


###########################################################################################################################################
###														SUB: Master_Table::_list_direct
###########################################################################################################################################
# Version:			151126.1
# Description:		Getter and setter for _list_direct for the $index-th index of the attribute-array. (if $index = '@', then all
#					the attribute-array is processed.) With the optional argument ia a setter. Without is a getter
# Arguments:		$master_table_o, $index, optionally $master_table_o	->	{_list_direct}
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			$master_table_o	->	{_list_direct} -> [$index]	or (if $index =='@') $master_table_o	->	{_list_direct}
# Notes:			Used to remember which partitioner was actually processed as a relevant one was found
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub _list_direct
{
	my @valid_choices	=	( 0, 1, '@');	
	my $func_descr		=	'Getter and setter for the elements of _list_direct';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('ref $_[0] eq "Master_Table"', $Standard_Checks{'is_a_valid_chioce_1'}, 'ref $_[2] eq "ARRAY"');
	my @argum_details	=	
	(
		['m', 'e',	[$checks[0]],	'1. The Master_Table object',											[eval $checks[0]],	],
		['m', 'e',	[$checks[1]],	'2. Index in the attribute-array to get/set',							[eval $checks[1]],	],
		['o', 'e',	[$checks[2]],	'3. New value for the attribute-array or for one of its indexes',		[eval $checks[2]],	],
	);

	Func_Pre_Checks( [@_], '_list_direct', [2, 3], $func_descr, [@argum_details], 151126.1, $caller, $Trace_on_Exec );

	my $master_table_o	=	shift;
	my $index			=	shift;

	if ($index =~ /\d+/)
	{
		if (@_)
		{
			$master_table_o	->	{_list_direct}	->	[$index]	=	shift;	##td##checks
		}

		return $master_table_o	->	{_list_direct}	->	[$index];
	}
	else
	{
		if (@_)
		{
			$master_table_o	->	{_list_direct}	=	shift;
		}

		return $master_table_o	->	{_list_direct}
	}
}

###########################################################################################################################################
###														SUB: Master_Table::_list_parttr_type
###########################################################################################################################################
# Version:			151126.1
# Description:		Getter and setter for _list_parttr_type for the $index-th index of the attribute-array. (if $index = '@', then all
#					the attribute-array is processed.) With the optional argument ia a setter. Without is a getter
# Arguments:		$master_table_o, $index, optionally $master_table_o	->	{_list_parttr_type}
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			$master_table_o	->	{_list_parttr_type} -> [$index]	or (if $index =='@') $master_table_o	->	{_list_parttr_type}
# Notes:			Used to remember which partitioner was actually processed as a relevant one was found
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub _list_parttr_type
{
	my @valid_choices	=	( 0, 1, '@');	
	my $func_descr		=	'Getter and setter for the elements of _list_parttr_type';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('ref $_[0] eq "Master_Table"', $Standard_Checks{'is_a_valid_chioce_1'}, 'ref $_[2] eq "ARRAY"');
	my @argum_details	=	
	(
		['m', 'e',	[$checks[0]],	'1. The Master_Table object',											[eval $checks[0]],	],
		['m', 'e',	[$checks[1]],	'2. Index in the attribute-array to get/set',							[eval $checks[1]],	],
		['o', 'e',	[$checks[2]],	'3. New value for the attribute-array or for one of its indexes',		[eval $checks[2]],	],
	);

	Func_Pre_Checks( [@_], '_list_parttr_type', [2, 3], $func_descr, [@argum_details], 151126.1, $caller, $Trace_on_Exec );

	my $master_table_o	=	shift;
	my $index			=	shift;

	if ($index =~ /\d+/)
	{
		if (@_)
		{
			$master_table_o	->	{_list_parttr_type}	->	[$index]	=	shift;	##td##checks
		}

		return $master_table_o	->	{_list_parttr_type}	->	[$index];
	}
	else
	{
		if (@_)
		{
			$master_table_o	->	{_list_parttr_type}	=	shift;
		}

		return $master_table_o	->	{_list_parttr_type}
	}
}


###########################################################################################################################################
###														SUB: Master_Table::compile_switch_hashes
###########################################################################################################################################
# Version:			151126.2
# Description:		From a list of valid values creates a list of hashes (k: natural number -> v: possible value)
# Arguments:		$master_table_o, $name_cumul_ix, $valid_values_lol (*optional), $new_valid_vals_of_ix (*opt.), $posit_in_index (*opt.)
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		initialz_lett_tables - ?
# Returns:			$master_table_o	->	$name_cumul_ix( 2 )		
#					(i.e. The compiled hash K: indexes	=>	V: one of the valid indexes for the segment of cumulated index)
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub compile_switch_hashes
{
	my $func_descr		=	'Initialize the list of valid values for the cumulated index';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('ref $_[0] eq "Master_Table"', $Standard_Checks{'name_of_cumul_ix_1'}, 'ref $_[2] eq "ARRAY"',
																							'ref $_[3] eq "ARRAY"', '$_[4] =~ /^\d+$/');
	my @argum_details	=	
	(
		['m', 'e',	[$checks[0]],	'1. The Master_Table object',													[eval $checks[0]],	],
		['m', 'e',	[$checks[1]],	'2. The cumulated index attribute name',										[eval $checks[1]],	],
		['o', 'e',	[$checks[2]],	'3. The list of all the valid values lists for the single indexes',				[eval $checks[2]],	],
		['o', 'e',	[$checks[3]],	'4. The new valid values list for one single index',							[eval $checks[3]],	],
		['o', 'e',	[$checks[4]],	'5. The position in the cumulated index of the index with modifies values',		[eval $checks[4]],	],
	);

	Func_Pre_Checks( [@_], 'compile_switch_hashes', [3, 5], $func_descr, [@argum_details], 151126.2, $caller, $Trace_on_Exec );

	my $master_table_o			=	shift;
	my $name_cumul_ix			=	shift;
	my $valid_values_lol		=	shift;
	my $new_valid_vals_of_ix	=	shift;
	my $posit_in_index			=	shift;

	my $parsed_values_lol	=	$master_table_o	->	parse_valid_values( $valid_values_lol );


	if ($valid_values_lol)
	{
		$master_table_o	->	$name_cumul_ix( 1, $parsed_values_lol);
	}


	my @list_of_hashes	=	();

	for (my $posit = 0;	$posit <= $#$parsed_values_lol;	$posit++)
	{
		for (my $ix_in_posit = 0;	$ix_in_posit <= $#{$parsed_values_lol	->	[$posit]};	$ix_in_posit++)
		{
			$list_of_hashes [$posit]	->	{$ix_in_posit}	=	$parsed_values_lol	->	[$posit]	->	[$ix_in_posit];

		}
	}

	my $cumulated_index	=	$master_table_o	->	$name_cumul_ix( '@');

	$master_table_o	->	$name_cumul_ix( 2, [@list_of_hashes] );

	return $master_table_o	->	$name_cumul_ix( 2 );
}

###########################################################################################################################################
###														SUB: Ribbon::get_data_values
###########################################################################################################################################
# Version:			151231.1
# Description:		Getter for the data values corresponding to the calling Ribbon_Table
# Arguments:		$ribbon_table_o
# Glob vars used:	$Zu::Trace_on_Exec
# Used modules:		Table, _Modules::Func_Checks, _Modules::Zu
# Called subs:		_direct, _ribbon_ix, $letter_table_o,	Table::_dimens, Table::get_data_values,	Func_Checks::Func_Pre_Checks
# Called by:		process_last_stripe
# Returns:			[@values]
# Notes:			-
# Assumptions:		-
# Nice to have:		consdider if to offer coordinates as optional (do you ever need to get all the ribbon??
###########################################################################################################################################

sub get_data_vals_r_cell
{
	my $func_descr		=	'Getter for the data values corresponding to the calling Ribbon_Table';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('ref $_[0] eq "Ribbon_Table"', $Standard_Checks{'less_than_dimens_1'}, $Standard_Checks{'less_than_dimens_2'});
	my @argum_details	=	(
								['m', 'e', [$checks[0]], '1. The Ribbon_Table object',			[eval $checks[0]]	],
								['m', 'e', [$checks[1]], '2. The row in the Ribbon_Table',		[eval $checks[1]]	],
								['m', 'e', [$checks[2]], '3. The column in the Ribbon_Table',	[eval $checks[2]]	],
							);

	Func_Pre_Checks( [@_], 'get_data_values', [3], $func_descr, [@argum_details], 151231.1, $caller, $Trace_on_Exec );
	
	my $ribbon_table_o	=	shift;
	my $ribbon_row		=	shift;
	my $ribbon_col		=	shift;
	
	my $dimens				=	$ribbon_table_o	->	_dimens;
	my $direct				=	$ribbon_table_o	->	_direct;
	my $ribbon_ix			=	$ribbon_table_o	->	_ribbon_ix;
	my $letter_table_o		=	$ribbon_table_o	->	_lett_table_o;

	my %direct_vs_coord		=	(	
									'h'		=>		[$dimens * $ribbon_ix	+ $ribbon_row,		$dimens * $ribbon_col					],		
									'v'		=>		[$dimens * $ribbon_row,						$dimens * $ribbon_ix	+	$ribbon_col	],	
								);
								
	my %dir_vs_delta_coord	=	(	'h'		=>		[$dimens -1, 0]		,		'v'		=>		[0, $dimens -1]		);
	
	$letter_table_o	->	get_data_values( $direct, $direct_vs_coord{$direct}, $dir_vs_delta_coord{$direct} );
}

# recompact again get_and_set_data_table???
sub set_data_values_rib
{
	my $func_descr		=	'Setter for the data values corresponding to the calling Ribbon_Table';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('ref $_[0] eq "Ribbon_Table"', '$_[4] =~ /^[\*\w]{1,2}$/');
	my @argum_details	=	(
								['m', 'e', [$checks[0]], '1. The Ribbon_Table object',		[eval $checks[0]]	],
								['m', 'e', [$checks[1]], '2. The value(s) to assign',		[eval $checks[1]]	],
							);

	Func_Pre_Checks( [@_], 'set_data_values_rib', [2], $func_descr, [@argum_details], 151230.1, $caller, $Trace_on_Exec );
	
	my $ribbon_table_o	=	shift;
	my $new_value		=	shift;
	
	my $dimens				=	$ribbon_table_o	->	_dimens;
	my $direct				=	$ribbon_table_o	->	_direct;
	my $ribbon_ix			=	$ribbon_table_o	->	_ribbon_ix;
	my $letter_table_o		=	$ribbon_table_o	->	_lett_table_o;

	my %direct_vs_coord		=	(	'h'		=>		[0, $ribbon_ix]		,		'v'		=>		[$ribbon_ix, 0]		);
	my %dir_vs_delta_coord	=	(	'h'		=>		[$dimens -1, 0]		,		'v'		=>		[0, $dimens -1]		);
	
	$letter_table_o	->	set_data_values( $direct_vs_coord{$direct}, $dir_vs_delta_coord{$direct}, $new_value);
}

###########################################################################################################################################
###														SUB: Master_Table::delete_letter
###########################################################################################################################################
# Version:			151125.3
# Description:		Delete a letter from _ck_prtt_letter_Xoo
# Arguments:		$master_table_o, $letter_to_del
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		_ck_prtt_letter_Xoo, EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			$master_table_o	->	_ck_prtt_letter_Xoo		 (i.e. the new list of letter)
# Notes:			Used when all the foundings have been found in the corrisponding Lett_Table. I will have no longer to loop over it
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub delete_letter
{
	my $func_descr		=	'Delete a completd letter from cumulated indexes';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('ref $_[0] eq "Master_Table"', $Standard_Checks{'is_a_letter_1'});
	my @argum_details	=	(
								['m', 'e', [$checks[0]],	'1. The Master_Table object',		[eval $checks[0]],	],
								['m', 'e', [$checks[1]],	'2. The letter to be deleted',		[eval $checks[1]],	],
							);

	Func_Pre_Checks( [@_], 'delete_letter', [2], $func_descr, [@argum_details], 151125.3, $caller, $Trace_on_Exec );

	my $master_table_o		=	shift;
	my $letter_to_del		=	shift;
	
	my $list_letters		=	$master_table_o	->	_ck_prtt_letter_Xoo;

	
	my @new_list_letter;

	for (my $counter = 0;	$counter <= $#$list_letters;	$counter++)
	{
		push @new_list_letter,  $list_letters	->	[$counter]		unless ($list_letters	->	[$counter] eq $letter_to_del);
	}

	return $master_table_o	->	_ck_prtt_letter_Xoo( '+', [@new_list_letter] );
}


###########################################################################################################################################
###														SUB: Master_Table::get_cumul_index
###########################################################################################################################################
# Version:			151124.2
# Description:		It takes as input the name of the cumulated index attribute. According to the valus of $desired_return returns the id
#					of the cumulated index (e.g. 6.1.1.5), the values (e.g. G.s.v.5) and the list of the values (e.g. (G s v 5))
# Arguments:		$master_table_o, $name_cumul_ix, $desired_return,
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::Func_Checks, Carp, _Modules::Zu
# Called subs:		$name_cumul_ix (e.g. _parttr_cumul_index, _segm_cumul_index), Carp::confess, 	::Func_Pre_Checks
# Called by:		?
# Returns:			[@list_values_cumul_ix]
# Notes:			-
# Assumptions:		-
# Nice to have:		checks: $name_cumul_ix must be an attribute of Master_Table and must have the cumul_index structure, getter and setter
###########################################################################################################################################

sub get_cumul_index
{
	my @valid_choices	=	qw( id values list );
	my $func_descr		=	'Get the desired form of the cumulated indexes: id, values or list of values';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			= ('ref $_[0] eq "Master_Table"', 1, $Standard_Checks{'is_a_valid_chioce_2'});
	my @argum_details	=	
	(
		['m', 'e', [$checks[0]],	'1. The Master_Table object',										[eval $checks[0]],	],
		['m', 'e', [$checks[1]],	'2. The cumulated index attribute name',							[eval $checks[1]],	],
		['o', 'e', [$checks[2]],	'3. Desired return type. Valid choices are: id, values or list',	[eval $checks[2]],	],
	);

	Func_Pre_Checks( [@_], 'get_cumul_index', [2, 3], $func_descr, [@argum_details], 151124.2, $caller, $Trace_on_Exec );

	my $master_table_o	=	shift;
	my $name_cumul_ix	=	shift;
	my $desired_return	=	shift	||	'values';

	confess "Not existing attribute $name_cumul_ix in Master_Table" unless (exists  $master_table_o ->	{$name_cumul_ix});

	my $id_cumul_index			=	$master_table_o	->	$name_cumul_ix( 0 );
	my $id_vs_vals_in_switch	=	$master_table_o	->	$name_cumul_ix( 2 );



	my @list_id_cumul_ix	=	split /\./, $id_cumul_index;
	my $values_cumul_ix		=	'';

	# Getting the right name of the cumul indexes
	for (my $switch_posit = 0;	$switch_posit <= $#list_id_cumul_ix;	$switch_posit++)
	{
		my $id_switch_index	=	$list_id_cumul_ix[$switch_posit];
		$values_cumul_ix	.=	$id_vs_vals_in_switch	->	[$switch_posit] ->	{$id_switch_index} . ".";
	}

	$values_cumul_ix	=	substr $values_cumul_ix, 0, -1;
	my @list_values_cumul_ix	=	split /\./, $values_cumul_ix;



	if ($desired_return eq 'id')
	{
		return $id_cumul_index;
	}
	elsif ($desired_return eq 'values')
	{
		return $values_cumul_ix;
	}
	if ($desired_return eq 'list')
	{
		return [@list_values_cumul_ix];
	}
}

###########################################################################################################################################
###														SUB: Master_Table::_ck_prtt_mt_Xoo_key
###########################################################################################################################################
# Version:			160104.3
# Description:		Getter and increaser for _ck_prtt_mt_Xoo_key, the partitioner-cumulated-key, Master_Table part.
#					The action to execute is determined by the second argument: 
#					id = get the key id, value = get the value,
# set_value= set the value '+' => increaser
# what to do with the rest of the cumulated key? get? increase?
# save the maximum here?

# Arguments:		$master_table_o, $action_determiner
# Glob vars used:	$Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		_ck_prtt_letter_Xoo (adressed as $Xoo_letter_vals_sub), EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		cumulated_key (adressed as $name{'Xoo_master_key'}) - ?
# Returns:			$choice_vs_action{$action_determiner}		(i.e. key_id or value, according to the value of $action_determiner
# Notes:			Used for Master_Table to remember where exactly I was looping (which letter was being processed)

# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub _ck_prtt_mt_Xoo_key
{
	my @valid_choices	=	qw(get_id get_value increase);
	my $func_name		=	'_ck_prtt_mt_Xoo_key';
	my $func_descr		=	'Getter and increaser for _ck_prtt_mt_Xoo_key, the partitioner-cumulated-key, Master_Table part';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('ref $_[0] eq "Master_Table"', 'Are_Elems_Of( $_[1], [@valid_choices] )' );
	my @argum_details	=
	(
		['m', 'e',	[$checks[0]], '1. The Master_Table object',												[eval $checks[0]],	],
		['m', 'e',	[$checks[1]], '2. Action determiner: "id" = get the key id, "value" = get the value, 
															"increase" = increase the cumulated key',	[eval $checks[1]],	],
	);
							
	Func_Pre_Checks( [@_], $func_name, [3], $func_descr, [@argum_details], 160104.3, $caller, $Trace_on_Exec );

	my $master_table_o		=	shift;
	my $action_determiner	=	shift;
	
	my $current_key_id_Xoo	=	$master_table_o	->	{$func_name};
	my $current_value_Xoo	=	$master_table_o	->	$Xoo_letter_vals_sub( 'get_value', $current_key_Xoo );
	my $Xoo_letter_vals_sub=	'_ck_prtt_letter_Xoo';
	
	my %choice_vs_action	=	(
									'get_id'		=>	$current_key_id_Xoo,
									'get_value'		=>	$current_value_Xoo
								);

	return $choice_vs_action{$action_determiner} if (exists $choice_vs_action{$action_determiner});
	
###########################################################################################################################################
###														SUB: Cumul_Key::new
###########################################################################################################################################
# Version:			160105.1
# Description:		Creator for new Cumul_Key

# Arguments:		$invocant, $coord, $direct, $list_segms, $table_o
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		_table_o, Table::_dimens, EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		Table::initialz_partitionrs
# Returns:			$self (the new Cumul_Key object)
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub new
{
	my $func_descr		=	'Creator for new Cumul_Key';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];

	
	# Func_Pre_Checks( [@_], 'new', [4], $func_descr, [@argum_details], 151217.1, $caller, $Trace_on_Exec );
	
	my $invocant			=	shift;
	my $kind				=	shift;			# possibilities: 'prtt' or 'rib'
	my $cumul_key			=	[0, 0, 0];
	my $val_vals_contnr_0	=	shift;
	my $val_vals_contnr_1	=	shift;
	my $val_vals_contnr_2	=	shift;
	my $master_table_o		=	shift;
	
	my $class			=	ref( $invocant) || $invocant;

	my $self			=
	{
		_kind				=>	$kind,
		_cumul_key			=>	$cumul_key,
		_val_vals_contnr_0	=>	$val_vals_contnr_0,
		_val_vals_contnr_1	=>	$val_vals_contnr_1,
		_val_vals_contnr_2	=>	$val_vals_contnr_2,
		_master_table_o		=>	$master_table_o,
	};

 	return bless $self, $class;
}


###########################################################################################################################################
###														SUB: Master_Table::parse_valid_values
###########################################################################################################################################
# Version:			151124.1
# Description:		Parse the list of valid values of the attribute for cumulated index $name_cumul_ix to substitute the name of lists with
#					their content. Polimorfism: as input accepts cumulate index attribute names (which second element ([1]) stores the
#					attribute's list of valid values) or the list itself of valid values.
# Arguments:		$master_table_o, $input_unparsed_vals
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::Func_Checks, _Modules::Zu
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			[@parsed_valid_vals]
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub parse_valid_values
{
	my $func_descr		=	'Parse one input list of valid values to replace attribute names with its list content';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('ref $_[0] eq "Master_Table"', $Standard_Checks{'name_of_cumul_ix_1'} .' || ref $_[1] eq "ARRAY"');
	my @argum_details	=
	(
		['m', 'e', [$checks[0]], '1. The Master_Table object',														[eval $checks[0]],	],
		['m', 'e', [$checks[1]], '2. The name of the cumulated index attribute or the list of valid values arrays',	[eval $checks[1]],	],
	);

	Func_Pre_Checks( [@_], 'parse_valid_values', [2], $func_descr, [@argum_details], 151124.1, $caller, $Trace_on_Exec );
	
	my $master_table_o		=	shift;
	my $input_unparsed_vals	=	shift;
	
	my $unparsed_valid_vals	=
		(ref $input_unparsed_vals ne 'ARRAY' && exists  $master_table_o ->	{$input_unparsed_vals})	?
																							$master_table_o	->	$input_unparsed_vals ( 1 )
																						:
																							$input_unparsed_vals;
	my @parsed_valid_vals	=	();

	for (my $posit = 0;	$posit <= $#$unparsed_valid_vals;	$posit++)
	{
		my $values		=	$unparsed_valid_vals->[$posit];
		my $nth_values	=
						(ref $values ne 'ARRAY' && exists  $master_table_o ->	{$values})		?
																								$master_table_o	->	$values ( 0 )
																							:
																								$values;
		push @parsed_valid_vals, $nth_values;
	}

	return [@parsed_valid_vals];
}

###########################################################################################################################################
###														SUB: Master_Table::increase_cumul_index
###########################################################################################################################################
# Version:			151125.2
# Description:		...Get the index, its possible values and the list of the switch hashes from the attribute given as argument. It increase
#					each fragment of the cumulated index circularly, starting from the last one. If the index has still an allowed value
#					(does not exceed the maximum possible) then is just increased and I'm done. Otherwise, after the last element in one
#					fragment, the current one will be reset to 0 and the next fragment will be incrased of one. (e.g. after 099 comes 100).
#					After the last index I will return undef (So checking the return, I can make sure if I finished the loop.
# Arguments:		$master_table_o, $name_cumul_ix
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		min_max_cumul_ix, $name_cumul_ix (e.g. _parttr_cumul_index, _segm_cumul_index),
#					Func_Checks::Func_Pre_Checks, Func_Checks::Debu
# Called by:		?
# Returns:			$master_table_o	->	$name_cumul_ix(0, $new_id_cumul_ix) (i.e.: id.id.id.id)
# Notes:			-
# Assumptions:		-
# Nice to have:		Check what is the better return: id, values, list of values or if you need an argument $desired_return
###########################################################################################################################################

sub increase_cumul_index
{
	my $func_descr		=	'Increase cumulated indexes circularly';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('ref $_[0] eq "Master_Table"', $Standard_Checks{'name_of_cumul_ix_1'});
	my @argum_details	=	(
								['m', 'e', [$checks[0]],	'1. The Master_Table object',				[eval $checks[0]],	],
								['m', 'e', [$checks[1]],	'2. The cumulated index attribute name',	[eval $checks[1]],	],
							);

	Func_Pre_Checks( [@_], 'increase_cumul_index', [2], $func_descr, [@argum_details], 151125.2, $caller, $Trace_on_Exec );

	my $master_table_o	=	shift;
	my $name_cumul_ix	=	shift;

	my $id_cumul_index			=	$master_table_o	->	$name_cumul_ix( 0 );

	my ($min_id_cumul_ix, $max_id_cumul_ix, undef, undef)	=	@{$master_table_o	->	min_max_cumul_ix( $name_cumul_ix )};

	my @list_id_cumul_ix		=	split /\./, $id_cumul_index;
	my @list_max_id_cumul_ix	=	split /\./, $max_id_cumul_ix;
	my $need_processing			=	1;

	# I start from the last index (loop variable is $switch_posit). Increase index of 1. Check if the index exceed the maximum allowed in
	# that position. If so, then the current index have to be set to zero and the one of the previous position position have to be
	# increased of one. (checks again if the previous index exceed the maximum. again and again, till no more position are left. Whis is
	# the case if the loop variable equals the possible positions (=dimension of the arrays @list_id_cumul_ix). If this is the case, all
	# indexes have to be set to zero and start again.

	for (my $switch_posit = $#list_id_cumul_ix;	$switch_posit >= 0;	$switch_posit--)
	{
		$list_id_cumul_ix[$switch_posit]++;
		if ($list_id_cumul_ix[$switch_posit] <= $list_max_id_cumul_ix[$switch_posit])	# eureka: I got what I need. Exiting the loop
		{
			$need_processing--;
			last;
		}
		else
		{
			$list_id_cumul_ix[$switch_posit]	=	0;
		}
	}

	my $new_id_cumul_ix	=	join '.', @list_id_cumul_ix;


	return $master_table_o	->	$name_cumul_ix(0, $new_id_cumul_ix);
}

###########################################################################################################################################
###														SUB: Master_Table::min_max_cumul_ix
###########################################################################################################################################
# Version:			151123.2
# Description:		Given the name of a cumulated index attribute or a list of list, it returns of the cumulated index respectively:
#					[0] the minimum id (all zeros), [1] the maximum id, [2] the minimum name and [3] the maximum name
# Arguments:		$master_table_o, $name_cumul_ix
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::Func_Checks, _Modules::Zu
# Called subs:		parse_valid_values, Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			[$min_id_cumul_ix, $max_id_cumul_ix, $min_name_cumul_ix, $max_name_cumul_ix]
# Notes:			-
# Assumptions:		-
# Nice to have:		checks: same dimension in $cumulated_index and @list_switch_values
###########################################################################################################################################

sub min_max_cumul_ix
{
	my $func_descr		=	'Get the maximum cumulated index of the cumulated index attribute or of one list of list of valid values';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @checks			=	('ref $_[0] eq "Master_Table"', $Standard_Checks{'name_of_cumul_ix_1'});
	my @argum_details	=	(
								['m', 'e', [$checks[0]],	'1. The Master_Table object',				[eval $checks[0]],	],
								['m', 'e', [$checks[1]],	'2. The cumulated index attribute name',	[eval $checks[1]],	],
							);

	Func_Pre_Checks( [@_], 'min_max_cumul_ix', [2], $func_descr, [@argum_details], 151123.2, $caller, $Trace_on_Exec );

	my $master_table_o		=	shift;
	my $name_cumul_ix		=	shift;
	
	my $parsed_valid_vals	=	$master_table_o -> parse_valid_values ($name_cumul_ix);
	my $min_name_cumul_ix	=	my $max_name_cumul_ix	=	my $max_id_cumul_ix	=	'';

	for my $current_values (@$parsed_valid_vals)
	{
		$min_name_cumul_ix	.=	$current_values -> [0]					. '.';
		$max_name_cumul_ix	.=	$current_values -> [$#$current_values]	. '.';
		$max_id_cumul_ix	.=	$#$current_values						. '.';
	}

	$min_name_cumul_ix	=	substr $min_name_cumul_ix,	0, -1;
	$max_name_cumul_ix	=	substr $max_name_cumul_ix,	0, -1;
	$max_id_cumul_ix	=	substr $max_id_cumul_ix,	0, -1;

	my $min_id_cumul_ix	=	$min_name_cumul_ix;
		$min_id_cumul_ix	=~	s/[^.]+/0/g;


	return [$min_id_cumul_ix, $max_id_cumul_ix, $min_name_cumul_ix, $max_name_cumul_ix];
}


###########################################################################################################################################
###														SUB: 
###########################################################################################################################################
# Version:			151200
# Description:		
# Arguments:		
# Glob vars used:	%Zu::Standard_Checks, $Zu::Trace_on_Exec
# Used modules:		_Modules::EC_Utils, _Modules::Func_Checks, _Modules::Zu
# Called subs:		EC_Utils::Are_Elems_Of, Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			none
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################