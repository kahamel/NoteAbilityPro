/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import "NWAll.h"
#import "guido.h"
#import "guidoTypes.h"
#import "naguido.h"
#import "ScoreBuilder.h"
#import "Utilities.h"
#import "TupletData.h"
/****************************************/
/****************************************/

@implementation GuidoConverter

/****************************************/
/****************************************/
#define SCORE [controller scoreView]
#define UNDOER [controller undoer]
#define CHOOSER [controller chooser]
#define EDITOR [controller editor]
#define SELF [[NSApp delegate] guidoConverter]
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
/****************************************/

//#define GUIDO_VERBOSE 0

/****************************************/

static int stepArray[SEMITONES_PER_OCTAVE] = {0,0,1,1,2,3,3,4,4,5,5,6};
static int seqNum;
static int voiceNum;
static int staffNum;
static int prevVoiceNum;
static int guidoStemDirection = BOTH;
static int guidoTremoloValue = 0;
static id	prevDash = nil;
static int guidoPass = 0;
static int totalNumberOfStaves = -1;
static float guidoMaxDur = 0.0;
static int articType = NO_ARTIC;
static int tieCounter = 0;
static int guidoType = GUIDO_FILE;
static float alterInterval;
static float lastXPos = 0.0;
static float lastYPos = 0.0;
static int lastJustify = NSLeftTextAlignment;
static GuidoPageData pageData;
static int voiceOnStaff = 0;
static float systemPos = 0.0;
static float staffPos = 0.0;
static int pageNum = -1;
static float pageDur = -1.0;
static GuidoTag *crescTag = nil;
static GuidoTag *dimTag = nil;
static GuidoTag *trillTag = nil;
static float fontSizeMultiplier = 1.0;
static NoteFormat currentNoteFormat;

#define DEF_PAGE_WIDTH 792.0
#define DEF_PAGE_HEIGHT 1062.0

/****************************************/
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
    NSString *stream = [[pboard stringForType:NSStringPboardType] retain];
	
	[stream getCharacters:(unichar *)checkBuffer range:NSMakeRange(0, 1)];
	if (checkBuffer[0] == '<') {
		[stream release];
		[[controller omConverter] initFromPasteboard:pboard];
	}
	else {
		[stream writeToFile:@"/tmp/gfile.gmn" atomically:YES];
		guidoMaxDur = 0.0;
		guidoType = GUIDO_PASTE;
		guidoPass = 3;
		[[SELF guidoList] removeAllObjects];
		na_parseGMNFileMode("/tmp/gfile.gmn", PARSE_MODE_ALL);
		[stream release];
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
	if (scoreBuilder) [scoreBuilder release];
	scoreBuilder = [[ScoreBuilder allocWithZone:[self zone]] init];
    gd_init();
	guidoType = GUIDO_FILE;
	guidoMaxDur = 0.0;
	guidoPass = 1;
	initPageData();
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
	
//	[scoreBuilder passPageData:&pageData];   // this should be done for each page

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
	
	
	
}

/****************************************/
- init
{
    [super init];
    tagList = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:GUIDO_LIST];
    guidoList = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:GUIDO_LIST];
    slurList = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:SLUR_LIST];  // two dimensional list
    beamList = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:SLUR_LIST];  // two dimensional list
    tieList = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:SLUR_LIST];  // two dimensional list
    slurTagList = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:SLUR_LIST];
	tupletList = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:SLUR_LIST];
	tupletDataList = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:SLUR_LIST];
	pageTextList = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:SLUR_LIST];
    gatherNotesForSlur = NO;
    gatherNotesForBeam = 0;
    gatherNotesForTie = 0;
	gatherNotesForTuplet = 0;	
	guidoStemDirection = BOTH;	
	scoreBuilder = [[ScoreBuilder allocWithZone:[self zone]] init];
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
	D_TREBLE_BASE, D_BASS_BASE, FRENCH_BASE, BARITONE_BASE, CALTO_BASE, CSOPRANO_BASE, BARITONE_BASE, BASSO_BASE, TREBLE_BASE, BASSUP_BASE};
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
static BOOL shouldBeTuplet(int durN, int durD)
{
    if (durD == 1 || durD == 2 || durD == 4 || durD == 8 || durD == 16
        || durD ==32 || durD == 64 || durD == 128) return NO;
    return YES;
}
/****************************************/
/** CURRENTLY EXPECT ONLY SIMPLE GROUPINGS **/
static void convertTuplet(noteData *theData, int durN, int durD)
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
    theData->tuplet = durD;
    if (durD == 2) durN = 3;
    else if (durD == 3) durN = 2;
    else if (durD < 8) durN = 4;
    else if (durD < 16) durN = 8;
    else if (durD < 32) durN = 16;
    theData->inTimeOf = durN;
}
/****************************************/
/****************************************/
void na_segmInit()
{
//	fprintf(stderr, "SEGMINIT\n");
    seqNum = -1;
    voiceNum = -1;
    staffNum = -1;		// start without a staff;
    prevVoiceNum = -1;
	tieCounter = 0;
	measureCounter = 0;
	guidoTremoloValue = 0;
	alterInterval = 0.0;
	voiceOnStaff = 0;		//incremented for each voice in a staff...
	pageNum = -1;
	pageDur = -1.0;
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
    float dur = (float)durN / durD * GUIDO_MULT;
    float bPos = (float)durPosN / durPosD * GUIDO_MULT;
    noteData theData;
    theData.duration = dur;
    if (shouldBeTuplet(durN, durD)) {
        convertTuplet(&theData,durN,durD);
    }
    else {
        theData.tuplet = 1;
        theData.inTimeOf = 1;
    }
    if (!dots) {
        if (durN == 3) { dots = 1; durN = 2; }
        if (durN == 7) { dots = 2; durN = 4; }
    }
    if (pc == GUIDO_EMPTY) return; // this is an EMPTY...
    if (pc == REST) aNote = [SELF buildRest:&theData :dots :bPos];
    else aNote = [SELF buildNote:&theData :pc :oct :acc :dots :bPos];
    if (aNote) [[SELF guidoList] addObject:aNote];
}
/****************************************/
void na_tagStart(const char* s, long int no, long int tagno, long int durPosN, long int durPosD)
{
    [SELF startTag:s :tagno :durPosN :durPosD];
}
/****************************************/
void na_tagEnd(long int tagno, long int durPosN, long int durPosD, long int beforeDurPosN, long int beforeDurPosD)
{
    [SELF endTag:tagno :durPosN :durPosD];
}
/****************************************/
void na_tagIntArg(long int n)
{
    GuidoTag *tag = [[SELF tagList] lastObject];
    if (tag) [tag setIntArg:n];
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
//    fprintf(stderr, "na_seqAppendChord(voices=%i, durN=%li,durD=%li, dots=%i, durPosN=%li,durPosD=%li)\n", voices,durN,durD,dots,durPosN,durPosD);
}
/****************************************/

/****************************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/****************************************/
- (void)startTag:(const char *)s :(int)tagID :(int)durPosN :(int)durPosD
{
    int whichTag;
    float durPos = (float)durPosN / durPosD * GUIDO_MULT;
#ifdef GUIDO_VERBOSE
	NSLog(@"start tag %s\n", s);
#endif
    GuidoTag *tag = [[GuidoTag allocWithZone:[self zone]] init];
    [tag setTag:(char *)s :tagID :durPos];
    [tagList addObject:tag];
    whichTag = [tag findTag];
    if (whichTag == GD_SLUR || whichTag == GD_SLURBEGIN) {
        [slurList addObject:[[NSMutableArray allocWithZone:[self zone]] initWithCapacity:NOTE_LIST]];
        gatherNotesForSlur = YES;
    }
    else if (whichTag == GD_SLUREND) {
		[self addSlurUsing:tag];
	}
    else if (whichTag == GD_BEAM || whichTag == GD_BEAMBEGIN) {
		if (gatherNotesForBeam == 0) 
			[beamList addObject:[[NSMutableArray allocWithZone:[self zone]] initWithCapacity:NOTE_LIST]];
        gatherNotesForBeam++;
    }
    else if (whichTag == GD_BEAMEND) {
		[self addBeamUsing:tag];
	}
    else if (whichTag == GD_TIE || whichTag == GD_TIEBEGIN) {
		if (gatherNotesForTie == 0) {
			[tieList addObject:[[NSMutableArray allocWithZone:[self zone]] initWithCapacity:NOTE_LIST]];
		}
		gatherNotesForTie++;
     }
    else if (whichTag == GD_TUPLET || whichTag == GD_TUPLETBEGIN) {
		if (gatherNotesForTuplet == 0) {
			[tupletList addObject:[[NSMutableArray allocWithZone:[self zone]] initWithCapacity:NOTE_LIST]];
		}
        gatherNotesForTuplet++;
    }
	else if (whichTag == GD_TIEEND) {
		[self addTieUsing:tag];	
	}
	else if (whichTag == GD_STEMSUP) {
		guidoStemDirection = UP;
	}
	else if (whichTag == GD_STEMSDOWN) {
		guidoStemDirection = DOWN;
	}
	else if (whichTag == GD_STEMSAUTO) {
		guidoStemDirection = BOTH;
	}
	else if (whichTag == GD_ACCENT) {
		articType = ART_ACCENT; 
	}
	else if (whichTag == GD_STACC) {
		articType = ART_DOT;
	}
	else if (whichTag == GD_MARCATO) {
		articType = ART_HAT;
	}
	else if (whichTag == GD_TENUTO) {
		articType = ART_TENUTO;
	}
	else if (whichTag == GD_STACCMO) {
		articType = ART_SPIKE;
	}
	else if (whichTag == GD_ACCENTTEN) {
		articType = ART_ACCENTTENUTO;
	}
	else if (whichTag == GD_ACCENTSTACC) {
		articType = ART_ACCENTDOT;
	}
	else if (whichTag == GD_TENSTACC) {
		articType = ART_TENUTODOT;
	}
	else if (whichTag == GD_MARCATOSTACC) {
		articType = ART_HAT;
	}
	else if (whichTag == GD_HORNOPEN || whichTag == GD_HARMONIC) {
		articType = ART_HNOPEN;
	}
	else if (whichTag == GD_HORNCLOSED) {
		articType = ART_HNOPEN;
	}
	else if (whichTag == GD_LV) {
		articType = ART_LV;
	}
	else if (whichTag == GD_ACCENTLV) {
		articType = ART_ACCLV;
	}
	else if (whichTag == GD_TENUTOLV) {
		articType = ART_TENLV;
	}
	else if (whichTag == GD_MARCATOLV) {
		articType = ART_HATLV;
	}
	else if (whichTag == GD_TREMOLO) {
		[self calcTremolo:tag];
	}
	else if (whichTag == GD_TREMOLOBEGIN) {
		[self calcTremolo:tag];
	}	
	
	else if (whichTag == GD_ALTER) {
		//		[self setAlterInterval:tag];		
	}
	else if (whichTag == GD_GRAPHICREPEAT) {
		[scoreBuilder setRepeatBegin:durPos];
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
    gatherNotesForSlur = NO;
    [slurTagList addObject:tag];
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
//	NSLog(@"gather for ties %d\n", gatherNotesForTie);
}
/****************************************/
#define DEFAULT_TITLE_STEPS 16
- (void)addTitleUsing:(GuidoTag *)tag
{
    id theImage;
	int mNum;
	float beatPos;
    NSColor *color;
    NSRect bounds;
    char *string = [tag getStringAt:0];
    if (strlen(string)) {
        bounds.origin.x = 300.0;
        bounds.origin.y = [[[SCORE pageList] objectAtIndex:0] topMargin] + (.5 * INCH);
        bounds.size.width = 200.0;
        bounds.size.height = 32.0;
        theImage = [[NWText allocWithZone:[self zone]] initTextFrame:bounds inView:[SCORE pageView]];
        [theImage setRoutineCode:TEXT];
        [theImage setImageID:[SCORE nextID]];
        [theImage setPointSize:[SCORE currentImageSize]];
        [[theImage text] setString:[NSString stringWithCString:string]];
		[theImage setAlignment:NSCenterTextAlignment];
        [theImage resetCoords];
        [theImage setStaffAssoc:nil];
        color = [controller getTextColor];
        [theImage setTextFillColor:color];
		[theImage setSteps:DEFAULT_TITLE_STEPS];
		mNum = [SCORE findMeasureFromCoords:bounds.origin.x :bounds.origin.y];
        [theImage setMeasureNum:mNum];
		beatPos = [SCORE getBeatPosFromX:bounds.origin.x inMeasure:mNum];
		[theImage setBeatPos:beatPos];
        [theImage setVoiceNum:voiceNum];
        [theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
        [theImage setNAScore:SCORE];
        [theImage setPageNum:[SCORE cPage]];
        [theImage setPageView:[SCORE pageView]];
		[theImage setFontSizeTo:24.0];
		[theImage setPasteOffset:[EDITOR calcDurFrom:0 :0.0 to:mNum :beatPos inScore:SCORE]];
        [SCORE addText:theImage];	// add the image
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
	float beatPos;
    char *string = [tag getStringAt:0];
    if (strlen(string)) {
        bounds.origin.x = 600.0;
        bounds.origin.y = [[[SCORE pageList] objectAtIndex:0] topMargin] + (.5 * INCH);
        bounds.size.width = TEXT_DEF_WIDTH;
        bounds.size.height = 24.0;
        theImage = [[NWText allocWithZone:[self zone]] initTextFrame:bounds inView:[SCORE pageView]];
        [theImage setRoutineCode:TEXT];
        [theImage setImageID:[SCORE nextID]];
        [theImage setPointSize:[SCORE currentImageSize]];
        [[theImage text] setString:[NSString stringWithCString:string]];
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
		[theImage setPasteOffset:[EDITOR calcDurFrom:0 :0.0 to:mNum :beatPos inScore:SCORE]];
		[theImage setVoiceNum:voiceNum];
        [theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
        [theImage setNAScore:SCORE];
        [theImage setPageNum:[SCORE cPage]];
        [theImage setPageView:[SCORE pageView]];
        [SCORE addText:theImage];	// add the image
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
	char *family = "Times-Roman";
	NSString *fontName;
	int face = KH_PLAIN;
	int weight = KH_PLAIN;
	float fSize = DEF_FONT_SIZE;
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
	
	if (fontSizeMultiplier > 1.0) fSize *= fontSizeMultiplier;
	if (fSize < 9.0) fSize = 9.0;  // otherwise it is just too small....
	fontName = [NSString stringWithCString:family];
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
	int i;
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
	int i;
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
	NSComparisonResult result;
	NSRange range;
	NSString *wFont;
	NSString *fontFamily = nil;
	NSFont *theFont = nil;
	int face = KH_PLAIN;
	NSString *shortName = [self removeSpaces:fontName];
	NSString *shorterName;
	NSString *shortestName;
	int length ;
	range = [fontName rangeOfString:@"BoldItalic" ];
	if (range.length != 0) {
		face = KH_BOLDITALIC;
		shortName = [self removeString:@"BoldItalic" fromString:shortName];
	}
	else {
		range = [fontName rangeOfString:@"Bold"];
		if (range.length != 0) {
			face = KH_BOLD;
			shortName = [self removeString:@"Bold" fromString:shortName];
		}
		else {
			range = [fontName rangeOfString:@"Italic"];
			if (range.length != 0) {
				face = KH_ITALIC;
				shortName = [self removeString:@"Italic" fromString:shortName];
			}
			else {
				range = [fontName rangeOfString:@"Oblique"];
				if (range.length != 0) {
					face = KH_ITALIC;
					shortName = [self removeString:@"Oblique" fromString:shortName];
				}
			}
		}
	}	length = [shortName length] / 4;
	shorterName = [shortName substringWithRange:NSMakeRange(2, [shortName length]-4)];
	shortestName = [shortName substringWithRange:NSMakeRange(length, [shortName length]-(length*2))];
	while ((wFont = [enum1 nextObject])) {
		result = [shortName compare:wFont];
		if (result == NSOrderedSame) {
			fontFamily = [[NSFont fontWithName:wFont size:fSize] familyName];
			break;
		}
		else {
			range = [wFont rangeOfString:shorterName];
			if (range.location != NSNotFound) {
				fontFamily = [[NSFont fontWithName:wFont size:fSize] familyName];
				break;
			}
		}
	}
	if (!theFont) {
		enum1 = [fontArray objectEnumerator];
		while ((wFont = [enum1 nextObject])) {
			result = [shortestName compare:wFont];
			if (result == NSOrderedSame) {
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
//		if (theFont) NSLog(@"finalFont %@", [theFont fontName]);
	}
	return theFont;
}	
/****************************************/
- (void)addTextUsing:(GuidoTag *)tag
{
    id theImage;
	int i;
	int dy = DYNAMIC_DEFAULT_STEPS;
	char c;
    NSRect bounds;
	int justify = NSLeftTextAlignment;
	int numArgs = [tag numArgs];
    float xPos = 10000.0;
    float yPos = 10000.0;
	NSString *uString = [NSString stringWithUTF8String:[tag getStringAt:0]];

	NSFont *font = [self createFont:tag];
	for (i = 0; i < numArgs; i++) {
		c = [tag getArgTypeAt:i];
		if (!strcmp([tag getTagNameAt:i], "justify")) {
			if (c == 's') {
				if (!strcmp([tag getStringAt:i], "center")) justify = NSCenterTextAlignment;
				else if (!strcmp([tag getStringAt:i], "right")) justify = NSRightTextAlignment;
			}
		}
		else if (!strcmp([tag getTagNameAt:i], "halign")) {
			if (c == 's') {
				if (!strcmp([tag getStringAt:i], "center")) justify = NSCenterTextAlignment;
				else if (!strcmp([tag getStringAt:i], "right")) justify = NSRightTextAlignment;
			}
		}
		if (!strcmp([tag getTagNameAt:i], "dy")) {
			if (c == 's') dy = atoi([tag getStringAt:i]);
			else if (c == 'i') dy = [tag getIntAt:i];
			else if (c == 'f') dy = (int)[tag getFloatAt:i];
		}		
	}
    if ([uString length]) {
        bounds.origin.y = xPos;
        bounds.origin.x = yPos;
        bounds.size.width = TEXT_DEF_WIDTH;
        bounds.size.height = [[controller textFont] pointSize];
        theImage = [[NWDimText allocWithZone:[self zone]] initTextFrame:bounds inView:[SCORE pageView]];
        [theImage setRoutineCode:DIMTEXT];
        [theImage setImageID:[SCORE nextID]];
        [theImage setPointSize:[SCORE currentImageSize]];
        [[theImage text] setString:uString];
		[theImage setAlignment:(NSTextAlignment)justify];
        [theImage resetCoords];
        [theImage setStaffAssoc:nil];
		[theImage setFont:font];
		
		[theImage setSteps:dy];
		
//		[theImage setSteps:DYNAMIC_DEFAULT_STEPS];  // for now all text appears below...
				
        [theImage setPasteOffset:[tag durPos]];
        [theImage setMeasureNum:0];
        [theImage setVoiceNum:voiceNum];
        [theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
        [theImage setNAScore:SCORE];
        [theImage setPageNum:[SCORE cPage]];
        [theImage setPageView:[SCORE pageView]];
        [SCORE addText:theImage];	// add the image
									//  [SCORE removeFromTextList:theImage]; // then remove it
        [guidoList addObject:theImage];
    }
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
			scan = [NSScanner scannerWithString:[NSString stringWithCString:aString]];			
			[scan scanUpToString:@"hs" intoString:&number];
			pos = atof([number cString]);
		}
	}
	else if (c == 'i') pos = (float)[tag getIntAt:index];
	else if (c == 'f') pos = [tag getFloatAt:index];
	return pos;
}
/****************************************/
- (void)adjustBoundsWith:(NSString *)string :(NSFont *)font :(int)justify :(NSRect *)bounds
{
	float width = [[NSApp delegate] widthOfString:font :string] + ([font pointSize] * .25);
	switch (justify) {
		case NSLeftTextAlignment:
			bounds->size.width = width;
			break;
		case NSCenterTextAlignment:			
			bounds->size.width = width;
			bounds->origin.x -= width / 2.0;
			break;
		case NSRightTextAlignment:			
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
	unsigned pageNum = 0;
	int mNum, vNum;
	PageView *pageView;
	Page *page;
	char c;
	float numBeats;
	int justify = NSLeftTextAlignment;
	int numArgs = [tag numArgs];
    float xPos = 10000.0;
    float yPos = 10000.0;
	float dx = 0.0;
	float dy = 0.0;
	float beatPos;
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
				if (!strcmp([tag getStringAt:i], "center")) justify = NSCenterTextAlignment;
				else if (!strcmp([tag getStringAt:i], "right")) justify = NSRightTextAlignment;
				else if (!strcmp([tag getStringAt:i], "left")) justify = NSLeftTextAlignment;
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
		if (pageNum < [[SCORE pageViewList] count]) {
			pageView = [[SCORE pageViewList] objectAtIndex:pageNum];
			page = [[SCORE pageList] objectAtIndex:pageNum];
			theImage = [[NWText allocWithZone:[self zone]] initTextFrame:bounds inView:pageView];
			[theImage setRoutineCode:TEXT];
			[theImage setImageID:[SCORE nextID]];
			[theImage setPointSize:[SCORE currentImageSize]];
			[[theImage text] setString:uString];
			[theImage setAlignment:(NSTextAlignment)justify];
			[theImage setFont:font];
			[theImage setPageNum:pageNum];
			[theImage setPageView:pageView];			
			[pageTextList addObject:theImage];
		}
			

- (void)pastePageText
{
	NWText *pImage;
	NSEnumerator *enum1 = [pageTextList objectEnumerator];
	bounds tRect;
	int pageNum;
	PageView *pageView;
	while ((pImage = [enum1 nextObject])) {
		tRect = [pImage bounds];
		mNum = [SCORE findMeasureFromCoords:bounds.origin.x :bounds.origin.y onPage:page];
			[theImage setCoords];
			[theImage setStaffAssoc:[SCORE closestStaffOnAnyPage:mNum :NSMidY(bounds)]];
			[theImage countSteps];
			vNum = [[theImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff];
			beatPos = [SCORE getBeatPosFromX:bounds.origin.x inMeasure:mNum onPage:page];
			if (beatPos < 0.0) beatPos = 0.0;
			numBeats = [[[SCORE mInfoList] objectAtIndex:mNum] fullBeats];
			if (beatPos >= numBeats) beatPos = numBeats - 0.25;
			[theImage setPasteOffset:[EDITOR calcDurFrom:0 :0.0 to:mNum :beatPos inScore:SCORE]];
			[theImage setStaffAssoc:nil];
			[theImage setMeasureNum:mNum];
			[theImage setVoiceNum:vNum];
			[theImage setSaveStaffNum:vNum / [SCORE voicesPerStaff]];
			[theImage setNAScore:SCORE];
			

			[SCORE addText:theImage];	// add the image
										//  [SCORE removeFromTextList:theImage]; // then remove it
			[guidoList addObject:theImage];
		}
    }
}
/****************************************/
- (NSMutableString *)removeHTMLJunk:(NSMutableString *)inString
{
	//&amp;
	NSString *find = @"&amp;";
	[inString replaceOccurrencesOfString:find withString:@"&" options:NSLiteralSearch range:NSMakeRange(0, [inString length])];
	find = @"&quot;";
	[inString replaceOccurrencesOfString:find withString:@"\"" options:NSLiteralSearch range:NSMakeRange(0, [inString length])];
	find = @"&lt;";
	[inString replaceOccurrencesOfString:find withString:@"<" options:NSLiteralSearch range:NSMakeRange(0, [inString length])];
	find = @"&gt;";
	[inString replaceOccurrencesOfString:find withString:@">" options:NSLiteralSearch range:NSMakeRange(0, [inString length])];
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
			mStr[mCounter++] = *str;
		}
		else {
			nStr[nCounter++] = *str;
		}
		str++;
	}
	mStr[mCounter] = 0;
	nStr[nCounter] = 0;
	if (!strcmp(mStr, "1/4")) strcpy(mStr, "q ");
	else if (!strcmp(mStr, "1/4.")) strcpy(mStr, "q. ");
	else if (!strcmp(mStr, "3/8")) strcpy(mStr, "q. ");
	else if (!strcmp(mStr, "1/2")) strcpy(mStr , "h ");
	else if (!strcmp(mStr, "1/2.")) strcpy(mStr , "h. ");
	else if (!strcmp(mStr, "3/4")) strcpy(mStr , "h. ");
	else if (!strcmp(mStr, "1/1")) strcpy(mStr, "w ");
	else if (!strcmp(mStr, "1/1.")) strcpy(mStr, "w. ");
	else if (!strcmp(mStr, "3/2")) strcpy(mStr, "w. ");
	else if (!strcmp(mStr, "1/8")) strcpy(mStr , "e ");
	else if (!strcmp(mStr, "1/8.")) strcpy(mStr , "e. ");
	else if (!strcmp(mStr, "3/16")) strcpy(mStr , "e. ");
	else if (!strcmp(mStr, "1/16")) strcpy(mStr , "s ");
	else if (!strcmp(mStr, "1/16.")) strcpy(mStr , "s. ");
	else if (!strcmp(mStr, "3/32")) strcpy(mStr , "s. ");
	else if (!strcmp(mStr, "h")) strcpy(mStr , "h ");
	else if (!strcmp(mStr, "q")) strcpy(mStr , "q ");
	else if (!strcmp(mStr, "q.")) strcpy(mStr , "q. ");
	else if (!strcmp(mStr, "e")) strcpy(mStr , "e ");
	else if (!strcmp(mStr, "e.")) strcpy(mStr , "e. ");
	else if (!strcmp(mStr, "s")) strcpy(mStr , "s ");
	else if (!strcmp(mStr, "s.")) strcpy(mStr , "s. ");
	else if (!strcmp(mStr, "[1/4]")) strcpy(mStr, "q ");
	else if (!strcmp(mStr, "[1/4.]")) strcpy(mStr, "q. ");
	else if (!strcmp(mStr, "[3/8]")) strcpy(mStr, "q. ");
	else if (!strcmp(mStr, "[1/2]")) strcpy(mStr , "h ");
	else if (!strcmp(mStr, "[1/2.]")) strcpy(mStr , "h. ");
	else if (!strcmp(mStr, "[3/4]")) strcpy(mStr , "h. ");
	else if (!strcmp(mStr, "[1/1]")) strcpy(mStr, "w ");
	else if (!strcmp(mStr, "[1/1.]")) strcpy(mStr, "w. ");
	else if (!strcmp(mStr, "[3/2]")) strcpy(mStr, "w. ");
	else if (!strcmp(mStr, "[1/8]")) strcpy(mStr , "e ");
	else if (!strcmp(mStr, "[1/8.]")) strcpy(mStr , "e. ");
	else if (!strcmp(mStr, "[3/16]")) strcpy(mStr , "e. ");
	else if (!strcmp(mStr, "[1/16]")) strcpy(mStr , "s ");
	else if (!strcmp(mStr, "[1/16.]")) strcpy(mStr , "s. ");
	else if (!strcmp(mStr, "[3/32]")) strcpy(mStr , "s. ");
	
}
/****************************************/
#define TEMPO_STRING_SIZE 64
#define TEMPO_TEXT_SIZE 18.0
#define MAX_TEXT_BOUNDS 10000.0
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
	int length = 0;
	musicString[0] = 0;
	numString[0] = 0;
    if (strlen(string)) {
        bounds.origin.y = xPos;
        bounds.origin.x = yPos;
        bounds.size.width = TEXT_DEF_WIDTH;
        bounds.size.height = [[controller textFont] pointSize];
        theImage = [[NWDimText allocWithZone:[self zone]] initTextFrame:bounds inView:[SCORE pageView]];
        [theImage setRoutineCode:DIMTEXT];
        [theImage setImageID:[SCORE nextID]];
        [theImage setPointSize:[SCORE currentImageSize]];
		[self parseTempo:string :(char *)musicString :(char *)numString];
		[theImage setFont:[NSFont fontWithName:@"Helvetica" size:TEMPO_TEXT_SIZE]];
		length = strlen((char *)musicString);
		strcat((char *)musicString, (char *)numString);
        [[theImage text] setString:[NSString stringWithCString:musicString]];
		if (length) [theImage changeFont:[NSFont fontWithName:@"Scriabin6" size:TEMPO_TEXT_SIZE] onRange:NSMakeRange(0, length)];
        [theImage resetCoords];
        [theImage setStaffAssoc:nil];
        color = [controller getTextColor];
        [theImage setTextFillColor:color];
        [theImage setSteps:TEMPO_DEFAULT_STEPS];
        [theImage setPasteOffset:[tag durPos]];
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
		else 	if (!strcmp([tag getTagNameAt:i], "dy")) {
			if (c == 's') *dy = atoi([tag getStringAt:i]);
			else if (c == 'f') *dy = (int)[tag getFloatAt:i];
			else if (c == 'i') *dy = [tag getIntAt:i];
		}
	}
}
/****************************************/
- (void)addDynamicUsing:(GuidoTag *)tag
{
	int dy = DYNAMIC_DEFAULT_STEPS;
	int dx = 0;
    id theImage = [[NWDynamics allocWithZone:[self zone]] init];
    int rCode = [tag getDynamicType];
	[self getOffsets:tag :&dx :&dy];
    if (rCode) {
        [theImage setRoutineCode:rCode];
        [theImage setSteps:dy];
		[theImage setXOffset:dx * ([SCORE currentImageSize] / 8.0)];
        [theImage setPasteOffset:[tag durPos]];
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
/****************************************/
- (void)addCrescUsing:(GuidoTag *)tag
{
	int dy = DYNAMIC_DEFAULT_STEPS;
	int dx = 0;
	int width = CRESC_DEFAULT_WIDTH;
    id theImage = [[NWGraphics allocWithZone:[self zone]] init];
	[self getOffsets:tag :&dx :&dy];
	[self getHeight:tag :&width];
    [theImage setRoutineCode:CRESC];
    [theImage setSteps:dy];
    [theImage setSteps2:dy + CRESC_DEFAULT_WIDTH];
    [theImage setPasteOffset:[tag durPos]];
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
    int basePitch = ((oct + GUIDO_OCT_OFFSET) * SEMITONES_PER_OCTAVE) + pc;
    int clef = [SCORE getClefForVoice:voiceNum]; /// GET THE CLEF FROM THE SB....????  CHECK THIS
    int steps = stepsFromBase(basePitch, clef);
    id theImage = [[NWNote allocWithZone:[self zone]] init];
    int nType = [CHOOSER calcNoteTypeFromData:theData];
	id aImage;
	int vNum = voiceNum - (voiceNum % [SCORE voicesPerStaff]);
    [theImage setRoutineCode:nType];
    [theImage setNADuration:theData->duration];
    [theImage setTupletValue:theData->tuplet];
    [theImage setInTimeOf:theData->inTimeOf];
    [theImage setDotted:dots];
    if (dots) [theImage recalcDuration];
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
	if (alterInterval != 0.0) {
		[theImage adjustEightTone:alterInterval];
	}
    [theImage setPasteOffset:bPos];
    [theImage setKeyNote:basePitch+acc];

    [theImage setClef:clef];		        // DEFAULT IS TREBLE
    [theImage setSteps:steps];			// set the steps using TREBLE	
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
	if (guidoTremoloValue) [theImage setTremolo:guidoTremoloValue];
	
    [theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
    if (gatherNotesForSlur) [[slurList lastObject] addObject:theImage];
    if (gatherNotesForBeam > 0) [[beamList lastObject] addObject:theImage];
    if (gatherNotesForTie > 0) [[tieList lastObject] addObject:theImage]; 
	if (gatherNotesForTuplet > 0) [[tupletList lastObject] addObject:theImage];
	if (articType != NO_ARTIC) {
		aImage = [[NWArticulation allocWithZone:[self zone]] init];
		[aImage setRoutineCode:articType];
		[aImage setNoteAssoc:theImage];
		[aImage setNAScore:[theImage score]];
		[aImage setImageID:[[theImage score] nextID]];
		[aImage setPointSize:[theImage pointSize]];
		[aImage setBeatPos:[theImage beatPos]];
		[aImage setMeasureNum:[theImage measureNum]];
		[aImage setVoiceNum:[theImage voiceNum]];
		[aImage setXOffset:0.0];
		[aImage setRelativePos:ABOVE_OR_BELOW];
		[aImage setStepsFrom:3];
		[theImage addArticulationImage:aImage];
	}	

   return theImage;
}
/****************************************/
- (id)buildRest:(noteData *)theData :(int)dots :(float)bPos
{
    id theImage = [[NWRest allocWithZone:[self zone]] init];
    int rType;
	int vNum = voiceNum - (voiceNum % [SCORE voicesPerStaff]);
    theData->measure = 0;
    rType = [CHOOSER calcRestTypeFromData:theData];
    [theImage setRoutineCode:rType];
    [theImage setNADuration:theData->duration];
    [theImage setTupletValue:theData->tuplet];
    [theImage setInTimeOf:theData->inTimeOf];
    [theImage setDotted:dots];
    if (dots) [theImage recalcDuration];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setStaffAssoc:nil];
    [theImage setImageID:[SCORE nextID]];
    [theImage setNAScore:SCORE];
    [theImage setPasteOffset:bPos];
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
    [theImage setSteps:REST_DEFAULT_STEPS];
    [theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
	if (gatherNotesForTuplet > 0) [[tupletList lastObject] addObject:theImage];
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
- (void)pasteGuido
{
    NSEnumerator *enum1, *enum2;
    NSMutableArray *localList;
	TupletData *tupletData;
    [UNDOER setUndoType:ADD_PASTE];
#ifdef GUIDO_VERBOSE
	NSLog(@"there are %d total images\n", [guidoList count]);
	NSLog(@"there are %d slurs\n", [slurList count]);
	NSLog(@"there are %d beams\n", [beamList count]);
	NSLog(@"there are %d ties\n", [tieList count]);
	NSLog(@"there are %d tuplets\n", [tupletList count]);
	NSLog(@"there are %d tupletDatas\n", [tupletDataList count]);
#endif
    if ([controller guidoDataType] == GUIDO_MIDI) {
        [EDITOR pasteImages:guidoList];  // just paste and form the data....
	}
    else {
        [EDITOR exactPasteImages:guidoList]; // exact paste the data...
		[EDITOR resetStems:guidoList];

        [EDITOR formTupletsOnBeatUsing:guidoList]; // USE THE TUPLET DATA IF IT EXISTS
   
		enum1 = [tupletList objectEnumerator];
		enum2 = [tupletDataList objectEnumerator];  // CHECK THAT THESE ARE ALIGNED....
		if ([tupletList count] != [tupletDataList count]) NSLog(@"The tuplet data is not aligned properly");
	 	else {
			while ((localList = [enum1 nextObject])) {
	 			tupletData = [enum2 nextObject];
				[EDITOR forceTupletData:tupletData on:localList];
			}
		} 
        enum1 = [slurList objectEnumerator];
        while ((localList = [enum1 nextObject])) {
            [EDITOR doSmartSlurWith:localList];
            [localList removeAllObjects];      
		}
		
		if (guidoType == GUIDO_PASTE && [beamList count] < 2) [EDITOR beamOnBeatUsing:guidoList inScore:SCORE];
				
		enum1 = [tieList objectEnumerator];
        while ((localList = [enum1 nextObject])) {
			[EDITOR doTies:localList];
            [localList removeAllObjects];     
        }

        enum1 = [beamList objectEnumerator];	
		while ((localList = [enum1 nextObject])) {
			if ([EDITOR checkValidBeam:localList]) {
				[EDITOR doSingleBeamWith:localList];
			}
            [localList removeAllObjects]; 
        }
    }
    [beamList removeAllObjects];
    [slurList removeAllObjects];
    [tieList removeAllObjects];
	[tupletList removeAllObjects];
	[tupletDataList removeAllObjects];
    [slurTagList removeAllObjects];
    [EDITOR setRedrawMeasures:guidoList];
	[self checkVoicesInScore];
	[[controller formatter] formatAllPagesInScore:[controller scoreView]];
	[[controller scoreView] adjustDynamicOffsets];  // just adjust all of them as they are located in the score...

}
/***************************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC GuidoConverter\n");
#endif	
	if (scoreBuilder) [scoreBuilder release];
	[super dealloc];
	return;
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
            case 'i': [tag setIntArg:gd_getTagArgInt(i)]; break;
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
    int index = [tagList count];
    if ([tagList count]) {
        while (index--) {
            if ([[tagList objectAtIndex:index] tagID] == tagID) {
				tag = [tagList objectAtIndex:index];
				[tagList removeObject:tag];
				[tag setDurPos2:durPos];
				if ([tag tagType] == GD_INTENS) [self addDynamicUsing:tag];
				else if ([tag tagType] == GD_CRESC) [self addCrescUsing:tag];
				else if ([tag tagType] == GD_CRESCBEGIN) [self startCresc:tag];
				else if ([tag tagType] == GD_CRESCEND) [self endCresc:tag];
				else if ([tag tagType] == GD_DIMBEGIN) [self startDim:tag];
				else if ([tag tagType] == GD_DIMEND) [self endDim:tag];
				else if ([tag tagType] == GD_SLUR) [self addSlurUsing:tag];
				else if ([tag tagType] == GD_BEAM) [self addBeamUsing:tag];
				else if ([tag tagType] == GD_TEMPO) [self addTempoUsing:tag];
				else if ([tag tagType] == GD_TITLE) [self addTitleUsing:tag];
				else if ([tag tagType] == GD_COMPOSER) [self addComposerUsing:tag];
				else if ([tag tagType] == GD_TEXT) [self addTextUsing:tag];
				else if ([tag tagType] == GD_TRILLBEGIN) [self startTrill:tag];
				else if ([tag tagType] == GD_TRILLEND) [self endTrill:tag];
				else if ([tag tagType] == GD_TRILL) [self addTrillUsing:tag];
				
				else if ([tag tagType] == GD_STAFF) [self addStaffUsing:tag];
				else if ([tag tagType] == GD_TIE) [self addTieUsing:tag];

				else if ([tag tagType] == GD_TUPLET) { 
					[self addTupletUsing:tag];
					gatherNotesForTuplet--;
				}
				else if ([tag tagType] == GD_TUPLETBEGIN) [self addTupletUsing:tag];
				else if ([tag tagType] == GD_TUPLETEND) gatherNotesForTuplet--;
				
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
				else if ([tag tagType] == GD_HORNOPEN)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_HARMONIC)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_HORNCLOSED)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_LV)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_ACCENTLV)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_TENUTOLV)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_MARCATOLV)  articType = NO_ARTIC; 
				else if ([tag tagType] == GD_TREMOLO)  guidoTremoloValue = 0; 				
				else if ([tag tagType] == GD_TREMOLOEND)  guidoTremoloValue = 0; 				
				else if ([tag tagType] == GD_PFORMAT) [self loadPageFormat:tag];
				else if ([tag tagType] == GD_DEFPAGEMARGINS) [self loadPageFormat:tag];
				else if ([tag tagType] == GD_NEWPAGE) [self loadNewPage:tag];
				else if ([tag tagType] == GD_SYSFORMAT) [self loadSysFormat:tag];
				else if ([tag tagType] == GD_NEWSYSTEM) [self loadNewSystem:tag];
				else if ([tag tagType] == GD_STFORMAT) [self loadStaffFormat:tag];
				else if ([tag tagType] == GD_ALTER) alterInterval = 0.0;
				else if ([tag tagType] == GD_ALTEREND) alterInterval = 0.0;
				else if ([tag tagType] == GD_VOLTA) [self loadVolta:tag];
				else if ([tag tagType] == GD_SYSTEMMARGINS) [self loadSystemMargins:tag];
				else if ([tag tagType] == GD_DEFSYSTEMMARGINS) [self loadDefaultSystemMargins:tag];
				else if ([tag tagType] == GD_SYSTEMMARGINS) [self loadSystemMargins:tag];
				else if ([tag tagType] == GD_DEFSTAFFLAYOUT) [self loadDefaultStaffLayout:tag];
				else if ([tag tagType] == GD_STAFFLAYOUT) [self loadStaffLayout:tag];
				else if ([tag tagType] == GD_NOTEFORMAT) [self loadNoteFormat:tag];
				if ([tag tagType] != GD_SLUR) [tag release];
				return;
            }
        }
    }
}
/****************************************/
- (void)addDynamic:(int)rCode at:(float)durPos :(int)steps
{
	id theImage = [[NWDynamics allocWithZone:[self zone]] init];
	[theImage setRoutineCode:rCode];
	[theImage setSteps:steps];
	[theImage setPasteOffset:durPos];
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
- (void)startTrill:(GuidoTag *)tag
{
	trillTag = [tag retain];
}
/****************************************/
- (void)endTrill:(GuidoTag *)tag
{
	id theImage;
	float startDur, endDur;
	int dy = TRILL_DEFAULT_STEPS;
	int dx = 0;
	if (trillTag) {
		[self getOffsets:trillTag :&dx :&dy];
//		NSLog(@"dy %d dx %d", dy,dx);
		startDur = [trillTag durPos];
		endDur = [tag durPos];
		if ([trillTag numArgs] > 0) {
//				NSLog(@"trill end arg");
		}
		if ([tag numArgs] > 0) {
//				NSLog(@"trill start arg");
		}		
		theImage = [[NWGraphics allocWithZone:[self zone]] init];
		[theImage setRoutineCode:TRILL];
		[theImage setSteps:dy];
		[theImage setSteps2:dy];
		[theImage setPasteOffset:startDur];
		[theImage setDeltaBeat2:endDur - startDur];
		[theImage setPointSize:[SCORE currentImageSize]];
		[theImage setStaffAssoc:nil];
		[theImage setImageID:[SCORE nextID]];
		[theImage setNAScore:SCORE];
		[theImage setMeasureNum:0];
		[theImage setVoiceNum:voiceNum];
		[theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
		[guidoList addObject:theImage];		
	}	
	[trillTag release];
	trillTag = nil;
}
/****************************************/
- (void)addTrillUsing:(GuidoTag *)tag
{
	int dy = TRILL_DEFAULT_STEPS;
	int dx = 0;
    id theImage = [[NWGraphics allocWithZone:[self zone]] init];
	[self getOffsets:tag :&dx :&dy];
    [theImage setRoutineCode:TRILL];
    [theImage setSteps:dy];
    [theImage setSteps2:dy];
    [theImage setPasteOffset:[tag durPos]];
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
- (void)startFermata:(GuidoTag *)tag
{
 	NSLog(@"startFermata");
}
/****************************************/
- (void)endFermata:(GuidoTag *)tag
{
 	NSLog(@"endFermata");

}
/****************************************/
- (void)startCresc:(GuidoTag *)tag
{
	crescTag = [tag retain];
}
/****************************************/
- (void)endCresc:(GuidoTag *)tag
{
	id theImage;
	float offset1 = 0.0;
	float offset2 = 0.0;
	int rCode = 0;
	float startDur, endDur;
	int dy = DYNAMIC_DEFAULT_STEPS;
	int dx = 0;
	int width = CRESC_DEFAULT_WIDTH;
 	[self getOffsets:crescTag :&dx :&dy];
	[self getHeight:crescTag :&width];
	if (crescTag) {
		startDur = [crescTag durPos];
		endDur = [tag durPos];
		if ([crescTag numArgs] > 0) {
			if ([crescTag getArgTypeAt:0] == 's') {
				rCode = [self findEmbeddedDynamic:[crescTag getStringAt:0]];
				if (rCode) {
					[self addDynamic:rCode at:startDur :dy];
					offset1 = .125 * strlen([crescTag getStringAt:0]);
				}
			}
		}
		if ([tag numArgs] > 0) {
			if ([tag getArgTypeAt:0] == 's') {
				rCode = [self findEmbeddedDynamic:[tag getStringAt:0]];
				if (rCode) {
					[self addDynamic:rCode at:endDur :dy];
					offset2 = -.125 * strlen([tag getStringAt:0]);
				}
			}
		}		
		theImage = [[NWGraphics allocWithZone:[self zone]] init];
		[theImage setRoutineCode:CRESC];
		[theImage setSteps:dy];
		[theImage setSteps2:dy + width];
		[theImage setPasteOffset:startDur + offset1];
		[theImage setDeltaBeat2:(endDur+offset2) - (startDur + offset1)];
		[theImage setPointSize:[SCORE currentImageSize]];
		[theImage setStaffAssoc:nil];
		[theImage setImageID:[SCORE nextID]];
		[theImage setNAScore:SCORE];
		[theImage setMeasureNum:0];
		[theImage setVoiceNum:voiceNum];
		[theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
		[guidoList addObject:theImage];
		
	}	
	[crescTag release];
	crescTag = nil;
}
/****************************************/
- (void)startDim:(GuidoTag *)tag
{
	dimTag = [tag retain];
}
/****************************************/
- (void)endDim:(GuidoTag *)tag
{
	id theImage;
	int rCode = 0;
	float offset1 = 0.0;
	float offset2 = 0.0;
	float startDur, endDur;
	int dy = DYNAMIC_DEFAULT_STEPS;
	int dx = 0;
	int width = CRESC_DEFAULT_WIDTH;
 	[self getOffsets:dimTag :&dx :&dy];
	[self getHeight:dimTag :&width];
	
	if (dimTag) {
		startDur = [dimTag durPos];
		endDur = [tag durPos];
		if ([dimTag numArgs] > 0) {
			if ([dimTag getArgTypeAt:0] == 's') {
				rCode = [self findEmbeddedDynamic:[dimTag getStringAt:0]];
				if (rCode) {
					[self addDynamic:rCode at:startDur :dy];
					offset1 = .125 * strlen([dimTag getStringAt:0]);
				}
			}
		}
		if ([tag numArgs] > 0) {
			if ([tag getArgTypeAt:0] == 's') {
				rCode = [self findEmbeddedDynamic:[tag getStringAt:0]];
				if (rCode) {
					[self addDynamic:rCode at:endDur :dy];
					offset2 = -.125 * strlen([tag getStringAt:0]);
				}
			}
		}		
		theImage = [[NWGraphics allocWithZone:[self zone]] init];
		[theImage setRoutineCode:CRESC];
		[theImage setSteps:dy];
		[theImage setSteps2:dy + width];
		[theImage setPasteOffset:endDur + offset2];
		[theImage setDeltaBeat2:(startDur + offset1) - (endDur + offset2)];
		[theImage setPointSize:[SCORE currentImageSize]];
		[theImage setStaffAssoc:nil];
		[theImage setImageID:[SCORE nextID]];
		[theImage setNAScore:SCORE];
		[theImage setMeasureNum:0];
		[theImage setVoiceNum:voiceNum];
		[theImage setSaveStaffNum:voiceNum / [SCORE voicesPerStaff]];
		[guidoList addObject:theImage];
		
	}	
	[dimTag release];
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
	NSArray *array;
	int i;
	num2=num3=denom2=denom3 = 0;
	if (guidoPass < 3) {
		if ([tag numArgs] > 0) {
			if ([tag getArgTypeAt:0] == 's') {
				array = [[NSString stringWithUTF8String:[tag getStringAt:0]] componentsSeparatedByString:@"+"];
				for (i = 0; i < [array count]; ++i) {
					if ([[array objectAtIndex:i] length]) {
						if (i == 0) [self scanTS:[array objectAtIndex:i] :&num1 :&denom1];
						else if (i == 1) [self scanTS:[array objectAtIndex:i] :&num2 :&denom2];
						else if (i == 2) [self scanTS:[array objectAtIndex:i] :&num3 :&denom3];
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
		[self addMeter:num1 :denom1 :num2 :denom2 :num3 :denom3 at:[tag durPos]];
	}
}
//numBeats = meterFromCode(num,denom);
//if (numBeats % 8 == 0) { numBeats /= 8; typeBeats /= 8; }
//else if (numBeats % 4 == 0) { numBeats /= 4; typeBeats /= 4; }
//else if (numBeats % 2 == 0) { numBeats /= 2; typeBeats /= 2; }
//NSLog(@"num %d denom %d numBeats %d typeBeats %d",  num, denom, numBeats, typeBeats);
/*
- (int)numerator
{
    int value = num;
    if ([check2Outlet state]) value += (num2 * TSTWO_MULT);
    if ([check3Outlet state]) value += (num3 * TSTHREE_MULT);
    return value;
}
- (int)denominator
{
    int value = denom;
    if ([check2Outlet state]) value += (denom2 * TSTWO_MULT);
    if ([check3Outlet state]) value += (denom3 * TSTHREE_MULT);
    return value;
}
*/

/**************************/
- (void)addMeter:(int)time :(int)denom :(int)time2 :(int)denom2 :(int)time3 :(int)denom3 at:(float)durPos
{
	int nValue = time;
	int dValue = denom;
    int numBeats = 32;
    int typeBeats = 32;
	if (time2 && denom2) {
		nValue += (time2 * TSTWO_MULT);
		if (denom2) dValue += (denom2 * TSTWO_MULT);
		if (time3) nValue += (time3 * TSTHREE_MULT);
		if (denom3) dValue += (denom3 * TSTHREE_MULT);
		numBeats = meterFromCode(nValue, dValue);
		if (numBeats % 8 == 0) { numBeats /= 8; typeBeats /= 8; }
		else if (numBeats % 4 == 0) { numBeats /= 4; typeBeats /= 4; }
		else if (numBeats % 2 == 0) { numBeats /= 2; typeBeats /= 2; }
		time = numBeats;
		denom = typeBeats;
		NSLog(@"encoded values are %d %d", nValue, dValue);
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
//	NSString *completeString = [NSString stringWithCString:string];
	NSArray *stringList;
	if ([completeString isEqualToString:@"C"] || [completeString isEqualToString:@"c"]) {
		*num = COMMON_CODE;
		*denom = COMMON_CODE;
	}
	else if ([completeString isEqualToString:@"C/"] || [completeString isEqualToString:@"c/"]) {
		*num = CUT_CODE;
		*denom = CUT_CODE;
	}
	else {stringList =  [completeString componentsSeparatedByString:@"/"];
		if ([stringList count] >= 2) {
			*num = atoi([[stringList objectAtIndex:0] cString]);
			*denom = atoi([[stringList objectAtIndex:1] cString]);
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
	else if (!strcmp(str, "gg2")) return TTREBLECLEF;
	else if (!strcmp(str, "f4-8")) return BASSOCTCLEF;
	else if (!strcmp(str, "perc")) return PERCCLEF;
	else if (!strcmp(str, "g2+15")) return TREBLEDOUBLECLEF;
	else if (!strcmp(str, "f4-15")) return BASSDOUBLECLEF;
	else if (!strcmp(str, "g1")) return FRENCHCLEF;
	else if (!strcmp(str, "c5")) return CBARITONECLEF;
	else if (!strcmp(str, "c2")) return CALTOCLEF;
	else if (!strcmp(str, "c1")) return CSOPRANOCLEF;
	else if (!strcmp(str, "f5")) return BARITONECLEF;
	else if (!strcmp(str, "f3")) return BASSOCLEF;
	else if (!strcmp(str, "perc2")) return PERC2CLEF;
	else if (!strcmp(str, "f4+8")) return BASSOCTUPCLEF;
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
	if (guidoPass == 1 && voiceNum <= 0) {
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
		ratio1 = pageData.pageWidth / (DEF_PAGE_WIDTH * 1.0);
		if (ratio1 > 1.0) fontSizeMultiplier = ratio1; 
		ratio1 = pageData.pageHeight / (DEF_PAGE_HEIGHT * 1.0);
		if (ratio1 > fontSizeMultiplier) fontSizeMultiplier = ratio1;
		[scoreBuilder passPageData:&pageData onPage:pNum];
	}
}
/****************************************/
- (void)loadNewPage:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	if (guidoPass == 1 && voiceNum <= 0) {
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
	float durPos = [tag durPos];
	if (guidoPass == 1 && voiceNum <= 0) {
//		fprintf(stderr, "sysFormat at %f\n", durPos);
	}
}
/****************************************/
- (void)loadDefaultSystemMargins:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int i;
	char c;
	int lm = -1;
	int rm = -1;
	int sd = -1;
	int tsd = -1;
	int numArgs = [tag numArgs];	
	if (guidoPass == 1 && voiceNum <= 0) {		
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
	if (guidoPass == 1 && voiceNum <= 0) {		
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
	float durPos = [tag durPos];
	int i;
	char c;
	int num = -1;
	int sd = -1;
	int numArgs = [tag numArgs];	
	if (guidoPass == 1 && voiceNum <= 0) {		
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
		fprintf(stderr, "defaultStaffLayout at %f %d %d \n", durPos, num, sd);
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
	if (guidoPass == 1 && voiceNum <= 0) {		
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
		[scoreBuilder setStaffDistanceAt:durPos :num :sd];
	}
}
/****************************************/
- (void)loadNewSystem:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int dy = -1;
	int dx = -1;
	if (guidoPass == 1 && voiceNum <= 0) {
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
- (void)loadStaffFormat:(GuidoTag *)tag
{
//	float durPos = [tag durPos];
//	fprintf(stderr, "staffFormat at %f\n", [tag durPos]);
}
//enum {NORMAL_HEAD,DIAMOND_HEAD,X_HEAD,NO_HEAD,SDIAMOND_HEAD,ODIAMOND_HEAD,
//CIRCLE_HEAD,TRIANGLE_HEAD,ARROW_HEAD,CSDIAMOND_HEAD,CDIAMOND_HEAD,CX_HEAD,
//INHALE_HEAD,EXHALE_HEAD,STRUM_HEAD,OSTRUM_HEAD};
//	= { "slash", "triangle", "diamond", "square", "cross", "x", "circle_x", "normal", "none" };




- (void)loadNoteFormat:(GuidoTag *)tag
{
	int i;
//	float size = 1.0;
	float durPos = [tag durPos];
	char c;
	char *string;
	fprintf(stderr, "noteFormat at %f\n", [tag durPos]);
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
	
	NSLog(@"nf %d %f %d %d\n", currentNoteFormat.noteHead, currentNoteFormat.size, currentNoteFormat.isFilled, currentNoteFormat.hasParenthesis); 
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
	id theImage = [[NWGraphics allocWithZone:[self zone]] init];
	[theImage setRoutineCode:LINE];
	if (number == 1) [theImage setTheLineType:FIRST_END];
	else if (number == 2)  [theImage setTheLineType:SECOND_END];
	else [theImage setTheLineType:NO_END];
	[theImage setSteps:dy];
	[theImage setSteps2:dy];
	[theImage setPasteOffset:startDur];
	[theImage setDeltaBeat2:(endDur-startDur)];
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
//	int num = [self getBarlineNumber:tag];
	if (guidoPass == 1 && voiceNum == 0) {
		[scoreBuilder addBarline:BARLINE at:durPos];
		[scoreBuilder checkForShortMeasure:durPos];		
	}
}
/****************************************/
- (void)loadDottedBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
//	int num = [self getBarlineNumber:tag];
	if (guidoPass == 1 && voiceNum == 0) {
		[scoreBuilder addBarline:DOTTEDBARLINE at:durPos];
		[scoreBuilder checkForShortMeasure:durPos];		
	}
}
/****************************************/
- (void)loadThinDoubleBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
//	int num = [self getBarlineNumber:tag];
	if (guidoPass == 1 && voiceNum == 0) {
		[scoreBuilder addBarline:THINDOUBLEBARLINE at:durPos];
		[scoreBuilder checkForShortMeasure:durPos];		
	}
}
/****************************************/
- (void)loadDBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int num = [self getBarlineNumber:tag];
	if (guidoPass == 1 && voiceNum == 0) {
//		NSLog(@"barline number is %d\n", num);
		[scoreBuilder addBarline:DOUBLEBARLINE at:durPos];
		[scoreBuilder checkForShortMeasure:durPos];		
	}	
}
/****************************************/
- (void)loadRBBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int num = [self getBarlineNumber:tag];
	if (guidoPass == 1 && voiceNum == 0) {
//		NSLog(@"barline number is %d\n", num);
		[scoreBuilder addBarline:REPEATSTART at:durPos];
		[scoreBuilder checkForShortMeasure:durPos];		
	}
}
/****************************************/
- (void)loadREBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int num = [self getBarlineNumber:tag];
	if (guidoPass == 1 && voiceNum == 0) {
//		NSLog(@"barline number is %d\n", num);
		[scoreBuilder addBarline:REPEATEND at:durPos];
		[scoreBuilder checkForShortMeasure:durPos];		
	}
}
/****************************************/
- (void)loadRBothBarline:(GuidoTag *)tag
{
	float durPos = [tag durPos];
	int num = [self getBarlineNumber:tag];
	if (guidoPass == 1 && voiceNum == 0) {
//		NSLog(@"barline number is %d\n", num);
		[scoreBuilder addBarline:REPEATBOTH at:durPos];
		[scoreBuilder checkForShortMeasure:durPos];		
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
		theImage = [[NWLyric allocWithZone:[self zone]] init];
		[theImage setRoutineCode:LYRICS];
        [theImage setPasteOffset:[tag durPos]];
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

- (void)addTupletUsing:(GuidoTag *)tag
{
    int i, value;
	int direction = BRACKET_IS_NEUTRAL;
	int showRatio = SHOW_NETURAL;
	int hasBracket = SHOW_NETURAL;
	char *string;
	char c;
	int numArgs = [tag numArgs];
	int tuplet = 1;
	int inTimeOf = 1;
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
	tupletData = [[TupletData allocWithZone:[self zone]] initWithData: tuplet :inTimeOf :hasBracket :showRatio :direction :dy1 :dy2];
	[tupletDataList addObject:tupletData];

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
	int vCount = [voices count];
	int mCount = [[voices objectAtIndex:0] count];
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
@end

/*
 
Still to be done....
lyrics
barline types...
 
 
*/
