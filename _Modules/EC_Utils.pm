#!/usr/bin/perl -w

###########################################################################################################################################
# File:	EC_Utils.pm
#
our $VERSION	=	150314.1	;
#
# History:
# Version	Date		Name		Comment
# 140727.1	27.07.14	E. Cammi	Initial version
# 140818.1	18.08.14	E. Cammi	Added sub Add_Chars_Till_Length_X
# 140917.2	17.09.14	E. Cammi	Added subs Check_Key_Existence and Hash_To_String
# 140929.1	29.09.14	E. Cammi	Added subs Extract_Attribs_From_Import_String and Extract_Attribs_From_Import_Sma
# 141025.1	25.10.14	E. Cammi	Added sub Decompose_Sma_Text, refactored uneeded subs
# 141031.1	31.10.14	E. Cammi	Added sub Write_Hash_To_Sma_Block
# 141121.1	21.11.14	E. Cammi	Added sub Insert_Elem_Before_Elem, working version of Decompose_Sma_Text_HOH
# 141229.1	29.12.14	E. Cammi	Created Table_Utils.pm
# 150102.1	02.01.15	E. Cammi	Added sub Look_4_Matching_Attrib
# 150116.1	16.01.15	E. Cammi	Modified Decompose_Sma_Text_HOH to store also header information
# 150119.1	19.01.15	E. Cammi	Modification for OO - Kept only not method subs
# 150123.1	23.01.15	E. Cammi	Modified Get_Time_Stamp to have context dependent return (list or string)
# 150124.1	24.01.15	E. Cammi	Created sub Redirect_Stderr
# 150128.1	28.01.15	E. Cammi	Created sub Find_Common_Elements
# 150312.1	12.03.15	E. Cammi	Redesigned Get_Data_From_Csv_File, added subs Get_Index_Of_Title, Ignore_Understructure
# 150314.1	14.03.15	E. Cammi	Added subs Get_Locale_Name and Write_Table_To_Csv_File
# 151202.1	02.12.15	E. Cammi	Added subs Struct_To_String and introduced $Trace_on_Exec (debugging level) for Func_Pre_Checks
# 151212.1	12.12.15	E. Cammi	Changed sub Is_Elem_Of in Are_Elems_Of to allow contemporary checks of more input values
#
###########################################################################################################################################
# Assumptions:
#
###########################################################################################################################################
# Notes:
#
# Debugging tracking to be inproved (more extensive usage of STDERR)
###########################################################################################################################################


package _Modules::EC_Utils;

our $Version	=	151212.1;
our (@ISA, @EXPORT, @EXPORT_OK);
our %EXPORT_TAGS=
(
	time_utils			=>	[qw(	Get_Time_Stamp																						)],
	io_utils			=>	[qw(	Get_Data_From_Csv_File		Get_Data_From_File	Redirect_Outputs		Redirect_Stderr		Warn	)],
	print_utils			=>	[qw(	Write_Table_To_Csv_File		Print_Hash			Struct_To_String		Hash_To_String		STS		)],
	# text_parsing_utils	=>	[qw(	Add_Chars_Till_Length_X						inverse_numerically		numerically					)],
	text_parsing_utils	=>	[qw(	Add_Chars_Till_Length_X																				)],
	table_utils			=>	[qw(	Which_Elems_In_Which_Array	Get_Index_Of_Title	Find_Common_Elements	Transpose_Array				)],
	lists_utils			=>	[qw(	Insert_Elem_Before_Elem		Check_Key_Existence	Ignore_Understructure	Are_Elems_Of				)],
	smaragd_utils		=>	[qw(	Check_Translation_Results																			)],
	localization_utils	=>	[qw(	Get_Locale_Name																						)],
	io_variables		=>	[qw(	$Hyphens					$Warning			$Error												)],
);

@ISA 			=	qw(Exporter);

Exporter::export_tags('time_utils');
Exporter::export_tags('io_utils');
Exporter::export_tags('print_utils');
Exporter::export_tags('text_parsing_utils');
Exporter::export_tags('table_utils');
Exporter::export_tags('lists_utils');
Exporter::export_tags('smaragd_utils');
Exporter::export_tags('localization_utils');
Exporter::export_tags('io_variables');

use strict;
use Carp;
# use Switch;
use _Modules::Func_Checks;
# use _Modules::Tie::IxHash;

our $Hyphens		=	'-' x 96;
our $Warning		=	"\n$Hyphens\n\nWARNING";
our $Error			=	"\n$Hyphens\n\nERROR";
our $Trace_on_Exec	=	0;

###########################################################################################################################################
###														SUB: Get_Time_Stamp
###########################################################################################################################################
# Version:			150123.1
# Description:		Identify the current time and gives back in list context the list of time-unit values and in scalar context a strings
#					combination of them (separated by _)
# Arguments:		none
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			wantarray ? @result_ary (YY,MM,DD,HH,mm,ss) : $result_string (YY_MM_DD_HH_mm)
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub Get_Time_Stamp
{
	my $func_descr	=	'Returns the list of current time-unit values (YY,MM,DD,HH,mm,ss) or the string (YY_MM_DD_HH_mm)';
	my $caller		=	[caller]	->	[0] . " " . [caller]	->	[2];

	Func_Pre_Checks( [@_], 'Get_Time_Stamp', [0], $func_descr, [], 150123.1, $caller, $Trace_on_Exec );

	my ($seconds, $minutes, $hours, $day_of_month, $month, $year, $day_of_week, $day_of_year, $sommertime) = localtime(time);
	my $day_of_the_week	= substr (localtime(time), 0,3);

	$year			+=	1900;
	$month			+=	1;
	$day_of_year	+=	1;
	$month			=	$month			< 10 ?	$month			=	"0".$month			:	$month;
	$day_of_month	=	$day_of_month	< 10 ?	$day_of_month	=	"0".$day_of_month	:	$day_of_month;
	$hours			=	$hours			< 10 ?	$hours			=	"0".$hours			:	$hours;
	$minutes		=	$minutes		< 10 ?	$minutes		=	"0".$minutes		:	$minutes;
	$seconds		=	$seconds		< 10 ?	$seconds		=	"0".$seconds		:	$seconds;

	my @result_ary		=	($year,$month,$day_of_month,$hours,$minutes,$seconds);
	my $result_string	=	join ('_', @result_ary[0..4]);

	return wantarray ? @result_ary : $result_string;
}

###########################################################################################################################################
###														SUB: Get_Locale_Name
###########################################################################################################################################
# Version:			150314.1
# Description:		It takes a list of list (rows: different concepts, cloumns: translations in the different languages), the wanted one
#					($language) and the german name of the desisred concept ($german_name) and returns the name in the needed locale
# Arguments:		[@lol_concepts_translations], $language, $german_name
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			$local_name
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub Get_Locale_Name
{
	my %languages_vs_index	=	(	'de'	=>	0,		'en'	=>	1	);
	# The German concept is the first column of the table of names in the different languages (if the input argument was in the right form)

	my @german_concepts	=	(ref $_[0] eq 'ARRAY')			?			map $_->[0], @{$_[0]}			:			();
	my $func_descr		=	'Returns the name of the searched concept in the needed local language';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=(
							['m', 'e', ['ref $_[0] eq "ARRAY"'],				'1. The table of names in the different languages'	],
							['m', 'e', ['Are_Elems_Of( $_[1], [keys %languages_vs_index])'],	'2. The short form of a language'	],
							['m', 'e', ['Are_Elems_Of( $_[2], [@german_concepts] )'],		'3. The german name of the concept'		],
						);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Get_Locale_Name', [3], $func_descr, [@argum_details], 150314.1, $caller, $Trace_on_Exec );

	my @lol_concepts_translations	=	@{+shift};
	my $language					=	shift;
	my $german_name					=	shift;

	my %de_name_vs_list_locale	=	();

	for my $translations_aref (@lol_concepts_translations)
	{
		$de_name_vs_list_locale{$translations_aref->[0]}	=	$translations_aref;
	}

	my $language_index	=	$languages_vs_index{$language};
	my $local_name		=	$de_name_vs_list_locale{$german_name}->[$language_index];

	return $local_name;
}

###########################################################################################################################################
###														SUB: Redirect_Outputs
###########################################################################################################################################
# Version:			140727.1
# Description:		Copies and returns the original STDOUT and STDERR. Redirects both STDOUT and STDERR to the $log_f_hndl.
# Arguments:		$log_file
# Glob vars used:	$Error!\n
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			$original_stdout, $original_stderr, $log_f_hndl
# Notes:			if the $log_file exist, the new data will be overwritten
# Assumptions:		-
# Nice to have:		Use Redirect_Stderr
###########################################################################################################################################

sub Redirect_Outputs
{
	my $func_descr		=	'Redirects both STDOUT and STDERR to write to the given log file';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(	['m', 'e', ['-f $_[0]'],	'1. The fully qualified name of the log file'	],	);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Redirect_Outputs', [1], $func_descr, [@argum_details], 140727.1, $caller, $Trace_on_Exec );

	my $log_file	=	shift;

	open (my $original_stdout, '>&', STDOUT);
	open (my $original_stderr, '>&', STDERR);
	open (STDOUT, ">$log_file" )		or confess	"$Error!\nCannot redirect STDOUT to the log file $log_file to write: $!";
	open (STDERR, ">>&STDOUT")			or confess	"$Error!\nCannot copy STDERR to the log file handle to write: $!";
	open (my $log_f_hndl, ">>&STDOUT")	or confess	"$Error!\nCannot copy STDERR to the log file handle to write: $!";

	return ($original_stdout, $original_stderr, $log_f_hndl);
}

###########################################################################################################################################
###														SUB: Redirect_Stderr
###########################################################################################################################################
# Version:			150124.1
# Description:		Copies and returns the original STDERR. Redirects STDERR to the $log_hdl.
# Arguments:		$log_file
# Glob vars used:	$Error!\n
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			$original_stderr, $log_f_hndl
# Notes:			if the $log_file exist, the new data will be overwritten
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub Redirect_Stderr
{
	my $func_descr		=	'Redirects both STDOUT and STDERR to write to the given log file';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(	['m', 'e', ['-f $_[0]'],	'1. The fully qualified name of the log file'	],	);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Redirect_Stderr', [1], $func_descr, [@argum_details], 150124.1, $caller, $Trace_on_Exec );

	my $log_file	=	shift;

	open (my $original_stderr, '>&', STDERR);
	open (STDERR, ">$log_file" )		or confess	"$Error!\nCannot redirect STDERR to the log file $log_file to write: $!";
	open (my $log_f_hndl, ">>&STDERR")	or confess	"$Error!\nCannot copy STDERR to the log file handle to write: $!";

	return ($original_stderr, $log_f_hndl);
}

###########################################################################################################################################
###														SUB: Warn
###########################################################################################################################################
# Version:			150124.3
# Description:		To_Strings the error in STDERR and adds it at the end of the error log string
# Arguments:		$error_message
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			$error_message
# Notes:			A Warning will be given only if the error message is not empty
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub Warn
{
	my $func_descr		=	'To_Strings the error in STDERR and adds it at the end of the error log string';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(	['m', 'w', ['ref $_[0] == 0'],	'1. The error message'	],	);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Warn', [1], $func_descr, [@argum_details], 150124.3, $caller, $Trace_on_Exec );

	my $error_message	=	shift;

	print STDERR $error_message if ($error_message);
	return $error_message;
}

###########################################################################################################################################
###														SUB: Print_Hash
###########################################################################################################################################
# Version:			140723.1
# Description:		To_Strings the sorted keys and the values of %hash. Depth in the data structure: $level_counter in depth (ex.:hash of hash of hash).
#					If the referenced value is an array reference, then it prints the $referenced_array. up to second level
# Arguments:		{%hash}, $level_counter* (*optional)
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			void
# Notes:			If no second argument is given, then $level_counter will be initialized to the standard value of 0
# Assumptions:		The deepest data is at level 99
# Nice to have:		Iteractive solution - check definitness of the values - Keep insert order // print also arrays
###########################################################################################################################################

sub Print_Hash
{
	my $func_descr		=	'rints the sorted keys and the values of the input hash';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(
								['m', 'e', ['ref $_[0] eq "HASH"'],				'1. The input hash to print'			],
								['o', 'e', ['Are_Elems_Of( $_[1], [0..99] )'],	'2. The depth level of the data model'	],
							);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Print_Hash', [1,2], $func_descr, [@argum_details], 140723.1, $caller, $Trace_on_Exec );

	my %hash			=	%{+shift};
	my $level_counter	=	shift || 0;

	my $initial_tabs	=	"\t" x $level_counter;

	for my $key (keys %hash)
	{
		my $value = $hash{$key};
		if (ref $value eq 'ARRAY')
		{
			my @referenced_array= @$value;
			print "$initial_tabs\n${initial_tabs}KEY:\t$key$initial_tabs\n@referenced_array\n$initial_tabs\n";
			undef $level_counter;
		}

		if (ref $value eq 'HASH')
		{
			my %referenced_hash= %$value;
			print "$initial_tabs\n${initial_tabs}KEY:\t$key\n";
			Print_Hash ({%referenced_hash},++$level_counter);
			undef $level_counter;
		}

		unless (ref $value eq 'HASH' || ref $value eq 'ARRAY')
		{
			print ("$initial_tabs\n${initial_tabs}KEY:\t$key\n$initial_tabs$value\n\n");
			undef $level_counter;
		}
	}
}

###########################################################################################################################################
###														SUB: Struct_To_String
###########################################################################################################################################
# Version:			151202.1
# Description:		Used to transform in a flat string deep structures containing also arrays and hashes. Separator after each element is 
#					comma ',', after each array or hash is semicolon ';'. arrays are delimited with with round brackets () and hashes with
#					curly brackets
# Arguments:		$input, $string
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		none
# Called by:		?
# Returns:			$string
# Notes:			No execution of Func_Pre_Checks because of cyclical call
# Assumptions:		-
# Nice to have:		Better formatting. / unify and document STS
###########################################################################################################################################

sub STS
{
	my $func_descr		=	'Generates a flat string from deep structures containing also arrays and hashes';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(
								['o', 'e', [],					'1. Input structure'		],
								['o', 'w', ['ref $_[1] == 0'],	'2. The output string'		],
							);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	# Func_Pre_Checks( [@_], 'STS', [0, 1, 2], $func_descr, [@argum_details], 151210.1, $caller, $Trace_on_Exec );
	
	my ($input, $string)	=	@_;

	if (ref $input eq 'ARRAY')
	{
		$string .=  "(";

		for my $underelem (@$input)
		{
			$string .= Struct_To_String( $underelem );
		}

		$string	=	substr $string, 0, -2;
		$string .=	"); ";
	}
	elsif (ref $input eq 'HASH')
	{
		$string .=  "{";

		for my $underkey (sort keys %$input)
		{
			$string .= "$underkey => " . Struct_To_String( $input->{$underkey} );
		}

		$string	=	substr $string, 0, -2;
		$string .=	"}; ";
	}
	else
	{
		defined $input	?			$string	.=	"$input, "		:		$string	.=	" ";
		$string .=	"\n"		if (length $string > 60);
	}
	
	print $string;
	return $string;
}

sub Struct_To_String
{
	my $func_descr		=	'Generates a flat string from deep structures containing also arrays and hashes';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	
	my ($input, $string)	=	@_;

	if (ref $input eq 'ARRAY')
	{
		$string .=  "(";

		for my $underelem (@$input)
		{
			$string .= Struct_To_String( $underelem );
		}

		$string	=	substr $string, 0, -2;
		$string .=	"); ";
	}
	elsif (ref $input eq 'HASH')
	{
		$string .=  "{";

		for my $underkey (sort keys %$input)
		{
			$string .= "$underkey => " . Struct_To_String( $input->{$underkey} );
		}

		$string	=	substr $string, 0, -2;
		$string .=	"}; ";
	}
	else
	{
		defined $input	?			$string	.=	"$input, "		:		$string	.=	" ";
		$string .=	"\n"		if (length $string > 60);
	}
	
	return $string;
}

###########################################################################################################################################
###														SUB: Hash_To_String
###########################################################################################################################################
# Version:			140917.2
# Description:		Creates a string of the sorted keys and the values of %hash. Depth in the data structure: $level_counter in depth (ex.:
#					hash of hash of hash). If the referenced value is an array reference, then it prints the $referenced_array. Up to second
#					level
# Arguments:		{%hash}, $level_counter* (*optional)
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			$return_string
# Notes:			If no second argument is given, then $level_counter will be initialized to the standard value of 0
# Assumptions:		Maximal depth of the data model 99. Warning if deeper.
# Nice to have:		Iteractive solution - check definitness of the values - Keep insert order // input also array
###########################################################################################################################################

sub Hash_To_String
{
	my $func_descr		=	'Creates a string of the sorted keys and the values of the input hash. Up to second level depth';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(
								['m', 'e', ['ref $_[0] eq "HASH"'],					'1. The input hash'						],
								['o', 'e', ['Are_Elems_Of( $_[1], [0..99] )'],		'2. The depth level of the data model'	],
							);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Hash_To_String', [1, 2], $func_descr, [@argum_details], 140917.2, $caller, $Trace_on_Exec );

	my %hash			=	%{+shift};
	my $level_counter	=	shift || 0;

	my $initial_tabs	=	"\t" x $level_counter;
	my $return_string	=	'';

	for my $key (sort keys %hash)
	{
		my $value = $hash{$key};
		if (ref $value eq 'ARRAY')
		{
			my @referenced_array=	@$value;
			$return_string		.=	"$initial_tabs\n${initial_tabs}KEY:\t$key$initial_tabs\n@referenced_array\n$initial_tabs\n";
			undef $level_counter;
		}

		if (ref $value eq 'HASH')
		{
			my %referenced_hash	=	%$value;
			$return_string		.=	"$initial_tabs\n${initial_tabs}KEY:\t$key\n";
			$return_string		.=	Hash_To_String ({%referenced_hash}, ++$level_counter);
			undef $level_counter;
		}

		unless (ref $value eq 'HASH' || ref $value eq 'ARRAY')
		{
			$return_string		.=	"$initial_tabs\n${initial_tabs}KEY:\t$key\n$initial_tabs$value\n\n";
			undef $level_counter;
		}
	}

	return $return_string;
}

###########################################################################################################################################
###														SUB: Get_Data_From_File
###########################################################################################################################################
# Version:			140922.1
# Description:		It takes an input file, whose rows are the different elements. Each element has different values (in the file the
#					values are separated by tabulators. The sub extracts the list of list from the file, skipping
#					comment-rows and the first line of the input file
# Arguments:		$input_file
# Glob vars used:	$Error!\n
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			@list_of_lists, $title_line
# Notes:			eliminates ", ignores comment rows (starting with #). Separator: tabulator
# Assumptions:		Column delimiters are tabs or ;
# Nice to have:		more tabulators are the same field separator
###########################################################################################################################################

sub Get_Data_From_File
{
	my $func_descr		=	'Used to create a list of list from an input file';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(	['m', 'e', ['-f $_[0]'],	'1. The input file'	],	);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Get_Data_From_File', [1], $func_descr, [@argum_details], 140922.1, $caller, $Trace_on_Exec );

	my $input_file		=	shift;

	my @list_of_lists	=	([]);
	my @row_values		=	();
	local $/			=	"\n";

	open (my $fl_handl_r, "< $input_file" ) 	or confess "$Error!\nUnable to open the input file: ($input_file)\n$!\n\n";
	my @file_content	=	<$fl_handl_r>;
	my $title_line		=	$file_content[0];
	close $fl_handl_r;

	for my $row (@file_content)
	{
		next if ($row	=~	/^\s?#/ || $row	=~	/^\s?$/);		# skipping comment rows
		# chomp $row;
		$row			=~	s/"//g;
		@row_values		=	split (/[\t;]/,$row);
		push @list_of_lists, [@row_values];
	}

	shift @list_of_lists;
	return \@list_of_lists, $title_line;
}

###########################################################################################################################################
###														SUB: Get_Data_From_Csv_File
###########################################################################################################################################
# Version:			150306.1
# Description:		It takes a csv-input file, whose rows are the different elements. Each element has different values (in the file the
#					values are separated by separation character and eventually quoted ba quotation character. Considering the escape
#					character to escape special characters. The sub extracts the list of list from the file, skipping comment-rows and
#					the first line of the input file
# Arguments:		$input_file, $quot_char, $escape_char, $separation_char
# Glob vars used:	$Error!\n
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			[@table], $title_line
# Notes:			eliminates quotation characters and "=escape character quotation character", ignores comment rows (starting with #)
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub Get_Data_From_Csv_File
{
	my $func_descr		=	'Used to create a list of list from an input csv-file';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(
								['m', 'e', ['-f $_[0]'],				'1. The input csv-file'			],
								['m', 'w', ['ref $_[1] == 0'],			'2. The quotation character'	],
								['m', 'w', ['ref $_[2] == 0'],			'3. The escape character'		],
								['m', 'w', ['ref $_[3] == 0'],			'4. The separation character'	],
							);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Get_Data_From_Csv_File', [4], $func_descr, [@argum_details], 150306.1, $caller, $Trace_on_Exec );

	my $input_file		=	shift;
	my $quot_char		=	shift;
	my $escape_char		=	shift;
	my $separation_char	=	shift;

	my @table			=	();
	local $/			=	"\n";
	my $regEx_split		=
	qr/(
			\Q$quot_char\E
				[^\Q$quot_char$escape_char\E]*(?:\Q$escape_char\E[\Q$quot_char$escape_char\E0][^\Q$quot_char$escape_char\E]*)*
			\Q$quot_char\E
		| # or
			\Q$quot_char\E
				(?:\Q$escape_char\E[\Q$quot_char$escape_char$separation_char\E0]|[^\Q$quot_char$escape_char$separation_char\E])*
			\Q$quot_char\E
		| # or
			[^\Q$separation_char\E]*
		)
		\Q$separation_char\E
	/xs;

	$regEx_split		=	qr/([^\Q$separation_char\E]*)\Q$separation_char\E/s		if ( $quot_char eq '' );

	open (my $fl_handl_r, "< $input_file" ) 	or confess "$Error!\nUnable to open the input file: ($input_file)\n$!\n\n";
	my @file_content	=	<$fl_handl_r>;
	my $title_line		=	$file_content[0];
	close $fl_handl_r;

	for my $row (@file_content)
	{
		next if ($row	=~	/^\s?#/ || $row	=~	/^\s?$/);		# skipping comment rows

		##td## Check is compatible with all possible csv-files and carriage returns. if not use chomp and add $separation_char after
		$row				=~	s/\r?\n/$separation_char/;
		my @row_values		=	();

		for my $col ($row=~ /$regEx_split/g)
		{
			$col 	=~	s/^\Q$quot_char\E(?:=\Q$quot_char\E{2})?(.*?)\Q$quot_char\E{1,3}$/$1/;
			push @row_values, $col;
		}

		push @table, [@row_values];
	}

	return \@table, $title_line;
}

###########################################################################################################################################
###														SUB: Write_Table_To_Csv_File
###########################################################################################################################################
# Version:			150314.1
# Description:		It takes @input_table (a list of list), the $quot_char and $separation_char (quotation and separation character for the
#					csv-file) and write all in csv-format to the file $output_file
# Arguments:		@input_table, $output_file, $quot_char, $separation_char
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			none
# Notes:			-
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub Write_Table_To_Csv_File
{
	my $func_descr		=	'Used to a input csv-file from a list of list';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(
								['m', 'e', ['ref $_[0] eq "ARRAY"'],	'1. The input table'					],
								['m', 'w', ['-f $_[1]'],				'2. The output file'					],
								['m', 'w', ['ref $_[2] == 0'],			'3. The quotation character (e.g. \")'	],
								['m', 'w', ['ref $_[3] == 0'],			'4. The separation character(e.g. ;)'	],
							);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Write_Table_To_Csv_File', [4], $func_descr, [@argum_details], 150314.1, $caller, $Trace_on_Exec );

	my @input_table		=	@{+shift};
	my $output_file		=	shift;
	my $quot_char		=	shift;
	my $separation_char	=	shift;

	open (OUTPUT_FILE, "> $output_file") or confess "Die Output-Datei ($output_file) kann nicht erstellt werden:\n$!";

	for my $row (@input_table)
	{
		local $,	=	$separation_char;

		for my $element (@$row)
		{
			$element	=	"$quot_char$element$quot_char"	if ($element	=~	/$separation_char/);
		}

		print OUTPUT_FILE @$row;
	}
}

###########################################################################################################################################
###														SUB: Get_Index_Of_Title
###########################################################################################################################################
# Version:			150311.1
# Description:		It takes $searched_title, looks for it in the @list_of_titles and returns the index of the column corresponding to the
#					nth (=$occurrence_number) occurrence of the title. If no $occurrence_number is given, then the 1st match will be taken
# Arguments:		[@list_of_titles], $searched_title, $occurrence_number (* optional), $bool_verbose (* optional)
# Glob vars used:	$Warning!\n
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			$index_column
# Notes:			if the $bool_verbose switch is given, warning in case the nth occurrence of title is not found.
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub Get_Index_Of_Title
{
	my $func_descr		=	'returns the index of the column corresponding to the desired occurrence of the title';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=(
							['m', 'e', ['ref $_[0] eq "ARRAY"'],			'1. The list of titles'									],
							['m', 'w', ['Are_Elems_Of( $_[1], $_[0] )'],	'2. The searched title'									],
							['o', 'w', ['$_[2] =~ /^\d+$/'],				'3. The wanted occurrence number of the searched title'	],
							['o', 'w', ['ref $_[3] == 0'],					'4. The switch for the verbose modus'					],
						);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Get_Index_Of_Title', [2,3,4], $func_descr, [@argum_details], 150311.1, $caller, $Trace_on_Exec );

	my @list_of_titles		=	@{+shift};
	my $searched_title		=	shift;
	my $occurrence_number	=	shift	||	1;
	my $bool_verbose		=	shift;

	my $xth_occurrence		=	0;

	for (my $index_column = 0;	$index_column <= $#list_of_titles;	$index_column++)
	{
		my $title			=	$list_of_titles[$index_column];
		$xth_occurrence++		if ($searched_title		eq	$title);

		return $index_column	if ($occurrence_number	eq	$xth_occurrence);
	}

	if ($bool_verbose)
	{
		warn "$Warning!\n${occurrence_number}th occurrence of $searched_title not found in the list of titles";
		warn @list_of_titles;
		warn "\n\n";
	}

	return;
}

###########################################################################################################################################
###														SUB: Transpose_Array
###########################################################################################################################################
# Version:			140820.1
# Description:		Trasposes columns and rows of a two dimensional array
# Arguments:		@list_of_list
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			@transposed_lol
# Notes:			-
# Assumptions:		The number of elements for the sub-array is always the same for all the arrays
# Nice to have:		Handle also sub-arrays with different length
###########################################################################################################################################

sub Transpose_Array
{
	my $func_descr		=	'Trasposes columns and rows of a two dimensional array';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(	['m', 'e', ['ref $_[0] eq "ARRAY"'],	'1. The array to transpose'	],	);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Transpose_Array', [1], $func_descr, [@argum_details], 140820.1, $caller, $Trace_on_Exec );

	my @list_of_list	=	@{+shift};

	my @transposed_lol	=	();

	for my $row (@list_of_list)
	{
		for my $ix(0..$#$row)
		{
			push @{$transposed_lol[$ix]}, $row->[$ix];
		}
	}

	return [@transposed_lol];
}

###########################################################################################################################################
###														SUB: Add_Chars_Till_Length_X
###########################################################################################################################################
# Version:			140818.1
# Description:		Takes the initial string $string and appends so many times the filling charachter $filling_char till the minimal length
#					$minimal_length of the result string $string is reached
# Arguments:		$string, $filling_char, $minimal_length
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			$string
# Notes:			if the filling character is longer than one character, then the length of the return string can be more than $minimal_length
# Assumptions:		Maximal length of the result string 99 characters. Warning if longer
# Nice to have:		-
###########################################################################################################################################

sub Add_Chars_Till_Length_X
{
	my $func_descr		=	'Appends the filling charachter to the input string till the minimal length is reached';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(
								['m', 'e', ['ref $_[0] == 0'],		'1. The input string'							],
								['m', 'w', ['ref $_[1] == 0'],		'2. The filling charachter'						],
								['m', 'w', ['$_[2] =~ /^\d+$/'],	'3. The minimal length of the result string'	],
							);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Add_Chars_Till_Length_X', [3], $func_descr, [@argum_details], 140818.1, $caller, $Trace_on_Exec );

	my $string			=	shift;
	my $filling_char	=	shift;
	my $minimal_length	=	shift;

	while (length $string < $minimal_length)
	{
		$string = "$filling_char".$string
	}

	return $string;
}

############################################################################################################################################
###														SUB: Check_Key_Existence
###########################################################################################################################################
# Version:			140917.1
# Description:		Checks the existence of keys in given hash and logs the errors in case of not existence
# Arguments:		\%input_hash, @list_of_keys
# Glob vars used:	$Warning!\n
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks, EC_Utils::Hash_To_String ##td## temp removed
# Called by:		?
# Returns:			$error_log
# Notes:			-
# Assumptions:		only maximal 999 keys to be checked. warning if more
# Nice to have:		verbosity-arg to distinguish fatal and minor errors // aref for list of keys to be checked // Use Check_Key_Existence
###########################################################################################################################################

sub Check_Key_Existence
{
	my $func_descr		=	'Checks the existence of keys in given hash and logs the errors in case of not existence';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(
								['m', 'e', ['ref $_[0] eq "HASH"'],		'1. The reference to the input hash'	],
								['m', 'w', ['ref $_[1] == 0'],			'2. The first key to be checked'		],
								['o', 'w', ['ref $_[2] == 0'],			'3. The second key to be checked'		],
								['o', 'w', ['ref $_[3] == 0'],			'4. The third key to be checked'		],
							);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Check_Key_Existence', [2..999], $func_descr, [@argum_details], 140917.1, $caller, $Trace_on_Exec );

	my $input_hash_href	=	shift;
	my @list_of_keys	=	@_;

	my $error_log_missing_keys		=	'';

	for my $key_candidate (@list_of_keys)
	{
		unless (exists $input_hash_href->{$key_candidate})
		{
			$error_log_missing_keys	.=	"$Warning!\n$key_candidate is not an hash key. Hash reference:\t$input_hash_href\n\n";#.Hash_To_String ($input_hash_href)."\n";
		}
	}

	return $error_log_missing_keys;
}

###########################################################################################################################################
###														SUB: Are_Elems_Of
###########################################################################################################################################
# Version:			151212.1
# Description:		It checks if the given input is element of the given array or not. If it is it returns 1, else it returns 0
# Arguments:		@input_values_to_check, [@array]
# Glob vars used:	none
# Used modules:		none
# Called subs:		none
# Called by:		?
# Returns:			return = 1 if all elements of @input_values_to_check are elements of @array, return = 0 otherwise
# Notes:			Cannot use Func_Pre_Checks to avoid circular loop
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub Are_Elems_Of
{
	my $array_ref	=	pop;
	my $caller	=	[caller]	->	[0] . " " . [caller]	->	[2];
	print "Expecting Array reference in $caller. Got $array_ref"	unless (ref $array_ref eq 'ARRAY');
	
	
	while (@_)
	{
		my $input	=	shift;
		my %hash	=	();
		
		for my $element (@$array_ref)
		{
			$hash{$element}++;
		}
		
		return 0 unless defined $hash{$input};
	}
	
	return 1;
}

###########################################################################################################################################
# Version:			141111.1
# Description:		Given two arrays, returns three lists: elements only in array 1, elements only in array 2, elements in both
# Arguments:		[@array0], [@array1]
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			[keys %in_0_not_in_1], [keys %in_1_not_in_0], [keys %in_both]
# Notes:			-
# Assumptions:		-
# Nice to have:		Keep order of the keys
###########################################################################################################################################

sub Which_Elems_In_Which_Array
{
	my $func_descr		=	'Given two arrays, returns three lists: A. elements only in array 1, B. only in array 2, C. in both';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(
								['m', 'e', ['ref $_[0] eq "ARRAY"'],	'1. The first input array'	],
								['m', 'e', ['ref $_[1] eq "ARRAY"'],	'1. The second input array'	],
							);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Which_Elems_In_Which_Array', [2], $func_descr, [@argum_details], 141111.1, $caller, $Trace_on_Exec );

	my $array0_aref	=	my $smaller_array_aref	=	shift;	# Assumption: $*ARRAY0 < $*ARRAY1. Will be checked and corrected on need.
	my $array1_aref	=	my $bigger_array_aref	=	shift;

	my %smaller_hash	=	();		# K: elements of the smaller array	-> V:	1
	my %bigger_hash		=	();		# K: elements of the bigger array	-> V:	1

	my $tie_0_not_1	=	tie(my %in_0_not_in_1, 'Tie::IxHash');
	my $tie_1_not_0	=	tie(my %in_1_not_in_0, 'Tie::IxHash');
	my $tie_both	=	tie(my %in_both, 		'Tie::IxHash');

	if ($#$array0_aref > $#$array1_aref)
	{
		$bigger_array_aref	=	$array0_aref;
		$smaller_array_aref	=	$array1_aref;
	}

	# Populating %xxx_hash => K: elements of @xxx_array	-> V:	1
	for (my $index = 0;	$index <= $#$smaller_array_aref;	$index++)
	{
		$smaller_hash{$smaller_array_aref->[$index]}++;
		$bigger_hash{$bigger_array_aref->[$index]}++;
	}

	for (my $index = $#$smaller_array_aref + 1;	$index <= $#$bigger_array_aref;	$index++)
	{
		$bigger_hash{$bigger_array_aref->[$index]}++;
	}

	# Populating @in_X_not_in_Y and @in_both
	for (my $index = 0;	$index <= $#$smaller_array_aref;	$index++)
	{
		my $element0	=	$array0_aref->[$index];
		my $element1	=	$array1_aref->[$index];

		if ($#$array0_aref > $#$array1_aref)	#  in this case is $bigger_array_aref	=	$array0_aref;
		{
			if (exists $smaller_hash{$element0})
			{
				$in_both{$element0}++;
			}
			else
			{
				$in_0_not_in_1{$element0}++;
			}

			unless (exists $bigger_hash{$element1})
			{
				$in_1_not_in_0{$element1}++;
			}
		}
		else									#  in this case is $bigger_array_aref	=	$array1_aref;
		{
			if (exists $bigger_hash{$element0})
			{
				$in_both{$element0}++;
			}
			else
			{
				$in_0_not_in_1{$element0}++;
			}

			unless (exists $smaller_hash{$element1})
			{
				$in_1_not_in_0{$element1}++;
			}
		}
	}

	for (my $index = $#$smaller_array_aref + 1;	$index <= $#$bigger_array_aref;	$index++)
	{
		my $element0	=	$array0_aref->[$index];
		my $element1	=	$array1_aref->[$index];

		if ($#$array0_aref > $#$array1_aref)	#  in this case is $bigger_array_aref	=	$array0_aref;
		{
			if (exists $smaller_hash{$element0})
			{
				$in_both{$element0}++;
			}
			else
			{
				$in_0_not_in_1{$element0}++;
			}
		}
		else									#  in this case is $bigger_array_aref	=	$array1_aref;
		{
			if (exists $smaller_hash{$element1})
			{
				$in_both{$element1}++;
			}
			else
			{
				$in_1_not_in_0{$element1}++;
			}
		}
	}

	return 	[keys %in_0_not_in_1], [keys %in_1_not_in_0], [keys %in_both];
}

###########################################################################################################################################
# Version:			150128.1
# Description:		Returns the list of elements common in two or more lists
# Arguments:		[@array0], [@array1], [@array2] (*opt) ... [@arrayX] (*opt)
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks, EC_Utils::Which_Elems_In_Which_Array
# Called by:		?
# Returns:			[keys %in_0_not_in_1], [keys %in_1_not_in_0],	[keys %in_both]
# Notes:			It keeps the order of insertion in the array
# Assumptions:		Assuming a max of 20 arrays. Warning if more. If not desired change the call of Func_Pre_Checks(X, Y, [1..20], W, Z)
# Nice to have:		-
###########################################################################################################################################

sub Find_Common_Elements
{
	my $func_descr		=	'Returns the list of elements common in two or more lists';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(
								['m', 'e', ['ref $_[0] eq "ARRAY"'],	'1. The first list'			],
								['m', 'e', ['ref $_[1] eq "ARRAY"'],	'2. The second list'		],
								['o', 'w', ['ref $_[2] eq "ARRAY"'],	'3. The third list'			],
								['o', 'w', ['ref $_[3] eq "ARRAY"'],	'4. The forth list'			],
							);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Find_Common_Elements', [1..20], $func_descr, [@argum_details], 150128.1, $caller, $Trace_on_Exec );

	my @result		=	@{+shift};

	while (@_)
	{
		my $aref	=	shift;

		next unless (ref $aref eq 'ARRAY');				# Skips all arguments which are not arrays.
		my ($in1_aref, $in2_aref, $in_both_aref)	=	Which_Elems_In_Which_Array ([@result], $aref);
		@result = @$in_both_aref;
	}

	return @result
}

###########################################################################################################################################
###														SUB: Insert_Elem_Before_Elem
###########################################################################################################################################
# Version:			141121.1
# Description:		Given one list, inserts a new element before a reference element
# Arguments:		[@input_array], $new_element, $ref_element
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			[@input_array] (modified adding the new element before the reference element)
# Notes:			If the reference element is not found, the input list is returned
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub Insert_Elem_Before_Elem
{
	my $func_descr		=	'Given one list, inserts a new element before a reference element';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(
								['m', 'e', ['ref $_[0] eq "ARRAY"'],			'1. The input list'						],
								['m', 'w', ['ref $_[1] == 0'],					'2. The new element to be inserted'		],
								['m', 'w', ['Are_Elems_Of( $_[2], $_[0] )'],
											'3. The reference element after which the new element have to be inserted'	],
							);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Insert_Elem_Before_Elem', [3], $func_descr, [@argum_details], 141121.1, $caller, $Trace_on_Exec );

	my @input_array		=	@{+shift};
	my $new_element		=	shift;
	my $ref_element		=	shift;

	for (my $index = 0;	$index <= $#input_array;	$index++)
	{
		my $element = $input_array[$index];

		if ($element eq $ref_element)
		{
			splice (@input_array, $index, 1, $new_element, $ref_element);
			return [@input_array];
		}

	}

	return [@input_array];
}

###########################################################################################################################################
###														SUB: Check_Translation_Results
###########################################################################################################################################
# Version:			141103.1
# Description:		Given the files in $source_dir with exstension-pattern $ext_1s, checks which of them are available in $dest_dir with
#					exstension-pattern $ext_2d
# Arguments:		$source_dir, $ext_1s, $dest_dir, $ext_2d
# Glob vars used:	$Error!\n
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			[keys %not_translated], [keys %translated_ok]
# Notes:			Created to check the translation results (CMM) from $source_dir (extension: *.CATP*) in the $dest_dir (ext.: *.prt)
# Assumptions:		Considering a translation from source dir to dest dir. Not interested in what is in dest dir but not in source dir
# Nice to have:		-
###########################################################################################################################################

sub Check_Translation_Results
{
	my $func_descr		=	'Check in the destination dir which of the files from the source dir with given exstension are available';
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(
								['m', 'e', ['-d $_[0]'],		'1. The source directory'												],
								['m', 'w', ['ref $_[1] == 0'],	'2. The pattern of the file name'										],
								['m', 'e', ['-d $_[2]'],		'3. The destination directory'											],
								['m', 'w', ['ref $_[3] == 0'],	'4. The file name and extenstion pattern in the destination directory'	],
							);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Check_Translation_Results', [4], $func_descr, [@argum_details], 141103.1, $caller, $Trace_on_Exec );

	my $source_dir	=	shift;
	my $ext_1s		=	shift;
	my $dest_dir	=	shift;
	my $ext_2d		=	shift;

	my %files_in_dest	=	();
	my %translated_ok	=	();
	my %not_translated	=	();

	opendir (SOURCE_D, $source_dir) or confess "$Error!\nUnable to open the source directory ($source_dir) :\n$!\n\n";
	my @files_in_source_dir	=	grep s/(.*)$ext_1s/$1/, readdir SOURCE_D;
	closedir SOURCE_D;

	opendir (DESTIN_D, $dest_dir) or confess "$Error!\nUnable to open the source directory ($dest_dir) :\n$!\n\n";
	my @files_in_dest_dir	=	grep s/(.*)$ext_2d/$1/, readdir DESTIN_D;
	closedir DESTIN_D;

	for my $file_2d (sort @files_in_dest_dir)
	{
		$files_in_dest{$file_2d}++;
	}

	for my $file_1s (sort @files_in_source_dir)
	{
		if (exists $files_in_dest{$file_1s})
		{
			$translated_ok{$file_1s}++;
		}
		else
		{
			$not_translated{$file_1s}++;
		}
	}

	return ([keys %not_translated], [keys %translated_ok]);
}

###########################################################################################################################################
###														SUB: Ignore_Understructure
###########################################################################################################################################
# Version:			150312.1
# Description:		It takes @lol (a list of lists), the $index of a column and it checks its values. It returns the same list of list
#					but without the ignored rows. Those are starting when the value of the $index-th column is equal to $ignore_regEx and
#					when the value of the $index-th column is equal to $relevant_regEx
# Arguments:		@lol, $index, $ignore_regEx, $relevant_regEx
# Glob vars used:	$Trace_on_Exec
# Used modules:		_Modules::Func_Checks
# Called subs:		Func_Checks::Func_Pre_Checks
# Called by:		?
# Returns:			[@result_table]
# Notes:			eliminates quotation characters and "=escape character quotation character", ignores comment rows (starting with #)
# Assumptions:		-
# Nice to have:		-
###########################################################################################################################################

sub Ignore_Understructure
{
	my $func_descr		=	"Return a list of list without rows to ignore\n(the ones with an attribute having a certain values and the".
		" following till the attribute has again a relevant value)";
	my $caller			=	[caller]	->	[0] . " " . [caller]	->	[2];
	my @argum_details	=	(
								['m', 'e', ['ref $_[0] eq "ARRAY"'],					'1. The list of lists'						],
								['m', 'e', ['Are_Elems_Of( $_[1], [0..$#{$_[0]}] )'],	'2. The index of the column to check'		],
								['m', 'w', ['ref $_[2] == 0'],					'3. The values to be ignored (regular expression)'	],
								['m', 'w', ['ref $_[3] == 0'],					'4. The values to considered (regular expression)'	],
							);

	for (my $ix = 0;	$ix <= $#argum_details;		$ix++)
	{
		last unless (defined $_[$ix] && ref $argum_details[$ix]->[2] eq 'ARRAY');
		my @eval_values	=	map eval $_, @{$argum_details[$ix]->[2]};
		push @{$argum_details[$ix]}, [@eval_values];
	}
	
	Func_Pre_Checks( [@_], 'Ignore_Understructure', [4], $func_descr, [@argum_details], 150312.1, $caller, $Trace_on_Exec );

	my @lol				=	@{+shift};
	my $index			=	shift;
	my $ignore_regEx	=	shift;
	my $relevant_regEx	=	shift;

	my $switch_relevant	=	1;
	my @result_table	=	();
	my %values_vs_bool_ignore	=	(		$ignore_regEx	=>	0,			$relevant_regEx	=>	1,		);

	for my $row (@lol)
	{
		for my $regEx (keys %values_vs_bool_ignore)
		{
			$switch_relevant	=	$values_vs_bool_ignore{$regEx}		if ($row	->	[$index]	=~	/$regEx/);
		}

		push @result_table, $row		if ($switch_relevant);
	}

	return [@result_table];
}

###########################################################################################################################################
###	TODO
###########################################################################################################################################

sub numerically {$a <=> $b}

sub inverse_numerically {$b <=> $a}

1;