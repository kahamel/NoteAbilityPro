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

#import "NWAll.h"
#import "guido.h"
#import "guidoTypes.h"
#import "naguido.h"
#import "ScoreBuilder.h"
#import "Utilities.h"
#import "TupletData.h"
#import "SlurData.h"
#import "OMConverter.h"
/****************************************/
/****************************************/

//NOTE === remove quotations in the guido code....

@implementation GuidoConverter

/****************************************/
/****************************************/
#define SELF [(Controller *)CONTROLLER guidoConverter]
#define VOICES_PER_SEQUENCE 3
#define SEMITONES_PER_OCTAVE 12
#define STEPS_PER_OCTAVE 7
#define GUIDO_OCT_OFFSET 4
#define REST_DEFAULT_STEPS 4
#define DYNAMIC_DEFAULT_STEPS -8
#define TEMPO_DEFAULT_STEPS 16
#define EXPRESSION_DEFAULT_STEPS 12
#define CRESC_DEFAULT_STEPS2 -6
#define CRESC_DEFAULT_WIDTH 2
#define DOUBLE_CRESC_DEFAULT_WIDTH 4
#define TRILL_DEFAULT_STEPS 12
#define GUIDO_MULT 4.0
#define GUIDO_LIST 16
#define SLUR_LIST 2
#define NOTE_LIST 4
#define TEXT_DEF_WIDTH 100.0
#define T_OFFSET 12.0
enum { KH_PLAIN, KH_BOLD, KH_ITALIC, KH_BOLDITALIC};
#define DEF_FONT_SIZE 12.0
#define NO_ARTIC 0
enum {GUIDO_FILE, GUIDO_PASTE};
#define GRACEDUR_UNDEFINED -1
#define DEF_FERM_DIST 4
#define DEF_HARM_DIST 3
#define DEF_DUAL_DIST 6
#define DEF_ARTIC_DIST 3
#define BREATH_OFFSET 5
enum { NO_TRILL_ACC, DS_TRILL_ACC, SH_TRILL_ACC, N_TRILL_ACC, FL_TRILL_ACC, DF_TRILL_ACC };
#define ONE_OCTAVE_UP 12
#define TWO_OCTAVES_UP 24
#define ONE_OCTAVE_DOWN -12
#define TWO_OCTAVES_DOWN -24
#define ONE_OCTAVE_STEPS 7
#define TWO_OCTAVES_STEPS 14
#define NUM_TIES 12
#define MAX_SLUR_ELEMENTS 64
/****************************************/

// #define GUIDO_VERBOSE 1

/****************************************/
/***************************/

static int lastTieInstance = 0;
static int firstTieInstance = 0;

static int stepArray[SEMITONES_PER_OCTAVE] = {0,0,1,1,2,3,3,4,4,5,5,6};
static int seqNum;
static int voiceNum;
static int staffNum;
static int prevVoiceNum;
static int rawVoiceNum;
static int guidoStemDirection = BOTH;
static int guidoTremoloValue = 0;
static id	prevDash = nil;
static int guidoPass = 0;
static int totalNumberOfStaves = -1;
static float guidoMaxDur = 0.0;
static int articType = NO_ARTIC;
static int symbolType = NO_ARTIC;
static int tieCounter = 0;
static int guidoType = GUIDO_FILE;
static float alterInterval;
static float lastXPos = 0.0;
static float lastYPos = 0.0;
static int lastJustify = NSTextAlignmentLeft;
static GuidoPageData pageData;
static int voiceOnStaff = 0;
//static float systemPos = 0.0;
//static float staffPos = 0.0;
static int pageNum = -1;
static float pageDur = -1.0;
static float fontSizeMultiplier = 1.0;
static NoteFormat currentNoteFormat;
static BOOL isGraceNote = NO;
static int graceDur = GRACEDUR_UNDEFINED;
static BOOL hasGraceSlash = YES;
static BOOL isCueNote = NO;
static int tempCounter = 0;
static int currentTuplet = 1;
static int currentInTimeOf = 1;
static int currentNestedTuplet = 1;
static int currentNestedInTimeOf = 1;
static int stemPos = -1;
static BOOL stemDataSet = NO;
static int octaveShift = 0;
static int currentRestPosition = 0;
static BOOL hasArpeggio = NO;
static int tempoCounter = 0;
static int gMeasureCounter = 0;
static int fermType = 0;
static int fermDirection = FERMATA_ABOVE;
static int symbolAcc = NO_TRILL_ACC;
static int startingStaffNum = -1;
static int articDirection = ABOVE_OR_BELOW;

static int currentCrossStaff = 0;

#define DEF_PAGE_WIDTH 792.0
#define DEF_PAGE_HEIGHT 1062.0

#define MAX_MEASURES 4096
#define DYNAMIC_MIN -6
static int measureWidthArray[MAX_MEASURES];
/****************************************/
#define MAX_HLINES 4
static GDLine lineArray[MAX_HLINES];
enum { no_line = -1, solid = 0, dashed = 1, dotted, wavy };
enum { none = 0, endUp, endDown, endBoth, endArrow };
/****************************************/
enum { GLISS_OFF=0, GLISS_SHOULD_START, GLISS_MID, GLISS_STARTOVERLAP, GLISS_ENDOVERLAP,GLISS_SHOULD_END };
enum {NO_SYMBOL, SYMBOL_TURN, SYMBOL_MORDENT, SYMBOL_RMORDENT, SYMBOL_COMMA, SYMBOL_DB, SYMBOL_UB, SYMBOL_TRILL, SYMBOL_CODA,
	SYMBOL_SIGNA, SYMBOL_BARTOK, SYMBOL_DAMP, SYMBOL_DAMPALL, SYMBOL_NAIL, SYMBOL_NAILPIZZ, SYMBOL_FERM, SYMBOL_FERMLARGE, SYMBOL_FERMSLASH, SYMBOL_HARMONIC, SYMBOL_STOPPED, SYMBOL_FERMANGLED};
enum { NO_ARTICULATION, ACCENT_ARTICULATION, MARCATO_ARTICULATION, STACC_ARTICULATION, TENUTO_ARTICULATION, STACCMO_ARTICULATION,
	HORNOPEN_ARTICULATION, HORNCLOSED_ARTICULATION
};

#define GLISS_LAYERS 4
static int glissCounters[GLISS_LAYERS] = { 0,0,0,0 };
static int glissStatus[GLISS_LAYERS] = {GLISS_OFF,GLISS_OFF,GLISS_OFF,GLISS_OFF};
/****************************************/
typedef struct
{
	int tempo;
	float bPos;
	int noteType;
} TempoStruct;
/****************************************/
#define MAX_TEMPO_STRUCT 120
#define NO_MEASURE_WIDTH -1
static TempoStruct tStruct[MAX_TEMPO_STRUCT];
/****************************************/
void clearTempoStruct()
{
	int i;
	for (i = 0; i < MAX_TEMPO_STRUCT; ++i) {
	 	tStruct[i].tempo = 0;
		tStruct[i].bPos = 0.0;	
		tStruct[i].noteType = TEMPO_QNOTE; 
	}
	tempoCounter = 0;
}
/**************************/
void clearWidthArray()
{
	int i;
	for (i = 0; i < MAX_MEASURES; ++i) measureWidthArray[i] = NO_MEASURE_WIDTH;
	gMeasureCounter = 0;
}
/**************************/
int thirtyMap(int code)
{
    switch (code) {
        case 1:	return 32;
        case 2: return 16;
        case 4: return 8;
        case 8: return 4;
        case 16: return 2;
        case 32: return 1;
    }
    return 4;
}
/**************************/
int meterFromCode(int nCode, int dCode)
{
    int n1, n2, n3, n4, n5, n6, de1, de2, de3, de4, de5, de6, n32;
    de6 = dCode / TSSIX_MULT;
    dCode = dCode % TSSIX_MULT;
    de5 = dCode / TSFIVE_MULT;
    dCode = dCode % TSFIVE_MULT;
    de4 = dCode / TSFOUR_MULT;
    dCode = dCode % TSFOUR_MULT;
    de3 = dCode / TSTHREE_MULT;
    dCode = dCode % TSTHREE_MULT;
    de2 = dCode / TSTWO_MULT;
    dCode = dCode % TSTWO_MULT;
    de1 = dCode;
    n6 = nCode / TSSIX_MULT;
    nCode = nCode % TSSIX_MULT;
    n5 = nCode / TSFIVE_MULT;
    nCode = nCode % TSFIVE_MULT;
    n4 = nCode / TSFOUR_MULT;
    nCode = nCode % TSFOUR_MULT;
    n3 = nCode / TSTHREE_MULT;
    nCode = nCode % TSTHREE_MULT;
    n2 = nCode / TSTWO_MULT;
    nCode = nCode % TSTWO_MULT;
    n1 = nCode;
    n32 = (thirtyMap(de6) * n6) + (thirtyMap(de5) * n5) + (thirtyMap(de4) * n4) + (thirtyMap(de3) * n3) + (thirtyMap(de2) * n2) + (thirtyMap(de1) * n1);
    return n32;
}
/****************************************/
MeasureStruct passData;

int measureCounter = 0;
/****************************************/
int na_parseGMNFileMode(const char* filename, int mode)
{
    int res;
    gd_init();
    res = gd_parse(filename, mode);
    gd_exit();
    return(res);
}
/****************************************/
int na_parseGMNFile(const char* filename)
{
    int res;
    gd_init();
    res = gd_parse(filename, PARSE_MODE_ALL);
    gd_exit();
    return(res);
}
/****************************************/
- (void)initGuidoFromPasteboard:(NSPasteboard *)pboard
{
	
	char checkBuffer[32];
    NSString *stream = [pboard stringForType:NSPasteboardTypeString];
	
	[stream getCharacters:(unichar *)checkBuffer range:NSMakeRange(0, 1)];
	if (checkBuffer[0] == '<') {
		[[controller omConverter] initFromPasteboard:pboard];
	}
	else {
		[stream writeToFile:@"/tmp/gfile.gmn" atomically:YES encoding:NSUTF8StringEncoding error:NULL];
		guidoMaxDur = 0.0;
		guidoType = GUIDO_PASTE;
		guidoPass = 3;
		[[SELF guidoList] removeAllObjects];
		na_parseGMNFileMode("/tmp/gfile.gmn", PARSE_MODE_ALL);
	}
}
static void initPageData()
{
	pageData.pageWidth = 702.0;
	pageData.pageHeight = 918.0;
	pageData.lMargin = 54.0;
	pageData.rMargin = 36.0;
	pageData.tMargin = 72.0;
	pageData.bMargin = 72.0;
	fontSizeMultiplier = 1.0;
}
/****************************************/  // NSFont
- (void)readGuidoFile:(const char *)path
{
    int res;
	scoreBuilder = [[ScoreBuilder alloc] init];
    gd_init();
	guidoType = GUIDO_FILE;
	guidoMaxDur = 0.0;
	guidoPass = 1;
	documentScaling = 1.0;
	tempCounter = 0;
	initPageData();
	clearTempoStruct();
	void clearWidthArray();
	[scoreBuilder initSystemData];
	[[SELF guidoList] removeAllObjects];
#ifdef GUIDO_VERBOSE
	NSLog(@">>>>>>>>>>>>>>>> GUIDO PASS 1 >>>>>>>>>>>>>>>>>>>>\n");
#endif
    res = gd_parse(path, PARSE_MODE_PHASE_1_1);
	//CHECK HERE TO MAKE SURE THAT THE METER HAS BEEN SET UP AT THE BEGINNING - AND CREATE DEFAULTS....
	
	guidoPass = 2;
#ifdef GUIDO_VERBOSE
	NSLog(@">>>>>>>>>>>>>>>> GUIDO PASS 2 >>>>>>>>>>>>>>>>>>>>\n");
	NSLog(@"The total number of staves is %d\n", totalNumberOfStaves + 1);
#endif
	[scoreBuilder setTotalStaves:totalNumberOfStaves + 1];
	[scoreBuilder createClefData];
	

    res = gd_parse(path, PARSE_MODE_PHASE_1_3);
#ifdef GUIDO_VERBOSE

	[scoreBuilder printData];
	
#endif
	[controller buildScoreUsing:scoreBuilder];
	guidoPass = 3;
#ifdef GUIDO_VERBOSE
	NSLog(@">>>>>>>>>>>>>>>> GUIDO PASS 3 >>>>>>>>>>>>>>>>>>>>\n");
	NSLog(@"the max dur is %f\n", guidoMaxDur);
#endif
    res = gd_parse(path, PARSE_MODE_ALL);	
    gd_exit();
	
	[[controller scoreView] removeHiddenStaves];
	
	
}

/****************************************/
- init
{
	int i;
    self = [super init];
    if (self) {
        tagList = [[NSMutableArray alloc] initWithCapacity:GUIDO_LIST];
        guidoList = [[NSMutableArray alloc] initWithCapacity:GUIDO_LIST];
        slurList = [[NSMutableArray alloc] initWithCapacity:SLUR_LIST];  // two dimensional list
        slurDataList = [[NSMutableArray alloc] initWithCapacity:SLUR_LIST];
        beamList = [[NSMutableArray alloc] initWithCapacity:SLUR_LIST];  // two dimensional list
        masterTieList = [[NSMutableArray alloc] initWithCapacity:NUM_TIES]; // three dimensional list
        for (i = 0; i < NUM_TIES; ++i) {
            [masterTieList addObject:[[NSMutableArray alloc] initWithCapacity:SLUR_LIST]];  // two dimensional list
        }
        tupletList = [[NSMutableArray alloc] initWithCapacity:SLUR_LIST];
        tupletDataList = [[NSMutableArray alloc] initWithCapacity:SLUR_LIST];
        graceList = [[NSMutableArray alloc] initWithCapacity:SLUR_LIST];
        pageTextList = [[NSMutableArray alloc] initWithCapacity:SLUR_LIST];
        gliss1List = [[NSMutableArray alloc] initWithCapacity:SLUR_LIST];
        gliss2List = [[NSMutableArray alloc] initWithCapacity:SLUR_LIST];
        gliss3List = [[NSMutableArray alloc] initWithCapacity:SLUR_LIST];
        gliss4List = [[NSMutableArray alloc] initWithCapacity:SLUR_LIST];
        tremoloList = [[NSMutableArray alloc] initWithCapacity:SLUR_LIST];
        tremoloNumberList = [[NSMutableArray alloc] initWithCapacity:SLUR_LIST];
        nestedTupletList = [[NSMutableArray alloc] initWithCapacity:SLUR_LIST];
        nestedTupletDataList = [[NSMutableArray alloc] initWithCapacity:SLUR_LIST];
        gatherNotesForSlur = NO;
        gatherNotesForGliss = 0;
        gatherNotesForBeam = 0;
        gatherNotesForTie = 0;
        gatherNotesForTuplet = 0;
        gatherNotesForNestedTuplet = 0;
        gatherNotesForTrem = 0;
        guidoStemDirection = BOTH;
        isGraceNote = 0;
        for (i = 0; i < GLISS_LAYERS; ++i) {
            glissStatus[i] = GLISS_OFF;
            glissCounters[i] = 0;
        }
        scoreBuilder = [[ScoreBuilder alloc] init];
    }
    return self;
}
/****************************************/
- (void)initializeMeasureStructure
{
	passData.meterNum = 0;
	passData.meterDenom = 0;
	passData.meterEncodeNum = 0;
	passData.meterEncodeDenom = 0;
	passData.beatPosStart = 0.0;
	passData.barlineType = BARLINE;
	passData.measureNum = 0;
	passData.isSet = NO;
}
/****************************************/
#define SECOND_ROW 9
int clefBaseValueTable[NUM_CLEFS]={TREBLE_BASE,BASS_BASE,ALTO_BASE,
	TENOR_BASE,SOPRANO_BASE,T_TENOR_BASE,BASSOCT_BASE,PERC_BASE,TREBLE_BASE,
	D_TREBLE_BASE, D_BASS_BASE, FRENCH_BASE, BARITONE_BASE, CALTO_BASE, CSOPRANO_BASE, BARITONE_BASE, BASSO_BASE, TREBLE_BASE, BASSUP_BASE, TREBLE_BASE, TREBLE_BASE};
/*******************************/
static int getClefBaseValue(int clef)
{
	if (clef <= PERCCLEF) return clefBaseValueTable[clef - TREBLECLEF];
	else if (clef <= BASSOCTUPCLEF) return clefBaseValueTable[clef - TREBLEDOUBLECLEF + SECOND_ROW];
	else return TREBLE_BASE;
}
/*******************************/
static int stepsFromBase(int pitch, int clef)
{
    int octs = pitch / SEMITONES_PER_OCTAVE;
    int pc = pitch % SEMITONES_PER_OCTAVE;
    return ((octs * STEPS_PER_OCTAVE) + stepArray[pc]) - getClefBaseValue(clef);
}
/****************************************/
//static void errorLog(char *msg)
//{
//    fprintf(stderr, "%s/n", msg);
//}
/****************************************/
static BOOL shouldBeTuplet(long durN, long durD)
{
    if (durD == 0 || durD == 1 || durD == 2 || durD == 4 || durD == 8 || durD == 16
        || durD ==32 || durD == 64 || durD == 128) return NO;
    return YES;
}
/****************************************/
/** CURRENTLY EXPECT ONLY SIMPLE GROUPINGS **/
static void convertTuplet(noteData *theData, long durN, long durD)
{
    durN = (int)(durN * GUIDO_MULT);
    while (durN % 2 == 0 && durD % 2 == 0) {
        durN = durN / 2;
        durD = durD / 2;
    }
    while (durN % 3 == 0 && durD % 3 == 0) {
        durN = durN / 3;
        durD = durD / 3;
    }
	if (durD % 5 == 0) { 
		durD = 5;
		durN = 4;	
	}
	else if (durD % 7 == 0) { 
		durD = 7;
		durN = 4;	
	}
	else if (durD % 9 == 0) { 
		durD = 9;
		durN = 8;	
	}
	else if (durD % 11 == 0) { 
		durD = 11;
		durN = 8;	
	}
 	else if (durD % 13 == 0) { 
		durD = 13;
		durN = 8;	
	}
 	else if (durD % 15 == 0) { 
		durD = 15;
		durN = 8;	
	}
    if (durD == 2) durN = 3;
    else if (durD == 3) durN = 2;
	
    else if (durD < 8) durN = 4;
    else if (durD < 16) durN = 8;
    else if (durD < 32) durN = 16;
	
	theData->tuplet = (int)durD;
    theData->inTimeOf = (int)durN;
}
/****************************************/
- (void)initVars
{
	int i;
	gatherNotesForSlur = NO;
	gatherNotesForGliss = 0;
	gatherNotesForBeam = 0;
	gatherNotesForTie = 0;
	gatherNotesForTuplet = 0;
	gatherNotesForNestedTuplet = 0;
	gatherNotesForTrem = 0;
	guidoStemDirection = BOTH;
	crescTag = nil;
	dimTag = nil;
	trillTag = nil;
	fermataTag = nil;
	harmonicsTag = nil;
	octaveShiftTag = nil;
	breathMarkTag = nil;
	currentCrossStaff = 0;	
	isGraceNote = 0;
	masterBeatAdjuster = 0.0;   // reset this to 0.0 on every sequence...
	for (i = 0; i < GLISS_LAYERS; ++i) {
		glissStatus[i] = GLISS_OFF;
		glissCounters[i] = 0;
	}
}
/****************************************/
void na_segmInit()
{
//	fprintf(stderr, "SEGMINIT\n");
    seqNum = -1;
    voiceNum = -1;
    staffNum = -1;		// start without a staff;
	rawVoiceNum = -1;
    prevVoiceNum = -1;
	tieCounter = 0;
	measureCounter = 0;
	guidoTremoloValue = 0;
	alterInterval = 0.0;
	voiceOnStaff = 0;		//incremented for each voice in a staff...
	pageNum = -1;
	pageDur = -1.0;
	stemPos = -1;
	currentTuplet = 1;
	currentInTimeOf = 1;
	[SELF initVars];
	if (guidoPass == 1) [SELF initializeMeasureStructure];
	if (guidoPass == 1) totalNumberOfStaves = -1;
}
/****************************************/
void na_segmExit()
{
	if (guidoPass == 3) {
		[SELF pasteGuido];
	}
}
/****************************************/
void na_seqInit()
{
	measureCounter = 0;
	pageNum = -1;
	pageDur = -1.0;
	currentNoteFormat.noteHead = NORMAL_HEAD;
	currentNoteFormat.size = 1.0;
	currentNoteFormat.isFilled = FILL_UNDEFINED;
	currentNoteFormat.hasParenthesis = NO;
	isGraceNote = NO;
	isCueNote = NO;
	octaveShift = 0;
	stemPos = -1;
	currentRestPosition = 0;
	hasArpeggio = NO;
	[SELF initVars];  // is there any reason we shouldn't initialize everything between sequences???
}
/****************************************/
- (void)loadFinalData
{
	[scoreBuilder setLastSystem];
	[scoreBuilder setLastPage];
}
/****************************************/
void na_seqExit()
{
	if (guidoPass < 3 && seqNum == 0) {
		[SELF loadFinalData];
	}
    seqNum++;
    voiceNum = ((voiceNum / VOICES_PER_SEQUENCE) * (VOICES_PER_SEQUENCE)) + VOICES_PER_SEQUENCE;
	guidoStemDirection = BOTH;
	if (startingStaffNum != -1 && staffNum != startingStaffNum) staffNum = startingStaffNum;
//	NSLog(@"starting Staff number %d current staff num %d", startingStaffNum, staffNum);
//	NSLog(@" EXIT SEQ -- seqNum is %d voice is %d", seqNum, voiceNum);
}
/****************************************/
char na_getTagArgType(int n) {
    return(gd_getTagArgType(n));
}
/****************************************/
char* na_getTagArgName(int n) {
    return(gd_getTagArgName(n));
}
/****************************************/

long int na_getTagArgInt(int n) {
    return(gd_getTagArgInt(n));
}
/****************************************/
T_REAL na_getTagArgFloat(int n) {
    return(gd_getTagArgFloat(n));
}
/****************************************/
char* na_getTagArgUnit(int n) {
    return(gd_getTagArgUnit(n));
}
/****************************************/
char* na_getTagArgStr(int n) {
    return(gd_getTagArgStr(n));
}
#define GUIDO_EMPTY -2
/****************************************/
void na_seqAppendNote(int pc, int oct, int acc, long durN, long durD, int dots, long durPosN, long durPosD)
{
    id aNote = nil;
	BOOL isTuplet = NO;
    float dur = (float)durN / durD * GUIDO_MULT;
    float bPos = (float)durPosN / durPosD * GUIDO_MULT;
    noteData theData;
    theData.duration = dur;
	if (currentTuplet == 1 && currentInTimeOf == 1) {
		if (shouldBeTuplet(durN, durD)) {
			convertTuplet(&theData,durN,durD);
			isTuplet = YES;
		}
		else {
			theData.tuplet = 1;
			theData.inTimeOf = 1;
		}
		if (!dots && !isTuplet) {
			if (durN == 3) { dots = 1; durN = 2; }
			if (durN == 7) { dots = 2; durN = 4; }
			if (durN == 15) { dots = 3; durN = 8; }
		}
	}
	else {
		theData.tuplet = currentTuplet * currentNestedTuplet;
		theData.inTimeOf = currentInTimeOf * currentNestedInTimeOf;
//		buildFromTuplet(&theData, durN, durD, currentTuplet, currentInTimeOf)
	}
    if (pc == GUIDO_EMPTY) return; // this is an EMPTY...
    if (pc == REST) aNote = [SELF buildRest:&theData :dots :bPos];
    else aNote = [SELF buildNote:&theData :pc :oct :acc :dots :bPos];
    if (aNote) {
		if (isGraceNote) [[SELF graceList] addObject:aNote];
		else [[SELF guidoList] addObject:aNote];
	}
}
/****************************************/
void na_tagStart(const char* s, long int no, long int tagno, long int durPosN, long int durPosD)
{
    [SELF startTag:s :(int)tagno :(int)durPosN :(int)durPosD :(int)no];
}
/****************************************/
void na_tagEnd(long int tagno, long int durPosN, long int durPosD, long int beforeDurPosN, long int beforeDurPosD)
{
    [SELF endTag:(int)tagno :(int)durPosN :(int)durPosD];
}
/****************************************/
void na_tagIntArg(long int n)
{
    GuidoTag *tag = [[SELF tagList] lastObject];
    if (tag) [tag setIntArg:(int)n];
}
/****************************************/
void na_tagFloatArg(double r)
{
    GuidoTag *tag = [[SELF tagList] lastObject];
    if (tag) [tag setFloatArg:r];
}
/****************************************/
void na_tagStrArg(char *s)
{
    GuidoTag *tag = [[SELF tagList] lastObject];
    if (tag) [tag setStringArg:s];
}
/****************************************/
int na_parseError(long int lnr, long int cnr, const char *msg) {
    fprintf(stderr, "\nERROR: %s (line %li, char %li)\n", msg, lnr,cnr);
	return 0;
}
/****************************************/
void na_chordInitVoice()
{
//	fprintf(stderr, "CHORD INIT VOICE\n");
}
/****************************************/
void na_chordInit(long int durPosN, long int durPosD) {
//    fprintf(stderr, "na_chordInit(durPosN=%li,durPosD=%li)\n",durPosN, durPosD);
}
/****************************************/
void na_seqAppendChord(int voices, long int durN, long int durD, int dots,
                       long int durPosN, long int durPosD) {
	if (hasArpeggio) [SELF calcArpeggio];
	
	hasArpeggio = NO;
	
//    fprintf(stderr, "na_seqAppendChord(voices=%i, durN=%li,durD=%li, dots=%i, durPosN=%li,durPosD=%li)\n", voices,durN,durD,dots,durPosN,durPosD);
}
/****************************************/
#define ARPEGGIO_OFFSET -10.0
- (void)calcArpeggio
{
	NSEnumerator *enum1 = [guidoList reverseObjectEnumerator];
	float chordPos = 0.0;
	int minSteps = 0;
	int maxSteps = 0;
	id theImage;
	NWImage *image = [enum1 nextObject];
	if ([self isAnyNote:[image routineCode]]) {
		chordPos = [image pasteOffset];
		minSteps = maxSteps = [image steps];
		while ((image = [enum1 nextObject])) {
			if ([self isAnyNote:[image routineCode]] && [image pasteOffset] == chordPos) {
				if ([image steps] < minSteps) minSteps = [image steps];
				if ([image steps] > maxSteps) maxSteps = [image steps];
			}
		}
		theImage = [[NWGraphics alloc] init];
		[theImage setRoutineCode:ARPEGGIO];
		[theImage setSteps:minSteps - 1];
		[theImage setSteps2:maxSteps];
		[theImage setPasteOffset:chordPos];
		[theImage setDeltaBeat2:0.0];
		[theImage setXOffset:ARPEGGIO_OFFSET];
		[theImage setPointSize:[SCORE currentImageSize]];
		[theImage setStaffAssoc:nil];
		[theImage setImageID:[SCORE nextID]];
		[theImage setNAScore:SCORE];
		[theImage setMeasureNum:0];
		[theImage setVoiceNum:voiceNum];
		[theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
		[guidoList addObject:theImage];
	}
}
/****************************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/****************************************/
- (void)startTag:(const char *)s :(int)tagID :(int)durPosN :(int)durPosD :(int)instance
{
    int whichTag;
    float durPos = (float)durPosN / durPosD * GUIDO_MULT;
#ifdef GUIDO_VERBOSE
	NSLog(@"start tag %s\n", s);
#endif
    GuidoTag *tag = [[GuidoTag alloc] init];
    [tag setTag:(char *)s :tagID :durPos :instance];
    [tagList addObject:tag];
    whichTag = [tag findTag];
	switch (whichTag) {
		case GD_SLUR:
		case GD_SLURBEGIN:
        	[slurList addObject:[[NSMutableArray alloc] initWithCapacity:NOTE_LIST]];
        	gatherNotesForSlur = YES;
			break;
		case GD_BEAM:
		case GD_BEAMBEGIN:
			if (gatherNotesForBeam == 0) [beamList addObject:[[NSMutableArray alloc] initWithCapacity:NOTE_LIST]];
        	gatherNotesForBeam++; 
			break;
		case GD_BEAMEND: [self addBeamUsing:tag]; break;
		case GD_TIE:
			if (gatherNotesForTie == 0) [[masterTieList lastObject] addObject:[[NSMutableArray alloc] initWithCapacity:NOTE_LIST]];
			gatherNotesForTie++; 
			break;
		case GD_TIEBEGIN:
			[self startTie:tag];break;
		case GD_TIEEND: 
			[self endTie:tag]; break;
		case GD_GRACENOTE:
		case GD_GRACEBEGIN:
			[self startGrace:tag];
 			break;
		case GD_CUENOTE:
		case GD_CUEBEGIN:
			isCueNote = YES;
 			break;
		case GD_CUEEND:
			isCueNote= NO;
			break;
		case GD_STEMSUP: guidoStemDirection = UP; break;
		case GD_STEMSDOWN: guidoStemDirection = DOWN; break;
		case GD_STEMSAUTO: guidoStemDirection = BOTH; break;
		case GD_ACCENT:
			if (articType == ART_DOT) articType = ART_ACCENTDOT;
			else if (articType == ART_TENUTO) articType = ART_ACCENTTENUTO;
			else articType = ART_ACCENT; 
			[self getArticulationPos:tag];
			break;
		case GD_STACC: 			
			if (articType == ART_ACCENT) articType = ART_ACCENTDOT;
			else if (articType == ART_TENUTO) articType = ART_TENUTODOT;
			else articType = ART_DOT; 
			[self getArticulationPos:tag];
			break;
		case GD_TENUTO: 
			if (articType == ART_ACCENT) articType = ART_ACCENTTENUTO;
			else if (articType == ART_DOT) articType = ART_TENUTODOT;	
			else articType = ART_TENUTO; 
			[self getArticulationPos:tag];
		break;
		case GD_MARCATO: articType = ART_HAT; 
			[self getArticulationPos:tag];
			break;
		case GD_NOARTIC: articType = NO_ARTIC; 
			[self getArticulationPos:tag];
			break;
	  	case GD_STACCMO: articType = ART_SPIKE; 
			[self getArticulationPos:tag];
			break;
		case GD_ACCENTTEN: articType = ART_ACCENTTENUTO; 
			[self getArticulationPos:tag];
			break;
		case GD_ACCENTSTACC: articType = ART_ACCENTDOT; 
			[self getArticulationPos:tag];
			break;
		case GD_TENSTACC: articType = ART_TENUTODOT; 
			[self getArticulationPos:tag];
			break;
		case GD_MARCATOSTACC: articType = ART_HAT; 
			[self getArticulationPos:tag];
			break;
		case GD_HORNOPEN:	
		case GD_HARMONIC: [self startHarmonics:tag]; break;
		case GD_HORNCLOSED: 
			articType = ART_HNCLOSED; 
			[self getArticulationPos:tag];
			break;
		
		case GD_FERMATA: [self startFermata:tag :0]; break;
		case GD_FERMATALONG: [self startFermata:tag :1]; break;
		case GD_FERMATASLASH: [self startFermata:tag :2]; break;
		case GD_FERMATAANGLED: [self startFermata:tag :3]; break;
		
		case GD_LV: articType = ART_LV; 
			[self getArticulationPos:tag];
			break;
		case GD_ACCENTLV: articType = ART_ACCLV; 
			[self getArticulationPos:tag];
			break;
		case GD_TENUTOLV: articType = ART_TENLV; 
			[self getArticulationPos:tag];
			break;
		case GD_MARCATOLV: articType = ART_HATLV; 
			[self getArticulationPos:tag];
			break;
		case GD_TREMOLO: [self calcTremolo:tag]; break;
		case GD_TREMOLOBEGIN: [self calcTremolo:tag]; break;
		case GD_GRAPHICREPEAT: [scoreBuilder setRepeatBegin:durPos]; break;
		case GD_TUPLET:
		case GD_TUPLETBEGIN: [self tupletBegin:tag];break;
		case GD_NOHEAD: currentNoteFormat.noteHead = NO_HEAD; break;
		case GD_NORMALHEAD: currentNoteFormat.noteHead = NORMAL_HEAD; break;
		case GD_SLASHHEAD: currentNoteFormat.noteHead = STRUM_HEAD; break;
		case GD_FILLEDTRIHEAD: currentNoteFormat.noteHead = TRIANGLE_HEAD;break;
		case GD_OPENTRIHEAD: currentNoteFormat.noteHead = TRIANGLE_HEAD;break;
		case GD_FILLEDSQUAREHEAD: currentNoteFormat.noteHead = CIRCLE_HEAD;break;
		case GD_OPENSQUAREHEAD: currentNoteFormat.noteHead = CIRCLE_HEAD; break;
		case GD_FILLEDDIAHEAD: currentNoteFormat.noteHead = SDIAMOND_HEAD;break;
		case GD_OPENDIAHEAD: currentNoteFormat.noteHead = DIAMOND_HEAD; break;
		case GD_CROSSHEAD: currentNoteFormat.noteHead = X_HEAD; break;
		case GD_XHEAD: currentNoteFormat.noteHead = X_HEAD; break;
		case GD_CIRCLEHEAD: currentNoteFormat.noteHead = CIRCLE_HEAD; break;
		case GD_CIRCLEXHEAD: currentNoteFormat.noteHead = CIRCLE_HEAD; break;
		case GD_ARROWUPHEAD: currentNoteFormat.noteHead = ARROW_HEAD; break;
		case GD_ARROWDOWNHEAD: currentNoteFormat.noteHead = ARROW_HEAD; break;
		case GD_BRACKET: currentNoteFormat.hasParenthesis = YES; break;
		case GD_BRACKETBEGIN: currentNoteFormat.hasParenthesis = YES; break;
		case GD_BRACKETEND: currentNoteFormat.hasParenthesis = NO; break;
		case GD_SLIDE: [self glissBegin:tag]; break;
		case GD_GLISS: [self glissBegin:tag]; break;
		case GD_FINGEREDTREM:
		case GD_FINGEREDTREMBEGIN:
			if (gatherNotesForTrem == 0) [tremoloList addObject:[[NSMutableArray alloc] initWithCapacity:NOTE_LIST]];
        	gatherNotesForTrem++; 
			break;
		case GD_FINGEREDTREMEND: gatherNotesForTrem--; break;
		case GD_TURN: [self startSymbol:tag :SYMBOLTURN]; break;
		case GD_MORDENT: [self startSymbol:tag :SYMBOLMORD]; break;
		case GD_RMORDENT: [self startSymbol:tag :SYMBOLMORDR]; break;
		case GD_NAIL: [self startSymbol:tag :SYMBOLNAIL]; break;
		case GD_BARTOKPIZZ: [self startSymbol:tag :SYMBOLBARTOK]; break;
		case GD_UPBOW: [self startSymbol:tag :SYMBOLUB]; break;
		case GD_DOWNBOW: [self startSymbol:tag :SYMBOLDB]; break;
		case GD_NOSYMBOL: symbolType = NO_SYMBOL; break;
		case GD_STAFFON: [self staffOnOff:tag :1]; break;
		case GD_STAFFOFF: [self staffOnOff:tag :0]; break;
	}
}
/***************************/
- (void)loadDocScale:(GuidoTag *)tag
{
	if (guidoPass == 1) {
		documentScaling = 1.0;
		if ([tag numArgs] > 0) {
			if ([tag getArgTypeAt:0] == 's') {
				documentScaling = atof([tag getStringAt:0]);
			}
			else if ([tag getArgTypeAt:0] == 'i') {
				documentScaling = (float)([tag getIntAt:0]); 
			}
			else if ([tag getArgTypeAt:0] == 'f') {
				documentScaling = ([tag getFloatAt:0]); 
			}
		}
		if (documentScaling > 2.5) documentScaling = 2.5;
		if (documentScaling < 0.5) documentScaling = 0.5;
		
	}
}

/***************************/
- (void)staffOnOff:(GuidoTag *)tag :(BOOL)onOff
{
	// the tag is offset from 0 --0 is the current staff in the part, 1 is the second, etc.
    char c = [tag getArgTypeAt:0];
    int tagID = 0;
    float durPos = [tag durPos];
	if (guidoPass == 1) {		
		if (c == 'i') {
			tagID = [tag getIntAt:0] - 1;
		}
		if (tagID < 0 ) tagID = 0;
		[scoreBuilder setHiddenStaff:durPos :tagID + staffNum :onOff];
	}
	// this might not work on parts that cross staves since the staffNum may have been incremented...
	
}

/***************************/
- (void)startTie:(GuidoTag *)tag
{
	int instance = [tag instance];
	if (instance < 1) instance = 1;
	firstTieInstance = instance;	
}
/***************************/
- (void)addToNewTie:(NWNote *)note :(int)instance
{
	if (instance < 1) instance = 1;
	[[masterTieList objectAtIndex:instance] addObject:[[NSMutableArray alloc] initWithCapacity:NOTE_LIST]];
	[self addToTie:note :instance];
}
/***************************/
- (void)addToTie:(NWNote *)note :(int)instance
{
	if (instance < 1) instance = 1;
	[[[masterTieList objectAtIndex:instance] lastObject] addObject:note];
}
/***************************/
- (void)endTie:(GuidoTag *)tag
{
	int instance = [tag instance];
	if (instance < 1) instance = 1;
	lastTieInstance = instance;
}
/***************************/
- (void)startSymbol:(GuidoTag *)tag :(int)which
{
	[self getFermataPos:tag];
	symbolType = which;
}
/***************************/
- (void)setStemPos:(GuidoTag *)tag
{
	stemPos = -1;
	if ([tag numArgs] > 0) {
		if ([tag getArgTypeAt:0] == 's') {
			stemPos = atoi([tag getStringAt:0]);
//			if (stemPos > 0) stemPos++;
//			else stemPos--; 
			stemDataSet = YES;
		}
		else if ([tag getArgTypeAt:0] == 'i') {
			stemPos = ([tag getIntAt:0]); 
//			if (stemPos > 0) stemPos++;
//			else stemPos--; 
			stemDataSet = YES;
		}
	}
}
/***************************/
- (void)addBreathMark:(GuidoTag *)tag  // this never has a range so it is called by endTag
{
	breathMarkTag = tag;
}
/***************************/
/***************************/
- (void)loadArticulation:(GuidoTag *)tag  // this never has a range so it is called by endTag
{
	int whichArtic = 0;
	articDirection = ABOVE_OR_BELOW;
	if ([tag numArgs] > 0) {
		if ([tag getArgTypeAt:0] == 's') {
			whichArtic = atoi([tag getStringAt:0]);
		}
		else if ([tag getArgTypeAt:0] == 'i') {
			whichArtic = ([tag getIntAt:0]); 
		}
	}
	[self getArticulationPos:tag];
	switch (whichArtic) {
		case NO_ARTICULATION: articType = NO_ARTIC; break;
		case MARCATO_ARTICULATION: articType = ART_HAT; break;
		case ACCENT_ARTICULATION: 
			if (articType == ART_DOT) articType = ART_ACCENTDOT;
			else if (articType == ART_TENUTO) articType = ART_ACCENTTENUTO;
			else articType = ART_ACCENT; 
			break;
		case STACC_ARTICULATION: 			
			if (articType == ART_ACCENT) articType = ART_ACCENTDOT;
			else if (articType == ART_TENUTO) articType = ART_TENUTODOT;
			else articType = ART_DOT; 
			break;
		case TENUTO_ARTICULATION: 
			if (articType == ART_ACCENT) articType = ART_ACCENTTENUTO;
			else if (articType == ART_DOT) articType = ART_TENUTODOT;	
			else articType = ART_TENUTO; 
			break;
		case STACCMO_ARTICULATION: 
			if (articType == ART_ACCENT) articType = ART_SPIKE;
			break;
		case HORNOPEN_ARTICULATION: 
			if (articType == ART_ACCENT) articType = ART_HNOPEN;
			break;
		case HORNCLOSED_ARTICULATION: 
			if (articType == ART_ACCENT) articType = ART_HNCLOSED;
			break;
		default: articType = NO_ARTIC;
	}
}

/***************************/
- (void)loadSymbol:(GuidoTag *)tag  // this never has a range so it is called by endTag
{
	int whichSymbol = 0;
	if ([tag numArgs] > 0) {
		if ([tag getArgTypeAt:0] == 's') {
			whichSymbol = atoi([tag getStringAt:0]);
		}
		else if ([tag getArgTypeAt:0] == 'i') {
			whichSymbol = ([tag getIntAt:0]); 
		}
	}
	[self getFermataPos:tag];
	if (whichSymbol == SYMBOL_TRILL) symbolAcc = [self getSymbolTrillAcc:tag];
	else symbolAcc = NO_TRILL_ACC;
	switch (whichSymbol) {
		case NO_SYMBOL: symbolType = NO_SYMBOL; break;
		case SYMBOL_TURN: symbolType = SYMBOLTURN; break;
		case SYMBOL_MORDENT: symbolType = SYMBOLMORD; break;
		case SYMBOL_RMORDENT: symbolType = SYMBOLMORDR; break;
		case SYMBOL_COMMA: symbolType = SYMBOLCOMMA; break;
		case SYMBOL_DB: symbolType = SYMBOLDB; break;
		case SYMBOL_UB: symbolType = SYMBOLUB; break;
		case SYMBOL_TRILL: symbolType = SYMBOLTRILL; break;
		case SYMBOL_CODA: symbolType = SYMBOLCODA; break;
		case SYMBOL_SIGNA: symbolType = SYMBOLSIGNA; break;
		case SYMBOL_BARTOK: symbolType = SYMBOLBARTOK; break;
		case SYMBOL_DAMP: symbolType = SYMBOLDAMP; break;
		case SYMBOL_DAMPALL: symbolType = SYMBOLDAMPALL; break;
		case SYMBOL_NAIL: symbolType = SYMBOLNAIL; break;
		case SYMBOL_NAILPIZZ: symbolType = SYMBOLNAILPIZZ; break;
		case SYMBOL_FERM: symbolType = FERMNORM; break;
		case SYMBOL_FERMLARGE: symbolType = FERMLARGE; break;
		case SYMBOL_FERMSLASH: symbolType = FERMSLASH; break;
		case SYMBOL_HARMONIC: symbolType = FERMHARM; break;
		case SYMBOL_STOPPED: symbolType = FERMPLUS; break;
		case SYMBOL_FERMANGLED: symbolType = FERMANGLED; break;
		default: symbolType = NO_SYMBOL;
	}
}
/***************************/
- (void)setAlterInterval:(GuidoTag *)tag
{
	if ([tag numArgs] > 0) {
		if ([tag getArgTypeAt:0] == 'f') {
			alterInterval = [tag getFloatAt:0];
		}
		else if ([tag getArgTypeAt:0] == 's') {
			alterInterval = atof([tag getStringAt:0]);
		}
		else if ([tag getArgTypeAt:0] == 'i') {
			alterInterval = ([tag getIntAt:0] * .01);  // expressed as cents...
		}
		if (alterInterval < -2.0 || alterInterval > 2.0) alterInterval = 0.0;
	}		
}
/***************************/
- (void)calcTremolo:(GuidoTag *)tag
{
	int numTrem = 0;
	if ([tag numArgs] > 0) {
		if ([tag getArgTypeAt:0] == 'i') {
			numTrem = [tag getIntAt:0];
		}
		else if ([tag getArgTypeAt:0] == 's') {
			numTrem = atoi([tag getStringAt:0]);
		}
	}
	if (numTrem) {
		switch (numTrem) {
			case 8: guidoTremoloValue = 1; break;
			case 16: guidoTremoloValue = 2; break;
			case 32: guidoTremoloValue = 3; break;
			case 64: guidoTremoloValue = 4; break;
			case 128: guidoTremoloValue = 5; break;
			case 256: guidoTremoloValue = 6; break;
			default: guidoTremoloValue = 3; break;
		}
	}
	else guidoTremoloValue = 3;
}
			
/****************************************/
/****************************************/

- (void)addSlurUsing:(GuidoTag *)tag
{
	int i;
	int numArgs = [tag numArgs];
	int slurDirection = SLUR_UNDEFINED;
	char *string;
	char c;
	int dx = 0;
	int dy = 0;
	SlurData *slurData;
 	for (i = 0; i < numArgs; i++) {
 		c = [tag getArgTypeAt:i];
		 if (!strcmp([tag getTagNameAt:i], "curve")) {
 			if (c == 's') {
 				string = [tag getStringAt:i];
 				if (!strcmp("up", string)) slurDirection = SLUR_ABOVE;
 				else if (!strcmp("down", string)) slurDirection = SLUR_BELOW;
 			}
 			else if (c == 'i') {
 				slurDirection = ([tag getIntAt:i] == 0 ? SLUR_ABOVE : SLUR_BELOW);  // 0 or 1
 			}
 		}
 		else if (!strcmp([tag getTagNameAt:i], "dx")) dx = [self extractPosFrom:tag :i];
 		else if (!strcmp([tag getTagNameAt:i], "dy")) dy = [self extractPosFrom:tag :i];
	}
#ifdef GUIDO_VERBOSE	
	NSLog(@"slur data: direction: %d dx: %d dy: %d", slurDirection, dx, dy);
#endif	
	slurData = [[SlurData alloc] initWithData: slurDirection :(float)dx :(float)dy :0.0 :0.0];
 	[slurDataList addObject:slurData];

//    [slurTagList addObject:tag];
}
/****************************************/
- (void)addBeamUsing:(GuidoTag *)tag
{
	gatherNotesForBeam--;
}
/****************************************/
- (void)addTieUsing:(GuidoTag *)tag
{
	gatherNotesForTie--;
}
/****************************************/
#define DEFAULT_TITLE_STEPS 16
- (void)addTitleUsing:(GuidoTag *)tag
{
    id theImage;
	int mNum;
	float beatPos;
	float pOffset;
    NSColor *color;
    NSRect bounds;
    char *string = [tag getStringAt:0];
    if (strlen(string)) {
        bounds.origin.x = 300.0;
        bounds.origin.y = [(Page *)[[SCORE pageList] objectAtIndex:0] topMargin] + (.5 * INCH);
        bounds.size.width = 200.0;
        bounds.size.height = 32.0;
        theImage = [[NWText alloc] initTextFrame:bounds inView:[SCORE pageView]];
        [theImage setRoutineCode:TEXT];
        [theImage setImageID:[SCORE nextID]];
        [theImage setPointSize:[SCORE currentImageSize]];
        [[(NWText *)theImage text] setString:[NSString stringWithCString:string encoding:NSUTF8StringEncoding]];
        [theImage setAlignment:NSTextAlignmentCenter];
        [theImage resetCoords];
        [theImage setStaffAssoc:nil];
        color = [controller getTextColor];
        [theImage setTextFillColor:color];
		[theImage setSteps:DEFAULT_TITLE_STEPS];
		mNum = [SCORE findMeasureFromCoords:bounds.origin.x :bounds.origin.y];
        [theImage setMeasureNum:mNum];
		beatPos = [SCORE getBeatPosFromX:bounds.origin.x inMeasure:mNum];
		[theImage setBeatPos:beatPos];
        [theImage setVoiceNum:(voiceNum < 0 ? 0 : voiceNum)];
        [theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
        [theImage setNAScore:SCORE];
        [theImage setPageNum:[SCORE cPage]];
        [theImage setPageView:[SCORE pageView]];
		[theImage setFontSizeTo:24.0];
		pOffset = [EDITOR calcDurFrom:0 :0.0 to:mNum :beatPos inScore:SCORE] + masterBeatAdjuster;
		[theImage setPasteOffset:pOffset];
        [SCORE addTitleText:theImage];	// add the image
//        [SCORE removeFromTextList:theImage]; // then remove it
        [guidoList addObject:theImage];
    }
}
/****************************************/
- (void)addComposerUsing:(GuidoTag *)tag
{
    id theImage;
    NSColor *color;
    NSRect bounds;
	int mNum;
	float beatPos, pOffset;
    char *string = [tag getStringAt:0];
    if (strlen(string)) {
        bounds.origin.x = 600.0;
        bounds.origin.y = [(Page *)[[SCORE pageList] objectAtIndex:0] topMargin] + (.5 * INCH);
        bounds.size.width = TEXT_DEF_WIDTH;
        bounds.size.height = 24.0;
        theImage = [[NWText alloc] initTextFrame:bounds inView:[SCORE pageView]];
        [theImage setRoutineCode:TEXT];
        [theImage setImageID:[SCORE nextID]];
        [theImage setPointSize:[SCORE currentImageSize]];
        [[(NWText *)theImage text] setString:[NSString stringWithCString:string encoding:NSUTF8StringEncoding]];
        [theImage resetCoords];
        [theImage setStaffAssoc:nil];
        color = [controller getTextColor];
        [theImage setTextFillColor:color];
        [theImage setSteps:TEMPO_DEFAULT_STEPS];
		mNum = [SCORE findMeasureFromCoords:bounds.origin.x :bounds.origin.y];
        [theImage setMeasureNum:mNum];
		beatPos = [SCORE getBeatPosFromX:bounds.origin.x inMeasure:mNum];
		[theImage setBeatPos:beatPos];
		[theImage setFontSizeTo:12.0];
		pOffset = [EDITOR calcDurFrom:0 :0.0 to:mNum :beatPos inScore:SCORE] + masterBeatAdjuster;
		[theImage setPasteOffset:pOffset];
		[theImage setVoiceNum:(voiceNum < 0 ? 0 : voiceNum)];
        [theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
        [theImage setNAScore:SCORE];
        [theImage setPageNum:[SCORE cPage]];
        [theImage setPageView:[SCORE pageView]];
        [SCORE addTitleText:theImage];	// add the image
//        [SCORE removeFromTextList:theImage]; // then remove it
        [guidoList addObject:theImage];
    }
}
/****************************************/
- (NSFont *)createFont:(GuidoTag *)tag
{
	char c;
	int i;
	char *tagName;
	int numArgs = [tag numArgs];
    char defaultFontName[] = "Times-Roman";
	char *family = defaultFontName;
	NSString *fontName;
	int face = KH_PLAIN;
	int weight = KH_PLAIN;
	float fSize = -1.0;
	NSFont *font;
	for (i = 0; i < numArgs; i++) {
		tagName = [tag getTagNameAt:i];
		c = [tag getArgTypeAt:i];
		if (!strcmp(tagName, "style")) {
			if (c == 's') {
				if (!strcmp([tag getStringAt:i], "bold")) face = KH_BOLD;
				else if (!strcmp([tag getStringAt:i], "italic")) face = KH_ITALIC;
				else if (!strcmp([tag getStringAt:i], "bolditalic")) face = KH_BOLDITALIC;
			}
		}
		if (!strcmp(tagName, "weight")) {
			if (c == 's') {
				if (!strcmp([tag getStringAt:i], "bold")) weight = KH_BOLD;
			}
		}
		else if (!strcmp(tagName, "size")) {
			if (c == 'i') fSize = (float)[tag getIntAt:i];
			else if (c == 'f') fSize = [tag getFloatAt:i];
			else if (c == 's') fSize = atoi([tag getStringAt:i]);
		}
		else if (!strcmp(tagName, "family")) {
			if (c == 's') {
				family = [tag getStringAt:i];
			}
		}
	}
	if (fSize == -1.0) fSize = DEF_FONT_SIZE;
	else {
		fSize *= documentScaling;
		fSize = ceil(fSize);
		if (fSize < 8.0) fSize = 8.0;  // otherwise it is just too small....
	}
	
#ifdef GUIDO_VERBOSE
	NSLog(@"font size is %f mult is %f\n", fSize, documentScaling);
#endif
	fontName = [NSString stringWithUTF8String:(const char *)family];
	font = [NSFont fontWithName:fontName size:fSize];
	if (!font) font = [self findClosestFontMatchTo:fontName :fSize];
	if (!font) font = [NSFont fontWithName:@"Times-Roman" size:fSize];
	switch (face) {
		case KH_PLAIN:
			if (weight == KH_BOLD)
				font = [[NSFontManager sharedFontManager] convertFont:font toHaveTrait:NSBoldFontMask];
			break;
		case KH_ITALIC:
			if (weight == KH_BOLD)
				font = [[NSFontManager sharedFontManager] convertFont:font toHaveTrait:(NSBoldFontMask | NSItalicFontMask)];
			else 
				font = [[NSFontManager sharedFontManager] convertFont:font toHaveTrait:NSItalicFontMask];
			break;
		case KH_BOLD:
			font = [[NSFontManager sharedFontManager] convertFont:font toHaveTrait:NSBoldFontMask];
			break;
		case KH_BOLDITALIC:
			font = [[NSFontManager sharedFontManager] convertFont:font toHaveTrait:(NSBoldFontMask | NSItalicFontMask)];
			break;
	}
	return font;
}
/****************************************/
- (NSMutableString *)removeSpaces:(NSString *)inString
{
	NSArray *sArray = [inString componentsSeparatedByString:@" "];
	NSMutableString *newString = [NSMutableString stringWithString:@""];
	UInt16 i;
//	[newString retain];
	for (i = 0; i < [sArray count]; ++i) {
		[newString appendString:[sArray objectAtIndex:i]];
	}
	return newString;
}
/****************************************/
- (NSMutableString *)removeString:(NSString *)face fromString:(NSString *)inString
{
	NSArray *sArray = [inString componentsSeparatedByString:face];
	NSMutableString *newString = [NSMutableString stringWithString:@""];
	UInt16 i;
	for (i = 0; i < [sArray count]; ++i) {
	if ([[sArray objectAtIndex:i] length])
		[newString appendString:[sArray objectAtIndex:i]];
	}
	return newString;
}
/****************************************/
#define NORMAL_WEIGHT 5
/****************************************/
- (NSFont *)findClosestFontMatchTo:(NSString *)fontName :(float)fSize
{
	NSArray *fontArray = [[NSFontManager sharedFontManager] availableFonts];
	NSEnumerator *enum1 = [fontArray objectEnumerator];
	NSRange range;
	NSString *wFont;
	NSString *fontFamily = nil;
	NSFont *theFont = nil;
	int face = KH_PLAIN;
	NSString *shortName = [self removeSpaces:fontName];
	NSString *shorterName;
	range = [fontName rangeOfString:@"Pro"];
	if (range.length != 0) {
		face = KH_PLAIN;
		shortName = [self removeString:@"Pro" fromString:shortName];
	}
	range = [fontName rangeOfString:@"Regular"];
	if (range.length != 0) {
		face = KH_PLAIN;
		shortName = [self removeString:@"Regular" fromString:shortName];
		}
	range = [fontName rangeOfString:@"Reg"];
	if (range.length != 0) {
		face = KH_PLAIN;
		shortName = [self removeString:@"Reg" fromString:shortName];
	}
	range = [fontName rangeOfString:@"Light"];
	if (range.length != 0) {
		face = KH_PLAIN;
		shortName = [self removeString:@"Light" fromString:shortName];
	}
	range = [fontName rangeOfString:@"BoldItalic" ];
	if (range.length != 0) {
		face = KH_BOLDITALIC;
		shortName = [self removeString:@"BoldItalic" fromString:shortName];
	}
	range = [fontName rangeOfString:@"Bold"];
	if (range.length != 0) {
		face = KH_BOLD;
		shortName = [self removeString:@"Bold" fromString:shortName];
	}
	range = [fontName rangeOfString:@"Italic"];
	if (range.length != 0) {
		face = KH_ITALIC;
		shortName = [self removeString:@"Italic" fromString:shortName];
	}
	range = [fontName rangeOfString:@"Oblique"];
	if (range.length != 0) {
		face = KH_ITALIC;
		shortName = [self removeString:@"Oblique" fromString:shortName];
	}
	range = [fontName rangeOfString:@"Std"];
	if (range.length != 0) {
		face = KH_PLAIN;
		shortName = [self removeString:@"Std" fromString:shortName];
	}
	shorterName = [shortName substringWithRange:NSMakeRange(1, [shortName length]-2)];
	while ((wFont = [enum1 nextObject])) {
		range = [wFont rangeOfString:shortName];
		if (range.location != NSNotFound) {
			fontFamily = [[NSFont fontWithName:wFont size:fSize] familyName];
			break;
		}
	}
	if (!theFont) {
		enum1 = [fontArray objectEnumerator];
		while ((wFont = [enum1 nextObject])) {
			range = [wFont rangeOfString:shortName];
			if (range.location != NSNotFound) {
				fontFamily = [[NSFont fontWithName:wFont size:fSize] familyName];
				break;
			}
		}
	}
	if (fontFamily) {
		if (face == KH_BOLDITALIC) 
			theFont = [[NSFontManager sharedFontManager] fontWithFamily:fontFamily traits:((NSBoldFontMask | NSItalicFontMask))  weight:NORMAL_WEIGHT size:fSize];
		else if (face == KH_BOLD) 
			theFont = [[NSFontManager sharedFontManager] fontWithFamily:fontFamily traits:((NSBoldFontMask)) weight:NORMAL_WEIGHT size:fSize];
		else if (face == KH_ITALIC) 
			theFont = [[NSFontManager sharedFontManager] fontWithFamily:fontFamily traits:((NSItalicFontMask)) weight:NORMAL_WEIGHT size:fSize];
		else 
			theFont = [[NSFontManager sharedFontManager] fontWithFamily:fontFamily traits:((NSUnboldFontMask)) weight:NORMAL_WEIGHT size:fSize];
	}
	return theFont;
}
/****************************************/
- (NSUInteger)couldBeTempo:(NSString *)uString
{
//	NSArray *array;
	NSRange found = [uString rangeOfString:@"="];
	if (found.length > 0)  return found.length;
	return 0;
}
/****************************************/
- (void)addRehearsalUsing:(GuidoTag *)tag
{
	[self addRehearsal:tag];
	if ([[guidoList lastObject] routineCode] == DIMTEXT) {
		if ([self isASmallNumber:[[(NWText *)[guidoList lastObject] text] string]]) [[guidoList lastObject] setHasCircle:YES];
		else [[guidoList lastObject] setHasBox:YES];
	}
}
/****************************************/
- (BOOL)isASmallNumber:(NSString *)testString
{
	unichar buffer[6];
	int i;
	if ([testString length] > 3) return NO;
	[testString getCharacters:(unichar *)buffer range:NSMakeRange(0, [testString length])];
	for (i = 0; i < (int)[testString length]; ++i) {
		if (buffer[i] < '0' || buffer[i] > '9') return NO;
	}
	return YES;
}
/****************************************/
#define REHEARSAL_OFFSET 12
- (void)addRehearsal:(GuidoTag *)tag
{
    id theImage;
	int i;
	int dy = REHEARSAL_OFFSET;
	char c;
    NSRect bounds;
    int justify = NSTextAlignmentLeft;
	int numArgs = [tag numArgs];
    float xPos = 10000.0;
    float yPos = 10000.0;
	int xOffset = 0;
	NSMutableString *uString = [NSMutableString stringWithUTF8String:[tag getStringAt:0]];
	uString = [self removeHTMLJunk:uString];
	NSFont *font = [self createFont:tag];
	for (i = 0; i < numArgs; i++) {
		c = [tag getArgTypeAt:i];
		if (!strcmp([tag getTagNameAt:i], "dy")) {
			if (c == 's') dy = atoi([tag getStringAt:i]);
			else if (c == 'i') dy = [tag getIntAt:i];
			else if (c == 'f') dy = (int)[tag getFloatAt:i];
		}		
	 	else if (!strcmp([tag getTagNameAt:i], "dx")) {
			if (c == 's') xOffset = atoi([tag getStringAt:i]);
			else if (c == 'i') xOffset = [tag getIntAt:i];
			else if (c == 'f') xOffset = (int)[tag getFloatAt:i];
		}		
	 	else if (!strcmp([tag getTagNameAt:i], "xOffset")) {
			if (c == 's') xOffset = atoi([tag getStringAt:i]);
			else if (c == 'i') xOffset = [tag getIntAt:i];
			else if (c == 'f') xOffset = (int)[tag getFloatAt:i];
		}		
	}
    if ([uString length]) {
		if (dy == REHEARSAL_OFFSET && xOffset == 0) {
			if ([guidoList count] && [[guidoList lastObject] routineCode] == DIMTEXT) {
				if ([[guidoList lastObject] hasBox] || [[guidoList lastObject] hasCircle]) {
					[[guidoList lastObject] addTextWithString:uString andFont:font];
					return;
				}
			}		
		}
        bounds.origin.y = yPos;
        bounds.origin.x = xPos;
        bounds.size.width = TEXT_DEF_WIDTH;
        bounds.size.height = [font pointSize];
        theImage = [[NWDimText alloc] initTextFrame:bounds inView:[SCORE pageView]];
        [theImage setRoutineCode:DIMTEXT];
        [theImage setImageID:[SCORE nextID]];
        [theImage setPointSize:[SCORE currentImageSize]];		
		[theImage setSteps:dy - 2];
		[theImage setXOffset:(xOffset * ([SCORE currentImageSize] / 8.0)) - ([font pointSize])];
		[theImage setFont:font];
		[[(NWText *)theImage text] setString:uString];
 		[theImage setAlignment:(NSTextAlignment)justify];
        [theImage resetCoords];
        [theImage setStaffAssoc:nil];		
        [theImage setPasteOffset:[tag durPos] + masterBeatAdjuster];
        [theImage setMeasureNum:0];
        [theImage setVoiceNum:(voiceNum < 0 ? 0 : voiceNum)];
        [theImage setSaveStaffNum:(voiceNum < 0 ? 0 : voiceNum) / [SCORE voicesPerStaff]];
        [theImage setNAScore:SCORE];
        [theImage setPageNum:[SCORE cPage]];
        [theImage setPageView:[SCORE pageView]];
        [SCORE addText:theImage];	// add the image
        [guidoList addObject:theImage];
    }
}
/****************************************/
- (BOOL)checkSibeliusDynamic:(NSFont *)font :(GuidoTag *)tag :(NSString *)uString
{
    int rCode = 0;
    int dx, dy;
    float xOffset = 0.0;
    if ([[font fontName] isEqualToString:@"OpusText"] || [[font fontName] isEqualToString:@"OpusTextStd"]) {
        rCode = [self findEmbeddedDynamic:(char *)[uString UTF8String]];
        if (rCode != 0) {
            [self getOffsets:tag :&dx :&dy];
            xOffset = dx * ([SCORE currentImageSize] / 8.0);
            dy -= 3;
            [self addDynamic:rCode at:[tag durPos] :dy :0.0];
            return YES;
        }
    }
    return NO;
}
/****************************************/
- (void)addTextUsing:(GuidoTag *)tag
{
    id theImage;
	int i;
	int dy = XML_TOPLINE_STEPS;	// by default dy is the top line....
	char c;
    NSRect bounds;
    int justify = NSTextAlignmentLeft;
	int numArgs = [tag numArgs];
    float xPos = 10000.0;
    float yPos = 10000.0;
	int xOffset = 0;
	float beatOffset = 0.0;
	int loc = 0;
	NSMutableString *uString = [NSMutableString stringWithUTF8String:[tag getStringAt:0]];
	uString = [self removeHTMLJunk:uString];
	NSFont *font = [self createFont:tag];
    if ([self checkSibeliusDynamic:font :tag :uString]) return;
	for (i = 0; i < numArgs; i++) {
		c = [tag getArgTypeAt:i];
		if (!strcmp([tag getTagNameAt:i], "justify")) {
			if (c == 's') {
                if (!strcmp([tag getStringAt:i], "center")) justify = NSTextAlignmentCenter;
                else if (!strcmp([tag getStringAt:i], "right")) justify = NSTextAlignmentRight;
			}
		}
		else if (!strcmp([tag getTagNameAt:i], "halign")) {
			if (c == 's') {
                if (!strcmp([tag getStringAt:i], "center")) justify = NSTextAlignmentCenter;
                else if (!strcmp([tag getStringAt:i], "right")) justify = NSTextAlignmentRight;
			}
		}
		else if (!strcmp([tag getTagNameAt:i], "dy")) {
			if (c == 's') dy = atoi([tag getStringAt:i]);
			else if (c == 'i') dy = [tag getIntAt:i];
			else if (c == 'f') dy = (int)[tag getFloatAt:i];
		}		
	 	else if (!strcmp([tag getTagNameAt:i], "dx")) {
			if (c == 's') xOffset = atoi([tag getStringAt:i]);
			else if (c == 'i') xOffset = [tag getIntAt:i];
			else if (c == 'f') xOffset = (int)[tag getFloatAt:i];
		}		
	 	else if (!strcmp([tag getTagNameAt:i], "xOffset")) {
			if (c == 's') xOffset = atoi([tag getStringAt:i]);
			else if (c == 'i') xOffset = [tag getIntAt:i];
			else if (c == 'f') xOffset = (int)[tag getFloatAt:i];
		}		
	 	else if (!strcmp([tag getTagNameAt:i], "beatOffset")) {
			if (c == 's') beatOffset = atof([tag getStringAt:i]);
			else if (c == 'i') beatOffset = (float)[tag getIntAt:i];
			else if (c == 'f') beatOffset = [tag getFloatAt:i];
		}		
	}
    if ([uString length]) {
	
//		if (xPos == 10000.0) {
//			NSLog(@"no xposition specified...  use currentPos");
//		}
		
		if (dy == XML_TOPLINE_STEPS && xOffset == 0  && xPos != 10000.0) {
			if ([guidoList count] && [[guidoList lastObject] routineCode] == DIMTEXT) {
				[[guidoList lastObject] addTextWithString:uString andFont:font];
				return;			
			}		
		}
        
        
        bounds.origin.y = yPos;
        bounds.origin.x = xPos;
        bounds.size.width = TEXT_DEF_WIDTH;
        bounds.size.height = [font pointSize];
        theImage = [[NWDimText alloc] initTextFrame:bounds inView:[SCORE pageView]];
        [theImage setRoutineCode:DIMTEXT];
        [theImage setImageID:[SCORE nextID]];
        [theImage setPointSize:[SCORE currentImageSize]];		
		[theImage setSteps:dy - 3];  // adjust by the font size...
		if (beatOffset != 0.0) [theImage setXOffset:0.0];
		else [theImage setXOffset:xOffset * ([SCORE currentImageSize] / 8.0)];
//		beatOffset += 0.25;
        beatOffset += 0.00;
		loc = [self parseTempoInText:uString :[tag durPos] + beatOffset];
		if (loc) {
			uString = [NSMutableString stringWithFormat:@"q %@", [uString substringWithRange:NSMakeRange(loc + 1, [uString length] - (loc + 1))]];
			float oSize = [font pointSize];
			if ([[font fontName] isEqualToString:@"Scriabin"]) {
				[theImage setFont:font];
			}
			else [theImage setFont:[NSFont fontWithName:@"Helvetica" size:oSize * .75]];
			[[(NWText *)theImage text] setString:uString];
			[theImage changeFont:[NSFont fontWithName:@"Scriabin" size:oSize] onRange:NSMakeRange(0, loc)];
		}
		else {
			[[(NWText *)theImage text] setString:uString];
			[[(NWText *)theImage text] setFont:font];
		}
 		[theImage setAlignment:(NSTextAlignment)justify];
        [theImage resetCoords];
        [theImage setStaffAssoc:nil];
		[theImage setPasteOffset:[tag durPos] + beatOffset + masterBeatAdjuster];  // this ensures that the text does not end up on the next measure (system...)
        [theImage setMeasureNum:0];
        [theImage setVoiceNum:(voiceNum < 0 ? 0 : voiceNum)];
        [theImage setSaveStaffNum:(voiceNum < 0 ? 0 : voiceNum) / [SCORE voicesPerStaff]];
        [theImage setNAScore:SCORE];
        [theImage setPageNum:[SCORE cPage]];
        [theImage setPageView:[SCORE pageView]];
        [SCORE addText:theImage];	// add the image
									//  [SCORE removeFromTextList:theImage]; // then remove it
        [guidoList addObject:theImage];
    }
}
/****************************************/
//enum { TEMPO_HNOTEDOT = 0, TEMPO_HNOTE, TEMPO_QNOTEDOT, TEMPO_QNOTE, TEMPO_ENOTEDOT, TEMPO_ENOTE, TEMPO_SNOTEDOT, TEMPO_SNOTE };

- (int)getNoteTypeFrom:(NSString *)s1
{
	if ([s1 isEqualToString:@"q"]) return TEMPO_QNOTE;
	else if ([s1 isEqualToString:@"q "]) return TEMPO_QNOTE;
	else if ([s1 isEqualToString:@"q."]) return TEMPO_QNOTEDOT;
	else if ([s1 isEqualToString:@"q ."]) return TEMPO_QNOTEDOT;
	else if ([s1 isEqualToString:@"q . "]) return TEMPO_QNOTEDOT;
	else if ([s1 isEqualToString:@"h"]) return TEMPO_HNOTE;
	else if ([s1 isEqualToString:@"h "]) return TEMPO_HNOTE;
	else if ([s1 isEqualToString:@"h."]) return TEMPO_HNOTEDOT;
	else if ([s1 isEqualToString:@"h ."]) return TEMPO_HNOTEDOT;
	else if ([s1 isEqualToString:@"h . "]) return TEMPO_HNOTEDOT;
	else if ([s1 isEqualToString:@"e"]) return TEMPO_ENOTE;
	else if ([s1 isEqualToString:@"e "]) return TEMPO_ENOTE;
	else if ([s1 isEqualToString:@"e."]) return TEMPO_ENOTEDOT;
	else if ([s1 isEqualToString:@"e ."]) return TEMPO_ENOTEDOT;
	else if ([s1 isEqualToString:@"e . "]) return TEMPO_ENOTEDOT;
	else if ([s1 isEqualToString:@"s"]) return TEMPO_SNOTE;
	else if ([s1 isEqualToString:@"s "]) return TEMPO_SNOTE;
	else if ([s1 isEqualToString:@"s."]) return TEMPO_SNOTEDOT;
	else if ([s1 isEqualToString:@"s ."]) return TEMPO_SNOTEDOT;
	else if ([s1 isEqualToString:@"s . "]) return TEMPO_SNOTEDOT;
	else if ([s1 isEqualToString:@"1/16"]) return TEMPO_SNOTE;	
	else if ([s1 isEqualToString:@"3/32"]) return TEMPO_SNOTEDOT;
	else if ([s1 isEqualToString:@"1/8"]) return TEMPO_ENOTE;
	else if ([s1 isEqualToString:@"3/16"]) return TEMPO_ENOTEDOT;
	else if ([s1 isEqualToString:@"1/4"]) return TEMPO_QNOTE;
	else if ([s1 isEqualToString:@"3/8"]) return TEMPO_QNOTEDOT;
	else if ([s1 isEqualToString:@"1/2"]) return TEMPO_HNOTE;
	else if ([s1 isEqualToString:@"3/4"]) return TEMPO_HNOTEDOT;
	else if ([s1 isEqualToString:@"1/16."]) return TEMPO_SNOTEDOT;
	else if ([s1 isEqualToString:@"1/8."]) return TEMPO_ENOTEDOT;
	else if ([s1 isEqualToString:@"1/4."]) return TEMPO_QNOTEDOT;
	else if ([s1 isEqualToString:@"1/2."]) return TEMPO_HNOTEDOT;
	else if ([s1 isEqualToString:@"1/16 "]) return TEMPO_SNOTE;	
	else if ([s1 isEqualToString:@"3/32 "]) return TEMPO_SNOTEDOT;
	else if ([s1 isEqualToString:@"1/8 "]) return TEMPO_ENOTE;
	else if ([s1 isEqualToString:@"3/16 "]) return TEMPO_ENOTEDOT;
	else if ([s1 isEqualToString:@"1/4 "]) return TEMPO_QNOTE;
	else if ([s1 isEqualToString:@"3/8 "]) return TEMPO_QNOTEDOT;
	else if ([s1 isEqualToString:@"1/2 "]) return TEMPO_HNOTE;
	else if ([s1 isEqualToString:@"3/4 "]) return TEMPO_HNOTEDOT;
	else if ([s1 isEqualToString:@"1/16. "]) return TEMPO_SNOTEDOT;
	else if ([s1 isEqualToString:@"1/8. "]) return TEMPO_ENOTEDOT;
	else if ([s1 isEqualToString:@"1/4. "]) return TEMPO_QNOTEDOT;
	else if ([s1 isEqualToString:@"1/2. "]) return TEMPO_HNOTEDOT;
	else if ([s1 isEqualToString:@"[1/16]"]) return TEMPO_SNOTE;	
	else if ([s1 isEqualToString:@"[3/32]"]) return TEMPO_SNOTEDOT;
	else if ([s1 isEqualToString:@"[1/8]"]) return TEMPO_ENOTE;
	else if ([s1 isEqualToString:@"[3/16]"]) return TEMPO_ENOTEDOT;
	else if ([s1 isEqualToString:@"[1/4]"]) return TEMPO_QNOTE;
	else if ([s1 isEqualToString:@"[3/8]"]) return TEMPO_QNOTEDOT;
	else if ([s1 isEqualToString:@"[1/2]"]) return TEMPO_HNOTE;
	else if ([s1 isEqualToString:@"[3/4]"]) return TEMPO_HNOTEDOT;
	else if ([s1 isEqualToString:@"[1/16.]"]) return TEMPO_SNOTEDOT;
	else if ([s1 isEqualToString:@"[1/8.]"]) return TEMPO_ENOTEDOT;
	else if ([s1 isEqualToString:@"[1/4.]"]) return TEMPO_QNOTEDOT;
	else if ([s1 isEqualToString:@"[1/2.]"]) return TEMPO_HNOTEDOT;
	else if ([s1 isEqualToString:@"[1/16] "]) return TEMPO_SNOTE;	
	else if ([s1 isEqualToString:@"[3/32] "]) return TEMPO_SNOTEDOT;
	else if ([s1 isEqualToString:@"[1/8] "]) return TEMPO_ENOTE;
	else if ([s1 isEqualToString:@"[3/16] "]) return TEMPO_ENOTEDOT;
	else if ([s1 isEqualToString:@"[1/4] "]) return TEMPO_QNOTE;
	else if ([s1 isEqualToString:@"[3/8] "]) return TEMPO_QNOTEDOT;
	else if ([s1 isEqualToString:@"[1/2] "]) return TEMPO_HNOTE;
	else if ([s1 isEqualToString:@"[3/4] "]) return TEMPO_HNOTEDOT;
	else if ([s1 isEqualToString:@"[1/16.] "]) return TEMPO_SNOTEDOT;
	else if ([s1 isEqualToString:@"[1/8.]"]) return TEMPO_ENOTEDOT;
	else if ([s1 isEqualToString:@"[1/4.] "]) return TEMPO_QNOTEDOT;
	else if ([s1 isEqualToString:@"[1/2.] "]) return TEMPO_HNOTEDOT;
	else return TEMPO_QNOTE;
}
/**********************************/
- (void)buildTempoStruct:(NSString *)s1 :(float)durPos
{
	int tempo = 60;
	int noteType;
	NSArray *array = [s1 componentsSeparatedByString:@"="];
	if ([array count] == 2) {
		noteType = [self getNoteTypeFrom:[array objectAtIndex:0]];
		tempo = [[array objectAtIndex:1] intValue];
		if (tempo > 0 && noteType) {
			if (tempoCounter == 0 || durPos > tStruct[tempoCounter].bPos) {
				tStruct[tempoCounter].tempo = tempo;
				tStruct[tempoCounter].bPos = durPos;
				tStruct[tempoCounter].noteType = noteType;
				tempoCounter++;
			}
		}
	}
}	
/**********************************/
- (int)parseTempoInText:(NSString *)uString :(float)durPos
{
	NSUInteger loc = [self couldBeTempo:uString];
	if (loc) [self buildTempoStruct:uString :durPos];
	return (int)loc;
}
/****************************************/
- (float)extractPosFrom:(GuidoTag *)tag :(int)index
{
	char c = [tag getArgTypeAt:index];
	char *aString;
	NSString *number;
	NSScanner *scan;
	float pos = 0.0;
	if (c == 's') {
		aString = [tag getStringAt:index];
		if (aString) {
			scan = [NSScanner scannerWithString:[NSString stringWithCString:aString encoding:NSUTF8StringEncoding]];			
			[scan scanUpToString:@"hs" intoString:&number];
			pos = atof([number UTF8String]);
		}
	}
	else if (c == 'i') pos = (float)[tag getIntAt:index];
	else if (c == 'f') pos = [tag getFloatAt:index];
	return pos;
}
/****************************************/
- (void)adjustBoundsWith:(NSString *)string :(NSFont *)font :(int)justify :(NSRect *)bounds
{
	float width = [CONTROLLER widthOfString:font :string] + ([font pointSize] * .25);
	switch (justify) {
        case NSTextAlignmentLeft:
			bounds->size.width = width;
			break;
        case NSTextAlignmentCenter:			
			bounds->size.width = width;
			bounds->origin.x -= width / 2.0;
			break;
        case NSTextAlignmentRight:			
			bounds->size.width = width;
			bounds->origin.x -= width;
			break;
	}
}
/****************************************/
- (void)addPageTextUsing:(GuidoTag *)tag
{
    id theImage;
    NSRect bounds;
 	int i;
	ScoreView *score = SCORE;
	unsigned pageNum = 0;
	PageView *pageView;
	Page *page;
	char c;
    int justify = NSTextAlignmentLeft;
	int numArgs = [tag numArgs];
    float xPos = 10000.0;
    float yPos = 10000.0;
	float dx = 0.0;
	float dy = 0.0;
	NSMutableString *uString = [NSMutableString stringWithUTF8String:[tag getStringAt:0]];	
	NSFont *font = [self createFont:tag];
	for (i = 0; i < numArgs; i++) {
		c = [tag getArgTypeAt:i];
		if (!strcmp([tag getTagNameAt:i], "pagenum")) {
			if (c == 's') pageNum = atoi([tag getStringAt:i] - 1);
			else if (c == 'i') pageNum = [tag getIntAt:i] - 1;
			else if (c == 'f') pageNum = (int)[tag getFloatAt:i] - 1;
		}		
		else if (!strcmp([tag getTagNameAt:i], "justify")) {
			if (c == 's') {
                if (!strcmp([tag getStringAt:i], "center")) justify = NSTextAlignmentCenter;
                else if (!strcmp([tag getStringAt:i], "right")) justify = NSTextAlignmentRight;
                else if (!strcmp([tag getStringAt:i], "left")) justify = NSTextAlignmentLeft;
			}
			lastJustify = justify;
		}
		else if (!strcmp([tag getTagNameAt:i], "dx")) dx = [self extractPosFrom:tag :i];
		else if (!strcmp([tag getTagNameAt:i], "dy"))  dy = [self extractPosFrom:tag :i];
		else if (!strcmp([tag getTagNameAt:i], "xpos")) {
			xPos = [self extractPosFrom:tag :i];
			lastXPos = xPos;
		}
		else if (!strcmp([tag getTagNameAt:i], "ypos")) {
			yPos = [self extractPosFrom:tag :i];
			lastYPos = yPos;
		}
	}
    if ([uString length] > 0) {
		if (xPos == 10000.0) xPos = lastXPos;
		if (yPos == 10000.0) {
			yPos = lastYPos - [font pointSize];
			justify = lastJustify;
		}
        bounds.origin.x = xPos * 3.0;
        bounds.origin.y = yPos * 3.0;
        bounds.size.width = TEXT_DEF_WIDTH;
        bounds.size.height = [font pointSize];
		uString = [self removeHTMLJunk:uString];
		[self adjustBoundsWith:uString :font :justify :&bounds];		
		if (pageNum < [[score pageViewList] count]) {
			pageView = [[score pageViewList] objectAtIndex:pageNum];
			page = [[score pageList] objectAtIndex:pageNum];
			theImage = [[NWText alloc] initTextFrame:bounds inView:pageView];
			[theImage setRoutineCode:TEXT];
			[theImage setImageID:[score nextID]];
			[theImage setPointSize:[score currentImageSize]];
			[theImage setNAScore:score];
			[[(NWText *)theImage text] setString:uString];
			[theImage setAlignment:(NSTextAlignment)justify];
			[theImage setFont:font];
			[theImage setPageNum:pageNum];
			[theImage setPageView:pageView];			
			[pageTextList addObject:theImage];
		}
	}
}
/**************************************/
- (void)pastePageText
{
	NWText *pImage;
	NSEnumerator *enum1 = [pageTextList objectEnumerator];
	NSRect bounds;
	float beatPos;
	UInt16 pageNum, mNum, vNum;
	PageView *pageView;
	Page *page;
	ScoreView *score = SCORE;
	while ((pImage = [enum1 nextObject])) {
		bounds = [pImage bounds];
		pageNum = [pImage onPage];
		if (pageNum < [[score pageViewList] count]) {
			pageView = [[score pageViewList] objectAtIndex:pageNum];
			page = [[score pageList] objectAtIndex:pageNum];
			mNum = [score findMeasureFromCoords:bounds.origin.x :bounds.origin.y onPage:page];
			[pImage setCoords];
			[pImage setStaffAssoc:[score closestStaffOnAnyPage:mNum :NSMidY(bounds)]];
			[pImage countSteps];
			vNum = [[pImage staffAssoc] gStaffNum] * [score voicesPerStaff];
			beatPos = [score getBeatPosFromX:bounds.origin.x inMeasure:mNum onPage:page];
			[pImage setMeasureNum:mNum];
			[pImage setVoiceNum:vNum];
			[pImage setSaveStaffNum:vNum / [score voicesPerStaff]];
			[pImage setNAScore:score];
			[[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum] addImage:pImage :beatPos];
			if ([pImage routineCode] == TEXT) [score addTitleText:pImage];
			else [score addText:pImage];	// add the image
		}
	}
}
/**************************************/

// YES -- WE SHOULD KEEP ALL THE PAGE TEXT UNTIL THE FORMATTING HAS BEEN DONE THEN ADD IT AT THE END -- KAH...

/****************************************/
- (NSMutableString *)removeHTMLJunk:(NSMutableString *)inString
{
	[inString replaceOccurrencesOfString:@"&amp;" withString:@"&" options:NSLiteralSearch range:NSMakeRange(0, [inString length])];
	[inString replaceOccurrencesOfString:@"amp;" withString:@"&" options:NSLiteralSearch range:NSMakeRange(0, [inString length])];
	[inString replaceOccurrencesOfString:@"&quot;" withString:@"\"" options:NSLiteralSearch range:NSMakeRange(0, [inString length])];
	[inString replaceOccurrencesOfString:@"quot;" withString:@"\"" options:NSLiteralSearch range:NSMakeRange(0, [inString length])];
	[inString replaceOccurrencesOfString:@"&lt;" withString:@"<" options:NSLiteralSearch range:NSMakeRange(0, [inString length])];
	[inString replaceOccurrencesOfString:@"lt;" withString:@"<" options:NSLiteralSearch range:NSMakeRange(0, [inString length])];
	[inString replaceOccurrencesOfString:@"&gt;" withString:@">" options:NSLiteralSearch range:NSMakeRange(0, [inString length])];
	[inString replaceOccurrencesOfString:@"gt;" withString:@">" options:NSLiteralSearch range:NSMakeRange(0, [inString length])];
	return inString;
}
/****************************************/
- (void)parseTempo:(char *)str :(char *)mStr :(char *)nStr
{
	BOOL toMusic = YES;
	int mCounter = 0;
	int nCounter = 0;
	nStr[nCounter++] = ' ';
	while (*str) {
		if (*str == '=') toMusic = NO;
		if (toMusic) {
			if (*str != ' ') mStr[mCounter++] = *str;
		}
		else {
			 nStr[nCounter++] = *str;
		}
		str++;
	}
	mStr[mCounter] = 0;
	nStr[nCounter] = 0;
	if (!strcmp(mStr, "1/4")) strcpy(mStr, "q ");
	else if (!strcmp(mStr, "1/4.")) strcpy(mStr, "q . ");
	else if (!strcmp(mStr, "3/8")) strcpy(mStr, "q . ");
	else if (!strcmp(mStr, "1/2")) strcpy(mStr , "h ");
	else if (!strcmp(mStr, "1/2.")) strcpy(mStr , "h . ");
	else if (!strcmp(mStr, "3/4")) strcpy(mStr , "h . ");
	else if (!strcmp(mStr, "1/1")) strcpy(mStr, "w ");
	else if (!strcmp(mStr, "1/1.")) strcpy(mStr, "w . ");
	else if (!strcmp(mStr, "3/2")) strcpy(mStr, "w . ");
	else if (!strcmp(mStr, "1/8")) strcpy(mStr , "e ");
	else if (!strcmp(mStr, "1/8.")) strcpy(mStr , "e. ");
	else if (!strcmp(mStr, "3/16")) strcpy(mStr , "e. ");
	else if (!strcmp(mStr, "1/16")) strcpy(mStr , "s ");
	else if (!strcmp(mStr, "1/16.")) strcpy(mStr , "s . ");
	else if (!strcmp(mStr, "3/32")) strcpy(mStr , "s . ");
	else if (!strcmp(mStr, "h")) strcpy(mStr , "h ");
	else if (!strcmp(mStr, "q")) strcpy(mStr , "q ");
	else if (!strcmp(mStr, "q.")) strcpy(mStr , "q . ");
	else if (!strcmp(mStr, "e")) strcpy(mStr , "e ");
	else if (!strcmp(mStr, "e.")) strcpy(mStr , "e . ");
	else if (!strcmp(mStr, "s")) strcpy(mStr , "s ");
	else if (!strcmp(mStr, "s.")) strcpy(mStr , "s . ");
	else if (!strcmp(mStr, "[1/4]")) strcpy(mStr, "q ");
	else if (!strcmp(mStr, "[1/4.]")) strcpy(mStr, "q . ");
	else if (!strcmp(mStr, "[3/8]")) strcpy(mStr, "q . ");
	else if (!strcmp(mStr, "[1/2]")) strcpy(mStr , "h ");
	else if (!strcmp(mStr, "[1/2.]")) strcpy(mStr , "h . ");
	else if (!strcmp(mStr, "[3/4]")) strcpy(mStr , "h . ");
	else if (!strcmp(mStr, "[1/1]")) strcpy(mStr, "w ");
	else if (!strcmp(mStr, "[1/1.]")) strcpy(mStr, "w . ");
	else if (!strcmp(mStr, "[3/2]")) strcpy(mStr, "w . ");
	else if (!strcmp(mStr, "[1/8]")) strcpy(mStr , "e ");
	else if (!strcmp(mStr, "[1/8.]")) strcpy(mStr , "e . ");
	else if (!strcmp(mStr, "[3/16]")) strcpy(mStr , "e . ");
	else if (!strcmp(mStr, "[1/16]")) strcpy(mStr , "s ");
	else if (!strcmp(mStr, "[1/16.]")) strcpy(mStr , "s . ");
	else if (!strcmp(mStr, "[3/32]")) strcpy(mStr , "s . ");
}
/****************************************/
#define TEMPO_STRING_SIZE 64
#define TEMPO_TEXT_SIZE 18.0
#define MAX_TEXT_BOUNDS 10000.0
/****************************************/
- (void)addTempoUsing:(GuidoTag *)tag
{
    id theImage;
    NSColor *color;
    NSRect bounds;
    float xPos = MAX_TEXT_BOUNDS;
    float yPos = MAX_TEXT_BOUNDS;
    char *string = [tag getStringAt:0];
	char musicString[TEMPO_STRING_SIZE];
	char numString[TEMPO_STRING_SIZE];
	char tString[TEMPO_STRING_SIZE];
	int length = 0;
	musicString[0] = 0;
	numString[0] = 0;
	tString[0] = 0;
	NSString *uString;
	if (voiceNum == 0 && guidoPass == 3) {
		if (strlen(string)) {
			bounds.origin.y = xPos;
			bounds.origin.x = yPos;
			bounds.size.width = TEXT_DEF_WIDTH;
			bounds.size.height = [[controller textFont] pointSize];
			theImage = [[NWDimText alloc] initTextFrame:bounds inView:[SCORE pageView]];
			[theImage setRoutineCode:DIMTEXT];
			[theImage setImageID:[SCORE nextID]];
			[theImage setPointSize:[SCORE currentImageSize]];
			uString = [NSString stringWithCString:(const char *)string encoding:NSUTF8StringEncoding];
			length = [self parseTempoInText:uString :[tag durPos]];
			[self parseTempo:string :(char *)musicString :(char *)numString];
			[theImage setFont:[NSFont fontWithName:@"Helvetica" size:TEMPO_TEXT_SIZE]];
			strcat((char *)musicString, (char *)numString);
			[[(NWText *)theImage text] setString:[NSString stringWithCString:musicString encoding:NSUTF8StringEncoding]];
			if (length) [theImage changeFont:[NSFont fontWithName:@"Scriabin" size:TEMPO_TEXT_SIZE] onRange:NSMakeRange(0, length)];
			[theImage resetCoords];
			[theImage setStaffAssoc:nil];
			color = [controller getTextColor];
			[theImage setTextFillColor:color];
			[theImage setSteps:TEMPO_DEFAULT_STEPS];
			[theImage setPasteOffset:[tag durPos] + masterBeatAdjuster];
			[theImage setMeasureNum:0];
			[theImage setVoiceNum:0];
			[theImage setSaveStaffNum:0];
			[theImage setNAScore:SCORE];
			[theImage setPageNum:[SCORE cPage]];
			[theImage setPageView:[SCORE pageView]];
			[SCORE addText:theImage];	// add the image
			[guidoList addObject:theImage];
		}

	}
}
/****************************************/
- (void)getWidth:(GuidoTag *)tag :(int *)width
{
	int i;
	char c;
	int numArgs = [tag numArgs];
	for (i = 0; i < numArgs; i++) {
		c = [tag getArgTypeAt:i];
		if (!strcmp([tag getTagNameAt:i], "width")) {
			if (c == 's') *width = atoi([tag getStringAt:i]);
			else if (c == 'f') *width = (int)[tag getFloatAt:i];
			else if (c == 'i') *width = [tag getIntAt:i];
		}
	}
}
/****************************************/
- (void)getHeight:(GuidoTag *)tag :(int *)height
{
	int i;
	char c;
	int numArgs = [tag numArgs];
	for (i = 0; i < numArgs; i++) {
		c = [tag getArgTypeAt:i];
		if (!strcmp([tag getTagNameAt:i], "height")) {
			if (c == 's') *height = atoi([tag getStringAt:i]);
			else if (c == 'f') *height = (int)[tag getFloatAt:i];
			else if (c == 'i') *height = [tag getIntAt:i];
		}
	}
}
/****************************************/
- (void)getOffsets:(GuidoTag *)tag :(int *)dx :(int *)dy
{
	int i;
	char c;
	int numArgs = [tag numArgs];
	for (i = 0; i < numArgs; i++) {
		c = [tag getArgTypeAt:i];
		if (!strcmp([tag getTagNameAt:i], "dx")) {
			if (c == 's') *dx = atoi([tag getStringAt:i]);
			else if (c == 'f') *dx = (int)[tag getFloatAt:i];
			else if (c == 'i') *dx = [tag getIntAt:i];
		}
		else if (!strcmp([tag getTagNameAt:i], "dy")) {
			if (c == 's') *dy = atoi([tag getStringAt:i]);
			else if (c == 'f') *dy = (int)[tag getFloatAt:i];
			else if (c == 'i') *dy = [tag getIntAt:i];
		}
	}
}
/****************************************/
- (float)getBeatOffset:(GuidoTag *)tag
{
	int i;
	char c;
	int numArgs = [tag numArgs];
	float bOff = 0.0;
	for (i = 0; i < numArgs; i++) {
		c = [tag getArgTypeAt:i];
		if (!strcmp([tag getTagNameAt:i], "beatOffset")) {  // this is used for the offset values in xml....
			if (c == 's') bOff = atof([tag getStringAt:i]);
			else if (c == 'f') bOff = [tag getFloatAt:i];
			else if (c == 'i') bOff = (float)[tag getIntAt:i];
		}
	}
	return bOff;
}
/****************************************/
- (BOOL)mergeDynamic:(id)lastDyn :(int)rCode
{
	int prevRCode = [lastDyn routineCode];
	switch (prevRCode) {
		case FORTE:
			if (rCode == PIANO) {
				[lastDyn setRoutineCode:FP]; 
				return YES;
	 		}
			else if (rCode == PP) {
				[lastDyn setRoutineCode:FPP]; 
				return YES;
	 		}
			else if (rCode == PPP) {
				[lastDyn setRoutineCode:FPPP]; 
				return YES;
	 		}
			break;
		case FF:
			if (rCode == PIANO) {
				[lastDyn setRoutineCode:FFP]; 
				return YES;
	 		}
			else if (rCode == PP) {
				[lastDyn setRoutineCode:FFPP]; 
				return YES;
	 		}
			else if (rCode == PPP) {
				[lastDyn setRoutineCode:FFPPP]; 
				return YES;
	 		}
			break;
		case FFF:
			if (rCode == PIANO) {
				[lastDyn setRoutineCode:FFFP]; 
				return YES;
	 		}
			else if (rCode == PP) {
				[lastDyn setRoutineCode:FFFPP]; 
				return YES;
	 		}
			else if (rCode == PPP) {
				[lastDyn setRoutineCode:FFFPPP]; 
				return YES;
	 		}
			break;			
	}
	return NO;
}
/****************************************/

- (void)addDynamicUsing:(GuidoTag *)tag
{
	int dy = DYNAMIC_MIN;
	int dx = 0;
	id lastDyn;
	float bOff = 0.0;
	BOOL canMerge = NO;
    id theImage = [[NWDynamics alloc] init];
    int rCode = [tag getDynamicType];
	[self getOffsets:tag :&dx :&dy];
	bOff = [self getBeatOffset:tag];
	if ([guidoList count] && [[guidoList lastObject] routineCode] >= SFFP && [[guidoList lastObject] routineCode] <= FFFPPP) {
		lastDyn = [guidoList lastObject];
		if ([lastDyn pasteOffset] == [tag durPos] + bOff + masterBeatAdjuster) {
			canMerge = [self mergeDynamic:lastDyn :rCode];
		}
	}
    if (rCode && !canMerge) {
        [theImage setRoutineCode:rCode];
//		if (dy <= 2 && dy >= -6) dy = DYNAMIC_MIN;
        [theImage setSteps:dy];
		[theImage setXOffset:dx * ([SCORE currentImageSize] / 8.0)];
        [theImage setPasteOffset:[tag durPos] + bOff + masterBeatAdjuster];
        [theImage setPointSize:[SCORE currentImageSize]];
        [theImage setStaffAssoc:nil];
        [theImage setImageID:[SCORE nextID]];
        [theImage setNAScore:SCORE];
        [theImage setMeasureNum:0];
        [theImage setVoiceNum:(voiceNum < 0 ? 0 : voiceNum)];
        [theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
        [guidoList addObject:theImage];
    }
}
/****************************************/
- (void)addRestPosUsing:(GuidoTag *)tag
{
	int numArgs = [tag numArgs];
	char c;
	currentRestPosition = 0;
	if (numArgs) {
		c = [tag getArgTypeAt:0];
		if (c == 'i') currentRestPosition = [tag getIntAt:0];
		else if (c == 'f') currentRestPosition = int([tag getFloatAt:0]);
		else if (c == 's') currentRestPosition = atoi([tag getStringAt:0]);
	}
}
/****************************************/
- (void)addArpeggioUsing:(GuidoTag *)tag
{
	hasArpeggio = YES;
}
/****************************************/
/****************************************/
/****************************************/
/****************************************/
//KAH -- there needs to be more info in the cresc -- xoffset is needed but we need to know where they are connected....
/****************************************/
/****************************************/
/****************************************/
- (void)addCrescUsing:(GuidoTag *)tag
{
	int dy = DYNAMIC_DEFAULT_STEPS;
	int dx = 0;
	int width = DOUBLE_CRESC_DEFAULT_WIDTH;
    id theImage = [[NWGraphics alloc] init];
	[self getOffsets:tag :&dx :&dy];
	[self getHeight:tag :&width];
	width = (int)(round((float)width / 2.0));
    [theImage setRoutineCode:CRESC];
    [theImage setSteps:dy];
    [theImage setCrescMidY:dy];
    [theImage setSteps2:dy + width];
    [theImage setPasteOffset:[tag durPos] + masterBeatAdjuster];
    [theImage setDeltaBeat2:[tag durPos2] - [tag durPos]];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setStaffAssoc:nil];
    [theImage setImageID:[SCORE nextID]];
    [theImage setNAScore:SCORE];
    [theImage setMeasureNum:0];
    [theImage setVoiceNum:voiceNum];
    [theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
    [guidoList addObject:theImage];
}
/****************************************/
- (id)buildNote:(noteData *)theData :(int)pc :(int)oct :(int)acc :(int)dots :(float)bPos
{
	NWFermata *fImage = nil;
	NWFermata *bImage = nil;
	NWFermata *hImage = nil;
	NWFermata *sImage = nil;
	NWArticulation *aImage = nil;
    int basePitch = ((oct + GUIDO_OCT_OFFSET) * SEMITONES_PER_OCTAVE) + pc;
    int clef = [SCORE getClefForVoice:voiceNum]; /// GET THE CLEF FROM THE SB....????  CHECK THIS
    int steps = stepsFromBase(basePitch, clef);
    id theImage = [[NWNote alloc] init];
    int nType = [CHOOSER calcNoteTypeFromData:theData];
	int vNum = voiceNum - (voiceNum % [SCORE voicesPerStaff]);
	if (vNum < 0 ) vNum = 0;
    [theImage setRoutineCode:nType];
    [theImage setNADuration:theData->duration];
    [theImage setTupletValue:theData->tuplet];
    [theImage setInTimeOf:theData->inTimeOf];
    [theImage setDotted:dots];	
    if (dots) {
		[theImage recalcDuration];
	}
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setStaffAssoc:nil];
    [theImage setImageID:[SCORE nextID]];
    [theImage setNAScore:SCORE];
    [theImage setAccidental:acc];
	if (currentNoteFormat.noteHead != NORMAL_HEAD) {
		[theImage setHeadType:currentNoteFormat.noteHead];
	}
	if (currentNoteFormat.size != 1.0) {
		[theImage setPointSize:[SCORE currentImageSize] * currentNoteFormat.size];
	}
	if (currentNoteFormat.hasParenthesis == YES) {
		[theImage toggleNoteBracket];
	}
	if (isCueNote) [theImage setPointSize:[SCORE currentImageSize] * .67];
	if (alterInterval != 0.0) {
		[theImage adjustEightTone:alterInterval];
	}
    [theImage setPasteOffset:bPos + masterBeatAdjuster];
	if (octaveShift) {
		[theImage setKeyNote:basePitch+acc - octaveShift];
		[theImage addTransInterval:octaveShift];
		if (octaveShift == 12) [theImage setSteps:steps - 7];
		else if (octaveShift == -12) [theImage setSteps:steps + 7];
		if (octaveShift == 24) [theImage setSteps:steps - 14];
		else if (octaveShift == -24) [theImage setSteps:steps + 14];
	}
	else {
    	[theImage setKeyNote:basePitch+acc];
		[theImage setSteps:steps];
	}
    [theImage setClef:clef];
    [theImage setMeasureNum:0];
	if (voiceOnStaff == 0) {
		[theImage setVoiceNum:vNum];
		if (guidoStemDirection == BOTH)	{
			[theImage setForceDirection:BOTH];
			[theImage chooseStemDirection];
		}
		else if (guidoStemDirection == UP)	{
			[theImage setForceDirection:UP];
			[theImage chooseStemDirection];
		}
		else if (guidoStemDirection == DOWN) {
			[theImage setForceDirection:DOWN];
			[theImage chooseStemDirection];
		}
	}
	else {
		if (guidoStemDirection == BOTH || guidoStemDirection == UP)	{
			[theImage setVoiceNum:vNum+1];
			[theImage setForceDirection:UP];
			[theImage chooseStemDirection];
		}
		else if (guidoStemDirection == DOWN) {
			[theImage setVoiceNum:vNum+2];
			[theImage setForceDirection:DOWN];
			[theImage chooseStemDirection];
		}
	}
//	if (guidoTremoloValue) [theImage calcTremoloFrom:guidoTremoloValue];
	
	
	[theImage setLastSteps:stemPos];  // we are just using this as a placeholder....

	if (guidoTremoloValue) [theImage setTremolo:guidoTremoloValue];
	
    [theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
    if (gatherNotesForSlur) {
		if ([[slurList lastObject] count] < MAX_SLUR_ELEMENTS) [[slurList lastObject] addObject:theImage];
		else gatherNotesForSlur = NO;
	}
	if (!isGraceNote) {
		if (gatherNotesForBeam > 0) [[beamList lastObject] addObject:theImage];
		
		if (gatherNotesForTie > 0) [[[masterTieList lastObject] lastObject] addObject:theImage]; 
		if (lastTieInstance) {
			[self addToTie:theImage :lastTieInstance];
			lastTieInstance = 0;
		}
		if (firstTieInstance) {
			[self addToNewTie:theImage :firstTieInstance];
			firstTieInstance = 0;
		}		
		if (gatherNotesForTuplet > 0) [[tupletList lastObject] addObject:theImage];
		if (gatherNotesForTrem > 0) [[tremoloList lastObject] addObject:theImage];
		if (gatherNotesForNestedTuplet > 0) [[nestedTupletList lastObject] addObject:theImage];
		
		
		if (glissStatus[0] == GLISS_SHOULD_START) {
			[[gliss1List lastObject] addObject:theImage];
			glissStatus[0] = GLISS_MID;
		}
		else if (glissStatus[0] == GLISS_STARTOVERLAP) {
			[[gliss1List lastObject] addObject:theImage];
			glissStatus[0] = GLISS_ENDOVERLAP;
		}
		if (glissStatus[1] == GLISS_SHOULD_START) {
			[[gliss2List lastObject] addObject:theImage];
			glissStatus[1] = GLISS_MID;
		}
		else if (glissStatus[1] == GLISS_STARTOVERLAP) {
			[[gliss2List lastObject] addObject:theImage];
			glissStatus[1] = GLISS_ENDOVERLAP;
		}
	}

	if (articType != NO_ARTIC) {
		aImage = [[NWArticulation alloc] init];
		[aImage setRoutineCode:articType];
		[aImage setNoteAssoc:theImage];
		[aImage setNAScore:[theImage score]];
		[aImage setImageID:[[theImage score] nextID]];
		[aImage setPointSize:[(NWNote *)theImage pointSize]];
		[aImage setBeatPos:[theImage beatPos]];
		[aImage setMeasureNum:[theImage measureNum]];
		[aImage setVoiceNum:[theImage voiceNum]];
		[aImage setXOffset:0.0];
		[aImage setRelativePos:articDirection];
		[aImage setStepsFrom:DEF_ARTIC_DIST];
		[theImage addArticulationImage:aImage];
	}
	if (harmonicsTag) {
		hImage = [[NWFermata alloc] init];
		[hImage setRoutineCode:FERMHARM];
		[hImage setPointSize:[(NWNote *)theImage pointSize]];
		[hImage setNAScore:SCORE];
		[hImage setImageID:[SCORE nextID]];
		[hImage setStaffAssoc:nil];
		[hImage setMeasureNum:[theImage measureNum]];
		[hImage setVoiceNum:[theImage voiceNum]];
		[hImage setBeatPos:[theImage beatPos]];
		[self getFermataPos:harmonicsTag];
		[hImage setRelativePos:fermDirection];
		[hImage setHorOffset: 0];
		if (articType != NO_ARTIC) [hImage setStepsFrom:DEF_DUAL_DIST];
		else [hImage setStepsFrom:DEF_HARM_DIST];
		[hImage setNoteAssoc:theImage];
		[theImage addFermata:hImage];
		harmonicsTag = nil;	
	}
	if (breathMarkTag) {
		bImage = [[NWFermata alloc] init];
		[bImage setRoutineCode:SYMBOLCOMMA];
		[bImage setPointSize:[(NWNote *)theImage pointSize]];
		[bImage setNAScore:SCORE];
		[bImage setImageID:[SCORE nextID]];
		[bImage setStaffAssoc:nil];
		[bImage setMeasureNum:[theImage measureNum]];
		[bImage setVoiceNum:[theImage voiceNum]];
		[bImage setBeatPos:[theImage beatPos]];
		[self getFermataPos:breathMarkTag];
		[bImage setRelativePos:fermDirection];
		[bImage setHorOffset:BREATH_OFFSET];
		if (articType != NO_ARTIC || harmonicsTag || fermataTag) [bImage setStepsFrom:DEF_DUAL_DIST];
		else [bImage setStepsFrom:DEF_HARM_DIST];
		[bImage setNoteAssoc:theImage];
		[theImage addFermata:bImage];
		breathMarkTag = nil;
	}

	if (fermataTag) {
		fImage = [[NWFermata alloc] init];
		if (fermType == 1) [fImage setRoutineCode:FERMLARGE];
		else if (fermType == 2) [fImage setRoutineCode:FERMSLASH];
		else if (fermType == 3) [fImage setRoutineCode:FERMANGLED];
		else [fImage setRoutineCode:FERMNORM];
		[fImage setPointSize:[(NWNote *)theImage pointSize]];
		[fImage setNAScore:SCORE];
		[fImage setImageID:[SCORE nextID]];
		[fImage setStaffAssoc:nil];
		[fImage setMeasureNum:[theImage measureNum]];
		[fImage setVoiceNum:[theImage voiceNum]];
		[fImage setBeatPos:[theImage beatPos]];
		[self getFermataPos:fermataTag];
		[fImage setRelativePos:fermDirection];

		[fImage setHorOffset: 0];
		if (articType != NO_ARTIC || harmonicsTag) [fImage setStepsFrom:DEF_DUAL_DIST];
		else [fImage setStepsFrom:DEF_HARM_DIST];
		[fImage setNoteAssoc:theImage];
		[theImage addFermata:fImage];
	}
	if (symbolType != NO_SYMBOL) {
		sImage = [[NWFermata alloc] init];
		[sImage setRoutineCode:symbolType];
		[sImage setPointSize:[(NWNote *)theImage pointSize]];
		[sImage setNAScore:SCORE];
		[sImage setImageID:[SCORE nextID]];
		[sImage setStaffAssoc:nil];
		[sImage setMeasureNum:[theImage measureNum]];
		[sImage setVoiceNum:[theImage voiceNum]];
		[sImage setBeatPos:[theImage beatPos]];
		[sImage setRelativePos:fermDirection];
		if (symbolAcc) [sImage setAccidental:symbolAcc];
		[sImage setHorOffset:0];
		if (articType != NO_ARTIC || harmonicsTag || fermataTag) [sImage setStepsFrom:DEF_DUAL_DIST];
		else [sImage setStepsFrom:DEF_HARM_DIST];
		[sImage setNoteAssoc:theImage];
		[theImage addFermata:sImage];
	}	
    return theImage;
}
/****************************************/
- (void)getFermataPos:(GuidoTag*)tag
{
	fermDirection = FERMATA_ABOVE;
	int i;
	char c;
	int numArgs;
	if ([tag isKindOfClass:[GuidoTag class]]) {
		numArgs = [tag numArgs];	
		for (i = 0; i < numArgs; i++) {
			c = [tag getArgTypeAt:i];
			if (!strcmp([tag getTagNameAt:i], "position")) {
				if (c == 's') {
					if (!strcmp("below", [tag getStringAt:i])) fermDirection = FERMATA_BELOW;
				}
			}
		}
	}
}
/****************************************/
- (void)getArticulationPos:(GuidoTag*)tag
{
	articDirection = ABOVE_OR_BELOW;
	int i;
	char c;
	int numArgs;
	if ([tag isKindOfClass:[GuidoTag class]]) {
		numArgs = [tag numArgs];	
		for (i = 0; i < numArgs; i++) {
			c = [tag getArgTypeAt:i];
			if (!strcmp([tag getTagNameAt:i], "position")) {
				if (c == 's') {
					if (!strcmp("below", [tag getStringAt:i])) fermDirection = ALWAYS_BELOW;
					if (!strcmp("above", [tag getStringAt:i])) fermDirection = ALWAYS_ABOVE;
				}
			}
		}
	}
}

/****************************************/
- (id)buildRest:(noteData *)theData :(int)dots :(float)bPos
{
	NWFermata *fImage;
    id theImage = [[NWRest alloc] init];
    int rType;
	int vNum = voiceNum - (voiceNum % [SCORE voicesPerStaff]);
	if (vNum < 0) vNum = 0;
    theData->measure = 0;
    rType = [CHOOSER calcRestTypeFromData:theData];
    [theImage setRoutineCode:rType];
    [theImage setNADuration:theData->duration];
    [theImage setTupletValue:theData->tuplet];
    [theImage setInTimeOf:theData->inTimeOf];
    [theImage setDotted:dots];
//    if (dots) [theImage recalcDuration];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setStaffAssoc:nil];
    [theImage setImageID:[SCORE nextID]];
    [theImage setNAScore:SCORE];
    [theImage setPasteOffset:bPos + masterBeatAdjuster];
    [theImage setMeasureNum:0];
	if (gatherNotesForBeam > 0 && rType > EIGHTHREST && rType < FOURBEATREST) {
		[[beamList lastObject] addObject:theImage];
		[theImage toggleStems];
	}
	if (voiceOnStaff == 0) {
		[theImage setVoiceNum:vNum];
	} 
	else {
		if (guidoStemDirection == BOTH)	[theImage setVoiceNum:vNum+1];
		else if (guidoStemDirection == UP)	[theImage setVoiceNum:vNum+1];
		else if (guidoStemDirection == DOWN)	[theImage setVoiceNum:vNum+2];		
	}
    [theImage setSteps:REST_DEFAULT_STEPS + currentRestPosition];
    [theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
	if (gatherNotesForTuplet > 0) [[tupletList lastObject] addObject:theImage];
	if (gatherNotesForNestedTuplet > 0) [[nestedTupletList lastObject] addObject:theImage];
	if (fermataTag) {
		fImage = [[NWFermata alloc] init];
		if (fermType == 1 ) [fImage setRoutineCode:FERMLARGE];
		else if (fermType == 2) [fImage setRoutineCode:FERMSLASH];
		else if (fermType == 3) [fImage setRoutineCode:FERMANGLED];
		else [fImage setRoutineCode:FERMNORM];
        [fImage setPointSize:[(NWNote *)theImage pointSize]];
        [fImage setNAScore:SCORE];
        [fImage setImageID:[SCORE nextID]];
		[fImage setStaffAssoc:nil];
		[fImage setMeasureNum:[theImage measureNum]];
		[fImage setVoiceNum:[theImage voiceNum]];
		[fImage setBeatPos:[theImage beatPos]];
		[fImage setRelativePos:fermDirection];
		[fImage setHorOffset: 0];
		[fImage setStepsFrom:DEF_FERM_DIST];
		[fImage setNoteAssoc:theImage];
		[theImage addFermata:fImage];
	}
	currentRestPosition = 0;
    return theImage;
}
/****************************************/
- (NSMutableArray *)guidoList
{
    return guidoList;
}
/****************************************/
- (NSMutableArray *)tagList
{
    return tagList;
}
/****************************************/
- (NSMutableArray *)graceList
{
    return graceList;
}
/****************************************/
/****************************************/
/************* NOV 1 / 00 ***************/
/****************************************/
/****************************************/
void na_tagAdd(long int tagno, int nargs)
{	
    char n;
    char *arg;
    char *unit;
    GuidoTag *tag = [[SELF tagList] lastObject];
    int i = 1;
    while (i <= nargs) {
        n = gd_getTagArgType(i);
        arg = gd_getTagArgName(i);
        unit = gd_getTagArgUnit(i);
        [tag setUnitType:unit];
        if (arg[0]) {
            [tag setTagName:arg];
        }
        else {
        }
        switch (n) {
            case 's': [tag setStringArg:gd_getTagArgStr(i)]; break;
            case 'i': [tag setIntArg:(int)gd_getTagArgInt(i)]; break;
            case 'f': [tag setFloatArg:gd_getTagArgFloat(i)]; break;
        }
        i++;
    }
	if ([tag tagType] == GD_TREMOLO) [SELF calcTremolo:tag];
	if ([tag tagType] == GD_TREMOLOBEGIN) [SELF calcTremolo:tag];
	else if ([tag tagType] == GD_ALTER || [tag tagType] == GD_ALTERBEGIN) [SELF setAlterInterval:tag];
	
}
/****************************************/
- (void)endTag:(int)tagID :(int)durPosN :(int)durPosD
{
    GuidoTag *tag = nil;
    float durPos = (float)durPosN / durPosD * GUIDO_MULT;
	if (durPos > guidoMaxDur) guidoMaxDur = durPos;
    NSInteger index = [tagList count];
    if ([tagList count]) {
        while (index--) {
            if ([[tagList objectAtIndex:index] tagID] == tagID) {
				tag = [tagList objectAtIndex:index];
				[tagList removeObject:tag];
				[tag setDurPos2:durPos];
				if ([tag tagType] == GD_INTENS) [self addDynamicUsing:tag];
				else if ([tag tagType] == GD_RESTPOS) [self addRestPosUsing:tag];
				else if ([tag tagType] == GD_ARPEGGIO) [self addArpeggioUsing:tag];
				else if ([tag tagType] == GD_CRESC) [self addCrescUsing:tag];
				else if ([tag tagType] == GD_CRESCBEGIN) [self startCresc:tag];
				else if ([tag tagType] == GD_CRESCEND) [self endCresc:tag];
				else if ([tag tagType] == GD_DIMBEGIN) [self startDim:tag];
				else if ([tag tagType] == GD_DIMEND) [self endDim:tag];
				else if ([tag tagType] == GD_BEAM) [self addBeamUsing:tag];
				else if ([tag tagType] == GD_TEMPO) [self addTempoUsing:tag];
				else if ([tag tagType] == GD_TITLE) [self addTitleUsing:tag];
				else if ([tag tagType] == GD_COMPOSER) [self addComposerUsing:tag];
				else if ([tag tagType] == GD_TEXT) [self addTextUsing:tag];
				else if ([tag tagType] == GD_MARK) [self addTextUsing:tag];
				else if ([tag tagType] == GD_REHEARSAL) [self addRehearsalUsing:tag];
				else if ([tag tagType] == GD_TRILLBEGIN) [self startTrill:tag];
				else if ([tag tagType] == GD_TRILLEND) [self endTrill:tag];
				else if ([tag tagType] == GD_TRILL) [self addTrillUsing:tag];
				
				else if ([tag tagType] == GD_STAFF) [self addStaffUsing:tag];
				else if ([tag tagType] == GD_TIE) [self addTieUsing:tag];
				
				else if ([tag tagType] == GD_SLUR) {
					[self addSlurUsing:tag];
					gatherNotesForSlur = NO;
				}
				else if ([tag tagType] == GD_SLURBEGIN) [self addSlurUsing:tag];
				else if ([tag tagType] == GD_SLUREND) gatherNotesForSlur = NO;
				
				else if ([tag tagType] == GD_TUPLET) { 
					[self addTupletUsing:tag];
					[self tupletEnd:tag];
				}
				else if ([tag tagType] == GD_TUPLETBEGIN) [self addTupletUsing:tag];
				else if ([tag tagType] == GD_TUPLETEND) [self tupletEnd:tag];				
				else if ([tag tagType] == GD_LYRIC) [self addLyricUsing:tag];
				else if ([tag tagType] == GD_FIGUREDBASS) [self addFigureBassUsing:tag];
				else if ([tag tagType] == GD_PAGETEXT) [self addPageTextUsing:tag];

				else if ([tag tagType] == GD_METER) [self loadMeter:tag];
				else if ([tag tagType] == GD_CLEF) [self loadClef:tag];				
				else if ([tag tagType] == GD_KEYSIG) [self loadKeySig:tag];
				else if ([tag tagType] == GD_BARLINE) [self loadBarline:tag];
				else if ([tag tagType] == GD_DOUBLEBARLINE) [self loadDBarline:tag];
				else if ([tag tagType] == GD_REPEATBEGIN) [self loadRBBarline:tag];
				else if ([tag tagType] == GD_REPEATEND) [self loadREBarline:tag];				
				else if ([tag tagType] == GD_REPEATBOTH) [self loadRBothBarline:tag];	
				else if ([tag tagType] == GD_THINDOUBLEBAR)  [self loadThinDoubleBarline:tag];
				else if ([tag tagType] == GD_DOTTEDBAR)  [self loadDottedBarline:tag];
				else if ([tag tagType] == GD_TICKBAR)  [self loadTickBarline:tag];
				else if ([tag tagType] == GD_SHORTBAR)  [self loadShortBarline:tag];
				else if ([tag tagType] == GD_NOBAR)  [self loadNoBarline:tag];
				else if ([tag tagType] == GD_STEMSUP) {} //guidoStemDirection = BOTH; 
				else if ([tag tagType] == GD_STEMSDOWN) {} //guidoStemDirection = BOTH;
				else if ([tag tagType] == GD_STEMSAUTO) {} //guidoStemDirection = BOTH;
				else if ([tag tagType] == GD_ACCENT) articType = NO_ARTIC; 
				else if ([tag tagType] == GD_STACC) articType = NO_ARTIC; 
				else if ([tag tagType] == GD_MARCATO) articType = NO_ARTIC; 
				else if ([tag tagType] == GD_TENUTO)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_STACCMO)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_ACCENTTEN)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_ACCENTSTACC)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_TENSTACC)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_MARCATOSTACC)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_HORNOPEN)  [self endHarmonics:tag];				
				else if ([tag tagType] == GD_HARMONIC)  [self endHarmonics:tag];
				
				else if ([tag tagType] == GD_HORNCLOSED)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_LV)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_ACCENTLV)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_TENUTOLV)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_MARCATOLV)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_FERMATA) [self endFermata:tag];
				else if ([tag tagType] == GD_FERMATALONG) [self endFermata:tag];
				else if ([tag tagType] == GD_FERMATASLASH) [self endFermata:tag];
				else if ([tag tagType] == GD_TREMOLO)  guidoTremoloValue = 0; 				
				else if ([tag tagType] == GD_TREMOLOEND)  guidoTremoloValue = 0; 				
				else if ([tag tagType] == GD_PFORMAT) [self loadPageFormat:tag];
				else if ([tag tagType] == GD_DEFPAGEMARGINS) [self loadPageFormat:tag];
				else if ([tag tagType] == GD_NEWPAGE) [self loadNewPage:tag];
				else if ([tag tagType] == GD_SYSFORMAT) [self loadSysFormat:tag];
				else if ([tag tagType] == GD_NEWSYSTEM) [self loadNewSystem:tag];
				else if ([tag tagType] == GD_STFORMAT) [self loadStaffFormat:tag];
				else if ([tag tagType] == GD_MEASUREFORMAT) [self loadMeasureFormat:tag];
				else if ([tag tagType] == GD_ALTER) alterInterval = 0.0;
				else if ([tag tagType] == GD_ALTEREND) alterInterval = 0.0;
				else if ([tag tagType] == GD_VOLTA) [self loadVolta:tag];
				else if ([tag tagType] == GD_SYSTEMMARGINS) [self loadSystemMargins:tag];
				else if ([tag tagType] == GD_DEFSYSTEMMARGINS) [self loadDefaultSystemMargins:tag];
				else if ([tag tagType] == GD_SYSTEMMARGINS) [self loadSystemMargins:tag];
				else if ([tag tagType] == GD_DEFSTAFFLAYOUT) [self loadDefaultStaffLayout:tag];
				else if ([tag tagType] == GD_BRACEFORMAT) [self loadBraceFormat:tag];
				else if ([tag tagType] == GD_STAFFLAYOUT) [self loadStaffLayout:tag];
				else if ([tag tagType] == GD_NOTEFORMAT) [self loadNoteFormat:tag];
				else if ([tag tagType] == GD_GRACENOTE) {
					[self getGraceDur:tag];
					[self endGrace:tag];
				}
				else if ([tag tagType] == GD_GRACEBEGIN) [self getGraceDur:tag];
				else if ([tag tagType] == GD_GRACEEND) [self endGrace:tag];
				else if ([tag tagType] == GD_CROSSSTAFF) [self loadCrossStaff:tag];
				else if ([tag tagType] == GD_INSTR) [self loadLabel:tag];
				else if ([tag tagType] == GD_ABBREV) [self loadAbbrev:tag];
				else if ([tag tagType] == GD_CUENOTE) isCueNote = YES;	
				else if ([tag tagType] == GD_ARTICULATION) [self loadArticulation:tag];	
				else if ([tag tagType] == GD_STEMPOS)  [self setStemPos:tag];
				else if ([tag tagType] == GD_HLINEBEGIN) [self startHLine:tag];
				else if ([tag tagType] == GD_HLINEEND) [self endHLine:tag];
				else if ([tag tagType] == GD_OCTBEGIN) [self startOctava:tag];
				else if ([tag tagType] == GD_OCTEND) [self endOctava:tag];
				else if ([tag tagType] == GD_SLIDEBEGIN) [self glissBegin:tag];
				else if ([tag tagType] == GD_GLISSBEGIN) [self glissBegin:tag];
				else if ([tag tagType] == GD_GLISSEND) [self glissEnd:tag];
				else if ([tag tagType] == GD_SLIDEEND) [self glissEnd:tag];
				else if ([tag tagType] == GD_GLISS) [self glissEnd:tag];
				else if ([tag tagType] == GD_SLIDE) [self glissEnd:tag];
				else if ([tag tagType] == GD_BREATHMARK) [self addBreathMark:tag];
				else if ([tag tagType] == GD_FINGEREDTREMBEGIN) [self calcFingeredTrem:tag];
				else if ([tag tagType] == GD_FINGEREDTREM) 	gatherNotesForTrem--;
				else if ([tag tagType] == GD_BRACKET) currentNoteFormat.hasParenthesis = NO;
				else if ([tag tagType] == GD_SYMBOL) [self loadSymbol:tag];
				
				else if ([tag tagType] == GD_TURN) symbolType = NO_SYMBOL;
				else if ([tag tagType] == GD_MORDENT) symbolType = NO_SYMBOL;
				else if ([tag tagType] == GD_RMORDENT) symbolType = NO_SYMBOL;
				else if ([tag tagType] == GD_NAIL) symbolType = NO_SYMBOL;
				else if ([tag tagType] == GD_BARTOKPIZZ) symbolType = NO_SYMBOL;
				else if ([tag tagType] == GD_UPBOW) symbolType = NO_SYMBOL;
				else if ([tag tagType] == GD_DOWNBOW) symbolType = NO_SYMBOL;
				else if ([tag tagType] == GD_NOSYMBOL) symbolType = NO_SYMBOL;
				else if ([tag tagType] == GD_DOCSCALE) [self loadDocScale:tag];
				return;
            }
        }
    }
}
/***************************/
- (void)calcFingeredTrem:(GuidoTag *)tag
{
	int numTrem = 0;
	int tValue = 3;
	if ([tag numArgs] > 0) {
		if ([tag getArgTypeAt:0] == 'i') {
			numTrem = [tag getIntAt:0];
		}
		else if ([tag getArgTypeAt:0] == 's') {
			numTrem = atoi([tag getStringAt:0]);
		}
	}
	if (numTrem) {
		switch (numTrem) {
			case 8: tValue = 1; break;
			case 16: tValue = 2; break;
			case 32: tValue = 3; break;
			case 64: tValue = 4; break;
			case 128: tValue = 5; break;
			case 256: tValue = 6; break;
			default: tValue = 3; break;
		}
	}
	[tremoloNumberList addObject:[NSNumber numberWithInt:tValue]];
}
/***************************/
- (void)tupletBegin:(GuidoTag *)tag
{	
//	NSLog(@"tuplet begin is %d", [tag instance]);
	if ([tag instance] < 2) {
		if (gatherNotesForTuplet == 0) [tupletList addObject:[[NSMutableArray alloc] initWithCapacity:NOTE_LIST]];
		gatherNotesForTuplet++;
	}
	else {
		[nestedTupletList addObject:[[NSMutableArray alloc] initWithCapacity:NOTE_LIST]];
		gatherNotesForNestedTuplet++;
	}
}
/****************************************/
- (void)tupletEnd:(GuidoTag *)tag
{
//	NSLog(@"tuplet end is %d", [tag instance]);
	if ([tag instance] < 2) {
		gatherNotesForTuplet--;
		currentTuplet = 1;
		currentInTimeOf = 1;
	}
	else {
		gatherNotesForNestedTuplet--;
		currentNestedTuplet = 1;
		currentNestedInTimeOf = 1; 
	}
}
/****************************************/
- (void)glissBegin:(GuidoTag *)tag
{
	int num = [tag instance] - 1;
	if (num == 0) {
		glissCounters[0]++;
		if (glissCounters[0] == 1) {
			[gliss1List addObject:[[NSMutableArray alloc] initWithCapacity:NOTE_LIST]];
			glissStatus[0] = GLISS_SHOULD_START;
		}
		else if (glissCounters[0] == 2) {
			[gliss1List addObject:[[NSMutableArray alloc] initWithCapacity:NOTE_LIST]];
			glissStatus[0] = GLISS_STARTOVERLAP;			
		}
	}
	else if (num == 1) {
		glissCounters[1]++;
		if (glissCounters[1] == 1) {
			[gliss2List addObject:[[NSMutableArray alloc] initWithCapacity:NOTE_LIST]];
			glissStatus[1] = GLISS_SHOULD_START;
		}
		else if (glissCounters[1] == 2) {
			[gliss2List addObject:[[NSMutableArray alloc] initWithCapacity:NOTE_LIST]];
			glissStatus[1] = GLISS_STARTOVERLAP;			
		}
	}
}
/****************************************/
- (void)glissEnd:(GuidoTag *)tag
{
	int num = [tag instance] - 1;
	NWNote *lastNote = nil;
	if (num == 0) {
		glissCounters[0]--;
		if (glissCounters[0] == 0 && [guidoList count]) {
			lastNote = [guidoList lastObject];
			if ([lastNote isKindOfClass:[NWNote class]]) {
				[[gliss1List lastObject] addObject:lastNote];
			}
			glissStatus[0] = GLISS_OFF;
		}
		else if (glissCounters[0] == 1 && glissStatus[0] == GLISS_ENDOVERLAP && [guidoList count]) {
			lastNote = [guidoList lastObject];
			if ([lastNote isKindOfClass:[NWNote class]]) {
				[[gliss1List objectAtIndex:[gliss1List count] - 2] addObject:lastNote];
				glissStatus[0] = GLISS_MID;
			}
		}
	}
	else if (num == 1) {
		glissCounters[1]--;
		if (glissCounters[1] == 0 && [guidoList count]) {
			lastNote = [guidoList lastObject];
			if ([lastNote isKindOfClass:[NWNote class]]) {
				[[gliss2List lastObject] addObject:lastNote];
			}
			glissStatus[1] = GLISS_OFF;
		}
		else if (glissCounters[1] == 1 && glissStatus[1] == GLISS_ENDOVERLAP && [guidoList count]) {
			lastNote = [guidoList lastObject];
			if ([lastNote isKindOfClass:[NWNote class]]) {
				[[gliss2List objectAtIndex:[gliss2List count] - 2] addObject:lastNote];
				glissStatus[1] = GLISS_MID;
			}
		}
	}
}		
/****************************************/

- (void)startOctava:(GuidoTag *)tag
{
	int numArgs = [tag numArgs];
	if (numArgs > 0) {
		if ([tag getArgTypeAt:0] == 'i') {
			octaveShift = ([tag getIntAt:0] * SEMITONES_PER_OCTAVE);  // convert to semitones
		}
		else if ([tag getArgTypeAt:0] == 's') {
			octaveShift = (atoi([tag getStringAt:0]) * SEMITONES_PER_OCTAVE);  // convert to semitones
		}
	}	
}
/****************************************/
- (float)getOctavaFromPreviousNote:(float)lastDur
{
	NSEnumerator *enum1 = [guidoList reverseObjectEnumerator];
	id image;
	int steps;
	while ((image = [enum1 nextObject])) {
		if ([self isAnyNote:[image routineCode]] && [image pasteOffset] < lastDur ) {
			 steps = [image steps];
			 if ([image transInterval] == 0) {
				 [image addTransInterval:octaveShift];
				 if (octaveShift == ONE_OCTAVE_UP) [image setSteps:steps - ONE_OCTAVE_STEPS];
				 else if (octaveShift == ONE_OCTAVE_DOWN) [image setSteps:steps + ONE_OCTAVE_STEPS];
				 if (octaveShift == TWO_OCTAVES_UP) [image setSteps:steps - TWO_OCTAVES_STEPS];
				 else if (octaveShift == TWO_OCTAVES_DOWN) [image setSteps:steps + TWO_OCTAVES_STEPS];
			 }			 
			return [image pasteOffset];
		}
	}
	return lastDur;
}
/****************************************/
- (void)endOctava:(GuidoTag *)tag
{
	int dx = 0;
	int dy = TRILL_DEFAULT_STEPS;
	float startDur;
	float endDur = [tag durPos];
	NWGraphics *theImage;
	if (octaveShiftTag) {
		startDur = [octaveShiftTag durPos];
		[self getOffsets:octaveShiftTag :&dx :&dy];	
		if (startDur != endDur) {
			endDur -= 0.125;
			theImage = [[NWGraphics alloc] init];
			[theImage setRoutineCode:LINE];
			if (octaveShift == 12) [theImage setTheLineType:EIGHT_ABOVE];
			else if (octaveShift == -12) [theImage setTheLineType:EIGHT_BELOW];
			else if (octaveShift == 24) [theImage setTheLineType:FIFTEEN_ABOVE];
			else if (octaveShift == -24) [theImage setTheLineType:FIFTEEN_BELOW];
			[theImage setSteps:dy];
			[theImage setSteps2:dy];
			[theImage setPasteOffset:startDur + masterBeatAdjuster];
			[theImage setDeltaBeat2:endDur - startDur];
			[theImage setXOffset:dx * ([SCORE currentImageSize] / 8.0)];
			[theImage setPointSize:[SCORE currentImageSize]];
			[theImage setStaffAssoc:nil];
			[theImage setImageID:[SCORE nextID]];
			[theImage setNAScore:SCORE];
			[theImage setMeasureNum:0];
			[theImage setVoiceNum:(voiceNum < 0 ? 0 : voiceNum)];
			[theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
			[guidoList addObject:theImage];	
		}
		octaveShiftTag = nil;
		octaveShift = 0;
	}
}
/****************************************/
#define NO_POS -1000
- (void)startHLine:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int i;
	char c;
	char *tagName;
	int type = solid;
	int start = none;
	int num = 0;
	int dx = NO_POS;
	int dy = NO_POS;
	int xOffset = NO_POS;
	int numArgs = [tag numArgs];
	num = [tag instance] - 1;
	if (num < 0) num = 0;
	for (i = 0; i < numArgs; i++) {
		tagName = [tag getTagNameAt:i];
		c = [tag getArgTypeAt:i];
		if (!strcmp(tagName, "style")) {
			if (c == 's') {
				if (!strcmp([tag getStringAt:i], "solid")) type = solid;
				else if (!strcmp([tag getStringAt:i], "dashed")) type = dashed;
				else if (!strcmp([tag getStringAt:i], "dotted")) type = dotted;
				else if (!strcmp([tag getStringAt:i], "wavy")) type = wavy;
			}
		}
		if (!strcmp(tagName, "start")) {
			if (c == 's') {
				if (!strcmp([tag getStringAt:i], "up")) start = endUp;
				else if (!strcmp([tag getStringAt:i], "down")) start = endDown;
				else if (!strcmp([tag getStringAt:i], "both")) start = endBoth;
				else if (!strcmp([tag getStringAt:i], "arrow")) start = endArrow;
			}
		}
		if (!strcmp(tagName, "xOffset")) {
			if (c == 's') xOffset = atoi([tag getStringAt:i]);
			else if (c == 'i') xOffset = [tag getIntAt:i];
			else if (c == 'f') xOffset = (int)[tag getFloatAt:i];
		}
	}
	[self getOffsets:tag :&dx :&dy];
	if (num < MAX_HLINES) {
		lineArray[num].durStart = durPos;
		lineArray[num].type = type;
		lineArray[num].start = start;
		if (dx != NO_POS) lineArray[num].dx1 = dx;
		else if (xOffset != NO_POS) lineArray[num].dx1 = xOffset;
		if (dy != NO_POS) lineArray[num].dy1 = dy;
	}	
	
}
/****************************************/
- (void)endHLine:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int i;
	int dx = NO_POS;
	int dy = NO_POS;
	int xOffset = NO_POS;
	char c;
	char *tagName;
	int end = none;
	int num = 0;
	int numArgs = [tag numArgs];	
	num = [tag instance] - 1;
	if (num < 0) num = 0;
	for (i = 0; i < numArgs; i++) {
		tagName = [tag getTagNameAt:i];
		c = [tag getArgTypeAt:i];
		if (!strcmp(tagName, "end")) {
			if (c == 's') {
				if (!strcmp([tag getStringAt:i], "up")) end = endUp;
				else if (!strcmp([tag getStringAt:i], "down")) end = endDown;
				else if (!strcmp([tag getStringAt:i], "both")) end = endBoth;
				else if (!strcmp([tag getStringAt:i], "arrow")) end = endArrow;
			}
		}
		if (!strcmp(tagName, "xOffset")) {
			if (c == 's') xOffset = atoi([tag getStringAt:i]);
			else if (c == 'i') xOffset = [tag getIntAt:i];
			else if (c == 'f') xOffset = (int)[tag getFloatAt:i];
		}
	}
	[self getOffsets:tag :&dx :&dy];
	if (num < MAX_HLINES) {
		lineArray[num].durEnd = durPos;
		lineArray[num].end = end;
		if (dx != NO_POS) lineArray[num].dx2 = dx;
		else if (xOffset != NO_POS) lineArray[num].dx2 = xOffset;
		if  (dy != NO_POS) lineArray[num].dy2 = dy;
		else lineArray[num].dy2 = lineArray[num].dy1;
	}
#ifdef GUIDO_VERBOSE
	NSLog(@"HLINE num %d from:%f to %f style:%d start:%d end:%d dx1:%d dy1:%d dx2:%d dy2:%d\n", num, 
		lineArray[num].durStart, lineArray[num].durEnd, lineArray[num].type,
		lineArray[num].start, lineArray[num].end, lineArray[num].dx1, lineArray[num].dy1,
		lineArray[num].dx2, lineArray[num].dy2);
#endif
	[self addLineUsingData:lineArray[num]];
}
/****************************************/
- (int)getLineTypeFrom:(int)type :(int)start :(int)end
{
	if (type == wavy) {
		if (end == endArrow) return GLISS_ARROW;
		else return GLISS_LINE;	
	}
	else {
		if (start == endArrow && end == endArrow) return DOUBLE_ARROW;
		else if (end == endArrow) return ARROW;
		else if (start == endUp && end == endUp) return BRACKET_ABOVE;
		else if (start == endUp && end == endDown) return PED_DOWN_UP;
		else if (end == endUp) return BRACKET_SINGLE_UP;
		else if (start == endDown && end == endDown) return BRACKET_BELOW;
		else if (end == endDown) return BRACKET_SINGLE;
	}
	return NORMAL_LINE;
}
/****************************************/
- (void)addLineUsingData:(GDLine)data
{
	float startDur = data.durStart;
	float endDur = data.durEnd;
	int dy = data.dy1;
	int dy2 = data.dy2;

//	int dx = data.dx1;
//	int dx2 = data.dx2;  // Don't use this -- use the beat offsets instead....
//	int dx2 = data.dx1;

	int dx = 0.0;
	int dx2 = 0.0;
	NWGraphics *theImage = [[NWGraphics alloc] init];
	[theImage setRoutineCode:LINE];
	
	if (data.type == dashed) [theImage setIsDottedLine:1];
	else if (data.type == dotted) [theImage setIsDottedLine:2];
	[theImage setTheLineType:[self getLineTypeFrom:data.type :data.start :data.end]];
	[theImage setSteps:dy];
	[theImage setSteps2:dy2];
	[theImage setPasteOffset:startDur + masterBeatAdjuster];
	
	[theImage setDeltaBeat2:endDur - startDur];
	
	[theImage setXOffset: dx * ([SCORE currentImageSize] / 8.0)];
	[theImage setFillMethod:dx2];  // USE THIS VARIABLE -- never used for a line
	[theImage setPointSize:[SCORE currentImageSize]];
	[theImage setStaffAssoc:nil];
	[theImage setImageID:[SCORE nextID]];
	[theImage setNAScore:SCORE];
	[theImage setMeasureNum:0];
	[theImage setVoiceNum:(voiceNum < 0 ? 0 : voiceNum)];
	[theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
	[guidoList addObject:theImage];		

}
/****************************************/
// this should be loaded as part of the scorebuilder....
- (void)loadLabel:(GuidoTag *)tag
{
    char defaultLabel[] = "";
	char *label = defaultLabel;
	char *tagName;
	int i;
	int numArgs = [tag numArgs];
	float durPos = [tag durPos];
	if (guidoPass == 1 && durPos == 0.0) {
		for (i = 0; i < numArgs; i++) {
			tagName = [tag getTagNameAt:i];
			if (!strcmp(tagName, "") || !strcmp(tagName, "instr")) {
				if ([tag getArgTypeAt:i] == 's') {
					label = [tag getStringAt:i];
				}
			}
		}
		if (strlen(label)) {
		if (staffNum == -1) staffNum = voiceNum / 3;
			[scoreBuilder passLabel:label forStaff:staffNum];
		}
	}
}
/****************************************/
- (void)loadAbbrev:(GuidoTag *)tag
{
    char defaultLabel[] = "";
	char *label = defaultLabel;
	char *tagName;
	int i;
	int numArgs = [tag numArgs];
	float durPos = [tag durPos];
	if (guidoPass == 1 && durPos == 0.0) {
		for (i = 0; i < numArgs; i++) {
			tagName = [tag getTagNameAt:i];
			if (!strcmp(tagName, "") || !strcmp(tagName, "abbrev") || !strcmp(tagName, "abbreviation")) {
				if ([tag getArgTypeAt:i] == 's') {
					label = [tag getStringAt:i];
				}
			}
		}
		if (strlen(label)) {
			if (staffNum == -1) staffNum = voiceNum / 3;
			[scoreBuilder passAbbrev:label forStaff:staffNum];
		}
	}
}
/****************************************/
#define NO_STAFF -1

- (void)loadCrossStaff:(GuidoTag *)tag
{
	int newStaff = NO_STAFF;
	if ([tag numArgs] > 0) {
		if ([tag getArgTypeAt:0] == 'i') {
			newStaff = [tag getIntAt:0];
		}
		else if ([tag getArgTypeAt:0] == 's') {
			newStaff = atoi([tag getStringAt:0]);
		}
	}
	if (newStaff != NO_STAFF) {
		newStaff--;
		currentCrossStaff = newStaff;
		if (guidoPass == 1) {	
			if (newStaff > totalNumberOfStaves) {
				totalNumberOfStaves = newStaff;
			}
		}
		if (newStaff - staffNum == 1 && staffNum < totalNumberOfStaves) {
			voiceNum += VOICES_PER_STAFF;
			staffNum = newStaff;
		}
		else if (newStaff - staffNum == -1) {
			voiceNum -= VOICES_PER_STAFF;
			staffNum = newStaff;
		}
		if (voiceNum < 0) {
			voiceNum = 0;
			staffNum = 0;
		}
	}		
}
/****************************************/
- (void)startGrace:(GuidoTag *)tag
{
	if (guidoPass == 3) isGraceNote = YES;	
}
/****************************************/
- (void)getGraceDur:(GuidoTag *)tag
{
	int i;
	hasGraceSlash = YES;
	char *tagName;
	int numArgs;
	if (guidoPass == 3) {
		numArgs = [tag numArgs];
		for (i = 0; i < numArgs; i++) {
			tagName = [tag getTagNameAt:i];
			if (!strcmp(tagName, "") || !strcmp(tagName, "notetype")) {
				if ([tag getArgTypeAt:i] == 'i') {
					graceDur = [tag getIntAt:i];
				}
				else if ([tag getArgTypeAt:i] == 'f') {
					graceDur = (int)[tag getFloatAt:i];
				}
				else if ([tag getArgTypeAt:i] == 's') {
					graceDur = atoi([tag getStringAt:i]);
				}
			}
			else if (!strcmp(tagName, "slash")) {
				if ([tag getArgTypeAt:i] == 's') {
					if (!strcmp("yes", [tag getStringAt:i])) hasGraceSlash = YES;
					else if (!strcmp("no", [tag getStringAt:i])) hasGraceSlash = NO;
				}
				else if ([tag getArgTypeAt:i] == 'i') {
					if ([tag getIntAt:i] == 0) hasGraceSlash = NO;
					if ([tag getIntAt:i] == 1) hasGraceSlash = YES;
				}
			}
		}			
		if ( graceDur < 8 || graceDur > 128) graceDur = GRACEDUR_UNDEFINED;
	}
}
/* we need to turn off the is Grace note and we need to gather the type of gracenotes */
/****************************************/
static int routineCodeOfGrace(int gDur)
{
	switch (gDur) {
		case 2: return GRACEHALFNOTE;
		case 4: return GRACEQUARTERNOTE;
		case 8: return GRACEEIGHTHNOTE;
		case 16: return GRACESIXTEENNOTE;
		case 32: return GRACETHIRTYNOTE;
		case 64: return GRACESIXTYNOTE;
		case 128: return GRACEONETWENTYNOTE;
	}
	return GRACESIXTEENNOTE;
}
/****************************************/
- (void)endGrace:(GuidoTag *)tag
{
	id note;
	NSMutableArray *localBeamList = nil;
	id newNote;
	float cPos, positionOffset, posInc;
	NSEnumerator *enum1;
	if (guidoPass == 3) {
		if ([graceList count] == 1) positionOffset = 0.125;
		else if ([graceList count] == 2) positionOffset = [graceList count] * 0.09375;
		else positionOffset = [graceList count] * 0.0625;
		if (positionOffset > 0.25) positionOffset = 0.25;
		posInc = (positionOffset / [graceList count]);

		enum1 = [graceList objectEnumerator];
		if ([graceList count] > 1) {
			localBeamList = [[NSMutableArray alloc] initWithCapacity:NOTE_LIST];		
		}
		while ((note = [enum1 nextObject]))  {
			if ([self isAnyRest:[note routineCode]]) {
				newNote = [note convertToGraphicRest];
				cPos = [newNote pasteOffset];
				if (cPos > 0.0) {
					[newNote setPasteOffset:cPos - positionOffset];
				}
				positionOffset -= posInc;
				[guidoList addObject:newNote];
			}
			else {
				newNote = [note convertToGraphicNote];
				cPos = [newNote pasteOffset];
				if (graceDur != GRACEDUR_UNDEFINED) [newNote setRoutineCode:routineCodeOfGrace(graceDur)];
				[newNote setPointSize:[SCORE currentImageSize] * .67];
				[newNote setForceDirection:UP];
				[newNote setStemDirection:UP];
				
				[newNote setLastSteps:stemPos];
				if ([newNote routineCode] == GRACEQUARTERNOTE || [newNote routineCode] == GRACEHALFNOTE) {
					[newNote toggleStems];
				}
				[newNote setNADuration:0.0625];		
				[newNote setSaveStaffNum:[note saveStaffNum]];
				[newNote setHasSlash:hasGraceSlash];
			
				if (cPos > 0.0) {
					[newNote setPasteOffset:cPos - positionOffset];
				}
				positionOffset -= posInc;
				if (localBeamList) [localBeamList addObject:newNote];

				[guidoList addObject:newNote];
				
				if (gatherNotesForSlur) [self checkSlur:note :newNote];	
			}
		}
		if (localBeamList) {
			if ([beamList count]) [beamList insertObject:localBeamList atIndex:[beamList count] - 1];
			else [beamList addObject:localBeamList];
		}
		[graceList removeAllObjects];
		isGraceNote = NO;	
	}
}
/****************************************/
- (void)checkSlur:(NWNote *)oldNote :(NWGraceNote *)newNote
{
	// so, if there is a current slur, then we want to replace the notes in the slur with
	// the new gracenote
	NSMutableArray *array = [slurList lastObject];
	NSInteger index = [array indexOfObject:oldNote];
	if (index != NSNotFound) {
		[array replaceObjectAtIndex:index withObject:newNote];
	}
}
/****************************************/
/****************************************/
/****************************************/
- (void)addDynamic:(int)rCode at:(float)durPos :(int)steps :(float)xOffset
{
	id theImage = [[NWDynamics alloc] init];
	[theImage setRoutineCode:rCode];
	[theImage setSteps:steps];
	[theImage setPasteOffset:durPos + masterBeatAdjuster];
    [theImage setXOffset:xOffset];
	[theImage setPointSize:[SCORE currentImageSize]];
	[theImage setStaffAssoc:nil];
	[theImage setImageID:[SCORE nextID]];
	[theImage setNAScore:SCORE];
	[theImage setMeasureNum:0];
	[theImage setVoiceNum:(voiceNum < 0 ? 0 : voiceNum)];
	[theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
	[guidoList addObject:theImage];
}


/****************************************/
- (void)startTrill:(GuidoTag *)tag
{
	trillTag = tag;
}
/****************************************/
/****************************************/
- (int)getSymbolTrillAcc:(GuidoTag *)tag
{
	int i;
	char *tagName;
	char *accidental;
	int accType = NO_TRILL_ACC;
	int numArgs = [tag numArgs];
	for (i = 0; i < numArgs; i++) {
		tagName = [tag getTagNameAt:i];
		if (!strcmp(tagName, "acc")) {
			if ([tag getArgTypeAt:i] == 'i') {
				return [tag getIntAt:i];
			}
			else if ([tag getArgTypeAt:i] == 's') {
				accidental = [tag getStringAt:i];
				if (!strcmp(accidental, "double-sharp")) return DS_TRILL_ACC;
				else if (!strcmp(accidental, "sharp")) return SH_TRILL_ACC;
				else if (!strcmp(accidental, "natural")) return N_TRILL_ACC;
				else if (!strcmp(accidental, "flat")) return FL_TRILL_ACC;
				else if (!strcmp(accidental, "double-flat")) return DF_TRILL_ACC;
			}
		}
	}
	return accType;
}

// these values are for graphic trills -- the trill symbols use the numbers above...
- (int)getTrillAcc:(GuidoTag *)tag
{
	int i;
	char *tagName;
	char *accidental;
	int accType = TRILL_NOTHING;
	int numArgs = [tag numArgs];
	for (i = 0; i < numArgs; i++) {
		tagName = [tag getTagNameAt:i];
		if (!strcmp(tagName, "acc")) {
			if ([tag getArgTypeAt:i] == 'i') {
				return [tag getIntAt:i];
			}
			else if ([tag getArgTypeAt:i] == 's') {
				accidental = [tag getStringAt:i];
				if (!strcmp(accidental, "double-sharp")) return TRILL_DS;
				else if (!strcmp(accidental, "sharp")) return TRILL_SH;
				else if (!strcmp(accidental, "natural")) return TRILL_NAT;
				else if (!strcmp(accidental, "flat")) return TRILL_FL;
				else if (!strcmp(accidental, "double-flat")) return TRILL_DFL;
			}
		}
	}
	return accType;
}
/****************************************/
- (void)endTrill:(GuidoTag *)tag
{
	id theImage;
	float startDur, endDur;
	int dy = TRILL_DEFAULT_STEPS;
	int dx = 0;
	int acc = NO_TRILL_ACC;
	if (trillTag) {
		[self getOffsets:trillTag :&dx :&dy];
		startDur = [trillTag durPos];
		endDur = [tag durPos];
		if ([trillTag numArgs] > 0) {
			acc = [self getTrillAcc:trillTag];
		}
		else if ([tag numArgs] > 0) {
			acc = [self getTrillAcc:trillTag];
		}		
		theImage = [[NWGraphics alloc] init];
		[theImage setRoutineCode:TRILL];
		[theImage setSteps:dy];
		[theImage setSteps2:dy];
		[theImage setPasteOffset:startDur + masterBeatAdjuster];
		[theImage setDeltaBeat2:endDur - startDur];
		[theImage setPointSize:[SCORE currentImageSize]];

		[theImage setTrillAccidental:acc];

		[theImage setStaffAssoc:nil];
		[theImage setImageID:[SCORE nextID]];
		[theImage setNAScore:SCORE];
		[theImage setMeasureNum:0];
		[theImage setVoiceNum:(voiceNum < 0 ? 0 : voiceNum)];
		[theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
		[guidoList addObject:theImage];		
	}	
	trillTag = nil;
}
/****************************************/
- (void)addTrillUsing:(GuidoTag *)tag
{
	int dy = TRILL_DEFAULT_STEPS;
	int dx = 0;
	int acc = NO_TRILL_ACC;
    id theImage = [[NWGraphics alloc] init];
	[self getOffsets:tag :&dx :&dy];
	
	acc = [self getTrillAcc:tag];
  	[theImage setRoutineCode:TRILL];
    [theImage setSteps:dy];
    [theImage setSteps2:dy];
    [theImage setPasteOffset:[tag durPos] + masterBeatAdjuster];
    [theImage setDeltaBeat2:[tag durPos2] - [tag durPos]];
    [theImage setPointSize:[SCORE currentImageSize]];
	
	[theImage setTrillAccidental:acc];
	
    [theImage setStaffAssoc:nil];
    [theImage setImageID:[SCORE nextID]];
    [theImage setNAScore:SCORE];
    [theImage setMeasureNum:0];
    [theImage setVoiceNum:(voiceNum < 0 ? 0 : voiceNum)];
    [theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
    [guidoList addObject:theImage];
}
/****************************************/
- (void)startHarmonics:(GuidoTag *)tag
{
 	harmonicsTag = tag ;
}
/****************************************/
- (void)endHarmonics:(GuidoTag *)tag
{
    harmonicsTag = nil;
}
/****************************************/
- (void)startFermata:(GuidoTag *)tag :(int)fType
 {
 	fermataTag = tag;
	fermType = fType;
 }
/****************************************/
- (void)endFermata:(GuidoTag *)tag
{
	fermataTag = nil;
}
/****************************************/
- (void)startCresc:(GuidoTag *)tag
{
	crescTag = tag;
}
/****************************************/
- (void)endCresc:(GuidoTag *)tag
{
	id theImage;
	float offset1 = 0.0;
	float offset2 = 0.0;
	float startBeatOffset = 0.0;
	float endBeatOffset = 0.0;
	int rCode = 0;
	float startDur, endDur;
	int dy = DYNAMIC_DEFAULT_STEPS;
	int dx = 0;
	int width = DOUBLE_CRESC_DEFAULT_WIDTH;
 	[self getOffsets:crescTag :&dx :&dy];
	[self getHeight:tag :&width];
	endBeatOffset = [self getBeatOffset:tag];
	startBeatOffset = [self getBeatOffset:crescTag];
	width = (int)(round((float)width / 2.0));
	if (crescTag) {
		if (startBeatOffset) startDur = [crescTag durPos] + startBeatOffset;
		else startDur = [crescTag durPos] + 0.125;
		if (endBeatOffset) endDur = [tag durPos] + endBeatOffset;
		else endDur = [tag durPos] - 0.125;
		if ([crescTag numArgs] > 0) {
			if ([crescTag getArgTypeAt:0] == 's') {
				rCode = [self findEmbeddedDynamic:[crescTag getStringAt:0]];
				if (rCode) {
                    [self addDynamic:rCode at:startDur :dy :0.0];
					offset1 = .125 * strlen([crescTag getStringAt:0]);
				}
			}
		}
		if ([tag numArgs] > 0) {
			if ([tag getArgTypeAt:0] == 's') {
				rCode = [self findEmbeddedDynamic:[tag getStringAt:0]];
				if (rCode) {
                    [self addDynamic:rCode at:endDur :dy :0.0];
					offset2 = -.125 * strlen([tag getStringAt:0]);
				}
			}
		}		
		theImage = [[NWGraphics alloc] init];
		[theImage setRoutineCode:CRESC];
		[theImage setSteps:dy];
		[theImage setCrescMidY:dy];
		[theImage setSteps2:dy + width];
		[theImage setPasteOffset:startDur + masterBeatAdjuster];
		startDur += offset1;
		endDur += offset2;
		if ((endDur - startDur) <= 0.25) [theImage setDeltaBeat2:0.75];
		else [theImage setDeltaBeat2:endDur - startDur];
		[theImage setPointSize:[SCORE currentImageSize]];
		[theImage setStaffAssoc:nil];
		[theImage setImageID:[SCORE nextID]];
		[theImage setNAScore:SCORE];
		[theImage setMeasureNum:0];
		[theImage setVoiceNum:(voiceNum < 0 ? 0 : voiceNum)];
		[theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
		[guidoList addObject:theImage];		
	}	
	crescTag = nil;
}
/****************************************/
- (void)startDim:(GuidoTag *)tag
{
	dimTag = tag;
}
/****************************************/
- (void)endDim:(GuidoTag *)tag
{
	id theImage;
	int rCode = 0;
	float offset1 = 0.0;
	float offset2 = 0.0;
	float startDur, endDur;
	float startBeatOffset = 0.0;
	float endBeatOffset = 0.0;
	int dy = DYNAMIC_DEFAULT_STEPS;
	int dx = 0;
	int width = CRESC_DEFAULT_WIDTH;
 	[self getOffsets:dimTag :&dx :&dy];
	[self getHeight:dimTag :&width];
	endBeatOffset = [self getBeatOffset:tag];
	startBeatOffset = [self getBeatOffset:dimTag];
	width = (int)(round((float)width / 2.0));
	if (dimTag) {	
		if (startBeatOffset) startDur = [dimTag durPos] + startBeatOffset;
		else startDur = [dimTag durPos] + 0.125;
		if (endBeatOffset) endDur = [tag durPos] + endBeatOffset;
		else endDur = [tag durPos] - 0.125;
		if ([dimTag numArgs] > 0) {
			if ([dimTag getArgTypeAt:0] == 's') {
				rCode = [self findEmbeddedDynamic:[dimTag getStringAt:0]];
				if (rCode) {
                    [self addDynamic:rCode at:startDur :dy :0.0];
					offset1 = .125 * strlen([dimTag getStringAt:0]);
				}
			}
		}
		if ([tag numArgs] > 0) {
			if ([tag getArgTypeAt:0] == 's') {
				rCode = [self findEmbeddedDynamic:[tag getStringAt:0]];
				if (rCode) {
                    [self addDynamic:rCode at:endDur :dy :0.0];
					offset2 = -.125 * strlen([tag getStringAt:0]);
				}
			}
		}
		startDur += offset1;
		endDur += offset2;	
		theImage = [[NWGraphics alloc] init];
		[theImage setRoutineCode:CRESC];
		[theImage setSteps:dy];
		[theImage setSteps2:dy + width];
		[theImage setCrescMidY:dy]; // fake value
		[theImage setPasteOffset:endDur + masterBeatAdjuster];
		[theImage setDeltaBeat2:startDur - endDur];
		if (startDur - endDur >= -0.25) {
			[theImage setDeltaBeat2:-0.75];
		}
		[theImage setPointSize:[SCORE currentImageSize]];
		[theImage setStaffAssoc:nil];
		[theImage setImageID:[SCORE nextID]];
		[theImage setNAScore:SCORE];
		[theImage setMeasureNum:0];
		[theImage setVoiceNum:(voiceNum < 0 ? 0 : voiceNum)];
		[theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
		[guidoList addObject:theImage];
		
	}	
	dimTag = nil;
}
/****************************************/
- (int)findEmbeddedDynamic:(char *)arg
{
	if (!strcmp(arg, "ffff")) return FFFF;
	else if (!strcmp(arg, "fff")) return FFF;
	else if (!strcmp(arg, "ff")) return FF;
	else if (!strcmp(arg, "f")) return FORTE;
	else if (!strcmp(arg, "mf")) return MF;
	else if (!strcmp(arg, "mp")) return MP;
	else if (!strcmp(arg, "p")) return PIANO;
	else if (!strcmp(arg, "pp")) return PP;
	else if (!strcmp(arg, "ppp")) return PPP;
	else if (!strcmp(arg, "pppp")) return PPPP;
	else if (!strcmp(arg, "sfz")) return SFZ;
	else if (!strcmp(arg, "sf")) return SF;
	else if (!strcmp(arg, "sffz")) return SFFZ;
	else if (!strcmp(arg, "sffp")) return SFFP;
	else if (!strcmp(arg, "fz")) return FZ;
	else if (!strcmp(arg, "sfp")) return SFP;
	else if (!strcmp(arg, "fp")) return FP;
	else if (!strcmp(arg, "ffp")) return FFP;
	else if (!strcmp(arg, "fffp")) return FFFP;
	else if (!strcmp(arg, "fpp")) return FPP;
	else if (!strcmp(arg, "ffpp")) return FFPP;
	else if (!strcmp(arg, "fffpp")) return FFFPP;
	else if (!strcmp(arg, "fppp")) return FPPP;
	else if (!strcmp(arg, "ffppp")) return FFPPP;
	else if (!strcmp(arg, "fffppp")) return FFFPPP;
	else return 0;
}
/* build a structure with meter, measures, systems, pages.... */
/****************************************/
- (void)loadMeter:(GuidoTag *)tag
{
	int num1 = 4;
	int denom1 = 4;
	int num2, num3, denom2, denom3;
	int num4, num5, num6, denom4, denom5, denom6;
	NSArray *array;
	UInt16 i;
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);
	num2=num3=denom2=denom3 = 0;
	num4=num5=num6=denom4=denom5=denom6 = 0;

	if (guidoPass == 1 && vNum == 0 && seqNum == -1) {
		if ([tag numArgs] > 0) {
			if ([tag getArgTypeAt:0] == 's') {
				array = [[NSString stringWithUTF8String:[tag getStringAt:0]] componentsSeparatedByString:@"+"];
				for (i = 0; i < [array count]; ++i) {
					if ([[array objectAtIndex:i] length]) {
						if (i == 0) [self scanTS:[array objectAtIndex:i] :&num1 :&denom1];
						else if (i == 1) [self scanTS:[array objectAtIndex:i] :&num2 :&denom2];
						else if (i == 2) [self scanTS:[array objectAtIndex:i] :&num3 :&denom3];
						else if (i == 3) [self scanTS:[array objectAtIndex:i] :&num4 :&denom4];
						else if (i == 4) [self scanTS:[array objectAtIndex:i] :&num5 :&denom5];
						else if (i == 5) [self scanTS:[array objectAtIndex:i] :&num6 :&denom6];
					}
				}
			}
			else {
				if ([tag getArgTypeAt:0] == 'i') {
					num1 = [tag getIntAt:0];
				}
				if ([tag numArgs] > 1) {
					if ([tag getArgTypeAt:1] == 'i') {
						denom1 = [tag getIntAt:1];
					}
				}
			}
		}
//		NSLog(@"meter is %d %d %d %d %d %d %d %d %d %d at %f", num1 ,denom1 ,num2 ,denom2 ,num3 ,denom3, num4, denom4, num5, denom5, [tag durPos]);
		[self addMeter:num1 :denom1 :num2 :denom2 :num3 :denom3 :num4 :denom4 :num5 :denom5 :num6 :denom6 at:[tag durPos] + masterBeatAdjuster];
	}
}
/**************************/
- (void)massageTime:(int)mFactor :(int *)tt1 :(int *)de1 :(int *)tt2 :(int *)de2 :(int *)tt3 :(int *)de3 :(int *)tt4 :(int *)de4 :(int *)tt5 :(int *)de5 :(int *)tt6 :(int *)de6
{
	*tt6 = *tt5;
	*tt5 = *tt4;
	*tt4 = *tt3;
	*tt3 = *tt2;
	*tt2 = *tt1 - (32 * mFactor);
	*de6 = *de5;
	*de5 = *de4;
	*de4 = *de3;
	*de3 = *de2;
	*de2 = *de1;
	if (*de1 == 32) {
		*tt1 = 4 * mFactor;
		*de1 = 4;
	}
	else if (*de1 == 16) {
		*tt1 = 4 * mFactor;
		*de1 = 2;
	}
	else if (*de1 == 8) {
		*tt1 = 4 * mFactor;
		*de1 = 1;
	}
} 
/**************************/
- (void)addMeter:(int)time :(int)denom :(int)time2 :(int)denom2 :(int)time3 :(int)denom3 :(int)time4 :(int)denom4 :(int)time5 :(int)denom5 :(int)time6 :(int)denom6 at:(float)durPos
{
	int nValue = time;
	int dValue = denom;
	int nDummy = 0;
	int dDummy = 0;
    int numBeats = 32;
    int typeBeats = 32;
	if (time2 > 64) [self massageTime:2 :&time2 :&denom2 :&time3 :&denom3 :&time4 :&denom4 :&time5 :&denom5 :&time6 :&denom6: &nDummy :&dDummy];
	else if (time2 > 32) [self massageTime:1 :&time2 :&denom2 :&time3 :&denom3 :&time4 :&denom4 :&time5 :&denom5 :&time6 :&denom6: &nDummy :&dDummy];
	if (time > 64) [self massageTime:2 :&time :&denom :&time2 :&denom2 :&time3 :&denom3 :&time4 :&denom4 :&time5 :&denom5 :&time6 :&denom6];
	else if (time > 32) [self massageTime:1 :&time :&denom :&time2 :&denom2 :&time3 :&denom3 :&time4 :&denom4 :&time5 :&denom5 :&time6 :&denom6];
	nValue = time;
	dValue = denom;
	if (time2 && denom2) {
		nValue += (time2 * TSTWO_MULT);
		if (denom2) dValue += (denom2 * TSTWO_MULT);
		if (time3) nValue += (time3 * TSTHREE_MULT);
		if (denom3) dValue += (denom3 * TSTHREE_MULT);
		if (time4) nValue += (time4 * TSFOUR_MULT);
		if (denom4) dValue += (denom4 * TSFOUR_MULT);
		if (time5) nValue += (time5 * TSFIVE_MULT);
		if (denom5) dValue += (denom5 * TSFIVE_MULT);
		if (time6) nValue += (time6 * TSSIX_MULT);
		if (denom6) dValue += (denom6 * TSSIX_MULT);
		numBeats = meterFromCode(nValue, dValue);
		if (numBeats % 8 == 0) { numBeats /= 8; typeBeats /= 8; }
		else if (numBeats % 4 == 0) { numBeats /= 4; typeBeats /= 4; }
		else if (numBeats % 2 == 0) { numBeats /= 2; typeBeats /= 2; }
		time = numBeats;
		denom = typeBeats;
	}
	passData.beatPosStart = durPos;
	passData.meterNum = time;
	passData.meterDenom = denom;
	passData.meterEncodeNum = nValue;
	passData.meterEncodeDenom = dValue;
	
	passData.measureNum = 0;
	passData.barlineType = BARLINE;
	passData.isSet = YES;
	passData.isIncomplete = NO;
	[scoreBuilder addMeasureData:&(passData)];
}	
/****************************************/
- (void)scanTS:(NSString *)completeString :(int *)num :(int *)denom
{
//	NSString *completeString = [NSString stringWithCString:string encoding:NSUTF8StringEncoding];
	NSArray *stringList;
	if ([completeString isEqualToString:@"C"] || [completeString isEqualToString:@"c"]) {
		*num = NEW_COMMON_CODE;
		*denom = NEW_COMMON_CODE;
	}
	else if ([completeString isEqualToString:@"C/"] || [completeString isEqualToString:@"c/"]) {
		*num = NEW_CUT_CODE;
		*denom = NEW_CUT_CODE;
	}
	else {stringList =  [completeString componentsSeparatedByString:@"/"];
		if ([stringList count] >= 2) {
			*num = atoi([[stringList objectAtIndex:0] UTF8String]);
			*denom = atoi([[stringList objectAtIndex:1] UTF8String]);
		}
	}
}
/****************************************/
- (void)loadKeySig:(GuidoTag *)tag
{
	int keySig = 0;
	float beatPos = [tag durPos];
	if (guidoPass < 3) {
		if ([tag numArgs] > 0) {
			if ([tag getArgTypeAt:0] == 'i') {
				keySig = [tag getIntAt:0];
			}
			else if ([tag getArgTypeAt:0] == 's') {
				keySig = atoi([tag getStringAt:0]);
			}
		}
		if (staffNum == -1) staffNum = voiceNum / 3;
		[scoreBuilder addKeySignature:keySig at:beatPos onStaff:staffNum];
	}
}
/****************************************/
- (int)getClefFrom:(char *)str
{
	if (!strcmp(str, "g2")) return TREBLECLEF;
	else if (!strcmp(str, "f4")) return BASSCLEF;
	else if (!strcmp(str, "c3")) return ALTOCLEF;
	else if (!strcmp(str, "c4")) return TENORCLEF;
	else if (!strcmp(str, "g2+8")) return SOPRANOCLEF;
	else if (!strcmp(str, "g2+1")) return SOPRANOCLEF;
	else if (!strcmp(str, "g2-1")) return TTREBLECLEF;
	else if (!strcmp(str, "g2-8")) return TTREBLECLEF;
	else if (!strcmp(str, "gg2")) return TTREBLECLEF;
	else if (!strcmp(str, "f4-8")) return BASSOCTCLEF;
	else if (!strcmp(str, "f4-1")) return BASSOCTCLEF;
	else if (!strcmp(str, "perc")) return PERCCLEF;
	else if (!strcmp(str, "perc1")) return PERCCLEF;
	else if (!strcmp(str, "perc2")) return PERCCLEF;
	else if (!strcmp(str, "perc3")) return PERCCLEF;
	else if (!strcmp(str, "perc4")) return PERCCLEF;
	else if (!strcmp(str, "perc5")) return PERCCLEF;
	else if (!strcmp(str, "g2+15")) return TREBLEDOUBLECLEF;
	else if (!strcmp(str, "g2+2")) return TREBLEDOUBLECLEF;
	else if (!strcmp(str, "f4-15")) return BASSDOUBLECLEF;
	else if (!strcmp(str, "f4-2")) return BASSDOUBLECLEF;
	else if (!strcmp(str, "g1")) return FRENCHCLEF;
	else if (!strcmp(str, "c5")) return CBARITONECLEF;
	else if (!strcmp(str, "c2")) return CALTOCLEF;
	else if (!strcmp(str, "c1")) return CSOPRANOCLEF;
	else if (!strcmp(str, "f5")) return BARITONECLEF;
	else if (!strcmp(str, "f3")) return BASSOCLEF;
	else if (!strcmp(str, "perc2")) return PERC2CLEF;
	else if (!strcmp(str, "f4+8")) return BASSOCTUPCLEF;
	else if (!strcmp(str, "f4+1")) return BASSOCTUPCLEF;
	else if (!strcmp(str, "treble")) return TREBLECLEF;
	else if (!strcmp(str, "bass")) return BASSCLEF;
	else if (!strcmp(str, "alto")) return ALTOCLEF;
	else if (!strcmp(str, "tenor")) return TENORCLEF;
	else if (!strcmp(str, "percussion")) return PERCCLEF;
	else return TREBLECLEF;
}
/****************************************/
- (void)loadClef:(GuidoTag *)tag
{
	float durPos;
	int clef = TREBLECLEF;
	float beatPos = [tag durPos];
	if (guidoPass < 3) {
		durPos = [tag durPos];
		if ([tag numArgs] > 0) {
			if ([tag getArgTypeAt:0] == 's') {
				clef = [self getClefFrom:[tag getStringAt:0]];
			}
		}
		if (staffNum == -1) staffNum = voiceNum / 3;
		[scoreBuilder addClef:clef at:beatPos onStaff:staffNum];
	}
}
/****************************************/
- (void)loadPageFormat:(GuidoTag *)tag
{
	int i;
	float ratio1 = 1.0;
	char *tagName;
	char c;
	int numArgs = [tag numArgs];
	float durPos = [tag durPos];
	int pNum = pageNum;
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);

	if (guidoPass == 1 && vNum <= 0 && seqNum == -1 && durPos == 0.0) {  // we ignore page formats other than the first...
		for (i = 0; i < numArgs; i++) {
			tagName = [tag getTagNameAt:i];
			c = [tag getArgTypeAt:i];
			if (!strcmp(tagName, "w")) {
				if (c == 's') pageData.pageWidth  = atof([tag getStringAt:i]);
				else if (c == 'f') pageData.pageWidth = [tag getFloatAt:i];
				else if (c == 'i') pageData.pageWidth  = (float)[tag getIntAt:i];
			}
			else if (!strcmp(tagName, "h")) {
				if (c == 's') pageData.pageHeight = atof([tag getStringAt:i]);
				else if (c == 'f') pageData.pageHeight = [tag getFloatAt:i];
				else if (c == 'i') pageData.pageHeight = (float)[tag getIntAt:i];
			}
			else if (!strcmp(tagName, "lm")) {
				if (c == 's') pageData.lMargin = atof([tag getStringAt:i]);
				else if (c == 'f') pageData.lMargin = [tag getFloatAt:i];
				else if (c == 'i') pageData.lMargin = (float)[tag getIntAt:i];
			}
			else if (!strcmp(tagName, "rm")) {
				if (c == 's') pageData.rMargin = atof([tag getStringAt:i]);
				else if (c == 'f') pageData.rMargin = [tag getFloatAt:i];
				else if (c == 'i') pageData.rMargin = (float)[tag getIntAt:i];
			}
			else if (!strcmp(tagName, "tm")) {
				if (c == 's') pageData.tMargin = atof([tag getStringAt:i]);
				else if (c == 'f') pageData.tMargin = [tag getFloatAt:i];
				else if (c == 'i') pageData.tMargin = (float)[tag getIntAt:i];
			}
			else if (!strcmp(tagName, "bm")) {
				if (c == 's') pageData.bMargin = atof([tag getStringAt:i]);
				else if (c == 'f') pageData.bMargin = [tag getFloatAt:i];
				else if (c == 'i') pageData.bMargin = (float)[tag getIntAt:i];
			}
		}
		if (pNum < 0) pNum = 0;
		if (pageData.pageWidth > pageData.pageHeight) {
			ratio1 = pageData.pageHeight / (DEF_PAGE_WIDTH * 1.0);
			if (ratio1 > 1.0) fontSizeMultiplier = ratio1; 
			ratio1 = pageData.pageWidth / (DEF_PAGE_HEIGHT * 1.0);
			if (ratio1 > fontSizeMultiplier) fontSizeMultiplier = ratio1;
		}
		else {
			ratio1 = pageData.pageWidth / (DEF_PAGE_WIDTH * 1.0);
			if (ratio1 > 1.0) fontSizeMultiplier = ratio1; 
			ratio1 = pageData.pageHeight / (DEF_PAGE_HEIGHT * 1.0);
			if (ratio1 > fontSizeMultiplier) fontSizeMultiplier = ratio1;
		}
		[scoreBuilder passPageData:&pageData onPage:pNum];
	}
}
/****************************************/
- (void)loadNewPage:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum <= 0  && seqNum == -1) {
		if (durPos > pageDur) {	
			[scoreBuilder startNewPage:durPos];
			pageNum++;
			pageDur = durPos;
		}
	}
}
/****************************************/
- (void)loadSysFormat:(GuidoTag *)tag
{
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum <= 0 && seqNum == -1) {
	}
}
/****************************************/
- (void)loadDefaultSystemMargins:(GuidoTag *)tag
{
//	float durPos = [tag durPos];
	int i;
	char c;
	int lm = -1;
	int rm = -1;
	int sd = -1;
	int tsd = -1;
	int numArgs = [tag numArgs];	
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum <= 0  && seqNum == -1) {		
		for (i = 0; i < numArgs; i++) {
			c = [tag getArgTypeAt:i];
			if (!strcmp([tag getTagNameAt:i], "lm")) {
				if (c == 's') lm = atoi([tag getStringAt:i]);
				else if (c == 'i') lm = [tag getIntAt:i];
				else if (c == 'f') lm = (int)[tag getFloatAt:i];		
			}
			else if (!strcmp([tag getTagNameAt:i], "rm")) {
				if (c == 's') rm = atoi([tag getStringAt:i]);
				else if (c == 'i') rm = [tag getIntAt:i];
				else if (c == 'f') rm = (int)[tag getFloatAt:i];		
			}	
			else if (!strcmp([tag getTagNameAt:i], "sysDist")) {
				if (c == 's') sd = atoi([tag getStringAt:i]);
				else if (c == 'i') sd = [tag getIntAt:i];
				else if (c == 'f') sd = (int)[tag getFloatAt:i];		
			}	
			else if (!strcmp([tag getTagNameAt:i], "topSysDist")) {
				if (c == 's') tsd = atoi([tag getStringAt:i]);
				else if (c == 'i') tsd = [tag getIntAt:i];
				else if (c == 'f') tsd = (int)[tag getFloatAt:i];		
			}	
		}
		
		[scoreBuilder setDefaultMargins:lm :rm :sd :tsd];
	}
}	
/****************************************/
- (void)loadSystemMargins:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int i;
	char c;
	int lm = -1;
	int rm = -1;
	int sd = -1;
	int numArgs = [tag numArgs];	
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum <= 0 && seqNum == -1) {		
		for (i = 0; i < numArgs; i++) {
			c = [tag getArgTypeAt:i];
			if (!strcmp([tag getTagNameAt:i], "lm")) {
				if (c == 's') lm = atoi([tag getStringAt:i]);
				else if (c == 'i') lm = [tag getIntAt:i];
				else if (c == 'f') lm = (int)[tag getFloatAt:i];		
			}
			else if (!strcmp([tag getTagNameAt:i], "rm")) {
				if (c == 's') rm = atoi([tag getStringAt:i]);
				else if (c == 'i') rm = [tag getIntAt:i];
				else if (c == 'f') rm = (int)[tag getFloatAt:i];		
			}	
			else if (!strcmp([tag getTagNameAt:i], "sysDist")) {
				if (c == 's') sd = atoi([tag getStringAt:i]);
				else if (c == 'i') sd = [tag getIntAt:i];
				else if (c == 'f') sd = (int)[tag getFloatAt:i];		
			}	
		}
//		fprintf(stderr, "sysMargins at %f %d %d %d\n", durPos, lm, rm, sd);
		[scoreBuilder adjustSystemMarginsAt:durPos :lm :rm : sd];
	}
}
/****************************************/
- (void)loadDefaultStaffLayout:(GuidoTag *)tag
{
//	float durPos = [tag durPos];
	int i;
	char c;
	int num = -1;
	int sd = -1;
	int numArgs = [tag numArgs];	
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum <= 0 && seqNum == -1) {		
		for (i = 0; i < numArgs; i++) {
			c = [tag getArgTypeAt:i];
			if (!strcmp([tag getTagNameAt:i], "number")) {
				if (c == 's') num = atoi([tag getStringAt:i]);
				else if (c == 'i') num = [tag getIntAt:i];
				else if (c == 'f') num = (int)[tag getFloatAt:i];		
			}
			else if (!strcmp([tag getTagNameAt:i], "staffDist")) {
				if (c == 's') sd = atoi([tag getStringAt:i]);
				else if (c == 'i') sd = [tag getIntAt:i];
				else if (c == 'f') sd = (int)[tag getFloatAt:i];		
			}	
		}		
		[scoreBuilder setDefaultStaffDistance:sd];
	}
}	
/****************************************/
- (void)loadStaffLayout:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int i;
	char c;
	int num = -1;
	int sd = -1;
	int numArgs = [tag numArgs];	
	if (guidoPass == 1) {		
		for (i = 0; i < numArgs; i++) {
			c = [tag getArgTypeAt:i];
			if (!strcmp([tag getTagNameAt:i], "number")) {
				if (c == 's') num = atoi([tag getStringAt:i]);
				else if (c == 'i') num = [tag getIntAt:i];
				else if (c == 'f') num = (int)[tag getFloatAt:i];		
			}
			else if (!strcmp([tag getTagNameAt:i], "staffDist")) {
				if (c == 's') sd = atoi([tag getStringAt:i]);
				else if (c == 'i') sd = [tag getIntAt:i];
				else if (c == 'f') sd = (int)[tag getFloatAt:i];		
			}	
		}
		if (num > 1) [scoreBuilder setStaffDistanceAt:durPos :staffNum + (num - 1) :sd]; 
		else [scoreBuilder setStaffDistanceAt:durPos :staffNum :sd]; 
	}
}
/****************************************/
- (void)loadNewSystem:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int dy = -1;
	int dx = -1;
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum <= 0 && seqNum == -1) {
		if (pageNum == -1) {
			[scoreBuilder startNewPage:0.0];
			pageNum++;
			pageDur = 0.0;
		}
		[scoreBuilder startNewSystem:durPos];
		[self getOffsets:tag :&dx :&dy];
	}
}
/****************************************/

/****************************************/
- (void)loadBraceFormat:(GuidoTag *)tag
{
//	float durPos = [tag durPos];
	int i;
	int start = -1;
	int end = -1;
	BOOL hasBarline = NO;
	char c;
    char defaultStyle[] = "";
	char* style = defaultStyle;
	int numArgs = [tag numArgs];
	int brStyle = NO_BRACESTYLE;
	if (guidoPass == 1) {		
		for (i = 0; i < numArgs; i++) {
			c = [tag getArgTypeAt:i];
			if (!strcmp([tag getTagNameAt:i], "style")) {
				if (c == 's') style = [tag getStringAt:i];
			}
			else if (!strcmp([tag getTagNameAt:i], "start")) {
				if (c == 's') start = atoi([tag getStringAt:i]);
				else if (c == 'i') start = [tag getIntAt:i];
				else if (c == 'f') start = (int)[tag getFloatAt:i];		
			}	
			else if (!strcmp([tag getTagNameAt:i], "end")) {
				if (c == 's') end = atoi([tag getStringAt:i]);
				else if (c == 'i') end = [tag getIntAt:i];
				else if (c == 'f') end = (int)[tag getFloatAt:i];		
			}	
			else if (!strcmp([tag getTagNameAt:i], "barline")) {
				if (c == 's') {
					if (!strcmp([tag getStringAt:i], "yes")) hasBarline = YES;
				}
			}	
		}
		if (!strcmp(style, "straightBrace")) brStyle = STRAIGHT_BRACESTYLE;
		else if (!strcmp(style, "pianoBrace")) brStyle = PIANO_BRACESTYLE;
		else if (!strcmp(style, "thinBrace")) brStyle = THIN_BRACESTYLE;
		[scoreBuilder addBraceFormat:brStyle :start :end :hasBarline];
	}
}
/****************************************/
- (void)loadStaffFormat:(GuidoTag *)tag
{
//	float durPos = [tag durPos];
//	fprintf(stderr, "staffFormat at %f\n", [tag durPos]);
}
int mCounter = 0;
/****************************************/
- (void)loadMeasureFormat:(GuidoTag *)tag
{
	int i;
	char c;
	int width = -1;
	int num = -1;
	int numArgs = [tag numArgs];
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum <= 0 && seqNum == -1) {		
		for (i = 0; i < numArgs; i++) {
			c = [tag getArgTypeAt:i];
			if (!strcmp([tag getTagNameAt:i], "width")) {
				if (c == 's') width = atoi([tag getStringAt:i]);
				else if (c == 'i') width = [tag getIntAt:i];
				else if (c == 'f') width = (int)[tag getFloatAt:i];
			}
			else if (!strcmp([tag getTagNameAt:i], "number")) {
				if (c == 's') num = atoi([tag getStringAt:i]);
				else if (c == 'i') num = [tag getIntAt:i];
				else if (c == 'f') num = (int)[tag getFloatAt:i];
			}
		}
		if (width > 0 && num >= 0 && num < MAX_MEASURES) {
			measureWidthArray[gMeasureCounter++] = width;
		}
	}
}
/****************************************/
- (void)loadNoteFormat:(GuidoTag *)tag
{
	int i;
//	float durPos = [tag durPos];
	char c;
	char *string;
	int numArgs = [tag numArgs];
	currentNoteFormat.noteHead = NORMAL_HEAD;
	currentNoteFormat.size = 1.0;
	currentNoteFormat.isFilled = FILL_UNDEFINED;
	currentNoteFormat.hasParenthesis = NO;
	for (i = 0; i < numArgs; i++) {
		c = [tag getArgTypeAt:i];
		if (!strcmp([tag getTagNameAt:i], "style")) {
			if (c == 's') {
				string = [tag getStringAt:i];
				if (!strcmp(string, "diamond")) currentNoteFormat.noteHead = DIAMOND_HEAD;
				else if (!strcmp(string, "normal")) currentNoteFormat.noteHead = NORMAL_HEAD;
				else if (!strcmp(string, "none")) currentNoteFormat.noteHead = NO_HEAD;
				else if (!strcmp(string, "triangle")) currentNoteFormat.noteHead = TRIANGLE_HEAD;
				else if (!strcmp(string, "x")) currentNoteFormat.noteHead = X_HEAD;
				else if (!strcmp(string, "slash")) currentNoteFormat.noteHead = STRUM_HEAD;
				else if (!strcmp(string, "square")) currentNoteFormat.noteHead = CIRCLE_HEAD;
				else if (!strcmp(string, "circle")) currentNoteFormat.noteHead = CIRCLE_HEAD;
				else if (!strcmp(string, "inhale")) currentNoteFormat.noteHead = INHALE_HEAD;
				else if (!strcmp(string, "exhale")) currentNoteFormat.noteHead = EXHALE_HEAD;
				else if (!strcmp(string, "soliddiamond")) currentNoteFormat.noteHead = SDIAMOND_HEAD;
				else if (!strcmp(string, "opendiamond")) currentNoteFormat.noteHead = ODIAMOND_HEAD;
				else if (!strcmp(string, "arrow")) currentNoteFormat.noteHead = ARROW_HEAD;
			}
		}
		else if (!strcmp([tag getTagNameAt:i], "size")) {
			if (c == 's') currentNoteFormat.size = atoi([tag getStringAt:i]);
			else if (c == 'i') currentNoteFormat.size = (float)[tag getIntAt:i];
			else if (c == 'f') currentNoteFormat.size = [tag getFloatAt:i];		
		}
		else if (!strcmp([tag getTagNameAt:i], "filled")) {
			if (c == 's') {
				string = [tag getStringAt:i];
				if (!strcmp(string, "yes")) currentNoteFormat.isFilled = YES;
				if (!strcmp(string, "no")) currentNoteFormat.isFilled = NO;
			}
		}	
		else if (!strcmp([tag getTagNameAt:i], "bracket")) {
			if (c == 's') {
				string = [tag getStringAt:i];
				if (!strcmp(string, "yes")) currentNoteFormat.hasParenthesis = YES;
			}
		}	
	}
	if ( currentNoteFormat.isFilled == YES && currentNoteFormat.noteHead == DIAMOND_HEAD ) currentNoteFormat.noteHead = SDIAMOND_HEAD;
	if ( currentNoteFormat.isFilled == NO && currentNoteFormat.noteHead == SDIAMOND_HEAD ) currentNoteFormat.noteHead = ODIAMOND_HEAD;
	if ( currentNoteFormat.isFilled == NO && currentNoteFormat.noteHead == STRUM_HEAD ) currentNoteFormat.noteHead = OSTRUM_HEAD;
}
/****************************************/
/*
#define BARLINE 19
#define MULTBARLINE 20
#define VPBARLINE 21
#define DOTTEDBARLINE 22
#define BARLINEBRACE 23
#define DOUBLEBARLINE 24
#define THINDOUBLEBARLINE 25
#define REPEATSTART 26
#define REPEATEND 27
#define NOBARLINE 28
#define REPEATBOTH 29
*/ 
#define DEFAULT_VOLTA_LOCATION 16
/****************************************/
- (void)createVolta:(GuidoTag *)endTag :(int)number
{
	float dy = DEFAULT_VOLTA_LOCATION;
	float startDur = [endTag durPos];
	float endDur = [endTag durPos2] - 0.10;
	id theImage = [[NWGraphics alloc] init];
	[theImage setRoutineCode:LINE];
	if (number == 1) [theImage setTheLineType:FIRST_END];
	else if (number == 2)  [theImage setTheLineType:SECOND_END];
	else [theImage setTheLineType:NO_END];
	[theImage setSteps:dy];
	[theImage setSteps2:dy];
	[theImage setPasteOffset:startDur + masterBeatAdjuster];
	[theImage setDeltaBeat2:(endDur-startDur)];
	[theImage setPointSize:[SCORE currentImageSize]];
	[theImage setStaffAssoc:nil];
	[theImage setImageID:[SCORE nextID]];
	[theImage setNAScore:SCORE];
	[theImage setMeasureNum:0];
	[theImage setVoiceNum:(voiceNum < 0 ? 0 : voiceNum)];
	[theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
	[guidoList addObject:theImage];	
}
/****************************************/
 - (void)loadVolta:(GuidoTag *)tag
 {
//	float durPos = [tag durPos];
	int num = [self getBarlineNumber:tag];
	if (voiceNum == 0) {
		[self createVolta:tag :num];
	}
 }
/****************************************/

- (void)loadBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum == 0 && seqNum == -1) {
		if (durPos >= 0.0) {
			[scoreBuilder addBarline:BARLINE at:durPos];
			if (durPos == 0.0)	[scoreBuilder checkForShortMeasure:durPos];  // KAH maybe only for first measure...
		}
		else {
			NSLog(@" Barline ERROR");
		}
	}
	[self checkBeatAdjustment:tag];
}
/****************************************/
- (void)loadTickBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum == 0 && seqNum == -1) {
		[scoreBuilder addBarline:TICKBARLINE at:durPos];
		if (durPos == 0.0)	[scoreBuilder checkForShortMeasure:durPos];  // KAH maybe only for first measure...
	}
	[self checkBeatAdjustment:tag];
}
/****************************************/
- (void)loadShortBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum == 0 && seqNum == -1) {
		[scoreBuilder addBarline:TICKBARLINE at:durPos];
		if (durPos == 0.0)	[scoreBuilder checkForShortMeasure:durPos];  // KAH maybe only for first measure...
	}
	[self checkBeatAdjustment:tag];
}
/****************************************/
- (void)loadNoBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum == 0 && seqNum == -1) {
		[scoreBuilder addBarline:NOBARLINE at:durPos];
		if (durPos == 0.0)	[scoreBuilder checkForShortMeasure:durPos];  // KAH maybe only for first measure...
	}
	[self checkBeatAdjustment:tag];
}
/****************************************/
- (void)loadDottedBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum == 0 && seqNum == -1) {
		[scoreBuilder addBarline:DOTTEDBARLINE at:durPos];
		if (durPos == 0.0)	[scoreBuilder checkForShortMeasure:durPos];  // KAH maybe only for first measure...
	}
	[self checkBeatAdjustment:tag];
}
/****************************************/
- (void)loadThinDoubleBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum == 0 && seqNum == -1) {
		[scoreBuilder addBarline:THINDOUBLEBARLINE at:durPos];
		if (durPos == 0.0)	[scoreBuilder checkForShortMeasure:durPos];  // KAH maybe only for first measure...
	}
	[self checkBeatAdjustment:tag];
}
/****************************************/
- (void)loadDBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int vNum = (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum == 0 && seqNum == -1) {
		[scoreBuilder addBarline:DOUBLEBARLINE at:durPos];
		if (durPos == 0.0)	[scoreBuilder checkForShortMeasure:durPos];  // KAH maybe only for first measure...
	}	
	[self checkBeatAdjustment:tag];
}
/****************************************/
- (void)loadRBBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum == 0 && seqNum == -1) {
		[scoreBuilder addBarline:REPEATSTART at:durPos];
		[scoreBuilder checkForShortMeasure:durPos];		
	}
	[self checkBeatAdjustment:tag];
}
/****************************************/
- (void)loadREBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum == 0 && seqNum == -1) {
		[scoreBuilder addBarline:REPEATEND at:durPos];
		if (durPos == 0.0)	[scoreBuilder checkForShortMeasure:durPos];  // KAH maybe only for first measure...
	}
	[self checkBeatAdjustment:tag];
}
/****************************************/
- (void)loadRBothBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int vNum =  (currentCrossStaff > 0 ? voiceNum - (currentCrossStaff * VOICES_PER_STAFF) : voiceNum);	
	if (guidoPass == 1 && vNum == 0 && seqNum == -1) {
		[scoreBuilder addBarline:REPEATBOTH at:durPos];
		if (durPos == 0.0)	[scoreBuilder checkForShortMeasure:durPos];  // KAH maybe only for first measure...
	}
	[self checkBeatAdjustment:tag];
}
/****************************************/
float durRound(float value)
{
	return ((round(value * 100000.0))/ 100000.0);
}
/****************************************/
- (void)checkBeatAdjustment:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int i;
	char c;
	float checkPos = -1.0;
	int numArgs = [tag numArgs];
	for (i = 0; i < numArgs; i++) {
		c = [tag getArgTypeAt:i];
		if (!strcmp([tag getTagNameAt:i], "beatPos")) {
			if (c == 's') checkPos = atof([tag getStringAt:i]);
			else if (c == 'i') checkPos = (float)[tag getIntAt:i];
			else if (c == 'f') checkPos = [tag getFloatAt:i];
		}
	}
	if (checkPos == -1.0) return;
	if (checkPos != durRound(durPos + masterBeatAdjuster)) {
		masterBeatAdjuster = durRound(checkPos - durPos);
//		NSLog(@"ADDITION TO MASTER BEAT ADJUSTER CHECK %f durPos %f IS %f ", checkPos, durPos, masterBeatAdjuster);
	}
}
/****************************************/
- (int)getBarlineNumber:(GuidoTag *)tag
{
    int tagID = -1;
    char c = [tag getArgTypeAt:0];
    if (c == 'i') {
        tagID = [tag getIntAt:0];
    }
	else if (c == 's') {
		tagID = atoi([tag getStringAt:0]);
	}
	return tagID;
}
/****************************************/
- (void)addStaffUsing:(GuidoTag *)tag
{
    char c = [tag getArgTypeAt:0];
    int tagID = -1;
    float durPos = [tag durPos];
	int prevStaffNum = staffNum;
	int dy = -1;
	int dx = 0;
	if (c == 'i') {
		tagID = [tag getIntAt:0];
	}
	if (durPos == 0.0) {
		if (tagID != -1 && tagID != 0) {
			if (staffNum == tagID - 1)  voiceNum = prevVoiceNum + 1;
			else voiceNum = (tagID - 1) * VOICES_PER_SEQUENCE;
			staffNum = tagID - 1;
			if (voiceNum >= (staffNum + 1) * VOICES_PER_SEQUENCE)
				voiceNum = staffNum * VOICES_PER_SEQUENCE;  // for 4th voice
			prevVoiceNum = voiceNum;
			if (staffNum > totalNumberOfStaves) totalNumberOfStaves = staffNum;
			startingStaffNum = staffNum;
		}
		else {
			staffNum++;
			voiceNum = staffNum * VOICES_PER_SEQUENCE;
			if (staffNum > totalNumberOfStaves) totalNumberOfStaves = staffNum;
		}
		if (staffNum == prevStaffNum) voiceOnStaff = 1;
		else voiceOnStaff = 0;
	}
	[self getOffsets:tag :&dx :&dy];
}
/****************************************/
- (void)addLyricUsing:(GuidoTag *)tag
{
    id theImage;
	float dist;
	int voicesPer = [SCORE voicesPerStaff];
    char *string = [tag getStringAt:0];
    if (strlen(string)) {
		theImage = [[NWLyric alloc] init];
		[theImage setRoutineCode:LYRICS];
        [theImage setPasteOffset:[tag durPos] + masterBeatAdjuster];
        [theImage setStaffAssoc:nil];
        [theImage setImageID:[SCORE nextID]];
        [theImage setNAScore:SCORE];
        [theImage setMeasureNum:0];
        [theImage setVoiceNum:(voiceNum / voicesPer) * voicesPer];  // top voice
        [theImage setSaveStaffNum:(voiceNum / voicesPer)];
		[theImage setLyricVerse:0];   // for now only allow one verse..
		[theImage setLyricText:[NSString stringWithUTF8String:string]];
		[theImage setSteps:-4];
		[SCORE addLyric:theImage];
        [guidoList addObject:theImage];
		if (prevDash != nil) {
			dist = [theImage pasteOffset] - [prevDash pasteOffset];
			if (dist > 0.0) [prevDash setSave:dist :0.0];
			prevDash = nil;
		}
		if (string[strlen(string)-1] == '-') {
			prevDash = theImage;
		}
		if (string[strlen(string)-1] == '_') {
//			prevScore = theImage;
		}
    }
}
/****************************************/
// AT THE MOMENT WE ARE NOT LOADING THIS ANYWHERE -- WE NEED TO ASSOCIATE THIS WITH THE tuplet array....
// probably this would be a structure in a parallel list which can be used during tuplet formation 
// this data is loaded but the tuplet group may not be complete -- it may be finished or it may be starting...
/****************************************/
// for nested tuplets -- check for the nested="yes" tag and if it is present the data needs to be gathered in a nested tuplet array...

- (void)addTupletUsing:(GuidoTag *)tag
{
    int i;
	int direction = BRACKET_IS_NEUTRAL;
	int showRatio = SHOW_NETURAL;
	int hasBracket = SHOW_NETURAL;
	char *string;
	char c;
	int numArgs = [tag numArgs];
	int tuplet = 1;
	int inTimeOf = 1;
	int instance = [tag instance];
	float dy1 = 0.0;
	float dy2 = 0.0;
	TupletData *tupletData;
	for (i = 0; i < numArgs; i++) {
		c = [tag getArgTypeAt:i];
		if (!strcmp([tag getTagNameAt:i], "bracket")) {
			if (c == 's') {
				string = [tag getStringAt:i];
				if (!strcmp("on", string)) hasBracket = SHOW_YES;
				else if (!strcmp("off", string)) hasBracket = SHOW_NO;
			}
			else if (c == 'i') {
			 hasBracket = ([tag getIntAt:i] == 0 ? SHOW_NO : SHOW_YES);  // 0 or 1
			}
		}
		else if (!strcmp([tag getTagNameAt:i], "ratio")) {
			if (c == 's') {
				string = [tag getStringAt:i];
				if (!strcmp("on", string)) showRatio = SHOW_YES;
				else if (!strcmp("off", string)) showRatio = SHOW_NO;
			}
			else if (c == 'i') {
				showRatio = ([tag getIntAt:i] == 0 ? SHOW_NO : SHOW_YES);  // 0 or 1
			}
		}	
		else if (!strcmp([tag getTagNameAt:i], "position")) {
			if (c == 's') {
				string =[tag getStringAt:i];
				if (!strcmp("below", string)) direction = BRACKET_IS_BELOW;
				else if (!strcmp("above", string)) direction = BRACKET_IS_ABOVE;
			}
		}
		if (!strcmp([tag getTagNameAt:i], "format")) {
			if (c == 's') {
				string = [tag getStringAt:i];
				if (!strcmp("bracket", string)) hasBracket = SHOW_YES;
				else if (!strcmp("ratio", string)) showRatio = SHOW_YES;
			}
		}
		else if (!strcmp([tag getTagNameAt:i], "dy1")) dy1 = [self extractPosFrom:tag :i];
		else if (!strcmp([tag getTagNameAt:i], "dy2")) dy2 = [self extractPosFrom:tag :i];
		else if (i == 0 && c == 'i') inTimeOf = [tag getIntAt:i];
		else if (i == 1 && c == 'i') tuplet = [tag getIntAt:i];	
	}
	if (instance > 1) {
		currentNestedTuplet = tuplet;
		currentNestedInTimeOf = inTimeOf;	
	}
	else {
		currentTuplet = tuplet;
		currentInTimeOf = inTimeOf;
	}
	tupletData = [[TupletData alloc] initWithData: tuplet :inTimeOf :hasBracket :showRatio :direction :dy1 :dy2];
	if (instance > 1) {
		[nestedTupletDataList addObject:tupletData];
	}
	else [tupletDataList addObject:tupletData];
}

/****************************************/
- (void)addFigureBassUsing:(GuidoTag *)tag
{
#ifdef DEBUG_NA
	NSLog(@"addFigureBassUsing  not implemented yet...\n");
#endif
}
/****************************************/
/****************************************/
- (void)checkVoicesInScore
{
	ScoreView *score = SCORE;
	Measure *vm1, *vm2, *vm3;
	int i, j, count1, count2, count3;
	NSMutableArray *voices = [score voices];
	NSInteger vCount = [voices count];
	NSInteger mCount = [[voices objectAtIndex:0] count];
	for (i = 0; i < mCount; i++) {
		for (j = 0; j < vCount; j+= 3) {
			vm1 = [[voices objectAtIndex:j] objectAtIndex:i];
			vm2 = [[voices objectAtIndex:j+1] objectAtIndex:i];
			vm3 = [[voices objectAtIndex:j+2] objectAtIndex:i];
			count1 = [vm1 noteCount];
			count2 = [vm2 noteCount];
			count3 = [vm3 noteCount];
			if (count1 && !count2 && !count3) [self checkSingleVoice:vm1];
			else if (count2 && !count1 && !count3) [self checkSingleVoice:vm2];
			else if (count3 && !count1 && !count3) [self checkSingleVoice:vm3];
		}			
	}
}
/****************************************/
- (BOOL)isAnyNote:(int)rCode
{
	if (rCode >= DOUBLEWHOLENOTE && rCode <= CHORD) return YES;
	else if (rCode >= GRACEDOUBLEWHOLENOTE && rCode <= GRACECHORD) return YES;
	else if (rCode >= N_DOUBLEWHOLENOTE && rCode <= N_LONGNOTE) return YES;
	else if (rCode >= N_GRACEDOUBLEWHOLENOTE && rCode <= N_GRACECHORD) return YES;
	return NO;
}
/****************************************/
- (BOOL)isAnyRest:(int)rCode
{
	if (rCode >= DOUBLEWHOLEREST && rCode <= FOURBEATREST) return YES;
	if (rCode >= GRACEWHOLEREST && rCode <= GRACESIXTYREST) return YES;
	return NO;
}

/*******************************/
- (BOOL)isADynamic:(int)rCode
{
	if (rCode >= SFFP && rCode <= FFFPPP) return YES;
	return NO;
}
/****************************************/
- (void)checkSingleVoice:(Measure *)vm
{
	NSEnumerator *enum1 = [[vm noteList] objectEnumerator];
	id image;
	while ((image = [enum1 nextObject])) {
		if ([self isAnyNote:[image routineCode]]) {
			if (![image chord]) {
				if ([image startsTie]) {
					if ([image direction] == [image tieDirection])  [ image flipTie];

				}
			}
		}
	}
}
/****************************************/

/****************************************/
- (void)pasteGuido
{

    NSEnumerator *enum1, *enum2;
    NSMutableArray *localList, *tList;
	SlurData *slurData;
	TupletData *tupletData;
	id image;
	int i;
	NSNumber *tremNum;
    [UNDOER setUndoType:ADD_PASTE];
#ifdef GUIDO_VERBOSE
	NSLog(@"there are %d total images\n", [guidoList count]);
	NSLog(@"there are %d slurs\n", [slurList count]);
	NSLog(@"there are %d beams\n", [beamList count]);	
	for (i = 0; i < NUM_TIES; ++i) NSLog(@"there are %d ties %d", [[masterTieList objectAtIndex:i] count], i);
	NSLog(@"there are %d tuplets\n", [tupletList count]);
	NSLog(@"there are %d tupletDatas\n", [tupletDataList count]);
	NSLog(@"there are %d slurs\n", [slurList count]);
	NSLog(@"there are %d slurDatas\n", [slurDataList count]);
	NSLog(@"there are %d nestedTuplets\n", [nestedTupletList count]);
	NSLog(@"there are %d nestedTupletDatas\n", [nestedTupletDataList count]);
#endif
	if ([guidoList count]) {
		if ([controller guidoDataType] == GUIDO_MIDI) {
			[EDITOR pasteImages:guidoList];  // just paste and form the data....
		}
		else {
			
			[EDITOR exactPasteImages:guidoList]; 
			if (stemDataSet) [EDITOR resetStemsFromData:guidoList]; // use the last steps value 
			else [EDITOR resetStems:guidoList];
			for (i = 0 ; i < NUM_TIES; ++i) {
				tList = [masterTieList objectAtIndex:i];
				enum1 = [tList objectEnumerator];
				while ((localList = [enum1 nextObject])) {
					[EDITOR doForceTies:localList];
					[localList removeAllObjects];     
				}
			}
			if (guidoType == GUIDO_PASTE && [beamList count] < 2) [EDITOR beamOnBeatUsing:guidoList inScore:SCORE];		
			enum1 = [beamList objectEnumerator];	
			while ((localList = [enum1 nextObject])) {
				if ([EDITOR checkValidBeam:localList]) {
					if (stemDataSet) [EDITOR doFixedSingleBeamWith:localList];
					else [EDITOR doVariableSingleBeamWith:localList];
				}
				[localList removeAllObjects]; 
			}
			
			if ([tupletList count] < 2) [EDITOR formTupletsOnBeatUsing:guidoList];
			else {
				enum1 = [tupletList objectEnumerator];
				enum2 = [tupletDataList objectEnumerator];  
				if ([tupletList count] != [tupletDataList count]) NSLog(@"The tuplet data is not aligned properly");
				while ((localList = [enum1 nextObject])) {
					tupletData = [enum2 nextObject];
					if (tupletData) [EDITOR forceTupletData:tupletData on:localList];
				}
				enum1 = [nestedTupletList objectEnumerator];
				enum2 = [nestedTupletDataList objectEnumerator];  
				if ([nestedTupletList count] != [nestedTupletDataList count]) NSLog(@"The nested tuplet data is not aligned properly");
				while ((localList = [enum1 nextObject])) {
					tupletData = [enum2 nextObject];
					if (tupletData) [EDITOR forceNestedTupletData:tupletData on:localList];
				}
			}
			enum1 = [slurList objectEnumerator];
			enum2 = [slurDataList objectEnumerator];
			
			while ((localList = [enum1 nextObject])) {
				slurData = [enum2 nextObject];
				[EDITOR doSmartSlurWith:localList andData:slurData];
				[localList removeAllObjects];      
			}
			enum1 = [gliss1List objectEnumerator];
			while ((localList = [enum1 nextObject])) {
				[EDITOR createGlissFrom:localList];
				[localList removeAllObjects];      
			}		
			enum1 = [gliss2List objectEnumerator];
			while ((localList = [enum1 nextObject])) {
				[EDITOR createGlissFrom:localList];
				[localList removeAllObjects];      
			}	
			enum1 = [tremoloList objectEnumerator];
			enum2 = [tremoloNumberList objectEnumerator];
			
			while ((localList = [enum1 nextObject])) {
				tremNum = [enum2 nextObject];
				if (tremNum) [EDITOR createFingeredTremFrom:localList withNum:[tremNum intValue]];
				else [EDITOR createFingeredTremFrom:localList];
				[localList removeAllObjects];      
			}		
		}
	}
	enum1 = [guidoList objectEnumerator];
	while ((image = [enum1 nextObject])) {
		if ([image routineCode] == CRESC) [image calcDefaultMid];
	}
    [beamList removeAllObjects];
    [slurList removeAllObjects];
	for (i = 0; i < NUM_TIES; ++i) [[masterTieList objectAtIndex:i] removeAllObjects];
 	[tupletList removeAllObjects];
	[tupletDataList removeAllObjects];
//    [slurTagList removeAllObjects];
	[slurDataList removeAllObjects];
	[gliss1List removeAllObjects];
	[gliss2List removeAllObjects];
	[gliss3List removeAllObjects];
	[gliss4List removeAllObjects];
	[tremoloList removeAllObjects];
	[tremoloNumberList removeAllObjects];
	[nestedTupletList removeAllObjects];
	[nestedTupletDataList removeAllObjects];
	
    [EDITOR setRedrawMeasures:guidoList];
	[[controller scoreView] adjustAllLyrics];
	[self checkVoicesInScore];
	
//	if (measureWidthArray[0] != NO_MEASURE_WIDTH && measureWidthArray[1] != NO_MEASURE_WIDTH && measureWidthArray[2] != NO_MEASURE_WIDTH) {
//		[self formatSystemsUsingWidths];
//	}
//	else 
	
	[[controller formatter] formatAllPagesInScore:[controller scoreView]];
	
//	[[controller scoreView] adjustDynamicOffsets];  // just adjust all of them as they are located in the score...
	
	[[controller scoreView] adjustLineOffsets];
	[self pastePageText];
    [pageTextList removeAllObjects];
	[self parseTempoStruct];
}
/***************************************/
- (void)formatSystemsUsingWidths
{
	int mCounter = 0;
	ScoreView *score = SCORE;
	System *system = [score firstSystem];
	mCounter += [system setBarlinesFromMeasuresWidth:&(measureWidthArray[mCounter]) :mCounter];
	while ((system = [score nextSystem:system])) {
		mCounter += [system setBarlinesFromMeasuresWidth:&(measureWidthArray[mCounter]) :mCounter];
	}
}
/***************************************/
- (void)parseTempoStruct
{
	int i = 0;
	int sub = 0;
	int tempo, mNum, noteType;
	float prevBeatPos = -1.0;
	float bPos, localPos;
	tempo = tStruct[i].tempo;
	bPos = tStruct[i].bPos;
	noteType = tStruct[i].noteType;
	ScoreView *score = SCORE;
	NSMatrix *tempoMatrix = [score tempoAllOutlet];
	NSMatrix *noteMatrix = [score tempoNoteMatrix];
	if (score && tempo) {
		while (tempo && i < MAX_TEMPO_STRUCT && bPos >= prevBeatPos) {
			mNum = 0;
			localPos = [[controller editor] calcNewPosApprox:&mNum with:bPos];  
			if (i == 0) {
				[[tempoMatrix cellAtRow:i column:TEMPO_M_COL] setIntValue:1];
				[[tempoMatrix cellAtRow:i column:TEMPO_B_COL] setFloatValue:1.0];
				[[tempoMatrix cellAtRow:i column:TEMPO_T_COL] setFloatValue:tempo];
				[[noteMatrix cellAtRow:i column:0] selectItemAtIndex:noteType];				
			}
			else {
				[[tempoMatrix cellAtRow:i-sub column:TEMPO_M_COL] setIntValue:mNum + 1];
				[[tempoMatrix cellAtRow:i-sub column:TEMPO_B_COL] setFloatValue:localPos + 1.0];
				[[tempoMatrix cellAtRow:i-sub column:TEMPO_T_COL] setFloatValue:tempo];
				[[noteMatrix cellAtRow:i-sub column:0] selectItemAtIndex:noteType];				
			}
			i++;
			if (i == MAX_TEMPO_LIST) {
				tempoMatrix = [score tempoAll2Outlet];
				noteMatrix = [score tempoNote2Matrix];
				sub = MAX_TEMPO_LIST;				
			}
			else if (i == MAX_TEMPO_LIST2) {
				tempoMatrix = [score tempoAll3Outlet];
				noteMatrix = [score tempoNote3Matrix];
				sub = MAX_TEMPO_LIST2;				
			}			
			prevBeatPos = bPos;
			tempo = tStruct[i].tempo;
			bPos = tStruct[i].bPos;
			noteType = tStruct[i].noteType;
		}
		if (i > 2) [[score useTempoMap] setState:YES];
	}
}
/***************************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC GuidoConverter\n");
#endif	
}
/***************************************/

@end

