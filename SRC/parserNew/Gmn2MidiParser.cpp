/*
	GUIDO Library
	Copyright (C) 2002  Holger Hoos, Juergen Kilian, Kai Renz

	This library is free software; you can redistribute it and/or
	modify it under the terms of the GNU Lesser General Public
	License as published by the Free Software Foundation; either
	version 2.1 of the License, or (at your option) any later version.

	This library is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
	Lesser General Public License for more details.

	You should have received a copy of the GNU Lesser General Public
	License along with this library; if not, write to the Free Software
	Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA

*/

#include "guido.h"
#include "strlist.h" 

#include "Gmn2MidiParser.h"

/* NoteAbility interface */
#include "naguido.h"


//#include "Gmn2Midi.h"
#include <string.h>
#include <stdlib.h>


extern Gmn2Midi* myGmn2Midi;

/* -------------------------------------------------
	APPLICATION SPECIFIC SECTIONS:

	the following part has to be adapted for the
	application which is to use the GUIDO parser module
	------------------------------------------------- */

/* --- interface variables: --- */

/* rtp auto increase on note append on/off */
int rtp_auto_inc=1;

/* --- state variables: --- */

/* current segment properties: */
long int sg_num_voices = 0; /* voices counter */
long int sg_num_notes = 0; /* notes counter */
long int sg_num_tags = 0; /* tags counter */

/* rel. dur. of current segment: */
long int sg_enum = 0;
long int sg_denom = 1;

/* current sequence (voice) properties: */
long int sq_num_notes = 0;  /* note counter */
long int sq_num_tags = 0;   /* tag counter */
long int sq_max_voices = 0; /* max chord voices counter */

/* rel. time pos within current voice: */
long int rtp_enum = 0;
long int rtp_denom = 1;
/* rel. time pos within current voice before last note: */
long int last_rtp_enum = 0;
long int last_rtp_denom = 1;
/* rel. time pos offset when within chord: */
long int rtp_ch_enum = 0;
long int rtp_ch_denom = 1;

/* current note properties: */
int nt_dotMode=0;	/* number of dots seen */
int nt_enumSet=0; /* enum of rel.dur explicitely specified? */

/* root pc, octave and accidentals of current / last note: */
int nt_pc=0;
int nt_oct=1;
int nt_acc=0;

/* rel. dur. of current / last note: */
long int nt_enum=0;
long int nt_denom=1;

/* current chord properties: */
int ch_num_notes=0;	/* number notes in chord */

/* rel. dur. of current chord: */
long int ch_enum=0;
long int ch_denom=1;

/* notes to pitch class table */
// jk: NOTE_C ... is defined as enum including EMPTY and REST -> size of tabel == 14
static short note2pcTable [14];

/* --- specific initialization code, to be implemented by applications */
void gd_imp_init(void) 
{
	initStrLists();
	note2pcTable[NOTE_C]= 0;
	note2pcTable[NOTE_CIS]= 1;
	note2pcTable[NOTE_D]= 2;
	note2pcTable[NOTE_DIS]= 3;
	note2pcTable[NOTE_E]= 4;
	note2pcTable[NOTE_F]= 5;
	note2pcTable[NOTE_FIS]= 6;
	note2pcTable[NOTE_G]= 7;
	note2pcTable[NOTE_GIS]= 8;
	note2pcTable[NOTE_A]= 9;
	note2pcTable[NOTE_AIS]= 10;
	note2pcTable[NOTE_H]= 11;
}

/* --- specific cleanup code, to be implemented by applications */
void gd_imp_exit(void){
	freeStrLists();
}


/* --- action functions: --- */

void gd_noteInit (char *id) {
DEBUG(
  printf("note %s (=%i)\n", id, gd_noteName2pc(id));
)
	nt_pc = gd_noteName2pc(id);
	nt_acc=0;
}

void gd_noteAcc (int n) {
DEBUG(
  printf("acc %i\n", n);
)
	nt_acc += n;
}

void gd_noteOct (int n) {
DEBUG(
	printf("oct %i\n", n);
)
	nt_oct = n;
}

void gd_noteEnum (long int n) {
DEBUG(
  printf("enum %li\n", n);
)
	nt_enum=n;
	nt_denom=1;
	nt_enumSet=1;
	nt_dotMode = 0;
}

void gd_noteDenom (long int n) {
DEBUG(
  printf("denom %li\n", n);
)
	nt_denom=n;
	if(!nt_enumSet)
		nt_enum=1;
	nt_dotMode = 0;
}

void gd_noteDot(void) {
DEBUG(
  printf("dot\n");
)
	nt_dotMode = 1;
 }

void gd_noteDdot(void) {
DEBUG(
  printf("dot\n");
)
	nt_dotMode = 2;
}

void gd_seqAppendNote (void) {
  long int d,e;

DEBUG(
  printf("app note (rtp=%li/%li)\n", rtp_enum, rtp_denom);
)
	switch (nt_dotMode) {
	 case 1: e = nt_enum *3; d = nt_denom *2; break;
	 case 2: e = nt_enum *7; d = nt_denom *4; break;
	 default: e=nt_enum; d=nt_denom;
	 }
	gd_fracNorm(&e,&d);

  if(parse_mode == PARSE_MODE_ALL || parse_mode == PARSE_MODE_PHASE_2)
  	na_seqAppendNote(nt_pc,nt_oct,nt_acc,
									 nt_enum,nt_denom,nt_dotMode,
									 rtp_enum, rtp_denom);

	if(rtp_auto_inc) {
		last_rtp_enum = rtp_enum;
		last_rtp_denom = rtp_denom;
		gd_fracAdd(&rtp_enum, &rtp_denom, e,d);
		}

	nt_enumSet=0;
	sq_num_notes++;
}

void gd_chordInit(void) {
DEBUG(
  printf("init chord\n");
)
	ch_enum = 0;
	ch_denom = 1;
	ch_num_notes = 0;

  if(parse_mode == PARSE_MODE_ALL || parse_mode == PARSE_MODE_PHASE_2)
    na_chordInit(rtp_enum, rtp_denom);
}

void gd_chordInitNote(void) {
DEBUG(
  printf("chord init note\n");
)
	rtp_ch_enum = 0;
	rtp_ch_denom = 1;
}

void gd_chordAppendNote(void) {
	long int d,e;

DEBUG(
	printf("chord app note\n");
)
  switch (nt_dotMode) {
	 case 1: e = nt_enum *3; d = nt_denom *2; break;
	 case 2: e = nt_enum *7; d = nt_denom *4; break;
	 default: e=nt_enum; d=nt_denom;
	}

  if(parse_mode == PARSE_MODE_ALL || parse_mode == PARSE_MODE_PHASE_2)
  	na_seqAppendNote(nt_pc,nt_oct,nt_acc,
									 nt_enum,nt_denom,nt_dotMode,
									 rtp_enum, rtp_denom);

	gd_fracNorm(&e,&d);
	if (gd_fracCmp(e,d, ch_enum, ch_denom) > 0) {
	 ch_enum=e;
	 ch_denom=d;
	 }

	rtp_ch_enum = e;
	rtp_ch_denom = d;

  nt_enumSet=0;
  ch_num_notes++;
}

void gd_seqAppendChord(void) {
	long e,d;
DEBUG(
  printf("app chord (rtp=%li/%li)\n", rtp_enum, rtp_denom);
)
  sq_num_notes += ch_num_notes;
  if (ch_num_notes > sq_max_voices)
    sq_max_voices = ch_num_notes;

	switch (nt_dotMode) {
	 case 1: e = nt_enum *3; d = nt_denom *2; break;
	 case 2: e = nt_enum *7; d = nt_denom *4; break;
	 default: e=nt_enum; d=nt_denom;
	 }
	gd_fracNorm(&e,&d);


  if(parse_mode == PARSE_MODE_ALL || parse_mode == PARSE_MODE_PHASE_2)
  	na_seqAppendChord(ch_num_notes,
									 nt_enum,nt_denom,nt_dotMode,
									 rtp_enum, rtp_denom);

	if(rtp_auto_inc) {
		last_rtp_enum = rtp_enum;
		last_rtp_denom = rtp_denom;
		gd_fracAdd(&rtp_enum, &rtp_denom, e,d);
		}

  ch_num_notes = 0;
	ch_enum = 0;
	ch_denom = 1;

	rtp_ch_enum = 0;
	rtp_ch_denom = 1;
}

void gd_noteAbsDur (long int n) {
DEBUG(
  printf("absdur %li\n", n);
)
}

void gd_seqInit(void) {
DEBUG(
  printf("init seq\n");
)
	rtp_enum=0;
	rtp_denom=1;

	rtp_ch_enum = 0;
	rtp_ch_denom = 1;

	sq_num_notes=0;
	sq_num_tags=0;
	sq_max_voices=1;

	nt_oct=1;
	nt_enum=1;
	nt_denom=4;
	nt_dotMode=0;
	nt_enumSet=0;

	rtp_auto_inc=1;
	na_seqInit();
}

void gd_seqExit(void) {
DEBUG(
  printf("exit seq\n");
)
	na_seqExit();
}

void gd_segmInit(void) {
DEBUG(
	printf("init segm\n");
)
	tagno = 0;

	sg_enum = 0;
	sg_denom = 1;

	sg_num_voices = 0;
	sg_num_notes = 0;
	sg_num_tags = 0;

	na_segmInit();
}

void gd_segmExit(void) {
DEBUG(
  printf("exit segm\n");
)
	na_segmExit();
}

void gd_segmAppendSeq(void) {
DEBUG(
  printf("app segm\n");
)
  if (gd_fracCmp(rtp_enum,rtp_denom, sg_enum, sg_denom)>0) {
	 sg_enum = rtp_enum;
	 sg_denom = rtp_denom;
    }

  sg_num_voices++;
  sg_num_notes += sq_num_notes;
  sg_num_tags += sq_num_tags;
}


/* --- tag stack structure & operations,
		needed for tag range detection --- */

long int tagno, this_tagno;

typedef struct {
  long int tagno;
  void *next;
} tagStack;

static tagStack *tagStackTop = NULL;

long int gd_tagStackPop(void) {
  tagStack *p;
  long int res = 0;

  p = tagStackTop;
  if (p != NULL) {
	 res = p->tagno;
	 tagStackTop = (tagStack*) p->next;
	 free(p);
	 }
  return(res);
}

void gd_tagStackClear(void) {
  while (tagStackTop != NULL) {
	 gd_tagStackPop();
	}
}

void gd_tagStackPush(long int tagno) {
  tagStack *p;

  p = (tagStack*) malloc(sizeof(tagStack));
  if (p != NULL) {
	 p->tagno = tagno;
	 p->next = tagStackTop;
	 tagStackTop = p;
	 }
}

/* tag handling */

typedef struct {
  char type;
  char* name;
  T_REAL d;
  long l;
  char* s;
  char* unit;
} ARGV;

char *tag;
int argc;
ARGV *argv;


void gd_tagStart(char* id, long int no) {
  int call_na = 0;
  long int e,d;

  tagno++;
DEBUG(
  printf("tag start %s (no=%i, id=%li, rtp=%li/%li)\n",
			id, no, tagno, rtp_enum, rtp_denom);
)

  e = rtp_enum; d = rtp_denom;
  gd_fracAdd(&e,&d, rtp_ch_enum, rtp_ch_denom);

  argc = 0;
  argv = NULL;
  switch(parse_mode) {
    case PARSE_MODE_PHASE_1_1:
      call_na = strlist_findStr(&tags11,id);
      break;
    case PARSE_MODE_PHASE_1_3:
      call_na = strlist_findStr(&tags13,id);
      break;
    case PARSE_MODE_PHASE_2:
      call_na = strlist_findStr(&tags2,id);
      break;
    case PARSE_MODE_ALL:
      call_na = 1;
      break;
    }
	if (call_na) {
    gd_tagStackPush(tagno);
    this_tagno = tagno;
    na_tagStart(id, no, tagno, e, d);
    }
  else {
    // tagno -1 signals that tag was ignored
    gd_tagStackPush(-1);
    this_tagno = -1;
    }
}

void gd_tagEnd(void) {
  long int tagno;
  long int e,d;

  e = rtp_enum; d = rtp_denom;
  gd_fracAdd(&e,&d, rtp_ch_enum, rtp_ch_denom);
DEBUG(
	printf("tag end (id=%li, rtp'=%li/%li)\n",
			gd_tagStackPop(), e, d);
)
  tagno = gd_tagStackPop();

	if(tagno != -1)
    // tagno -1 signals that tag was ignored
    if (rtp_ch_enum == 0) // if not after a chord note
      na_tagEnd(tagno, e,d, last_rtp_enum,last_rtp_denom);
    else
      na_tagEnd(tagno, e,d, rtp_enum, rtp_denom);

  free (tag);
  while (argc--) {
    free (argv[argc].name);
    free (argv[argc].unit);
    if (argv[argc].type == 's')
      free (argv[argc].s);
    }
  free (argv);
  argc = 0;
  argv = NULL;
}


void gd_tagIntArg(long int n)
{
  DEBUG(printf("gd_tagIntArg(n=%li)\n",n);)

  argv = (ARGV*)realloc (argv, sizeof (ARGV) * ++argc);
  argv[argc-1].type = 'i';
  argv[argc-1].name = (char*) malloc (sizeof (char) * (strlen("")+1));
  strcpy (argv[argc-1].name, "");
  argv[argc-1].unit = (char*) malloc (sizeof (char) * (strlen("")+1));
  strcpy (argv[argc-1].unit, "");
  argv[argc-1].l = n;
}


void gd_tagFloatArg(T_REAL r)
{
  DEBUG(printf("gd_tagFloatArg(r=%f)\n",r);)

  argv = (ARGV*)realloc (argv, sizeof (ARGV) * ++argc);
  argv[argc-1].type = 'f';
  argv[argc-1].name = (char*) malloc (sizeof (char) * (strlen("")+1));
  strcpy (argv[argc-1].name, "");
  argv[argc-1].unit = (char*) malloc (sizeof (char) * (strlen("")+1));
  strcpy (argv[argc-1].unit, "");
  argv[argc-1].d = r;
}


void gd_tagArgUnit(char* unit) {
  DEBUG(printf("gd_tagArgUnit(unit=%s)\n",unit);)

  free(argv[argc-1].unit);
  argv[argc-1].unit = (char*) malloc (sizeof (char) * (strlen(unit)+1));
  strcpy (argv[argc-1].unit, unit);
}

void gd_tagStrArg(char *s)
{
  DEBUG(printf("gd_tagStrArg(s=%s)\n",s);)

  argv = (ARGV*)realloc (argv, sizeof (ARGV) * ++argc);
  argv[argc-1].type = 's';
  argv[argc-1].s = (char*) malloc (sizeof (char) * (strlen (s) + 1));
  argv[argc-1].name = (char*) malloc (sizeof (char) * (strlen(""))+1);
  strcpy (argv[argc-1].name, "");
  argv[argc-1].unit = (char*) malloc (sizeof (char) * (strlen("")+1));
  strcpy (argv[argc-1].unit, "");
  strcpy (argv[argc-1].s, s);
}

void gd_tagAddArg(char *s) {
  DEBUG( printf("gd_tagAddArg(s=%s)\n",s); )
  free(argv[argc-1].name);
  argv[argc-1].name = (char*) malloc (sizeof (char) * (strlen(s))+1);
  strcpy (argv[argc-1].name, s);
}

void gd_tagAdd(void) {
DEBUG(
	printf("tag add\n");
)
	sq_num_tags++;
  if (this_tagno != -1)
  	na_tagAdd(this_tagno, argc);
}


void gd_tagRange(void) {
DEBUG(
	printf("tag range\n");
)
	myGmn2Midi->na_gd_tagRange();
}

char gd_getTagArgType(int n) {
  if(n <= argc)
    return argv[n-1].type;
  else
    return '-';
}

char* gd_getTagArgName(int n) {
  if(n <= argc)
    return argv[n-1].name;
  else
    return NULL ;
}

long int gd_getTagArgInt (int n) {
  if(n <= argc)
    return argv[n-1].l;
  else
    return 0;
}

T_REAL gd_getTagArgFloat (int n) {
  if(n <= argc)
    return argv[n-1].d;
  else
    return 0.0;
}

char* gd_getTagArgUnit (int n) {
  if(n <= argc)
    return argv[n-1].unit;
  else
    return NULL;
}

char* gd_getTagArgStr (int n) {
  if(n <= argc)
    return argv[n-1].s;
  else
    return NULL;
}

void gd_durIncrOn(void) {
DEBUG(
	printf("na_durIncrOn()\n");
)
	rtp_auto_inc=1;
}

void gd_durIncrOff(void) {
DEBUG(
	printf("na_durIncrOff()\n");
)
	rtp_auto_inc=0;
}

int gd_error(const char *msg) {
DEBUG(
 	printf("\nERROR: %s (line %li, char %li)\n", msg, lnr,cnr);
  )
  na_parseError(lnr,cnr,msg);
  return 0;
}

/* -------------------------------------------------
	APPLICATION SPECIFIC SECTIONS:

	the following part has to be adapted for the
	application which is to use the GUIDO parser module
	------------------------------------------------- */

void na_segmInit() {
	//printf("na_segmInit()\n");
	myGmn2Midi->na_segmInit();
	// for debugging only:
	//  app->beep();
}

void na_segmExit() {
	//printf("na_segmExit()\n");
	myGmn2Midi->na_segmExit();
}

void na_seqInit() {
	//printf("na_seqInit()\n");
	myGmn2Midi->na_seqInit();
}

void na_seqExit() {
	//printf("na_seqExit()\n");
	myGmn2Midi->na_seqExit();
}

void na_seqAppendNote(int pc, int oct, int acc, long int durN, long int durD, int dots,
	long int durPosN, long int durPosD){

	if(pc==REST){return;}
	//or if it's empty
	if(pc==EMPTY){return;}

	//calculate pitch class between 0 and 11 */
	pc = note2pcTable[pc];

	//printf("na_seqAppendNote(pc=%i,oct=%i,acc=%i, durN=%li,durD=%li,dots=%i, durPosN=%li,durPosD=%li)\n", pc,oct,acc,durN,durD,dots,durPosN,durPosD);
	myGmn2Midi->na_seqAppendNote(pc,oct,acc,durN,durD,dots,durPosN,durPosD);
}

void na_chordInit(long int durPosN, long int durPosD) {
	//printf("na_chordInit(durPosN=%li,durPosD=%li)\n", durPosN, durPosD);
	myGmn2Midi->na_chordInit(durPosN,durPosD);
}

void na_seqAppendChord(int voices, long int durN, long int durD, int dots,
    long int durPosN, long int durPosD) {
	//printf("na_seqAppendChord(voices=%i, durN=%li,durD=%li, dots=%i, durPosN=%li,durPosD=%li)\n", voices,durN,durD,dots,durPosN,durPosD);
	myGmn2Midi->na_seqAppendChord(voices,durN,durD,dots,durPosN,durPosD);
}


void na_tagStart(char* s, long int no, long int tagno, long int durPosN, long int durPosD) {
	//printf("na_tagStart(s=\"%s\",no=%li,tagno=%li, durPosN=%li,durPosD=%li)\n", s, no, tagno, durPosN,durPosD);
	myGmn2Midi->na_tagStart(s,no,tagno,durPosN,durPosD);
}

void na_tagEnd(long int tagno, long int durPosN, long int durPosD,
											long int beforeDurPosN, long int beforeDurPosD) {
	//printf("na_tagEnd(tagno=%li, durPosN=%li,durPosD=%li, ", tagno, durPosN, durPosD);
	//printf("beforeDurPosN=%li,beforeDurPosD=%li)\n", beforeDurPosN, beforeDurPosD);
	myGmn2Midi->na_tagEnd(tagno,durPosN,durPosD,beforeDurPosN,beforeDurPosD);
}


/* obsolete from here ... */
void na_tagIntArg(long int n) {
	//printf("na_tagIntArg(n=%li)\n",n);
}

void na_tagFloatArg(T_REAL r) {
	//printf("na_tagIntArg(r=%f)\n",r);
}

void na_tagStrArg(char *s) {
	//printf("na_tagStrArg(s=\"%s\")\n",s);
}

/* ... to here. */

void na_tagAdd(long int tagno, int nargs) {
  int n;
 	//printf("na_tagAdd(tagno=%li, nargs=%i)\n", tagno, nargs);
  if (nargs > 0) {
    //printf("  tag parameters:\n");
    for (n=1; n<=nargs; n++) {
      //printf("  #%i: na_getTagArgName(%i)=\"%s\"  ", n, n, na_getTagArgName(n));
      switch (gd_getTagArgType(n)) {
        case 'i': //printf("na_getTagArgInt(%i)=%li, na_getTagArgUnit(%i)=\"%s\"\n", n, na_getTagArgInt(n), n, na_getTagArgUnit(n));
                  break;
        case 'f': //printf("na_getTagArgFloat(%i)=%lf, na_getTagArgUnit(%i)=\"%s\"\n", n, na_getTagArgFloat(n), n, na_getTagArgUnit(n));
                  break;
        case 's': //printf("na_getTagArgString(%i)=\"%s\"\n", n, na_getTagArgStr(n));
                  break;
        default: //printf("    invalid tag arg type!! na_getTagArgType(%i)=%c\n", n, na_getTagArgType(n));
			break;
        }
      }
    }
  myGmn2Midi->na_tagAdd(tagno,nargs);
}

void na_parseError(long int lnr, long int cnr, const char *msg) {
	//printf("\nERROR: %s (line %li, char %li)\n", msg, lnr,cnr);
	myGmn2Midi->messageOutput.errParseError(lnr,cnr,msg);
}

//The following functions were added by MF, 1.3.2001
long int na_getLineNR(){return lnr; }
long int na_getColumnNR(){return cnr; }
