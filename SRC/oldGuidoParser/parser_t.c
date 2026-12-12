
/*
 * NoteAbilityPro Music Notation Software
 * Copyright (C) 1992-2026 Keith A. Hamel
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://gnu.org>.
 */

/*  A Bison parser, made from c:\$users\saldvl\source\guido\napars2\parser  */

#define YYDEBUG 1

#define	NUM	258
#define	REAL	259
#define	STRING	260
#define	UNIT	261
#define	ID	262
#define	TAG_ID	263
#define	TAGARG_ID	264
#define	NOTE_ID	265
#define	TNUM	266

// #line 1 "c:\$users\saldvl\source\guido\napars2\parser"

#include <stdlib.h>
#include <stdio.h>
#include <string.h>

#include "guido.h"

#ifndef alloca
#include <stdlib.h>
#define alloca malloc
#endif

#define YYINITDEPTH 150
#define YYMAXDEPTH YYINITDEPTH


// #line 23 "c:\$users\saldvl\source\guido\napars2\parser"
typedef union {         
	long int num;
	double real;
	char* str;
	} YYSTYPE;

#ifndef YYLTYPE
typedef
  struct yyltype
{
      int timestamp;
      int first_line;
      int first_column;
      int last_line;
      int last_column;
      char *text;
   }
  yyltype;

#define YYLTYPE yyltype
#endif

/*HH>>*/
int yyerror(const char*s);
#include "lexyy.c"
/*<<HH*/

#include <stdio.h>

#ifndef __STDC__
// #define const
#endif



#define	YYFINAL		123
#define	YYFLAG		-32768
#define	YYNTBASE	30

#define YYTRANSLATE(x) ((unsigned)(x) <= 266 ? yytranslate[x] : 65)

static const char yytranslate[] = {     0,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,    22,     2,     2,    23,     2,    26,
    27,    17,    20,    14,    21,    18,    19,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,    28,     2,    24,
    29,    25,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
    15,     2,    16,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,    12,     2,    13,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
     2,     2,     2,     2,     2,     1,     2,     3,     4,     5,
     6,     7,     8,     9,    10,    11
};

static const short yyprhs[] = {     0,
     0,     1,     6,     7,    10,    11,    13,    17,    18,    23,
    24,    27,    30,    33,    37,    39,    42,    46,    48,    52,
    54,    58,    60,    63,    67,    71,    73,    76,    79,    81,
    86,    87,    92,    93,    97,    98,   102,   103,   110,   111,
   112,   120,   121,   122,   133,   134,   137,   138,   148,   149,
   152,   153,   158,   160,   165,   166,   172,   173,   182,   184,
   188,   190,   193,   196,   200,   203,   207,   209,   212,   215,
   219,   222,   226,   228,   230,   232,   236,   240,   246,   247
};

static const short yyrhs[] = {    -1,
    12,    31,    33,    13,     0,     0,    32,    34,     0,     0,
    34,     0,    33,    14,    34,     0,     0,    15,    35,    36,
    16,     0,     0,    36,    37,     0,    36,    58,     0,    36,
    43,     0,    40,    17,    11,     0,    38,     0,    38,    18,
     0,    38,    18,    18,     0,    39,     0,    39,    19,     3,
     0,    40,     0,    40,    17,     3,     0,    41,     0,    41,
     3,     0,    41,    20,     3,     0,    41,    21,     3,     0,
    42,     0,    41,    22,     0,    41,    23,     0,    10,     0,
    10,    24,     3,    25,     0,     0,    12,    44,    55,    13,
     0,     0,    37,    46,    53,     0,     0,    61,    47,    45,
     0,     0,    61,    24,    64,    25,    48,    45,     0,     0,
     0,    61,    49,    26,    45,    27,    50,    53,     0,     0,
     0,    61,    24,    64,    25,    51,    26,    45,    27,    52,
    53,     0,     0,    53,    61,     0,     0,    53,    61,    24,
    64,    25,    54,    26,    45,    27,     0,     0,    56,    45,
     0,     0,    55,    14,    57,    45,     0,    61,     0,    61,
    24,    64,    25,     0,     0,    61,    59,    26,    36,    27,
     0,     0,    61,    24,    64,    25,    60,    26,    36,    27,
     0,     8,     0,     8,    28,     3,     0,     3,     0,     3,
     6,     0,    21,     3,     0,    21,     3,     6,     0,    20,
     3,     0,    20,     3,     6,     0,     4,     0,     4,     6,
     0,    21,     4,     0,    21,     4,     6,     0,    20,     4,
     0,    20,     4,     6,     0,     5,     0,     8,     0,    62,
     0,     9,    29,    62,     0,    63,    14,    62,     0,    63,
    14,     9,    29,    62,     0,     0,    63,     0
};

#if YYDEBUG != 0
static const short yyrline[] = { 0,
    42,    43,    44,    44,    46,    46,    47,    49,    50,    52,
    52,    53,    54,    57,    59,    60,    61,    64,    65,    68,
    69,    72,    73,    74,    75,    78,    79,    80,    83,    84,
    86,    86,    88,    89,    89,    90,    90,    91,    91,    91,
    92,    92,    93,    95,    95,    96,    97,    98,   100,   101,
   101,   102,   104,   105,   106,   106,   108,   109,   113,   114,
   117,   118,   119,   120,   121,   122,   123,   124,   125,   126,
   127,   128,   129,   130,   133,   134,   135,   136,   139,   140
};

static const char * const yytname[] = {   "$",
"error","$illegal.","NUM","REAL","STRING","UNIT","ID","TAG_ID","TAGARG_ID","NOTE_ID",
"TNUM","'{'","'}'","','","'['","']'","'*'","'.'","'/'","'+'",
"'-'","'#'","'&'","'<'","'>'","'('","')'","':'","'='","notesegm",
"@1","@2","seqlist","noteseq","@3","cnotelist","dotnote","durnote","facnote","regnote",
"acnote","note","chord","@4","ch_note","@5","@6","@7","@8","@9",
"@10","@11","taglist","@12","ch_notelist","@13","@14","tag","@15","@16",
"tagid","targ","targ_list","targ_e_list",""
};
#endif

static const short yyr1[] = {     0,
    31,    30,    32,    30,    33,    33,    33,    35,    34,    36,
    36,    36,    36,    37,    37,    37,    37,    38,    38,    39,
    39,    40,    40,    40,    40,    41,    41,    41,    42,    42,
    44,    43,    46,    45,    47,    45,    48,    45,    49,    50,
    45,    51,    52,    45,    53,    53,    54,    53,    56,    55,
    57,    55,    58,    58,    59,    58,    60,    58,    61,    61,
    62,    62,    62,    62,    62,    62,    62,    62,    62,    62,
    62,    62,    62,    62,    63,    63,    63,    63,    64,    64
};

static const short yyr2[] = {     0,
     0,     4,     0,     2,     0,     1,     3,     0,     4,     0,
     2,     2,     2,     3,     1,     2,     3,     1,     3,     1,
     3,     1,     2,     3,     3,     1,     2,     2,     1,     4,
     0,     4,     0,     3,     0,     3,     0,     6,     0,     0,
     7,     0,     0,    10,     0,     2,     0,     9,     0,     2,
     0,     4,     1,     4,     0,     5,     0,     8,     1,     3,
     1,     2,     2,     3,     2,     3,     1,     2,     2,     3,
     2,     3,     1,     1,     1,     3,     3,     5,     0,     1
};

static const short yydefact[] = {     3,
     1,     0,     5,     8,     4,     0,     6,    10,     2,     0,
     0,     7,    59,    29,    31,     9,    11,    15,    18,    20,
    22,    26,    13,    12,    53,     0,     0,    49,    16,     0,
     0,    23,     0,     0,    27,    28,    79,     0,    60,     0,
     0,     0,    17,    19,    21,    14,    24,    25,    61,    67,
    73,    74,     0,     0,     0,    75,    80,     0,    10,    30,
    32,    51,    33,    50,    35,    62,    68,     0,    65,    71,
    63,    69,     0,    54,     0,     0,    45,    79,     0,     0,
    76,    66,    72,    64,    70,     0,    77,     0,    56,    52,
    34,     0,    36,     0,     0,    10,    46,    37,     0,    78,
     0,    79,     0,     0,    40,    58,     0,    38,     0,    45,
    47,     0,    41,     0,    43,     0,    45,     0,    44,    48,
     0,     0,     0
};

static const short yydefgoto[] = {   121,
     3,     2,     6,     5,     8,    11,    63,    18,    19,    20,
    21,    22,    23,    28,    64,    77,    79,   103,    80,   110,
   104,   117,    91,   114,    41,    42,    76,    24,    38,    88,
    65,    56,    57,    58
};

static const short yypact[] = {     0,
-32768,    19,    19,-32768,-32768,     9,-32768,-32768,-32768,    19,
    61,-32768,    30,    23,-32768,-32768,-32768,    48,    55,    64,
     4,-32768,-32768,-32768,   -16,    79,    80,-32768,    66,    82,
     8,-32768,    83,    84,-32768,-32768,    40,    63,-32768,    67,
    62,    49,-32768,-32768,-32768,-32768,-32768,-32768,    87,    88,
-32768,-32768,    68,    59,    75,-32768,    74,    70,-32768,-32768,
-32768,-32768,-32768,-32768,    46,-32768,-32768,    33,    90,    92,
    93,    94,    47,    77,     5,    49,-32768,    40,    49,    78,
-32768,-32768,-32768,-32768,-32768,    72,-32768,    81,-32768,-32768,
    97,    85,-32768,    49,    33,-32768,    89,    86,    91,-32768,
     6,    40,    49,    95,-32768,-32768,    98,-32768,    49,-32768,
-32768,    99,    97,    96,-32768,    49,-32768,   100,    97,-32768,
   106,   109,-32768
};

static const short yypgoto[] = {-32768,
-32768,-32768,-32768,    18,-32768,   -56,   -10,-32768,-32768,-32768,
-32768,-32768,-32768,-32768,   -74,-32768,-32768,-32768,-32768,-32768,
-32768,-32768,   -71,-32768,-32768,-32768,-32768,-32768,-32768,-32768,
   -11,   -64,-32768,   -72
};


#define	YYLAST		127


static const short yytable[] = {    25,
    17,    90,    75,    81,    93,    92,    32,    37,    87,   -55,
    45,     1,    13,    13,    14,    14,    15,    15,    46,    99,
     7,     9,    10,    33,    34,    35,    36,    12,   108,   107,
   100,    89,   106,     4,   112,    49,    50,    51,   113,   101,
    52,   118,    49,    50,    51,   119,    27,    52,    53,    49,
    50,    51,    54,    55,    52,    86,    13,    26,    14,    54,
    55,    69,    70,    25,    17,    29,    54,    55,    13,    78,
    14,   -39,    15,    30,    61,    62,    16,    71,    72,    97,
    31,    39,    40,    43,    44,    47,    48,    73,    59,    25,
    17,    60,    66,    67,    74,    82,    68,    83,    84,    85,
    95,    97,   -57,    94,    13,   122,    96,    97,   123,    98,
     0,   -42,   102,     0,     0,     0,     0,   105,     0,     0,
   109,   116,   111,     0,     0,   115,   120
};

static const short yycheck[] = {    11,
    11,    76,    59,    68,    79,    78,     3,    24,    73,    26,
     3,    12,     8,     8,    10,    10,    12,    12,    11,    94,
     3,    13,    14,    20,    21,    22,    23,    10,   103,   102,
    95,    27,    27,    15,   109,     3,     4,     5,   110,    96,
     8,   116,     3,     4,     5,   117,    24,     8,     9,     3,
     4,     5,    20,    21,     8,     9,     8,    28,    10,    20,
    21,     3,     4,    75,    75,    18,    20,    21,     8,    24,
    10,    26,    12,    19,    13,    14,    16,     3,     4,    91,
    17,     3,     3,    18,     3,     3,     3,    14,    26,   101,
   101,    25,     6,     6,    25,     6,    29,     6,     6,     6,
    29,   113,    26,    26,     8,     0,    26,   119,     0,    25,
    -1,    26,    24,    -1,    -1,    -1,    -1,    27,    -1,    -1,
    26,    26,    25,    -1,    -1,    27,    27
};
#define YYPURE 1

/* -*-C-*-  Note some compilers choke on comments on `// #line' lines.  */
// #line 3 "bison.simple"

/* Skeleton output parser for bison,
   Copyright (C) 1984, 1989, 1990 Bob Corbett and Richard Stallman

   This program is free software; you can redistribute it and/or modify
   it under the terms of the GNU General Public License as published by
   the Free Software Foundation; either version 1, or (at your option)
   any later version.

   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
   GNU General Public License for more details.

   You should have received a copy of the GNU General Public License
   along with this program; if not, write to the Free Software
   Foundation, Inc., 675 Mass Ave, Cambridge, MA 02139, USA.  */


#ifndef alloca
#ifdef __GNUC__
#define alloca __builtin_alloca
#else /* Not GNU C.  */
#if (!defined (__STDC__) && defined (sparc)) || defined (__sparc__)
#include <alloca.h>
#else /* Not sparc */
#ifdef MSDOS
#include <malloc.h>
#endif /* MSDOS */
#endif /* Not sparc.  */
#endif /* Not GNU C.  */
#endif /* alloca not defined.  */

/* This is the parser code that is written into each bison parser
  when the %semantic_parser declaration is not specified in the grammar.
  It was written by Richard Stallman by simplifying the hairy parser
  used when %semantic_parser is specified.  */

/* Note: there must be only one dollar sign in this file.
   It is replaced by the list of actions, each action
   as one case of the switch.  */

#define yyerrok		(yyerrstatus = 0)
#define yyclearin	(yychar = YYEMPTY)
#define YYEMPTY		-2
#define YYEOF		0
#define YYACCEPT	return(0)
#define YYABORT 	return(1)
#define YYERROR		goto yyerrlab1
/* Like YYERROR except do call yyerror.
   This remains here temporarily to ease the
   transition to the new meaning of YYERROR, for GCC.
   Once GCC version 2 has supplanted version 1, this can go.  */
#define YYFAIL		goto yyerrlab
#define YYRECOVERING()  (!!yyerrstatus)
#define YYBACKUP(token, value) \
do								\
  if (yychar == YYEMPTY && yylen == 1)				\
    { yychar = (token), yylval = (value);			\
      yychar1 = YYTRANSLATE (yychar);				\
      YYPOPSTACK;						\
      goto yybackup;						\
    }								\
  else								\
    { yyerror ("syntax error: cannot back up"); YYERROR; }	\
while (0)

#define YYTERROR	1
#define YYERRCODE	256

#ifndef YYPURE
#define YYLEX		yylex()
#endif

#ifdef YYPURE
#ifdef YYLSP_NEEDED
#define YYLEX		yylex(&yylval, &yylloc)
#else
#define YYLEX		yylex(&yylval)
#endif
#endif

/* If nonreentrant, generate the variables here */

#ifndef YYPURE

int	yychar;			/*  the lookahead symbol		*/
YYSTYPE	yylval;			/*  the semantic value of the		*/
				/*  lookahead symbol			*/

#ifdef YYLSP_NEEDED
YYLTYPE yylloc;			/*  location data for the lookahead	*/
				/*  symbol				*/
#endif

int yynerrs;			/*  number of parse errors so far       */
#endif  /* not YYPURE */

#if YYDEBUG != 0
int yydebug;			/*  nonzero means print parse trace	*/
/* Since this is uninitialized, it does not stop multiple parsers
   from coexisting.  */
#endif

/*  YYINITDEPTH indicates the initial size of the parser's stacks	*/

#ifndef	YYINITDEPTH
#define YYINITDEPTH 200
#endif

/*  YYMAXDEPTH is the maximum size the stacks can grow to
    (effective only if the built-in stack extension method is used).  */

#if YYMAXDEPTH == 0
#undef YYMAXDEPTH
#endif

#ifndef YYMAXDEPTH
#define YYMAXDEPTH 10000
#endif

#ifndef __cplusplus

/* This is the most reliable way to avoid incompatibilities
   in available built-in functions on various systems.  */
static void
__yy_bcopy (from, to, count)
     char *from;
     char *to;
     int count;
{
  char *f = from;
  char *t = to;
  int i = count;

  while (i-- > 0)
    *t++ = *f++;
}

#else /* __cplusplus */

/* This is the most reliable way to avoid incompatibilities
   in available built-in functions on various systems.  */
static void
__yy_bcopy (char *from, char *to, int count)
{
  char *f = from;
  char *t = to;
  int i = count;

  while (i-- > 0)
    *t++ = *f++;
}

#endif

// #line 160 "bison.simple"
int
yyparse()
{
  int yystate;
  int yyn;
  short *yyssp;
  YYSTYPE *yyvsp;
  int yyerrstatus;	/*  number of tokens to shift before error messages enabled */
  int yychar1;		/*  lookahead token as an internal (translated) token number */

  short	yyssa[YYINITDEPTH];	/*  the state stack			*/
  YYSTYPE yyvsa[YYINITDEPTH];	/*  the semantic value stack		*/

  short *yyss = yyssa;		/*  refer to the stacks thru separate pointers */
  YYSTYPE *yyvs = yyvsa;	/*  to allow yyoverflow to reallocate them elsewhere */

#ifdef YYLSP_NEEDED
  YYLTYPE *yyls = yylsa;
  YYLTYPE *yylsp;
  YYLTYPE yylsa[YYINITDEPTH];	/*  the location stack			*/

#define YYPOPSTACK   (yyvsp--, yysp--, yylsp--)
#else
#define YYPOPSTACK   (yyvsp--, yysp--)
#endif

  int yystacksize = YYINITDEPTH;

#ifdef YYPURE
  int yychar;
  YYSTYPE yylval;
  int yynerrs;
#ifdef YYLSP_NEEDED
  YYLTYPE yylloc;
#endif
#endif

  YYSTYPE yyval;		/*  the variable used to return		*/
				/*  semantic values from the action	*/
				/*  routines				*/

  int yylen;

#if YYDEBUG != 0
  if (yydebug)
    fprintf(stderr, "Starting parse\n");
#endif

  yystate = 0;
  yyerrstatus = 0;
  yynerrs = 0;
  yychar = YYEMPTY;		/* Cause a token to be read.  */

  /* Initialize stack pointers.
     Waste one element of value and location stack
     so that they stay on the same level as the state stack.  */

  yyssp = yyss - 1;
  yyvsp = yyvs;
#ifdef YYLSP_NEEDED
  yylsp = yyls;
#endif

/* Push a new state, which is found in  yystate  .  */
/* In all cases, when you get here, the value and location stacks
   have just been pushed. so pushing a state here evens the stacks.  */
yynewstate:

  *++yyssp = yystate;

  if (yyssp >= yyss + yystacksize - 1)
    {
      /* Give user a chance to reallocate the stack */
      /* Use copies of these so that the &'s don't force the real ones into memory. */
      YYSTYPE *yyvs1 = yyvs;
      short *yyss1 = yyss;
#ifdef YYLSP_NEEDED
      YYLTYPE *yyls1 = yyls;
#endif

      /* Get the current used size of the three stacks, in elements.  */
      int size = (int)(yyssp - yyss + 1);

#ifdef yyoverflow
      /* Each stack pointer address is followed by the size of
	 the data in use in that stack, in bytes.  */
      yyoverflow("parser stack overflow",
		 &yyss1, size * sizeof (*yyssp),
		 &yyvs1, size * sizeof (*yyvsp),
#ifdef YYLSP_NEEDED
		 &yyls1, size * sizeof (*yylsp),
#endif
		 &yystacksize);

      yyss = yyss1; yyvs = yyvs1;
#ifdef YYLSP_NEEDED
      yyls = yyls1;
#endif
#else /* no yyoverflow */
      /* Extend the stack our own way.  */
      if (yystacksize >= YYMAXDEPTH)
	{
	  yyerror("parser stack overflow");
	  return 2;
	}
      yystacksize *= 2;
      if (yystacksize > YYMAXDEPTH)
	yystacksize = YYMAXDEPTH;
      yyss = (short *) alloca (yystacksize * sizeof (*yyssp));
      __yy_bcopy ((char *)yyss1, (char *)yyss, size * sizeof (*yyssp));
      yyvs = (YYSTYPE *) alloca (yystacksize * sizeof (*yyvsp));
      __yy_bcopy ((char *)yyvs1, (char *)yyvs, size * sizeof (*yyvsp));
#ifdef YYLSP_NEEDED
      yyls = (YYLTYPE *) alloca (yystacksize * sizeof (*yylsp));
      __yy_bcopy ((char *)yyls1, (char *)yyls, size * sizeof (*yylsp));
#endif
#endif /* no yyoverflow */

      yyssp = yyss + size - 1;
      yyvsp = yyvs + size - 1;
#ifdef YYLSP_NEEDED
      yylsp = yyls + size - 1;
#endif

#if YYDEBUG != 0
      if (yydebug)
	fprintf(stderr, "Stack size increased to %d\n", yystacksize);
#endif

      if (yyssp >= yyss + yystacksize - 1)
	YYABORT;
    }

#if YYDEBUG != 0
  if (yydebug)
    fprintf(stderr, "Entering state %d\n", yystate);
#endif

 yybackup:

/* Do appropriate processing given the current state.  */
/* Read a lookahead token if we need one and don't already have one.  */
/* yyresume: */

  /* First try to decide what to do without reference to lookahead token.  */

  yyn = yypact[yystate];
  if (yyn == YYFLAG)
    goto yydefault;

  /* Not known => get a lookahead token if don't already have one.  */

  /* yychar is either YYEMPTY or YYEOF
     or a valid token in external form.  */

  if (yychar == YYEMPTY)
    {
#if YYDEBUG != 0
      if (yydebug)
	fprintf(stderr, "Reading a token: ");
#endif
      yychar = YYLEX;
    }

  /* Convert token to internal form (in yychar1) for indexing tables with */

  if (yychar <= 0)		/* This means end of input. */
    {
      yychar1 = 0;
      yychar = YYEOF;		/* Don't call YYLEX any more */

#if YYDEBUG != 0
      if (yydebug)
	fprintf(stderr, "Now at end of input.\n");
#endif
    }
  else
    {
      yychar1 = YYTRANSLATE(yychar);

#if YYDEBUG != 0
      if (yydebug)
	fprintf(stderr, "Next token is %d (%s)\n", yychar, yytname[yychar1]);
#endif
    }

  yyn += yychar1;
  if (yyn < 0 || yyn > YYLAST || yycheck[yyn] != yychar1)
    goto yydefault;

  yyn = yytable[yyn];

  /* yyn is what to do for this token type in this state.
     Negative => reduce, -yyn is rule number.
     Positive => shift, yyn is new state.
       New state is final state => don't bother to shift,
       just return success.
     0, or most negative number => error.  */

  if (yyn < 0)
    {
      if (yyn == YYFLAG)
	goto yyerrlab;
      yyn = -yyn;
      goto yyreduce;
    }
  else if (yyn == 0)
    goto yyerrlab;

  if (yyn == YYFINAL)
    YYACCEPT;

  /* Shift the lookahead token.  */

#if YYDEBUG != 0
  if (yydebug)
    fprintf(stderr, "Shifting token %d (%s), ", yychar, yytname[yychar1]);
#endif

  /* Discard the token being shifted unless it is eof.  */
  if (yychar != YYEOF)
    yychar = YYEMPTY;

  *++yyvsp = yylval;
#ifdef YYLSP_NEEDED
  *++yylsp = yylloc;
#endif

  /* count tokens shifted since error; after three, turn off error status.  */
  if (yyerrstatus) yyerrstatus--;

  yystate = yyn;
  goto yynewstate;

/* Do the default action for the current state.  */
yydefault:

  yyn = yydefact[yystate];
  if (yyn == 0)
    goto yyerrlab;

/* Do a reduction.  yyn is the number of a rule to reduce with.  */
yyreduce:
  yylen = yyr2[yyn];
  yyval = yyvsp[1-yylen]; /* implement default value of the action */

#if YYDEBUG != 0
  if (yydebug)
    {
      int i;

      fprintf (stderr, "Reducing via rule %d (line %d), ",
	       yyn, yyrline[yyn]);

      /* Print the symboles being reduced, and their result.  */
      for (i = yyprhs[yyn]; yyrhs[i] > 0; i++)
	fprintf (stderr, "%s ", yytname[yyrhs[i]]);
      fprintf (stderr, " -> %s\n", yytname[yyr1[yyn]]);
    }
#endif


  switch (yyn) {

case 1:
// #line 42 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_INIT_SEGM ;
    break;}
case 2:
// #line 43 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_EXIT_SEGM ;
    break;}
case 3:
// #line 44 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_INIT_SEGM ;
    break;}
case 4:
// #line 44 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_EXIT_SEGM ;
    break;}
case 6:
// #line 46 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_APP_SEQ ;
    break;}
case 7:
// #line 47 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_APP_SEQ ;
    break;}
case 8:
// #line 49 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_INIT_SEQ ;
    break;}
case 9:
// #line 50 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_EXIT_SEQ ;
    break;}
case 11:
// #line 52 "c:\$users\saldvl\source\guido\napars2\parser"
{  GD_APP_NT  ;
    break;}
case 13:
// #line 54 "c:\$users\saldvl\source\guido\napars2\parser"
{  GD_APP_CH  ;
    break;}
case 14:
// #line 58 "c:\$users\saldvl\source\guido\napars2\parser"
{  GD_ABSDUR_NT(yyvsp[0].num) ;
    break;}
case 16:
// #line 60 "c:\$users\saldvl\source\guido\napars2\parser"
{  GD_DOT_NT  ;
    break;}
case 17:
// #line 61 "c:\$users\saldvl\source\guido\napars2\parser"
{  GD_DDOT_NT ;
    break;}
case 19:
// #line 65 "c:\$users\saldvl\source\guido\napars2\parser"
{  GD_DENOM_NT(yyvsp[0].num)  ;
    break;}
case 21:
// #line 69 "c:\$users\saldvl\source\guido\napars2\parser"
{  GD_ENUM_NT(yyvsp[0].num)  ;
    break;}
case 23:
// #line 73 "c:\$users\saldvl\source\guido\napars2\parser"
{  GD_OCT_NT((int)yyvsp[0].num) ;
    break;}
case 24:
// #line 74 "c:\$users\saldvl\source\guido\napars2\parser"
{  GD_OCT_NT((int)yyvsp[0].num)  ;
    break;}
case 25:
// #line 75 "c:\$users\saldvl\source\guido\napars2\parser"
{  GD_OCT_NT((int)-yyvsp[0].num) ;
    break;}
case 26:
// #line 78 "c:\$users\saldvl\source\guido\napars2\parser"
{ ;
    break;}
case 27:
// #line 79 "c:\$users\saldvl\source\guido\napars2\parser"
{  GD_SH_NT  ;
    break;}
case 28:
// #line 80 "c:\$users\saldvl\source\guido\napars2\parser"
{  GD_FL_NT  ;
    break;}
case 29:
// #line 83 "c:\$users\saldvl\source\guido\napars2\parser"
{  GD_NT(yyvsp[0].str); free(yyvsp[0].str);  ;
    break;}
case 30:
// #line 84 "c:\$users\saldvl\source\guido\napars2\parser"
{  GD_NT(yyvsp[-3].str); free(yyvsp[-3].str);  ;
    break;}
case 31:
// #line 86 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_INIT_CH ;
    break;}
case 33:
// #line 88 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_CH_APP_NT ;
    break;}
case 35:
// #line 89 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_ADD ; GD_TAG_END ;
    break;}
case 37:
// #line 90 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_ADD ; GD_TAG_END ;
    break;}
case 39:
// #line 91 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_ADD ;
    break;}
case 40:
// #line 91 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_END ;
    break;}
case 42:
// #line 92 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_ADD ;
    break;}
case 43:
// #line 93 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_END ;
    break;}
case 46:
// #line 96 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_ADD ; GD_TAG_END ;
    break;}
case 47:
// #line 97 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_ADD ; GD_TAG_END ;
    break;}
case 48:
// #line 98 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_END ;
    break;}
case 49:
// #line 100 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_CH_INIT_VOICE ;
    break;}
case 51:
// #line 101 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_CH_INIT_VOICE ;
    break;}
case 53:
// #line 104 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_ADD ; GD_TAG_END ;
    break;}
case 54:
// #line 105 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_ADD ; GD_TAG_END ;
    break;}
case 55:
// #line 106 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_ADD; GD_TAG_RANGE ;
    break;}
case 56:
// #line 107 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_END ;
    break;}
case 57:
// #line 108 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_ADD; GD_TAG_RANGE ;
    break;}
case 58:
// #line 110 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_END ;
    break;}
case 59:
// #line 113 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_START(yyvsp[0].str,0); free(yyvsp[0].str); ;
    break;}
case 60:
// #line 114 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_START(yyvsp[-2].str,yyvsp[0].num); free(yyvsp[-2].str); ;
    break;}
case 61:
// #line 117 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_NARG(yyvsp[0].num) ;
    break;}
case 62:
// #line 118 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_NARG(yyvsp[-1].num); GD_TAG_ARG_UNIT(yyvsp[0].str); free(yyvsp[0].str); ;
    break;}
case 63:
// #line 119 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_NARG(-yyvsp[0].num) ;
    break;}
case 64:
// #line 120 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_NARG(-yyvsp[-1].num); GD_TAG_ARG_UNIT(yyvsp[0].str); free(yyvsp[0].str); ;
    break;}
case 65:
// #line 121 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_NARG(yyvsp[0].num) ;
    break;}
case 66:
// #line 122 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_NARG(yyvsp[-1].num); GD_TAG_ARG_UNIT(yyvsp[0].str); free(yyvsp[0].str); ;
    break;}
case 67:
// #line 123 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_RARG(yyvsp[0].real) ;
    break;}
case 68:
// #line 124 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_RARG(yyvsp[-1].real); GD_TAG_ARG_UNIT(yyvsp[0].str); free(yyvsp[0].str); ;
    break;}
case 69:
// #line 125 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_RARG(-yyvsp[0].real) ;
    break;}
case 70:
// #line 126 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_RARG(-yyvsp[-1].real); GD_TAG_ARG_UNIT(yyvsp[0].str); free(yyvsp[0].str); ;
    break;}
case 71:
// #line 127 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_RARG(yyvsp[0].real) ;
    break;}
case 72:
// #line 128 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_RARG(yyvsp[-1].real); GD_TAG_ARG_UNIT(yyvsp[0].str); free(yyvsp[0].str); ;
    break;}
case 73:
// #line 129 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_SARG(yyvsp[0].str); free(yyvsp[0].str); ;
    break;}
case 74:
// #line 130 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_TARG(yyvsp[0].str); free(yyvsp[0].str); ;
    break;}
case 75:
// #line 133 "c:\$users\saldvl\source\guido\napars2\parser"
{   char empty[] = "";
    GD_TAG_ADD_ARG(empty); ;
    break;}
case 76:
// #line 134 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_ADD_ARG(yyvsp[-2].str); free(yyvsp[-2].str); ;
    break;}
case 77:
// #line 135 "c:\$users\saldvl\source\guido\napars2\parser"
{   char empty[] = "";
    GD_TAG_ADD_ARG(empty); ;
    break;}
case 78:
// #line 136 "c:\$users\saldvl\source\guido\napars2\parser"
{ GD_TAG_ADD_ARG(yyvsp[-2].str); free(yyvsp[-2].str); ;
    break;}
}
   /* the action file gets copied in in place of this dollarsign */
// #line 423 "bison.simple"

  yyvsp -= yylen;
  yyssp -= yylen;
#ifdef YYLSP_NEEDED
  yylsp -= yylen;
#endif

#if YYDEBUG != 0
  if (yydebug)
    {
      short *ssp1 = yyss - 1;
      fprintf (stderr, "state stack now");
      while (ssp1 != yyssp)
	fprintf (stderr, " %d", *++ssp1);
      fprintf (stderr, "\n");
    }
#endif

  *++yyvsp = yyval;

#ifdef YYLSP_NEEDED
  yylsp++;
  if (yylen == 0)
    {
      yylsp->first_line = yylloc.first_line;
      yylsp->first_column = yylloc.first_column;
      yylsp->last_line = (yylsp-1)->last_line;
      yylsp->last_column = (yylsp-1)->last_column;
      yylsp->text = 0;
    }
  else
    {
      yylsp->last_line = (yylsp+yylen-1)->last_line;
      yylsp->last_column = (yylsp+yylen-1)->last_column;
    }
#endif

  /* Now "shift" the result of the reduction.
     Determine what state that goes to,
     based on the state we popped back to
     and the rule number reduced by.  */

  yyn = yyr1[yyn];

  yystate = yypgoto[yyn - YYNTBASE] + *yyssp;
  if (yystate >= 0 && yystate <= YYLAST && yycheck[yystate] == *yyssp)
    yystate = yytable[yystate];
  else
    yystate = yydefgoto[yyn - YYNTBASE];

  goto yynewstate;

yyerrlab:   /* here on detecting error */

  if (! yyerrstatus)
    /* If not already recovering from an error, report this error.  */
    {
      ++yynerrs;

#ifdef YYERROR_VERBOSE
      yyn = yypact[yystate];

      if (yyn > YYFLAG && yyn < YYLAST)
	{
	  int size = 0;
	  char *msg;
	  int x, count;

	  count = 0;
	  for (x = 0; x < (sizeof(yytname) / sizeof(char *)); x++)
	    if (yycheck[x + yyn] == x)
	      size += strlen(yytname[x]) + 15, count++;
	  msg = (char *) xmalloc(size + 15);
	  strcpy(msg, "parse error");

	  if (count < 5)
	    {
	      count = 0;
	      for (x = 0; x < (sizeof(yytname) / sizeof(char *)); x++)
		if (yycheck[x + yyn] == x)
		  {
		    strcat(msg, count == 0 ? ", expecting `" : " or `");
		    strcat(msg, yytname[x]);
		    strcat(msg, "'");
		    count++;
		  }
	    }
	  yyerror(msg);
	  free(msg);
	}
      else
#endif /* YYERROR_VERBOSE */
	yyerror("parse error");
    }

yyerrlab1:   /* here on error raised explicitly by an action */

  if (yyerrstatus == 3)
    {
      /* if just tried and failed to reuse lookahead token after an error, discard it.  */

      /* return failure if at end of input */
      if (yychar == YYEOF)
	YYABORT;

#if YYDEBUG != 0
      if (yydebug)
	fprintf(stderr, "Discarding token %d (%s).\n", yychar, yytname[yychar1]);
#endif

      yychar = YYEMPTY;
    }

  /* Else will try to reuse lookahead token
     after shifting the error token.  */

  yyerrstatus = 3;		/* Each real token shifted decrements this */

  goto yyerrhandle;

yyerrdefault:  /* current state does not do anything special for the error token. */

#if 0
  /* This is wrong; only states that explicitly want error tokens
     should shift them.  */
  yyn = yydefact[yystate];  /* If its default is to accept any token, ok.  Otherwise pop it.*/
  if (yyn) goto yydefault;
#endif

yyerrpop:   /* pop the current state because it cannot handle the error token */

  if (yyssp == yyss) YYABORT;
  yyvsp--;
  yystate = *--yyssp;
#ifdef YYLSP_NEEDED
  yylsp--;
#endif

#if YYDEBUG != 0
  if (yydebug)
    {
      short *ssp1 = yyss - 1;
      fprintf (stderr, "Error: state stack now");
      while (ssp1 != yyssp)
	fprintf (stderr, " %d", *++ssp1);
      fprintf (stderr, "\n");
    }
#endif

yyerrhandle:

  yyn = yypact[yystate];
  if (yyn == YYFLAG)
    goto yyerrdefault;

  yyn += YYTERROR;
  if (yyn < 0 || yyn > YYLAST || yycheck[yyn] != YYTERROR)
    goto yyerrdefault;

  yyn = yytable[yyn];
  if (yyn < 0)
    {
      if (yyn == YYFLAG)
	goto yyerrpop;
      yyn = -yyn;
      goto yyreduce;
    }
  else if (yyn == 0)
    goto yyerrpop;

  if (yyn == YYFINAL)
    YYACCEPT;

#if YYDEBUG != 0
  if (yydebug)
    fprintf(stderr, "Shifting error token, ");
#endif

  *++yyvsp = yylval;
#ifdef YYLSP_NEEDED
  *++yylsp = yylloc;
#endif

  yystate = yyn;
  goto yynewstate;
}

// #line 144 "c:\$users\saldvl\source\guido\napars2\parser"

/* #include "lexyy.c" */

/* Bison-Fehlerroutine */
int yyerror(const char*s) {
  return ERROR(s);
  }

