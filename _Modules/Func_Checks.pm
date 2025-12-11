#!/usr/bin/perl -w

###########################################################################################################################################
# File:	Func_Checks.pm
#
my $Version	=	150401.1	;
#
# History:
# Version	Date		Name			Comment
# 150401.1	01.04.15	E. Cammi		Initial version
# 151211.1	11.12.15	E. Cammi		Refactoring: using eval to know if the condition is satisfied or not
#
###########################################################################################################################################
# Assumptions:
#
# Checked functions have no more than twelve arguments. If this will no longer be the case, catch it or extend %Numbers
###########################################################################################################################################
# Notes:
#
# Check #lol or *ARRAY@%@ or *HASH@%@
# Not a defined number of arguments but a range, example $#_> 0 for EC_Utils::Find_Common_Elements and EC_Utils::Check_Key_Existence
# 083	add check defined ref $arg
###########################################################################################################################################

package _Modules::Func_Checks;

our %EXPORT_TAGS=
(
	check_utils			=>	[qw(	%Numbers	Func_Pre_Checks		Debu	$Trace_on_Exec		Pr_Stru	)],
);

@ISA 			=	qw(Exporter);

Exporter::export_tags('check_utils');

use strict;
use Carp;
use _Modules::EC_Utils;

our $Trace_on_Exec	=	0;		# Debug Level for Func_Pre_Checks
our $Hyphens		=	'-' x 96;
our $Warning		=	"\n$Hyphens\n\nWARNING";
our $Error			=	"\n$Hyphens\n\nERROR";


$\					=	"\n";				# $ORS	OUTPUT_RECORD_SEPARATOR
$"					=	"\t";				# $LIST_SEPARATOR
$,					=	"\t";				# $OFS	OUTPUT_FIELD_SEPARATOR

our %Numbers	=	(
						0	=>	['zero','zeroth'],	1	=>	['one','first'],	2	=>	['two','second'],	3	=>	['three','third'],
						4	=>	['four','forth'],	5	=>	['five','fifth'],	6	=>	['six','sixth'],	7	=>	['seven','seventh'],
						8	=>	['eight','eigth'],	9	=>	['nine','nineth'],	10	=>	['ten','tenth'],	11	=>	['eleven','eleventh'],
						12	=>	['twelve','twelth'],							13	=>	['thirteen','thirteenth']
					);

our %Ordinal_Suffix	=	(	1	=>	'st',		2	=>	'nd',		3	=>	'rd',	);					
###########################################################################################################################################
###														SUB: Func_Pre_Checks
###########################################################################################################################################
# Version:			151130.2
# Description:		It's launched before a subrutine is executed. It goes though the $given_args_lol (argum. of the sub to be checked) 
#					and for each given argument executes the checks defined in $lol_arg_decript. By each check failure, it throws an error
#					according to the value defined by $criticality. Manadatory arguments have to be defined.
# Arguments:		$given_args_lol, $name_of_sub, $lecit_args_numb_lol, $func_descr, $lol_arg_decript, $func_version, $caller_function
#					where @$lol_arg_decript	= (	[$mandat.[0], $critic.[1], $condition[2], $arg_descr[3], $eval_value[4]] #for argum.[0]#,
#												[$mandat.[0], $critic.[1], $condition[2], $arg_descr[3], $eval_value[4]] #for argum.[1]#,
#												[...]#for argum.[2]#	, ...)
# Glob vars used:	$Error, $Warning, $Hyphens, %Numbers
# Used modules:		Carp
# Called subs:		_usage, _add_to_log, _perform_checks, Array_To_String, Carp::confess
# Called by:		?
# Returns:			none
# Notes:			-
# Assumptions:		-
# Nice to have:		Recursion check for deep structures / Debug level to get only $caller_string and given arguemnts / better print of args
###########################################################################################################################################
sub Func_Pre_Checks
{
	#		$_[0],			$_[1],			$_[2]	$_[3]		$_[4]			$_[5]			$_[6]			$_[7]			$_[8]
	my ($given_args_lol, $name_of_sub, $lecit_args_numb_lol, $func_descr, $lol_arg_decript, $func_version, $caller_function, $debug_level)
			=	@_;
	
	my $called_function	=	[caller]	->	[0] . " " . [caller]	->	[2];
	my $caller_string	=	"\n\n$Hyphens\n$Hyphens\n\n\t\tFUNCTION: $name_of_sub, $called_function called by $caller_function\n\n$Hyphens\n\n";
	my $error_message	=	my $check_type	=	my $specific_message	=	'';
	my $Debug_Level		=	1;

	# Block for Trace Logging
	# {
		# my $trace_log_string=	"\n\n$Hyphens\n$Hyphens\n\nFUNCTION: $name_of_sub, $called_function called by $caller_function\n\n";
		# print $trace_log_string;
		# STS($given_args_lol);
		# print "\n\n$Hyphens\n\n";
	# }
	
	confess "$Error$caller_string\nThe first argument of Func_Pre_Checks($_[0]) must be the list of given arguments!\n\n" unless (ref $_[0] eq 'ARRAY');
	confess "$Error$caller_string\nThe third argument of Func_Pre_Checks($_[2]) must be the list of the lecit number of arguments!\n\n"
		unless (ref $_[2] eq 'ARRAY');
	confess "$Error$caller_string\nThe fifth argument of Func_Pre_Checks($_[4]) must be the argument matrix!\n\n" unless (ref $_[4] eq 'ARRAY');
	warn "$Warning$caller_string\nFunc_Pre_Checks expects six arguments:\n1. The list of given arguments\n2. The name of the subroutine\n".
		"3. The list of the lecit number of arguments\n4. The description of the subroutine\n5. The list of arguments with their ".
		"descriptions and checks to be applied\n6. The version\n7. The caller function\n8. The debug level\n\n" unless ($#_ == 7);

	# @lol_arg_decript CAHNGED!!! was ([$mandat.[0], $descr.[1]] #for argum.[0]#, [$mandat.[0], $descr.[1]] #for argum.[1], [...] #for argum.[2], ...)
	# now:  $mandat.[0], $critic.[1], $condition[2], $arg_descr[3], $eval_value[4]
	
	my $usage				=	_usage($name_of_sub, $func_descr, $lol_arg_decript, $func_version);
		# Make list of lists also readable
	my $given_args_to_string=	_Modules::EC_Utils::Struct_To_String( $given_args_lol );
# print $given_args_to_string;
								
	# CHECK 'wrong_numb_args: is the number of given arguments the correct one?
	unless (_Modules::EC_Utils::Are_Elems_Of( scalar @$given_args_lol, [@$lecit_args_numb_lol]))
	{
		my $first_no_of_argums	=	 shift @$lecit_args_numb_lol;
		my $string_lecit_argums	=	$Numbers{$first_no_of_argums}->[0];

		for my $further_no_of_argums	(@$lecit_args_numb_lol)
		{
			$string_lecit_argums	.=		" or $Numbers{$further_no_of_argums}->[0]";
		}

		if (@$lecit_args_numb_lol)
		{
			$string_lecit_argums	.=	" (between $first_no_of_argums and " . $lecit_args_numb_lol -> [$#$lecit_args_numb_lol] . ") arguments";
		}
		else
		{
			$string_lecit_argums	.=	" ( $first_no_of_argums ) argument";
			$string_lecit_argums	.=	"s"	unless	($first_no_of_argums == 1);
		}

		my $numb_given_args_lol	=	scalar @$given_args_lol;
		$specific_message	=	"Given $Numbers{$numb_given_args_lol}->[0] ( $numb_given_args_lol ). Expecting $string_lecit_argums.";
		_add_to_log( $error_message, 'w', 'wrong_numb_args', undef, $specific_message, 0 );
	}		

	# Navigating through the given arguments and checking them one after the other
	for (my $index =0;	$index <= $#$lol_arg_decript;	$index++)
	{
		my $argum_values_aref	=	$lol_arg_decript	->	[$index];
		my $argument			=	$given_args_lol		->	[$index];
		_perform_checks($name_of_sub, $argum_values_aref, $argument, $index, $error_message);
		
		if ($error_message || $debug_level)
		{
			my $output	=	"$caller_string$error_message$usage\nList of given arguments:\n$given_args_to_string\n\n$Hyphens\n$Hyphens\n\n";
			print $output;
		}
	}
}

###########################################################################################################################################
###														SUB: _perform_checks
###########################################################################################################################################
# Version:			151201.1
# Description:		Called by Func_Pre_Checks to loof an all $given_args_lol (arguments of the sub to be checked) and to perform all
#					defined checks on them and specified in the relative element of $lol_arg_decript. By each check failure, it throws a
#					message according to the value defined by $criticality. Manadatory arguments have to be defined.
# Arguments:		$name_of_sub, $argum_values_aref, $argument, $index, $error_message
#					where @$lol_arg_decript	= (	[$mandat.[0], $critic.[1], $condition[2], $arg_descr[3], $eval_value[4]] #for argum.[0]#,
#												[$mandat.[0], $critic.[1], $condition[2], $arg_descr[3], $eval_value[4]] #for argum.[1]#,
#												[...]#for argum.[2]#	, ...)
# Glob vars used:	$Warning, %Numbers
# Used modules:		_Modules::EC_Utils
# Called subs:		_usage, _add_to_log, Carp::confess, EC_Utils::Are_Elems_Of, numerically
# Called by:		?
# Returns:			none
# Notes:			possible checks:
#					are all mandatory arguments given?									$check_type: 'missing_mandatory'
#					Is the given number of arguments in @$lecit_args_numb_lol?			$check_type: 'wrong_numb_args'
#					Is the given condition (i.e. $lol_arg_decript->[x]->[3] satisfied?	$check_type: 'condition_false'
# Assumptions:		-
# Nice to have:		Recursion check for deep structures / Debug level to get only $caller_string and given arguemnts / better print of args
###########################################################################################################################################

sub _perform_checks
{

	#	$_[0],			$_[1],				$_[2]	$_[3]		$_[4]
	my ($name_of_sub, $argum_values_aref, $argument, $index, $error_message)	=	@_;

	my ($mandatority, $criticality, $checks_aref, $description, $eval_values_aref)	=	@$argum_values_aref;

	my $the_nth_arg = "\nThe ".$Numbers{$index+1}->[1]." argument of $name_of_sub:\n\n\t"._Modules::EC_Utils::Struct_To_String($argument).' ';

	# CHECK 'wrong_descr_array: Has the first element of the argument-description-array one of the allowed values? ('m' or 'o') 
	unless ($mandatority eq 'm' || $mandatority eq 'o')
	{
		$the_nth_arg		=~	s/The/For the/;
		my $specific_message	=	"(@$argum_values_aref)\nThe first element ($mandatority) can only ".
			"have one of the following values:\n'm' (for mandatory arguments) or 'o' (for optional arguments)";
				
		_add_to_log( $error_message, $criticality, 'wrong_descr_array', $the_nth_arg, $specific_message );
	}
	
	# CHECK 'missing_mandatory: Are all mandatory arguments defined?
	unless (defined $argument)
	{
		if ($mandatority eq 'm')
		{
			my $cardinal	=	$Numbers{$index+1}->[1] . $index;

			_add_to_log( $error_message, $criticality, 'missing_mandatory', $the_nth_arg, '' );
			
			return $_[4]	=	$error_message;
		}
		else
		{
			return $_[4]	=	$error_message;
		}
	}
	
	# CHECK: is any check defined?
	return $_[4]	=	$error_message	unless $checks_aref;
	
	# preparation for lean_func, backlog no. 111 - pay attention with reg_ex: it id not work fine
	# unless (defined $eval_values_aref)
	# {
		# $eval_values_aref	=	[map eval $_, @$checks_aref];
	# }

	
	unless (ref $checks_aref eq 'ARRAY' && ref $eval_values_aref eq 'ARRAY')
	{
		_add_to_log( $error_message, $criticality, 'not_a_list_of_checks', $the_nth_arg, $checks_aref );
	}

	for (my $ix = 0;	$ix <= $#$checks_aref;		$ix++)
	{
		unless (defined $eval_values_aref-> [$ix])
		{
			_add_to_log( $error_message, $criticality, 'syntax_error', $the_nth_arg, $checks_aref -> [$ix] );
		}
		elsif (!$eval_values_aref-> [$ix])
		{
			_add_to_log( $error_message, $criticality, 'condition_false', $the_nth_arg, $checks_aref -> [$ix] );
		}
	}
	
	return $_[4]	=	$error_message;
}

###########################################################################################################################################
###														SUB: _usage
###########################################################################################################################################
# Version:			150401.1
# Description:		Called by Func_Pre_Checks to generate the $usage_string with the description, the expected arguments and the version
# Arguments:		$name_of_sub, $func_descr, @lol_arg_decript, $version
# Glob vars used:	$Error, $Warning, $Hyphens
# Used modules:		Carp
# Called subs:		Carp::confess
# Called by:		?
# Returns:			$usage_string
# Notes:			$usage_string will be printed out in case any check fails
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub _usage
{
	confess "$Error!\nThe third argument of _usage ($_[2]) must be the list of arguments with their descriptions!\n\n"
		unless (ref $_[2] eq 'ARRAY');
	warn "$Warning!\n_usage expects four arguments:\n1. The name of the subroutine\n2. The description of the subroutine\n".
		"3. The list of arguments with their descriptions\n4. The version of the subroutine\n\n" unless ($#_ == 3);

	my $name_of_sub			=	shift;
	my $func_descr			=	shift;
	my @lol_arg_decript		=	@{+shift};
	my $version				=	shift;

	my %mandat_long_form	=	('m'			=>		'mandatory',		'o'		=>		'optional'	);
	my $usage_string		=	"Usage:\t\t$name_of_sub with following arguments:\n\n";

	for my $argum_values_aref (@lol_arg_decript)
	{
		my $mandatority		=	$argum_values_aref	->	[0];
		my $criticality		=	$argum_values_aref	->	[1];
		my $condition		=	$argum_values_aref	->	[2];
		my $argum_descript	=	$argum_values_aref	->	[3];
		my $eval_value		=	$argum_values_aref	->	[4];

		$usage_string		.=	"\t\t$argum_descript ($mandat_long_form{$mandatority})\n";
	}

	$usage_string			.=	"\nDescription:\t$func_descr\n";
	$usage_string			.=	"\nVersion:\t$version\n\n" if ($version);
	$usage_string			.=	"$Hyphens\n";

	return $usage_string;
}

###########################################################################################################################################
###														SUB: _add_to_log
###########################################################################################################################################
# Version:			151130.1
# Description:		Called by Func_Pre_Checks to add the different errors to the log string in the following form:
#					WARNING / ERROR: Title of the error [0].
#					General explaination of the error [1] followed by specific parameters ($specific_message)
# Arguments:		$error_message, $criticality, $check_type, $the_nth_arg, $specific_message, $usage
# Glob vars used:	$Hyphens
# Used modules:		_Modules::Func_Checks
# Called subs:		none
# Called by:		?
# Returns:			$_[0]	(i.e. $error_message)
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub _add_to_log
{
	my ($error_message, $criticality, $check_type, $the_nth_arg, $specific_message, $usage)	=	@_;
	
	my %critical_long_form	=	('e'		=>		'ERROR',		'w'		=>		'WARNING'	);
	
	# k: $check_type	=>	v: (Title of the error [0], General error explaination [1])
	my %checktype_vs_message=
	(
		'missing_mandatory'		=>	["MISSING MANDATORY ARGUMENT!",			'is mandatory but no argument was given.'					],
		'wrong_numb_args'		=>	["WRONG NUMBER OF ARGUMENTS!",			''															],
		'syntax_error'			=>	["SYNTAX ERROR IN THE GIVEN CHECK!",	"\n\ngiven check:\n\n\t"									],
		'condition_false'		=>	["CONDITION NOT SATISFIED!",			"\n\ndoesn't satisfy the given condition:\n\n\t"			],
		'not_a_list_of_checks'	=>	["CHECKS NOT GIVEN AS A LIST!",			"\nChecks must be given as a list. Given Checks:\n\t"		],
	);
	
	$_[0]	.=	"$critical_long_form{$criticality}:\t$checktype_vs_message{$check_type}->[0]\n\n";
	$_[0]	.=	"$the_nth_arg$checktype_vs_message{$check_type}->[1]$specific_message\n\n$Hyphens\n\n$usage";
	
	return $_[0];
}

###########################################################################################################################################
###														SUB: Debu
###########################################################################################################################################
# Version:			151107.1
# Description:		It takes two arrays ($param_list and $definit_list) and a string $description and prints them out using following
#					format: sektor 1: if $bool_time_stamp is given, time stamp. Sektor 2: the $param_list. Sektor 3: the $definit_list with
#					natural numbers before each value. Sektor 4: $description. $default_numb_params helps in the vertical allignement of
#					the different sectors. $debug_prio defines teh debug importance of the information and $debug_level gives the wished
#					granularity of the debug information. The higher, the more debug messeges will be printed out.
# Arguments:		$param_list, $definit_list, $description, $default_numb_params, $debug_prio, $debug_level, $bool_time_stamp (*optional)
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::EC_Utils
# Called subs:		Func_Checks::Func_Pre_Checks, EC_Utils::Struct_To_String, EC_Utils::Get_Time_Stamp
# Called by:		?
# Returns:			none
# Notes:			-
# Assumptions:		less than 20 arguments and paramenters and less than 1000 priority and debug levels
# Nice to have:		$DEBUG as starting paramenter. Use format? Better alignement
###########################################################################################################################################

sub Debu
{
	my $func_descr		=	'Prints the operation going on in the program execution according to the wished debugging level';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(
								['m', 'e', ['ref $_[0] eq "ARRAY"'],	'1. Arguments\' and parameters\' list'							],
								['m', 'e', ['ref $_[1] eq "ARRAY"'],	'2. Definition of args & params (prefer. limited to 11 chars)'	],
								['m', 'w', ['ref $_[2] == 0'],			'3. The description of the current operation'					],
								['m', 'e', ['Are_Elems_Of( $_[3], [0 .. 19] )'],	'4. Default number of parameters or arguments'		],
								['m', 'e', ['Are_Elems_Of( $_[4], [0 ..999] )'],	'5. Priority of the debug message'					],
								['m', 'e', ['Are_Elems_Of( $_[5], [0 ..999] )'],	'6. Debug level: the higher, the more messages shown'],
								['o', 'w', ['ref $_[6] == 0'],			'7. Boolean indicator if datum info is needed. True: with datum'],
							);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Debu', [6, 7], $func_descr, [@argum_details], 151107.1, $caller, $Trace_on_Exec );

	my $param_list			=	shift;
	my $definit_list		=	shift;
	my $description			=	shift;
	my $default_numb_params	=	shift;	#used for the vertical alignement of the definition list
	my $debug_prio			=	shift;
	my $debug_level			=	shift;
	my $bool_time_stamp		=	shift;

	my $sp					=	' ';
	my $sp8					=	$sp x 8;
	my $vals_plus_spacing	=	3;			# Assuming half of aguments values have length 1 and half have length 2 (average 1.5), adding one for spacing
	my $info_plus_spacing	=	12;			# 11 characters for the description of the paramenter, 9 characters for spacing.
	my $print_string		=	'';
	my @time_stamp			=	_Modules::EC_Utils::Get_Time_Stamp();

	# Make list of lists also readable
	my @new_param_list	=	map _Modules::EC_Utils::Struct_To_String ($_),	@$param_list;

	# align vertically the definition lists also in the cases in which I have less arguemnts as default: I'll add empy values
	if ($#new_param_list <	$default_numb_params)
	{
		for my $index ($#new_param_list + 1 .. $default_numb_params)
		{
			push @new_param_list, '';
		}
	}

	$print_string	=	(defined $bool_time_stamp)	?	join (":", @time_stamp[3..5])	:	$sp8;

	my $param_list_to_str	=	" " . join ($sp, @new_param_list);
	$param_list_to_str		=~	s/^ \(/\(/;							# used to allign list of lists (starting with "(") and not lol

	$print_string	.=	"$sp$param_list_to_str";

	# eliminating digits after comma (int), adding the datum length
	my $numb_sp_to_add_aft_list	=	int ($vals_plus_spacing * $default_numb_params) - length ($print_string) + 9;
	$print_string		.=	$sp x $numb_sp_to_add_aft_list."|$sp";

	for (my $iii = 0;	$iii <= $#$definit_list;	$iii++)
	{
		last unless @$definit_list;									# if it is the empty list, I do not need to print 0.
		$print_string	.=	"$iii. ". _Modules::EC_Utils::Struct_To_String ($definit_list -> [$iii]) . "/ ";
	}

	$print_string	= substr ($print_string, 0, -2);

	my $numb_sp_to_add_bef_desc	=	$info_plus_spacing * $default_numb_params - length ($print_string);
	$print_string		.=	$sp x $numb_sp_to_add_bef_desc . "|$sp$description$sp|$sp$caller";

	print $print_string	if ($debug_level >= $debug_prio);
}

sub numerically {$a <=> $b}

sub STS{ _Modules::EC_Utils::STS( @_ );}
1;


__END__

#	 (---CHECK PER LEVEL---)(---CHECK PER LEVEL---)(---CHECK PER LEVEL---)(---CHECK PER LEVEL---)...

CHECK PER LEVEL:	(---CHECK---)	%	---NUMBER---	d	§(---ELEMENT---)§(---ELEMENT---)§(---ELEMENT---)(---ELEMENT---)

#		numb	d	_check1	§	index_a	§	index_b -> lista di tutti quelli per cui la condizione vale
														#	numb	d	{check}
														
check e' fra _ e  o § (index per cui vale) o # un livello piu' sotto

all checks as in level 0 plus empty check:		°
						
§[@] o §[index]	:	all indexes or only the value correspondng o index
§{@} o §{kex}	:	all values or only value of the key
§@				:	all keys


#############################################
		# local $, =' ';
		# chomp $caller_string;
		# print "\n+++++++++++++++++++\n\n"; print ($caller_string, $index);
		# # print *index{NAME};
		# &enbedded_checks($caller_string, $index);
		# # enbedded_checks($caller_string, $index);
		
		# sub enbedded_checks
		# {
		# local $, =' ';
		# print "in einbedded";print ($caller_string, $index);
		# print "shift\t".shift."\t".shift;
		# }