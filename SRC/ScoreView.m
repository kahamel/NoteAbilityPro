/********************************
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
********************************/

#import "NWAll.h"
#ifdef NA_VERSION_3
#import "TempView.h"
#import "JumpView.h"
#import "ScoreWindow.h"
#import "RollingButtonCell.h"
#import "MeasureBeatView.h"
#import "NWImportBPF.h"
#import "ScoreBuilder.h"
#import "NWNoteWriterStaff.h"
#import "CustomKeySig.h"
#import "CustomStaff.h"
#import "NWFwdText.h"
#import "NWGFwdText.h"
#import "GFWDController.h"
#import "AntescofoConverter.h"
#import "BraceStruct.h"
#import "NWControllerData.h"
#import "PrintCanvas.h"
#import "CustomNoteHead.h"
#import "InstrumentsDataSource.h"
#import "CTStaff.h"
#import "DynamicMarker.h"
#import "MetroButtonCell.h"
#import "PointData.h"
#import "NWCypher.h"
#import "CypherView.h"
#import "NWTempoText.h"
#import "NWAncient.h"
#import "EditMenuController.h"
#endif
#ifdef SMART_SLUR
#import "NWSmartSlur.h"
#endif

#import "ToolbarView.h"
#import "PerformanceMapViewController.h"
#import "TrackViewController.h"
#import "DLSViewController.h"

// #define DEBUG_NA

#define SIDEVIEW WIDTH 350

/*******************************/

extern BOOL gChoosingInstrument;
extern int drawCounter;
extern NSColor *midiColor;
extern NSColor *qtColor;
extern NSColor *dlsColor;
extern NSColor *auColor;
extern NSColor *audioColor;
extern NSColor *networkColor;
extern NSColor *nothingColor;
extern NSColor *ltYellowColor;

static int moduleFromCode(int);

#define NUM_TRANS 9
static const char *transCom[NUM_TRANS] =
{"v", "x", "t", "s", "e", "q", "h", "w", "d"};
#define MAX_DLS_MODULES 6
/*******************************/
#define SCROLL_WIDTH 24.0
#define SCROLL_HEIGHT 30.0

#ifdef _OSX_
#define MIN_BOTTOM 60.0
#else
#define MIN_BOTTOM 6.0
#endif

#define MAX_RIGHT 736.0

#define BEAM_ARRAY_SIZE 4
#define TEXT_LIST_SIZE 4
#define DEFAULT_UNITS 120
#define CLEF_OFFSET (cBlock.ptSize / 12)
#define MAX_VOICES 8
#define IMAGE_BLOCK 100
#define ROUND_VALUE 8.0
#define CPAGE [pageList objectAtIndex:cPage]
#define CPAGEVIEW [pageViewList objectAtIndex:cPage]
#define SETUP [controller setupControl]
#define S_MEASURE -1000.0
#define E_MEASURE 1000.0
#define THIRD_POINT_OFFSET 0.25
#define NO_SOLO_STAFF -1	
#define DEF_PTSIZE 24.0
#define DEF_WIDTH 540.0
#define DEFAULT_MPS 5
#define CURSOR_WIDTH 48.0
#define CURSOR_OFFSET 60.0
#define RULERWIDTH 0.5
#define START_DELAY 0.0
#define FULL_LEDGER (cBlock.ptSize / 4)
#define HALF_LEDGER (cBlock.ptSize / 8)
#define LASTCODE -1
#define FINAL_DELAY 2.0

/*******************************/



static perfList perfArray;
static GArray gNumArray;
static int savePage;
static BOOL	dragOverview = NO;
static int systemCounter = 0;
//NSColor *bgColor = NULL;
extern NSColor *flashColor;
extern char *const paletteCom[];
/*******************************/
@implementation ScoreView
/*******************************/

@synthesize editMenuVisible, editMenu, editMenu2Visible, editMenu2;
@synthesize performanceMapPopover, trackPopover, dlsPopover, anchorButton, tempoPopover, networkPopover;

/*************************/
//+ (BOOL)supportsSecureCoding
//{
//    return YES;
//}
/*************************/
- (void)awakeFromNib
{	
	[volumeMeter setNumChannels:2];
}
/*************************/
- (void)doTimer: (NSTimer*) timer
{
	OSStatus err;
    AudioUnitParameterValue amps[4] = {0.0, 0.0, 0.0, 0.0};
	if (volumeMeter && masterMixerUnit) {
		err = AudioUnitGetParameter(masterMixerUnit, kStereoMixerParam_PostAveragePower, kAudioUnitScope_Output, 0, &amps[0]);
 		err = AudioUnitGetParameter(masterMixerUnit, kStereoMixerParam_PostPeakHoldLevel, kAudioUnitScope_Output, 0, &amps[1]);
		err = AudioUnitGetParameter(masterMixerUnit, kStereoMixerParam_PostAveragePower+1, kAudioUnitScope_Output, 0, &amps[2]);
		err = AudioUnitGetParameter(masterMixerUnit, kStereoMixerParam_PostPeakHoldLevel+1, kAudioUnitScope_Output, 0, &amps[3]);
		[volumeMeter updateMeters: amps];
	}
}
/*******************************/
- (void)startMeters
{
	masterMixerUnit = [[controller dlsController] getMasterMixer];
	if (masterMixerUnit && volumeMeter) {
		if (volumeTimer) {
			[volumeTimer invalidate];
			volumeTimer = NULL;
		}
		volumeTimer = [NSTimer scheduledTimerWithTimeInterval: 0.02 target: self selector: @selector(doTimer:) userInfo: nil repeats: YES];	
		[[NSRunLoop currentRunLoop] addTimer:volumeTimer forMode: NSModalPanelRunLoopMode];
		[[NSRunLoop currentRunLoop] addTimer:volumeTimer forMode: NSEventTrackingRunLoopMode];
	}
}
/*******************************/
- (void)stopMeters
{
	if (volumeTimer) {
		[volumeTimer invalidate];
		volumeTimer = NULL;
	}
	masterMixerUnit = NULL;
}
/*******************************/
- (void)linkAllObjects  // uses FAST ENUMERATION
{	
//    NSEnumerator *enumerator = [headerList objectEnumerator];
//    id anObject;
    voices = [mM voiceList];
    mInfoList = [mM measureInfoList];
	
#ifdef DEBUG_NA
	NSLog(@"there are %d measures\n", [[voices objectAtIndex:0] count]);
	NSLog(@"there are %d mInfos \n", [mInfoList count]);
#endif
    for (id anObject in headerList) {
//    while ((anObject = [enumerator nextObject])) {
        [anObject linkObjects:self];
    }
#ifdef DEBUG_NA
	NSLog(@"link Pages  %d", [pageList count]);
#endif
//    enumerator = [pageList objectEnumerator];
    for (id anObject in pageList) {
//    while ((anObject = [enumerator nextObject])) {
        [anObject linkObjects:self];
    }
#ifdef DEBUG_NA
	NSLog(@"link PageViews %d", [pageList count]);
#endif
//    enumerator = [pageViewList objectEnumerator];
    for (id anObject in pageViewList) {
//    while ((anObject = [enumerator nextObject])) {
        [anObject linkObjects:self];
    }
#ifdef DEBUG_NA
	NSLog(@"link measures\n");
#endif
    [mM linkObjects:self];
//    enumerator = [staffDataList objectEnumerator];
    for (id anObject in staffDataList) {
//    while ((anObject = [enumerator nextObject])) {
        [anObject linkObjects:self];
    }
#ifdef DEBUG_NA
    NSLog (@"linkNotes\n");
#endif
	
    [self linkNotesToStaves];
	
#ifdef DEBUG_NA
	NSLog (@"linkBeams\n");
#endif
	
    [self linkNotesToBeams];
	
#ifdef DEBUG_NA	
	NSLog(@"linkLyrics\n");
#endif
	
    [self linkLyrics];
#ifdef SMART_SLUR
	[self linkSlurs];
#endif
#ifdef DEBUG_NA
	NSLog (@"done Links\n");
#endif
}
/******************************/

/*******************************/
- (void)linkLyrics
{
    NSMutableArray *aVoice;
    Measure *aMeasure;
    id image;
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *vEnumerator, *nEnumerator;
    while ((aVoice = [enumerator nextObject])) {
        vEnumerator = [aVoice objectEnumerator];
        while ((aMeasure = [vEnumerator nextObject])) {
			if ([aMeasure isKindOfClass:[Measure class]]) {
				nEnumerator = [[aMeasure noteList] objectEnumerator];
				while ((image = [nEnumerator nextObject])) {
					if (isALyric([image routineCode])) {
						[image rebuildDash];
					}
				}
			}
        }
    }
}
/*******************************/
- (void)linkNotesToStaves
{
    int saveStaff, sNum;
    NSMutableArray *aVoice;
    id image, cImage;
    Measure *aMeasure;
    System *system;
	NWNoteWriterStaff *nwStaff = nil;
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *vEnumerator, *nEnumerator, *cEnumerator;
    int mCounter = 0;
    while ((aVoice = [enumerator nextObject])) {
        vEnumerator = [aVoice objectEnumerator];
        mCounter = 0;
        while ((aMeasure = [vEnumerator nextObject])) {
            system = [self existingSystemFromMeasure:mCounter++];
            if (system) {
				if ([aMeasure isKindOfClass:[Measure class]]) {
                    
					nEnumerator = [[aMeasure noteList] objectEnumerator];
					while ((image = [nEnumerator nextObject])) {
						saveStaff = [image saveStaffNum];
						if (saveStaff != NO_STAFF) {
							if (saveStaff >= 100) {
								nwStaff = [[pageList objectAtIndex:[image measureNum]] findNWStaffFrom:saveStaff];
								if (nwStaff) [image setStaffAssoc:(NWStaff *)nwStaff];
							}
							else {
								sNum = [system findStaffWithGNum:saveStaff];
								if (sNum != NO_STAFF) {
									[image setStaffAssoc:[system getStaff:sNum]];
								}
								if ([image routineCode] == SMARTSLUR) {
									if ([image nextSlur]) {
										[[image nextSlur] findStaffAssoc];
									}
								}
								if ([image routineCode] == CRESC) [image checkSecondSystem];
								if ([image routineCode] == TRILL || [image routineCode] == OCTAVA || 
									[image routineCode] == OCTAVAB || [image routineCode] == LINEHOR || [image routineCode] == EXTENDED_PEDAL) [image checkSecondSystemTrillLine];
							}
							if (isAChord([image routineCode])) {
								cEnumerator = [[image noteList] objectEnumerator];
								while ((cImage = [cEnumerator nextObject])) {
									saveStaff = [cImage saveStaffNum];
									if (saveStaff != NO_STAFF) {
										sNum = [system findStaffWithGNum:saveStaff];
										if (sNum != NO_STAFF) {
											[cImage setStaffAssoc:[system getStaff:sNum]];
										}
									}
								}
							}
						}
					}
                }
            }
        }
    }
}
/*******************************/
- (void)linkNotesToBeams
{
    NSMutableArray *aVoice;
    id aNote;
    Measure *aMeasure;
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *vEnumerator, *nEnumerator;
    while ((aVoice = [enumerator nextObject])) {
        vEnumerator = [aVoice objectEnumerator];
        while ((aMeasure = [vEnumerator nextObject])) {
			if ([aMeasure isKindOfClass:[Measure class]]) {
				nEnumerator = [[aMeasure noteList] objectEnumerator];
				while ((aNote = [nEnumerator nextObject])) {
					if (isAnyNoteOrRest([aNote routineCode])) {
						if ([aNote beam] && [aNote isFirstNote]) {
							[[aNote beam] rebuildNoteList];
							[[aNote beam] copyBeamToAll];
						}
						if ([aNote drawsTuplet]) {
							[[aNote tupletImage] rebuildNoteList];
							[[aNote tupletImage] copyTupletToAll];
						}
						if ([aNote drawsTuplet2]) {
							[[aNote tupletImage2] rebuildNoteList];
							[[aNote tupletImage2] copyTupletToAll];
						}
					}
					if (isAnyNote([aNote routineCode]) || [aNote routineCode] == CYPHER) [aNote findTies];
					if (isAnyNote([aNote routineCode])) [aNote findGlisses];
					if (isAnyNote([aNote routineCode])) [aNote findTremoloBeam];
				}
			}
		}
    }
}	
/*******************************/
/*******************************/
- (void)removeAllButtons
{
    Page *aPage;
    System *aSystem;
    NSEnumerator *sEnumerator;
    NSEnumerator *enumerator = [pageList objectEnumerator];
    while ((aPage = [enumerator nextObject])) {
        [aPage removePageButtons];
        sEnumerator = [[aPage systemList] objectEnumerator];
        while ((aSystem = [sEnumerator nextObject])) {
            [aSystem removeButtonsFromView];
        }
    }
}
/*******************************/
- (void)linkAllButtons
{
    PageView *pView;
    Page *aPage;
    System *aSystem;
    NSEnumerator *sEnumerator, *pEnumerator;
    NSEnumerator *enumerator = [pageList objectEnumerator];
    pEnumerator = [pageViewList objectEnumerator];
    while ((aPage = [enumerator nextObject])) {
        pView = [pEnumerator nextObject];
        [aPage addPageButtonsToView:pView];
        sEnumerator = [[aPage systemList] objectEnumerator];
        while ((aSystem = [sEnumerator nextObject])) {
            [aSystem addButtonsToView:pView];
        }
    }
}
/*******************************/
- (void)checkMidiBuffer
{
//    [[[controller player] midiFilter] processQueue];
}
/*---------------------------------------*/

/*******************************/
- (void)initVars
{
	int i;
    [self setWantsLayer:YES];
    [self registerForDragging];
	whichDLSStaff = 0;
	whichDLSChannel = 1;
	whichAUStaff = 0;
	whichDLSModule = 0;
	showsFirstMeasure = NO;
	autoCautionaryTimeSig = [[CONTROLLER getPreferences] autoTimeSig];
	autoCautionaryKeySig = [[CONTROLLER getPreferences] autoKeySig];
	durationsNeedUpdating = NO;
    pageScale = 1.0;
    printPageScale = 1.0;
    verseLeading = 12.0;
    beatCounter = 0.0;
    prevBeatCounter = 0.0;
    voicesPerStaff = 3;
    cMeasure = 0;
    prevMeasure = 0;
    cVoice = 0;
    cPage = 0;
    cVerse = 0;
    staffNumber = 0;
    gStaffNumber = 0;
    startPageNumber = 1;
    startMeasureNumber = 1;
    masterID = 0;
    stemDir = BOTH;
    cacheing = YES;
    printing = NO;
    autoBeamOn = YES;
    autoAdjust = YES;
    shouldDrawButtons = YES;
    isScrolling = NO;
    hasSystemDividers = NO;
    cursorOn = NO;
	tempo = 120.0;
	lastDrawCounter = 0;
    omDirty = NO;
    scoreName = [[NSString alloc] initWithFormat:@"Untitled-%d",[CONTROLLER docNumber]];
    vABar = [[VABar alloc] init];
    lyricList = [[NSMutableArray alloc] initWithCapacity:TEXT_LIST_SIZE];
    textList = [[NSMutableArray alloc] initWithCapacity:TEXT_LIST_SIZE];
    titleList = [[NSMutableArray alloc] initWithCapacity:TEXT_LIST_SIZE];
    staffDataList = [[NSMutableArray alloc] initWithCapacity:TEXT_LIST_SIZE];
    beamList = [[NSMutableArray alloc] initWithCapacity:BEAM_ARRAY_SIZE];
    tupletList = [[NSMutableArray alloc] initWithCapacity:BEAM_ARRAY_SIZE];
	mainStrings = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_STAVES];
	secondStrings = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_STAVES - 1];
	mainAbbrevStrings = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_STAVES];
	secondAbbrevStrings = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_STAVES - 1];
	tempoList = [[NSMutableArray alloc] initWithCapacity:2];
	timeList = [[NSMutableArray alloc] initWithCapacity:2];
	midiSetupArray = [[NSMutableArray alloc] initWithCapacity:40];
	contimbreList = [[NSMutableArray alloc] initWithCapacity:2];

	
#ifdef SMART_SLUR
	smartSlurList = [[NSMutableArray alloc] initWithCapacity:TEXT_LIST_SIZE];
	splitGraphicList = [[NSMutableArray alloc] initWithCapacity:TEXT_LIST_SIZE];

#endif
    bpfList = [[NSMutableArray alloc] initWithCapacity:TEXT_LIST_SIZE];
	gfwdData.nameList = [[NSMutableArray alloc] initWithCapacity:TEXT_LIST_SIZE];
	gfwdData.codeList = [[NSMutableArray alloc] initWithCapacity:TEXT_LIST_SIZE];	
 	gfwdData.typeList = [[NSMutableArray alloc] initWithCapacity:TEXT_LIST_SIZE];	
    mM = [[MeasureMaster alloc] init];
    pageViewList = [[NSMutableArray alloc] initWithCapacity:1];
    pageList = [[NSMutableArray alloc] initWithCapacity:1];
    headerList = [[NSMutableArray alloc] initWithCapacity:1];
    undoer = [[Undoer alloc] init]; // added 1.940
    [undoer setController:CONTROLLER];
    [undoer setNAScore:self];
    [vABar setNAScore:self];
    measureNumberType = [CONTROLLER mNumWhich];
    measureNumberEvery = [CONTROLLER mNumEvery];
    measureNumberPosition = [CONTROLLER mNumLocation];
    measureNumberStyle = [CONTROLLER mNumStyle];
    measureNumberDistance = [[CONTROLLER distanceOutlet] intValue];
    measureHOffset = [controller horizontalOffset];
    measureNumberAbove = YES; // NO LONGER USED
    measureNumberBelow = NO;   // NO LONGER USED;
    measureNumberCode = [CONTROLLER mNumCode];
	measureNumberFormat = [CONTROLLER measureNumberFormat];
	measureAbove1 = 0;
    measureAbove2 = 0;
    labelOffset = .25 * INCH;
    editMode = NULL_MODE;
	isNoteWriterScore = NO;
	spatialScore = NO;
    momentaryFlashMeasure = NO_FLASH_MEASURE;
    animationDuration = 0.5;
    
    
	version = 353;
    
    // KAH this was updated to 353 for version 4.014
    
	recentList = [[NSMutableArray alloc] initWithCapacity:BEAM_ARRAY_SIZE];

    
    
    
	for (i = 0 ; i < NUM_CUSTOM_HEADS; ++i) scoreHeads[i] = nil;
		
						// jumped from 154 to 180 to 190 to 191 to 192 to 193
                        // 194 == 1.931 (1.930 is bad...)
                        // 195 == 1.932 1.933 and 1.934 to 1.940
                        // 196 == 1.941
                        // 197 == 1.954
                        // 198 == 1.955
                        // 199 == 1.956
                        // 200 == 1.956
                        // 201 == 1.957
                        // 202 == 1.960
                        // 203 == 1.981
						// 204 == 2.001
						// 205 == 2.001 system lock  (changed to 207)
						// 206  == 2.004 niente crescendo
						// 207 == 2.005  new slurs
						// 208 == 2.000 && 3.000  new MIDI setup fields
						// 209 == 2.000 && 3.000  soundMessage (DLS)
						// 210 == 2.003 && 3.003 mNumber types
						// 211 == 2.004 && 3.004 perf map to 24...
						// 212 == 2.005 && 3.005 soundfiles support w/sliders
						// 213 == 2.005 && 3.005 soundfile lost flag
						// 214 == 2.006 && 3.006 include NETWORK DATA
						// 215 == 3.007  && 2.007 include extended notes
						// 216 == 3.013 & 2.013 includes manual/auto dots
						// 217 == 3.019 & 3.059 annotation text... no printing
						// 238 == 2.100  SMART SLURS....
						// 239/219 == 2.101 to 2.307 SMART CRESC...
						// 240/220 == 2.308 adding feathered beams
						// 241/221 == 2.309 customBlockExtra added...
						// 242/222 == 2.310 begin repeat barlines
						// 243 == images added to sound objects
 						// 244 == soundFontName in Score
						// 245 == remotePath array...
						// 246 == rests isHidden variable
						// 247 == notewriter additions 
						// 248 == antescofo additions
						// 249 == gliss Line types
						// 250 == antescofo data added to notes and rests
						// 251 == nested tuplets (notes and rests)
						// 252 == tuplet addition for nested tuplets
						// 253 == lock on BPF 
						// 254 == markers in BPF;
						// 255 == multi in BPF;
						// 256 == hidden measure numbers
						// 257 == new DLS methods (expanded to 6 DLS players)
						// 258 == new DLS preferences....
						// 259 == arrows on curves....
						// 260 == metronome
						// 261 == dashed staff lines
						// 262 == custom key signatures
						// 263 == bank changes
						// 264 == bpfID
						// 265 == extended tempo panel
						// 266 == shouldPlayMarkers / shouldPlayBPF
						// 267 == isSplit (BPF)
						// 268 == redesigned BPF
						// 269 == 6 level BPF supported
						// 270 == FWD and GFWD supported
						// 271 == tuplet ratio notes
						// 272 == gfwd data types stored
						// 273 == FIVOS ids  and grace note type designations....
						// 274 == spatial score setting and measurenubmer format stored here...
						// 275 == additional data for gracenote durations.
						// 276 == duration bar added to all notes...
						// 277 == FIVOS ids in rests as well
						// 278 == issues with tuplets in chords fixed...
						// 279 == gfwd notes added....
						// 280 == nested fermati / symbols
						// 281 == staff label strings
						// 282 == new staff labels in score
						// 283 == text circles
						// 284 == tremoloBeams
						// 285 == customStaves
						// 286 == dlsbank data
						// 287 == compressed data in mInfo (for multi-measure-rests)
						// 288 == Keyswitches -- command is 'a'
						// 289 == pagescale is now being saved...
						// 290 == centre point of crescendo is variable
						// 291 == tempo note values added.... 
						// 292 == note accAdjust boolean
						// 293 == time sig cut and common codes 3300 and 3400
						// 295 == tempoMultiplier in measure Info...
						// 296 == extended beams..
						// 297 == cautionary key sig and time sig in mInfo....
						// 298 == move key sig additions...
						// 299 == custom staff spacing in setup...
						// 300 == note beam flag
						// 301 == trem beam offset
						// 302 == local tempo perf and track data
						// 303 == contimbre menu item
						// 305 == first version with IPAD compatibility...
						// 306 == textTempo object supported..
						// 307 == Custom Note heads (16)
						// 308 == Custom Note heads (48)
						// 310 == scorename saved...
                        // 312 == doubleSlur added..
                        // 316 = new slur
                        // 317 printInfo extension
                        // 318 == velocity alterations for old files..
                        // 319 == freegraphics
                        // 325 == contimbre tests...
                        // 326 == contimbre ID added
                        // 327 == extended pedal
                        // 330 == extended to 80 staves
                        // 331 == trill extension
                        // 332 == freegraphic arrow
                        // 333 == pedal marking velocities...
                        // 334 == autopage lockcresc lockbeam
                        // 335 == start cypher
                        // 336 == cypher 2
                        // 337 == cypher ties
                        // 338 == cypher note size and duration bar
                        // 340 == quickscoredata saved with score...
                        // 351 - expanded custom noteheads
                        // 352 - IPAD version
                        // 353 - fix for importgraphics and noteheads

	hasPath = NO;
    whatFlag = INSERT;
    [self setDirty:YES];
	multiPageDisplay = [CONTROLLER multiPageDisplay];
	[self initSoundFontArray];
    soundFontName = @"Quicktime Music Synthesizer";
	metronomeOn = NO;
	[self initCustomKeySigs];
	for (i = 0 ; i < NEW_MAX_STAVES; ++i) {
		muteTracks[i] = NO;
		soloTracks[i] = NO;
	}
    [self.contentView setPostsBoundsChangedNotifications:YES];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(boundsDidChange:) name:NSViewBoundsDidChangeNotification object:self.contentView];
	masterMixerUnit = NULL;
}
/*******************************/
- (void)initCustomKeySigs
{
	customKeySig1 = [[CustomKeySig alloc] init];
	customKeySig2 = [[CustomKeySig alloc] init];
	customStaff1 = [[CustomStaff alloc] init];
	customStaff2 = [[CustomStaff alloc] init];
	customStaff3 = [[CustomStaff alloc] init];
	customStaff4 = [[CustomStaff alloc] init];
} 
/*******************************/
#define NAPRO_ORCH_GM 1
// this has been reworked to use set the three DLS to NAPro, Quicktime and NAPercussion
- (void)initSoundFontArray
{
//	int i;
//	int whichDefaultFont = [CONTROLLER whichDLSPlayer];
	soundFontArray = [[NSMutableArray alloc] initWithCapacity:6];
//	for (i = 0; i < MAX_DLS_MODULES; i++) {
//		if (whichDefaultFont == NAPRO_ORCH_GM)
    [soundFontArray addObject:@"/Library/Audio/Sounds/Banks/NAProGM.sf2"];
    [soundFontArray addObject:@"Quicktime Music Synthesizer"];
    [soundFontArray addObject:@"/Library/Audio/Sounds/Banks/NAPercussion.sf2"];
    [soundFontArray addObject:@"/Library/Audio/Sounds/Banks/NAProGM.sf2"];
    [soundFontArray addObject:@"Quicktime Music Synthesizer"];
    [soundFontArray addObject:@"/Library/Audio/Sounds/Banks/NAPercussion.sf2"];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)setScoreFrame:(NSRect)frameRect
{
    pageRect = NSMakeRect(frameRect.origin.x, frameRect.origin.y, frameRect.size.width, frameRect.size.height);
    docRect = NSMakeRect(frameRect.origin.x, frameRect.origin.y, frameRect.size.width, frameRect.size.height);
}
/*******************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) {
        [self initVars];
        [self setScoreFrame:frameRect];
    }
    return self;
}
/*******************************/

- (void)newDocSize:(float)width :(float)height
{
    float topInset,rightInset;
	NSRect frame;
	NSPoint location = {0.0,0.0};
    PageView *aPageView;
    Page *aPage;
    NSEnumerator *pEnumerator = [pageList objectEnumerator];
    NSEnumerator *pVEnumerator = [pageViewList objectEnumerator];
    NSRect scoreRect = NSMakeRect(0.0, 0.0, 0.0, 0.0);
    scoreRect.size.width = width;
    scoreRect.size.height = height;
    pageRect = NSMakeRect(scoreRect.origin.x, scoreRect.origin.y, scoreRect.size.width, scoreRect.size.height);
    docRect = NSMakeRect(scoreRect.origin.x, scoreRect.origin.y, scoreRect.size.width, scoreRect.size.height);
    topInset = cBlock.pageHeight - cBlock.tMargin;
    rightInset = cBlock.pageWidth - cBlock.rMargin;
    cBlock.pageWidth = width;
    cBlock.pageHeight = height;
    cBlock.tMargin = height - topInset;
    cBlock.rMargin = width - rightInset;
    [[self window] makeKeyAndOrderFront:self];
	if (multiPageDisplay) {
		frame = docRect;
		frame.size.width = docRect.size.width * [pageViewList count] * pageScale; // pageScale...
		[[self documentView] setFrame:frame];
		while ((aPageView = [pVEnumerator nextObject])) {
			[aPageView setFrameSize:NSMakeSize(docRect.size.width, docRect.size.height)];
			[aPageView setFrameOrigin:location];
			[aPageView setMultiPageStartX:location.x];
			location.x += docRect.size.width;
		}
		while ((aPage = [pEnumerator nextObject])) {
			[aPage newSize:docRect.size.width :docRect.size.height];
		}
//		[self setDocumentView:previewView];
	}
    else {
#ifdef NA_VERSION_3
		[previewView setFrameSize:NSMakeSize(docRect.size.width, docRect.size.height)];
#else
		[self setFrameSize:NSMakeSize(docRect.size.width, docRect.size.height)];
#endif
		while ((aPageView = [pVEnumerator nextObject])) {
			[aPageView setFrameSize:NSMakeSize(docRect.size.width, docRect.size.height)];
		}
		while ((aPage = [pEnumerator nextObject])) {
			[aPage newSize:docRect.size.width :docRect.size.height];
		}
//		[self setDocumentView:[pageViewList objectAtIndex:cPage]]; // CHECK THIS
	}
	[self setDocumentView];
    [self calcNewSetupValues];
}
/******************************/
- (void)calcNewSetupValues
{
	int i;
    float totalStaves,totalMargin,numLedgers,numSystemLedgers,halfLedgers;
    int sPerPage = cBlock.systemsPerPage;
    int sPerSystem = cBlock.stavesPerSystem;
    totalStaves = (sPerSystem * sPerPage) * cBlock.ptSize;
    totalMargin = cBlock.tMargin - cBlock.bMargin;
    halfLedgers = khRound(((totalMargin - totalStaves) /
                         ((sPerPage * sPerSystem) - 1)) / HALF_LEDGER);
    numSystemLedgers = numLedgers = (halfLedgers * 0.5);
    if (totalStaves + (numLedgers * (sPerSystem-1) * sPerPage * (FULL_LEDGER)) +
        ((numSystemLedgers + 0.5) * (sPerPage-1) * FULL_LEDGER) <= totalMargin)
        numSystemLedgers += 0.5;
    cBlock.systemSpacing = numSystemLedgers * FULL_LEDGER;
    cBlock.staffSpacing = numLedgers * FULL_LEDGER;
	for (i = 0; i < NEW_MAX_STAFF_SPACING; ++i) cCustomStaffSpacing[i] = numLedgers * FULL_LEDGER;
}
/******************************/
- (void)setFrameSize:(NSSize)newSize
{
    [super setFrameSize:newSize];
}
/*******************************/
- (void)update:(id)timer
{
    [self doTimedEntry];
}
/*******************************/
- (void)doTimedEntry
{
//    if ([controller receiveMidi]) [self checkMidiBuffer];
//    if ([controller midiProc] == PLAYBACK_HALTED)
//        [[controller player] startKeyboardPlayer];
}
/*******************************/
- (void)startCursor
{
//    if (!cursorOn) {
//       vARef = [NSTimer scheduledTimerWithTimeInterval:0.20 target:self selector:@selector(update:) userInfo:nil repeats:YES];
//        cursorOn = YES;
//    }
}
/*******************************/
- (void)stopCursor
{
//    if (cursorOn && [vARef isValid]) {
//        [vARef invalidate];
//        cursorOn = NO;
//    }
}
/*******************************/
- (void)setImageSize:(float)pSize
{
    currentImageSize = pSize;
}
/*******************************/
- (float)currentImageSize
{
    return currentImageSize;
}
/*******************************/
- (void)buildKeySigTypes:(int)kSig
{
    register int i;
    KeySigType *kSType;
    cBlock.keySigTypes = [[NSMutableArray alloc] init];
    for (i = 0; i < [SETUP stavesPerSystem]; i++) {
        kSType = [[KeySigType alloc] init];
        [kSType setKeySigType:kSig];
        [cBlock.keySigTypes addObject:kSType];
    }
}
/*******************************/
- (void)buildClefTypes
{
    register int i;
    ClefType *cType = nil;
    cBlock.clefTypes = [[NSMutableArray alloc] init];
    for (i = 0; i < [SETUP stavesPerSystem]; i++) {
        cType = [[ClefType alloc] init];
        [cType setClefType:[SETUP getClef:i]];
        [cBlock.clefTypes addObject:cType];
    }
}
/*******************************/
- (int)getClefForVoice:(int)vNum
{
    int sNum = vNum / voicesPerStaff;
    int clef;
    clef = [[mInfoList objectAtIndex:0] clefOn:sNum at:0.0];
    if (!clef) clef = TREBLECLEF;
    return clef;
}
/*******************************/
/*******************************/
- (void)initSetupBlockforNW
{
    register int i;
    ClefType *cType;
	KeySigType *kSType;
    cBlock.numBeats = 10;
    cBlock.typeBeats = 4;
    cBlockEncodeNum = 10;
    cBlockEncodeDenom = 4;
    cBlock.systemsPerPage = 1;
    cBlock.stavesPerSystem = 1;
    cBlock.measuresPerSystem = 1;
    cBlock.barlineType = NO_BARLINE;
    cBlock.braceType = NO_BRACE;
    cBlock.pages = [SETUP pages];
    cBlock.staffSpacing = 0;
    cBlock.systemSpacing = 0;
	for (i = 0; i < NEW_MAX_STAFF_SPACING; ++i) cCustomStaffSpacing[i] = 0;
    cBlock.tMargin = [SETUP pageHeight];
    cBlock.bMargin = 0.0;
    cBlock.lMargin = 0.0;
    cBlock.rMargin = [SETUP pageWidth];
    cBlock.pageWidth = [SETUP pageWidth];
    cBlock.pageHeight = [SETUP pageHeight];
    cBlock.ptSize = 24.0;
    cBlock.keySigTypes = [[NSMutableArray alloc] init];
	kSType = [[KeySigType alloc] init];
	[kSType setKeySigType:0];
	[cBlock.keySigTypes addObject:kSType];
    cBlock.clefTypes = [[NSMutableArray alloc] init];
	cType = [[ClefType alloc] init];
	[cType setClefType:NULLIMAGE ];
	[cBlock.clefTypes addObject:cType];
    setupFont = [controller staffFont];
    for (i = 0; i < MAX_BRACES; i++) {
        cCustomBlock.braceType[i] = NO_BRACE;
        cCustomBlock.barlineType[i] = NO_BARLINE;
    }
    for (i = 0; i < MAX_BRACEDATA; i++) {
        cCustomBlock.braceData[i] = 0;
        cCustomBlock.barlineData[i] = 0;
    }
    cCustomBlock.eachStaff = NO;
    cCustomBlock.entireSystem = NO;
    hasSystemDividers = NO;
	cCustomBlockExtra.indentFirstSystem = NO;
	cCustomBlockExtra.useAbbreviatedLabels = NO;
}
/*******************************/
/*******************************/
/*******************************/
#define DEFAULT_STAFF_SPACING (8 * 6.0)
#define DEFAULT_SYSTEM_SPACING (10 * 6.0)
#define NO_CLEF 1000
- (void) initSetupBlockFrom:(ScoreBuilder *)sb
{
	register int i;
	int sbSystemsOnPage;
	int cd;
	GuidoPageData *pageData = [sb pageData];
	ClefType *cType;
	KeySigType *kSType;
	int totalStaves = [sb totalStaves];
	int clefs[40];
	int keys[40];
	if (totalStaves <= 0) totalStaves = 2;
	for(i = 0; i < totalStaves; i++) {
		cd = [sb getFirstClefOnStaff:i];
		if (cd == NO_CLEF) {
			if (i == 0) cd = TREBLECLEF;
			else cd = clefs[i - 1];
		}
		clefs[i] = cd;
		keys[i] = [sb getFirstKeySigOnStaff:i];
	}
    
	cBlock.numBeats = [sb getFirstMeterNum];
	cBlock.typeBeats = [sb getFirstMeterDenom];
	cBlockEncodeNum = cBlock.numBeats;
	cBlockEncodeDenom = cBlock.typeBeats;
	cBlock.stavesPerSystem = totalStaves;
	sbSystemsOnPage = [sb getSystemsOnPage:0];
	if (sbSystemsOnPage > 0 && sbSystemsOnPage < 12) {
		cBlock.systemsPerPage = sbSystemsOnPage;
		cBlock.staffSpacing = DEFAULT_STAFF_SPACING;
		cBlock.systemSpacing = DEFAULT_SYSTEM_SPACING;
		cBlock.barlineType = SYSTEM_BARLINE;
		cBlock.braceType = STRAIGHT_BRACE;
	}
	else {
		if (totalStaves == 1) {		
			cBlock.systemsPerPage = 8;
			cBlock.staffSpacing = DEFAULT_STAFF_SPACING;
			cBlock.systemSpacing = DEFAULT_SYSTEM_SPACING;
			cBlock.barlineType = SYSTEM_BARLINE;
			cBlock.braceType = STRAIGHT_BRACE;
		}
		else if (totalStaves == 2) {
			cBlock.systemsPerPage = 5;
			cBlock.staffSpacing = DEFAULT_STAFF_SPACING;
			cBlock.systemSpacing = DEFAULT_SYSTEM_SPACING;
			cBlock.barlineType = SYSTEM_BARLINE;
			cBlock.braceType = PIANO_BRACE;
		}
		else if (totalStaves == 3) {
			cBlock.systemsPerPage = 4;
			cBlock.staffSpacing = DEFAULT_STAFF_SPACING;
			cBlock.systemSpacing = DEFAULT_STAFF_SPACING;
			cBlock.barlineType = VOCALPIANO_BARLINE;
			cBlock.braceType = VOCALPIANO_BRACE;
		}
		else if (totalStaves == 4) {
			cBlock.systemsPerPage = 3;
			cBlock.staffSpacing = DEFAULT_STAFF_SPACING;
			cBlock.systemSpacing = DEFAULT_STAFF_SPACING;
			cBlock.barlineType = SYSTEM_BARLINE;
			cBlock.braceType = STRAIGHT_BRACE;
		}
		else {
			cBlock.systemsPerPage = 1;
			cBlock.staffSpacing = DEFAULT_STAFF_SPACING;
			cBlock.systemSpacing = DEFAULT_SYSTEM_SPACING;
			cBlock.barlineType = SYSTEM_BARLINE;
			cBlock.braceType = STRAIGHT_BRACE;
		}
	}
	for (i = 0; i < NEW_MAX_STAFF_SPACING; ++i) cCustomStaffSpacing[i] = DEFAULT_STAFF_SPACING;
	
	if ([[sb braceArray] count] > 0) {
		[self buildCustomBracesUsingScoreBuilder:sb :totalStaves];	
	}
	else {
		cCustomBlock.braceType[0] = BRACE;
		cCustomBlock.barlineType[0] = BARLINE;
		cCustomBlock.braceData[0] = 0;
		cCustomBlock.braceData[1] = totalStaves;
		cCustomBlock.barlineData[0] = 0;
		cCustomBlock.barlineData[1] = totalStaves;
		cCustomBlock.eachStaff = NO;
		cCustomBlock.entireSystem = NO;
	}		
	cBlock.measuresPerSystem = [sb getMeasuresOnSystem:0];		
	cBlock.pages = [sb getNumberOfPages];
	cBlock.tMargin = pageData->pageHeight - pageData->tMargin;  // should add the topStaffDistance
	cBlock.bMargin = pageData->bMargin;
	cBlock.lMargin = pageData->lMargin;
	cBlock.rMargin = pageData->pageWidth - pageData->rMargin;
	cBlock.pageWidth = pageData->pageWidth;
	cBlock.pageHeight = pageData->pageHeight;
	
	cBlock.ptSize = 24.0;
	
    cBlock.keySigTypes = [[NSMutableArray alloc] init];
    for (i = 0; i < totalStaves; i++) {
        kSType = [[KeySigType alloc] init];
        [kSType setKeySigType:keys[i]];
        [cBlock.keySigTypes addObject:kSType];
    }
	cBlock.clefTypes = [[NSMutableArray alloc] init];
	for (i = 0; i < totalStaves; i++) {
		cType = [[ClefType alloc] init];
		[cType setClefType:clefs[i]];
		[cBlock.clefTypes addObject:cType];
	}
	setupFont = [controller staffFont];
	hasSystemDividers = NO;
	cCustomBlockExtra.indentFirstSystem = NO;
	cCustomBlockExtra.useAbbreviatedLabels = NO;
}
/*******************************/
- (void)buildCustomBracesUsingScoreBuilder:(ScoreBuilder *)sb :(int)totalStaves
{
	int lastBarline = 0;
	int lastBrace = 0;
	int braceCounter = 0;
	int barlineCounter = 0;
	int start = 0;
	int end = 0;
	BraceStruct *bs;
	NSEnumerator *enum1 = [[sb braceArray] objectEnumerator];
	cBlock.barlineType = CUSTOM_BARLINE;
	cBlock.braceType = CUSTOM_BRACE;	
	while ((bs = [enum1 nextObject])) {
		start = [bs startStaff] + 1;
		end = [bs endStaff] + 1;
		if (start > 0 && end > 0 && braceCounter < MAX_BRACES) {
			if ([bs braceType] != NO_BRACESTYLE) {
				if (start < lastBrace)  cCustomBlock.braceType[braceCounter] = THIN_BRACESTYLE;		
				else cCustomBlock.braceType[braceCounter] = [bs braceType];
				cCustomBlock.braceData[braceCounter * 2] = start;
				cCustomBlock.braceData[braceCounter * 2 + 1] = end;
				braceCounter++;
				if (end > lastBrace) lastBrace = end;
			}
			if ([bs hasBarline]) {
				cCustomBlock.barlineType[barlineCounter] = 0;
				cCustomBlock.barlineData[barlineCounter * 2] = start;
				cCustomBlock.barlineData[barlineCounter * 2 + 1] = end;
				barlineCounter++;
				lastBarline = [bs endStaff];
			}
			else {
				while (lastBarline <= [bs endStaff]  && barlineCounter < MAX_BARLINES) {
					lastBarline++;
					cCustomBlock.barlineType[barlineCounter] = 0;
					cCustomBlock.barlineData[barlineCounter * 2] = lastBarline;
					cCustomBlock.barlineData[barlineCounter * 2 + 1] = lastBarline;
					barlineCounter++;
				}
			}
		}
	}	
}

/*******************************/
#define MIN_MEASURES_IN_SETUP 15
static BOOL staffOnOffArray[NEW_MAX_STAVES] =
{
	YES, YES, YES, YES, YES, 
	YES, YES, YES, YES, YES, 
	YES, YES, YES, YES, YES, 
	YES, YES, YES, YES, YES, 
	YES, YES, YES, YES, YES, 
	YES, YES, YES, YES, YES, 
	YES, YES, YES, YES, YES, 
	YES, YES, YES, YES, YES,
	YES, YES, YES, YES, YES,
	YES, YES, YES, YES, YES,
	YES, YES, YES, YES, YES,
	YES, YES, YES, YES, YES,
	YES, YES, YES, YES, YES,
	YES, YES, YES, YES, YES,
	YES, YES, YES, YES, YES,
	YES, YES, YES, YES, YES
};
/*******************************/
- (void)createPagesUsing:(ScoreBuilder *)sb
{
//	SystemKeySig *keySigObj;
	int cKey, newKey;
	MeasureInfo *mInfo;
	BOOL shouldChange = NO;
	int numClefs;
	ClefPoint *cPoint;
	int finalMeasure = [sb getLastMeasure];
	int prevNum = 0;
	int prevDenom = 0;
	int num, denom, i, j, k;
	int clefArray[40];
	systemCounter = 0;
	for (i = 0; i < NEW_MAX_STAVES; ++i) {
		staffOnOffArray[i] = YES;
	}
	if (finalMeasure < MIN_MEASURES_IN_SETUP) finalMeasure = MIN_MEASURES_IN_SETUP;
	[self initSetupBlockFrom:sb];
	[mM setNAScore:self];
	[mM createVoices:(cBlock.stavesPerSystem * voicesPerStaff)]; 
	voices = [mM voiceList];
	mInfoList = [mM measureInfoList];
	[self createPagesUntilMeasure:finalMeasure using:sb];
	cKey = [sb getFirstKeySigOnStaff:0];
	for (i = 1; i < finalMeasure; i++) {
		newKey = [sb getKeySigInMeasure:i onStaff:0];
		mInfo = [mInfoList objectAtIndex:i];
		if (newKey != NO_KEY && newKey != cKey) {
			shouldChange = YES;
			cKey = newKey;
			[self buildKeySig:cKey inMeasure:i];
			[[controller formatter] makeDoubleBarlineBefore:i inScore:self];
		}
		if (shouldChange) {
			if ([[self findSystemFromMeasure:i] firstMeasure] == i) {
				[self buildKeySig:cKey inMeasure:i];
			}
			else {
				[mInfo changeKeySigType:cKey];
			}
		}
	}
	for (i = 0; i < finalMeasure; i++) {
		num = [sb getMeterNumForMeasure:i];
		denom = [sb getMeterDenomForMeasure:i];
		if (num != prevNum || denom != prevDenom) {
			[self buildTimeSigOn:i];
			prevNum = num;
			prevDenom = denom; 
		}
	}
	for (i = 0; i < finalMeasure; i++) {
		if ([sb isPartialMeasureAt:i]) {
			[[controller formatter] makePartialMeasure:i :[sb partialNumAt:i] :[sb partialDenomAt:i] :NO inScore:self];
		}
	}
	for (j = 0; j < cBlock.stavesPerSystem; j++)
		clefArray[j] = [sb getFirstClefOnStaff:j];
	for (i = 0; i < finalMeasure; i++) {
		for (j = 0; j < cBlock.stavesPerSystem; j++) {
			numClefs = [sb numberOfClefsInMeasure:i :j];
			for (k = 0; k < numClefs; k++) {
				cPoint = [sb getClefAtIndex:k onStaff:j inMeasure:i];
				if ([cPoint cType] != clefArray[j] && [cPoint cType] != NO_CLEF) {
					[self insertNewClef:[cPoint cType] :i :j :[cPoint beatPos]];
					clefArray[j] = [cPoint cType];					
				}				
			}
		}
	}
	[self setCursor];
//	[self initStaffDataWithHidden:[self findSystemFromMeasure:cMeasure]];
    [self initStaffData:[[self findSystemFromMeasure:cMeasure] staffList]];
}
/*******************************/
- (void)removeHiddenStaves
{
	NSEnumerator *enum1, *enum2;
	Page *page;
	System *system;

	enum1 = [pageList objectEnumerator];
	while ((page = [enum1 nextObject])) {
		enum2 = [[page systemList] objectEnumerator];
		while ((system = [enum2 nextObject])) [system hideStaffOnSetup:self];
	}
}	
/*******************************/
- (void)insertNewClef:(int)cType :(int)mNum :(int)staffNum :(float)beatPos
{
	int gNum = staffNum;
	int forceStart;
	NWClef *theImage = nil;	
	int endM = (int)[mInfoList count] - 1;
	float endBeat = (float)[[mInfoList lastObject] numBeats];
	beatPos = [[mInfoList objectAtIndex:mNum] beatsFromDuration:beatPos];
	if (beatPos == 0.0 && mNum > 0) {
		mNum--;
		beatPos = (float)[[mInfoList objectAtIndex:mNum] numBeats];
	}	
	forceStart = (mNum == 0 && beatPos == 0.0 ? mNum : mNum + 1);
	if (cType == TREBLECLEF)
		theImage = [[controller chooser] addClef:MOVETREBLECLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == BASSCLEF) 
		theImage = [[controller chooser] addClef:MOVEBASSCLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == ALTOCLEF) 
		theImage = [[controller chooser] addClef:MOVEALTOCLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == TENORCLEF) 
		theImage = [[controller chooser] addClef:MOVETENORCLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == SOPRANOCLEF) 
		theImage = [[controller chooser] addClef:MOVESOPRANOCLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == TTREBLECLEF) 
		theImage = [[controller chooser] addClef:MOVETTREBLECLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == BASSOCTCLEF) 
		theImage = [[controller chooser] addClef:MOVEBASSOCTCLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == PERCCLEF) 
		theImage = [[controller chooser] addClef:MOVEPERCCLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == TREBLEDOUBLECLEF) 
		theImage = [[controller chooser] addClef:MOVETREBLEDOUBLECLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == BASSDOUBLECLEF) 
		theImage = [[controller chooser] addClef:MOVEBASSDOUBLECLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == FRENCHCLEF) 
		theImage = [[controller chooser] addClef:MOVEFRENCHCLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == CBARITONECLEF) 
		theImage = [[controller chooser] addClef:MOVECBARITONECLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == CALTOCLEF) 
		theImage = [[controller chooser] addClef:MOVECALTOCLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == CSOPRANOCLEF) 
		theImage = [[controller chooser] addClef:MOVECSOPRANOCLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == BARITONECLEF) 
		theImage = [[controller chooser] addClef:MOVEBARITONECLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == BASSOCLEF) 
		theImage = [[controller chooser] addClef:MOVEBASSOCLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == PERC2CLEF) 
		theImage = [[controller chooser] addClef:MOVEPERC2CLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	else if (cType == BASSOCTUPCLEF) 
		theImage = [[controller chooser] addClef:MOVEBASSOCTUPCLEF :currentImageSize :mNum :beatPos :gNum inScore:self];
	if (theImage) {	
		[[mInfoList objectAtIndex:[theImage measureNum]] addClefPoint:[[controller chooser] realClef:[theImage routineCode]] on:gNum at:[theImage beatPos]];
		[self forceNewClef:cType :gNum from:forceStart to:endM :endBeat]; 
	}
}
/*******************************/
- (void)createPagesUntilMeasure:(int)finalMeasure using:(ScoreBuilder *)sb
{
    int i = 0;
    int mCounter = 0;
	int sCounter = 0;
	GuidoPageData *pd = nil;
    PageView *newPageView;
    Page *newPage, *aPage;
    while (mCounter < finalMeasure) {
		
        newPageView = [[PageView alloc] initWithFrame:docRect];
        [newPageView setNAScore:self];
        [newPageView setMenu:[CONTROLLER scoreMenu]];
        [newPageView setPageScale:pageScale];
        [newPageView setPageNumber:i];
        [pageViewList addObject:newPageView];
        newPage = [[Page alloc] init];
        [newPage setPageNumber:i];
        [newPage setNAScore:self];
		pd = [sb pageDataOnPage:i];
		if (pd) {
			cBlock.tMargin = [sb topStaffOnPage:i] ;
			cBlock.bMargin = pd->bMargin;
			cBlock.lMargin = pd->lMargin;
			cBlock.rMargin = cBlock.pageWidth - pd->rMargin;			
		} 
		else {
		}
		[newPage setMargins:cBlock.tMargin :cBlock.bMargin :cBlock.lMargin :cBlock.rMargin];
        [newPage setSize:cBlock.pageWidth :cBlock.pageHeight];
        [newPage createPageButtons:[pageViewList objectAtIndex:i]];
        [newPage createPageNumber];
        [newPage setHasSystemDividers:hasSystemDividers];
        [pageList addObject:newPage];
        cPage = i;
        sCounter += [self createStaves:mCounter :sCounter using:sb];
        aPage = [pageList objectAtIndex:i];
        [aPage resetBottomMargin];
        [[pageViewList objectAtIndex:i] setPageValues:0:[aPage firstMeasure]:0.0];
        mCounter = [aPage lastMeasure] + 1;
		i++;
    }
    cPage = 0;
}
/*******************************/
#define MIN_Y_VALUE 72.0
- (int)createStaves:(int)mCounter :(int)sCounter using:(ScoreBuilder *)sb
{
    int i;
	float systemDistance = -1.0;
	float origY;
	int mPerS = 0;
	int sOnP = [sb getSystemsOnPage:cPage];
    Page *aPage = [pageList objectAtIndex:cPage];
	if (sOnP == -1) sOnP = cBlock.systemsPerPage;

	float startY = [sb topStaffOnPage:cPage] - currentImageSize;  // align the margin and the top staff..
    [aPage setFirstMeasure:mCounter];
//	for (i = 0; i < sOnP && startY > MIN_Y_VALUE; i++) {
	for (i = 0; i < sOnP; i++) {
		origY = startY;
		systemDistance = [sb getSystemDistanceAboveSystem:sCounter+i+1];
		mPerS = [sb getMeasuresOnSystem:i+sCounter];
		if (mPerS == -1) mPerS = cBlock.measuresPerSystem;
		startY = [self addSystemOnPage:aPage :startY :mCounter :mPerS using:sb];
		if (systemDistance == NO_MARGIN) {
			startY += cBlock.staffSpacing;
			startY -= cBlock.systemSpacing;
		}
		else {
			startY += cBlock.staffSpacing;
			startY -= systemDistance;
		}
        mCounter += mPerS;
   }
    [aPage setLastMeasure:mCounter - 1];	
    [aPage resetMeasureRects];
	return sOnP;
}

/*******************************/
- (float)addSystemOnPage:(Page *)thePage :(float)startY :(int)mCounter :(int)numMeasures using:(ScoreBuilder *)sb
{
    System *lastSystem;
	float lMargin;
    PageView *pView;
    [thePage addSystem];
    [thePage setStartMeasure:mCounter];
    [thePage setMeasuresPer:numMeasures]; // this could be changed...
    lastSystem = [[thePage systemList] lastObject];
	[lastSystem initSystemSpine:numMeasures inScore:self];
	
    [self buildStaves:&startY :mCounter onPage:thePage using:sb];
	
    [mM addPageMeasures:numMeasures:cBlock.numBeats  // THIS IS IMPORTANT TO CREATE METERS...
					   :cBlock.typeBeats:cBlock.keySigTypes :cBlock.stavesPerSystem
                       :cBlock.clefTypes :self :mCounter :lastSystem :cBlockEncodeNum :cBlockEncodeDenom using:sb];
	
    pView = [pageViewList objectAtIndex:[thePage pageNumber]];
	[lastSystem buildSystemSpine:pView startingIn:mCounter with:cBlock.barlineType using:sb];
//  [lastSystem buildSystemSpine:cBlock.numBeats:cBlock.typeBeats
//								:cBlock.barlineType:pView];
    [lastSystem createBrace:cBlock.braceType];
    [thePage resetPageMeasures];
	if (mCounter < [mInfoList count]) {
    	[self buildExistingKeySigInMeasure:mCounter];  // GET THIS FROM THE SB AS WELL...
	}
	lMargin = [sb getLeftIndentOnSystem:systemCounter];
	systemCounter++;
	if (lMargin > 0.0) [lastSystem shiftLeftMarginBy:lMargin];
    return startY;
}
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
- (void)createNWPages
{
    [self initSetupBlockforNW];
    [mM setNAScore:self];
    [mM createVoices:(cBlock.stavesPerSystem * voicesPerStaff)];
    voices = [mM voiceList];
    mInfoList = [mM measureInfoList];
    [self createPages];
    [self buildTimeSigOn:0];
    [self setCursor];
    [self initStaffData:[[self findSystemFromMeasure:cMeasure] staffList]];
	isNoteWriterScore = YES;
}
/*******************************/
- (void)createAllPages
{
    [self initSetupBlock];
    [mM setNAScore:self];
    [mM createVoices:(cBlock.stavesPerSystem * voicesPerStaff)];
    voices = [mM voiceList];
    mInfoList = [mM measureInfoList];
    [self createPages];
	if (!spatialScore) [self buildTimeSigOn:0];
    [self setCursor];
    [self initStaffData:[[self findSystemFromMeasure:cMeasure] staffList]];
}
/*******************************/
- (void)createPagesFrom:(NSMutableArray *)mInfoCopy :(ScoreView *)oldScore
{
    int i;
    MeasureInfo *mInfo, *mInfoNew;
    NSEnumerator *mEnumerator, *mIEnumerator;
    int measureCount = 0;
    [mM setNAScore:self];
    [mM createVoices:(cBlock.stavesPerSystem * voicesPerStaff)];
    voices = [mM voiceList];
    mInfoList = [mM measureInfoList];
    while (measureCount < [mInfoCopy count]) {
        measureCount = [self addPartsPage:measureCount :mInfoCopy :oldScore];
    }
    mEnumerator = [mInfoCopy objectEnumerator];
    mIEnumerator = [mInfoList objectEnumerator];
    i = 0;
    while ((mInfo = [mEnumerator nextObject])) {
        mInfoNew = [mIEnumerator nextObject];
         if ([mInfo keySigObj] && [mInfo displayKeySig]) {
            if (![mInfoNew displayKeySig]) {
                if ([self reallyNeedsNewKeySig:mInfoCopy :i])
                    [self buildExistingKeySigInMeasure:i];
					[[mInfoNew keySigObj] setMustDraw:YES];
            }
        }
        if ([mInfo timeSig] && [mInfo displayTimeSig]) {
            [self buildTimeSigOn:i];
        }
        i++;
    }
    [self setCursor];
    cMeasure = 0;
    cPage = 0;
    [self initStaffData:[[self findSystemFromMeasure:cMeasure] staffList]];
}
/***************************/
- (void)createMorePagesFrom:(NSMutableArray *)mInfoMaster :(NSMutableArray *)scoreMaster
{
    register int i;
    MeasureInfo *mInfo, *mInfoNew;
    NSEnumerator *mEnumerator, *mIEnumerator;
    int measureCount = 0;
    [mM setNAScore:self];
    [mM createVoices:(cBlock.stavesPerSystem * voicesPerStaff)];
    voices = [mM voiceList];
    mInfoList = [mM measureInfoList];
    while (measureCount < [mInfoMaster count]) {
        measureCount = [self addPartsPageMultiple:measureCount :mInfoMaster
                                                                      :scoreMaster];
    }
    mEnumerator = [mInfoMaster objectEnumerator];
    mIEnumerator = [mInfoList objectEnumerator];
    i = 0;
    while ((mInfo = [mEnumerator nextObject])) {
        mInfoNew = [mIEnumerator nextObject];
        if ([mInfo keySigObj] && [mInfo displayKeySig]) {
            if (![mInfoNew displayKeySig]) {
                if ([self reallyNeedsNewKeySig:mInfoMaster :i]) {
                    [self buildExistingKeySigInMeasure:i];
					[[mInfoNew keySigObj] setMustDraw:YES];
				}
            }
        }
        if ([mInfo timeSig] && [mInfo displayTimeSig]) {
            [self buildTimeSigOn:i];
        }
        i++;
    }
    [self setCursor];
    cMeasure = 0;
    cPage = 0;
    [self initStaffData:[[self findSystemFromMeasure:cMeasure] staffList]];
}
/*******************************/
- (BOOL) reallyNeedsNewKeySig:(NSMutableArray *)mInfoCopy :(int)mNum
{
    register int i;
    int gNum;
    if (mNum == 0) return YES;
    for (i = 0; i < cBlock.stavesPerSystem; i++) {
        gNum = gNumArray[i];
        if ([[mInfoCopy objectAtIndex:mNum] keySigOn:gNum] !=
            [[mInfoCopy objectAtIndex:mNum -1] keySigOn:gNum]) return YES;
    }
    return NO;
}
/*******************************/
- (int)addPartsPageMultiple:(int)startMeasure :(NSMutableArray *)mInfoCopy :(NSMutableArray *)scoreList
{
    Page *newPage;
    PageView *newPageView;
    int pNum = (int)[pageViewList count];
    newPageView = [[PageView alloc] initWithFrame:docRect];
    [newPageView setNAScore:self];
#ifdef NA_VERSION_3
    [newPageView setMenu:[CONTROLLER scoreMenu]];
#endif
    [newPageView setPageScale:pageScale];
    [newPageView setPageNumber:pNum];
    [pageViewList addObject:newPageView];
    newPage = [[Page alloc] init];
    [newPage setPageNumber:pNum];
    [newPage setNAScore:self];

    [newPage setMargins:cBlock.tMargin :cBlock.bMargin
                                            :cBlock.lMargin :cBlock.rMargin];
    [newPage setSize:cBlock.pageWidth :cBlock.pageHeight];
    [newPage createPageButtons:[pageViewList objectAtIndex:pNum]];
    [newPage createPageNumber];
    [newPage setHasSystemDividers:hasSystemDividers];
    [pageList addObject:newPage];
    cPage = pNum;
    [self createPartsStavesMultiple:startMeasure :mInfoCopy :scoreList];
    [[pageList objectAtIndex:pNum] resetBottomMargin];
    [[pageViewList objectAtIndex:pNum] setPageValues:0:[CPAGE firstMeasure]:0.0];
    startMeasure = [CPAGE lastMeasure] + 1;
    return startMeasure;
}
/*******************************/
- (void)createPartsStavesMultiple:(int)mCounter :(NSMutableArray *)mInfoCopy :(NSMutableArray *)scoreList
{
    int addMeasures;
    int countSystems = 0;
    float startY = cBlock.tMargin - cBlock.ptSize;
    [CPAGE setFirstMeasure:mCounter];
    while (mCounter < [mInfoCopy count] && countSystems < cBlock.systemsPerPage) {
        addMeasures = [self calcLineDensityMult:mCounter :mInfoCopy :scoreList];
        startY = [self addSystemToPart:CPAGE :startY :mCounter :addMeasures
                                                           :mInfoCopy];
        mCounter += addMeasures;
        countSystems++;
		startY += cCustomStaffSpacing[0];
		// startY += cBlock.staffSpacing;
        startY -= cBlock.systemSpacing;
    }
    [CPAGE setLastMeasure:mCounter - 1];
    [CPAGE resetMeasureRects];
}
/*******************************/
- (int)calcLineDensityMult:(int)sMeasure :(NSMutableArray *)mInfoCopy :(NSMutableArray *)scoreList
{
    id whichScore = nil;
    register int i;
	BOOL willCompress = [(NSButton *)[controller exCompressRestsOutlet] state];
	int numNotes;
    int density = 0;
    int addMeasures = 0;
    int numStaves = cBlock.stavesPerSystem;
    int maxDensity = (int)([controller exDensity] * (DEF_PTSIZE / cBlock.ptSize)
                           * ((cBlock.rMargin - cBlock.lMargin) / DEF_WIDTH));
    int mStart = 0;
    int scoreNum = 0;
	
    for (i = 0; i < [scoreList count]; i++) {
        if (sMeasure < mStart + [[[scoreList objectAtIndex:i] mInfoList] count]) {
            whichScore = [scoreList objectAtIndex:i];
            break;
        }
        mStart += [[[scoreList objectAtIndex:i] mInfoList] count];
        scoreNum++;
    }
    while (density < maxDensity && sMeasure < [mInfoCopy count]) {
		numNotes = [controller countImagesInMeasure:sMeasure-mStart :numStaves  in:whichScore :willCompress];
        density += numNotes;
		
		
        sMeasure++;
        addMeasures++;
        if (sMeasure >= mStart + [[whichScore mInfoList] count]) {
            if (scoreNum < [scoreList count] - 1) { 
                mStart += [[whichScore mInfoList] count];
                scoreNum++;
                whichScore = [scoreList objectAtIndex:scoreNum];
            }
        }
    }
	
    if (sMeasure == [mInfoCopy count] && density < maxDensity) return addMeasures;
    if (addMeasures < 2) addMeasures = 2;
    if (sMeasure == [mInfoCopy count] && density < maxDensity) return addMeasures;
    else return addMeasures - 1;
}

/*******************************/
- (int)addPartsPage:(int)startMeasure :(NSMutableArray *)mInfoCopy :(ScoreView *)oldScore
{
    Page *newPage;
    PageView *newPageView;
    int pNum = (int)[pageViewList count];
    newPageView = [[PageView alloc] initWithFrame:docRect];
    [newPageView setNAScore:self];
    [newPageView setPageScale:pageScale];
    [newPageView setPageNumber:pNum];
    [pageViewList addObject:newPageView];
    newPage = [[Page alloc] init];
    [newPage setPageNumber:pNum];
    [newPage setNAScore:self];
    [newPage setMargins:cBlock.tMargin :cBlock.bMargin
                                            :cBlock.lMargin :cBlock.rMargin];
    [newPage setSize:cBlock.pageWidth :cBlock.pageHeight];
    [newPage createPageButtons:[pageViewList objectAtIndex:pNum]];
    [newPage createPageNumber];
    [newPage setHasSystemDividers:hasSystemDividers];
    [pageList addObject:newPage];
     cPage = pNum;
    [self createPartsStaves:startMeasure :mInfoCopy :oldScore];
    [[pageList objectAtIndex:pNum] resetBottomMargin];
    [[pageViewList objectAtIndex:pNum] setPageValues:0:[CPAGE firstMeasure]:0.0];
    startMeasure = [CPAGE lastMeasure] + 1;
    return startMeasure;
}
/*******************************/
- (void)createPartsStaves:(int)mCounter :(NSMutableArray *)mInfoCopy :(ScoreView *)oldScore
{
    int addMeasures;
    int countSystems = 0;
    float startY = cBlock.tMargin - cBlock.ptSize;
    [CPAGE setFirstMeasure:mCounter];
    while (mCounter < [mInfoCopy count] && countSystems < cBlock.systemsPerPage) {
        addMeasures = [self calcLineDensity:mCounter :mInfoCopy :oldScore];
        startY = [self addSystemToPart:CPAGE :startY :mCounter :addMeasures
                                                           :mInfoCopy];
        mCounter += addMeasures;
        countSystems++;
		startY += cCustomStaffSpacing[0];
 //       startY += cBlock.staffSpacing;
        startY -= cBlock.systemSpacing;
    }
    [CPAGE setLastMeasure:mCounter - 1];
    [CPAGE resetMeasureRects];
}
/*******************************/
- (int)calcLineDensity:(int)sMeasure :(NSMutableArray *)mInfoCopy :(ScoreView *)oldScore
{
	BOOL willCompress = [(NSButton *)[controller exCompressRestsOutlet] state];
    int density = 0;
    int addMeasures = 0;
	int numNotes = 0;
    int numStaves = cBlock.stavesPerSystem;
    int maxDensity = (int)([controller exDensity] * (DEF_PTSIZE / cBlock.ptSize)
                           * ((cBlock.rMargin - cBlock.lMargin) / DEF_WIDTH));
						   

    while (density < maxDensity && sMeasure < [mInfoCopy count]) {
		numNotes = [controller countImagesInMeasure:sMeasure :numStaves in:oldScore :willCompress];
        density += numNotes;
        sMeasure++;
        addMeasures++;
    }
    if (sMeasure == [mInfoCopy count] && density < maxDensity) return addMeasures;
    if (addMeasures < 2) addMeasures = 2;
    if (sMeasure == [mInfoCopy count] && density < maxDensity) return addMeasures;
    else return addMeasures - 1;
}
/*******************************/
- (float)addSystemToPart:(Page *)thePage :(float)startY :(int)mCounter :(int)numMeasures :(NSMutableArray *)mInfoCopy
{
    System *lastSystem;
    PageView *pView = [pageViewList objectAtIndex:[thePage pageNumber]];
    [thePage addSystem];
    [thePage setStartMeasure:mCounter];
    [thePage setMeasuresPer:numMeasures];
    lastSystem = [[thePage systemList] lastObject];
    [lastSystem initSystemSpine:numMeasures inScore:self];
    [self buildPartStavesFrom:mInfoCopy :&startY :mCounter onPage:thePage];
    [mM copyPageMeasures:numMeasures :mInfoCopy :cBlock.stavesPerSystem :self :mCounter :lastSystem :&gNumArray];
 //                       :[NSString stringWithUTF8String:&(gNumArray[0])]];
    [lastSystem addSpineFromMInfo:mInfoCopy :mCounter :pView];
    [lastSystem createBrace:cBlock.braceType];
    [thePage resetPageMeasures];
    [self buildExistingKeySigInMeasure:mCounter];
    return startY;
}
/*******************************/
- (void)buildPartStavesFrom:(NSMutableArray *)mInfoCopy :(float *)startY :(int)mCounter onPage:(Page *)thePage
{
    register int i;
    id cImage;
    id clefImage;
    int clefType;
    for (i = 0; i < cBlock.stavesPerSystem; i++) {
        clefType = (mCounter >= [mInfoCopy count] ?
                    [[mInfoCopy lastObject] clefOn:gNumArray[i] at:0.0] :
                    [[mInfoCopy objectAtIndex:mCounter] clefOn:gNumArray[i] at:0.0]);
        [self adjustToPointSize:startY :cBlock.ptSize];
        cImage = [[controller chooser] setup2Image:STAFF:cBlock.lMargin:*startY
                 :cBlock.rMargin:*startY :cBlock.ptSize];
        [cImage setStaffNum:i];
        [cImage setGStaffNum:i];
        [cImage setCType:clefType];
        if (mCounter == 0 && [controller exLabelType] == LABEL_FIRST) {
            [cImage setMainLabelFromString:[self getMainStringAt:i]];
            if (i < cBlock.stavesPerSystem - 1) 
                [cImage setSecondLabelFromString:[self getSecondStringAt:i]];
        }
        else if ([controller exLabelType] == LABEL_ALL) {
            [cImage setMainLabelFromString:[self getMainStringAt:i]];
            if (i < cBlock.stavesPerSystem - 1) 
                [cImage setSecondLabelFromString:[self getSecondStringAt:i]];
        }
        [cImage setMainFont:setupFont];
        [cImage setSecondFont:setupFont];
        [cImage setSystem:[[thePage systemList] lastObject]];
        [cImage setNAScore:self];
        [cImage setImageID:[self nextID]];
        [thePage addStaffToSystem:cImage];
        clefImage = [[controller chooser] setupImage:clefType
                 :cBlock.lMargin + CLEF_OFFSET :*startY :cBlock.ptSize];
        [clefImage setStaffAssoc:cImage];
        [clefImage setBeatPos:0.0];
        [clefImage setMeasureNum:mCounter]; // APRIL 12
        [clefImage setVoiceNum:[cImage gStaffNum] * voicesPerStaff]; // APRIL 12
        [thePage addClefToSystem:clefImage];
 //       *startY -= cBlock.staffSpacing + cBlock.ptSize;
		*startY -= cCustomStaffSpacing[0] + cBlock.ptSize;

    }
}
/*******************************/
- (void)setGNumArray:(NSMutableArray *)sDList :(int)startGNum :(int)numStaves
{
    register int i, j;
    int startAt = NO_STAFF;
    for (i = 0; i < GNUMARRAY_SIZE; i++) gNumArray[i] = NO_STAFF;
    for (i = 0; i < [sDList count]; i++) {
        if ([[sDList objectAtIndex:i] globalNum] == startGNum) {
            gNumArray[0] = [[sDList objectAtIndex:i] globalNum];
            startAt = i;
            break;
        }
    }
    if (startAt != NO_STAFF) {
        for (j = 1; j < numStaves; j++) {
            if (startAt + j < [sDList count]) {
                gNumArray[j] = [[sDList objectAtIndex:startAt+j] globalNum];
            }
        }
    }
}
/*******************************/
- (int)nextGNumArray:(int)gNum
{
    register int i;
    for (i = 0; i < GNUMARRAY_SIZE-1; i++) {
        if (gNumArray[i] == gNum) {
            return gNumArray[i+1];
        }
    }
    return NO_STAFF;
}
/*******************************/
/*  During extraction, of multiple staves....
    this uses the static gNumArray which  stores the original global staffData
    first find the pinStaff in the array
    next count how many staves the imageStaff occur after the pinStaff - this should
    be the new global staff number that the image should be pasted onto.
*/
/*******************************/
- (int)calcNewStaff:(int)imageStaff from:(int)pinStaff
{
    register int i,j;
    int gStaff;
    for (i = 0; i < GNUMARRAY_SIZE; i++) {
        gStaff = gNumArray[i];
        if (gStaff == NO_STAFF) return NO_STAFF;
        else if (gStaff == pinStaff) {
            for (j = i; j < GNUMARRAY_SIZE; j++) {
                if (gNumArray[j] == NO_STAFF) return NO_STAFF;
                else if (gNumArray[j] == imageStaff) return j-i;
             }
        }
    }
    return NO_STAFF;
}
/*******************************/
#define INCH_INDENT 54.0
/*******************************/
- (void)buildStaves:(float *)startY :(int)mCounter inSystem:(System *)theSystem onPage:(Page *)thePage
{
    register int j;
    id cImage;
    int cType;
    id clefImage;
    for (j = 0; j < cBlock.stavesPerSystem; j++) {
        [self adjustToPointSize:startY :cBlock.ptSize];
		cImage = [[controller chooser] setup2Image:STAFF:cBlock.lMargin:*startY 
				   :cBlock.rMargin:*startY :cBlock.ptSize];
		if (cImage) {
			[cImage setStaffNum:j];
			[cImage setGStaffNum:j];
			cType = (j < NEW_MAX_STAVES ? [[cBlock.clefTypes objectAtIndex:j] cType] : TREBLECLEF);
			[cImage setCType:cType];
			if (mCounter == 0) [cImage setMainLabelFromString:[self getMainStringAt:j]];
			else [cImage setMainLabelFromString:[self getAbbreviatedMainStringAt:j]];
			if (j < cBlock.stavesPerSystem - 1) {
				if (mCounter == 0) [cImage setSecondLabelFromString:[self getSecondStringAt:j]];
				else [cImage setSecondLabelFromString:[self getAbbreviatedSecondStringAt:j]];
			}
			[cImage setMainFont:setupFont];
			[cImage setSecondFont:setupFont];
			[cImage setSystem:theSystem];
			[cImage setNAScore:self];
			[cImage setImageID:[self nextID]];
			[theSystem addThisStaff:cImage];
			clefImage = [[controller chooser] setupImage:cType :cBlock.lMargin + CLEF_OFFSET :*startY :cBlock.ptSize];
			[clefImage setStaffAssoc:cImage];
			[clefImage setVoiceNum:[cImage gStaffNum] * voicesPerStaff]; //APRIL 12
			[clefImage setBeatPos:0.0]; // APRIL 12
			[clefImage setMeasureNum:mCounter]; // APRIL 12
			[theSystem addClef:clefImage];
		}
//        *startY -= cBlock.staffSpacing + cBlock.ptSize;
		*startY -= cCustomStaffSpacing[0] + cBlock.ptSize;
   }
}
/*******************************/
- (void)buildStaves:(float *)startY :(int)mCounter onPage:(Page *)thePage using:(ScoreBuilder *)sb
{
    register int j;
    id cImage;
	id prevStaff = nil;
    int cType;
    id clefImage;
	NSString *trans;
	float staffDist = 0.0;
	int staffChange;	
    for (j = 0; j < cBlock.stavesPerSystem; j++) {	
		staffChange = [sb isStaffChanged:systemCounter :j];
		if (staffChange == CHANGE_TO_SHOWN) staffOnOffArray[j] = YES;
		else if (staffChange == CHANGE_TO_HIDDEN) staffOnOffArray[j] = NO;
       [self adjustToPointSize:startY :cBlock.ptSize];
		if (mCounter == 0 && cCustomBlockExtra.indentFirstSystem) {
			cImage = [[controller chooser] setup2Image:STAFF:cBlock.lMargin + INCH_INDENT :*startY
													  :cBlock.rMargin:*startY :cBlock.ptSize];
		}
        else {
			cImage = [[controller chooser] setup2Image:STAFF:cBlock.lMargin:*startY 
													  :cBlock.rMargin:*startY :cBlock.ptSize];
        }
		if (cImage) {
			[cImage setStaffNum:j];
			[cImage setGStaffNum:j];
			cType = (j < NEW_MAX_STAVES ? [[cBlock.clefTypes objectAtIndex:j] cType] : TREBLECLEF);
			[cImage setCType:cType];
			if (mCounter == 0) {
				trans = [sb getLabelOfStaff:j];
				[cImage setMainLabelFromString:trans];
				if (prevStaff && ![trans isEqualToString:@""]) {
					if ([[prevStaff mainString] isEqualToString:[cImage mainString]]) {
						[prevStaff setSecondLabelFromString:[prevStaff mainString]];
						[prevStaff setMainLabelFromString:@""];
						[cImage setMainLabelFromString:@""];
					}
				}				
			}
			else {
				trans = [sb getAbbrevOfStaff:j];
				[cImage setMainLabelFromString:trans];
				if (prevStaff && ![trans isEqualToString:@""]) {
					if ([[prevStaff mainString] isEqualToString:[cImage mainString]]) {
						[prevStaff setSecondLabelFromString:[prevStaff mainString]];
						[prevStaff setMainLabelFromString:@""];
						[cImage setMainLabelFromString:@""];
					}
				}				
			}
			[cImage setMainFont:setupFont];
			[cImage setSecondFont:setupFont];
			[cImage setSystem:[[thePage systemList] lastObject]];
			[cImage setNAScore:self];
			[cImage setImageID:[self nextID]];
			[thePage addStaffToSystem:cImage];
			prevStaff = cImage;			
			if (mCounter == 0 && cCustomBlockExtra.indentFirstSystem) {
				clefImage = [[controller chooser] setupImage:[[cBlock.clefTypes objectAtIndex:j] cType]
															:cBlock.lMargin + CLEF_OFFSET + INCH_INDENT :*startY :cBlock.ptSize];
			}
			else {
				clefImage = [[controller chooser] setupImage:[[cBlock.clefTypes objectAtIndex:j] cType]
															:cBlock.lMargin + CLEF_OFFSET :*startY :cBlock.ptSize];
			}
			[clefImage setStaffAssoc:cImage];
			[clefImage setVoiceNum:[cImage gStaffNum] * voicesPerStaff];
			[clefImage setBeatPos:0.0]; 
			[clefImage setMeasureNum:mCounter]; 
			[thePage addClefToSystem:clefImage];
		}
		if (!staffOnOffArray[j]) {
			[[[thePage systemList] lastObject] markHiddenStaffAt:j];
		}
		staffDist = [sb getStaffDistanceOnSystem:systemCounter aboveStaff:j+1]; 
//		if (staffDist == -1.0) staffDist = cBlock.staffSpacing;	
		if (staffDist == -1.0) staffDist = cCustomStaffSpacing[0];
		if (staffOnOffArray[j] || j != 0) *startY -= (staffDist + cBlock.ptSize);
		if (!staffOnOffArray[j] && j > 0) {
			staffDist = [sb getStaffDistanceOnSystem:systemCounter aboveStaff:j];
//			if (staffDist == -1.0) staffDist = cBlock.staffSpacing;		
			if (staffDist == -1.0) staffDist = cCustomStaffSpacing[0];
			*startY += (staffDist + cBlock.ptSize);				
		}		
	}
}

/*******************************/
- (void)buildStaves:(float *)startY :(int)mCounter onPage:(Page *)thePage
{
    register int j;
    id cImage;
    int cType;
    id clefImage;
    for (j = 0; j < cBlock.stavesPerSystem; j++) {
        [self adjustToPointSize:startY :cBlock.ptSize];
		if (mCounter == 0 && cCustomBlockExtra.indentFirstSystem) {
			cImage = [[controller chooser] setup2Image:STAFF:cBlock.lMargin + INCH_INDENT :*startY
													  :cBlock.rMargin:*startY :cBlock.ptSize];
		}
        else {
			cImage = [[controller chooser] setup2Image:STAFF:cBlock.lMargin:*startY 
                                                  :cBlock.rMargin:*startY :cBlock.ptSize];
        }
		if (cImage) {
			[cImage setStaffNum:j];
			[cImage setGStaffNum:j];
			cType = (j < NEW_MAX_STAVES ? [[cBlock.clefTypes objectAtIndex:j] cType] : TREBLECLEF);
			[cImage setCType:cType];
			if (mCounter == 0) [cImage setMainLabelFromString:[self getMainStringAt:j]];
			else [cImage setMainLabelFromString:[self getAbbreviatedMainStringAt:j]];
			if (j < cBlock.stavesPerSystem - 1) {
				if (mCounter == 0) [cImage setSecondLabelFromString:[self getSecondStringAt:j]];
				else [cImage setSecondLabelFromString:[self getAbbreviatedSecondStringAt:j]];
			}
			[cImage setMainFont:setupFont];
			[cImage setSecondFont:setupFont];
			[cImage setSystem:[[thePage systemList] lastObject]];
			[cImage setNAScore:self];
			[cImage setImageID:[self nextID]];
			[thePage addStaffToSystem:cImage];
			
			if (mCounter == 0 && cCustomBlockExtra.indentFirstSystem) {
				clefImage = [[controller chooser] setupImage:[[cBlock.clefTypes objectAtIndex:j] cType]
														:cBlock.lMargin + CLEF_OFFSET + INCH_INDENT :*startY :cBlock.ptSize];
			}
			else {
				clefImage = [[controller chooser] setupImage:[[cBlock.clefTypes objectAtIndex:j] cType]
															:cBlock.lMargin + CLEF_OFFSET :*startY :cBlock.ptSize];
			}
			[clefImage setStaffAssoc:cImage];
			[clefImage setVoiceNum:[cImage gStaffNum] * voicesPerStaff]; //APRIL 12
			[clefImage setBeatPos:0.0]; // APRIL 12
			[clefImage setMeasureNum:mCounter]; // APRIL 12
			[thePage addClefToSystem:clefImage];
		}
//      *startY -= cBlock.staffSpacing + cBlock.ptSize;

        *startY -= cCustomStaffSpacing[j] + cBlock.ptSize;
		
    }
}
/*******************************/
- (void)initSetupBlock
{
    register int i;
//    staffLabel *mLabel,*sLabel;
//	NSString *mString, *sString;
    cBlock.numBeats = [SETUP numBeats];
    cBlock.typeBeats = [SETUP beatType];
    cBlockEncodeNum = cBlock.numBeats;
    cBlockEncodeDenom = cBlock.typeBeats;
    cBlock.systemsPerPage = [SETUP systemsPerPage];
    cBlock.stavesPerSystem = [SETUP stavesPerSystem];
    cBlock.measuresPerSystem = [SETUP measuresPerSystem];
    cBlock.barlineType = [SETUP barlineType];
    cBlock.braceType = [SETUP braceType];
    cBlock.pages = [SETUP pages];
    cBlock.staffSpacing = [SETUP staffSpacing];
    cBlock.systemSpacing = [SETUP systemSpacing];
	
	for (i = 0; i < NEW_MAX_STAFF_SPACING; i++) cCustomStaffSpacing[i] = [SETUP scoreStaffSpacingBelow:i];
	
    cBlock.tMargin = [SETUP tMargin];
    cBlock.bMargin = [SETUP bMargin];
    cBlock.lMargin = [SETUP lMargin];
    cBlock.rMargin = [SETUP rMargin];
    cBlock.pageWidth = [SETUP pageWidth];
    cBlock.pageHeight = [SETUP pageHeight];
    cBlock.ptSize = [SETUP ptSize];
    [self buildKeySigTypes:[SETUP keySignature]];
    [self buildClefTypes];
    setupFont = [controller staffFont];
    for (i = 0; i < MAX_BRACES; i++) {
        cCustomBlock.braceType[i] = [SETUP getBraceTypeAt:i];
        cCustomBlock.barlineType[i] = [SETUP getBarlineTypeAt:i];
    }
    for (i = 0; i < MAX_BRACEDATA; i++) {
        cCustomBlock.braceData[i] = [SETUP getBraceDataAt:i];
        cCustomBlock.barlineData[i] = [SETUP getBarlineDataAt:i];
    }
	[mainStrings removeAllObjects];
	[secondStrings removeAllObjects];
	[mainAbbrevStrings removeAllObjects];
	[secondAbbrevStrings removeAllObjects];
    for (i = 0; i < NEW_MAX_STAVES; i++) {
		[mainStrings addObject:[NSString stringWithString:[SETUP getMainStringAt:i]]];
    }
    for (i = 0; i < NEW_MAX_STAVES - 1; i++) {
		[secondStrings addObject:[NSString stringWithString:[SETUP getSecondStringAt:i]]];
    }
    cCustomBlock.eachStaff = [SETUP eachStaff];
    cCustomBlock.entireSystem = [SETUP entireSystem];
    hasSystemDividers = [SETUP hasSystemDividers];
	
	cCustomBlockExtra.indentFirstSystem = [SETUP shouldIndentFirstSystem];
	cCustomBlockExtra.useAbbreviatedLabels = [SETUP shouldUseAbbreviatedStaffLabels];
	
 	
	for (i = 0; i < NEW_MAX_STAVES; i++) {
		[mainAbbrevStrings addObject:[NSString stringWithString:[SETUP getAbbreviatedMainStringAt:i]]];		
	}
	for (i = 0; i < NEW_MAX_STAVES - 1; i++) {
		[secondAbbrevStrings addObject:[NSString stringWithString:[SETUP getAbbreviatedSecondStringAt:i]]];
	}
}
/*******************************/
- (void)buildSetupBlock:(int)sPP :(int)sPS :(float)width :(float) height :(int)imageSize :(int)numBeats :(int)typeBeats :(float)tMargin :(float)bMargin :(float)lMargin :(float)rMargin :(NSMutableArray *)mInfoCopy :(ScoreView *)oldScore
{
    register int i;
    int cType, keySigType;
    ClefType *newType;
    KeySigType *kSType;
    cBlock.numBeats = numBeats;
    cBlock.typeBeats = typeBeats;
    cBlockEncodeNum = cBlock.numBeats;	// perhaps get these when extracting....
    cBlockEncodeDenom = cBlock.typeBeats;
    cBlock.stavesPerSystem = sPS;
    cBlock.measuresPerSystem = DEFAULT_MPS;
    cBlock.systemsPerPage = sPP;
    cBlock.pageHeight = height;
    cBlock.pageWidth = width;
    cBlock.ptSize = (float)imageSize;
    cBlock.pages = 1;
    cBlock.barlineType = SYSTEM_BARLINE;
    cBlock.braceType = [controller exBraceType];
    cBlock.tMargin = tMargin;
    cBlock.bMargin = bMargin;
    cBlock.rMargin = rMargin;
    cBlock.lMargin = lMargin;
    cBlock.staffSpacing = [controller exDistanceBetween];
    cBlock.systemSpacing = [controller exDistanceBetween];
	
	for (i = 0; i < NEW_MAX_STAFF_SPACING; i++) cCustomStaffSpacing[i] = [controller exDistanceBetween];

    cBlock.clefTypes = [[NSMutableArray alloc] initWithCapacity:sPS];
    cBlock.keySigTypes = [[NSMutableArray alloc] initWithCapacity:sPS];
    for (i = 0; i < sPS; i++) {
        cType = [[mInfoCopy lastObject] clefOn:gNumArray[i] at:MAX_BEAT];
        if (i >= [cBlock.clefTypes count]) {
            newType = [[ClefType alloc] init];
            [cBlock.clefTypes addObject:newType];
        }
        [[cBlock.clefTypes objectAtIndex:i] setClefType:cType];
    }
    for (i = 0; i < sPS; i++) {
        keySigType = [[mInfoCopy lastObject] keySigOn:gNumArray[i]];
        if (i >= [cBlock.keySigTypes count]){
            kSType = [[KeySigType alloc] init];
            [cBlock.keySigTypes addObject:kSType];
        }
        [[cBlock.keySigTypes objectAtIndex:i] setKeySigType:keySigType];
    }
    setupFont = [controller staffFont];
    for (i = 0; i < MAX_BRACES; i++) {
        cCustomBlock.braceType[i] = DEFAULT_BRACETYPE;
        cCustomBlock.barlineType[i] = DEFAULT_BARLINETYPE;
    }
    for (i = 0; i < MAX_BRACEDATA; i++) {
        cCustomBlock.braceData[i] = DEFAULT_BRACE;
        cCustomBlock.barlineData[i] = DEFAULT_BARLINE;
    }
	[mainStrings removeAllObjects];
	[secondStrings removeAllObjects];
	[mainAbbrevStrings removeAllObjects];
	[secondAbbrevStrings removeAllObjects];
	


    if ([controller exLabelType] == LABEL_ALL ||
        [controller exLabelType] == LABEL_FIRST) {
        for (i = 0; i < sPS; i++) {
			[mainStrings addObject:[NSString stringWithString:[oldScore findMStringFromGNum:gNumArray[i]]]];
			[secondStrings addObject:[NSString stringWithString:[oldScore findSStringFromGNum:gNumArray[i]]]];
        }
    }
    cCustomBlock.eachStaff = NO;
    cCustomBlock.entireSystem = NO;
    hasSystemDividers = NO;
}
/*******************************/
- (NSString *)findMStringFromGNum:(int)gNum
{
	id staffList = [[self findSystemFromMeasure:0] staffList];
	int sNum = [self getSNumWithGNum:gNum from:staffList];
	return [[staffList objectAtIndex:sNum] mainString];
}
/*******************************/
- (NSString *)findSStringFromGNum:(int)gNum
{
	id staffList = [[self findSystemFromMeasure:0] staffList];
	int sNum = [self getSNumWithGNum:gNum from:staffList];
	return [[staffList objectAtIndex:sNum] secondString];
}
									  
/*******************************/
- (staffLabel *)findMLabelFromGNum:(int)gNum
{
	NSLog(@"Deprecated findMLabelFromGNum");
    id staffList = [[self findSystemFromMeasure:0] staffList];
    int sNum = [self getSNumWithGNum:gNum from:staffList];
    return [[staffList objectAtIndex:sNum] mainLabel];
}
/*******************************/
- (staffLabel *)findSLabelFromGNum:(int)gNum
{
	NSLog(@"Deprecated findSLabelFromGNum");
    id staffList = [[self findSystemFromMeasure:0] staffList];
    int sNum = [self getSNumWithGNum:gNum from:staffList];
    return [[staffList objectAtIndex:sNum] secondLabel];
}
/*******************************/
- (void)initStaffData:(NSMutableArray *)staffList
{
    register int i;
    StaffData *staffData;
    NWStaff *template;
    for (i = 0; i < cBlock.stavesPerSystem; i++) {
        staffData = [[StaffData alloc] init];
        [staffData setGlobalNum:i];
        [staffData setMidiChannel:i % MIDI_CHANNELS];
        [staffData setVisible:YES];
        template = [[staffList objectAtIndex:i] copy];
        [staffData setStaffTemplate:template];
        [staffDataList addObject:staffData];
    }
    globalStaffCounter = cBlock.stavesPerSystem - 1;
}
/*******************************/
- (void)initStaffDataWithHidden:(System *)system
{
    register int i;
    StaffData *staffData;
    NWStaff *template, *staff;
//	NSMutableArray *staffList = [system staffList];
    for (i = 0; i < cBlock.stavesPerSystem; i++) {
		staff = [system findStaffObjIfPresentOrHiddenWithGNum:i];
		if (staff) {
        	staffData = [[StaffData alloc] init];
        	[staffData setGlobalNum:i];
        	[staffData setMidiChannel:i % MIDI_CHANNELS];
        	[staffData setVisible:YES];
        	template = [staff copy];
        	[staffData setStaffTemplate:template];
        	[staffDataList addObject:staffData];
        }
     }
    globalStaffCounter = cBlock.stavesPerSystem - 1;
}
/*******************************/
- (void)setStaffDataTemplate:(NWStaff *)sTemplate
{
    int gNum = [sTemplate gStaffNum];
    [[staffDataList objectAtIndex:[self indexOfGNum:gNum]] setStaffTemplate:sTemplate];
}
/*******************************/
- (void)insertStaffData:(int)gNum before:(int)sNum
{
    NSInteger i;
    NSUInteger sCount;
    StaffData *staffData = [[StaffData alloc] init];
    [staffData setGlobalNum:gNum];
    [staffData setMidiChannel:gNum % MIDI_CHANNELS];
    [staffData setVisible:YES];
    if (sNum == LAST_STAFF) [staffDataList addObject:staffData];
    else {
        sCount = [staffDataList count];
        for (i = 0; i < sCount; i++) {
            if ([[staffDataList objectAtIndex:i] globalNum] == sNum) {
                [staffDataList insertObject:staffData atIndex:i];
                break;	// FIX IN OPENSTEP

            }
        }
    }
}
/*******************************/
- (int)indexOfGNum:(int)gNum
{
    register int i = 0;
    id staff;
    NSEnumerator *sEnumerator = [staffDataList objectEnumerator];
    while ((staff = [sEnumerator nextObject])) {
        if ([staff globalNum] == gNum) return i;
        i++;
    }
    return NO_STAFF;
}
/*******************************/
- (int)nextGlobalStaff:(int)gNum
{
    register int i = 0;
    for (i = 0; i < [staffDataList count] - 1; i++) {
        if ([[staffDataList objectAtIndex:i] globalNum] == gNum)
            return [[staffDataList objectAtIndex:i+1] globalNum];
    }
    return NO_STAFF;
}
/*******************************/
- (int)previousGlobalStaff:(int)gNum
{
    NSInteger i;
    for (i = [staffDataList count] - 1; i >= 1; i--) {
        if ([[staffDataList objectAtIndex:i] globalNum] == gNum)
            return [[staffDataList objectAtIndex:i - 1] globalNum];
    }
    return NO_STAFF;
}	
/*******************************/
/* Called when a new staff is added */
/*******************************/
- (void)appendNewKeySigType:(int)kSType
{
    MeasureInfo *mInfo;
    NSEnumerator *mEnumerator = [mInfoList objectEnumerator];
    while ((mInfo = [mEnumerator nextObject])) {
        [mInfo appendKSType:kSType];
    }
}
/*******************************/
- (void)buildKeySig:(int)kSig inMeasure:(int)mNum
{
    SystemKeySig *keySigObj = [[mInfoList objectAtIndex:mNum] buildNewKeySig:kSig];
    if ([keySigObj width] != 0.0) {
        [[self spineFromMeasure:mNum] shiftSpineStartBy:[keySigObj width]];
        [self adjustNotesInMeasure:mNum];
    }
}
/*******************************/
- (void)buildExistingKeySigInMeasure:(int)mNum
{
    SystemKeySig *keySigObj = [[mInfoList objectAtIndex:mNum] createKeySig];
    if ([keySigObj width] != 0.0) {
        [[self spineFromMeasure:mNum] shiftSpineStartBy:[keySigObj width]];
        [self adjustNotesInMeasure:mNum];
    }
}
/*******************************/ 
- (NSMutableArray *)previousKeySig:(int)mNum
{
    if (mNum > 0) mNum--;
    return [[mInfoList objectAtIndex:mNum] keySigTypeList];
}
/*******************************/ 
- (void)copyKeySig:(NSMutableArray *)kSigList toMeasure:(int)mNum
{
    SystemKeySig *keySigObj = [[mInfoList objectAtIndex:mNum] rebuildKeySig:kSigList];
    [[self spineFromMeasure:mNum] shiftSpineStartBy: [keySigObj width]];
    [self adjustNotesInMeasure:mNum];
}
/*******************************/
- (void)alterKeySig:(int)keySig inMeasure:(int)mNum onStaff:(int)gSNum
{
    [[mInfoList objectAtIndex:mNum] alterKeySig:keySig :gSNum];
}
/*******************************/ 
- (void)removeKeySigOn:(int)mNum
{
    NSMutableArray *theList;
    float width;
    if ([[mInfoList objectAtIndex:mNum] displayKeySig]) {
        theList = [[[mInfoList objectAtIndex:mNum] keySigObj] keySigList];
        width = [[[mInfoList objectAtIndex:mNum] keySigObj] width];
        [[self spineFromMeasure:mNum] shiftSpineStartBy:-width];
        [[mInfoList objectAtIndex:mNum] setDisplayKeySig:NO];
        [[mInfoList objectAtIndex:mNum] setKeySigObj:nil];
        [self adjustNotesInMeasure:mNum];
    }
}
/*******************************/ 
- (BOOL)measuresOnSamePage:(int)mNum1 :(int)mNum2
{
    id page1 = [self findPageOfMeasure:mNum1];
    id page2 = [self findPageOfMeasure:mNum2];
    if (page1 == page2) return YES;
    else return NO;
}
/*******************************/ 
- (BOOL)onSamePage:(id)image1 :(id)image2
{
    id page1 = [self findPageOfMeasure:[image1 measureNum]];
    id page2 = [self findPageOfMeasure:[image2 measureNum]];
    if (page1 == page2) return YES;
    else return NO;
}
- (void)buildTimeSigOn:(int)mNum ifNot:(int)numerator :(int)denom
{
    Page *thePage = [self findPageOfMeasure:mNum];
    MeasureInfo *mInfo = [mInfoList objectAtIndex:mNum];
    int num = [mInfo encodeNum];
    int type = [mInfo encodeDenom];
    if ([mInfo displayTimeSig]) {
        if (num == numerator && denom == type) {
            return;
        }
        else {
            [self removeTimeSigOn:mNum];
        }
    }
    SystemTimeSig *timeSig = [[SystemTimeSig alloc] init];
    NSMutableArray *theList;
    NWTimeSig *ts;
    NSEnumerator *tEnumerator;
    if(![controller spineOnly]) {

        [timeSig setNum:num];
        [timeSig setSTSType:type];
        [timeSig setNAScore:self];
        [timeSig setStaffList:[[thePage systemFromMeasure:mNum] staffList]];
        [timeSig setSpine:[self spineFromMeasure:mNum]];
        [timeSig createImages:mNum];
        theList = [timeSig timeSigList];
        tEnumerator = [theList objectEnumerator];
        while ((ts = [tEnumerator nextObject])) {
            [[[voices objectAtIndex:[ts voiceNum]] objectAtIndex:[ts measureNum]] addImage:ts :0.0];
        }
        [[self spineFromMeasure:mNum] shiftSpineStartBy:
         [(NWTimeSig *)[theList objectAtIndex:0] width]];
        [mInfo setTimeSig:timeSig];
        [mInfo setDisplayTimeSig:YES];
    }
//    [self adjustNotesInMeasure:mNum];
}

/*******************************/
- (void)buildTimeSigOn:(int)mNum
{
    Page *thePage = [self findPageOfMeasure:mNum];
    MeasureInfo *mInfo = [mInfoList objectAtIndex:mNum];
    int num = [mInfo encodeNum];
    int type = [mInfo encodeDenom];
    SystemTimeSig *timeSig = [[SystemTimeSig alloc] init];
    NSMutableArray *theList;
    NWTimeSig *ts;
    NSEnumerator *tEnumerator;
    if(![controller spineOnly]) {
        [timeSig setNum:num];
        [timeSig setSTSType:type];
        [timeSig setNAScore:self];
        [timeSig setStaffList:[[thePage systemFromMeasure:mNum] staffList]];
        [timeSig setSpine:[self spineFromMeasure:mNum]];
        [timeSig createImages:mNum];
        theList = [timeSig timeSigList];
        tEnumerator = [theList objectEnumerator];
        while ((ts = [tEnumerator nextObject])) {
            NWTimeSig *copy = [ts copy];
			[[[voices objectAtIndex:[ts voiceNum]] objectAtIndex:[ts measureNum]] addImage:copy :0.0];
		}
        [[self spineFromMeasure:mNum] shiftSpineStartBy:
            [(NWTimeSig *)[theList objectAtIndex:0] width]];
        [mInfo setTimeSig:timeSig];
        [mInfo setDisplayTimeSig:YES];
    }
    [self adjustNotesInMeasure:mNum];
}
/*******************************/
- (void)forceRemoveTimeSigOn:(int)mNum
{
    int vNum;
    NSMutableArray *theList;
    float width;
    NWTimeSig *ts;
    NSEnumerator *tEnumerator;
    MeasureInfo *mInfo = [mInfoList objectAtIndex:mNum];
    if ([mInfo displayTimeSig]) {
        theList = [[mInfo timeSig] timeSigList];
        width = [(NWTimeSig *)[theList objectAtIndex:0] width];
		tEnumerator = [theList objectEnumerator];
		while ((ts = [tEnumerator nextObject])) {
			vNum = [ts voiceNum];
			[[[voices objectAtIndex:vNum] objectAtIndex:mNum] removeTimeSigLike:ts];
		}
		[[self spineFromMeasure:mNum] shiftSpineStartBy:-width];
		[theList removeAllObjects];
		[mInfo setDisplayTimeSig:NO];
		[mInfo setTimeSig:nil];
        [self adjustNotesInMeasure:mNum];
    }
}

/*******************************/
- (void)removeTimeSigOn:(int)mNum
{
    int vNum;
    NSMutableArray *theList;
    float width;
    NWTimeSig *ts;
    NSEnumerator *tEnumerator;
    MeasureInfo *mInfo = [mInfoList objectAtIndex:mNum];
    if ([mInfo displayTimeSig]) {
        theList = [[mInfo timeSig] timeSigList];
        width = [(NWTimeSig *)[theList objectAtIndex:0] width];
        if (![controller spineOnly]) {
            tEnumerator = [theList objectEnumerator];
            while ((ts = [tEnumerator nextObject])) {
                vNum = [ts voiceNum];
//#ifdef NA_VERSION_2
//                [[[voices objectAtIndex:vNum] objectAtIndex:mNum] removeTSAt:0.0];
//#else
               [[[voices objectAtIndex:vNum] objectAtIndex:mNum] removeTimeSigLike:ts];
//#endif
            }
            [[self spineFromMeasure:mNum] shiftSpineStartBy:-width];
            [theList removeAllObjects];
            [mInfo setDisplayTimeSig:NO];
            [mInfo setTimeSig:nil];
        }
        [self adjustNotesInMeasure:mNum];
    }
}
/*******************************/
- (void)checkScale
{
	if (!multiPageDisplay) {
		if ([[self pageView] scale] != pageScale) {
			[[self pageView] setFrame:pageRect];
			[[self pageView] setPageScale:pageScale];
			[self resizeAllText]; // Added OCT 26
			[self flushCache];
		}
	}
}
#define GAP 0.0

/*******************************/
- (void)loadPageScale:(float)pScale
{
	NSRect frameRect;
	if (pScale != 1.0) {
		if (multiPageDisplay) {
			frameRect = pageRect;
			pageRect.size.height *= (pScale / 1.0);
			pageRect.size.width *= (pScale / 1.0);
			frameRect.size.width = [pageViewList count] * pageRect.size.width;
			frameRect.size.height = pageRect.size.height;
			[[self documentView] setFrame:frameRect];
			[[self documentView] scaleUnitSquareToSize:NSMakeSize((pScale / 1.0), (pScale / 1.0))];
		}
		else {
			pageRect.size.height *= (pScale / 1.0);
			pageRect.size.width *= (pScale / 1.0);
			[[self pageView] setFrame:pageRect];
			[[self pageView] setPageScale:pScale];
		}
		[self setCursor];
		[self resizeAllText]; // Added OCT 26
		[[self horizontalScroller] display];
		[[self verticalScroller] display];
		[controller doOverview];
		[[self window] makeFirstResponder:self];
		[self drawCursor];
	}
}
/*******************************/
- (void)newScale:(float)sValue
{
//	NSRect frameRect;
    if (sValue != pageScale) {
    
		if (multiPageDisplay) {
			if (sValue < pageScale) {
                
                [self doCache:pageRect];  // force a redraw
			}
//			frameRect = pageRect;
//			pageRect.size.height *= (sValue / pageScale);
//			pageRect.size.width *= (sValue / pageScale);
            
            [[self documentView] scaleUnitSquareToSize:NSMakeSize((sValue / pageScale), (sValue / pageScale))];

            NSRect newRect = pageRect;
            newRect.size.width = [pageViewList count] * docRect.size.width * sValue;
            newRect.size.height = docRect.size.height * sValue;
            [[self documentView] setFrame:newRect];

//			frameRect.size.width = [pageViewList count] * pageRect.size.width;
            
//			frameRect.size.height = pageRect.size.height;
            
            
//			[[self documentView] setFrame:frameRect];
		}
		else {
			[self clearCache];
			if (sValue < pageScale) {
                 [self doCache:pageRect];  // force a redraw
			}

            // this needs to be calculated from the original pagerect or set afterwards
             
            pageRect.size.height *= (sValue / pageScale);
            pageRect.size.width *= (sValue / pageScale);
            
            pageRect.size.width = docRect.size.width * sValue;
           pageRect.size.height = docRect.size.height * sValue;
            
            [[self documentView] setFrame:NSMakeRect(0,0,docRect.size.width * sValue, docRect.size.height * sValue)];
            [[self pageView] setFrame:pageRect];
 
            
			[[self pageView] setPageScale:sValue];
            
            NSEnumerator *enum1 = [pageViewList objectEnumerator];
            PageView *pView;
            while ((pView = [enum1 nextObject])) {
                [[self pageView] setFrame:pageRect];
            }

 		}
		pageScale = sValue;
		[self setCursor];
		[self resizeAllText]; // Added OCT 26
		[[self horizontalScroller] display];
		[[self verticalScroller] display];
		[controller doOverview];
		[[self window] makeFirstResponder:self];
		[self drawCursor];
	}
}
/*******************************/
- (void)setTitle
{
	if (multiPageDisplay) {
		if ([[controller getPreferences] useFullPathName]) [[self window] setTitle:scoreName];
		else [[self window] setTitle:[scoreName lastPathComponent]];
	}
	else {
		if ([[controller getPreferences] useFullPathName])
			[[self window] setTitle:[NSString stringWithFormat:@"%s Page %d of %ld pages",[scoreName UTF8String],(cPage + 1),(unsigned long)[pageList count]]];
		else [[self window] setTitle:[NSString stringWithFormat:@"%s Page %d of %ld pages",[[scoreName  lastPathComponent] UTF8String],(cPage + 1),(unsigned long)[pageList count]]];
	}
}
/*******************************/
- (void)previousPage
{
    [self hideEditMenu];
    int oldPage = cPage;
    if (cPage > 0) {
        [self saveOldPageValues];
//    [[pageViewList objectAtIndex:cPage] removeEditRect];  // JUNE 19/01 removed
        [self clearCache];
        cPage--;
        [pageOutlet setIntValue:cPage+1];
        [smartSlider setIntValue:cPage + 1];
        
        [self deselectTextOnPage:oldPage]; // ADDED JULY28/01
        
		[self setDocumentView];
		[self checkScale];
		[self getNewPageValues];
	
		if (multiPageDisplay) {
			[self locatePage:cPage];	
		}
		else [self setCursor];
        [self setTitle];
        if (!multiPageDisplay) [[self pageView] updateRuler];
        [[self horizontalScroller] display];
        [[self verticalScroller] display];
        [controller doOverview];
        [[self window] makeFirstResponder:self];
        [self setCursor];
        [self setAllControls];
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
        [previewWindow tryInvalidateRestorableState];
#endif
    }
}
/*******************************/
- (void)checkPageSettings
{
    Page *aPage;
    PageView *aPageView;
    NSEnumerator *pEnumerator = [pageList objectEnumerator];
    NSEnumerator *pVnumerator = [pageViewList objectEnumerator];
    while ((aPageView = [pVnumerator nextObject])) {
        aPage = [pEnumerator nextObject];
         if ([aPageView cMeasure] < [aPage firstMeasure]) {
             [aPageView setPageValues:0 :[aPage firstMeasure] :0.0];
        }
         else if ([aPageView cMeasure] > [aPage lastMeasure]) {
             [aPageView setPageValues:0 :[aPage lastMeasure] :0.0];
        }
    }
}
/*******************************/
- (void)updateWindow
{
    [self setTitle];
    [self setDocumentView];
	if (multiPageDisplay) [self locatePage:cPage];
    [self clearCache];
    [self flushCache];
    if (!multiPageDisplay) [[self pageView] updateRuler];
    [[self horizontalScroller] display];
    [[self verticalScroller] display];
    [controller doOverview];
    [[self window] makeFirstResponder:self];	
}
/*******************************/
- (void)checkScroll
{
    int oldPage = cPage;
    PageView *pView = [pageViewList objectAtIndex:cPage];
    Page *page = [pageList objectAtIndex:cPage];
    if (cMeasure > [page lastMeasure]) {
        [pView setPageValues:staffNumber :[page lastMeasure] :0.0];
        [self clearCache];
        [pView removeEditRect];
        if (cPage + 1 >= [pageViewList count]) [self addANewPage];
        cPage++;
        [self setStaffNumberFromPrevious:cMeasure - 1];
        [pageOutlet setIntValue:cPage+1];
        [smartSlider setIntValue:cPage + 1];
        
        [self deselectTextOnPage:oldPage]; // ADDED JULY28/01
        
		[self setDocumentView];
		[self checkScale];
		[self getNewPageValues];
	
		if (multiPageDisplay) {
			[self locatePage:cPage];	
		}
		else [self setCursor];
        [self setTitle];
        if (!multiPageDisplay) [[self pageView] updateRuler];
        [[self horizontalScroller] display];
        [[self verticalScroller] display];
        [controller doOverview];
        [[self window] makeFirstResponder:self];
    }
    else if (cMeasure < [page firstMeasure] && cMeasure > 0) {
        [pView setPageValues:staffNumber:[page firstMeasure]:0.0];
        [self clearCache];
        [pView removeEditRect];
        cPage--;
        [self setStaffNumberFromPrevious:cMeasure + 1];
        [pageOutlet setIntValue:cPage+1];
        [smartSlider setIntValue:cPage + 1];
                
        [self deselectTextOnPage:oldPage]; // ADDED JULY28/01
        
		[self setDocumentView];
		[self checkScale];
		[self getNewPageValues];
	
		if (multiPageDisplay) {
			[self locatePage:cPage];	
		}
		else [self setCursor];
        [self setTitle];
        if (!multiPageDisplay) [[self pageView] updateRuler];
        [[self horizontalScroller] display];
        [[self verticalScroller] display];
        [controller doOverview];
        [[self window] makeFirstResponder:self];
    }
}
/*******************************/
- (void)setStaffNumberFromPrevious:(int)pMeasure
{
    id staff;
    NSEnumerator *sEnumerator;
    System *oldSystem = [self findSystemFromMeasure:pMeasure];
    System *newSystem = [self findSystemFromMeasure:cMeasure];
    int gNum = [[[oldSystem staffList] objectAtIndex:staffNumber] gStaffNum];
    sEnumerator = [[newSystem staffList] objectEnumerator];
    while ((staff = [sEnumerator nextObject])) {
        if (gNum == [staff gStaffNum]) {
            staffNumber = [staff staffNum];
            gStaffNumber = [staff gStaffNum];
            return;	// ADDED JULY 18/99
        }
    }
}
/*******************************/
- (void)nextPage
{
    [self hideEditMenu];
    int oldPage = cPage;
    if (cPage + 1 >= [pageViewList count]) [self addANewPage];
    [self saveOldPageValues];
//    [[pageViewList objectAtIndex:cPage] removeEditRect];  // JUNE 19/01 removed
    [self undrawCursor];
    [self clearCache];
    cPage++;
    [pageOutlet setIntValue:cPage+1];
    [smartSlider setIntValue:cPage + 1];        
    [self deselectTextOnPage:oldPage]; // ADDED JULY28/01	
    [self setDocumentView];
    [self checkScale];
    [self getNewPageValues];
	if (multiPageDisplay) {
		[self locatePage:cPage];	
	}
    else [self setCursor];		
    [self setTitle];
//    [[self pageView] display];
    if (!multiPageDisplay) [[self pageView] updateRuler];
    [[self horizontalScroller] display];
    [[self verticalScroller] display];
    [self drawCursor];
    [self setAllControls];
    [controller doOverview];
    [[self window] makeFirstResponder:self];
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
    [previewWindow tryInvalidateRestorableState];
#endif
}
/*******************************/
- (void)saveOldPageValues
{
    int mNum;
    Page *page = [pageList objectAtIndex:cPage];
    if (cMeasure > [page lastMeasure]) mNum = [page lastMeasure];
    else if (cMeasure < [page firstMeasure]) mNum = [page firstMeasure];
    else mNum = cMeasure;
    [[pageViewList objectAtIndex:cPage] setPageValues :staffNumber :mNum :beatCounter];
}
/*******************************/
- (void)getNewPageValues
{
    PageView *pView = [pageViewList objectAtIndex:cPage];
    prevMeasure = cMeasure = [pView cMeasure];
    staffNumber = [pView cStaff];
    prevBeatCounter = beatCounter = [pView cBeatPos];
        
}
/*******************************/
- (void)setDocumentViewToPage:(int)pNum
{

	if (multiPageDisplay) {
		if ([self documentView] != previewView)
			[self setDocumentView:previewView];
	}
	else {
		PageView *pView = [pageViewList objectAtIndex:pNum];
		if ([self documentView] != pView) {
			cPage = pNum;
			[self setDocumentView:pView];
		}
	}
}
/*******************************/
- (void)setDocumentView
{
    NSPoint thePoint;
	id pView;
    thePoint.x = 0.0;
    thePoint.y = docRect.size.height;
	if (multiPageDisplay) {
		if ([self documentView] != previewView)
			[self setDocumentView:previewView];
	}
	else {
		pView = [pageViewList objectAtIndex:cPage];
		if ([self documentView] != pView) {
			[self setDocumentView:pView];
			[[self documentView] scrollPointToVisible:thePoint];
		}
	}
}
/*******************************/
- (void)flushCache
{
//    [[NSColor blackColor] set];
    [self updateCache];
//    [[self window] flushWindow];
}
/*******************************/
- (PageView *)pageView
{
    return [pageViewList objectAtIndex:cPage];
}
/*******************************/
- (void)updateCache
{

    //    [[self documentView] display];
    // KAH modified...
	[self doCache:pageRect];
    
}
/*******************************/
- (void)clearCache
{
//	[[pageViewList objectAtIndex:cPage] lockFocus];
//	NSEraseRect(docRect);
//	[[pageViewList objectAtIndex:cPage] unlockFocus];
}	
/*******************************/
- (void)listToCache:(NSMutableArray *)list
{
//    register int i;
//    [[pageViewList objectAtIndex:cPage] lockFocus];
//    for (i = 0; i < [list count]; i++) {
//        [[list objectAtIndex:i] drawImage];
//    }
//    [[pageViewList objectAtIndex:cPage] unlockFocus];
}
/*******************************/
- (void)imageToCache:(id)image	// TEMPORARILY REMOVED...
{
	NSRect rect = [image getExtendedEraseRect];
	id pView;
	if (!multiPageDisplay) {
		[self doCache:rect];
	}
	else {
		pView = [self findPageViewOfMeasure:[image measureNum]];
		[self doCache:rect onPageView:pView];
	}
}
/*******************************/
- (BOOL)onThisPage:(int)mNum
{
    return ([self pageFromMeasure:mNum] == [self page]);
}
/*******************************/
- (void)updateStaffOf:(id)image
{
//    if ([self onThisPage:[image measureNum]]) {
//        [[pageViewList objectAtIndex:cPage] lockFocus];
//        [[image staffAssoc] drawImage];
//        [[pageViewList objectAtIndex:cPage] unlockFocus];
//    }
}
/*******************************/
- (void)undrawImageInCache:(id)image
{
    if ([self onThisPage:[image measureNum]]) {
        [self updateImage:image];
    }
}
/*******************************/
- (void)updateImage:(id)theImage
{
      [self doCache:[theImage imageBounds]];
}
	
/*******************************/
- (void)createPages
{
    int i;
    int mCounter = 0;
    PageView *newPageView;
    Page *newPage, *aPage;
    for (i = 0; i < cBlock.pages; i++) {
        newPageView = [[PageView alloc] initWithFrame:docRect];
        [newPageView setNAScore:self];
#ifdef NA_VERSION_3
        [newPageView setMenu:[CONTROLLER scoreMenu]];
#endif
        [newPageView setPageScale:pageScale];
        [newPageView setPageNumber:i];
        [pageViewList addObject:newPageView];
        newPage = [[Page alloc] init];
        [newPage setPageNumber:i];
        [newPage setNAScore:self];
        [newPage setMargins:cBlock.tMargin :cBlock.bMargin
                           :cBlock.lMargin :cBlock.rMargin];
        [newPage setSize:cBlock.pageWidth :cBlock.pageHeight];
        [newPage createPageButtons:[pageViewList objectAtIndex:i]];
        [newPage createPageNumber];
        [newPage setHasSystemDividers:hasSystemDividers];
        [pageList addObject:newPage];
        cPage = i;
        [self createStaves:mCounter];
        aPage = [pageList objectAtIndex:i];
        [aPage resetBottomMargin];
        [[pageViewList objectAtIndex:i] setPageValues:0:[aPage firstMeasure]:0.0];
        mCounter = [aPage lastMeasure] + 1;
    }
    cPage = 0;
}
/************************/
- (void)getLastClefs
{
    register int i;
    ClefType *cType;
    NSMutableArray *lastCDList = [[mInfoList lastObject] clefDataList];
    for (i = 0; i < [lastCDList count]; i++) {
        if (i >= [cBlock.clefTypes count]) {
            cType = [[ClefType alloc] init];
            [cBlock.clefTypes addObject:cType];
        }
        [[cBlock.clefTypes objectAtIndex:i] setClefType:[[lastCDList objectAtIndex:i] lastClef]];
    }
}
/************************/
- (void)updateCBlockFrom:(int)mNum
{
	int i;
    ClefType *cType;
 	MeasureInfo *lastMInfo = [mInfoList objectAtIndex:mNum];
    NSMutableArray *lastCDList = [lastMInfo clefDataList];
    cBlock.numBeats = [lastMInfo tSBeats];
    cBlock.typeBeats = [lastMInfo typeBeats];
    cBlockEncodeNum = [lastMInfo encodeNum];
    cBlockEncodeDenom = [lastMInfo encodeDenom];
    cBlock.keySigTypes = [[lastMInfo keySigTypeList] mutableCopy];
    for (i = 0; i < [lastCDList count]; i++) {
        if (i >= [cBlock.clefTypes count]) {
            cType = [[ClefType alloc] init];
            [cBlock.clefTypes addObject:cType];
        }
        [[cBlock.clefTypes objectAtIndex:i] setClefType:[[lastCDList objectAtIndex:i] lastClef]];
    }	
}
/************************/
/************************/
- (void)addANewPageDuplicatingSystems
{
    int mCounter;
    int saveCPage = cPage;
    MeasureInfo *lastMInfo;
    PageView *newPageView;
    Page *newPage;
	System *system;
    Page *lastPage = [pageList lastObject];
    cPage = [[pageList lastObject] pageNumber];
    lastMInfo = [mInfoList lastObject];
    cBlock.numBeats = [lastMInfo tSBeats];
    cBlock.typeBeats = [lastMInfo typeBeats];
    cBlockEncodeNum = [lastMInfo encodeNum];
    cBlockEncodeDenom = [lastMInfo encodeDenom];
    cBlock.keySigTypes = [[lastMInfo keySigTypeList] mutableCopy];
    [self getLastClefs];
	cBlock.systemsPerPage = (int)[[lastPage systemList] count];
    newPageView = [[PageView alloc] initWithFrame:docRect];
    [newPageView setNAScore:self];
#ifdef NA_VERSION_3
	[newPageView setMenu:[CONTROLLER scoreMenu]];
#endif
    [newPageView setPageNumber:cPage + 1];
    [pageViewList addObject:newPageView];
    newPage = [[Page alloc] init];
    [newPage setPageNumber:cPage + 1];
    [newPage setNAScore:self];
    [newPage setMargins:[lastPage topMargin]
					   :[lastPage bottomMargin]:[lastPage leftMargin]
					   :[lastPage rightMargin]];
    [newPage setSize:[lastPage pageWidth]
					:[lastPage pageHeight]];
    [newPage createPageButtons:[pageViewList lastObject]];
    [newPage createPageNumber];
    [newPage setHasSystemDividers:hasSystemDividers];
    [pageList addObject:newPage];
    mCounter = [CPAGE lastMeasure] + 1;
    cPage++;
    [self createStaves:mCounter];
    [[pageList lastObject] resetBottomMargin];
    [[pageViewList lastObject] setPageValues:0:[CPAGE firstMeasure]:0.0];
    cPage--;
    cPage = saveCPage;
	if (multiPageDisplay) {
		[self addSinglePageView];
	}
	if (isNoteWriterScore) {
		system = [[[pageList lastObject] systemList] objectAtIndex:0];
		[[system lockButton] setState:YES];
		[[system topStaff] setRoutineCode:NO_LINE_STAFF];
		[[[pageList lastObject] pNumber] setIsVisible:NO];	
	}
	[jumpView updateView];
	[self updateMuteSoloButtonsOn:[pageList lastObject]];
	[self calcScoreDurations];
    [self checkStaffTypesOnNewPage];

}
/************************/
- (void)addANewPage
{
    int mCounter;
    int saveCPage = cPage;
    MeasureInfo *lastMInfo;
    PageView *newPageView;
    Page *newPage;
	System *system;
    Page *lastPage = [pageList lastObject];
    cPage = [[pageList lastObject] pageNumber];
    lastMInfo = [mInfoList lastObject];
    cBlock.numBeats = [lastMInfo tSBeats];
    cBlock.typeBeats = [lastMInfo typeBeats];
    cBlockEncodeNum = [lastMInfo encodeNum];
    cBlockEncodeDenom = [lastMInfo encodeDenom];
    cBlock.keySigTypes = [[lastMInfo keySigTypeList] mutableCopy];
    [self getLastClefs];
    newPageView = [[PageView alloc] initWithFrame:docRect];
    [newPageView setNAScore:self];
#ifdef NA_VERSION_3
	[newPageView setMenu:[CONTROLLER scoreMenu]];
#endif
    [newPageView setPageNumber:cPage + 1];
    [pageViewList addObject:newPageView];
    newPage = [[Page alloc] init];
    [newPage setPageNumber:cPage + 1];
    [newPage setNAScore:self];
    [newPage setMargins:[lastPage topMargin]
                                     :[lastPage bottomMargin]:[lastPage leftMargin]
                                     :[lastPage rightMargin]];
    [newPage setSize:[lastPage pageWidth]
                                  :[lastPage pageHeight]];
    [newPage createPageButtons:[pageViewList lastObject]];
    [newPage createPageNumber];
    [newPage setHasSystemDividers:hasSystemDividers];
    [pageList addObject:newPage];
    mCounter = [CPAGE lastMeasure] + 1;
    cPage++;
    [self createStaves:mCounter];
    [[pageList lastObject] resetBottomMargin];
    [[pageViewList lastObject] setPageValues:0:[CPAGE firstMeasure]:0.0];
    cPage--;
    cPage = saveCPage;
	if (multiPageDisplay) {
		[self addSinglePageView];
	}
	if (isNoteWriterScore) {
		system = [[[pageList lastObject] systemList] objectAtIndex:0];
		[[system lockButton] setState:YES];
		[[system topStaff] setRoutineCode:NO_LINE_STAFF];
		[[[pageList lastObject] pNumber] setIsVisible:NO];	
	}
	[jumpView updateView];
	[self updateMuteSoloButtonsOn:[pageList lastObject]];
	[self calcScoreDurations];
}
/*******************************/
- (void)createStaves:(int)mCounter
{
    int i;
    Page *aPage = [pageList objectAtIndex:cPage];
    float startY = cBlock.tMargin - cBlock.ptSize;
    [aPage setFirstMeasure:mCounter];
    [aPage setLastMeasure:mCounter + (cBlock.systemsPerPage * cBlock.measuresPerSystem) - 1];
    for (i = 0; i < cBlock.systemsPerPage; i++) {
        startY = [self addSystemOnPage:aPage :startY :mCounter];
        mCounter += cBlock.measuresPerSystem;
		startY += cBlock.staffSpacing;
        startY -= cBlock.systemSpacing;
    }
    [aPage resetMeasureRects];
}
/*******************************/
- (float)addSystemOnPage:(Page *)thePage :(float)startY :(int)mCounter
{
    System *lastSystem;
    PageView *pView;
    [thePage addSystem];
    [thePage setStartMeasure:mCounter];
    [thePage setMeasuresPer:cBlock.measuresPerSystem];
    lastSystem = [[thePage systemList] lastObject];
    [lastSystem initSystemSpine:cBlock.measuresPerSystem inScore:self];
    [self buildStaves:&startY :mCounter onPage:thePage];
    [mM addPageMeasures:cBlock.measuresPerSystem:cBlock.numBeats
                                     :cBlock.typeBeats:cBlock.keySigTypes :cBlock.stavesPerSystem
                       :cBlock.clefTypes :self :mCounter :lastSystem :cBlockEncodeNum :cBlockEncodeDenom];
    pView = [pageViewList objectAtIndex:[thePage pageNumber]];
    [lastSystem buildSystemSpine:cBlock.numBeats:cBlock.typeBeats
                                              :cBlock.barlineType:pView];
    [lastSystem createBrace:cBlock.braceType];
    [thePage resetPageMeasures];
    [self buildExistingKeySigInMeasure:mCounter];
    return startY;
}
/*******************************/
- (int)nextGStaff
{
    globalStaffCounter++;
    return globalStaffCounter;
}
/*******************************/
#ifdef NA_VERSION_3
- (int)globalStaffCounter
{
    return globalStaffCounter;
}
#endif
/*******************************/
- (void)adjustToPointSize:(float *)pos :(float)pSize
{
    float units;
    units = khRound(*pos / (pSize / 8));
    *pos =  ((pSize / 8) * units);
}
/*******************************/
- (void)checkNextMeasure
{
    int saveMNum;
    float saveBCounter;
    cMeasure++;
    if (cMeasure > [CPAGE lastMeasure]) {
#ifdef NA_VERSION_2
        if ([controller autoPageTurns]) {
#else
        if ([self autoPageTurns]) {
#endif
            saveMNum = cMeasure;
            saveBCounter = beatCounter;
            [self checkScroll];
            cMeasure = saveMNum;
            beatCounter = saveBCounter;
        }
        else {
            beatCounter = prevBeatCounter;
            cMeasure = prevMeasure;
        }
    }
    else if ([[self findSystemFromMeasure:cMeasure] firstMeasure] == cMeasure)
        [self setStaffNumberFromPrevious:cMeasure-1];
    [self displayMeasureNum];
}
/*******************************/
- (void)displayMeasureNum
{
    int count = [[mInfoList objectAtIndex:cMeasure] countMeasureNum];
    [measureOutlet setIntValue:cMeasure+1];
    [realMeasureOutlet setIntValue:count+[self startMeasureNumber]];
    
}
/*******************************/
- (void)goToNextMeasure
{
    int saveMNum;
    float saveBCounter;
    cMeasure++;
    if (cMeasure > [CPAGE lastMeasure]) {
        saveMNum = cMeasure;
        saveBCounter = beatCounter;
        [self checkScroll];
        cMeasure = saveMNum;
        beatCounter = saveBCounter;
    }
    else if ([[self findSystemFromMeasure:cMeasure] firstMeasure] == cMeasure)
        [self setStaffNumberFromPrevious:cMeasure-1];
   [self displayMeasureNum];
}
/*******************************/
- (void)goToPreviousMeasure
{
    int saveMNum;
    float saveBCounter;
    if (cMeasure > 0) {
        cMeasure--;
        [self displayMeasureNum];
        if (cMeasure < [CPAGE firstMeasure]) {
            saveMNum = cMeasure;
            saveBCounter = beatCounter;
            [self checkScroll];
            cMeasure = saveMNum;
            beatCounter = saveBCounter;
        }
        else if ([[self findSystemFromMeasure:cMeasure] lastMeasure] == cMeasure)
            [self setStaffNumberFromPrevious:cMeasure+1];
    }
}
/*******************************/
- (IBAction)setDisplaySize:(id)sender
{
}
/*******************************/
- (void)setPageScale:(float)perScale;
{
}
/*******************************/
- (BOOL)checkVABox:(NSPoint)cPos
{
//	if (multiPageDisplay) cPos.x += [[self cPageView] multiPageStartX];
    if ([self alignmentOn]) {
        if (NSPointInRect(cPos , [vABar getVABoxUp])) {
            [self shiftVAUp];
            return YES;
        }
        else if (NSPointInRect(cPos , [vABar getVABoxDown])) {
            [self shiftVADown];
            return YES;
        }
        else if (NSPointInRect(cPos , [vABar getBackBox])) {
            [self scoreStepBack];
            return YES;
        }
        else if (NSPointInRect(cPos, [vABar getSharpBox])) {
            [self scoreAccidentalUp];
            return YES;
        }
        else if (NSPointInRect(cPos,[vABar getFlatBox])) {
            [self scoreAccidentalDown];
            return YES;
        }
        else if (NSPointInRect(cPos,[vABar getRestBox])) {
            [self scoreInsertRest];
            return YES;
        }
        else if (NSPointInRect(cPos,[vABar getUndoBox])) {
            [[self undoer] undoLast];
            return YES;
        }
        else if (NSPointInRect(cPos , [vABar getGrabBox])) {
			if (multiPageDisplay) {
				[self dragVABarAcrossPages];
			}
            else [[self pageView] dragVABar];
            return YES;
        }
    }
    return NO;
}

/*******************************/
- (void)vaAdjust:(int)whichDir
{
    switch (whichDir) {
        case KEYARROW_UP: [self shiftVAUp]; break;
        case KEYARROW_DOWN: [self shiftVADown]; break;
        case KEYARROW_LEFT: [self scoreNextSubBeat:ARROW_UP]; break;
        case KEYARROW_RIGHT: [self scoreNextSubBeat:ARROW_DOWN]; break;
    }
}
/*******************************/
- (void)shiftVADown
{
	NWNoteWriterStaff *staff;
    System *system = [CPAGE systemFromMeasure:cMeasure];
	if (isNoteWriterScore) {
		staff = [CPAGE findNextNWStaff];
		[self setCursor];

	}
	else {
		if (staffNumber < [[system staffList] count] - 1) {
			staffNumber++;
			gStaffNumber = [[[system staffList] objectAtIndex:staffNumber] gStaffNum];
			cVoice = (gStaffNumber * voicesPerStaff) + stemDir;
			[self setControls];
		}
		[self setCursor];
		[self setStemDirFromVoice];
	}
}
/*******************************/
- (void)shiftVAUp
{
	NWNoteWriterStaff *staff;
    System *system = [CPAGE systemFromMeasure:cMeasure];
	if (isNoteWriterScore) {
		staff = [CPAGE findPreviousNWStaff];
		[self setCursor];
	}
	else {
		if (staffNumber > 0) {
			staffNumber--;
			gStaffNumber = [[[system staffList] objectAtIndex:staffNumber] gStaffNum];
			cVoice = (gStaffNumber * voicesPerStaff) + stemDir;
			[self setControls];
		}
		[self setCursor];
		[self setStemDirFromVoice];
	}
}
/*******************************/
- (id)findNextNoteAfter:(id)note
{
	int i;
	id nNote;
	id savedNote = nil;
	float savedBeat = 1000.0;
	Measure *vm;
	float bPos = [note beatPos];
	int mNum = [note measureNum];
	int staffNum = [[note staffAssoc] gStaffNum];

	for (i = (staffNum * voicesPerStaff); i < (staffNum * voicesPerStaff) + 3; ++i) {
		vm = [[voices objectAtIndex:i] objectAtIndex:mNum];
		nNote = [vm nextNoteAfter:bPos];
		if (nNote) {
			if ([nNote beatPos] < savedBeat) {
				savedBeat = [nNote beatPos];
				savedNote = nNote;
			}
		}
	}
	if (savedNote) return savedNote;
	else {
		mNum++;
		while (mNum < [mInfoList count]) {
			savedNote = [self findFirstNoteIn:mNum onStaff:staffNum];
			if (savedNote) return savedNote;
			mNum++;
		}
	}
	return nil;
}
/*******************************/
- (id)findFirstNoteIn:(int)mNum onStaff:(int)staffNum
{
	int i;
	id nNote;
	id savedNote = nil;
	Measure *vm;
	float savedBeat = 1000.0;
	for (i = (staffNum * voicesPerStaff); i <  (staffNum * voicesPerStaff) + 3; ++i) {
		vm = [[voices objectAtIndex:i] objectAtIndex:mNum];
		nNote = [vm nextUntiedNoteAfter:-1.0];
		if (nNote) {
			if ([nNote beatPos] < savedBeat) {
				savedBeat = [nNote beatPos];
				savedNote = nNote;
			}
		}
	}
	return savedNote;
}
/*******************************/
- (id)findNextNoteOrRestAfter:(id)note
{
	int i;
	id nNote;
	id savedNote = nil;
	float savedBeat = 1000.0;
	Measure *vm;
	float bPos = [note beatPos];
	int mNum = [note measureNum];
	int staffNum = [[note staffAssoc] gStaffNum];
	
	for (i = (staffNum * voicesPerStaff); i < (staffNum * voicesPerStaff) + 3; ++i) {
		vm = [[voices objectAtIndex:i] objectAtIndex:mNum];
		nNote = [vm nextNoteOrRestAfter:bPos];
		if (nNote) {
			if ([nNote beatPos] < savedBeat) {
				savedBeat = [nNote beatPos];
				savedNote = nNote;
			}
		}
	}
	if (savedNote) return savedNote;
	else {
		mNum++;
		while (mNum < [mInfoList count]) {
			savedNote = [self findFirstNoteOrRestIn:mNum onStaff:staffNum];
			if (savedNote) return savedNote;
			mNum++;
		}
	}
	return nil;
}
	
/*******************************/
- (id)findFirstNoteOrRestIn:(int)mNum onStaff:(int)staffNum
{
	int i;
	id nNote;
	id savedNote = nil;
	Measure *vm;
	float savedBeat = 1000.0;
	for (i = (staffNum * voicesPerStaff); i <  (staffNum * voicesPerStaff) + 3; ++i) {
		vm = [[voices objectAtIndex:i] objectAtIndex:mNum];
		nNote = [vm nextNoteOrRestAfter:-1.0];
		if (nNote) {
			if ([nNote beatPos] < savedBeat) {
				savedBeat = [nNote beatPos];
				savedNote = nNote;
			}
		}
	}
	return savedNote;
}
/*******************************/  // altered to work with ties properly
- (id)findNextNote
{
    id nextNote = [[[voices objectAtIndex:cVoice] objectAtIndex:cMeasure]
                   nextNoteAfter:beatCounter];
    if (nextNote == nil) {
        nextNote = [[[voices objectAtIndex:cVoice] objectAtIndex:cMeasure + 1]
                    firstNoteInMeasure];
    }
    return nextNote;
}
/*******************************/
- (void)moveToNextNote
{
    int newMNum;
    float newBCounter;
    prevBeatCounter = beatCounter;
    beatCounter = [[[voices objectAtIndex:cVoice] objectAtIndex:cMeasure]
                nextBeatPositionAfter:beatCounter];
    if (beatCounter == NO_BEAT_POS) {
        if (cMeasure == [mInfoList count] - 1) [self addANewPage];
        cMeasure++;
        beatCounter = [[[voices objectAtIndex:cVoice] objectAtIndex:cMeasure]
            firstBeatInMeasure];
    }
    if (beatCounter == NO_BEAT_POS) {
        cMeasure--;
        beatCounter = prevBeatCounter;
        [self incrementCursorBy:[[mInfoList objectAtIndex:cMeasure] getBeatSize]];
    }
    newMNum = cMeasure;
    newBCounter = beatCounter;
    [self checkScroll];
    beatCounter = newBCounter;
    cMeasure = newMNum;
    [self setCursor];
    [beatOutlet setFloatValue:beatCounter+1.0];
    [self displayMeasureNum];
}
/*******************************/
- (void)doCache:(NSRect)rect onSystem:(System *)sys
{
	PageView *pView;
	if (multiPageDisplay) {
		pView = [self viewFromSystem:sys];
		if (pView) [pView setNeedsDisplayInRect:rect];
	}
	else [[self documentView] setNeedsDisplayInRect:rect];
}
/*******************************/
- (void)doCache:(NSRect)rect
{
	if (multiPageDisplay) rect.origin.x += [[self cPageView] multiPageStartX];
    [[self documentView] setNeedsDisplayInRect:rect];
}
/*******************************/
- (void)doCache:(NSRect)rect onPage:(int)pNum
{
	PageView *page = [pageViewList objectAtIndex:pNum];
    [page setNeedsDisplayInRect:rect];
}
/*******************************/
- (void)doCache:(NSRect)rect onPageView:(PageView *)pView
{
    [pView setNeedsDisplayInRect:rect];
}
/*******************************/	
- (void)undrawCursor // NOW THIS DOES NOTHING - CHANGED JULY 16/99 - see SetCursor...
{
}
/*******************************/
- (void)undoCursor :(int)mNum :(int)sNum :(float)bPos
{
    int pNum = [[self findPageOfMeasure:mNum] pageNumber];
    System *system;
    NWStaff *staff;
    if (pNum != cPage) [self setScorePage:pNum];
    system = [self findSystemFromMeasure:mNum];
    staff = [[system staffList] objectAtIndex:sNum];
    [self repositionCursorOnStaff:staff atMeasure:mNum atBeat:bPos];
}
/*******************************/
- (void)repositionCursorOnStaff:(NWStaff *)theStaff atMeasure:(int)mNum atBeat:(float)bPos
{
    if (bPos != beatCounter || mNum != cMeasure || [theStaff staffNum] != staffNumber){
        cMeasure = mNum;
        staffNumber = [theStaff staffNum];
        gStaffNumber = [theStaff gStaffNum];
        beatCounter = bPos;
        cVoice = (gStaffNumber * voicesPerStaff) + stemDir;
        [self setCursor];
        [beatOutlet setFloatValue:beatCounter+1.0];
        [self displayMeasureNum];
    }
}
/*******************************/	
- (void)setAllControls
{
    [self displayMeasureNum];
    [pageOutlet setIntValue:cPage + 1];
    [beatOutlet setFloatValue:beatCounter + 1.0];
    [smartSlider setMaxValue:(double)[pageViewList count]];
    [smartSlider setIntValue:cPage + 1];
    [self setControls];
}
/*******************************/
- (void)setControls
{
    [staffOutlet setIntValue:staffNumber + 1];
    [staffIDOutlet setIntValue:gStaffNumber + 1];
    [[controller voiceIDOutlet] setIntValue:cVoice + 1];
    [[controller voiceOutlet] setIntValue:(cVoice % voicesPerStaff) + 1];
    [[[controller clavier] voiceDisplayer] setIntValue:(cVoice % voicesPerStaff)+ 1];
    [[[controller clavier] staffDisplayer] setIntValue:staffNumber + 1];
}
/*******************************/	
- (void)resetCursor
{
    System *system = [self findSystemFromMeasure:cMeasure];
    id staff;
    NSEnumerator *enumerator = [[system staffList] objectEnumerator];
    while ((staff = [enumerator nextObject])) {
        if (gStaffNumber == [staff gStaffNum]) {
            staffNumber = [staff staffNum];
            return; // added JULY 18/99
        }
    }
}
/*******************************/
- (int)getSNumWithGNum:(int)gNum from:(NSMutableArray *)staffList
{
    register int i = 0;
    id staff;
    NSEnumerator *enumerator = [staffList objectEnumerator];    
    while ((staff = [enumerator nextObject])) {
        if ([staff gStaffNum] == gNum) return i;
        i++;
    }
    return (int)[staffList count] - 1;
}
/*******************************/
- (void)setCursor
{

    NWStaff *whichS;
	NWNoteWriterStaff *whichNWS;
    MSpine *whichM;
    Page *aPage = [pageList objectAtIndex:cPage];
    PageView *aPageView = [pageViewList objectAtIndex:cPage];
	PageView *prevPageView = [vABar prevPageView];
    NSRect visRect;
    NSRect vARect;
    NSRect oldRect = [vABar bounds];
    System *system = [aPage systemFromMeasure:cMeasure];
    int sNum;
    if ([self alignmentOn]) {
		if (isNoteWriterScore && [aPage currentNWStaff]) {
			whichNWS = [aPage currentNWStaff];
			if (whichNWS) {
				whichM = [aPage getMSpine:cMeasure];
				scoreCursorPos = [aPage cursorPos];
				[vABar vANewPos:scoreCursorPos onStaff:(NWStaff *)whichNWS onPage:aPageView];
				if ([controller jumpToVABar] && [controller playingScore] != self) {
					visRect = [self documentVisibleRect];
					if (!NSIsEmptyRect(visRect)) {
						vARect = [vABar bounds];
						if (multiPageDisplay) vARect.origin.x += [aPageView multiPageStartX];
						vARect = NSInsetRect(vARect , -(CURSOR_OFFSET) , 0.0);
						if (!NSContainsRect(visRect, vARect)) {
							if (multiPageDisplay) {
								[[self documentView] scrollRectToVisible:vARect];
								[[self horizontalScroller] display];
								[[self verticalScroller] display];
							}
							else {
								[[self documentView] scrollRectToVisible:vARect];
								[[self horizontalScroller] display];
								[[self verticalScroller] display];
							}
						}
					}
				}				
			}
			if (multiPageDisplay) {
				if (prevPageView && prevPageView != aPageView) {
					[prevPageView setNeedsDisplayInRect:oldRect];
					[aPageView setNeedsDisplayInRect:[vABar bounds]];
				}
				else [aPageView setNeedsDisplayInRect:NSUnionRect(oldRect,[vABar bounds])];
			}
			else  [[self documentView] setNeedsDisplayInRect:NSUnionRect(oldRect,[vABar bounds])];			
		}
		else {
			sNum = [vABar staffNum];
			staffNumber = [self getSNumWithGNum:gStaffNumber from:[system staffList]];
			whichS = [[system staffList] objectAtIndex:staffNumber];
			gStaffNumber = [whichS gStaffNum];
			cVoice = (gStaffNumber * voicesPerStaff) + stemDir;
			[self setControls];
			whichM = [aPage getMSpine:cMeasure];
			scoreCursorPos = [whichS x1] + [whichM getBeatPos:beatCounter];
			[vABar vANewPos:scoreCursorPos onStaff:whichS onPage:aPageView];
			if (sNum != [vABar staffNum]) [controller updateStaffNumbers:[vABar gStaffNum]];
			if ([controller jumpToVABar] && [controller playingScore] != self) {
				visRect = [self documentVisibleRect];
				if (!NSIsEmptyRect(visRect)) {
					vARect = [vABar bounds];
					if (multiPageDisplay) vARect.origin.x += [aPageView multiPageStartX];
					vARect = NSInsetRect(vARect , -(CURSOR_OFFSET) , 0.0);
					if (!NSContainsRect(visRect, vARect)) {
						if (multiPageDisplay) {
							[[self documentView] scrollRectToVisible:vARect];
							[[self horizontalScroller] display];
							[[self verticalScroller] display];
						}
						else {
							[[self documentView] scrollRectToVisible:vARect];
							[[self horizontalScroller] display];
							[[self verticalScroller] display];
						}
					}
				}
			}
			if (multiPageDisplay) {
				if (prevPageView && prevPageView != aPageView) {
					[prevPageView setNeedsDisplayInRect:oldRect];
					[aPageView setNeedsDisplayInRect:[vABar bounds]];
				}
				else [aPageView setNeedsDisplayInRect:NSUnionRect(oldRect,[vABar bounds])];
			}
			else  [[self documentView] setNeedsDisplayInRect:NSUnionRect(oldRect,[vABar bounds])];
		}
	}
	[jumpView updateView];
    [controller passToCypherView:cMeasure :beatCounter];
}
/*******************************/
/*******************************/	
- (void)setCursorNoScroll
{
    NWStaff *whichS;
    MSpine *whichM;
    Page *aPage = [pageList objectAtIndex:cPage];
    PageView *aPageView = [pageViewList objectAtIndex:cPage];
	PageView *prevPageView = [vABar prevPageView];
    NSRect oldRect = [vABar bounds];
    System *system = [aPage systemFromMeasure:cMeasure];
    int sNum;
#ifdef NA_VERSION_2
    if ([controller alignmentOn]) {
#else
		if ([self alignmentOn]) {
#endif
		sNum = [vABar staffNum];
        staffNumber = [self getSNumWithGNum:gStaffNumber from:[system staffList]];
        whichS = [[system staffList] objectAtIndex:staffNumber];
        gStaffNumber = [whichS gStaffNum];
        cVoice = (gStaffNumber * voicesPerStaff) + stemDir;
        [self setControls];
        whichM = [aPage getMSpine:cMeasure];
        scoreCursorPos = [whichS x1] + [whichM getBeatPos:beatCounter];
		[vABar vANewPos:scoreCursorPos onStaff:whichS onPage:aPageView];
#ifdef NA_VERSION_2
		if (sNum != [vABar staffNum]) [controller updateStaffNumbers:[vABar staffNum]];
#else
        if (sNum != [vABar staffNum]) [controller updateStaffNumbers:[vABar gStaffNum]];
#endif
		if (multiPageDisplay) {
			if (prevPageView && prevPageView != aPageView) {
				[prevPageView setNeedsDisplayInRect:oldRect];
				[aPageView setNeedsDisplayInRect:[vABar bounds]];
			}
			else [aPageView setNeedsDisplayInRect:NSUnionRect(oldRect,[vABar bounds])];
		}
		else  [[self documentView] setNeedsDisplayInRect:NSUnionRect(oldRect,[vABar bounds])];
    }
    // KAH ADDED THIS....
    [controller passToCypherView:cMeasure :beatCounter];

}
/*******************************/	
- (float)getXPosFromBeatPos:(float)beatPos inMeasure:(int)measure;
{
    id thePage = [self findPageOfMeasure:measure];
    id whichS = [thePage staffFromMeasure:measure num:0];
    id whichM = [thePage getMSpine:measure];
    return [whichS x1] + [whichM getBeatPos:beatPos];
}
/*******************************/
- (void)drawVABar
{
 #ifdef NA_VERSION_2
    if ([controller alignmentOn]) {
#else
	if ([self alignmentOn]) {
#endif
		[vABar drawVABar:cMeasure :beatCounter];
	}
}
/*******************************/
- (void)drawCursor
{
}
/*******************************/
- (void)resetCursorRects
{
    NSRect visible = [[self documentView] bounds];
	visible.size.height *= pageScale;
	visible.size.width *= pageScale;
    if (!NSIsEmptyRect(visible)) {
        [self addCursorRect:visible cursor:currentCursor];
		visible = [[self horizontalScroller] frame];
		visible.size.width += visible.size.height;
		[self addCursorRect:visible cursor:[NSCursor arrowCursor]];
		[self addCursorRect:[[self verticalScroller] frame] cursor:[NSCursor arrowCursor]];
		if ([self verticalRulerView]) {
			[self addCursorRect: [[self verticalRulerView] frame] cursor:[NSCursor arrowCursor]];
			[self addCursorRect: [[self horizontalRulerView] frame] cursor:[NSCursor arrowCursor]];
		}
    }	
}
/*******************************/
- (void)adjustAllDoubleSlursEndingInMeasure:(int)theMeasure
{
    System *system = [self findSystemFromMeasure:theMeasure];
    int startM = [system firstMeasure];
    int endM = theMeasure;
    int i;
    NSMutableArray *aVoice;
    NWImage *note;
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *nEnumerator;
    if (endM > startM) {
        while ((aVoice = [enumerator nextObject])) {
            for (i = startM; i <= endM; ++i) {
                nEnumerator = [[[aVoice objectAtIndex:i] noteList] objectEnumerator];
                while ((note = [nEnumerator nextObject])) {
                    if ([note routineCode] == DOUBLESLUR) [note adjustToSpine];
                }
            }
        }	
    }
}
/*******************************/
- (void)adjustAllFreeGraphicsInMeasure:(int)theMeasure
{
    System *system = [self findSystemFromMeasure:theMeasure];
    int startM = [system firstMeasure];
    int endM = theMeasure;
    int i;
    NSMutableArray *aVoice;
    NWImage *note;
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *nEnumerator;
    if (endM > startM) {
        while ((aVoice = [enumerator nextObject])) {
            for (i = startM; i <= endM; ++i) {
                nEnumerator = [[[aVoice objectAtIndex:i] noteList] objectEnumerator];
                while ((note = [nEnumerator nextObject])) {
                    if ([note routineCode] == FREEGRAPHIC) [note adjustToSpine];
                }
            }
        }	
    }
}
/*******************************/
- (void)adjustAllBPFEndingInMeasure:(int)theMeasure
{
	NSEnumerator *enum1 = [bpfList objectEnumerator];
	id bpfImage;
	while ((bpfImage = [enum1 nextObject])) {
		if ([bpfImage measureNum2] == theMeasure) {
			[bpfImage setX2FromBeatPos];
		}
	}
}
/*******************************/
// this is destructive -- since the adjustToSpine routine can alter the splitGraphicsList count..
    
- (void)spineAdjustAllSplitGraphicsCrossing:(int)mNum
{
    NSMutableArray *copyArray = [[NSMutableArray alloc]  initWithCapacity:[splitGraphicList count]];                                 
    [copyArray addObjectsFromArray:splitGraphicList];
	NSEnumerator *enum1 = [copyArray objectEnumerator]; 
	id gImage;
    
	while ((gImage = [enum1 nextObject])) {
		if ([self imageCrossesMeasure:gImage :mNum]) {
			[gImage adjustToSpine]; 
		}	
	}
    [copyArray removeAllObjects];
}
/*******************************/
- (void)spineAdjustAllSplitGraphicsCrossingSystem:(System *)sys
{
    NSMutableArray *copyArray = [[NSMutableArray alloc]  initWithCapacity:[splitGraphicList count]];
    [copyArray addObjectsFromArray:splitGraphicList];
	NSEnumerator *enum1 = [copyArray objectEnumerator]; 
	id gImage;
	while ((gImage = [enum1 nextObject])) {
		if ([self imageCrossesSystem:gImage :sys]) {
			[gImage adjustToSpine];
		}	
	}
    [copyArray removeAllObjects];
}
/*******************************/
- (void)staffAdjustAllSplitGraphicsCrossing:(int)mNum
{
	NSEnumerator *enum1 = [splitGraphicList objectEnumerator];
	id gImage;
	while ((gImage = [enum1 nextObject])) {
		if ([self imageCrossesMeasure:gImage :mNum]) {
			[gImage adjustToStaff];
		}	
	}
}
/*******************************/
- (void)staffAdjustAllSplitGraphicsCrossingSystem:(System *)sys
{
	NSEnumerator *enum1 = [splitGraphicList objectEnumerator];
	id gImage;
	while ((gImage = [enum1 nextObject])) {
		if ([self imageCrossesSystem:gImage :sys]) {
			[gImage adjustToStaff];
		}	
	}
}
/*******************************/
- (void)drawCrescOnPage:(Page *)page
{
	int sNum = [page firstMeasure];
	int eNum = [page lastMeasure];
	NSEnumerator *enum1 = [splitGraphicList objectEnumerator];
	id gImage;
	if (drawCounter != lastDrawCounter) {
		while ((gImage = [enum1 nextObject])) {
			if ([gImage isSplit] == SPLIT_DECRESC) {
				if ([gImage measureNum2] > eNum) {}
				else if ([gImage measureNum] < sNum) {}
				else {
					if ([gImage measureNum] > eNum) [gImage drawImage];
				}
			}
			else if ([gImage isSplit] == SPLIT_CRESC) {
				if ([gImage measureNum] > eNum) {}
				else if ([gImage measureNum2] < sNum) {}
				else {
					if ([gImage measureNum] < sNum) [gImage drawImage];
				}
			}
		}
	}
	lastDrawCounter = drawCounter;
}
/*******************************/
- (void)adjustNotesInMeasure:(int)theMeasure
{
#ifdef SMART_CRESC
#endif
    NSMutableArray *aVoice;
    id note;
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *nEnumerator;
    while ((aVoice = [enumerator nextObject])) {
        nEnumerator = [[[aVoice objectAtIndex:theMeasure] noteList] objectEnumerator];
        while ((note = [nEnumerator nextObject])){
            [note adjustToSpine];
        }
    }	
	[self spineAdjustAllSplitGraphicsCrossing:theMeasure];
	[self adjustAllBPFEndingInMeasure:theMeasure];
	[self adjustAllDoubleSlursEndingInMeasure:theMeasure];
    [self adjustAllFreeGraphicsInMeasure:theMeasure];
    [[mInfoList objectAtIndex:theMeasure] adjustKeySig];
}
/*******************************/
- (void)adjustSplitCrescTrillCrossing:(int)mNum startingAt:(int)sNum
{
	NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *nEnumerator;
	NSMutableArray *aVoice;
	id note;
	int i;
    while ((aVoice = [enumerator nextObject])) {
		for (i = sNum; i < mNum; ++i) {
			nEnumerator = [[[aVoice objectAtIndex:i] noteList] objectEnumerator];
       		while ((note = [nEnumerator nextObject])) {
				if (isAGraphic([note routineCode])) {
					if ([note isSplitGraphic]) {
						if ([self imageCrossesMeasure:note :mNum]) {
							[note adjustToSpine];
						}
					}
				}
			}
        }
    }
}
/*******************************/
- (void)adjustGraphicsInMeasure:(int)mNum
{
    NSMutableArray *aVoice;
    id note;
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *nEnumerator;
    while ((aVoice = [enumerator nextObject])) {
        nEnumerator = [[[aVoice objectAtIndex:mNum] noteList] objectEnumerator];
        while ((note = [nEnumerator nextObject])){
            if (isAGraphic([note routineCode])) [note adjustToSpine];
        }
    }
}
/*******************************/
- (void)adjustNotesInMeasure:(int)mNum from:(float)bPos
{
    NSMutableArray *aVoice;
    id note;
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *nEnumerator;
    while ((aVoice = [enumerator nextObject])) {
        nEnumerator = [[[aVoice objectAtIndex:mNum] noteList] objectEnumerator];
        while ((note = [nEnumerator nextObject])){
            if ([note beatPos] >= bPos) {
                [note adjustToSpine];
            }
        }
    }
}
/*******************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/*******************************/
- (void)shiftPage:(int)pNum
{
    int oldPage = cPage;
    if (pNum != cPage) {
        [self saveOldPageValues];
        [self clearCache];
//    [[pageViewList objectAtIndex:cPage] removeEditRect];  // JUNE 19/01 removed
        if (pNum < 0) cPage = 0;
        else if (pNum >= [pageList count]) cPage = (int)[pageList count] - 1;
        else cPage = pNum;
        
        [self deselectTextOnPage:oldPage]; // ADDED JULY28/01
        
		[self setDocumentView];
		[self checkScale];
		[self getNewPageValues];
	
		if (multiPageDisplay) {
			[self locatePage:cPage];	
		}
		else [self setCursor];
        [self setTitle];

        if (!multiPageDisplay) [[self pageView] updateRuler];
        [[self horizontalScroller] display];
        [[self verticalScroller] display];
        [controller doOverview];
        [[self window] makeFirstResponder:self];
        [self setAllControls];
    }
}
/*******************************/
- (void)jumpPage:(int)pNum
{
    int oldPage = cPage;
    [self hideEditMenu];
    if (!isScrolling) {
        isScrolling = YES;
		if (multiPageDisplay && [[controller player] scorePlaying] && [[controller getPreferences] flashType] == FLASH_SUBBEAT) {
			if (oldPage == pNum-1) {
				[[self cPageView] drawLastLocation];
				[[self cPageView] resetCursorRect];  // set the cursor rect to offscreen...
			}
			else if (pNum > 0 && pNum != cPage+1) {
				[[pageViewList objectAtIndex:pNum-1] drawLastLocation];
				[[pageViewList objectAtIndex:pNum-1] resetCursorRect];  // set the cursor rect to offscreen...			
			}
		}
		else {
//			if (oldPage != pNum) {
//				[[pageViewList objectAtIndex:oldPage] drawLastLocation];
//				[[pageViewList objectAtIndex:oldPage] resetCursorRect];  		
//			}
			if (pNum > 0) {
				[[pageViewList objectAtIndex:pNum-1] drawLastLocation];
				[[pageViewList objectAtIndex:pNum-1] resetCursorRect];  		
			}
		}
        [self saveOldPageValues];
        [self clearCache];
        if (pNum < 1) cPage = 0;
        else if (pNum > [pageList count] - 1) cPage = (int)[pageList count] - 1;
        else cPage = pNum;
		
//		[[self cPageView] resetCursorRect];  // set the cursor rect to offscreen...
		
        [pageOutlet setIntValue:cPage+1];
        [smartSlider setIntValue:cPage + 1];
        
        [self deselectTextOnPage:oldPage]; // ADDED JULY28/01
        
		[self setDocumentView];
		[self checkScale];
		[self getNewPageValues];
	
		if (multiPageDisplay) {
			[self locatePage:cPage];	
		}
		else [self setCursor];
        [self setTitle];
        if (!multiPageDisplay) [[self pageView] updateRuler];
        [[self horizontalScroller] display];
        [[self verticalScroller] display];
        [controller doOverview];
        [[self window] makeFirstResponder:self];
        [self setAllControls];
        isScrolling = NO;
    }
}
/*******************************/
- (void)setScorePage:(int)pNum
{
    int oldPage = cPage;
    [self saveOldPageValues];
    [self clearCache];
    if (pNum < 1) cPage = 0;
    else if (pNum > [pageList count] - 1) cPage = (int)[pageList count] - 1;
    else cPage = pNum;
    [pageOutlet setIntValue:cPage+1];
    [smartSlider setIntValue:cPage + 1];        
    [self deselectTextOnPage:oldPage]; // ADDED JULY28/01
	[self setDocumentView];
	[self checkScale];
	[self getNewPageValues];

	if (multiPageDisplay) {
		[self locatePage:cPage];	
	}
	else [self setCursor];
	[self setTitle];
    if (!multiPageDisplay) [[self pageView] updateRuler];
    [[self horizontalScroller] display];
    [[self verticalScroller] display];
    [self setAllControls];
    [controller doOverview];
    [[self window] makeFirstResponder:self];
}
/*******************************/
- (void)setScoreStaff:(int)staff
{
    if (staff < 1) staffNumber = 0;
    else if (staff > [[[CPAGE systemFromMeasure:cMeasure] staffList] count] - 1)
        staffNumber = (int) [[[CPAGE systemFromMeasure:cMeasure] staffList] count] - 1;
    else staffNumber = staff - 1;
    [staffOutlet setIntValue:staffNumber+1];
    [self setCursor];
}
/*******************************/
- (void)setScoreMeasure:(int)measure
{
    cMeasure = (measure > 0 ? measure - 1 : 0);
    [self displayMeasureNum];
    [self setCursor];
}
/*******************************/
- (float)getBeatMax:(int)mNum
{
    return (float)[[mInfoList objectAtIndex:mNum] numBeats];
}
/*******************************/
- (void)setBeatCounter:(float)bPos
{
    if (bPos < 0.0) beatCounter = 0.0;
    else beatCounter = bPos;
    [beatOutlet setFloatValue:beatCounter + 1.0];
}
/*******************************/
- (void)setScoreBeat:(float)beat
{
    if (beat < 0.0) beatCounter = -1.0;
    else if (beat > (float)[[mInfoList objectAtIndex:cMeasure] numBeats] + 1.0)
        beatCounter = (float)[[mInfoList objectAtIndex:cMeasure] numBeats];
    else beatCounter = (beat - 1.0);
    [beatOutlet setFloatValue:beatCounter + 1.0];
    [self setCursor];
}
/*******************************/
- (void)scoreNextSubBeat:(int)direction
{
    float newBeatPos;
	Page *aPage;
    MSpine *theSpine = [self spineFromMeasure:cMeasure];
    prevBeatCounter = beatCounter;
	if ([[vABar currentStaff] isKindOfClass:[NWNoteWriterStaff class]]) {
		aPage = CPAGE;
		newBeatPos = [aPage cursorPos] + ([[vABar currentStaff] pointSize] * .25 * -direction);
		if (newBeatPos < 6.0) newBeatPos = 6.0;
		if (newBeatPos > [self width] - 48.0) newBeatPos = [self width] - 48.0;
		[aPage setCursorPos:newBeatPos];
	}
	else {
		if (direction == ARROW_DOWN) {
			newBeatPos = [theSpine beatPointAfter:beatCounter];
			if (newBeatPos == NO_BEAT_POINT) [self nextBeat];
			else beatCounter = newBeatPos;
		}
		else {
			if (beatCounter == 0.0) {
				[self previousBeat];
				theSpine = [self spineFromMeasure:cMeasure];
				beatCounter = [theSpine lastPointInMeasure];
				[self displayMeasureNum];

			}
			else {
				newBeatPos = [theSpine beatPointBefore:beatCounter];
				if (newBeatPos == NO_BEAT_POINT) [self previousBeat];
				else beatCounter = newBeatPos;
			}
		}
		[beatOutlet setFloatValue:beatCounter + 1.0];
	}
    [self setCursor];
}	
/*******************************/
- (void)nextBeat
{
    int maxBeats;
    beatCounter = floor(beatCounter) + 1.0;
    maxBeats = [[mInfoList objectAtIndex:cMeasure] numBeats];
    if (beatCounter >= (float)maxBeats) {
        beatCounter -= (float)maxBeats;
        [self goToNextMeasure];
    }
}
/*******************************/
- (void)previousBeat
{
    if (fmod(beatCounter, 1.0) == 0.0) beatCounter -= 1.0;
    else beatCounter = floor(beatCounter);
    if (beatCounter < 0.0) {
        [self goToPreviousMeasure];
        beatCounter = (float)([[mInfoList objectAtIndex:cMeasure] numBeats] - 1);
    }
}
/*******************************/
- (void)scoreNextBeat:(int)direction
{
    prevBeatCounter = beatCounter;
    if (direction == ARROW_DOWN) [self nextBeat];
    else [self previousBeat];
    [beatOutlet setFloatValue:beatCounter + 1.0];
    [self setCursor];
}
/*******************************/
- (void)scoreNextPage:(int)direction;
{
    if (direction < 0)
        [self nextPage];
    else [self previousPage];
}		
/*******************************/
- (void)scoreNextMeasure:(int)direction
{
    prevMeasure = cMeasure;
    if (direction == ARROW_DOWN)
        [self goToNextMeasure];
    else [self goToPreviousMeasure];
    beatCounter = 0.0;
    [beatOutlet setFloatValue:beatCounter + 1.0];
    [self setCursor];
}
/*******************************/
- (void)scoreCrossStaff:(int)direction
{
    int	saveVoice = cVoice;
    int saveStemDir = stemDir;
    [self scoreNextStaff:direction];
    cVoice = saveVoice;
    stemDir = saveStemDir;
    [self setControls];
    [self setStemDirFromVoice];
}
/*******************************/
- (void)scoreNextStaff:(int)direction
{
    if (direction == ARROW_DOWN)
        [self shiftVADown];
    else [self shiftVAUp];
}	
/*******************************/
- (void)scoreNextVoice:(int)direction
{
    if (direction == ARROW_DOWN)
        cVoice = ((cVoice + 1) % voicesPerStaff) +
            ((cVoice / voicesPerStaff) * voicesPerStaff);
    else {
        cVoice = ((cVoice - 1) % voicesPerStaff) +
        ((cVoice / voicesPerStaff) * voicesPerStaff);
        if (cVoice < 0) cVoice += voicesPerStaff;
    }
    [self setControls];
    [self setStemDirFromVoice];
}	
/*******************************/
- (void)setScoreVoice:(int)voice;
{
    cVoice = (voice > 0 ? voice - 1 : 0);
    cVoice = (cVoice < [voices count] ? cVoice : (int)[voices count] - 1);
    [self setCursor];
}
/*******************************/
- (void)scoreStepBack
{
    Page *page;
    beatCounter = prevBeatCounter;
    if (prevMeasure != cMeasure) {
        cMeasure = prevMeasure;
        page = [self findPageOfMeasure:cMeasure];
        if ([page pageNumber] != cPage) {
            [self shiftPage:[page pageNumber]];
        }
    }
    [self setCursor];
    [self setAllControls];
}
/*******************************/
- (NSMutableArray *)voices
{
    return voices;
}
/*******************************/
- (Page *)page
{
    if ([pageList count]) return [pageList objectAtIndex:cPage];
    else return nil;
}
/*******************************/
- (void)drawVoicesInMeasure:(int)mNum
{
    NSMutableArray *aVoice;
    NSEnumerator *enumerator = [voices objectEnumerator];
    while ((aVoice = [enumerator nextObject])) {
        [[aVoice objectAtIndex:mNum] drawMeasure];
    }
    [[mInfoList objectAtIndex:mNum] drawMeasureNumber];
}
/*******************************/
- (void)drawGraphicsInMeasure:(int)mNum
{
    NSMutableArray *aVoice;
    NSEnumerator *enumerator = [voices objectEnumerator];
    while ((aVoice = [enumerator nextObject])) {
        [[aVoice objectAtIndex:mNum] drawGraphics];
    }
}
/*******************************/
- (void)drawBGraphicsFromMeasure:(int)fMeasure to:(int)lMeasure
{
    NSMutableArray *aVoice;
    id image, measure;
    int countM;
    register int i;
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *mEnumerator, *nEnumerator;
    while ((aVoice = [enumerator nextObject])) {
        mEnumerator = [aVoice objectEnumerator];
        for (i = 0; i < fMeasure; i++) measure = [mEnumerator nextObject];
        countM = fMeasure;
        while (countM <= lMeasure && (measure = [mEnumerator nextObject])) {
			if (![measure hidden]) {
				nEnumerator = [[measure noteList] objectEnumerator];
				while ((image = [nEnumerator nextObject])) {
					if (isADrawOrImportGraphic([image routineCode])) {
						if (![image atFront]) {
							[image drawImage];
						}
					}
				}
			}
            countM++;
        }
    }
}
/*******************************/
- (void)loadQTData:(BoolArray *)array
{
    register int i;
	for (i = 0; i < NEW_MAX_STAVES; i++) {
		(*array)[i] = [self qtOnStaffID:i];
	}
}
/*******************************/
/**** FIX THIS TO REFLECT NEW TEMPO TREATMENT *********/
- (void)playSelectedNotes:(NSMutableArray *)eList
{
    register int i;
    int trans = 0;
    int vel;
    id firstNote, note;
    float startTime, theDur, sTime;
    float maxTime = 0.0;
    int maxMNum = 0;
    Player *thePlayer = [controller player];
    Editor *editor = [controller editor];
    NSEnumerator *enumerator;
    savePage = cPage;
    if ([controller midiProc] == KEYBOARD) [thePlayer stopKeyboardPlayer];
    if ([thePlayer scorePlaying]) [thePlayer stopScore];
    else {
        [editor sortNotes:eList];
        firstNote = [editor firstNoteOrLute:eList];
        if (firstNote) {
 //            startTime = [editor countDurFrom:0 :0.0 to:firstNote inScore:self];
            startTime = [editor calcDurFrom:0: 0.0 to:[firstNote measureNum] :0.0 inScore:self];

            tempo = [[controller tempoOutlet] floatValue];
            
            [thePlayer clearPerformer];
            [thePlayer initializeScore:tempo :[scoreName lastPathComponent]];
            [self readPerformanceDataFrom:[firstNote measureNum] with:&perfArray];
           
            [self buildDynamicsFrom:[firstNote measureNum] :&perfArray withDelay:0.0];

//           if ([controller quicktimeOn]) {
//               [self loadMidiSettings];
//            }
            for (i = 0; i < [voices count]; i++) {
                [thePlayer setupVoice:i :self];
            }
            enumerator = [eList objectEnumerator];
            while ((note = [enumerator nextObject])) {
                  if (isAnyNote([note routineCode])) {
                    trans = [self playbackTransAt:([note voiceNum] /
                                                         voicesPerStaff)];
                    sTime = [editor countDurFrom:0 :0.0 to:note inScore:self] - startTime;
                    theDur = [note midiDuration];
                    vel = [self getVelocity:note];
                    if (theDur > 0.0 && ![note isMuted]) {
                        [thePlayer addANote:note :[note keyNote] + [note transInterval] + trans :theDur :vel
                                         at:sTime inVoice:[note voiceNum] inScore:self];
                        maxTime = (sTime > maxTime ? sTime : maxTime);
                        maxMNum = (maxMNum > [note measureNum] ? maxMNum : [note measureNum]);

                    }
                }
                else if (([note routineCode] == LUTECHAR && [note luteType] ==
                         LUTE_NOTE) || [note routineCode] == TABCHAR) {
                    theDur = [note midiDuration];
                    trans = [self playbackTransAt:([note voiceNum] /
                                                         voicesPerStaff)];
                    sTime = [editor countDurFrom:0 :0.0 to:note inScore:self] - startTime;
                    if (theDur > 0.0) {
                        [thePlayer addANote:note :[note lutePitch] + trans :theDur
                                           :DEF_VEL at:sTime inVoice:[note voiceNum] inScore:self];
                        maxTime = (sTime > maxTime ? sTime : maxTime);
                        maxMNum = (maxMNum > [note measureNum] ? maxMNum : [note measureNum]);
                    }
 
                    
                    else if ([note routineCode] == CYPHER || [note routineCode] == ANCIENT) {
                        float bMult = [[mInfoList objectAtIndex:[note measureNum]] beatMultiplier];
                        [note addNotes:thePlayer :trans :startTime :bMult :[note voiceNum] :self];
                        maxTime = (sTime > maxTime ? sTime : maxTime);
                        maxMNum = (maxMNum > [note measureNum] ? maxMNum : [note measureNum]);
                     }
                    
                    
                    else if ([note routineCode] == MAXTEXT &&
                             [controller activity] != SAVING_FILE &&
                             [controller shouldPlayMax]) {
                        sTime = [editor countDurFrom:0 :0.0 to:note inScore:self] - startTime;
                        [thePlayer addMax:note inVoice:i at:sTime];
                        maxTime = (sTime > maxTime ? sTime : maxTime);
                        maxMNum = (maxMNum > [note measureNum] ? maxMNum : [note measureNum]);
                    }
                    else if ([note routineCode] == IMPORT_BPF &&
                             [controller activity] != SAVING_FILE &&
                             [controller shouldPlayMax]) {
                        sTime = [editor countDurFrom:0 :0.0 to:note inScore:self] - startTime;
                        [note scheduleBPFInPlaybackinVoice:i :0.0 :tempo :startTime withPlayer:thePlayer];
						maxTime = (sTime > maxTime ? sTime : maxTime);
                        maxMNum = (maxMNum > [note measureNum] ? maxMNum : [note measureNum]);
                    }
                    else if ([note routineCode] == PATCHCHANGE) {
                        sTime = [editor countDurFrom:0 :0.0 to:note inScore:self] - startTime;
                        [thePlayer sendPatchChange:[note patchNumber]
                                           inVoice:[note voiceNum] at:sTime];
                        maxTime = (sTime > maxTime ? sTime : maxTime);
                        maxMNum = (maxMNum > [note measureNum] ? maxMNum : [note measureNum]);
                   }
                    else if ([note routineCode] == BANKCHANGE) {
                        sTime = [editor countDurFrom:0 :0.0 to:note inScore:self] - startTime;
                        [thePlayer sendBankChange:[note patchNumber]
                                           inVoice:[note voiceNum] at:sTime];
                        maxTime = (sTime > maxTime ? sTime : maxTime);
                        maxMNum = (maxMNum > [note measureNum] ? maxMNum : [note measureNum]);
                    }
					else if ([note routineCode] == KEYSWITCH) {
                        sTime = [editor countDurFrom:0 :0.0 to:note inScore:self] - startTime;
                        [thePlayer sendKeySwitch:[note patchNumber]
										  inVoice:[note voiceNum] at:sTime];
                        maxTime = (sTime > maxTime ? sTime : maxTime);
                        maxMNum = (maxMNum > [note measureNum] ? maxMNum : [note measureNum]);
                    }
					else if ([note routineCode] == CONTROLLERDATA) {
                        sTime = [editor countDurFrom:0 :0.0 to:note inScore:self] - startTime;
                        [thePlayer sendControllerValue:[note patchNumber] :[note controllerNum] 
								inVoice:[note voiceNum] atTime:sTime];
                        maxTime = (sTime > maxTime ? sTime : maxTime);
                        maxMNum = (maxMNum > [note measureNum] ? maxMNum : [note measureNum]);
                    }
				}
            }
        }
        [[controller player] addLastMessageAt:maxTime + ((float)(tempo * FINAL_DELAY)) / SECONDS + 2.0];
        
        if ([self shouldUseTempoMap])
            [self  addModifiedTempoFrom:[firstNote measureNum] :maxMNum withDelay:0.0 :&perfArray];
        else
            [[controller player] addTempoChange:tempo at:0.0];
        [self addContimbreDynamics];
        [[controller player] sortScore];
        [[controller player] startScore:tempo :0.0 :self];
    }
}
/*******************************/
- (void)recordAllVoicesFrom:(int)mNum into:(NSString *)recordPath withType:(int)fileType
{
	int pNum;
	int mode = [controller midiProc];
 	if (mode == PLAYBACK_HALTED) [controller forcePlayButtonsOff];
	else {
		if (mode == KEYBOARD)
			[[controller player] stopKeyboardPlayer];
		if ([[controller player] scorePlaying]) {
			[[controller player] stopScore];
			[self jumpTempViewInMode:whatFlag];
		}
		else {
			if ([tempView currentView] != PLAY_TEMPVIEW) [tempView jumpViewTo:PLAY_TEMPVIEW];
			[self createAllVoicesFrom:mNum withDelay:START_DELAY];
			if ([controller shouldScrollOnPlayback]) {
				if(mNum < [[self page] firstMeasure] ||
				   mNum > [[self page] lastMeasure]) {
					pNum = [[self findPageOfMeasure:mNum] pageNumber];
					[self setScorePage:pNum];
				}
			}
			[[controller player] startRecordingWithPath:recordPath andType:fileType];
			
			[[controller player] startScore:tempo :START_DELAY :self];
		}
	}
}
/*******************************/
- (void)jumpStartAllVoicesFrom:(int)mNum
{
	int pNum;
	int mode = [controller midiProc];
	if (mode == KEYBOARD) [[controller player] stopKeyboardPlayer];
	if ([[controller player] scorePlaying]) {
		[[controller player] stopScore];
		[self jumpTempViewInMode:whatFlag];
	}
	else {
		if ([tempView currentView] != PLAY_TEMPVIEW) [tempView jumpViewTo:PLAY_TEMPVIEW];
		[self createAllVoicesFrom:mNum withDelay:START_DELAY];
		if ([controller shouldScrollOnPlayback]) {
			if(mNum < [[self page] firstMeasure] ||
			   mNum > [[self page] lastMeasure]) {
				pNum = [[self findPageOfMeasure:mNum] pageNumber];
				[self setScorePage:pNum];
			}
		}
	   [[controller player] startScore:tempo :START_DELAY :self];
	}
}
- (void)playAllVoicesFrom:(int)mNum
{
    int pNum;
	int mode = [controller midiProc];
	if (mode == PLAYBACK_HALTED) [controller forcePlayButtonsOff];
	else {
		if (mode == KEYBOARD) [[controller player] stopKeyboardPlayer];
		if ([[controller player] scorePlaying]) {
			[[controller player] stopScore];
	#ifdef NA_VERSION_3
			[self jumpTempViewInMode:whatFlag];
	#endif
		}
		else {
	#ifdef NA_VERSION_3
			if ([tempView currentView] != PLAY_TEMPVIEW) [tempView jumpViewTo:PLAY_TEMPVIEW];
	#endif
			[self createAllVoicesFrom:mNum withDelay:START_DELAY];
			if ([controller shouldScrollOnPlayback]) {
				if(mNum < [[self page] firstMeasure] ||
				   mNum > [[self page] lastMeasure]) {
					pNum = [[self findPageOfMeasure:mNum] pageNumber];
					[self setScorePage:pNum];
				}
			}
		   [[controller player] startScore:tempo :START_DELAY :self];
		}
    }
}
/*******************************/
- (BOOL)voiceHasNotes:(int)vNum
{
	Measure *vm;
	NSMutableArray *aVoice = [voices objectAtIndex:vNum];
	NSEnumerator *enum1 = [aVoice objectEnumerator];
	while ((vm = [enum1 nextObject])) {
		if ([[vm noteList] count]) return YES;
	}
	return NO;
}
/*******************************/
- (BOOL)checkMutesAndSolos:(int)vNum
{
	int i;
	int sNum = vNum / voicesPerStaff;
	if (muteTracks[sNum]) return NO;
	if (soloTracks[sNum]) return YES;
	for (i = 0; i < NEW_MAX_STAVES; ++i) {
		if (soloTracks[i]) return NO;
	}
	return YES;
}
/*******************************/
- (void)createAllVoicesFrom:(int)mNum withDelay:(float)delay
{
    register int i,j;
    int trans = 0;
	int keySwitch = 0;
    int vel;
	float fTempo, bpfTempo, cTempo;
	float measureTempo = 0.0;
    int maxMNum = 0;
    NSMutableArray *nList, *aVoice;
    id note, cNote;
	BOOL hasBPF = NO;
    float startTime,theDur,bMult, beginBeatTime;
    float sTime = 0.0;
    float maxTime = 0.0;
    BOOL shouldScroll = [controller shouldScrollOnPlayback];
    Player *thePlayer = [controller player];
    int sNum = mNum;
	int bank = 0;
    int device = DLS1_OUT;
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *nEnumerator, *cEnumerator;
    savePage = cPage;
    // Load MIDI Settings - added for threading control
    [self localLoadMidiSettings];
    // Load MIDI Settings

    tempo = [[controller tempoOutlet] floatValue];
	if (mNum == 0) beginBeatTime = 0.0;
	else {
		beginBeatTime = [[controller editor] calcDurFrom:0 :0.0 to:mNum :0.0 inScore:self];
	}
    [thePlayer setJumpTime:beginBeatTime];
    [thePlayer clearPerformer];
    [thePlayer initializeScore:tempo :[scoreName lastPathComponent]];
    [self readPerformanceDataFrom:mNum with:&perfArray];    
    [self buildDynamicsFrom:mNum :&perfArray withDelay:delay];
    
    i = 0;
    while ((aVoice = [enumerator nextObject])) {
		[thePlayer setupVoice:i :self];
		if ([self voiceHasNotes:i] && [self checkMutesAndSolos:i]) {
			if (([controller activity] == SAVING_FILE) || [controller shouldPlayVoice:i]) {
                device = [self soundMessageAt:(i / voicesPerStaff)];
				trans = [self playbackTransAt:(i / voicesPerStaff)];
				if (i % voicesPerStaff == 0 || [controller activity] == SAVING_FILE) {
					bank = [self bankOn:(i/voicesPerStaff) at:sNum];
                    [thePlayer sendBankChange:bank inVoice:i at:0.0];
					[thePlayer sendPatchChange:[self patchOn:(i/voicesPerStaff) at:sNum] inVoice:i at:0.0];
                    
					[thePlayer sendPanningLocation:[self panningPositionAt:(i/voicesPerStaff)] inVoice:i atTime:0.0];
					[thePlayer sendVolumeSetting:[self volumeOn:(i/voicesPerStaff) at:sNum onDevice:device] inVoice:i atTime:0.0];
					if (mNum > 0) {
						keySwitch = [self findLastKeySwitchBefore:sNum on:i];
						if (keySwitch > 0) [thePlayer sendKeySwitch:keySwitch inVoice:i at:0.0];
                        NWControllerData *cData = [self findLastControllerBefore:sNum on:i];
                        if (cData && [cData controllerNum] != -1) {
                            [thePlayer sendControllerValue:[cData patchNumber] :[cData controllerNum] inVoice:i atTime:0.0];
                            
                        }
					}
				}
				startTime = delay;
				j = 0;
				while (perfArray[j] != DONE_MEASURES) {
					mNum = perfArray[j++];
					if (i == 0 && [controller shouldPlayMax]) {
						cTempo = [self getTempoAt:mNum :0.0 :[self shouldUseTempoMap]];
						if (cTempo != measureTempo) {
							[thePlayer sendNewTempoChange:startTime :cTempo inVoice:i];
							measureTempo = cTempo;						
						}
					}
					nEnumerator = [[[aVoice objectAtIndex:mNum] noteList] objectEnumerator]; 
					nList = [[aVoice objectAtIndex:mNum] noteList];
					bMult = [[mInfoList objectAtIndex:mNum] beatMultiplier];
					while ((note = [nEnumerator nextObject])) {
						 if (isAnyNote([note routineCode])) {
                             if ([note isPlayableTremoloBeam] && [controller shouldPerformTremoloBeam]) {
                                 theDur = [note midiDuration];
                                 if (theDur > 0.0) {
                                     sTime = startTime + ([note beatPos] * bMult);
                                     [thePlayer addChordOrnament:note :trans :theDur
                                                              at:sTime inVoice:i inScore:self];
                                     
                                     maxTime = (sTime > maxTime ? sTime : maxTime);
                                     maxMNum = (maxMNum > mNum ? maxMNum : mNum);
                                 }
                             }
                             else {
                                 if (isAChord([note routineCode])) {
                                     cEnumerator = [[note noteList] objectEnumerator];
                                     while ((cNote = [cEnumerator nextObject])){
                                        theDur = [cNote midiDuration];
                                         vel = [self getVelocity:cNote];
                                         if (theDur > 0.0 && ![cNote isMuted]) {
                                             sTime = startTime + ([note beatPos] * bMult);
                                             if ([cNote hasPlayableOrnament]) {
                                                 [thePlayer addOrnament:cNote :trans :theDur :vel
                                                                  at:sTime inVoice:i inScore:self
                                                                  tempo:[self getTempoAt:mNum :[note beatPos]:[self shouldUseTempoMap]]];
                                             }
                                             else [thePlayer addANote:cNote :[cNote keyNote] + [cNote transInterval] + trans
                                                                     :theDur :vel at:sTime inVoice:i inScore:self];
                                             maxTime = (sTime > maxTime ? sTime:maxTime);
                                             maxMNum = (maxMNum > mNum ? maxMNum : mNum);
                                             if ([cNote startsGliss] && [controller shouldPerformGlissando]) {
                                                 NWNote *glissTo = [cNote glissTo];
                                                 [thePlayer sendGlissando:[cNote keyNote] :[glissTo keyNote] :theDur inVoice:i atTime:startTime + ([cNote beatPos] * bMult) inScore:self];
                                             }
                                             
                                       }
                                     }
                                 }
                                 else {
                                     theDur = [note midiDuration];
                                     vel = [self getVelocity:note];
                                     if (theDur > 0.0 && ![note isMuted]) {
                                         sTime = startTime + ([note beatPos] * bMult);
                                         if ([note hasPlayableOrnament]) {
                                             [thePlayer addOrnament:note :trans :theDur :vel
																 at:sTime inVoice:i inScore:self
                                                                tempo:[self getTempoAt:mNum :[note beatPos]:[self shouldUseTempoMap]]];
                                         }
                                         else [thePlayer addANote:note :[note
                                                                         keyNote] + [note transInterval] + trans :theDur :vel
                                                               at:sTime inVoice:i inScore:self];
                                         maxTime = (sTime > maxTime ? sTime : maxTime);
                                         maxMNum = (maxMNum > mNum ? maxMNum : mNum);
                                         
                                         
                                         if ([note startsGliss] && [controller shouldPerformGlissando]) {
                                             NWNote *glissTo = [note glissTo];
                                             [thePlayer sendGlissando:[note keyNote] :[glissTo keyNote] :theDur inVoice:i atTime:startTime + ([note beatPos] * bMult) inScore:self];
                                         }
                                         
                                         
                                   }
                                 }
                             }
                         }
                         else if (([note routineCode] == LUTECHAR && [note luteType] ==
								 LUTE_NOTE) || [note routineCode] == TABCHAR) {
							theDur = [note midiDuration];
							if (theDur > 0.0) {
                                sTime = startTime + ([note beatPos] * bMult);
								[thePlayer addANote:note :[note lutePitch] + trans :theDur
									:DEF_VEL at:sTime inVoice:i inScore:self];
								maxTime = (sTime > maxTime ? sTime: maxTime);
								maxMNum = (maxMNum > mNum ? maxMNum : mNum);
							}
						}
                        
                        
                         else if ([note routineCode] == CYPHER || [note routineCode] == ANCIENT) {
                             [note addNotes:thePlayer :trans :startTime :bMult :i :self];
                             maxTime = (startTime > maxTime ? startTime : maxTime);
                             maxMNum = (maxMNum > mNum ? maxMNum : mNum);
                          }
                        
                        
					    else if ([note routineCode] == MAXTEXT &&
								 [controller activity] != SAVING_FILE &&
								 [controller shouldPlayMax]) {
                            sTime = startTime + ([note beatPos] * bMult);
							[thePlayer addMax:note inVoice:i at:sTime];
							maxTime = (sTime > maxTime ? sTime : maxTime);
							maxMNum = (maxMNum > mNum ? maxMNum : mNum);
						}
						else if ([note routineCode] == IMPORT_BPF &&
								 [controller activity] != SAVING_FILE &&
								 [controller shouldPlayMax]) {
							bpfTempo = [self getTempoAt:mNum :0.0 :[self shouldUseTempoMap]];
							[note scheduleBPFInPlaybackinVoice:i :delay :bpfTempo :beginBeatTime withPlayer:thePlayer];
							maxTime = (beginBeatTime > maxTime ? beginBeatTime : maxTime);
							maxMNum = (maxMNum > mNum ? maxMNum : mNum);
							if (!hasBPF) {
								[thePlayer setPlaybackStart:beginBeatTime inVoice:i];
								hasBPF = YES;
							}
						}					
						else if ([note routineCode] == PATCHCHANGE) {
                            sTime = startTime + ([note beatPos] * bMult);
							[thePlayer sendPatchChange:[note patchNumber] inVoice:i
													at:sTime];
							maxTime = (sTime > maxTime ? sTime : maxTime);
							maxMNum = (maxMNum > mNum ? maxMNum : mNum);
						}
						else if ([note routineCode] == BANKCHANGE) {
                            sTime = startTime + ([note beatPos] * bMult);
							[thePlayer sendBankChange:[note patchNumber] inVoice:i
													at:sTime];
							maxTime = (sTime > maxTime ? sTime : maxTime);
							maxMNum = (maxMNum > mNum ? maxMNum : mNum);
						}
						else if ([note routineCode] == CONTROLLERDATA) {
                            sTime = startTime + ([note beatPos] * bMult);
                            [thePlayer sendControllerValue:[note patchNumber] :[note controllerNum] inVoice:i
												  atTime:sTime];
							maxTime = (sTime > maxTime ? sTime : maxTime);
							maxMNum = (maxMNum > mNum ? maxMNum : mNum);
						}
						else if ([note routineCode] == KEYSWITCH) {
                            sTime = startTime + ([note beatPos] * bMult);
							[thePlayer sendKeySwitch:[note patchNumber] inVoice:i
												   at:sTime];
							maxTime = (sTime > maxTime ? sTime : maxTime);
							maxMNum = (maxMNum > mNum ? maxMNum : mNum);
						}
						else if ([note routineCode] == PEDALCHANGE) {
                            sTime = startTime + ([note beatPos] * bMult);
                            [thePlayer sendPedalChange:([note isDown] ? 127 : 0) inVoice:i
													at:sTime];
							maxTime = (sTime > maxTime ? sTime : maxTime);
							maxMNum = (maxMNum > mNum ? maxMNum : mNum);
						}						
						else if ([note routineCode] == IMPORT_SOUND) {
                            sTime = startTime + ([note beatPos] * bMult);
							[thePlayer addSoundFile:[note path] volume:([note soundfileVolume] / 100.0) at:sTime in:i];
							maxTime = (sTime > maxTime ? sTime : maxTime);
							maxMNum = (maxMNum > mNum ? maxMNum : mNum);
						}
						else if ([note routineCode] == EXTENDED_PEDAL) {
							[self buildPedalWith:note beginningWith:startTime :bMult inVoice:i];
						}
					}
					startTime += ((float)[[mInfoList objectAtIndex:mNum] numBeats]) * bMult;
				}
			}
		}
		i++;
	}
	if ([self shouldUseTempoMap])
		fTempo = [self getTempoAt:maxMNum :[[mInfoList objectAtIndex:maxMNum] numBeats] - 1 :YES];
	else fTempo = tempo;
    
	[thePlayer addLastMessageAt:maxTime + ((float)(fTempo * FINAL_DELAY))/ SECONDS + 2.0];
	if (shouldScroll) {
		[controller addScrollPages:sNum :maxMNum with:delay :&perfArray inScore:self];	
	}
	else {
		[measureBeatOutlet setPerfMap:&perfArray];
		if ([controller transportBeatCounter]) [[controller transportBeatCounter] setPerfMap:&perfArray];		
		if (lastBeatView) [lastBeatView setPerfMap:&perfArray];
	}
	
	[self  addModifiedTempoFrom:sNum :maxMNum withDelay:delay :&perfArray];
    
    [self addContimbreDynamics];
	
	if (metronomeOn) [controller addMetronomeFrom:sNum :(int)[mInfoList count] -1 with:delay :&perfArray inVoice:i];
	[[controller player] sortScore];
}
/*******************************/
- (BOOL)metronomeOn { return metronomeOn; }
- (id)metronomeOutlet { return metronomeOutlet; }
/*******************************/
- (IBAction)setMetronome:(id)sender
{	
	metronomeOn = [(NSButton *)sender state];
}
/*******************************/
- (int)getVelocity:(id)image
{
    int whichArt = 0;
    int vel = [(NWNote *)image velocity];
    if ([image chord]) {
        if ([[image chord] hasArticulation]) {
            whichArt = [[[image chord] articulation] routineCode];
        }
    }
    else if ([image hasArticulation]) {
        whichArt = [[image articulation] routineCode];
    }
    if (whichArt) vel += [controller getNewVelocityFrom:whichArt];
    if ([image beatPos] == 0.0 && [controller accentDownbeat]) {
        vel += VEL_ACCENT;
    }
    return (vel <=  VEL_MAX ? vel : VEL_MAX);
}
/*******************************/
- (void)setCacheing:(BOOL)val
{
    cacheing = val;
}
/*******************************/
- (BOOL)cacheing
{
    return cacheing;
}
/*******************************/
- (int)cPage
{
    return cPage;
}
/*******************************/
- (id)controller
{
    return controller;
}
/*******************************/
- (NSMutableArray *)mInfoList
{
    return mInfoList;
}
/*******************************/
- (float)width
{
    return docRect.size.width;
}
/*******************************/
- (float)height
{
    return docRect.size.height;
}
/*******************************/
- (Page *)pageFromMeasure:(int)measure
{
    Page *aPage;
    NSEnumerator *pEnum = [pageList objectEnumerator];
    while ((aPage = [pEnum nextObject])) {
        if (measure <= [aPage lastMeasure]) return aPage;
    }
    return nil;
}
/*******************************/
- (int)whatFlag
{
    return whatFlag;
}
/*******************************/
- (void)deselectTextOnPage:(int)thePage
{
    id tImage;
    NSEnumerator *tEnum;
    if (whatFlag == INSERT_TEXT || whatFlag == INSERT_DIM || whatFlag == INSERT_MAX || whatFlag >= INSERT_FWD) {
        tEnum = [textList objectEnumerator];
        [self endEditingInText];
        while ((tImage = [tEnum nextObject])) {
            if ([tImage onPage] == thePage) {
                [[(NWText *)tImage text] setDrawsBackground:NO];
                [[(NWText *)tImage text] setSelectedRange:(NSRange){0,0}];
            }
		}
        tEnum = [headerList objectEnumerator];
        while ((tImage = [tEnum nextObject])) {
            [[(NWText *)tImage text] setDrawsBackground:NO];
            [[(NWText *)tImage text] setSelectedRange:(NSRange){0,0}];
		}
		tEnum = [titleList objectEnumerator];
        while ((tImage = [tEnum nextObject])) {
            [[(NWText *)tImage text] setDrawsBackground:NO];
            [[(NWText *)tImage text] setSelectedRange:(NSRange){0,0}];
		}
    }
	if (!multiPageDisplay) {
        tEnum = [textList objectEnumerator];
		while ((tImage = [tEnum nextObject])) {
			if ([tImage routineCode] == AS_GFWDTEXT || [tImage routineCode] == AS_LFWDTEXT) {
				if ([tImage attachedWindow]) {
					if (thePage == [[self findPageOfMeasure:[tImage measureNum]] pageNumber]) {
						[tImage forceWindowClose];
					}
				}
			}
		}
	}
}
/*******************************/
//MACOS-X - this should be used to set the background to NULL
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
    
- (void)removeTextFromView
{

    id tImage;
    NSEnumerator *tEnum = [textList objectEnumerator];
    [self endEditingInText];
    while ((tImage = [tEnum nextObject])) {
//         [[(NWText *)tImage text] removeFromSuperview];
        [[(NWText *)tImage text] setDrawsBackground:NO];
		[[(NWText *)tImage text] makeSelectable:NO];
    }
    tEnum = [headerList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
//        [[(NWText *)tImage text] removeFromSuperview];
		[[(NWText *)tImage text] setDrawsBackground:NO];
		[[(NWText *)tImage text] makeSelectable:NO];
    }
    tEnum = [titleList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
//        [[(NWText *)tImage text] removeFromSuperview];
		[[(NWText *)tImage text] setDrawsBackground:NO];
		[[(NWText *)tImage text] makeSelectable:NO];
    }

}
/*******************************/
- (void)addTextToView
{
	id tImage;
	Measure *measure;
    NSEnumerator *tEnum = [textList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
		measure = [[voices objectAtIndex:[tImage voiceNum]] objectAtIndex:[tImage measureNum]];
		if (![measure hidden]) {
          	[[pageViewList objectAtIndex:[tImage onPage]] addSubview:[(NWText *)tImage text]];
			[[(NWText *)tImage text] makeSelectable:YES];
		}
    }
	tEnum = [titleList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
		[[pageViewList objectAtIndex:[tImage onPage]] addSubview:[(NWText *)tImage text]];
		[[(NWText *)tImage text] makeSelectable:YES];
    }
    [self addHeaderTextToView];
}
/*******************************/
- (void)addHeaderTextToView
{
    id tImage;
    PageView *pView = [pageViewList objectAtIndex:cPage];
    NSEnumerator *tEnum = [headerList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
        [[(NWText *)tImage text] removeFromSuperview];
        [pView addSubview:[(NWText *)tImage text]];
		[[(NWText *)tImage text] makeSelectable:YES];

    }
}
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
- (void)addTextToPrintView:(PageView *)pView
{
    id tImage;
    NSEnumerator *tEnum = [textList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
        [pView addSubview:[(NWText *)tImage text]];
    }
    tEnum = [headerList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
        [pView addSubview:[(NWText *)tImage text]];
    }
	tEnum = [titleList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
        [pView addSubview:[(NWText *)tImage text]];
    }
}
/*******************************/
- (void)removeTextFromPrintView
{
    id tImage;
    NSEnumerator *tEnum = [textList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
        [[(NWText *)tImage text] removeFromSuperview];
    }
    tEnum = [headerList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
        [[(NWText *)tImage text] removeFromSuperview];
    }
	tEnum = [titleList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
        [[(NWText *)tImage text] removeFromSuperview];
    }
}
/*******************************/
- (void)addHeaderTextFromRect:(NSRect)theRect
{
    id tImage;
	NSMutableArray *eList = [controller editList];
	NSRect tRect;
    NSEnumerator *tEnum = [headerList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
		tRect = [[(NWText *)tImage text] frame];
		if (NSIntersectsRect(tRect, theRect)) {
			[eList addObject:tImage];
		}
	}
}	
/*******************************/
/*******************************/
- (void)setPrintInfo:(NSPrintInfo *)thePInfo
{
    printInfo = thePInfo;
}
/*******************************/
- (BOOL)cPOn
{
    return [controller controlPointsOn];
}
/***********************************/
- (void)findImage:(NSPoint)pos
{
    int i;
    id selImage, image, cNote;
    Measure *measure;
    NSMutableArray *aVoice;
    NWFermata *ferm;
    NSMutableArray *eList = [controller editList];
    int fMeasure = [CPAGE firstMeasure];
    int lMeasure = [CPAGE lastMeasure];
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *nEnumerator, *cEnumerator, *hEnumerator;
    [self clearEditListAndUpdate];
    while ((aVoice = [enumerator nextObject])) {
        for (i = fMeasure; i <= lMeasure; i++) {
            measure = [aVoice objectAtIndex:i];
            if (![measure hidden]) {
                nEnumerator = [[measure noteList] objectEnumerator];
                while ((image = [nEnumerator nextObject])) {
                    if (isAChord([image routineCode])) {
                        cEnumerator = [[image noteList] objectEnumerator];
                        while ((cNote = [cEnumerator nextObject])) {
                            selImage = [cNote checkCPAgainstPt:pos];
                            if (selImage) {
                                [eList addObject:selImage];
                            }
                        }
                        if ([image articulation] && [image hasArticulation]) {
                            selImage = [[image articulation] checkCPAgainstPt:pos];
                            if (selImage) {
                                [eList addObject:selImage];
                            }
                        }
                        if ([image fermata] && [image hasFermata]) {
                            ferm = [image fermata];
                            while (ferm) {
                                selImage = [ferm checkCPAgainstPt:pos];
                                if (selImage) {
                                    [eList addObject:selImage];
                                }
                                ferm = [ferm nextSymbol];
                            }
                        }
                        if ([image tupletImage]) {
                            selImage = [[image tupletImage] checkCPAgainstPt:pos];
                            if (selImage) {
                                [eList addObject:selImage];
                            }
                        }
                        if ([image tupletImage2]) {
                            selImage = [[image tupletImage2] checkCPAgainstPt:pos];
                            if (selImage) {
                                [eList addObject:selImage];
                            }
                        }
                    }
                    else {
                        selImage = [image checkCPAgainstPt:pos];
                        if (selImage) {
                            [eList addObject:selImage];
                        }
                        if (isAnyNote([image routineCode])) {
                            if ([image articulation] && [image hasArticulation]) {
                                selImage = [[image articulation] checkCPAgainstPt:pos];
                                if (selImage) {
                                    [eList addObject:selImage];
                                }
                            }
                            if ([image fermata] && [image hasFermata]) {
                                ferm = [image fermata];
                                while (ferm) {
                                    selImage = [ferm checkCPAgainstPt:pos];
                                    if (selImage) {
                                        [eList addObject:selImage];
                                    }
                                    ferm = [ferm nextSymbol];
                                }
                            }
                            if ([image tupletImage]) {
                                selImage = [[image tupletImage] checkCPAgainstPt:pos];
                                if (selImage) {
                                    [eList addObject:selImage];
                                 }
                            }
                            if ([image tupletImage2]) {
                                selImage = [[image tupletImage2] checkCPAgainstPt:pos];
                                if (selImage) {
                                    [eList addObject:selImage];
                                }
                            }
                        }
                        if (isAnyRest([image routineCode])) {
                            if ([image fermata] && [image hasFermata]) {
                                ferm = [image fermata];
                                while (ferm) {
                                    selImage = [ferm checkCPAgainstPt:pos];
                                    if (selImage) {
                                        [eList addObject:selImage];
                                    }
                                    ferm = [ferm nextSymbol];
                                }
                            }
                            if ([image tupletImage]) {
                                selImage = [[image tupletImage] checkCPAgainstPt:pos];
                                if (selImage) {
                                    [eList addObject:selImage];
                                }
                            }
                            if ([image tupletImage2]) {
                                selImage = [[image tupletImage2] checkCPAgainstPt:pos];
                                if (selImage) {
                                    [eList addObject:selImage];
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    hEnumerator = [headerList objectEnumerator];
    while ((image = [hEnumerator nextObject])) {
        selImage = [image checkCPAgainstPt:pos];
        if (selImage) {
          [eList addObject:selImage];
        }
    }
	
	NSEnumerator *tEnum = [titleList objectEnumerator];
	while ((image = [tEnum nextObject])) {
		if ([image routineCode] == TEXT && [image onPage] == cPage) {  // ONLY TEST TEXT...
			selImage = [image checkCPAgainstPt:pos];
			if (selImage) {
          		[self addObjectIfAbsent:selImage :eList];
        	}
		}
	}
	
    if (![eList count]) [self checkBFPFromPreviousPageInRect:NSMakeRect(pos.x-3.0, pos.y-3.0, 6.0, 6.0)];
    if (![eList count]) [self checkSmartSlursFromPreviousPageAtPoint:pos];
    if (![eList count]) [self checkSplitImagesInRect:NSMakeRect(pos.x-3.0, pos.y-3.0, 6.0, 6.0)];
    if ([eList count] < 2 ) return;
    else {
        NSEnumerator *enum4 = [eList objectEnumerator];
        NWImage *image;
        while ((image = [enum4 nextObject])) {
            if (isAnyNote([image routineCode])) {
                UInt64 sel = [image selectedCP];
                [eList makeObjectsPerformSelector:@selector(clearSelectedCP)];
                [eList removeAllObjects];  // NEED TO BE UNSELECTED as WELL...
                [image setSelectedCP:sel];
                [eList addObject:image];
                
                return;                
            }
        }
        for (int i = 0; i < [eList count] - 1; ++i) [eList removeLastObject];
    }
}
/*******************************/
- (void)findImageFromRect:(NSRect)rect
{
    int i;
    id selImage, image, cNote;
    Measure *measure;
	NWFermata *ferm;
    NSMutableArray *aVoice;
    NSMutableArray *eList = [controller editList];
    int fMeasure = [CPAGE firstMeasure];
    int lMeasure = [CPAGE lastMeasure];
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *nEnumerator, *cEnumerator;
    [self clearEditListAndUpdate];
    while ((aVoice = [enumerator nextObject])) {
        for (i = fMeasure; i <= lMeasure; i++) {
            measure = [aVoice objectAtIndex:i];
            if (![measure hidden]) {
                nEnumerator = [[measure noteList] objectEnumerator];
                while ((image = [nEnumerator nextObject])) {
                    if (isAChord([image routineCode])) {
                        cEnumerator = [[image noteList] objectEnumerator];
                        while ((cNote = [cEnumerator nextObject])) {
                            selImage = [cNote checkCPAgainstRect:rect];
                            if (selImage) [eList addObject:selImage];
                        }
                        if (![eList count]) {
                            if ([image articulation] && [image hasArticulation]) {
                                selImage = [[image articulation] checkCPAgainstRect:rect];
                                if (selImage) {
                                    [eList addObject:selImage];
                                }
                            }
							if ([image fermata] && [image hasFermata]) {
								ferm = [image fermata];
								while (ferm) {
									selImage = [ferm checkCPAgainstRect:rect];
									if (selImage) {
										[eList addObject:selImage];
									}
									ferm = [ferm nextSymbol];
								}
							}
							if ([image tupletImage]) {
                                selImage = [[image tupletImage] checkCPAgainstRect:rect];
                                if (selImage) {
                                    [eList addObject:selImage];
                                }
                            }
							if ([image tupletImage2]) {
                                selImage = [[image tupletImage2] checkCPAgainstRect:rect];
                                if (selImage) {
                                    [eList addObject:selImage];
                                }
                            }
						}
                    }
                    else {
                        selImage = [image checkCPAgainstRect:rect];
                        if (selImage) [eList addObject:selImage];
                        if (![eList count] && isAnyNote([image routineCode])) {
                            if ([image articulation] && [image hasArticulation]) {
                                selImage = [[image articulation] checkCPAgainstRect:rect];
                                if (selImage) {
                                    [eList addObject:selImage];
                                }
                            }
							if ([image fermata] && [image hasFermata]) {
								ferm = [image fermata];
								while (ferm) {
									selImage = [ferm checkCPAgainstRect:rect];
									if (selImage) {
										[eList addObject:selImage];
									}
									ferm = [ferm nextSymbol];
								}
							}
                            if ([image tupletImage]) {
                                selImage = [[image tupletImage] checkCPAgainstRect:rect];
                                if (selImage) {
                                    [eList addObject:selImage];
                                }
                            }
							if ([image tupletImage2]) {
                                selImage = [[image tupletImage2] checkCPAgainstRect:rect];
                                if (selImage) {
                                    [eList addObject:selImage];
                                }
                            }
						}
                        if (![eList count] && isAnyRest([image routineCode])) {
							if ([image fermata] && [image hasFermata]) {
								ferm = [image fermata];
								while (ferm) {
									selImage = [ferm checkCPAgainstRect:rect];
									if (selImage) {
										[eList addObject:selImage];
									}
									ferm = [ferm nextSymbol];
								}
							}
                            if ([image tupletImage]) {
                                selImage = [[image tupletImage] checkCPAgainstRect:rect];
                                if (selImage) {
                                    [eList addObject:selImage];
                                }
                            }
                            if ([image tupletImage2]) {
                                selImage = [[image tupletImage2] checkCPAgainstRect:rect];
                                if (selImage) {
                                    [eList addObject:selImage];
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
	NSEnumerator *tEnum = [titleList objectEnumerator];
	while ((image = [tEnum nextObject])) {
		if ([image routineCode] == TEXT && [image onPage] == cPage) {
			selImage = [image checkCPAgainstRect:rect];
			if (selImage) {
           		[self addObjectIfAbsent:selImage :eList];
         	}
		}
	}
	
	[self checkSmartSlursFromPreviousPageInRect:rect];
	if (![eList count]) [self checkSplitImagesInRect:rect];
	if (![eList count]) [self checkBFPFromPreviousPageInRect:rect];
}
/*******************************/
- (void)checkBFPFromPreviousPageInRect:(NSRect)rect
{
	int fMeasure = [[pageList objectAtIndex:cPage] firstMeasure];
	int lMeasure = [[pageList objectAtIndex:cPage] lastMeasure];
	NSMutableArray *eList = [controller editList];
	NSEnumerator *enumerator = [bpfList objectEnumerator];
	id bpfImage, selImage;
	while((bpfImage = [enumerator nextObject])) {
		if ([bpfImage measureNum] < fMeasure && ([bpfImage measureNum2 ] >= fMeasure && [bpfImage measureNum2 ] <= lMeasure)) {
			selImage = [bpfImage checkCP2AgainstRect:rect];
			if (selImage) {
				[eList addObject:selImage];
				return;
			}			
		}
	}

}
/*******************************/
- (void)checkSplitImagesInRect:(NSRect)rect
{
    NSMutableArray *eList = [controller editList];
    int sNum, eNum;
    int fMeasure = [[pageList objectAtIndex:cPage] firstMeasure];
    int lMeasure = [[pageList objectAtIndex:cPage] lastMeasure];
    NSEnumerator *enumerator = [splitGraphicList objectEnumerator];
    id gImage, selImage;
    while ((gImage = [enumerator nextObject])) {
        sNum = [gImage measureNum];
        eNum = [gImage measureNum2];
        if (eNum < fMeasure || sNum > lMeasure) {}
        else {
            selImage = [gImage checkCPAgainstRect:rect];
            if (selImage) {
                [eList addObject:selImage];
                return;
            }
        }
        }
    }
/*******************************/
- (void)checkCrescFromPreviousPageInRect:(NSRect)rect
{
	id image, selImage;
	System *system;
	Measure *measure;
	NSMutableArray *aVoice;
	NSEnumerator *enumerator, *nEnumerator;
	NSMutableArray *eList = [controller editList];
	int i;
	int fMeasure = [[pageList objectAtIndex:cPage] firstMeasure] - 1;
	int lMeasure = [[pageList objectAtIndex:cPage] lastMeasure] + 1;
    enumerator = [voices objectEnumerator];
	NSLog(@"DEPRECATED checkCrescFromPreviousPageInRect");
	if (fMeasure >= 0) {
		system = [self findSystemFromMeasure:fMeasure];		
		while ((aVoice = [enumerator nextObject])) {
			for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
				measure = [aVoice objectAtIndex:i];
				if (![measure hidden]) {
					nEnumerator = [[measure noteList] objectEnumerator];
					while ((image = [nEnumerator nextObject])) {
						if ([image isSplitCresc]) {
							if ([image isSplit] == SPLIT_CRESC && [self findSystemFromMeasure:[image measureNum2]] != system) {
								selImage = [image checkCPAgainstRect:rect];
								if (selImage) {
									[eList addObject:selImage];
									return;
								}
							}								
						}
						else if (([image isSplitTrill] || [image isSplitOctava] || [image isSplitLine] || [image isSplitPedal]) && [self findSystemFromMeasure:[image measureNum2]] != system) {
							selImage = [image checkCPAgainstRect:rect];
							if (selImage) {
								[eList addObject:selImage];
								return;
							}
						}
					}
				}
			}
		}
	}
	if (lMeasure < [mInfoList count]) {
		system = [self findSystemFromMeasure:lMeasure];		
		enumerator = [voices objectEnumerator];
		while ((aVoice = [enumerator nextObject])) {
			for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
				measure = [aVoice objectAtIndex:i];
				if (![measure hidden]) {
					nEnumerator = [[measure noteList] objectEnumerator];
					while ((image = [nEnumerator nextObject])) {
						if ([image isSplitCresc]) {
							if ([image isSplit] == SPLIT_DECRESC && 
								[self findSystemFromMeasure:[image measureNum2]] != system) {
								selImage = [image checkCPAgainstRect:rect];
								if (selImage) {
									[eList addObject:selImage];
									return;
								}
							}								
						}
						else if (([image isSplitTrill] || [image isSplitOctava] || [image isSplitLine] || [image isSplitPedal]) && [self findSystemFromMeasure:[image measureNum2]] != system) {
							selImage = [image checkCPAgainstRect:rect];
							if (selImage) {
								[eList addObject:selImage];
								return;
							}
						}
						
					}
				}
			}
		}
	}
}
/*******************************/
- (void)checkSmartSlursFromPreviousPageInRect:(NSRect)rect
{
	NSMutableArray *eList = [controller editList];
	id image;
	id selImage = nil;
	int checkPage;
	NSEnumerator *enum1 = [smartSlurList objectEnumerator];
	while ((image = [enum1 nextObject])) {
		if ([image routineCode] == SMARTSLUR) {
			checkPage = [[self findPageOfMeasure:[image measureNum]] pageNumber];
			if ([image nextSlur] && checkPage < cPage) {
				selImage = [[image nextSlur] checkCPAgainstRect:rect onPage:cPage];
				if (selImage) {
					[eList addObject:selImage];
					return;
				}
			}	
		}
	}
}
/*******************************/
- (void)checkSmartSlursFromPreviousPageAtPoint:(NSPoint)point
{
    NSMutableArray *eList = [controller editList];
    id image;
    id selImage = nil;
    int checkPage;
    NSEnumerator *enum1 = [smartSlurList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == SMARTSLUR) {
            checkPage = [[self findPageOfMeasure:[image measureNum]] pageNumber];
            if ([image nextSlur] && checkPage < cPage) {
                selImage = [[image nextSlur] checkCPAgainstPt:point onPage:cPage];
                if (selImage) {
                    [eList addObject:selImage];
                    return;
                }
            }	
        }
    }
}
/*******************************/
- (void)checkSmartSlurs:(NSMutableArray *)eList
{
	NSEnumerator *enum1 = [eList objectEnumerator];
	id image;
	if ([eList count] <= 1) return;
	NSMutableArray *imagesToRemove = [NSMutableArray array];
	while ((image = [enum1 nextObject])) {	
		if ([image routineCode] == SMARTSLUR || [image routineCode] == EXTENDEDSLUR) [imagesToRemove addObject:image];	
	}
	[eList removeObjectsInArray:imagesToRemove];
}
/*******************************/
- (void)addImageFromRect:(NSRect)rect
{
    int i;
    id selImage, image, cNote;
    Measure *measure;
	NWFermata *ferm;
    NSMutableArray *aVoice;
    NSMutableArray *eList = [controller editList];
    int fMeasure = [CPAGE firstMeasure];
    int lMeasure = [CPAGE lastMeasure];
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *nEnumerator, *cEnumerator;
//    [self clearEditListAndUpdate];		// JUNE 19/01 REMOVED FOR MULT PAGE SELECT
    while ((aVoice = [enumerator nextObject])) {
        for (i = fMeasure; i <= lMeasure; i++) {
            measure = [aVoice objectAtIndex:i];
            if (![measure hidden]) {
                nEnumerator = [[measure noteList] objectEnumerator];
                while ((image = [nEnumerator nextObject])) {
                    if (isAChord([image routineCode])) {
                        cEnumerator = [[image noteList] objectEnumerator];
                        while ((cNote = [cEnumerator nextObject])) {
                            selImage = [cNote checkCPAgainstNextRect:rect]; //FIXED
                            if (selImage) [self insert:selImage inList:eList];
                        }
                        if (![eList count]) {
                            if ([image articulation] && [image hasArticulation]) {
                                selImage = [[image articulation] checkCPAgainstNextRect:rect]; //FIXED
                                if (selImage) {
                                    [eList addObject:selImage];
                                }
                            }
 							if ([image fermata] && [image hasFermata]) {
								ferm = [image fermata];
								while (ferm) {
									selImage = [ferm checkCPAgainstNextRect:rect];
									if (selImage) {
										[eList addObject:selImage];
									}
									ferm = [ferm nextSymbol];
								}
							}
                        }
                    }
                    else {
                        selImage = [image checkCPAgainstNextRect:rect]; //FIXED
                        if (selImage) {
                            [self insert:selImage inList:eList];
                        }
                        if (![eList count] && isAnyNote([image routineCode])) {
                            if ([image articulation] && [image hasArticulation]) {
                                selImage = [[image articulation] checkCPAgainstNextRect:rect]; 
                                if (selImage) {
                                    [eList addObject:selImage];
                                 }
                            }
							if ([image fermata] && [image hasFermata]) {
								ferm = [image fermata];
								while (ferm) {
									selImage = [ferm checkCPAgainstNextRect:rect];
									if (selImage) {
										[eList addObject:selImage];
									}
									ferm = [ferm nextSymbol];
								}
							}
                        }
                        if (![eList count] && isAnyRest([image routineCode])) {
                            if ([image fermata] && [image hasFermata]) {
								if ([image fermata] && [image hasFermata]) {
									ferm = [image fermata];
									while (ferm) {
										selImage = [ferm checkCPAgainstNextRect:rect];
										if (selImage) {
											[eList addObject:selImage];
										}
										ferm = [ferm nextSymbol];
									}
								}
                            }
                        }
                    }
                }
            }
        }
    }
    
	NSEnumerator *tEnum = [titleList objectEnumerator];
	while ((image = [tEnum nextObject])) {
		if ([image routineCode] == TEXT && [image onPage] == cPage) {
			selImage = [image checkCPAgainstNextRect:rect];
			if (selImage) {
          		[self addObjectIfAbsent:selImage :eList];
        	}
		}
	}
	

}
/*******************************/
- (void)insert:(id)image inList:(NSMutableArray *)eList
{
    register int i;
    int cNum;
    float cPos;
    id image2;
    int mNum = [image measureNum];
    int bPos = [image beatPos];
    NSEnumerator *enumerator = [eList objectEnumerator];
    if ([eList indexOfObject:image] == NSNotFound) {
        i = 0;
        while ((image2 = [enumerator nextObject])) {
            cNum = [image2 measureNum];
            cPos = [image2 beatPos];
            if (cNum > mNum) {
                [eList insertObject:image atIndex:i];
                return;
            }
            else if (cNum == mNum) {
                if (cPos > bPos) {
                    [eList insertObject:image atIndex:i];
                    return;
                }
            }
            i++;
        }
        [eList addObject:image];
    }
}
/*******************************/
- (float)findNextClefChange:(int)wasClef :(int)gNum :(int)startM
                                  :(float)startBeat :(int *)endM
{
    register int i;
    float endBeat;
    for (i = startM; i < [mInfoList count]; i++) {
        if ([[mInfoList objectAtIndex:i] hasOtherClef:wasClef :gNum after:startBeat]) {
            endBeat = [[mInfoList objectAtIndex:i] findOtherClef:wasClef :gNum  after:startBeat];
            *endM = i;
            return endBeat;
        }
        startBeat = 0.0;
    }
    *endM = (int)[mInfoList count] - 1;
    return (float)[[mInfoList lastObject] numBeats];
}
/*******************************/
- (void)forceNewClef:(int)newClef :(int)gNum from:(int)startM to:(int)endM
                           :(float)endBeat
{
    register int i;
    id system;
    for (i = startM; i < endM; i++) {
        system = [self findSystemFromMeasure:i];
        [[mInfoList objectAtIndex:i] forceClef:newClef on:gNum];
        [[[voices objectAtIndex:(gNum * voicesPerStaff)] objectAtIndex:i]
            removeAllClefs];
        if (i == [system firstMeasure]) {
            [system replaceClefOn:gNum with:newClef];
        }
    }
    if (endBeat > 0.0) {
        system = [self findSystemFromMeasure:i];
        [[mInfoList objectAtIndex:i] forceClef:newClef on:gNum before:endBeat];
        [[[voices objectAtIndex:(gNum * voicesPerStaff)] objectAtIndex:i]
                        removeClefsBefore:endBeat];
        if (endM == [system firstMeasure]) {
            [system replaceClefOn:gNum with:newClef];
        }
    }
}
/*******************************/
- (void)collectImagesBeginning:(int)sMeas :(float)sBeat :(int)sVoice 
	ending:(int)eMeas :(float)eBeat :(int)eVoice
{
    register int i,j;
    NSEnumerator *nEnumerator;
    id image;
    [self clearEditListAndUpdate];
    if (sMeas == eMeas) {
        for (i = sVoice; i <= eVoice; i++) {
            if (![[[voices objectAtIndex:i] objectAtIndex:sMeas] hidden]) {
                nEnumerator = [[[[voices objectAtIndex:i] objectAtIndex:sMeas] noteList] objectEnumerator];
                while ((image = [nEnumerator nextObject])) {
                    if ([image beatPos] >= sBeat && [image beatPos] <= eBeat) {
                        [self appendToEditList:image];
                    }
                }
            }
        }
    }
    else {
        for (i = sVoice; i <= eVoice; i++) {
            if (![[[voices objectAtIndex:i] objectAtIndex:sMeas] hidden]) {
                nEnumerator = [[[[voices objectAtIndex:i] objectAtIndex:sMeas] noteList] objectEnumerator];
                while ((image = [nEnumerator nextObject])) {
                    if ([image beatPos] >= sBeat) [self appendToEditList:image];
                }
            }
            for (j = sMeas + 1; j < eMeas; j++) {
                if (![[[voices objectAtIndex:i] objectAtIndex:j] hidden]) {
                    nEnumerator = [[[[voices objectAtIndex:i] objectAtIndex:j] noteList] objectEnumerator];
                    while ((image = [nEnumerator nextObject])) {
                         [self appendToEditList:image];
                    }
                }
            }
            if (![[[voices objectAtIndex:i] objectAtIndex:eMeas] hidden]) {
                nEnumerator = [[[[voices objectAtIndex:i] objectAtIndex:eMeas] noteList] objectEnumerator];
                while ((image = [nEnumerator nextObject])) {
                     if ([image beatPos] <= eBeat) [self appendToEditList:image];
                }
            }
        }
    }
}
/*******************************/
- (void)appendToEditList:(id)image
{
    NSMutableArray *eList = [controller editList];
    NSEnumerator *nEnumerator;
    id note;
    if (isAChord([image routineCode])) {
        nEnumerator = [[image noteList] objectEnumerator];
        while ((note = [nEnumerator nextObject])) {
            [eList addObject:note];
        }
    }
    else [eList addObject:image];
}
/*******************************/
- (void)collectImagesOnMultipleStaves:(int)gStaffNum :(int)nStaves :(int)startM :(float)startBeat
        :(int)endM :(float)endBeat
{
    register int i;
    [self collectImagesOnGStaff:gStaffNum :startM :startBeat :endM :endBeat];
    if (nStaves < 2) return;
    for (i = 1; i < nStaves; i++) {
        gStaffNum = [self nextGNumArray:gStaffNum];
        if (gStaffNum != NO_STAFF) [self appendImagesOnGStaff:gStaffNum :startM :startBeat :endM :endBeat];
    }
}
/*******************************/
- (void)appendImagesOnMultipleStaves:(int)gStaffNum :(int)nStaves :(int)startM :(float)startBeat :(int)endM :(float)endBeat
{
    register int i;
    for (i = 0; i < nStaves; i++) {
        if (gStaffNum != NO_STAFF) [self appendImagesOnGStaff:gStaffNum :startM :startBeat :endM :endBeat];
        gStaffNum = [self nextGNumArray:gStaffNum];
    }
}
/*******************************/
- (void)collectImagesOnGStaff:(int)gStaffNum :(int)startM :(float)startBeat
	:(int)endM :(float)endBeat
{
    register int i;
    [self clearEditListAndUpdate];
    
    if (startM == endM) {
        [self appendImagesInMeasure:startM from:startBeat :gStaffNum to:endBeat :gStaffNum];
    }
    else {
        [self appendImagesInMeasure:startM from:startBeat :gStaffNum to:E_MEASURE :gStaffNum];
        for (i = startM + 1; i < endM; i++)
            [self appendImagesInMeasure:i from:S_MEASURE :gStaffNum to:E_MEASURE :gStaffNum];
        [self appendImagesInMeasure:endM from:S_MEASURE :gStaffNum  to:endBeat :gStaffNum];
    }
}
/*******************************/
- (void)appendImagesOnGStaff:(int)gStaffNum :(int)startM :(float)startBeat
	:(int)endM :(float)endBeat
{
    register int i;
    if (startM == endM) {
        [self appendImagesInMeasure:startM from:startBeat :gStaffNum to:endBeat :gStaffNum];
    }
    else {
        [self appendImagesInMeasure:startM from:startBeat :gStaffNum  to:E_MEASURE :gStaffNum];
        for (i = startM + 1; i < endM; i++)
            [self appendImagesInMeasure:i from:S_MEASURE :gStaffNum to:E_MEASURE :gStaffNum];
        [self appendImagesInMeasure:endM from:S_MEASURE :gStaffNum  to:endBeat :gStaffNum];
    }
}
/*******************************/
- (void)selectEntireDocument
{
    [self collectImagesBeginning:0 :-1.0 :0 ending:(int)[mInfoList count] - 1 :(float)[[mInfoList lastObject] numBeats]:(int)[voices count] - 1];
}
/*******************************/
- (void)collectImagesFrom:(int)startMeasure :(float)startX :(int)startStaffNum
		to:(int)endMeasure :(float)endX :(int)endStaffNum
{
    register int i;
    float startBeat = [self getBeatPosFromX:startX inMeasure:startMeasure];
    float endBeat = [self getBeatPosFromX:endX inMeasure:endMeasure];
    [self clearEditListAndUpdate];
    if (startMeasure == endMeasure) {
        [self appendImagesInMeasure:startMeasure from:startBeat :startStaffNum to:endBeat :endStaffNum];
    }
    else {
        [self appendImagesInMeasure:startMeasure from:startBeat :startStaffNum to:E_MEASURE :endStaffNum];
        for (i = startMeasure + 1; i < endMeasure; i++)
            [self appendImagesInMeasure:i from:S_MEASURE :startStaffNum to:E_MEASURE :endStaffNum];
        [self appendImagesInMeasure:endMeasure from:S_MEASURE :startStaffNum to:endBeat :endStaffNum];
    }
}
/*******************************/
- (void)appendImagesInMeasure:(int)mNum from:(float)sBeat :(int)sStaff 
	to:(float)eBeat :(int)eStaff
{
    float beatPos;
    int staffNum;
    Measure *vM;
    id image, cNote;
    NSMutableArray *imageList, *aVoice;
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *nEnumerator, *cEnumerator;
    imageList = [controller editList];
     while ((aVoice = [enumerator nextObject])) {
        vM = [aVoice objectAtIndex:mNum];
        if (![vM hidden]) {
            nEnumerator = [[vM noteList] objectEnumerator];
            while ((image = [nEnumerator nextObject])) {
                
 //               if ([image routineCode] != TUPLET) {
                    
                    
                    staffNum = [[image staffAssoc] gStaffNum];
                    if ([self isValidStaff:staffNum :sStaff :eStaff]) {
                        beatPos = [image beatPos];
                        if (beatPos >= sBeat && beatPos <= eBeat) {
                            if (isAChord([image routineCode])) {
                                cEnumerator = [[image noteList] objectEnumerator];
                                while ((cNote = [cEnumerator nextObject])) {
                                     [imageList addObject:cNote];
                                }
                            }
                            else [imageList addObject:image];
                        }
                    }
//                }
            }
        }
    }
}
/*******************************/
/*
	Checks the staffDataList to ensure that Staff is between the start and
	end staves passed to the routine. Called during editing.
*/
/*******************************/
- (BOOL)isValidStaff:(int)staffNum :(int)startGNum :(int)endGNum
{
    int i = 0;
    int startIndex = NO_STAFF;
    NSEnumerator *sEnumerator = [staffDataList objectEnumerator];
    id staff;
    while ((staff = [sEnumerator nextObject])) {
        if ([staff globalNum] == startGNum)
            startIndex = i;
        if ([staff globalNum] == staffNum) {
            if (startIndex == NO_STAFF) return NO;
            else return YES;
        }
        if ([staff globalNum] == endGNum)
            return NO;
        i++;
    }
    return NO;
}
/*******************************/
-(MSpine *)spineFromMeasure:(int)mNum
{
    NSEnumerator *pEnumerator = [pageList objectEnumerator];
    Page *aPage;
    while ((aPage = [pEnumerator nextObject])) {
        if (mNum >= [aPage firstMeasure] && mNum <= [aPage lastMeasure])
            return [aPage getMSpine:mNum];
    }
    return nil;
}
/*******************************/
- (MSpine *)spineFromMeasure:(int)mNum onPage:(Page *)thePage
{
	if (mNum >= [thePage firstMeasure] && mNum <= [thePage lastMeasure]) return [thePage getMSpine:mNum];
    return [self spineFromMeasure:mNum];
}
/*******************************/
/* grace notes cannot be moved from one staff to another */
/*******************************/
- (void)checkGraceInSameMeasure:(id)theImage
{
    int prevMNum = [theImage measureNum];
    NSMutableArray *aVoice;
    System *system = [self findSystemFromMeasure:prevMNum];
    int currentMNum = [self findMeasureFrom:[theImage x1] onSystem:system];
    if (prevMNum != currentMNum) {
        if ([theImage chord]) theImage = [theImage chord];
        aVoice = [voices objectAtIndex:[theImage voiceNum]];
        [[aVoice objectAtIndex:[theImage measureNum]] removeNoteExceptBeam:theImage];
        [theImage setMeasureNum:currentMNum];
        [[aVoice objectAtIndex:currentMNum] addImage:theImage];
    }
}
/*******************************/
- (void)checkInSameMeasureRestrictSystem:(id)theImage
{
    int newVoice = [theImage voiceNum];
    int prevMNum = [theImage measureNum];
    int currentMNum = [self findMeasureSameSystemFromCoords:prevMNum :[theImage x1] :[theImage y1]];
    if (prevMNum != currentMNum) {
		[[[voices objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]] removeImage:theImage];
		[theImage setMeasureNum:currentMNum];
		[[[voices objectAtIndex:newVoice] objectAtIndex:currentMNum] addImage:theImage];
	}
}
/*******************************/
- (void)checkInSameMeasureRestrictSystemNotStaff:(id)theImage
{
	NWStaff *oldStaff = [theImage staffAssoc];
    NWStaff *newStaff;
   	int newVoice = [theImage voiceNum];
    int prevMNum = [theImage measureNum];
    int currentMNum = [self findMeasureSameSystemFromCoords:prevMNum :[theImage x1] :[theImage y1]];
	System *system = [ self findSystemFromMeasure:currentMNum];
	if ([theImage isKindOfClass:[NWDynamics class]] ||[theImage routineCode] == CRESC) newStaff = [self closestStaffAboveInSystem:system :[theImage y1]];
	else newStaff = [self closestStaffInSystem:system :[theImage y1]];
	if (prevMNum != currentMNum || oldStaff != newStaff) {
		[theImage setStaffAssoc:newStaff];
		newVoice = ([theImage voiceNum] % voicesPerStaff) + ([newStaff gStaffNum] * voicesPerStaff);
		if (isATextImage([theImage routineCode])) {
			[[[voices objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]] softRemoveImage:theImage];
		}
		else [[[voices objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]] removeImage:theImage];
		[theImage setMeasureNum:currentMNum];
		[theImage setVoiceNum:newVoice];
		[[[voices objectAtIndex:newVoice] objectAtIndex:currentMNum] addImage:theImage];
	}
} 
/*******************************/
- (void)checkInSameMeasure:(id)theImage
{
    NWStaff *oldStaff = [theImage staffAssoc];
    NWStaff *newStaff;
    int newVoice = [theImage voiceNum];
    int prevMNum = [theImage measureNum];
    int currentMNum = [self findMeasureFromCoords:[theImage x1] :[theImage y1]];
    if (isAnyNoteOrRest([theImage routineCode])) newStaff = oldStaff;
    else if ([theImage isKindOfClass:[NWDynamics class]] || [theImage routineCode] == CRESC)
        newStaff = [self closestStaffAbove:[theImage y1]];
	else if ([theImage routineCode] == LINE || [theImage routineCode] == LINEHOR) {
		int lType = [theImage lineType];
		if (lType == PED_DOWN_UP || lType == PED_START || lType == PED_END || lType == BRACKET_SINGLE_UP || lType == BRACKET_SINGLE_LEFT || lType == PED_MID_END) {
	        newStaff = [self closestStaffAbove:[theImage y1]];
		}
		else {
			newStaff = [self closestStaff:[theImage y1]];
		}
	}
	else if (isATextImage([theImage routineCode])) {
		newStaff = [self closestStaff:[theImage midY]];
	}
    else newStaff = [self closestStaff:[theImage y1]];
    if (prevMNum != currentMNum || oldStaff != newStaff) {
		if ([theImage isSplitGraphic]) {
			if ([self findSystemFromMeasure:prevMNum] == [self findSystemFromMeasure:currentMNum]) {
				[theImage setStaffAssocOnly:newStaff];
				newVoice = ([theImage voiceNum] % voicesPerStaff) + ([newStaff gStaffNum] * voicesPerStaff);
				[[[voices objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]] removeImage:theImage];
				[theImage setMeasureNum:currentMNum];
				[theImage setVoiceNum:newVoice];
				[[[voices objectAtIndex:newVoice] objectAtIndex:currentMNum] addImage:theImage];
				return;
			}
			else {
				if (prevMNum != currentMNum) {
				// actually - they may be on different pages so we don't want to do anything....						
//					[[[voices objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]] removeImage:theImage];
//					[theImage setMeasureNum:currentMNum];
//					[theImage setVoiceNum:[theImage voiceNum]];
//					[[[voices objectAtIndex:[theImage voiceNum]] objectAtIndex:currentMNum] addImage:theImage];

					return;
				}
			}
		}
		else {
			[theImage setStaffAssoc:newStaff];
			newVoice = ([theImage voiceNum] % voicesPerStaff) + ([newStaff gStaffNum] * voicesPerStaff);
			if (isATextImage([theImage routineCode])) {
				[[[voices objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]] softRemoveImage:theImage];
			}
			else [[[voices objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]] removeImage:theImage];
			[theImage setMeasureNum:currentMNum];
			[theImage setVoiceNum:newVoice];
			[[[voices objectAtIndex:newVoice] objectAtIndex:currentMNum] addImage:theImage];
		}
    }
}
/*******************************/
/*		Check the second point to make sure it is in the same system 	*/
/*******************************/
- (void)checkSecondPoint:(id)image
{
    System *system1,*system2;
    int mNum = [image measureNum];
    if (mNum != [image measureNum2]) {
		system1 = [self existingSystemFromMeasure:mNum];
		system2 = [self existingSystemFromMeasure:[image measureNum2]];
        if ([image routineCode] == CRESC) {
            [image checkSystemBreak:system1 :system2];
			return;
        }
        if ([image routineCode] == LINEHOR || [image routineCode] == TRILL || [image routineCode] == OCTAVA  ||
			[image routineCode] == OCTAVAB || [image routineCode] == EXTENDED_PEDAL) {
            [image checkSystemBreakLineTrill:system1 :system2];
			return;
		}
		if (system1 != system2) {
			if ([image measureNum2] > [image measureNum]) {
				if ([image routineCode] == LINE) {
					if ([image steps2] == [image steps]) {
						[image setRoutineCode:LINEHOR];
						[image checkSystemBreakLineTrill:system1 :system2];
						return;
					}
				}
				[(NWGraphics *)image setMeasureNum2:[system1 lastMeasure]];
				if ([image routineCode] == MREST) [image setBeatPos2:((float) ([[mInfoList objectAtIndex:[system1 lastMeasure]] numBeats]) - 1.0)];
				else [image setBeatPos2:((float)([[mInfoList objectAtIndex:[system1 lastMeasure]] numBeats]) - SECOND_POINT_INSET)];
				[image setx2:[self getXPosFromBeatPos:[image beatPos2] inMeasure:[system1 lastMeasure]]];
			}
			else {
				[(NWGraphics *)image setMeasureNum2:[system1 firstMeasure]];
				if ([image routineCode] == MREST) [image setBeatPos2: 1.0];
				else [image setBeatPos2:SECOND_POINT_INSET];
				[image setx2:[self getXPosFromBeatPos:[image beatPos2]  inMeasure:[system1 firstMeasure]]];
			}
		}
	}
} 		
/*******************************/
- (void)checkThirdPoint:(id)image
{
    System *system1,*system2;
    int mNum = [image measureNum];
    if (mNum != [image measureNum3]) {
        system1 = [self findSystemFromMeasure:mNum];
        system2 = [self findSystemFromMeasure:[image measureNum3]];
        if (system1 != system2) {
            [image setMeasureNum3:[system1 lastMeasure]];
            [image setBeatPos3:(float)([[mInfoList objectAtIndex:mNum] numBeats])];
            [image setx3:[self getXPosFromBeatPos:[image beatPos3] inMeasure:mNum]];
            [image autoSecondCP];
        }
    }
}
/*******************************/
- (void)checkFourthPoint:(id)image
{
    System *system1,*system2;
    int mNum = [image measureNum];
    if (mNum != [image measureNumE1]) {
        system1 = [self findSystemFromMeasure:mNum];
        system2 = [self findSystemFromMeasure:[image measureNumE1]];
        if (system1 != system2) {
            [image setMeasureNumE1:[system1 lastMeasure]];
            [image setBeatPosE1:(float)([[mInfoList objectAtIndex:mNum] numBeats])];
            [image setEx1:[self getXPosFromBeatPos:[image beatPosE1] inMeasure:mNum]];
        }
    }
}
/*******************************/
- (void)checkFifthPoint:(id)image
{
    System *system1,*system2;
    int mNum = [image measureNum];
    if (mNum != [image measureNumE2]) {
        system1 = [self findSystemFromMeasure:mNum];
        system2 = [self findSystemFromMeasure:[image measureNumE2]];
        if (system1 != system2) {
            [image setMeasureNumE2:[system1 lastMeasure]];
            [image setBeatPosE2:(float)([[mInfoList objectAtIndex:mNum] numBeats])];
            [image setEx2:[self getXPosFromBeatPos:[image beatPosE2] inMeasure:mNum]];
            [image autoFourthCP];
        }
    }
}
/*******************************/
- (float)getBeatPosFromX:(float)xPos inMeasure:(int)theMeasure
{
    Page *page = [self findPageOfMeasure:theMeasure];
    return [[page getMSpine:theMeasure] calBeatPos:xPos];
}
/*******************************/
- (float)getBeatPosFromX:(float)xPos inMeasure:(int)theMeasure onPage:(Page *)page
{
    return [[page getMSpine:theMeasure] calBeatPos:xPos];
}
/*******************************/
- (int)findMeasureFromCoords:(float)xPos :(float)yPos
{
    int i = 0;
    MSpine *mSpine;
    NSEnumerator *sEnumerator;
    System *theSystem = [CPAGE findSystemFromY:yPos];
    if (![[theSystem systemSpine] count]) return [theSystem firstMeasure];
    sEnumerator = [[theSystem systemSpine] objectEnumerator];
    while ((mSpine = [sEnumerator nextObject])) {
        if (xPos <= [mSpine endMeasure]) return ([theSystem firstMeasure] + i);
        i++;
    }
    return [theSystem lastMeasure];
}
/*******************************/
- (int)findMeasureSameSystemFromCoords:(int)mNum :(float)xPos :(float)yPos
{
    int i = 0;
    MSpine *mSpine;
    NSEnumerator *sEnumerator;
    System *theSystem = [self findSystemFromMeasure:mNum];
    if (![[theSystem systemSpine] count]) return [theSystem firstMeasure];
    sEnumerator = [[theSystem systemSpine] objectEnumerator];
    while ((mSpine = [sEnumerator nextObject])) {
        if (xPos <= [mSpine endMeasure]) return ([theSystem firstMeasure] + i);
        i++;
    }
    return [theSystem lastMeasure];
}
/*******************************/
- (int)findMeasureFromCoords:(float)xPos :(float)yPos onPage:(Page *)page
{
    int i = 0;
    MSpine *mSpine;
    NSEnumerator *sEnumerator;
    System *theSystem = [page findSystemFromY:yPos];
    if (![[theSystem systemSpine] count]) return [theSystem firstMeasure];
    sEnumerator = [[theSystem systemSpine] objectEnumerator];
    while ((mSpine = [sEnumerator nextObject])) {
        if (xPos <= [mSpine endMeasure]) return ([theSystem firstMeasure] + i);
        i++;
    }
    return [theSystem lastMeasure];
}
/*******************************/
- (int)findMeasureFrom:(float)xPos onSystem:(System *)system
{
    register int i = 0;
    MSpine *mSpine;
    NSEnumerator *sEnumerator = [[system systemSpine] objectEnumerator];
    while ((mSpine = [sEnumerator nextObject])) {
        if (xPos <= [mSpine endMeasure])
            return [system firstMeasure] + i;
        i++;
    }
    return [system lastMeasure];
}		
/*******************************/
- (NWStaff *)closestStaffAbove:(float)yPos;
{
    int i;
    System *theSystem = [CPAGE findSystemAboveFromY:yPos];
    for (i = 1; i < [[theSystem staffList] count]; i++) {
        if (yPos > [(NWStaff *)[[theSystem staffList] objectAtIndex:i] top])
            return [[theSystem staffList] objectAtIndex:i-1];
    }
    return [[theSystem staffList] lastObject];
}
/*******************************/
- (NWStaff *)closestStaffAboveOnAnyPage:(int)mNum :(float)yPos
{
    int i;
    Page *thePage = [self findPageOfMeasure:mNum];
    System *theSystem = [thePage findSystemAboveFromY:yPos];
    for (i = 1; i < [[theSystem staffList] count]; i++) {
        if (yPos > [(NWStaff *)[[theSystem staffList] objectAtIndex:i] top])
            return [[theSystem staffList] objectAtIndex:i-1];
    }
    return [[theSystem staffList] lastObject];
}
/*******************************/
- (NWStaff *)closestStaffOnAnyPage:(int)mNum :(float)yPos
{
    float max = 10000.0;
    float dist;
    id staff;
    NWStaff *theStaff = nil;
	Page *thePage = [self findPageOfMeasure:mNum];
	System *theSystem = [thePage findSystemFromY:yPos];
    NSEnumerator *sEnumerator = [[theSystem staffList] objectEnumerator];	
	if (isNoteWriterScore) {
		theStaff = (NWStaff *)[thePage findNWStaff:(int)yPos];	
	}
	if (!theStaff) {		
		while ((staff = [sEnumerator nextObject])) {
			dist = fabs([staff midLine] - yPos);
			if (dist < max) {
				max = dist;
				theStaff = staff;
			}
		}
    }
    return theStaff;
}
	
/*******************************/
- (NWStaff *)topStaffOnPage:(int)pNum
{
	Page *thePage = [pageList objectAtIndex:pNum];
	return [[[[thePage systemList] objectAtIndex:0] staffList] objectAtIndex:0];
}
/*******************************/
- (NWStaff *)topStaffOnThisPage
{
	return [[[[[pageList objectAtIndex:cPage] systemList] objectAtIndex:0] staffList] objectAtIndex:0];
}
	
/*******************************/
- (System *)systemFrom:(float)yPos
{
    return [CPAGE findSystemFromY:yPos];
}
/*******************************/
- (NWStaff *)closestStaffInSystem:(System *)system :(float)yPos
{
    float max = 10000.0;
    float dist;
    id staff;
    NWStaff *theStaff = nil;
    NSEnumerator *sEnumerator = [[system staffList] objectEnumerator];
	if (isNoteWriterScore) {
		theStaff = (NWStaff *)[CPAGE findNWStaff:(int)yPos];	
	}
	if (!theStaff) {
		while ((staff = [sEnumerator nextObject])) {
			dist = fabs([staff midLine] - yPos);
			if (dist < max) {
				max = dist;
				theStaff = staff;
			}
		}
	}
    return theStaff;
}
/*******************************/
- (NWStaff *)closestStaffAboveInSystem:(System *)system :(float)yPos
{
	id staff;
	NWStaff *theStaff = nil;
	NSEnumerator *sEnumerator = [[system staffList] reverseObjectEnumerator];
	if (isNoteWriterScore) {
		return (NWStaff *)[CPAGE findNWStaff:(int)yPos];	
	}
	if (!theStaff) {
		while ((staff = [sEnumerator nextObject])) {
			if (yPos <= [staff topLine]) return staff;
		}
	}
	return [[system staffList] objectAtIndex:0];
}	
	
/*******************************/
- (NWStaff *)closestStaff:(float)yPos;
{
    float max = 10000.0;
    float dist;
    id staff;
    NWStaff *theStaff = nil;
    System *theSystem = [CPAGE findSystemFromY:yPos];
    NSEnumerator *sEnumerator = [[theSystem staffList] objectEnumerator];	
	if (isNoteWriterScore) {
		theStaff = (NWStaff *)[CPAGE findNWStaff:(int)yPos];	
	}
	if (!theStaff) {		
		while ((staff = [sEnumerator nextObject])) {
			dist = fabs([staff midLine] - yPos);
			if (dist < max) {
				max = dist;
				theStaff = staff;
			}
		}
    }
    return theStaff;
}
/*************************/
/*************************/
static BOOL isAHomeKey(unsigned short cCode)
{
    if (cCode == NSHomeFunctionKey) return YES;
    else if (cCode == NSBeginFunctionKey) return YES;
    else if (cCode == NSEndFunctionKey) return YES;
    else if (cCode == NSPageUpFunctionKey) return YES;
    else if (cCode == NSPageDownFunctionKey) return YES;
    return NO;
}
/*******************************/
#define WIN_OVERLAP 24.0
- (void)processHomeKey:(unsigned short)cCode :(BOOL)shiftOn
{
    PageView *thisPage = [self pageView];
    NSRect visibleRect = [thisPage visibleRect];
    NSPoint cPoint = visibleRect.origin;
    float winHeight = visibleRect.size.height - WIN_OVERLAP;
    switch (cCode){
        case NSHomeFunctionKey:
        case NSBeginFunctionKey:
           if (shiftOn) {
                [self jumpPage:0]; 
                thisPage = [self pageView];               
                cPoint = NSMakePoint(0.0, docRect.size.height);
                [thisPage scrollPointToVisible:cPoint];
           }
            else {
                cPoint = NSMakePoint(0.0, docRect.size.height);
                [thisPage scrollPointToVisible:cPoint];
            }
            break;
        case NSEndFunctionKey:
            if (shiftOn) {
                [self jumpPage:(int)[pageList count] - 1];
                thisPage = [self pageView];               
            	cPoint = NSMakePoint(docRect.size.width, 0.0);
           	[thisPage scrollPointToVisible:cPoint];
            }
            else {
           	cPoint = NSMakePoint(docRect.size.width, 0.0);
           	[thisPage scrollPointToVisible:cPoint];
            }
            break;
        case NSPageUpFunctionKey:
            if (shiftOn) {
                [self previousPage];
            }
            else {
                if (NSMaxY(visibleRect) < docRect.size.height) {
                    cPoint.y =  NSMaxY(visibleRect) + winHeight;
                    [thisPage scrollPointToVisible:cPoint];
                }
            }
            break;
        case NSPageDownFunctionKey:
            if (shiftOn) {
                [self nextPage];
            }
            else {
                if (NSMinY(visibleRect) > 0.0) {
                    cPoint.y = visibleRect.origin.y - winHeight;
                    [thisPage scrollPointToVisible:cPoint];
                }
            }
            break;
    }
}

/*******************************/
- (BOOL)checkForNumber:(NSEvent *)theEvent
{
	NSString *characters = [theEvent charactersIgnoringModifiers];
	if (isANumber([characters characterAtIndex:0])) return YES;
	return NO;
}
/*******************************/
- (void)keyDown:(NSEvent *)theEvent
{
    unsigned short kCode = [theEvent keyCode];
    unsigned short cCode = 0;
    BOOL shiftDown = NO;
    if ([[theEvent characters] length]) cCode = [[theEvent characters] characterAtIndex:0];
    
    if ([theEvent modifierFlags] & NSEventModifierFlagShift) shiftDown = YES;
    if ((cCode == _DEL || cCode == _BS) && ((whatFlag == SELECT || whatFlag == SELECT_SCORE) ||
                                            (whatFlag == INSERT && [theEvent modifierFlags] & NSEventModifierFlagOption))) {
			[[controller editor] doDelete];
			return;
	}
    if (cCode == _ESC) {
        [self switchMode];
        return;
    }
    if ([controller cypherPanel] && [[controller cypherPanel] isVisible]) {
        if (isAnArrowKey(cCode) || (cCode >= 48 && cCode <= 57) || cCode == 13 || cCode == 3) {
            [[controller cypherView] passKeyStroke:cCode];
            return;
        }
    }
    if ([controller ancientChinesePanel] && [[controller ancientChinesePanel] isVisible]) {
        if (isAnArrowKey(cCode) || (cCode >= 48 && cCode <= 57) || cCode == 13 || cCode == 3) {
            [[controller ancientView] passKeyStroke:cCode];
            return;
        }
    }
   if (isAnArrowKey(cCode)) {
       if ([theEvent modifierFlags] & NSEventModifierFlagOption)
            [self vaAdjust:whichArrowKey(cCode)];
       else if ([theEvent modifierFlags] & NSEventModifierFlagControl)
			[controller selectNextImage:self];
       else if ([theEvent modifierFlags] & NSEventModifierFlagShift) {
           [[controller editor] arrowMoveOctave:whichArrowKey(cCode)];
       }
       else [[controller editor] arrowMove:whichArrowKey(cCode)];
    }
   else if ([controller quickKeysOn] && isAQuickKey(kCode) && !([theEvent modifierFlags] & NSEventModifierFlagOption)) {
		[[controller chooser] enterQuickKey:kCode :theEvent];
    }
   else if ((whatFlag == SELECT || whatFlag == SELECT_SCORE) && ([theEvent modifierFlags] & NSEventModifierFlagOption) && [self checkForNumber:theEvent]) {
        [[self editor] setEraseRect:[controller editList] inScore:self];
	 	[[controller player] sendMessagesNow:[controller editList] :[theEvent charactersIgnoringModifiers] fromScore:self];
		[[self pageView] removeEditRect];
		[[self pageView] ungrayNotes];
		[[self editor] setRedrawMeasures:[controller editList] inScore:self];
	}
    else if (isAHomeKey(cCode)){
        [self processHomeKey:cCode :shiftDown];
    }
    else if (whatFlag == INSERT || whatFlag == INSERT_TEXT || whatFlag == INSERT_MAX ||
             whatFlag == INSERT_LYRICS || whatFlag == INSERT_DIM || whatFlag >= INSERT_FWD) {
        [[controller chooser] processKey:theEvent];
    }
    else if ((whatFlag == DRAW_TUPLET && isANumber(cCode)) ||
            (whatFlag == DRAW_MREST && isANumber(cCode)))
        [[controller chooser] processKey:theEvent];
    else {
        if (cCode != _SPACE) {
            [self changeMode:INSERT];	// was controller
            [self setWhatFlag:INSERT];	// was controller
            [[controller chooser] setClearCommand:YES];
        }
        [[controller chooser] processKey:theEvent];
    }
}
/*******************************/
/*******************************/
/*******************************/
- (void)insertText:(NSString *)aString
{
//    fprintf(stderr, "WE ARE READY TO INSERT %s\n", [aString UTF8String]);
}
/*******************************/
- (float)beatCounter
{
    return beatCounter;
}
/*******************************/
- (void)setPreviousPos:(float)savedBeatPos :(int)savedMeasure
{
    prevBeatCounter = savedBeatPos;
    prevMeasure = savedMeasure;
}
/*******************************/
- (Chooser *)chooser
{
    return [controller chooser];
}
/*******************************/
- (int)cMeasure
{
    return cMeasure;
}
/*******************************/
- (int)staffNumber
{
    return staffNumber;
}
/*******************************/
- (NSMutableArray *)beamList
{
    return beamList;
}
/*******************************/
- (int)cVoice
{
    return cVoice;
}
/*******************************/
- (float)scoreCursorPos
{
    return scoreCursorPos;
}
/*******************************/
- (void)insertNewNote:(id)theImage
{
    id returnImage;
//	id pView;
#ifdef SMART_SLUR
	[recentList addObject:theImage];
#endif
    returnImage = [[[voices objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]] addNoteOrChord:theImage update:YES];
    if ([returnImage routineCode] != CHORD) {
		[self imageToCache:returnImage];
     }
    [self addToBeamArray:returnImage];
    [self checkTuplets:theImage];
}
/*******************************/ 
- (id)insertNewGraceNote:(id)theImage
{
#ifdef SMART_SLUR
	[recentList addObject:theImage];
#endif
    id returnImage = [[[voices objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]] insertGraceNoteOrChord:theImage];
    return returnImage;
}
/*******************************/
- (void)insertNewRest:(id)theImage
{
    [[[voices objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]]
                addRest:theImage];
    [self imageToCache:theImage];
    [self addToBeamArray:theImage];
    [self checkTuplets:theImage];
}	
/*******************************/
- (void)incrementCursorPast:(id)note
{
    System *system;
    int saveMNum;
    int mNum;
    float saveBCounter;
    float dPos;
    float newBeatPos;
    int lastMeasure = [CPAGE lastMeasure];
#ifdef NA_VERSION_2
	if ([controller alignmentOn] && [controller autoIncrement]) {
#else
    if ([self alignmentOn] && [self autoIncrement]) {
#endif
        if (!isAnyGraceNote([note routineCode])) {
            gStaffNumber = [[note staffAssoc] gStaffNum];
            mNum = [note measureNum];
            prevBeatCounter = beatCounter;
            prevMeasure = cMeasure;
            dPos = [[mInfoList objectAtIndex:mNum] realBeat:[note beatPos]];
            dPos = [[controller chooser] nextBeatPos:dPos :[note noteDuration] :&mNum inScore:self];
            newBeatPos = [[mInfoList objectAtIndex:mNum] beatsFromDuration:dPos];
            newBeatPos = [self roundCounter:newBeatPos];
            cMeasure = mNum;
            beatCounter = newBeatPos;
            if (prevMeasure != cMeasure) {
                system = [self findSystemFromMeasure:prevMeasure];
                if (system != [self findSystemFromMeasure:cMeasure] && [controller autoFormat])
                    [[controller formatter] formatTheSystem:system];
                
                if (cMeasure > lastMeasure) {
#ifdef NA_VERSION_2
					if ([controller autoPageTurns]) {
#else
                    if ([self autoPageTurns]) {
#endif
                        saveMNum = cMeasure;
                        saveBCounter = beatCounter;
                        [self checkScroll];
                        beatCounter = saveBCounter;
                        cMeasure = saveMNum;
                    }
                    else {
                        beatCounter = prevBeatCounter;
                        cMeasure = prevMeasure;
                    }
                }
            }
            [self setCursor];
            [beatOutlet setFloatValue:beatCounter + 1.0];
            [self displayMeasureNum];
        }
    }
}
/*******************************/
- (void)incrementCursorPastTies:(id)note
{
    System *system;
    int saveMNum;
    int mNum;
    float curDurPos;
    float newDurPos = 0.0;
    float saveBCounter;
    int lastMeasure = [CPAGE lastMeasure];
#ifdef NA_VERSION_2
	if ([controller alignmentOn] && [controller autoIncrement]) {
#else
		if ([self alignmentOn] && [self autoIncrement]) {
#endif
			while ([note tiedTo]) note = [note tiedTo];
        mNum = [note measureNum];
        curDurPos = [[mInfoList objectAtIndex:mNum] realBeat:[note beatPos]];
        newDurPos = [[controller chooser] nextBeatPos:curDurPos :[note noteDuration] :&mNum inScore:self];
        gStaffNumber = [[note staffAssoc] gStaffNum];
        prevBeatCounter = beatCounter;
        prevMeasure = cMeasure;
        newDurPos = [self roundCounter:newDurPos];
        cMeasure = mNum;
        beatCounter = [[mInfoList objectAtIndex:mNum] beatsFromDuration:newDurPos];
        if (prevMeasure != cMeasure) {
            system = [self findSystemFromMeasure:prevMeasure];
            if (system != [self findSystemFromMeasure:cMeasure] && [controller autoFormat])
                [[controller formatter] formatTheSystem:system];
            if (cMeasure > lastMeasure) {
#ifdef NA_VERSION_2
				if ([controller autoPageTurns]) {
#else
                    if ([self autoPageTurns]) {
#endif
					saveMNum = cMeasure;
                    saveBCounter = beatCounter;
                    [self checkScroll];
                    beatCounter = saveBCounter;
                    cMeasure = saveMNum;
                }
                else {
                    beatCounter = prevBeatCounter;
                    cMeasure = prevMeasure;
                }
            }
        }
        [self setCursor];
        [beatOutlet setFloatValue:beatCounter + 1.0];
        [self displayMeasureNum];
    }
}
/*******************************/
- (void)incrementCursorBy:(float)dur
{
#ifdef NA_VERSION_2
    if ([controller alignmentOn]) {
#else
    if ([self alignmentOn]) {
#endif
        prevBeatCounter = beatCounter;
        prevMeasure = cMeasure;
        beatCounter += [[mInfoList objectAtIndex:cMeasure] beatsFromDuration:dur];
        beatCounter = [self roundCounter:beatCounter];
        [self checkForBarline];
        [self setCursor];
     }
}
/*******************************/
- (void)addToBeamArray:(id)theImage
{
    float durPos,startDur;
    MeasureInfo *mInfo = [mInfoList objectAtIndex:[theImage measureNum]];
    if ([controller autoBeam] && isANoteOrRest([theImage routineCode])) {
        durPos = durRound([mInfo realBeat:[theImage beatPos]] + [theImage noteDuration]);
         if ([self checkBeamedNote:theImage]) {
            if ([theImage isBeamed]) {}
            else if (![self addToExistingBeam:theImage]) {
                if ([mInfo shouldBeamNow:durPos :&startDur]) {
                    [self buildBeamList:[theImage voiceNum] :[theImage measureNum] from:startDur to:durPos];
                }
            }
        }
        else {	/* IS A REST OR LARGE NOTE VALUE */
            durPos = durPos - [theImage noteDuration];
            startDur = [mInfo getStartDurBefore:durPos];
            [self buildBeamList:[theImage voiceNum] :[theImage measureNum] from:startDur to:durPos];
        }
    }
}
/*******************************/
- (void)checkTuplets:(id)theImage
{
    float durPos, startDur;
    MeasureInfo *mInfo;
	mInfo = [mInfoList objectAtIndex:[theImage measureNum]];
	durPos = [self roundCounter:[mInfo realBeat:[theImage beatPos]] + [theImage noteDuration]];
	if ([mInfo shouldBeamNow:durPos :&startDur]) {
		if ([mInfo allowsHalfMeasure]) {
			if (durPos == [mInfo halfBeats]) startDur = 0.0;
			else if (durPos == [mInfo fullBeats]) startDur = [mInfo halfBeats];
		}
		[self buildTuplet:[theImage voiceNum] :[theImage measureNum] from:startDur to:durPos];
	}
}
/*******************************/
- (void)buildTuplet:(int)theVoice :(int)theMeasure from:(float)startDur to:(float)endBeat
{
    id note;
    int newSize = 0;
    NSEnumerator *nEnumerator = [[[[voices objectAtIndex:theVoice] objectAtIndex:theMeasure] noteList] objectEnumerator];
    float bMult = [[mInfoList objectAtIndex:theMeasure] beatMultiplier];
    while ((note = [nEnumerator nextObject])) {
        if ([note beatPos] * bMult >= endBeat) {
            [self doTuplet];
        }
        else if (isANoteOrRest([note routineCode]) &&
                 [note tuplet] != 1 && ![note tupletImage]) {
            if ([tupletList count] == 0) {
                newSize = [note tuplet];
            }
            else if ([note tuplet] != newSize){
                [self doTuplet];
                newSize = [note tuplet];
            }
            [tupletList addObject:note];
        }
    }
    [self doTuplet];
}
/*******************************/
- (void)doTuplet
{
    if ([tupletList count] > 1) [[controller chooser] makeTuplet:tupletList];
    [tupletList removeAllObjects];
}
/*******************************/
- (BOOL)addToExistingBeam:(id)theImage
{
    NWBeam *theBeam;
    id image;
    MeasureInfo *mInfo = [mInfoList objectAtIndex:[theImage measureNum]];
    NSEnumerator *nEnumerator = [[[[voices objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]] noteList] objectEnumerator];
    while ((image = [nEnumerator nextObject])) {
        if (isANoteOrNathan([image routineCode])) {
            if ([image isFirstNote]) {
                theBeam = [image beam];
                if ([theImage beatPos] >= [[theBeam startNote] beatPos] &&
                    [theImage beatPos] < durRound([[theBeam endNote] beatPos] +
                         [mInfo beatsFromDuration:[theBeam finalDuration]])) {
                    [theBeam addNoteToBeam:theImage];
                    return YES;
                }
            }
        }
    }
    return NO;
}
/*******************************/
/* version 1.51a this was modified - if the start value does not aline with a beat then add notes from previous beats.....
*/
/* this should also check that there is no gap between the end of one note/rest and the next - it should be treated as a rest in that case.....
*/
- (void)buildBeamList:(int)theVoice :(int)theMeasure from:(float)startDur
        to:(float)endDur
{
    id note;
    MeasureInfo *mInfo = [mInfoList objectAtIndex:theMeasure];
    NSMutableArray *nList = [[[voices objectAtIndex:theVoice] objectAtIndex:theMeasure] noteList];
    NSEnumerator *nEnumerator = [nList objectEnumerator];
    float bMult = [mInfo beatMultiplier];
	[beamList removeAllObjects];
    while ((note = [nEnumerator nextObject])) {
        if (isAnyNote([note routineCode]) || ([[controller getPreferences] includeRestsInBeams] && isAnyRest([note routineCode]))) {
			if ([note beatPos] * bMult < endDur) {
				if (![note isBeamed] && [self checkBeamedNote:note]) [beamList addObject:note];
			}
		}
	}
	[self doBeamUpTo:endDur];

}		
/*******************************/
- (void)doBeamUpTo:(float)finalDur
{
    NSEnumerator *enum1 = [beamList objectEnumerator];
    MeasureInfo *mInfo;
    float startPos, endPos;
    id aNote;
    int theMeasure;
	float bMult; 

    NSMutableArray *tempList = [[NSMutableArray alloc] initWithCapacity:[beamList count]];
    if ([beamList count] > 1) {
        aNote = [enum1 nextObject];
        theMeasure = [aNote measureNum];		
        mInfo = [mInfoList objectAtIndex:theMeasure];		
		bMult = [mInfo beatMultiplier];
        startPos = durRound([mInfo realBeat:[aNote beatPos]]);
        endPos = durRound([mInfo realBeat:[aNote beatPos]] + [aNote noteDuration]);
        [tempList addObject:aNote];
        while ((aNote = [enum1 nextObject])) {
            startPos = durRound([mInfo realBeat:[aNote beatPos]]);
            if (startPos - endPos > 0.001) {
                if ([tempList count] > 1) {
					 if ([self checkCrossesBeat:tempList :mInfo]) [[controller chooser] makeBeam:tempList];
                }
                [tempList removeAllObjects];
            }
            [tempList addObject:aNote];
            endPos = durRound(startPos + [aNote noteDuration]);
			if ([self checkBeamCandidate:tempList :mInfo :endPos :finalDur]) {
                if ([tempList count] > 1) {
                   	if ([self checkCrossesBeat:tempList :mInfo]) [[controller chooser] makeBeam:tempList];
				}
                [tempList removeAllObjects];				
			}
        }   
		if ([self checkBeamCandidate:tempList :mInfo :endPos :finalDur]) {
		   if ([tempList count] > 1) {
			  	if ([self checkCrossesBeat:tempList :mInfo]) [[controller chooser] makeBeam:tempList]; 
        	}
		}
        [tempList removeAllObjects];
    }
    [beamList removeAllObjects];
}

// make sure the note doesn't start part way through a beat and end part way through the next....
// return YES if it is OK to beam this group
/*******************************/
- (BOOL)checkCrossesBeat:(NSMutableArray *)bList :(MeasureInfo *)mInfo
{
	int i;
	float nextDur;
//	float beatSize = [mInfo getBeatSize];
	float startBeat = [mInfo realBeat:[[bList objectAtIndex:0] beatPos]];
	float endBeat = [mInfo realBeat:[[bList lastObject] beatPos]];
	
//	int b1 = (int)(startBeat / beatSize);
//	int b2 = (int)(endBeat / beatSize);
	if ([mInfo checkSameBeat:startBeat :endBeat]) return YES;

	if ([mInfo isAlignedToBeat:startBeat]) return YES;

//	if (fmod(startBeat, beatSize) == 0.0) return YES;

	for (i = 1; i < [bList count]; ++i) {
		nextDur = [mInfo realBeat:[[bList objectAtIndex:i] beatPos]];
		if ([mInfo isAlignedToBeat:nextDur]) return NO;
//		if (fmod([mInfo realBeat:[[bList objectAtIndex:i] beatPos]], beatSize) == 0.0) {
//			return NO;
//		}
	}
	return YES;
}
//RULE 1 - if mod of startPos and endPos then we have a full beat of notes
//RULE 2 - remove any notes that belong to previous beat groups
/*******************************/

- (BOOL)checkBeamCandidate:(NSMutableArray *)bList :(MeasureInfo *)mInfo :(float)endPos :(float)finalDur
{
	float startPos;
	NSEnumerator *enum1;
	id note;
	int i;
	int thisBeatGroup, nextBeatGroup;
	float beatSize = [mInfo getBeatSize];
	float endOfNote;
	BOOL split = NO;
	if ([bList count] < 2) return NO;
	
//	if (fmod(endPos, beatSize) != 0.0 && fabs(endPos-finalDur) > 0.001) return NO;
	if ([mInfo isAlignedToBeat:endPos] == NO && fabs(endPos-finalDur) > 0.001) return NO;
	
	startPos = durRound([mInfo realBeat:[[bList objectAtIndex:0] beatPos]]);	
	//RULE 1 - if mod of startPos and endPos then we have a full beat of notes	
	if ([mInfo checkFullBeat:startPos:endPos]) return YES;	
//	if (fmod(startPos, beatSize) == 0.0 && fmod(endPos, beatSize) == 0.0) {
//		return YES;
//	}
	enum1 = [bList objectEnumerator];
	
	thisBeatGroup = [mInfo beatGroupOf:endPos] - 1;
//	thisBeatGroup = (int)(endPos / beatSize) - 1;
	
//	NSLog(@"this group is %d", thisBeatGroup);
	//RULE 2 - remove any notes that belong to previous beat groups
	// we could make exceptions for tuplets...
	for (i = 0; i < [bList count]; ++i) {
		note = [bList objectAtIndex:i];
		startPos = durRound([mInfo realBeat:[note beatPos]]);
		endOfNote = durRound(startPos + [note noteDuration]);
		nextBeatGroup = [mInfo beatGroupOf:startPos];
//		nextBeatGroup = (int)(startPos / beatSize);
		if (nextBeatGroup < thisBeatGroup) {
			if([note tuplet] == 1 || fmod(endOfNote, beatSize) == 0.0) {
				[bList removeObjectAtIndex:i];
				i--;  // we need to decrement here.....
			}
		}
	}

	// RULE 3 -- first check to see if any of the notes end on a beat division
	// if they don't then it is a tuplet that crosses multiple beats...
	for (i = 0; i < [bList count] - 1; ++i) {
		if ([mInfo isAlignedToBeat: [mInfo realBeat:[[bList objectAtIndex:i] beatPos]]]) split = YES;
//		if (fmod([mInfo realBeat:[[bList objectAtIndex:i] beatPos]], beatSize) == 0.0) split = YES;
	}
	if (!split) return YES;
	if ([bList count] > 1) return YES;	
	return NO;
}
/*  SAVED ROUTINE...
- (BOOL)checkBeamCandidate:(NSMutableArray *)bList :(MeasureInfo *)mInfo :(float)endPos :(float)finalDur
{
	float startPos;
	NSEnumerator *enum1;
	id note;
	int i;
	int thisBeatGroup, nextBeatGroup;
	float beatSize = [mInfo getBeatSize];
	float endOfNote;
	BOOL split = NO;
	if ([bList count] < 2) return NO;
	if (fmod(endPos, beatSize) != 0.0 && fabs(endPos-finalDur) > 0.001) return NO;
	startPos = durRound([mInfo realBeat:[[bList objectAtIndex:0] beatPos]]);
	
	NSLog(@"checkBeamCandidate.... %f", startPos);
	
	NSLog(@"we need to check mInfo for .to see if these are aligned to different beats %f %f", startPos, endPos);
	
	
	//RULE 1 - if mod of startPos and endPos then we have a full beat of notes	
	if ([mInfo checkFullBeat:startPos:endPos]) return YES;	
//	if (fmod(startPos, beatSize) == 0.0 && fmod(endPos, beatSize) == 0.0) {
//		return YES;
//	}
	enum1 = [bList objectEnumerator];
	thisBeatGroup = (int)(endPos / beatSize) - 1;
	
//	NSLog(@"this group is %d", thisBeatGroup);
	//RULE 2 - remove any notes that belong to previous beat groups
	// we could make exceptions for tuplets...
	for (i = 0; i < [bList count]; ++i) {
		note = [bList objectAtIndex:i];
		startPos = durRound([mInfo realBeat:[note beatPos]]);
		endOfNote = durRound(startPos + [note noteDuration]);
		nextBeatGroup = (int)(startPos / beatSize);
		if (nextBeatGroup < thisBeatGroup) {
			if([note tuplet] == 1 || fmod(endOfNote, beatSize) == 0.0) {
				[bList removeObjectAtIndex:i];
				i--;  // we need to decrement here.....
			}
		}
	}

	// RULE 3 -- first check to see if any of the notes end on a beat division
	// if they don't then it is a tuplet that crosses multiple beats...
	for (i = 0; i < [bList count] - 1; ++i) {
		if (fmod([mInfo realBeat:[[bList objectAtIndex:i] beatPos]], beatSize) == 0.0) split = YES;
	}
	if (!split) return YES;
	if ([bList count] > 1) return YES;	
	return NO;
}
*/
/*******************************/
- (BOOL)checkBeamedNote:(id)theImage
{
    if (isANoteOrNathan([theImage routineCode])) {
        if ([theImage isBeamed]) return YES;
        if ([theImage routineCode] >= EIGHTHNOTE &&
            [theImage routineCode] <= ONETWENTYNOTE)
            return YES;
        if ([theImage routineCode] >= N_EIGHTHNOTE &&
            [theImage routineCode] <= N_SIXTYNOTE)
            return YES;
        if ([theImage routineCode] == CHORD) {
            if ([theImage nANoteType] >= EIGHTHNOTE &&
                [theImage nANoteType] <= ONETWENTYNOTE)
                return YES;
        }
    }
	if ([[controller getPreferences] includeRestsInBeams]) {
		if (isARest([theImage routineCode])) {
			if ([theImage isBeamed]) return YES;
			if ([theImage routineCode] >= EIGHTHREST &&
				[theImage routineCode] <= ONETWENTYREST)
				return YES;
			}
	}
    return NO;
}
/*******************************/
- (void)checkForBarline;
{
    int maxBeats = [[mInfoList objectAtIndex:cMeasure] numBeats];
    if (beatCounter >= (float)maxBeats) {
        beatCounter -= (float)maxBeats;
        [self checkNextMeasure];
    }
    [beatOutlet setFloatValue:beatCounter+1.0];
}
/*******************************/
- (float)pageScale
{
    return pageScale;
}
/*******************************/
- (int)voicesPerStaff
{
    return voicesPerStaff;
}
/*******************************/
- (void)addLyric:(id)lyricImage
{
    [lyricList addObject:lyricImage];
}
/*******************************/
- (void)checkPreviousLyric:(id)nextLyric
{
    id lyric;
    NSEnumerator *sEnumerator = [lyricList objectEnumerator];
    while ((lyric = [sEnumerator nextObject])) {
        if ([lyric hasDash] && [lyric dashTo] == nextLyric) {
            if ([self onSamePage:lyric :nextLyric])
                [self imageToCache:lyric];
            else [nextLyric drawEndDash];
        }
    }
}
/*******************************/
- (void)adjustLyricsIn:(NWStaff *)theStaff to:(float)newYPos
{
    id lyric;
    NSEnumerator *sEnumerator = [lyricList objectEnumerator];
    while ((lyric = [sEnumerator nextObject])) {
        if ([lyric staffAssoc] == theStaff) {
            [lyric sety1:newYPos];
        }
    }
	sEnumerator = [splitGraphicList objectEnumerator];
	id graphic;
	while ((graphic = [sEnumerator nextObject])) {
		if ([graphic routineCode] == EXTENDED_PEDAL) {
			[graphic adjustToStaff];
		}
	}
}
/*******************************/
- (int)cVerse
{
    return cVerse;
}
/*******************************/
- (float)verseLeading
{
    return verseLeading;
}
/*******************************/
- (void)addText:(id)textImage
{
    if (![textList containsObject:textImage]) [textList addObject:textImage];
}
/*******************************/
- (void)addHeaderText:(id)textImage
{
    if (![headerList containsObject:textImage]) [headerList addObject:textImage];
}
/*******************************/
- (void)addTitleText:(id)textImage
{
    if (![titleList containsObject:textImage]) [titleList addObject:textImage];
}
/*******************************/
- (void)endEditingInText
{
    id textImage = nil;
    id nAText;
    NSEnumerator *tEnumerator;
    NSText *theText;
    textImage = [textList lastObject];
    if (textImage) {
        theText = [(NWText *)textImage text];
        if (![[theText string] length]) {
            [[[voices objectAtIndex:[textImage voiceNum]]
              objectAtIndex:[textImage measureNum]] removeImage:textImage];
            [textList removeObject:textImage];
        }
    }
    textImage = [titleList lastObject];
    if (textImage) {
        theText = [(NWText *)textImage text];
        if (![[theText string] length]) {
            [[[voices objectAtIndex:[textImage voiceNum]]
              objectAtIndex:[textImage measureNum]] removeImage:textImage];
            [titleList removeObject:textImage];
        }
	}
    tEnumerator = [textList objectEnumerator];
    while ((nAText = [tEnumerator nextObject])) {
        [[(NWText *)nAText text] setSelectedRange:(NSRange){0,0}];
    }
    tEnumerator = [titleList objectEnumerator];
    while ((nAText = [tEnumerator nextObject])) {
        [[(NWText *)nAText text] setSelectedRange:(NSRange){0,0}];
    }
}
/*******************************/
- (void)resetAllText
{
	NSEnumerator *enum1 = [pageViewList objectEnumerator];
	PageView *thePage;
	PageView *savePage = CPAGEVIEW;
	if (NSAppKitVersionNumber < NSAppKitVersionNumber10_7) {
		if (!multiPageDisplay) {
//		   [[self window] disableFlushWindow];
			while ((thePage = [enum1 nextObject])) {
				[self setDocumentView:thePage];
				[thePage setPageScale:0.1];
				[thePage display];
				[thePage setPageScale:pageScale]; //was 1.0
			}
			[self setDocumentView:savePage];
//			[[self window] enableFlushWindow];
		}
		else {
			if (printPageScale == 1.0) {
//				[[self window] disableFlushWindow];
				[self newScale:0.5];
				[previewView display];
				[self newScale:1.0];
//				[[self window] enableFlushWindow];
			}
		}
	}
	else {
	}

	[self doCache:pageRect];
//	[[self window] flushWindow];
}
/*******************************/
- (void)resizeAllText
{
/*
 id textImage;
    NSEnumerator *tEnumerator = [textList objectEnumerator];
    while ((textImage = [tEnumerator nextObject])) {
        [textImage 'Fit];
    }
    tEnumerator = [headerList objectEnumerator];
    while ((textImage = [tEnumerator nextObject])) {
        [textImage sizeToFit];
    }
*/
}
/*******************************/  
- (void)resizeText:(id)textObject
{
    id textImage;
    NSEnumerator *tEnumerator = [textList objectEnumerator];
    while ((textImage = [tEnumerator nextObject])) {
        if ([textImage text] == textObject) {
            [textImage resetCoords];
            break;
        }
    }
    tEnumerator = [titleList objectEnumerator];
    while ((textImage = [tEnumerator nextObject])) {
        if ([textImage text] == textObject) {
            [textImage resetCoords];
            break;
        }
    }
}
/*******************************/
- (void)removeTextOnPage:(int)whichPage
{
    id nAText;
    NSEnumerator *tEnumerator = [textList objectEnumerator];
	NSMutableArray *imagesToRemove = [NSMutableArray array];
    while ((nAText = [tEnumerator nextObject])) {
        if ([nAText onPage] == whichPage) {
            [imagesToRemove addObject:nAText];
			if ([nAText routineCode] == TEXT) {
				NSMutableArray *aVoice = [voices objectAtIndex:[nAText voiceNum]];
				NSMutableArray *nList = [[aVoice objectAtIndex:[nAText measureNum]] noteList];
				[nList removeObject:nAText];
			}
		}
    }
	[textList removeObjectsInArray:imagesToRemove];
	[titleList removeObjectsInArray:imagesToRemove];
	
	[imagesToRemove removeAllObjects];
	
	
    tEnumerator = [lyricList objectEnumerator];
    while ((nAText = [tEnumerator nextObject])) {
        if ([nAText onPage] == whichPage)
            [imagesToRemove addObject:nAText];
    }
	[lyricList removeObjectsInArray:imagesToRemove];
}
/*******************************/
- (void)setScoreVerse:(int)theVerse
{
    cVerse = theVerse - 1;
}
/*******************************/
- (void)setScoreLeading:(float)theLeading
{
    if (theLeading != verseLeading){
 //       [self undrawLyrics];
        [self redrawLyrics];
        verseLeading = theLeading;
        [self adjustLyrics];
        [self redrawLyrics];
    }
}
/*******************************/
- (void)adjustLyrics
{
    id lyric;
    NSEnumerator *lEnumerator = [lyricList objectEnumerator];
    while ((lyric = [lEnumerator nextObject])) {
        if ([lyric onPage] == cPage && [lyric verse] > 0) {
            [lyric adjustToStaff];
        }
    }
}
/*******************************/
- (void)redrawLyrics
{
    id lyric;
    NSEnumerator *lEnumerator = [lyricList objectEnumerator];
    while ((lyric = [lEnumerator nextObject])) {
        if ([lyric onPage] == cPage) {
            [self imageToCache:lyric];
        }
    }
}
/*******************************/
#define TUPLET_MULT 300.0
#define QUINT_MULT 500.0
#define SEPT_MULT 700.0
/*******************************/
- (void)adjustDurationTuplet:(int)tuplet :(float *)duration :(float *)startTime
{
	if (tuplet == 3) {
		*startTime = (round(*startTime * TUPLET_MULT)) / TUPLET_MULT;
		*duration = (round(*duration * TUPLET_MULT)) / TUPLET_MULT;
	}
	else if (tuplet == 5) {
		*startTime = (round(*startTime * QUINT_MULT)) / QUINT_MULT;
		*duration = (round(*duration * QUINT_MULT)) / QUINT_MULT;
	}
	else if (tuplet == 7) {
		*startTime = (round(*startTime * SEPT_MULT)) / SEPT_MULT;
		*duration = (round(*duration * SEPT_MULT)) / SEPT_MULT;
	}
}
/*******************************/
- (int)insertNoteWithTuplet:(int)keyNum :(int)vel :(float)duration :(int)tuplet atTime:(float)startTime
    onStaffNum:(int)gStaffNum inVoice:(int)vNum
	{
		float remainder;
		noteData aNoteData;
		aNoteData.velocity = vel;	
		aNoteData.keyNum = keyNum;
		aNoteData.gStaffNum = gStaffNum;
		[self adjustDurationTuplet:tuplet :&duration :&startTime];
		aNoteData.measure = [self findMeasureOfStartTime:startTime :&remainder];
		aNoteData.duration = duration;
		aNoteData.beatPos = [[mInfoList objectAtIndex:aNoteData.measure] beatsFromDuration:remainder];
		aNoteData.voiceOnStaff = vNum;
		if (tuplet == 3) {
			aNoteData.tuplet = 3;
			aNoteData.inTimeOf = 2;
		}
		else if (tuplet == 5) {
			aNoteData.tuplet = 5;
			aNoteData.inTimeOf = 4;			
		}
		else if (tuplet == 7) {
			aNoteData.tuplet = 7;
			aNoteData.inTimeOf = 4;			
		}
		else {
			aNoteData.tuplet = 1;
			aNoteData.inTimeOf = 1;			
		}
		aNoteData.artic = nil;
		aNoteData.slash = NO;
		aNoteData.headType = NORMAL_HEAD;
		aNoteData.tremolo = NO_TREM;
		aNoteData.tremOffset = NO_TREM_OFFSET;
		if ([self findStaffOfMeasure:aNoteData.measure :gStaffNum]) {
			[[controller chooser] noteFromRecorder:&aNoteData];
		}
		[self setDirty:YES];
		return (aNoteData.measure);
	}
	
/*******************************/
- (int)insertNote:(int)keyNum :(int)vel :(float)duration atTime:(float)startTime
	onStaffNum:(int)gStaffNum inVoice:(int)vNum
{
    float remainder;
    noteData aNoteData;
	aNoteData.velocity = vel;	
    aNoteData.keyNum = keyNum;
    aNoteData.duration = duration;
    aNoteData.gStaffNum = gStaffNum;
    aNoteData.measure = [self findMeasureOfStartTime:startTime :&remainder];
    aNoteData.beatPos = [[mInfoList objectAtIndex:aNoteData.measure]
                beatsFromDuration:remainder];
    aNoteData.voiceOnStaff = vNum;
    aNoteData.tuplet = 1;
    aNoteData.inTimeOf = 1;
    aNoteData.artic = nil;
    aNoteData.slash = NO;
    aNoteData.headType = NORMAL_HEAD;
    aNoteData.tremolo = NO_TREM;
    aNoteData.tremOffset = NO_TREM_OFFSET;
    if ([self findStaffOfMeasure:aNoteData.measure :gStaffNum]) {
        [[controller chooser] noteFromRecorder:&aNoteData];
    }
    [self setDirty:YES];
    return (aNoteData.measure);
}
/*******************************/
- (float)startTimeOfMeasure:(int)measure
{
    int i;
    float timeCounter = 0.0;
    if (measure < 0) timeCounter =
        ([[mInfoList objectAtIndex:0] fullMeasureDur] * measure);
    else {
        for (i = 0; i < measure; i++) {
            timeCounter += [[mInfoList objectAtIndex:i] fullMeasureDur];
        }
    }
    return timeCounter;
}
/*******************************/
- (Page *)findPageOfMeasure:(int)mNum
{
    Page *aPage;
    NSEnumerator *pEnumerator = [pageList objectEnumerator];
    while ((aPage = [pEnumerator nextObject])) {
        if (mNum >= [aPage firstMeasure] && mNum <= [aPage lastMeasure]) {
            return aPage;
        }
		if (mNum < [aPage firstMeasure]) return nil;
    }
    [self addANewPage];	
    return [self findPageOfMeasure:mNum];
}
/*******************************/
- (Page *)findPageOfSystem:(System *)system
{
    Page *aPage;
    NSEnumerator *pEnumerator = [pageList objectEnumerator];
    while ((aPage = [pEnumerator nextObject])) {
        if ([[aPage systemList] indexOfObject:system] != NSNotFound) return aPage;
    }
    return nil;
}
/*******************************/
- (System *)nextSystemOnPage:(System *)system
{
    Page *thisPage = [pageList objectAtIndex:cPage];
    NSInteger index = [[thisPage systemList] indexOfObject:system];
    if (index == NSNotFound) return nil;
    if (index + 1 == [[thisPage systemList] count]) return nil;
    else return [[thisPage systemList] objectAtIndex:index+1];
}
/*******************************/
- (System *)getNextSystem:(System *)system
{
    NSInteger index;
    int i = 0;
    Page *aPage;
    NSEnumerator *pEnumerator = [pageList objectEnumerator];
    while ((aPage = [pEnumerator nextObject])) {
        index = [[aPage systemList] indexOfObject:system];
        if (index != NSNotFound) {
            if (index + 2 < [[aPage systemList] count]) {
                return [[aPage systemList] objectAtIndex:index+1];
            }
            else if (i < [pageList count] - 1 ) {
                return [[[pEnumerator nextObject] systemList] objectAtIndex:0];
            }
            else {
                [self addANewPage];
                return [[[pEnumerator nextObject] systemList] objectAtIndex:0];
            }
        }
        i++;
    }
    return nil; /* should never return nil since it creates new pages */
}
/*******************************/
- (System *)nextSystem:(System *)system
{
    NSInteger index;
    Page *aPage;
    int i = 0;
    NSEnumerator *pEnumerator = [pageList objectEnumerator];
    while ((aPage = [pEnumerator nextObject])) {
        index = [[aPage systemList] indexOfObject:system];
        if (index != NSNotFound) {
            if (index + 2 <= [[aPage systemList] count]) {
                return [[aPage systemList] objectAtIndex:index+1];
            }
            else if (i < [pageList count] - 1 ) {
                return [[[pEnumerator nextObject] systemList] objectAtIndex:0];
            }
            else {
                return nil;
            }
        }
        i++;
    }
    return nil;
}
/*******************************/
- (System *)previousSystem:(System *)system
{
    NSInteger index;
    Page *aPage;
    NSInteger i = [pageList count] - 1;
    NSEnumerator *pEnumerator = [pageList reverseObjectEnumerator];
    while ((aPage = [pEnumerator nextObject])) {
        index = [[aPage systemList] indexOfObject:system];
        if (index != NSNotFound) {
            if (index > 0) {
                return [[aPage systemList] objectAtIndex:index-1];
            }
            else if (i > 0) {
                return [[[pEnumerator nextObject] systemList] lastObject];
            }
            else {
                return nil;
            }
        }
        i--;
    }
    return nil;
}
/*******************************/
- (NWStaff *)findStaffOfMeasure:(int)mNum :(int)sNum
{
    Page *aPage;
    NSEnumerator *pEnumerator = [pageList objectEnumerator];
    while ((aPage = [pEnumerator nextObject])) {
        if (mNum >= [aPage firstMeasure] && mNum <= [aPage lastMeasure]) {
            return ([aPage staffFromMeasure:mNum num:sNum]);
        }
    }
    return nil;
}
/*******************************/
- (NWStaff *)findGStaffOfMeasure:(int)mNum :(int)gNum
{
    Page *aPage;
    NSEnumerator *pEnumerator = [pageList objectEnumerator];
    while ((aPage = [pEnumerator nextObject])) {
        if (mNum >= [aPage firstMeasure] && mNum <= [aPage lastMeasure]) {
            return ([aPage gStaffFromMeasure:mNum num:gNum]);
        }
    }
    return nil;
}
/*******************************/
- (System *)findSystemWithStaff:(NWStaff *)sAssoc
{
    Page *aPage;
    System *aSystem;
    NSEnumerator *pEnumerator = [pageList objectEnumerator];
    NSEnumerator *sEnumerator;
    while ((aPage = [pEnumerator nextObject])) {
        sEnumerator = [[aPage systemList] objectEnumerator];
        while ((aSystem = [sEnumerator nextObject])) {
            if ([[aSystem staffList] indexOfObject:sAssoc] != NSNotFound)
                return aSystem;
        }
    }
    return nil;
}
/*******************************/
- (int)findMeasureOfStartTime:(float)startTime :(float *)remainder
{
    int i = 0;
    float timeCounter = 0.0;
    MeasureInfo *mInfo;
    NSEnumerator *mEnumerator = [mInfoList objectEnumerator];
    while ((mInfo = [mEnumerator nextObject])) {
        timeCounter += [mInfo fullMeasureDur];
        if (timeCounter > startTime) {
            *remainder = [mInfo fullMeasureDur] -
            (timeCounter - startTime);
            return i;
        }
        i++;
    }
    [self addANewPage];
    return ([self findMeasureOfStartTime:startTime :remainder]);
}
/*******************************/  // using actual beats here...
    
- (void)fillRestInMeasure:(int)mNum onStaff:(int)gNum
{
    id theNote;
    int loopCounter = 0;
    NWStaff *staff;
    float fullMeasure = [[mInfoList objectAtIndex:mNum] fullMeasureDur];
    float bMult = [[mInfoList objectAtIndex:mNum] beatMultiplier];
    float bPos = 0.0;
    int lastVoice = 0;
    if (gNum < ([voices count] / voicesPerStaff)) {
        staff = [self findGStaffOfMeasure:mNum :gNum];
        if (staff) {
            while (durRound(bPos * bMult) < fullMeasure && loopCounter < 200) {
                theNote = [self findLongestNoteAfter:bPos :mNum :staff];
                if (theNote) {
                    if (durRound([theNote beatPos]) > durRound(bPos)) {
                        [[controller chooser] insertRest:mNum :gNum :[theNote voiceNum] :([theNote beatPos] - bPos) * bMult :bPos];
                    }
					float noteDur = ([theNote routineCode] == CHORD ? [[theNote mainNote] noteDuration] : [theNote noteDuration]);
                     bPos = durRound([theNote beatPos] + (noteDur / bMult));
                    lastVoice = [theNote voiceNum];
                    loopCounter++;
                }
                else {
                    [[controller chooser] insertRest:mNum :gNum :lastVoice :fullMeasure - (bPos * bMult) :bPos];
                    bPos = durRound(fullMeasure / bMult);
                }
             }
        }
    }
}
/*******************************/
// USING REAL DURATION NOT BEATS...
- (id)findLongestNoteAfter:(float)bPos :(int)mNum :(NWStaff *)staff
{
    float saveStartTime = 1000.0;
    float bMult = [[mInfoList objectAtIndex:mNum] beatMultiplier];
    id aNote = nil;
    id keepNote = nil;
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
        aNote = [[aVoice objectAtIndex:mNum] nextNoteEndingAfter:bPos :bMult onStaff:staff];
        if (aNote) {
            if ([aNote beatPos] <= saveStartTime) {
                saveStartTime = [aNote beatPos];
                keepNote = aNote;
            }
        }
    }
    return keepNote;
}
/*******************************/
- (void)scoreSetStemDir:(int)whatDirection
{
    stemDir = whatDirection;
    cVoice = ((cVoice / voicesPerStaff) * voicesPerStaff) + stemDir;
    [self setControls];
}
/*******************************/
- (void)setStemDirFromVoice
{
    stemDir = (cVoice % voicesPerStaff);
    [stemDirOutlet selectCellWithTag:stemDir];
}
/*******************************/
- (int)whatStemDirection;
{
    return stemDir;
}
/*******************************/
- (id)barlineBeforeMeasure:(int)mNum
{
    id theBarline;
    Page *thePage;
    System *theSystem;
	if (mNum < [mInfoList count]) {
		thePage = [self findPageOfMeasure:mNum];
		theSystem = [thePage systemFromMeasure:mNum];
		if (mNum == [theSystem firstMeasure]) {
			return [theSystem brace];
		}
		else {
			theBarline = [[thePage getMSpine:mNum - 1] barline];
			return theBarline;
		}
	}
	NSLog(@"error - barline request (m. %d) exceeds end of score\n", mNum);
	return nil;	
}
/*******************************/
- (float)barlinePositionInMeasure:(int)mNum
{
    MSpine *mSpine;
	if (mNum < [mInfoList count]) {
		mSpine = [self spineFromMeasure:mNum];
		return [[mSpine barline] x1];
	}
	return 0.0;	
}
/*******************************/
- (System *)findSystemFromMeasure:(int)mNum
{
    id thePage = [self findPageOfMeasure:mNum];
	if (thePage) return [thePage systemFromMeasure:mNum];
	else {
		return nil;
	}
}
/*******************************/
- (System *)existingSystemFromMeasure:(int)mNum
{
    NSEnumerator *enumerator = [pageList objectEnumerator];
    NSEnumerator *sEnumerator;
    id page, system;
    while ((page = [enumerator nextObject])) {
        if (mNum >= [page firstMeasure] && mNum <= [page lastMeasure]) {
            sEnumerator = [[page systemList] objectEnumerator];
            while ((system = [sEnumerator nextObject])) {
                if (mNum >= [system firstMeasure] && mNum <= [system lastMeasure])
                    return system;
            }
        }
    }
    return nil;
}
/*******************************/
- (Editor *)editor
{
    return [controller editor];
}
/*******************************/
- (int)systemNumOf:(System *)system
{
    Page *page = [self findPageOfSystem:system];
    return (int)[[page systemList] indexOfObject:system];
}
/*******************************/
- (void)setCMeasure:(int)theMeasure
{
    cMeasure = theMeasure;
    [self displayMeasureNum];
}
/*******************************/
- (NSMutableArray *)pageList
{
    return pageList;
}
/*******************************/
- (float)roundCounter:(float)counter
{
    float rounded = durRound(counter);
    if ((rounded * ROUND_VALUE) == (float)((int)(rounded * ROUND_VALUE)))
        return rounded;
    else return counter;
}
/*******************************/
- (void)moveNotesInMeasure:(int)mNum toSystem:(System *)system
{
    Measure *measure;
    id note;
    int pNum,sNum;
    NSMutableArray *aVoice;
    NSEnumerator *nEnumerator;
    NSEnumerator *enumerator = [voices objectEnumerator];
    while ((aVoice = [enumerator nextObject])) {
        measure = [aVoice objectAtIndex:mNum];
        nEnumerator = [[measure noteList] objectEnumerator];
        while ((note = [nEnumerator nextObject])) {
            sNum = [system findStaffWithGNum:[[note staffAssoc] gStaffNum]];
            if (sNum != NO_STAFF) {
                if ([note routineCode] == DIMTEXT || [note routineCode] ==
                    LYRICS || [note routineCode] == MAXTEXT ||
                    [note routineCode] == FIGUREDBASS){
                    pNum = [[self findPageOfSystem:system] pageNumber];
                    if ([note onPage] != pNum) {
                        [note setPageNum:pNum];
                        if ([note routineCode] == DIMTEXT ||
                            [note routineCode] == MAXTEXT)
                            [note setPageView:[pageViewList objectAtIndex:pNum]];
                    }
                }
				else if ([note routineCode] == IMPORT_SOUND) {
					if ([self findPageViewOfMeasure:[note measureNum]] != [[note volumeSlider] superview]) {
						[note attachSlider];
					}
				}
				else if ([note routineCode] == IMPORT_BPF) {
					if ([self findPageViewOfMeasure:[note measureNum]] != [[note lockButton] superview]) {
						[note attachButton];
					}
				}
			}
            if (isAChord([note routineCode])) {
                [note setStaffAssocInChord:[system getStaff:sNum]];
                NSEnumerator *enum1 = [[note noteList] objectEnumerator];
                NWNote *cNote;
                 while ((cNote = [enum1 nextObject])) {
                    int cNum = [system findStaffWithGNum:[[cNote staffAssoc] gStaffNum]];
                    if (cNum != NO_STAFF) [cNote setStaffAssoc:[system getStaff:cNum]];
                }
                 [note recalcChordInMove];

          }
            else [note setStaffAssoc:[system getStaff:sNum]];

            if (isALyric([note routineCode]))
                [note setPointSize:[[system getStaff:sNum] pointSize]];
//            if ([note routineCode] == TIMESIG)
//               [note setBarline:[self barlineBeforeMeasure:mNum]]; // ADDED JULY 16/00
            [note adjustToStaff];
        }
    }
    [[mInfoList objectAtIndex:mNum] recalcMeasureRect];
}
/*******************************/
- (void)checkSystemShift:(System *)newSystem on:(Page *)page
{
    register int j;
    Measure *measure;
    id note;
    int sMeasure = [newSystem firstMeasure];
    int eMeasure = [newSystem lastMeasure];
    int pNum = [page pageNumber];
    NSMutableArray *aVoice;
    NSEnumerator *nEnumerator;
    NSEnumerator *enumerator = [voices objectEnumerator];
    while ((aVoice = [enumerator nextObject])) {
        for (j = sMeasure; j <= eMeasure; j++) {
            measure = [aVoice objectAtIndex:j];
            nEnumerator = [[measure noteList] objectEnumerator];
            while ((note = [nEnumerator nextObject])) {
                if ([note routineCode] == DIMTEXT || [note routineCode] == MAXTEXT || isAnASText([note routineCode]) || isALyric([note routineCode])){
                    if ([note onPage] != pNum) {
                        [note setPageNum:pNum];
                        if ([note routineCode] == DIMTEXT || [note routineCode] == MAXTEXT || isAnASText([note routineCode]))
                            [note setPageView:[pageViewList objectAtIndex:pNum]];
                    }
                }
            }
        }
    }
}

/*******************************/
- (NSMutableArray *)pageViewList
{
    return pageViewList;
}
/*******************************/
- (void)addNewMeasures:(int)addNum
{
    [mM addMeasuresToLastSystem:addNum :self];
}
/*******************************/
- (void)deleteMeasures:(int)delNum
{
    [mM deleteMeasuresFromLastSystem:delNum];

    if ([cBlock.keySigTypes respondsToSelector:@selector(removeAllObjects)]) {
//        [cBlock.keySigTypes removeAllObjects];
     }
    cBlock.keySigTypes = [[[mInfoList lastObject] keySigTypeList] mutableCopy];
    [self getLastClefs];
}
/*******************************/
- (System *)lastSystemInScore
{
    return [[[pageList lastObject] systemList] lastObject];
}
/*******************************/
- (PageView *)viewFromSystem:(System *)system
{
    return [pageViewList objectAtIndex:[[self findPageOfSystem:system] pageNumber]];
}
/*******************************/
- (VABar *)vABar
{
    return vABar;
}
/*******************************/
- (MeasureMaster *)mM
{
    return mM;
}
/*******************************/
- (int)maxVoices
{
    return (int)[voices count];
}
/*******************************/
- (void)moveVoicesinMeasure:(int)mNum startingStaff:(int)startStaff :(System *)system
{
    NSInteger i,j,k;
    int vNum;
    NSMutableArray *nList;
    for (i = [[system staffList] count]- 2; i >= startStaff; i--) {
        for (j = 0; j < voicesPerStaff; j++) {
            vNum = (int)((i * voicesPerStaff) + j);
            nList = [[[[voices objectAtIndex:vNum] objectAtIndex:mNum] noteList] mutableCopy];
            [[[[voices objectAtIndex:vNum] objectAtIndex:mNum] noteList] removeAllObjects];
            [[[[voices objectAtIndex:vNum + voicesPerStaff] objectAtIndex:mNum] noteList] removeAllObjects];
            [[[voices objectAtIndex:vNum + voicesPerStaff] objectAtIndex:mNum]
                                setNoteList:nList];
            for (k = 0; k < [nList count]; k++) {
                [[nList objectAtIndex:k] setVoiceNum:vNum+voicesPerStaff];
            }
        }
    }
}
/*******************************/
- (void)removeVoicesinMeasure:(int)mNum startingStaff:(int)startStaff :(System *)system
{
    register int i,j,k;
    int vNum;
    NSMutableArray *nList;
    for (i = startStaff; i < [[system staffList] count]; i++) {
        for (j = 0; j < voicesPerStaff; j++) {
            vNum = (i * voicesPerStaff) + j;
            nList = [[[[voices objectAtIndex:vNum + voicesPerStaff] objectAtIndex:mNum] noteList] mutableCopy];
            [[[[voices objectAtIndex:vNum + voicesPerStaff] objectAtIndex:mNum] noteList] removeAllObjects];
            [[[[voices objectAtIndex:vNum] objectAtIndex:mNum] noteList] removeAllObjects];
            [[[voices objectAtIndex:vNum] objectAtIndex:mNum] setNoteList:nList];
            for (k = 0; k < [nList count]; k++) {
                [[nList objectAtIndex:k] setVoiceNum:vNum];
            }
        }
    }
}
/*******************************/
- (void)hideVoicesOnStaff:(NWStaff *)theStaff inMeasure:(int)mNum
{
    register int i;
    int sVoice = [theStaff gStaffNum] * voicesPerStaff;
    for (i = sVoice; i < sVoice + voicesPerStaff; i++) {
        [[[voices objectAtIndex:i] objectAtIndex:mNum] setHidden:YES];
    }
}
/*******************************/
- (void)showVoicesOnStaff:(NWStaff *)theStaff inMeasure:(int)mNum
{
    register int i;
    int sVoice = [theStaff gStaffNum] * voicesPerStaff;
    for (i = sVoice; i < sVoice + voicesPerStaff; i++) {
        [[[voices objectAtIndex:i] objectAtIndex:mNum] setHidden:NO];
    }
    [[self window] makeFirstResponder:self];
}
/*******************************/
- (void)removeImagesOnStaff:(NWStaff *)theStaff inMeasure:(int)mNum
{
    NSEnumerator *nEnumerator;
    id image;
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
        nEnumerator = [[[aVoice objectAtIndex:mNum] noteList] reverseObjectEnumerator];
        while ((image = [nEnumerator nextObject])){
             if ([image staffAssoc] == theStaff) {
                [[aVoice objectAtIndex:mNum] removeImageAndFree:image];
            }
        }
    }
}
/*******************************/
/******   UNDO ROUTINES  *******/
/*******************************/
/*******************************/
/************************************/
- (void)removeImages:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
        [[[voices objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] reversibleRemoveImage:image];
    }
}
/***************************/
- (void)addImages:(NSMutableArray *)imageList
{
    id image, cImage;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NSEnumerator *enum2;
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) {
            if ([image chord]) { // essentially it was previously in a chord
                if ([[[image chord] noteList] count] == 0) {
                    [[image chord] addNoteToChord:image];
                     if ([image wasInBeam]) {
                        [[image chord] setWasInBeam:[image wasInBeam]];
                    }
                    image = [image chord];
                }
                else if (![[[image chord] noteList] containsObject:image]) {
                    [[image chord] addNoteToChord:image];
                    [[image chord] calcMainNote];
                    [[image chord] calcShifts];
                    [[image chord] getExtendedEraseRect];
                     if ([image wasInBeam]) {
                        [[image chord] setWasInBeam:[image wasInBeam]];
                    }
                    image = [image chord];
                 }
            }
            if ([image wasInBeam]) {
                [[image wasInBeam] addNoteInRedo:image];
                [image setWasInBeam:nil];
            }
        }
        if (isAChord([image routineCode])) {
            enum2 = [[image noteList] objectEnumerator];
            while ((cImage = [enum2 nextObject])) {
                if ([cImage tiedTo]) {
                    [cImage setStartsTie:YES];
                    [[cImage tiedTo] setEndsTie:YES];
                }
                if ([cImage tiedFrom]) {
                    [cImage setEndsTie:YES];
                    [[cImage tiedFrom] setStartsTie:YES];
                }
#ifdef SMART_SLUR
				if ([cImage wasInSlur]) {
					[[cImage wasInSlur] addNoteInRedo:cImage];
					[cImage setWasInSlur:nil];
				}
#endif
            }
        }
        else if (isAnyNote([image routineCode])) {
            if ([image tiedTo]) {
                [image setStartsTie:YES];
                [[image tiedTo] setEndsTie:YES];
            }
            if ([image tiedFrom]) {
                [image setEndsTie:YES];
                [[image tiedFrom] setStartsTie:YES];
            }
						
#ifdef SMART_SLUR
            if ([image wasInSlur]) {
                [[image wasInSlur] addNoteInRedo:image];
                [image setWasInSlur:nil];
            }
#endif
			if ([image tremoloBeam]) {
				[image setStartsTremoloBeam:YES];
				[[image tremoloBeamTo] setEndsTremoloBeam:YES];
				[[image tremoloBeamTo] setTremoloBeamFrom:image];
				[[image tremoloBeam] setStartNote:image];
				[[image tremoloBeam] setEndNote:[image tremoloBeamTo]];
			}
        }
        if (isAnArticulation([image routineCode])) {
            if ([image noteAssoc]) [[image noteAssoc] setArticulation:image];
        }
        else if (isAFermata([image routineCode])) {
            if ([image noteAssoc]) [[image noteAssoc] setFermata:image];
        }
        else if (isAChord([image routineCode])) {
            [[[voices objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]]
                    reinstateChord:image];
        }
        else {
            [[[voices objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]]
                    addAnyImage:image];
        }
        if (isATextImage([image routineCode])) {
            [image adjustNewText];
            [self addText:image];
        }
		if ([image routineCode]== AS_GFWDTEXT || [image routineCode] == AS_LFWDTEXT) [image attachButton];
		if ([image routineCode] == IMPORT_BPF) {
			[image adjustNewBPF];
			[self addBPF:image];
			[image attachButton];
		}
#ifdef SMART_SLUR
		if ([image routineCode] == SMARTSLUR) {
			[image reconnectNotes];
			[self addSlurToScore:image];
		}
		if ([image isSplitGraphic]) [self addSplitGraphic:image];
#endif
    }
}
/*******************************/
- (void)extractImages:(NSMutableArray *)imageList
{
    BOOL success = NO;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
        success = [[[voices objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] reversibleRemoveImage:image];
    }
}
/***************************/
/* 
the incoming chords may or may not still be part of the 
score -- if they were already there, then the beams do not get rebuilt properly....
first check to see if the beam is still there... has it been removed...
it is also necessary to rebuild the chords is the notes were in a chord
*/
- (void)reinstateImages:(NSMutableArray *)imageList
{
    id image, cImage;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NSEnumerator *enum2;
    while ((image = [enum1 nextObject])) {
       if (isAnyNoteOrRest([image routineCode])) {           
            if ([image wasInBeam]) {
                [[image wasInBeam] addNoteInRedo:image];
                [image setWasInBeam:nil];
            }
        }
	   if (isAChord([image routineCode])) {
            enum2 = [[image noteList] objectEnumerator];
            while ((cImage = [enum2 nextObject])) {
                if ([cImage tiedTo]) {
                    [cImage setStartsTie:YES];
                    [[cImage tiedTo] setEndsTie:YES];
                }
                if ([cImage tiedFrom]) {
                    [cImage setEndsTie:YES];
                    [[cImage tiedFrom] setStartsTie:YES];
                }
#ifdef SMART_SLUR
				if ([cImage wasInSlur]) {
					[[cImage wasInSlur] addNoteInRedo:cImage];
					[cImage setWasInSlur:nil];					
				}
#endif
            }
        }
        else if (isAnyNote([image routineCode])) {
            if ([image tiedTo]) {
                [image setStartsTie:YES];
                [[image tiedTo] setEndsTie:YES];
            }
            if ([image tiedFrom]) {
                [image setEndsTie:YES];
                [[image tiedFrom] setStartsTie:YES];
            }
#ifdef SMART_SLUR
			if ([image wasInSlur]) {
				[[image wasInSlur] addNoteInRedo:image];
				[image setWasInSlur:nil];
			}
#endif
			if ([image tremoloBeam] && [image tremoloBeamTo]) {
				[image setStartsTremoloBeam:YES];
				[[image tremoloBeamTo] setEndsTremoloBeam:YES];
				[[image tremoloBeam] setStartNote:image];
				[[image tremoloBeam] setEndNote:[image tremoloBeamTo]];				
			}
			if ([image tremoloBeamFrom]) {
				[image setEndsTremoloBeam:YES];
				[[image tremoloBeamFrom] setStartsTremoloBeam:YES];
				if ([[image tremoloBeamFrom] tremoloBeam]) {
					[[[image tremoloBeamFrom] tremoloBeam] setStartNote:[image tremoloBeamFrom]];
					[[[image tremoloBeamFrom] tremoloBeam]  setEndNote:image];				
				}
				
			}
			
        }
        if (isAnArticulation([image routineCode])) {
            if ([image noteAssoc]) [[image noteAssoc] setArticulation:image];
        }
        else if (isAFermata([image routineCode])) {
            if ([image noteAssoc]) [[image noteAssoc] setFermata:image];
        }
        else if (isAChord([image routineCode])) {
            [[[voices objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]]
                    reinstateChord:image];
        }
        else {
            [[[voices objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]]
                    addAnyImage:image];
        }
        if (isATextImage([image routineCode])) {
            [image adjustNewText];
            [self addText:image];
        }
		if ([image routineCode]== AS_GFWDTEXT || [image routineCode] == AS_LFWDTEXT) [image attachButton];
		if ([image routineCode] == IMPORT_BPF) {
			[image adjustNewBPF];
			[self addBPF:image];
			[image attachButton];
		}		
#ifdef SMART_SLUR
	   if ([image routineCode] == SMARTSLUR) {
		   [image reconnectNotes];
		   [self addSlurToScore:image];
	   }	
		if ((isAGraphic([image routineCode])) && [image isSplit] != NO_SPLIT) {
			[self addSplitGraphic:image];
        }
#endif
    }
}
/***************************/
- (void)setCursorFromMode
{
    [self setCursorInMode:whatFlag];
}
/***************************/
- (void)setCursorInMode:(int)mode
{
    switch (mode) {
        case INSERT: currentCursor = [controller noteCursor]; break;
        case PLACE_CURSOR: currentCursor = [controller moveCursor]; break;
        case SELECT: currentCursor = [NSCursor arrowCursor]; break;
        case SELECT_SCORE: currentCursor = [NSCursor IBeamCursor]; break;
        case INSERT_TEXT: currentCursor = [NSCursor IBeamCursor]; break;
        case INSERT_LYRICS: currentCursor = [controller moveCursor]; break;
        case INSERT_DIM: currentCursor = [NSCursor IBeamCursor]; break;
        case INSERT_MAX: currentCursor = [NSCursor IBeamCursor]; break;
        case DRAW_ARP: currentCursor = [controller crossCursor]; break;
        case DRAW_BEAM: currentCursor = [controller crossCursor]; break;
        case DRAW_SLUR: currentCursor = [controller crossCursor]; break;
        case DRAW_CRESC: currentCursor = [controller crossCursor]; break;
        case DRAW_TRILL: currentCursor = [controller crossCursor]; break;
        case DRAW_MREST: currentCursor = [controller crossCursor]; break;
        case DRAW_OCT: currentCursor = [controller crossCursor]; break;
        case DRAW_TUPLET: currentCursor = [controller crossCursor]; break;
        case DRAW_LINE: currentCursor = [controller crossCursor]; break;
        case DRAW_RECT: currentCursor = [controller crossCursor]; break;
        case DRAW_CIRCLE: currentCursor = [controller crossCursor]; break;
        case DRAW_CURVE: currentCursor = [controller crossCursor]; break;
        case QUICKSCRAWL: currentCursor = [controller pencilCursor]; break;
        case INSERT_FWD: 
		case INSERT_PFWD: 
		case INSERT_GFWD: 
		case INSERT_LFWD:
		case INSERT_KILLFWD:
			currentCursor = [NSCursor IBeamCursor]; break;
        case DRAW_FREEHAND:
        case DRAW_FREEHAND2: currentCursor = [controller pencilCursor]; break;
    }
    [[self window] invalidateCursorRectsForView:self];
}
/*******************************/
- (NSMutableArray *)staffDataList
{
    return staffDataList;
}
/*******************************/
- (int)gStaffNumber
{
    return gStaffNumber;
}
- (void)setGStaffNumber:(int)gNum { gStaffNumber = gNum; }
/*******************************/
- (NSFont *)pageNumberFont
{
	if (pageNumberFont) return pageNumberFont;
    else return [NSFont fontWithName:@"Helvetica" size:16.0];
}
/*******************************/
- (NSFont *)measureNumberFont
{
    if (measureNumberFont) return measureNumberFont;
    else return [NSFont fontWithName:@"Helvetica" size:14.0];
}
/*******************************/
- (int)measureNumberType
{
    return measureNumberType;
}
/*******************************/
- (int)measureNumberEvery
{
    return measureNumberEvery;
}
/*******************************/
- (int)measureNumberPosition
{
    return measureNumberPosition;
}
/*******************************/
- (int)measureNumberStyle
{
    return measureNumberStyle;
}
/*******************************/
- (int)measureNumberDistance
{
    return measureNumberDistance;
}
/*******************************/
- (BOOL)measureNumberAbove
{
    return measureNumberAbove;
}
/*******************************/
- (BOOL)measureNumberBelow
{
    return measureNumberBelow;
}
/*******************************/
- (int)measureAbove1
{
    return measureAbove1;
}
/*******************************/
- (int)measureAbove2
{
    return measureAbove2;
}
/*******************************/
- (int)measureHOffset
{
    return measureHOffset;
}
/*******************************/
- (int)measureNumberCode
{
    return measureNumberCode;
}
/*******************************/
- (int)measureNumberFormat
{
	return measureNumberFormat;
}
/*******************************/
- (void)setPageNumberFont:(NSFont *)theFont
{
    pageNumberFont = theFont;
}
/*******************************/
- (void)setMeasureNumberFont:(NSFont *)theFont
{
    measureNumberFont = theFont;
}
/*******************************/
- (NSFont *)lyricFont
{
    id lyric;
    if ([lyricList count]) {
        lyric = [lyricList lastObject];
        return [lyric lyricFont];
    }
    return [PREFS lyricFont];
}
/*******************************/
- (NSFont *)textFont
{
    id text;
    if ([textList count]) {
        text = [textList lastObject];
        return [text lastFont];
    }
    return [PREFS textFont];
}
/*******************************/
// this was altered because I didn't like the way it was altering the first measure number (back to 1 all the time...)

- (void)changeMeasureNumbers:font :(int)location :(int)which :(int)style
                            :(int)distance :(int)every :(id)matrix :(int)startM :(int)above1 :(int)above2 :(int)hOffset :(int)format
{
//    startMeasureNumber = startM;
    measureNumberStyle = style;
    measureNumberFont = font;
    measureNumberPosition = location;
    measureNumberDistance = distance;
    measureNumberType = which;
    measureNumberEvery = every;
    measureNumberAbove = YES;	// these are no longer used
    measureNumberBelow = NO;	// these are no longer used
    measureAbove1 = above1;
    measureAbove2 = above2;
    measureHOffset = hOffset;
	measureNumberFormat = format;

    [self calcMeasureNumbersCodeFrom:matrix];
    [self rebuildMeasureNumbersFrom:0 to:(int)([mInfoList count] - 1)];
    [self clearCache];
    [self flushCache];
}
/*******************************/
- (void)calcMeasureNumbersCodeFrom:(id)matrix
{
    int count = 1;
    int value = 0;
    int i;
    for (i = 0; i < NUM_MN_CHOICES; i++) {
        if ([(NSButton *)[matrix cellWithTag:i] state]) {
            value += count;
        }
        count += count;
    }
    measureNumberCode = value;
 }
/*******************************/
- (void)changeMeasureNumbersFrom:(int)startNum beginningAt:(int)newNum
{
    [[mInfoList objectAtIndex:startNum] setStartCountAt:newNum];
    [mM recountMeasureNumbersFrom:startNum to:(int)[mInfoList count] - 1];
    [self rebuildMeasureNumbersFrom:startNum to:(int)[mInfoList count] - 1];
    [self clearCache];
    [self flushCache];
}
/*******************************/
- (BOOL)showFirstMeasure
{
    return [(NSButton *)[controller showFirstOutlet] state];
}
/*******************************/
- (void)rebuildMeasureNumbersFrom:(int)startM to:(int)endM
{
    register int i;
    for (i = startM; i <= endM; i++) {
        [[mInfoList objectAtIndex:i] clearMeasureNumber];
    }
    [mM buildNumbers :(endM - startM) + 1 :startM];
}
/*******************************/
- (void)rebuildKeySigFrom:(int)startM to:(int)endM
{
    register int i;
    MeasureInfo *mInfo;
    for (i = startM; i <= endM; i++) {
        mInfo = [mInfoList objectAtIndex:i];
        if ([[self findSystemFromMeasure:i] firstMeasure] == i ||
            [[mInfo keySigObj] mustDraw]) {
            if ([mInfo displayKeySig]) {
                [mInfo recalcKeySig];
            }
            else {
                [self buildExistingKeySigInMeasure:i];
            }
        }
        else {
            if ([mInfo displayKeySig]) {
               [self removeKeySigOn:i];
            }
        }
        [[controller formatter] checkTimeSigInMeasure:i];
    }
}
/*******************************/
- (void)rebuildTimeSigFrom:(int)startM to:(int)endM
{
        
}
/*******************************/
- (float)labelOffset
{
    return labelOffset;
}
/*******************************/
- (int)labelJust
{
    return (int)[[controller labelJustOutlet] selectedTag];
}
/*******************************/
- (void)adjustRightMarginsFromPage:(int)pNum :(float)newRight
{
    register int i;
    id aPage;
    NSEnumerator *enum1 = [pageList objectEnumerator];
    for (i = 0; i < pNum; i++) aPage = [enum1 nextObject];
    while ((aPage = [enum1 nextObject])) {
        [aPage doRightMarginNoRedraw:newRight];
    }
    if ([self multiPageDisplay]) {
        for (PageView *pv in pageViewList) {
            [pv setNeedsDisplay:YES];
        }
    }
    else {
        [self clearCache];
        [self flushCache];
    }

}
/*******************************/
- (void)adjustLeftMarginsFromPage:(int)pNum :(float)newLeft
{
    register int i;
    id aPage;
    NSEnumerator *enum1 = [pageList objectEnumerator];
    for (i = 0; i < pNum; i++) aPage = [enum1 nextObject];
    while ((aPage = [enum1 nextObject])) {
        [aPage doLeftMarginNoRedraw:newLeft];
    }
    if ([self multiPageDisplay]) {
        for (PageView *pv in pageViewList) {
            [pv setNeedsDisplay:YES];
        }
    }
    else {
        [self clearCache];
        [self flushCache];
    }
}
/*******************************/
- (void)adjustTopMarginsFromPage:(int)pNum :(float)newTop
{
    register int i;
    id aPage;
    NSEnumerator *enum1 = [pageList objectEnumerator];
    for (i = 0; i < pNum; i++) aPage = [enum1 nextObject];
    while ((aPage = [enum1 nextObject])) {
        [aPage doTopMarginNoRedraw:newTop];
    }
    if ([self multiPageDisplay]) {
         for (PageView *pv in pageViewList) {
            [pv setNeedsDisplay:YES];
        }
    }
    else {
        [self clearCache];
        [self flushCache];
    }
}
/*******************************/
- (void)adjustBottomMarginsFromPage:(int)pNum :(float)newBottom
{
    register int i;
    id aPage;
    NSEnumerator *enum1 = [pageList objectEnumerator];
    for (i = 0; i < pNum; i++) aPage = [enum1 nextObject];
    while ((aPage = [enum1 nextObject])) {
        [aPage doBottomMarginNoRedraw:newBottom];
    }
    if ([self multiPageDisplay]) {
         for (PageView *pv in pageViewList) {
            [pv setNeedsDisplay:YES];
        }
    }
    else {
        [self clearCache];
        [self flushCache];
    }
}
/*******************************/
- (void)setEditMode:(int)newMode
{
    editMode = newMode;
}
/*******************************/
- (int)editMode
{
    return editMode;
}
/*******************************/
- (BOOL)shouldDrawButtons
{
    return shouldDrawButtons;
}
/*******************************/
- (void)setShowButtons:(BOOL)yesOrNo
{
    shouldDrawButtons = yesOrNo;
    [self clearCache];
    [self flushCache];
}
/***************************/
- (void)setAutoBeam:(BOOL)yesOrNo
{
    autoBeamOn = yesOrNo;
}
/***************************/
- (void)setAutoFormat:(BOOL)yesOrNo
{
    autoAdjust = yesOrNo;
}
/***************************/
- (BOOL)autoFormat
{
    return [controller autoFormat];
}
/***************************/
- (float)calcTiedFromDur:(id)theImage
{
    return [[controller editor] countDurFrom:[theImage measureNum]
                                                          :[[mInfoList objectAtIndex:[theImage measureNum]]
                realBeat:[theImage beatPos]] to:[theImage tiedFrom] inScore:[theImage score]];
}
/***************************/
- (void)recreateTie:(id)theImage :(float)tiedFromDur
{
}
/***************************/
- (void)drawTextOnPage:(int)pNum
{
	id image;
    NSEnumerator *enum1 = [textList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if ([image onPage] == pNum) {
            [image drawImage];
        }
    }
    enum1 = [titleList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if ([image onPage] == pNum) {
            [image drawImage];
        }
    }
    enum1 = [headerList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        [image drawImage];
    }
}
/***************************/
- (void)printTextOnPage:(int)pNum :(PrintCanvas *)pView
{
    NSEnumerator *enum1 = [textList objectEnumerator];
    id image;
    int mNum, vNum;
    Measure *vM;
//    if (NSAppKitVersionNumber < NSAppKitVersionNumber10_8) {
    NSArray *views = [pView subviews];
    NSEnumerator *enum2 = [views reverseObjectEnumerator];
    NSView *aView;
    while (aView = [enum2 nextObject]) {
        if ([aView isKindOfClass:[KHTextView class]]) {
            
            if ([aView superview] == pView) {
                 [aView removeFromSuperviewWithoutNeedingDisplay];
           }
        }
    }
    while ((image = [enum1 nextObject])) {
        if ([image onPage] == pNum) {
            mNum = [image measureNum];
            vNum = [image voiceNum];
            vM = [[voices objectAtIndex:vNum] objectAtIndex:mNum];
            if ([vM hidden]) {}
            else {
 				[image printText:pView];
            }
        }
    }
    enum1 = [titleList objectEnumerator];
	while ((image = [enum1 nextObject])) {
		if ([image onPage] == pNum) {
 			[image printText:pView];
		}
	}
    enum1 = [headerList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        [image printText:pView];
    }

}
/***************************/
- (void)printHeaderTextOnly:(PageView *)pView
{
   NSEnumerator *enum1 = [headerList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
        [image printText:pView];
    }

}
/***************************/
- (void)removeFromTextList:(id)textImage
{
	if ([textImage routineCode] == TEXT) {
		[titleList removeObject:textImage];
	}
    else {
        if ([textImage routineCode] == TEMPO_TEXT) {
            [self removeFromTempoMap:(NWTempoText *)textImage];
        }
        [textList removeObject:textImage];
	}
}
/***************************/
- (void)checkUnderscores:(id)removedImage
{
    NSEnumerator *enum1 = [lyricList objectEnumerator];
    id image;
   while ((image = [enum1 nextObject])) {
        if ([image underscoreTo] == removedImage) {
            [image setUnderscoreTo:nil];
            [image setHasUnderscore:NO];
        }
    }
}
/***************************/
- (void)removeFromLyricList:(id)lyricImage
{
    NSEnumerator *enum1;
    id image;
    [lyricList removeObject:lyricImage];
    enum1 = [lyricList objectEnumerator]; 
    while ((image = [enum1 nextObject])) {
        if ([image dashTo] == lyricImage) {
            [image setDashTo:nil];
            [image setHasDash:NO];
        }
    }
    [[controller chooser] checkPrevLyric:lyricImage];
}
/***************************/
- (void)recalcAccidentalsInMeasure:(int)mNum
{
    NSEnumerator *enum1 = [voices objectEnumerator];
    NSEnumerator *enum2;
    id aVoice, image;
    MeasureInfo *mInfo = [mInfoList objectAtIndex:mNum];
    while ((aVoice = [enum1 nextObject])) {
        enum2 = [[[aVoice objectAtIndex:mNum] noteList] objectEnumerator];
        while ((image = [enum2 nextObject])) {
            if (isAnyNote([image routineCode])) {
                [image calcAccidental:[mInfo keySigOn:[[image staffAssoc] gStaffNum]]];
            }
        }
    }
}
/***************************/
- (void)resetAllPages
{
    NSEnumerator *enum1 = [pageList objectEnumerator];
    id aPage;
    while ((aPage = [enum1 nextObject])) {
        [aPage  resetPageMeasures];
    }
}
/***************************/
- (KHScore *)generateScore
{
    [self createAllVoicesFrom:0 withDelay:0.0];
    return [[controller player] getScore];
}
/***************************/
- (void)writeNWImagesInMeasure:(NSMutableData *)outStream :(int)mNum
{
    NSEnumerator *enum1 = [voices objectEnumerator];
    id aVoice;
    while ((aVoice = [enum1 nextObject])) {
        [[aVoice objectAtIndex:mNum] writeNWMeasure:outStream];
    }
    [[mInfoList objectAtIndex:mNum] writeNWMeasureNumber:outStream];
}
/***************************/
- (void)changePageNumbers :(NSFont *)pNumFont :(int)pNumLoc :(int)pNumCorner
                                 :(int)firstPNum :(float)XOffset :(float)YOffset
{
    NSEnumerator *enum1 = [pageList objectEnumerator];
    id aPage;
    startPageNumber = firstPNum;
    pageNumberFont = pNumFont;
    while ((aPage = [enum1 nextObject])) {
        [[aPage pNumber] setPageNumberData:pNumLoc :pNumCorner :XOffset :YOffset];
    }
    [self clearCache];
    [self flushCache];
}
/*******************************/
- (int)startPageNumber
{
    return startPageNumber;
}
/*******************************/
- (int)startMeasureNumber
{
    return startMeasureNumber;
}
/*******************************/
- (NSString *)scoreName
{
    return scoreName;
}
/*******************************/
- (void)copyTitle:(NSString *)filePath
{
    scoreName = [filePath copy];
    hasPath = YES;
}
/*******************************/
- (BOOL)hasPath
{
    return hasPath;
}
/*******************************/
- (float)staffSpacing
{
    return cBlock.staffSpacing;
}
/*************************/
- (float)systemSpacing
{
    return cBlock.systemSpacing;
}
/*************************/
- (int)measuresPerSystem
{
    return cBlock.measuresPerSystem;
}
/*************************/
- (int)stavesPerSystem
{
    return cBlock.stavesPerSystem;
}
/*************************/
- (int)systemsPerPage
{
    return cBlock.systemsPerPage;
}
/*************************/
- (NSFont *)setupFont
{
    return setupFont;
}
/*************************/
- (int)getBraceDataAt:(int)index
{
    return  cCustomBlock.braceData[index];
}
/*************************/
- (int)getBarlineDataAt:(int)index
{
    return cCustomBlock.barlineData[index];
}
/*************************/
- (int)getBraceTypeAt:(int)index
{
    return cCustomBlock.braceType[index];
}
/*************************/
- (int)getBarlineTypeAt:(int)index
{
    return cCustomBlock.barlineType[index];
}
/*************************/
- (staffLabel *)getMainLabelAt:(int)index
{
	NSLog(@"Deprecated ScoreView getMainLabelAt");
    return (staffLabel *)(cCustomBlock.firstLabels[index]);
}
/*************************/
- (staffLabel *)getSecondLabelAt:(int)index
{
	NSLog(@"Deprecated ScoreView getSecondLabelAt");
    return (staffLabel *)(cCustomBlock.secondLabels[index]);
}
/*************************/
- (staffLabel *)getAbbreviatedMainLabelAt:(int)index
{
	NSLog(@"Deprecated ScoreView getAbbreviatedMainLabelAt");
	if (cCustomBlockExtra.useAbbreviatedLabels) return (staffLabel *)(cCustomBlockExtra.thirdLabels[index]);
	else return (staffLabel *)(cCustomBlock.firstLabels[index]);
}
/*************************/
- (staffLabel *)getAbbreviatedSecondLabelAt:(int)index
{
	NSLog(@"Deprecated ScoreView getAbbreviatedSecondLabelAt");
	if (cCustomBlockExtra.useAbbreviatedLabels) return (staffLabel *)(cCustomBlockExtra.fourthLabels[index]);
	else return (staffLabel *)(cCustomBlock.secondLabels[index]);
}
/*************************/
- (NSString *)getMainStringAt:(int)index
{
	if ([mainStrings count] > index) return [mainStrings objectAtIndex:index];
	else return @"";
//	return [NSString stringWithUTF8String:(char *)(cCustomBlock.firstLabels[index])];
}
/*************************/
- (NSString *)getSecondStringAt:(int)index
{
	if ([secondStrings count] > index) return [secondStrings objectAtIndex:index];
	else return @"";
//	return [NSString stringWithUTF8String:(char *)(cCustomBlock.secondLabels[index])];
}
/*************************/
- (NSString *)getAbbreviatedMainStringAt:(int)index
{
	if (cCustomBlockExtra.useAbbreviatedLabels) {
		if ([mainAbbrevStrings count] > index) return [mainAbbrevStrings objectAtIndex:index];
		else return @"";
	}
	else {
		if ([mainStrings count] > index) return [mainStrings objectAtIndex:index];
		else return @"";
	}
//	return [NSString stringWithUTF8String:(char *)(cCustomBlockExtra.thirdLabels[index])];
//	else return [NSString stringWithUTF8String:(char *)(cCustomBlock.firstLabels[index])];
}
/*************************/
- (NSString *)getAbbreviatedSecondStringAt:(int)index
{
	if (cCustomBlockExtra.useAbbreviatedLabels) {
		if ([secondAbbrevStrings count] > index) return [secondAbbrevStrings objectAtIndex:index];
		else return @"";
	}
	else {
		if ([secondStrings count] > index) return [secondStrings objectAtIndex:index];
		else return @"";
	}
//		if (cCustomBlockExtra.useAbbreviatedLabels) return [NSString stringWithUTF8String:(char *)(cCustomBlockExtra.fourthLabels[index])];
//		else return [NSString stringWithUTF8String:(char *)(cCustomBlock.secondLabels[index])];
}
/*************************/
- (NSMutableArray *) mainStrings { return mainStrings; }
- (NSMutableArray *) secondStrings { return secondStrings; }
- (NSMutableArray *) mainAbbrevStrings { return mainAbbrevStrings; }
- (NSMutableArray *) secondAbbrevStrings { return secondAbbrevStrings; }
/*************************/
- (BOOL)entireSystem
{
    return cCustomBlock.entireSystem;
}
/*************************/
- (BOOL)eachStaff
{
    return cCustomBlock.eachStaff;
}
/*************************/
- (int)nextID
{
    return masterID++;
}
/*************************/
- (int)findLastPatchBefore:(int)mNum on:(int)gNum
{ 
	NSInteger i, j;
    id aMeasure, image;
	int pNum = -1;
     NSEnumerator *enum2;
     for (i = 0; i < VOICES_PER_STAFF; ++i) {  // there are 3 possible voices.
        for (j = mNum -1; j >= 0; j--) {
            aMeasure = [[voices objectAtIndex:gNum+i] objectAtIndex:j];
            enum2 = [[aMeasure noteList] reverseObjectEnumerator];
            while ((image = [enum2 nextObject])) {
                if ([image routineCode] == PATCHCHANGE) {
                    pNum = [image patchNumber];
                    return pNum;
                }
            }

        }
     }
    return pNum;
}
/*************************/
- (int)findLastKeySwitchBefore:(int)mNum on:(int)gNum
{
	NSInteger i, j;
	id aMeasure, image;
	int pNum = 0;
    NSEnumerator *enum2;
    for (i = 0; i < VOICES_PER_STAFF; ++i) {
        for (j = mNum -1; j >= 0; j--) {
            aMeasure = [[voices objectAtIndex:gNum+i] objectAtIndex:j];
            enum2 = [[aMeasure noteList] reverseObjectEnumerator];
            while ((image = [enum2 nextObject])) {
                if ([image routineCode] == KEYSWITCH) {
                    pNum = [image patchNumber];
                    return pNum;
                }
            }

        }
    }
	return pNum;
}
/*************************/
- (int)findLastBankBefore:(int)mNum on:(int)gNum
{ 
	NSInteger i, j;
	id aMeasure, image;
	int pNum = -1;
	NSEnumerator *enum2;
    for (i = 0; i < VOICES_PER_STAFF; ++i) {  // there are 3 possible voices.
        for (j = mNum -1; j >= 0; j--) {
            aMeasure = [[voices objectAtIndex:gNum+i] objectAtIndex:j];
            enum2 = [[aMeasure noteList] reverseObjectEnumerator];
            while ((image = [enum2 nextObject])) {
                if ([image routineCode] == BANKCHANGE) {
                    pNum = [image patchNumber];
                    return pNum;
                }
            }

        }
    }
	return pNum;
}
	
/*************************/
- (id)findAnyImageWithID:(int)lostID
{
    id foundImage = nil;
    if (lostID != NO_IMAGE) {
        foundImage = [self findNoteImageWithID:lostID];
        if (!foundImage)
            foundImage = [self findStructureImageWithID:lostID];
        if (!foundImage)
            foundImage = [self findMeasureImageWithID:lostID];
    }
    return foundImage;
}
/*************************/
- (id)findNoteImageWithID:(int)lostID
{
    id aMeasure, image, cImage;
    NSEnumerator *enum1 = [voices objectEnumerator];
    NSEnumerator *enum2, *enum3, *enum4;
    NSMutableArray *aVoice;
    if (lostID != NO_IMAGE) {
        while ((aVoice = [enum1 nextObject])) {
            enum2 = [aVoice objectEnumerator];
            while ((aMeasure = [enum2 nextObject])) {
                enum3 = [[aMeasure noteList] objectEnumerator];
                while ((image = [enum3 nextObject])) {
                    if ([image imageID] == lostID) return image;
                    if (isAChord([image routineCode])) {
                        enum4 = [[image noteList] objectEnumerator];
                        while ((cImage = [enum4 nextObject])) {
                            if ([cImage imageID] == lostID) return cImage;
                        }
                    }
                }
            }
        }
    }
    return nil;
}
/*************************/
- (id)findNoteImageWithID:(int)lostID beginningAt:(int)mNum :(int)vNum
{
    NSEnumerator *enum1;
    id image;
    if (lostID != NO_IMAGE && vNum < [voices count]) {
        enum1 = [[[[voices objectAtIndex:vNum] objectAtIndex:mNum] noteList] objectEnumerator];
        while ((image = [enum1 nextObject])) {
            if ([image imageID] == lostID) return image;
        }
        if (mNum + 1 < [[voices objectAtIndex:0] count]) {       
            enum1 = [[[[voices objectAtIndex:vNum] objectAtIndex:mNum+1] noteList] objectEnumerator];
            while ((image = [enum1 nextObject])) {
                if ([image imageID] == lostID) return image;
            }
        }
        return [self findNoteImageWithID:lostID beginningAt:mNum]; 
    }
    return nil;
}
/*************************/
- (id)findNoteImageWithID:(int)lostID beginningAt:(int)mNum
{
    register int i,j,ii;
    id image, cImage;
    NSEnumerator *enum1, *enum2;
    int lastM = (int)[mInfoList count];
    int numVoices = (int)[voices count];
    if (mNum < 0 || mNum >= lastM) mNum = 0;
    i = mNum; ii = mNum + 1;
    if (lostID != NO_IMAGE) {
        while (i >= 0 || ii < lastM) {
            if (i >= 0) {
                for (j = 0; j < numVoices; j++) {
                    enum1 = [[[[voices objectAtIndex:j] objectAtIndex:i] noteList] objectEnumerator];
                    while ((image = [enum1 nextObject])) {
                        if ([image imageID] == lostID) return image;
                        if (isAChord([image routineCode])) {
                            enum2 = [[image noteList] objectEnumerator];
                            while ((cImage = [enum2 nextObject])) {
                                if ([cImage imageID] == lostID) return cImage;
                            }
                        }
                    }
                }
                i--;
            }
            if (ii < lastM) {
                for (j = 0; j < numVoices; j++) {
                enum1 = [[[[voices objectAtIndex:j] objectAtIndex:ii] noteList] objectEnumerator];
                while ((image = [enum1 nextObject])) {
                         if ([image imageID] == lostID)
                            return image;
                        if (isAChord([image routineCode])) {
                            enum2 = [[image noteList] objectEnumerator];
                            while ((cImage = [enum2 nextObject])) {
                                if ([cImage imageID] == lostID) return cImage;
                            }
                        }
                    }
                }
                ii++;
            }
        }
    }
    return nil;
}
/*************************/
- (id)findStructureImageWithID:(int)lostID
{
    id aPage, aSystem, aBrace, aBarline, aSpine, aClef, aStaff;
    NWSystemBrace *brace;
    NWSystemBarline *bLine;
    NSEnumerator *enum1 = [pageList objectEnumerator];
    NSEnumerator *enum2, *enum3, *enum4;
    if (lostID != NO_IMAGE) {
        while ((aPage = [enum1 nextObject])) {
            enum2 = [[aPage systemList] objectEnumerator];
            while ((aSystem = [enum2 nextObject])) {
                brace = [aSystem brace];
                if ([brace imageID] == lostID) return brace;
                enum3 = [[brace braceList] objectEnumerator];
                while ((aBrace = [enum3 nextObject])) {
                    if ([aBrace imageID] == lostID) return aBrace;
                }
                enum3 = [[aSystem systemSpine] objectEnumerator];
                while ((aSpine = [enum3 nextObject])) {
                    bLine = [aSpine barline];
                    if ([bLine imageID] == lostID) return bLine;
                    enum4 = [[bLine barlineList] objectEnumerator];
                    while ((aBarline = [enum4 nextObject])) {
                        if ([aBarline imageID] == lostID)
                            return aBarline;
                    }
                }
                enum3 = [[aSystem clefList] objectEnumerator];
                while ((aClef = [enum3 nextObject])) {
                    if ([aClef imageID] == lostID) return aClef;
                }
                enum3 = [[aSystem staffList] objectEnumerator];
                while ((aStaff = [enum3 nextObject])) {
                    if ([aStaff imageID] == lostID) return aStaff;
                }
            }
        }
    }
    return nil;
}
/*************************/
- (id)findMeasureImageWithID:(int)lostID
{
    id mInfo, ts, ks;
    NSEnumerator *enum1 = [mInfoList objectEnumerator];
    NSEnumerator *enum2;
    if (lostID != NO_IMAGE) {
        while ((mInfo = [enum1 nextObject])) {
            enum2 = [[[mInfo timeSig] timeSigList] objectEnumerator];
            while ((ts = [enum1 nextObject])) {
                if ([ts imageID] == lostID) return ts;
            }
            enum2 = [[[mInfo keySigObj] keySigList] objectEnumerator];
            while ((ks = [enum2 nextObject])) {
                if ([ks imageID] == lostID) return ks;
            }
        }
    }
    return nil;
}
/*************************/
- (void)setDirty:(BOOL)yesOrNo
{
    dirty = yesOrNo;
	autoSaveDirty = yesOrNo;
    [[self window] setDocumentEdited:yesOrNo];
}
/*************************/
- (BOOL)dirty
{
    return dirty;
}
/*************************/
- (void)changeStaffFont:(NSFont *)staffFont
{
    NSEnumerator *enum1 = [pageList objectEnumerator];
    NSEnumerator *enum2;
    Page *page;
    System *system;
    setupFont = staffFont;
    while ((page = [enum1 nextObject])) {
        enum2 = [[page systemList] objectEnumerator];
        while ((system = [enum2 nextObject])) {
            [system changeStaffFont:staffFont];
        }
    }
}
/*************************/
- (void)changeLyricFont:(NSFont *)lyricFont
{
    NSEnumerator *enum1 = [lyricList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
        [image setLyricFont:lyricFont];
        [image setPointSize:[lyricFont pointSize] * 2];
    }
}
/*************************/
- (float)scoreTempo
{
    return tempo;
}
/*************************/
- (NSRect)docRect
{
    return docRect;
}
/*************************/
- (NWStaff *)currentStaff
{
    System *system = [self findSystemFromMeasure:cMeasure];
    return [system getStaff:staffNumber];
}
/*************************/
- (System *)currentSystem
{
    return [self findSystemFromMeasure:cMeasure];
}
/*************************/
- (BOOL)printing
{
    return printing;
}
/*******************************/
- (NSPrintInfo *)printInfo
{
    return printInfo;
}
/*******************************/
- (void)printPages // this is no longer used....
{
    BOOL cPState = [self cPOn];
    
    if (whatFlag == INSERT_TEXT || whatFlag == INSERT_DIM || whatFlag == INSERT_MAX || whatFlag >= INSERT_FWD) 
    [self changeWhatFlag:INSERT];

    [controller setCPState:NO];
    [[self documentView] print:self];
    [controller setCPState:cPState];
    
//    [self removeTextFromView];
    
    if (whatFlag == INSERT_TEXT || whatFlag == INSERT_DIM || whatFlag == INSERT_MAX || whatFlag >= INSERT_FWD) [self addTextToView];
}
/*******************************/
- (void)deletePage:(int)whichPage
{
	NSRect bRect;
    int fMeasure = [[pageList lastObject] firstMeasure];
    int lMeasure = [[pageList lastObject] lastMeasure];
    if (whichPage == cPage) {
        [self previousPage];
    }
    [self removeTextOnPage:whichPage];
	[self checkSplitGraphicsInDelete:fMeasure :lMeasure];
	[self adjustCrescBetween:fMeasure and:lMeasure];
    [mM deleteMeasure:fMeasure through:lMeasure];
	if (multiPageDisplay) {
		[[pageViewList lastObject] removeFromSuperview];
		bRect = [[self documentView] frame];
		bRect.size.width -= docRect.size.width;
		[previewView setFrame:bRect];
	}
    [pageList removeLastObject];
    [pageViewList removeLastObject];	
	
	[self adjustSlursBetween:fMeasure and:lMeasure];
	cBlock.keySigTypes = [[[mInfoList lastObject] keySigTypeList] mutableCopy];
    [self getLastClefs];
	[self setCursor];
    [self rebuildTempoMap];

}
/*******************************/
- (int)getGNumArrayAt:(int)pos
{
    return (int)gNumArray[pos];
}
/*******************************/
- (int)lastPage
{
    return (int)[pageList count];
}
/*******************************/
- (int)lastMeasure
{
    return [[pageList lastObject] lastMeasure] + 1;
}
/*******************************/
- (void)addVoicesForNewStaff:(int)gNum
{
    if ([voices count] < (gNum + 1) * voicesPerStaff) {
        [mM addVoices:voicesPerStaff inScore:self];
    }
}
/*******************************/
- (void)checkHiddenStavesIn:(System *)system :(int)mNum
{
    register int i;
    int gNum;
    id aVoice, aStaff;
    NSEnumerator *enum1 = [voices objectEnumerator];
    NSMutableArray *sList = [system staffList];
    while ((aVoice = [enum1 nextObject])) {
        [[aVoice objectAtIndex:mNum] setHidden:YES];
    }
    enum1 = [sList objectEnumerator];
    while ((aStaff = [enum1 nextObject])) {
        gNum = [aStaff gStaffNum] * voicesPerStaff;
        for (i = gNum; i < gNum + voicesPerStaff; i++) {
            [[[voices objectAtIndex:i] objectAtIndex:mNum] setHidden:NO];
        }
    }
}
/*******************************/
- (void)quickTextCheck
{
    int mNum, newMNum;
    Page *thePage;
    id textImage;
    NSEnumerator *enum1 = [titleList objectEnumerator];
    while ((textImage = [enum1 nextObject])) {
        if ([textImage routineCode] == TEXT) {
            mNum = [textImage measureNum];
            thePage = [pageList objectAtIndex:[textImage onPage]];
            newMNum = [self findMeasureFromCoords:[textImage x1] :[textImage y1] onPage:thePage];
            if (mNum != newMNum) {
                if ([[[voices objectAtIndex:[textImage voiceNum]] objectAtIndex:[textImage measureNum]] softRemoveImage:textImage]){
                    [textImage setMeasureNum:newMNum];
                    [[[voices objectAtIndex:[textImage voiceNum]] objectAtIndex:newMNum] addImage:textImage];
                }
            }
        }
    }
}
/*******************************/
- (void)drawPageOutline:(id)page
{
	[[NSColor darkGrayColor] set];
	NSFrameRectWithWidth(docRect , 1.0);
	[[NSColor blackColor] set];
}
/*******************************/
- (float)calcWidthDuration:(id)image
{
    id system = [self findSystemFromMeasure:[image measureNum]];
    id page = [self pageFromMeasure:[image measureNum]];
    int mNum2 = [self findMeasureFrom:[image x2] onSystem:system];
    float beatPos2 = [self getBeatPosFromX:[image x2]
                                               inMeasure:mNum2 onPage:page];
    return [[controller editor] calcDurFrom:[image measureNum] :[image beatPos]
                                                       to:mNum2 :beatPos2 inScore:self];
}
/*******************************/
- (void)initPerformanceData
{
    register int i;
    for (i = 0; i < NUM_PERFORMANCE_FIELDS; i++) {
        perfControl[i] = 0;
    }
    perfControl[0] = 1;
    perfControl[1] = LASTCODE;
}
/*******************************/
- (void)extendPerformanceData
{
	register int i;
	for (i = OLD_NUM_PERFORMANCE_FIELDS; i < NUM_PERFORMANCE_FIELDS; i++) {
		perfControl[i] = 0;
	}
}
/*******************************/
- (void)localLoadPerformanceData
{
	register int i;
	const char *str1;
	for (i = 0; i < NUM_PERFORMANCE_FIELDS; i++) {
		str1 = [[[perfMapData cellWithTag:i] stringValue] UTF8String];
		if (!strcmp("first", str1)) perfControl[i] = 1;
		else if (!strcmp("last", str1)) perfControl[i] = LASTCODE;
		else perfControl[i] = [[perfMapData cellWithTag:i] intValue];
	}
	perfMapOn = [(NSButton *)perfMapUse state];
}
/*******************************/
/*******************************/
- (void)localTransferPerformanceData
{
	register int i;
	for (i = 0; i < NUM_PERFORMANCE_FIELDS; i++) {
		if (perfControl[i] == LASTCODE)
			[[perfMapData cellWithTag:i] setStringValue:@"last"];
		else [[perfMapData cellWithTag:i] setIntValue:perfControl[i]];
	}
	[perfMapUse setState:perfMapOn];
}
	
/*******************************/
/*******************************/
- (void)initTempoData
{
    register int i;
    for (i = 0; i < NEW_NUM_TEMPO_FIELDS / 3; i++) {
        tempoControl[i * NUM_TEMPO_COLUMNS] = DEF_MNUM;
        tempoControl[i * NUM_TEMPO_COLUMNS + 1] = START_BEAT;
        tempoControl[i * NUM_TEMPO_COLUMNS + 2] = DEF_TEMPO;
        tempoMap[i] = 0;
    }
    tempoControl[0] = START_MNUM;
    tempoControl[2] = START_TEMPO;
}
/*******************************/
- (void)initTempoMap
{
    register int i;
    for (i = 0; i < MAX_TEMPO_LIST; i++) tempoMap[i] = 0;
}
/*******************************/
- (void)initExtendedTempoMap
{
	register int i;
	for (i = MAX_TEMPO_LIST; i < MAX_TEMPO_LIST3; i++) tempoMap[i] = 0;
}
/*******************************/
- (void)initExtendedTempoControl
{
    register int i;
    for (i = BASIC_TEMPO_CONTROL; i < NUM_TEMPO_FIELDS / NUM_TEMPO_COLUMNS; i++) {
        tempoControl[i * NUM_TEMPO_COLUMNS] = DEF_MNUM;
        tempoControl[i * NUM_TEMPO_COLUMNS + 1] = START_BEAT;
        tempoControl[i * NUM_TEMPO_COLUMNS + 2] = DEF_TEMPO;
    }
}
/*******************************/
- (void)initTempoNoteMap
{
	int i;
	for (i = 0; i < MAX_TEMPO_LIST3; i++) tempoNoteMap[i] = TEMPO_QNOTE;
}
/*******************************/
- (void)initExtendedTempoControl2
{
	register int i;
	for (i = EXTENDED_TEMPO_CONTROL; i < NEW_NUM_TEMPO_FIELDS / NUM_TEMPO_COLUMNS; i++) {
		tempoControl[i * NUM_TEMPO_COLUMNS] = DEF_MNUM;
		tempoControl[i * NUM_TEMPO_COLUMNS + 1] = START_BEAT;
		tempoControl[i * NUM_TEMPO_COLUMNS + 2] = DEF_TEMPO;
	}
}
/*******************************/
- (void)localLoadTempoData
{
	register int i;
	id tData1 = [self tempoAllOutlet];
	id tData2 = [self tempoAll2Outlet];
	id tData3 = [self tempoAll3Outlet];
	for (i = 0; i < NUM_TEMPO_FIELDS / NUM_TEMPO_COLUMNS; i++) {
		tempoControl[i*NUM_TEMPO_COLUMNS] = [[tData1 cellAtRow:i column:TEMPO_M_COL] floatValue];
		tempoControl[i*NUM_TEMPO_COLUMNS+1] = [[tData1 cellAtRow:i column:TEMPO_B_COL] floatValue];
		tempoControl[i*NUM_TEMPO_COLUMNS+2] =  [[tData1 cellAtRow:i column:TEMPO_T_COL] floatValue];
		tempoControl[(i+MAX_TEMPO_LIST)*NUM_TEMPO_COLUMNS] = [[tData2 cellAtRow:i column:TEMPO_M_COL] floatValue];
		tempoControl[(i+MAX_TEMPO_LIST)*NUM_TEMPO_COLUMNS+1] = [[tData2 cellAtRow:i column:TEMPO_B_COL] floatValue];
		tempoControl[(i+MAX_TEMPO_LIST)*NUM_TEMPO_COLUMNS+2] =  [[tData2 cellAtRow:i column:TEMPO_T_COL] floatValue];
		tempoControl[(i+MAX_TEMPO_LIST2)*NUM_TEMPO_COLUMNS] = [[tData3 cellAtRow:i column:TEMPO_M_COL] floatValue];
		tempoControl[(i+MAX_TEMPO_LIST2)*NUM_TEMPO_COLUMNS+1] = [[tData3 cellAtRow:i column:TEMPO_B_COL] floatValue];
		tempoControl[(i+MAX_TEMPO_LIST2)*NUM_TEMPO_COLUMNS+2] =  [[tData3 cellAtRow:i column:TEMPO_T_COL] floatValue];
	}
	for (i = 0; i < MAX_TEMPO_LIST3-1; i++) tempoMap[i] = [self getMapType:i];
	for (i = 0; i < MAX_TEMPO_LIST3; i++) tempoNoteMap[i] = [self getTempoNoteType:i];
	tempoMapOn = [(NSButton *)[self useTempoMap] state];
}
/*******************************/
- (void)localTransferTempoData
{
	register int i;
	id tData1 = [self tempoAllOutlet];
	id tData2 = [self tempoAll2Outlet];
	id tData3 = [self tempoAll3Outlet];
	for (i = 0; i < NUM_TEMPO_FIELDS / NUM_TEMPO_COLUMNS; i++) {
		[[tData1 cellAtRow:i column:TEMPO_M_COL] setFloatValue:tempoControl[i * NUM_TEMPO_COLUMNS]];
		[[tData1 cellAtRow:i column:TEMPO_B_COL] setFloatValue:tempoControl[i * NUM_TEMPO_COLUMNS + 1]];
		[[tData1 cellAtRow:i column:TEMPO_T_COL] setFloatValue:tempoControl[i * NUM_TEMPO_COLUMNS + 2]];
		[[tData2 cellAtRow:i column:TEMPO_M_COL] setFloatValue:tempoControl[(i+MAX_TEMPO_LIST) * NUM_TEMPO_COLUMNS]];
		[[tData2 cellAtRow:i column:TEMPO_B_COL] setFloatValue:tempoControl[(i+MAX_TEMPO_LIST) * NUM_TEMPO_COLUMNS + 1]];
		[[tData2 cellAtRow:i column:TEMPO_T_COL] setFloatValue:tempoControl[(i+MAX_TEMPO_LIST) * NUM_TEMPO_COLUMNS + 2]];
		[[tData3 cellAtRow:i column:TEMPO_M_COL] setFloatValue:tempoControl[(i+MAX_TEMPO_LIST2) * NUM_TEMPO_COLUMNS]];
		[[tData3 cellAtRow:i column:TEMPO_B_COL] setFloatValue:tempoControl[(i+MAX_TEMPO_LIST2) * NUM_TEMPO_COLUMNS + 1]];
		[[tData3 cellAtRow:i column:TEMPO_T_COL] setFloatValue:tempoControl[(i+MAX_TEMPO_LIST2) * NUM_TEMPO_COLUMNS + 2]];
	}	
	for (i = 0; i < MAX_TEMPO_LIST3-1; i++) [self setMapPath:i :tempoMap[i]];
	for (i = 0; i < MAX_TEMPO_LIST3; i++) [self setTempoNoteType:i :tempoNoteMap[i]];
	[[self useTempoMap] setState:tempoMapOn];
}
	
/*******************************/
#define DEFAULT_MIDI_VOL 100
#define DEFAULT_SOUNDMESSAGE 4
#define EXTRA_DLS_INSTRUMENTS 32
- (void)updateSoundMessageData  // version before 257 must be updated with new DLS info
{
	int i;
	for (i = 0; i < NEW_MAX_STAVES; i++) {
		if (soundMessageData[i] > DEFAULT_SOUNDMESSAGE) {
			soundMessageData[i] *= EXTRA_DLS_INSTRUMENTS;
		}
	}
}
/*******************************/
- (void)updateSoundMessageData2  // version before 289 must be updated with new AU info
{
	int i;
	for (i = 0; i < NEW_MAX_STAVES; i++) {
		if (soundMessageData[i] > AU_OUTCODE && soundMessageData[i] <= AU3_OUTCODE) {
			soundMessageData[i] *= EXTRA_DLS_INSTRUMENTS;
		}
	}
}
/*******************************/
- (void)initMidiSettings
{
    register int i;
	int soundType = [controller defaultSoundType];
    int initPatch = [[controller getPreferences] defaultDLSInstrument];   // used to be QT
    int mChan;
	DLSController *dls = [controller dlsController];
	NSString *dlsName = [dls instrumentNameOnChannel:1 inModule:0];
    for (i = 0; i < NEW_MAX_STAVES; i++) {
		mChan = (i % MIDI_CHANNELS) + [controller midiStart];
		if (mChan > MIDI_CHANNELS) mChan = MIDI_CHANNELS;
		else if (mChan < 0) mChan = 0;
		midiTranspose[i] = 0;
		midiChannels[i] = mChan;
		midiPatches[i] = initPatch;		// switched to all patches at 1
		midiBanks[i] = 'a';
		midiPan[i] = DEFAULT_PAN;
		midiVolume[i] = DEFAULT_MIDI_VOL;
		soundMessageData[i] = soundType;
		
		switch (soundType) {
			case MIDI_OUTCODE: 
				strcpy((char *)(qtInstrument[i]), "Patch 1"); 
				strcpy((char *)(qtSynth[i]), "Midi Bank a"); 
				break;
			case QT_OUTCODE:
			case DLS1_OUTCODE:
			case DLS2_OUTCODE:
			case DLS3_OUTCODE:
			case DLS4_OUTCODE:
			case DLS5_OUTCODE:
			case DLS6_OUTCODE:
				strcpy((char *)(qtInstrument[i]), [dlsName UTF8String]); 
				strcpy((char *)(qtSynth[i]), "DLSMusicDevice"); 
				break;
			case AU_OUTCODE:
				strcpy((char *)(qtInstrument[i]), [[[dls audioSystem] auInstrumentNameOnChannel:1] UTF8String]);
				strcpy((char *)(qtSynth[i]), [[[dls audioSystem] getSynthName] UTF8String]);
				break;
			case AU1_OUTCODE:
				strcpy((char *)(qtInstrument[i]), [[[dls audioSystem1] auInstrumentNameOnChannel:1] UTF8String]);
				strcpy((char *)(qtSynth[i]), [[[dls audioSystem1] getSynthName] UTF8String]);
				break;
			case AU2_OUTCODE:
				strcpy((char *)(qtInstrument[i]), [[[dls audioSystem2] auInstrumentNameOnChannel:1] UTF8String]);
				strcpy((char *)(qtSynth[i]), [[[dls audioSystem2] getSynthName] UTF8String]);
				break;
			case AU3_OUTCODE:
				strcpy((char *)(qtInstrument[i]), [[[dls audioSystem3] auInstrumentNameOnChannel:1] UTF8String]);
				strcpy((char *)(qtSynth[i]), [[[dls audioSystem3] getSynthName] UTF8String]);
				break;
			case AU4_OUTCODE:
				strcpy((char *)(qtInstrument[i]), [[[dls audioSystem4] auInstrumentNameOnChannel:1] UTF8String]);
				strcpy((char *)(qtSynth[i]), [[[dls audioSystem4] getSynthName] UTF8String]);
				break;
			case AU5_OUTCODE:
				strcpy((char *)(qtInstrument[i]), [[[dls audioSystem5] auInstrumentNameOnChannel:1] UTF8String]);
				strcpy((char *)(qtSynth[i]), [[[dls audioSystem5] getSynthName] UTF8String]);
				break;
		}
		[self passSoundMessage:i :soundType];
		
		networkChannel[i] = 0;
    }
	for (i = 0; i < NUM_NETWORK_CHANNELS; i++) { 
		ipAddress[i] = @"0.0.0.0";
		ipPort[i] = 0;
		remotePath[i] = @"";
	}
    [self initPercussionMap];

}
/*******************************/
- (void)initDLSBanks
{
	register int i;
	for (i = 0; i < NEW_MAX_STAVES; i++) {
		dlsBanks[i] = 0;
	}
}
/*******************************/
- (void)initNetwork
{
    register int i;
    for (i = 0; i < NEW_MAX_STAVES; i++) networkChannel[i] = 0;
	for (i = 0; i < NUM_NETWORK_CHANNELS; i++) { 
		ipAddress[i] = @"0.0.0.0";     // MIGHT BE SAFER AS A LIST
		ipPort[i] = 0;
	}
}
/*******************************/
- (void)initRemotePaths
{
    register int i;
	for (i = 0; i < NUM_NETWORK_CHANNELS; i++) { 
		remotePath[i] = @"";    // MIGHT BE SAFER AS A LIST
	}
}
/*******************************/
- (void)initSoundMessage
{
    register int i;
    for (i = 0; i < NEW_MAX_STAVES; i++) {
        soundMessageData[i] = DLS1_OUTCODE;
    }
}
/*******************************/
- (void)initMidiPan
{
    register int i;
//    id midiPanOutlet = [controller panningOutlet];
    for (i = 0; i < NEW_MAX_STAVES; i++) {
        midiPan[i] = DEFAULT_PAN;
    }
    for (i = 0; i < NEWER_SETUP_FORM_LENGTH; i++) {
        [[panningOutlet cellAtRow:i column:0] setIntValue:midiPan[i]];
    }
}
/*******************************/
- (void)initMidiVolume
{
    register int i;
//    id volumeOutlet = [controller midiVolumeOutlet];
    for (i = 0; i < NEW_MAX_STAVES; i++) {
		midiVolume[i] = DEFAULT_MIDI_VOL;
    }
    for (i = 0; i < NEWER_SETUP_FORM_LENGTH; i++) {
        [[midiVolumeOutlet cellAtRow:i column:0] setIntValue:midiVolume[i]];
    }
}
/*******************************/
- (void)initMidiNames // FOR OLDER FILES
{
    register int i;
	int patch;
    for (i = 0; i < NEWER_SETUP_FORM_LENGTH; i++) {
		patch = midiPatches[i];
		strcpy((char *)qtSynth[i], "Default Synthesizer");
		[[synthNameForm cellAtRow:i column:0] setStringValue:[NSString stringWithUTF8String:(char *)qtSynth[i]]];
		[[qtNameForm cellAtRow:i column:0] setStringValue:@""];
    }
}
/*******************************/
- (void)initMidiBanks
{
    register int i;
    for (i = 0; i < NEW_MAX_STAVES; i++) {
        midiBanks[i] = 'a';
    }
    for (i = 0; i < NEWER_SETUP_FORM_LENGTH; i++) {
//        [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_BANK] setIntValue:midiBanks[i]]; // KAH REMOVED THIS
		
    }
}
/*******************************/
- (void)initMidiPatches
{
    register int i;
    for (i = 0; i < NEW_MAX_STAVES; i++) {
        midiPatches[i] = i;
    }
    for (i = 0; i < NEWER_SETUP_FORM_LENGTH; i++) {
//         [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] setIntValue:midiPatches[i]];  // KAH REMOVED THIS
    }
}
/*******************************/

- (void)transferMidiSettings
{
	[[controller dlsController] checkSoundFonts:soundFontArray];
	[self updateInstrumentDisplay];	
	[self updateDLSAndAUTracks];
}
/*******************************/
- (void)localTransferMidiSettings
{
	register int i;
	char shortString[2] = {0,0};
	if (!gChoosingInstrument) {
		for (i = 0; i < NEWER_SETUP_FORM_LENGTH; i++) {
			[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_CHAN] setIntValue:midiChannels[i]];
			shortString[0] = (char)(midiBanks[i]);
			[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_BANK] setStringValue:[NSString stringWithUTF8String:(char *)shortString]];
			[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_TRANS] setIntValue:midiTranspose[i]];
			[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] setIntValue:midiPatches[i]];
			[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] setIntValue:dlsBanks[i]];
			[[qtNameForm cellWithTag:i] setStringValue:[NSString stringWithUTF8String:(char *)(qtInstrument[i])]];
			[[synthNameForm cellWithTag:i] setStringValue:[NSString stringWithUTF8String:(char *)(qtSynth[i])]];
			[[panningOutlet cellAtRow:i column:0] setIntValue:midiPan[i]];
			[[midiVolumeOutlet cellAtRow:i column:0] setIntValue:midiVolume[i]];
			[[netConnectOutlet cellAtRow:i column:0] setIntValue:networkChannel[i]]; // added for version 214
			[self setSoundMessage:soundMessageData[i] at:i];
		}
		for (i = 0; i < NUM_NETWORK_CHANNELS; i++) {
			[[ipAddressOutlet cellAtRow:i column:0] setStringValue:ipAddress[i]];
			[[ipPortOutlet cellAtRow:i column:0] setIntValue:ipPort[i]];
			[[remotePatchMatrix cellAtRow:i column:0] setStringValue:remotePath[i]];
		}
		[self enableTracks:((int)[voices count] / voicesPerStaff) + 1];
		[self loadTrackLabels];
	}
	[[controller dlsController] checkSoundFonts:soundFontArray];
	[self updateInstrumentDisplay];	
	[self updateDLSAndAUTracks];
}
/**************************************/
- (int)whichMessageProtocol
{
    return whichMessageProtocol;
}
/**************************************/
- (void)localLoadMidiSettings
{
    register int i;
    char *string;
//    BoolArray qtData;
    NSString *string1;
    
    whichMessageProtocol = [CONTROLLER whichMessageProtocol];

#ifdef DEBUG_NA
	dataSaved = NO;
	NSLog(@"loadMidiSetting into score....%@ DS %d\n", scoreName, dataSaved);
#endif
	if (!gChoosingInstrument) {
		for (i = 0; i < NEWER_SETUP_FORM_LENGTH; i++) {
			midiChannels[i] = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_CHAN] intValue];
			midiTranspose[i] = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_TRANS] intValue];
			midiPatches[i] = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
			dlsBanks[i] =  [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
			string = (char *)[[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_BANK] stringValue] UTF8String];
			midiBanks[i] = ((char *)string)[0];
			midiPan[i] = [[panningOutlet cellAtRow:i column:0] intValue];
			midiVolume[i] = [[midiVolumeOutlet cellAtRow:i column:0] intValue];
			strcpy((char *)qtInstrument[i], [[[qtNameForm cellAtRow:i column:0] stringValue] UTF8String]);
			strcpy((char *)qtSynth[i], [[[synthNameForm cellAtRow:i column:0] stringValue] UTF8String]);
#ifdef DEBUG_NA
			if (i < 4) NSLog(@"loading %s:%s\n",(char *)qtSynth[i], (char *)qtInstrument[i]);
#endif
			soundMessageData[i] = [self soundMessageAt:i];
			networkChannel[i] = [[netConnectOutlet cellAtRow:i column:0] intValue];
		}
		for (i = 0; i < NUM_NETWORK_CHANNELS; i++) {
			string1 = [[ipAddressOutlet cellAtRow:i column:0] stringValue];
			if (![string1 isEqualToString:ipAddress[i]]) {
				ipAddress[i] = [NSString stringWithString:string1];
			}
			string1 = [[remotePatchMatrix cellAtRow:i column:0] stringValue];
			if (string1) {
				if (![string1 isEqualToString:remotePath[i]]) {
					remotePath[i] = [NSString stringWithString:string1];
				}
			}
			ipPort[i] = [[ipPortOutlet cellAtRow:i column:0] intValue];
		}		
	}
}

/*************************/
- (void)turnRulerOn:(BOOL)yesOrNo
{
}
/*************************/
- (setupBlock *)getSetupData
{
    return &cBlock;
}
/*************************/
- (customBlock *)getCustomData
{
    return &cCustomBlock;
}
/*************************/
- (customBlockExtra *)getCustomExtraData
{
    return &cCustomBlockExtra;
}
/*************************/
- (CustomSpacing *)getCustomSpacing
{
	return &cCustomStaffSpacing;
}
/*************************/
- (BOOL) shouldDrawShortTie:(int)mNum
{
    Page *aPage;
    if ([NSGraphicsContext currentContextDrawingToScreen])
        return [[self page] firstInSystem:mNum];
    else if ((![NSGraphicsContext currentContextDrawingToScreen])) {
        aPage = [self findPageOfMeasure:mNum];
        return [aPage firstInSystem:mNum];
    }
    return NO;
}
/*************************/
- (id)lastText
{
    return [textList lastObject];
}
/*************************/
- (BOOL)isScrolling
{
    return isScrolling;
}
/*************************/
- (BOOL)hasSystemDividers
{
    return hasSystemDividers;
}
/*************************/
- (void)checkClefsFrom:(System *)firstSystem to:(System *)lastSystem
{
    while (firstSystem != lastSystem) {
        [firstSystem checkSystemClefs];
        firstSystem = [self nextSystem:firstSystem];
    }
    [lastSystem checkSystemClefs];
}
/*************************/
- (void)scrollToOrigin:(float)originX :(float)originY;
{
    NSPoint thePoint;
    thePoint.x = originX;
    thePoint.y = originY;
    [[self documentView] scrollPoint:thePoint];
}
/*************************/
/*************************/
- (void)linkDashFrom:(id)image toDur:(float)dur
{
    float sPos, ePos;
    id newImage;
    int mNum = [image measureNum];
    if (dur > 0.0) {
        sPos = [[mInfoList objectAtIndex:mNum] realBeat:[image beatPos]];
        ePos = [[controller chooser] nextBeatPos:sPos :dur :&mNum inScore:self];
        ePos = [[mInfoList objectAtIndex:mNum] beatsFromDuration:ePos];
        newImage = [[[voices objectAtIndex:[image voiceNum]] objectAtIndex:mNum]
                        findLyricAt:ePos :[image verse]];
        if (newImage) [image setDashTo:newImage];
    }
}
/*************************/
- (void)linkUnderscoreFrom:(id)image toDur:(float)dur
{
    float sPos, ePos;
    id newImage;
    int mNum = [image measureNum];
    if (dur > 0.0) {
        sPos = [[mInfoList objectAtIndex:mNum] realBeat:[image beatPos]];
        ePos = [[controller chooser] nextBeatPos:sPos :dur :&mNum inScore:self];
        ePos = [[mInfoList objectAtIndex:mNum] beatsFromDuration:ePos];
        newImage = [[[voices objectAtIndex:[image voiceNum]] objectAtIndex:mNum]
                        findNoteAt:ePos];
        if (newImage) [image setUnderscoreTo:newImage];
    }
}
/*************************/
- (void)drawHeaderText
{
    NSEnumerator *enum1 = [headerList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
        [image drawImage];
    }
}
/*************************/
- (void)convertToHeader:(id)nAText
{
    id hText;
	int code = [nAText routineCode];
    NSView *pView = [nAText inView];
    NSRect pBounds = [[(NWText *)nAText text] frame];
    hText = [[NWHeaderText alloc] initTextFrame:pBounds inView:pView];
    [hText setRoutineCode:HTEXT];
    [nAText copyToHeader:hText];
    [[[voices objectAtIndex:[nAText voiceNum]] objectAtIndex:[nAText measureNum]]
     removeImage:nAText];
	if (code == TEXT) [titleList removeObject:nAText];
    else [textList removeObject:nAText];
    [headerList addObject:hText];
}
/*************************/
- (void)convertToText
{
    NSRect pBounds;
    NSEnumerator *enum1 = [headerList objectEnumerator];
    const NSRect *rects;
    NWText *nAText, *hText;
    NSView *pView;
    int numRects;
    id selImage;
    NSMutableArray *eList = [controller editList];
    //	[eList removeAllObjects];
    [self clearEditListAndUpdate];
    rects = [CPAGEVIEW rectList];
    numRects = [CPAGEVIEW numRects];
    while ((hText = [enum1 nextObject])) {
        selImage = [hText checkCPAgainstRects:rects :numRects];
        if (selImage) [eList addObject:selImage];
    }
    enum1 = [eList objectEnumerator];
    while ((hText = [enum1 nextObject])) {
        if ([hText routineCode] == HTEXT) {
            pView = [hText inView];
            pBounds = [[hText text] frame];
            nAText = [[[NWText alloc] init] initTextFrame:pBounds inView:pView];
            [nAText setRoutineCode:TEXT];
            [hText copyToText:nAText];
            [nAText adjustNewText];
            [[[voices objectAtIndex:[nAText voiceNum]] objectAtIndex:[nAText measureNum]] addImage:nAText];
            [titleList addObject:nAText];
            [headerList removeObject:hText];
        }
    }
}
/*******************************/
- (BOOL)acceptsFirstResponder
{
    return YES;
}
/*******************************/
- (BOOL)acceptsFirstMouse:(NSEvent *)theEvent
{
    return YES;
}
/*******************************/
- (BOOL)isTransparent
{
    return NO;
}
/*******************************/
- (int)version
{
    return version;
}
/***************************/
- (void)getPageDimensions:(float *)w :(float *)h :(float *)lm :(float *)tm :(float *)rm :(float *)bm onPage:(int)pNum
{
	Page *page;
	if (pNum < [pageList count]) {
		page = [pageList objectAtIndex:pNum];
		*w = [page pageWidth];
		*h = [page pageHeight];
		*lm = [page leftMargin];
		*bm = [page bottomMargin];
		*rm = *w - [page rightMargin];
		*tm = *h - [page topMargin];
	}
	else {
		*w = cBlock.pageWidth;
		*h = cBlock.pageHeight;
		*tm = cBlock.pageHeight - cBlock.tMargin;
		*lm = cBlock.lMargin;
		*rm = cBlock.pageWidth - cBlock.rMargin;
		*bm = cBlock.bMargin;
	}
}
/***************************/
- (BOOL)voiceContainsNotes:(int)vNum 
{
    id aMeasure, note;
    NSEnumerator *enum1 = [[voices objectAtIndex:vNum] objectEnumerator];
    NSEnumerator *enum2;
    while ((aMeasure = [enum1 nextObject])) {
        
        if (![[aMeasure noteList] count]) return NO;
        enum2 = [[aMeasure noteList ] objectEnumerator];
        while ((note = [enum2 nextObject])) {
            if (isAnyNoteOrCypher([note routineCode])) return YES;
        }
    }
    return NO;
}
/***************************/
- (BOOL)measureContainsNotes:(Measure *)aMeasure
{
    NSEnumerator *enum2;
    id note;
    if (![[aMeasure noteList] count]) return NO;
    enum2 = [[aMeasure noteList ] objectEnumerator];
    while ((note = [enum2 nextObject])) {
        if (isAnyNoteOrCypher([note routineCode])) return YES;
    }
    return NO;
}
/***************************/
- (void)getStartEndStaves:(int)whichS :(int *)startS :(int *)endS
{
    register int i;
    NSMutableArray *sList;
    System *sys  = [self findSystemFromMeasure:0];
    for (i = 0; i < whichS; i++) {
        sys = [self nextSystem:sys];
    }
    sList = [sys staffList];
    *startS = [[sList objectAtIndex:0] gStaffNum] + 1;
    *endS = [[sList lastObject] gStaffNum] + 1;
}
/***************************/
- (void)getSystemInset:(int)whichS :(float *)inset
{
    register int i;
    System *sys  = [self findSystemFromMeasure:0];
    for (i = 0; i < whichS; i++) {
        sys = [self nextSystem:sys];
    }
    *inset = [sys leftEdge] - cBlock.lMargin;
}
/***************************/
- (int)getBraceInSystem:(int)whichS :(int *)sStaff :(int *)eStaff :(int)gNum
{
    register int i;
    NWSystemBrace *sBrace = NULL;
    NWBrace *brace = NULL;
    System *sys  = [self findSystemFromMeasure:0];
    *sStaff = gNum;
    *eStaff = gNum;
    for (i = 0; i < whichS; i++) {
        sys = [self nextSystem:sys];
    }
    sBrace = [sys brace];
    brace = [sBrace getBraceOnStaff:gNum];
    if (brace) {
        *sStaff = [brace startStaff];
        *eStaff = [brace endStaff];
        return [brace routineCode];
    }
    return NOBRACE;
}
/***************************/
- (float)startOfSystem:(int)whichS 
{
    register int i;
    System *sys  = [self findSystemFromMeasure:0];
    for (i = 0; i < whichS; i++) {
        sys = [self nextSystem:sys];
    }
    return [sys leftEdge];
}
/*******************************/
- (BOOL)isLastMeasureInSystem:(int)mNum
{
    System *sys = [self findSystemFromMeasure:mNum];
    if ([sys lastMeasure] == mNum) return YES;
    return NO;
}
/***************************/
- (float)distanceBetweenStaves:(int)whichS :(int)gNum
{
    register int i;
    NSMutableArray *sList;
    System *sys  = [self findSystemFromMeasure:0];
    for (i = 0; i < whichS; i++) {
        sys = [self nextSystem:sys];
    }
    sList = [sys staffList];
    if (gNum < [sList count] - 1) {
        return [[sList objectAtIndex:gNum] topLine] - [[sList objectAtIndex:gNum+1] topLine];
    }
    return 0.0;
}
/***************************/
- (NWStaff *)getStaffInSystem:(int)whichS :(int)gNum
{	
    register int i;
    System *sys  = [self findSystemFromMeasure:0];
    for (i = 0; i < whichS; i++) {
        sys = [self nextSystem:sys];
    }
    return [sys findStaffObjWithGNum:gNum];
}
/***************************/
- (float)distanceToNextSystem:(int)whichS
{
    register int i;
    System *nSys;
    System *sys  = [self findSystemFromMeasure:0];
    for (i = 0; i < whichS; i++) {
        sys = [self nextSystem:sys];
    }
    if ([sys lastMeasure] < [mInfoList count] - 1) {
        nSys = [self nextSystem:sys];
        return [sys top] - [nSys top];
    }
    return 0.0;
}
/***************************/
- (BOOL)startsNewPage:(int)whichS
{
    register int i;
    Page *onPage;
    System *sys  = [self findSystemFromMeasure:0];
    for (i = 0; i < whichS; i++) {
        sys = [self nextSystem:sys];
    }
    onPage = [self findPageOfSystem:sys];
    if ([[onPage systemList] objectAtIndex:0] == sys) return YES;
    return NO;
}
/***************************/
- (BOOL)whichPageOf:(int)whichS
{
    register int i;
    Page *onPage;
    System *sys  = [self findSystemFromMeasure:0];
    for (i = 0; i < whichS; i++) {
        sys = [self nextSystem:sys];
    }
    onPage = [self findPageOfSystem:sys];
    if (onPage) return [pageList indexOfObject:onPage];
    return 0;
}
/***************************/
- (System *)firstSystem
{
    return [self findSystemFromMeasure:0];
}

/*******************************/
- (NWNote*) nextNoteAfterOnStaff:(int)mNum :(float)bPos :(int)gStaff :(NWNote *)lastNote
{
    NWNote *saveNote = NULL;
    NWNote *aNote = NULL;
    register int i;
    Measure *measure;
    NSMutableArray *vList;
    if (lastNote) {
        if ([lastNote measureNum] != mNum) lastNote = NULL;
    }
    for (i = 0; i < voicesPerStaff; i++) {
        vList = [voices objectAtIndex:(gStaff * voicesPerStaff) + i];
        measure = [vList objectAtIndex:mNum];
        if (lastNote && i > [lastNote voiceNum] % voicesPerStaff)
            aNote = [measure nextNoteOnOrAfter:bPos];
        else 
            aNote = [measure nextNoteAfter:bPos];
        if (aNote) {
            if (!saveNote || [aNote beatPos] < [saveNote beatPos]) saveNote = aNote;
        }
    }
    return saveNote;
}

/*******************************/
/*******************************/
/*******************************/

/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder 
{
    [self localLoadMidiSettings];	
    [self localLoadPerformanceData];	// this is needed to be able to store the data in the perfControl	
    [self localLoadTempoData];  // this is needed to be able to store the data in the tempoControl		
	[self syncFromGFWDEditor];
    crescLock = [lockCrescButton state];
    beamLock = [(NSButton *)howardButton state];
	if ([controller activity] == EXPORTING_IPAD) {  
		[aCoder encodeInt:version forKey:@"version"];
    	[aCoder encodeFloat:docRect.origin.x forKey:@"docRect.x"];
    	[aCoder encodeFloat:docRect.origin.y forKey:@"docRect.y"];
    	[aCoder encodeFloat:docRect.size.width forKey:@"docRect.w"];
    	[aCoder encodeFloat:docRect.size.height forKey:@"docRect.h"];
		
		PrintInfoStruct info;
		NSSize paperSize = [printInfo paperSize];
		info.orientation = (int)[printInfo orientation];
		info.paperWidth = paperSize.width;
		info.paperHeight = paperSize.height;
		info.scaleValue = [[[printInfo dictionary] objectForKey:NSPrintScalingFactor] floatValue];
        info.layoutType = 0;
        info.leftMargin = 0.25 * 72.0;
        info.topMargin = 0.25 * 72.0;
		[aCoder encodeInt:info.orientation forKey:@"pInfo.orientation"];
		[aCoder encodeFloat:info.paperWidth forKey:@"pInfo.paperWidth"];
		[aCoder encodeFloat:info.paperHeight forKey:@"pInfo.paperHeight"];
		[aCoder encodeFloat:info.scaleValue forKey:@"pInfo.scaleValue"];
 		[aCoder encodeInt:info.layoutType forKey:@"pInfo.layoutType"];
		[aCoder encodeFloat:info.topMargin forKey:@"pInfo.topMargin"];
 		[aCoder encodeFloat:info.leftMargin forKey:@"pInfo.leftMargin"];
        
		
		// we need to encode the essential info from the printInfo.....
		
		NSString *name = [pageNumberFont fontName];
		float pSize = [pageNumberFont pointSize];
		[aCoder encodeObject:name forKey:@"pageNumberFont.fontName"];
		[aCoder encodeFloat:pSize forKey:@"pageNumberFont.pointSize"];
		NSString *name2 = [measureNumberFont fontName];
		pSize = [measureNumberFont pointSize];
		[aCoder encodeObject:name2 forKey:@"measureNumberFont.fontName"];
		[aCoder encodeFloat:pSize forKey:@"measureNumberFont.pointSize"];

		[aCoder encodeFloat:labelOffset forKey:@"labelOffset"];
		[aCoder encodeFloat:currentImageSize forKey:@"currentImageSize"];
		[aCoder encodeFloat:verseLeading forKey:@"verseLeading"];
		[aCoder encodeFloat:tempo forKey:@"tempo"];

		[aCoder encodeInt:cVerse forKey:@"cVerse"];
		[aCoder encodeInt:voicesPerStaff forKey:@"voicesPerStaff"];
		[aCoder encodeInt:globalStaffCounter forKey:@"globalStaffCounter"];
		[aCoder encodeInt:measureNumberType forKey:@"measureNumberType"];
		[aCoder encodeInt:measureNumberEvery forKey:@"measureNumberEvery"];
		[aCoder encodeInt:measureNumberPosition forKey:@"measureNumberPosition"];
		[aCoder encodeInt:measureNumberStyle forKey:@"measureNumberStyle"];
		[aCoder encodeInt:measureNumberDistance forKey:@"measureNumberDistance"];
		[aCoder encodeInt:startMeasureNumber forKey:@"startMeasureNumber"];
		[aCoder encodeInt:startPageNumber forKey:@"startPageNumber"];
		[aCoder encodeInt:masterID forKey:@"masterID"];
		[aCoder encodeBool:measureNumberAbove forKey:@"measureNumberAbove"];
		[aCoder encodeBool:measureNumberBelow forKey:@"measureNumberBelow"];
		[aCoder encodeBool:cacheing forKey:@"cacheing"];
		[aCoder encodeBool:autoBeamOn forKey:@"autoBeamOn"];
		[aCoder encodeBool:autoAdjust forKey:@"autoAdjust"];
		[aCoder encodeBool:shouldDrawButtons forKey:@"shouldDrawButtons"];
		 
		[aCoder encodeInt:cBlock.numBeats forKey:@"cBlock.numBeats"];
		[aCoder encodeInt:cBlock.typeBeats forKey:@"cBlock.typeBeats"];
		[aCoder encodeInt:cBlock.systemsPerPage forKey:@"cBlock.systemsPerPage"];
		[aCoder encodeInt:cBlock.stavesPerSystem forKey:@"cBlock.stavesPerSystem"];
		[aCoder encodeInt:cBlock.measuresPerSystem forKey:@"cBlock.measuresPerSystem"];
		[aCoder encodeInt:cBlock.barlineType forKey:@"cBlock.barlineType"];
		[aCoder encodeInt:cBlock.braceType forKey:@"cBlock.braceType"];
		[aCoder encodeInt:cBlock.pages forKey:@"cBlock.pages"];
		[aCoder encodeFloat:cBlock.staffSpacing forKey:@"cBlock.staffSpacing"];
		[aCoder encodeFloat:cBlock.systemSpacing forKey:@"cBlock.systemSpacing"];
		[aCoder encodeFloat:cBlock.tMargin forKey:@"cBlock.tMargin"];
		[aCoder encodeFloat:cBlock.bMargin forKey:@"cBlock.bMargin"];
		[aCoder encodeFloat:cBlock.rMargin forKey:@"cBlock.rMargin"];
		[aCoder encodeFloat:cBlock.lMargin forKey:@"cBlock.lMargin"];
		[aCoder encodeFloat:cBlock.pageWidth forKey:@"cBlock.pageWidth"];
		[aCoder encodeFloat:cBlock.pageHeight forKey:@"cBlock.pageHeight"];
		[aCoder encodeFloat:cBlock.ptSize forKey:@"cBlock.ptSize"];
		[aCoder encodeObject:cBlock.keySigTypes forKey:@"cBlock.keySigTypes"];
		[aCoder encodeObject:cBlock.clefTypes forKey:@"cBlock.clefTypes"];
		[aCoder encodeBool:cCustomBlock.entireSystem forKey:@"cCustomBlock.entireSystem"];
		[aCoder encodeBool:cCustomBlock.eachStaff forKey:@"cCustomBlock.eachStaff"];
		[aCoder encodeBytes:(const uint8_t *)&cCustomBlock.firstLabels length:1600 forKey:@"cCustomBlock.firstLabels"];
		[aCoder encodeBytes:(const uint8_t *)&cCustomBlock.secondLabels length:1600 forKey:@"cCustomBlock.secondLabels"];

		NSMutableArray *tempArray1 = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_BRACES];
		int i;
		for ( i = 0; i < NEW_MAX_BRACES; ++i)[tempArray1 addObject:[NSNumber numberWithInt:cCustomBlock.braceType[i]]];
		[aCoder encodeObject:tempArray1 forKey:@"cCustomBlock.braceType"];
		[tempArray1 removeAllObjects];

		NSMutableArray *tempArray2 = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_BARLINES];    
		for ( i = 0; i < NEW_MAX_BARLINES; ++i)[tempArray2 addObject:[NSNumber numberWithInt:cCustomBlock.barlineType[i]]];
		[aCoder encodeObject:tempArray2 forKey:@"cCustomBlock.barlineType"];
		[tempArray2 removeAllObjects];
		
		NSMutableArray *tempArray3 = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_BRACEDATA];    
		for ( i = 0; i < NEW_MAX_BRACEDATA; ++i)[tempArray3 addObject:[NSNumber numberWithInt:cCustomBlock.braceData[i]]];
		[aCoder encodeObject:tempArray3 forKey:@"cCustomBlock.braceData"];
		[tempArray3 removeAllObjects];
		
		NSMutableArray *tempArray4 = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_BARLINEDATA];    
		for ( i = 0; i < NEW_MAX_BARLINEDATA; ++i)[tempArray4 addObject:[NSNumber numberWithInt:cCustomBlock.barlineData[i]]];
		[aCoder encodeObject:tempArray4 forKey:@"cCustomBlock.barlineData"];
		[tempArray4 removeAllObjects];

		NSMutableArray *tempArray5 = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_STAVES];    
		for ( i = 0; i < NEW_MAX_STAVES; ++i)[tempArray5 addObject:[NSNumber numberWithInt:midiChannels[i]]];
		[aCoder encodeObject:tempArray5 forKey:@"midiChannels"];
		[tempArray5 removeAllObjects];
		
		NSMutableArray *tempArray6 = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_STAVES];    
		for ( i = 0; i < NEW_MAX_STAVES; ++i)[tempArray6 addObject:[NSNumber numberWithInt:midiTranspose[i]]];
		[aCoder encodeObject:tempArray6 forKey:@"midiTranspose"];
		[tempArray6 removeAllObjects];
		
		NSMutableArray *tempArray7 = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_STAVES];    
		for ( i = 0; i < NEW_MAX_STAVES; ++i)[tempArray7 addObject:[NSNumber numberWithInt:midiPatches[i]]];
		[aCoder encodeObject:tempArray7 forKey:@"midiPatches"];
		[tempArray7 removeAllObjects];
		
		NSMutableArray *tempArray8 = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_STAVES];        
		for ( i = 0; i < NEW_MAX_STAVES; ++i)[tempArray8 addObject:[NSNumber numberWithInt:midiBanks[i]]];
		[aCoder encodeObject:tempArray8 forKey:@"midiBanks"];
		[tempArray8 removeAllObjects];
		
		NSMutableArray *tempArray9 = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_STAVES];        
		for ( i = 0; i < NEW_MAX_STAVES; ++i)[tempArray9 addObject:[NSNumber numberWithInt:midiPan[i]]];
		[aCoder encodeObject:tempArray9 forKey:@"midiPan"];
		[tempArray9 removeAllObjects];
		 
		[aCoder encodeInt:percMap.channel forKey:@"percMap.channel"];
		[aCoder encodeInt:percMap.bank forKey:@"percMap.bank"];
		[aCoder encodeInt:percMap.set forKey:@"percMap.set"];
		[aCoder encodeInt:percMap.reserved forKey:@"percMap.reserved"];
		[aCoder encodeInt:percMap.active forKey:@"percMap.active"];
		
		NSMutableArray *tempArray20 = [[NSMutableArray alloc] initWithCapacity:PERCUSSION_DATA_SIZE];        
		for ( i = 0; i < PERCUSSION_DATA_SIZE; ++i)[tempArray20 addObject:[NSNumber numberWithInt:percMap.data[i]]];
		[aCoder encodeObject:tempArray20 forKey:@"percMap.data"];
		[tempArray20 removeAllObjects];
		
		NSMutableArray *tempArray10 = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_STAVES];        
		for ( i = 0; i < NEW_MAX_STAVES; ++i)[tempArray10 addObject:[NSNumber numberWithInt:midiVolume[i]]];
		[aCoder encodeObject:tempArray10 forKey:@"midiVolume"];
		[tempArray10 removeAllObjects];
		
		[aCoder encodeBytes:(const uint8_t *)&qtInstrument length:NEW_MAX_STAVES*QT_NAME_LENGTH forKey:@"qtInstrument"];
		[aCoder encodeBytes:(const uint8_t *)&qtSynth length:NEW_MAX_STAVES*QT_NAME_LENGTH forKey:@"qtSynth"];
		
		NSMutableArray *tempArray11 = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_STAVES];        
		for ( i = 0; i < NEW_MAX_STAVES; ++i)[tempArray11 addObject:[NSNumber numberWithInt:soundMessageData[i]]];
		[aCoder encodeObject:tempArray11 forKey:@"soundMessageData"];
		[tempArray11 removeAllObjects];
		
		NSMutableArray *tempArray12 = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_STAVES];        
		for ( i = 0; i < NEW_MAX_STAVES; ++i)[tempArray12 addObject:[NSNumber numberWithInt:networkChannel[i]]];
		[aCoder encodeObject:tempArray12 forKey:@"networkChannel"];
		[tempArray12 removeAllObjects];
		
		NSMutableArray *tempArray13 = [[NSMutableArray alloc] initWithCapacity:NUM_NETWORK_CHANNELS];        
		for ( i = 0; i < NUM_NETWORK_CHANNELS; ++i)[tempArray13 addObject:ipAddress[i]];
		[aCoder encodeObject:tempArray13 forKey:@"ipAddress"];
		[tempArray13 removeAllObjects];
		
		NSMutableArray *tempArray14 = [[NSMutableArray alloc] initWithCapacity:NUM_NETWORK_CHANNELS];        
		for (i = 0; i < NUM_NETWORK_CHANNELS; ++i)[tempArray14 addObject:[NSNumber numberWithInt:ipPort[i]]];
		[aCoder encodeObject:tempArray14 forKey:@"ipPort"];
		[tempArray14 removeAllObjects];

		NSMutableArray *tempArray15 = [[NSMutableArray alloc] initWithCapacity:NUM_NETWORK_CHANNELS];        
		for (i = 0; i < NEW_MAX_STAVES; ++i)[tempArray15 addObject:[NSNumber numberWithInt:dlsBanks[i]]];
		[aCoder encodeObject:tempArray15 forKey:@"dlsBanks"];
		[tempArray15 removeAllObjects];
		
		NSMutableArray *tempArray16 = [[NSMutableArray alloc] initWithCapacity:NUM_PERFORMANCE_FIELDS];        
		for (i = 0; i < NUM_PERFORMANCE_FIELDS; ++i)[tempArray16 addObject:[NSNumber numberWithInt:perfControl[i]]];
		[aCoder encodeObject:tempArray16 forKey:@"perfControl"];
		[tempArray16 removeAllObjects];    
		[aCoder encodeBool:perfMapOn forKey:@"perfMapOn"];
		
		NSMutableArray *tempArray17 = [[NSMutableArray alloc] initWithCapacity:NEW_NUM_TEMPO_FIELDS];        
		for (i = 0; i < NEW_NUM_TEMPO_FIELDS; ++i)[tempArray17 addObject:[NSNumber numberWithFloat:tempoControl[i]]];
		[aCoder encodeObject:tempArray17 forKey:@"tempoControl"];
		[tempArray17 removeAllObjects];
		
		NSMutableArray *tempArray18 = [[NSMutableArray alloc] initWithCapacity:MAX_TEMPO_LIST3];        
		for (i = 0; i < MAX_TEMPO_LIST3; ++i)[tempArray18 addObject:[NSNumber numberWithInt:tempoMap[i]]];
		[aCoder encodeObject:tempArray18 forKey:@"tempoMap"];
		[tempArray18 removeAllObjects];
	 
		[aCoder encodeBool:tempoMapOn forKey:@"tempoMapOn"];
		[aCoder encodeBool:hasSystemDividers forKey:@"hasSystemDividers"];
		
		[aCoder encodeInt:cBlockEncodeNum forKey:@"cBlockEncodeNum"];
		[aCoder encodeInt:cBlockEncodeDenom forKey:@"cBlockEncodeDenom"];
		[aCoder encodeInt:measureNumberCode forKey:@"measureNumberCode"];
		[aCoder encodeInt:measureAbove1 forKey:@"measureAbove1"];
		[aCoder encodeInt:measureAbove2 forKey:@"measureAbove2"];
		[aCoder encodeInt:measureHOffset forKey:@"measureHOffset"];
		[aCoder encodeBool:cCustomBlockExtra.indentFirstSystem forKey:@"cCustomBlockExtra.indentFirstSystem"];
		[aCoder encodeBool:cCustomBlockExtra.useAbbreviatedLabels forKey:@"cCustomBlockExtra.useAbbreviatedLabels"];
		[aCoder encodeBytes:(const uint8_t *)&cCustomBlock.firstLabels length:1600 forKey:@"cCustomBlockExtra.thirdLabels"];
		[aCoder encodeBytes:(const uint8_t *)&cCustomBlock.firstLabels length:1600 forKey:@"cCustomBlockExtra.fourthLabels"];

		
//		[aCoder encodeObject:setupFont forKey:@"setupFont"];
    	NSString *name3 = [setupFont fontName];
    	pSize = [setupFont pointSize];
    	[aCoder encodeObject:name3 forKey:@"setupFont.fontName"];
    	[aCoder encodeFloat:pSize forKey:@"setupFont.pointSize"];
		
		
		[aCoder encodeObject:mM forKey:@"mM"];
		[aCoder encodeObject:staffDataList forKey:@"staffDataList"];
		
		[aCoder encodeObject:pageViewList forKey:@"pageViewList"];
		[aCoder encodeObject:pageList forKey:@"pageList"];
		[aCoder encodeObject:headerList forKey:@"headerList"];
		
		windowFrame = [[self window] frame];
//		[aCoder encodeCGRect:windowFrame forKey:@"windowFrame"]; 
   
	    [aCoder encodeFloat:windowFrame.origin.x forKey:@"windowFrame.x"];
	    [aCoder encodeFloat:windowFrame.origin.y forKey:@"windowFrame.y"];
	    [aCoder encodeFloat:windowFrame.size.width forKey:@"windowFrame.w"];
	    [aCoder encodeFloat:windowFrame.size.height forKey:@"windowFrame.h"];
		[aCoder encodeObject:soundFontName forKey:@"soundFontName"];
		
		NSMutableArray *tempArray19 = [[NSMutableArray alloc] initWithCapacity:NUM_NETWORK_CHANNELS];        
		for (i = 0; i < NUM_NETWORK_CHANNELS; ++i)[tempArray19 addObject:remotePath[i]];
		[aCoder encodeObject:tempArray19 forKey:@"remotePath"];
		[tempArray19 removeAllObjects];
		
		[aCoder encodeBool:isNoteWriterScore forKey:@"isNoteWriterScore"];

		[aCoder encodeObject:soundFontArray forKey:@"soundFontArray"];

		[aCoder encodeBool:metronomeOn forKey:@"metronomeOn"];
		[aCoder encodeObject:customKeySig1 forKey:@"customKeySig1"];
		[aCoder encodeObject:customKeySig2 forKey:@"customKeySig2"];

		[aCoder encodeInt:gfwdData.dataCount forKey:@"gfwdData.dataCount"];
		[aCoder encodeObject:gfwdData.nameList forKey:@"gfwdData.nameList"];
		[aCoder encodeObject:gfwdData.codeList forKey:@"gfwdData.codeList"];
		[aCoder encodeObject:gfwdData.typeList forKey:@"gfwdData.typeList"];
		
		[aCoder encodeBool:spatialScore forKey:@"spatialScore"];
		[aCoder encodeInt:measureNumberFormat forKey:@"measureNumberFormat"];
		
		[aCoder encodeObject:mainStrings forKey:@"mainStrings"];
		[aCoder encodeObject:secondStrings forKey:@"secondStrings"];
		[aCoder encodeObject:mainAbbrevStrings forKey:@"mainAbbrevStrings"];
		[aCoder encodeObject:secondAbbrevStrings forKey:@"secondAbbrevStrings"];
		[aCoder encodeObject:customStaff1 forKey:@"customStaff1"];
		[aCoder encodeObject:customStaff2 forKey:@"customStaff2"];
		[aCoder encodeObject:customStaff3 forKey:@"customStaff3"];
		[aCoder encodeObject:customStaff4 forKey:@"customStaff4"];       
		[aCoder encodeFloat:pageScale forKey:@"pageScale"];

		NSMutableArray *tempArray21 = [[NSMutableArray alloc] initWithCapacity:MAX_TEMPO_LIST3];        
		for (i = 0; i < MAX_TEMPO_LIST3; ++i)[tempArray21 addObject:[NSNumber numberWithInt:tempoNoteMap[i]]];
		[aCoder encodeObject:tempArray21 forKey:@"tempoNoteMap"];
		[tempArray21 removeAllObjects];

		[aCoder encodeBool:autoCautionaryTimeSig forKey:@"autoCautionaryTimeSig"];
		[aCoder encodeBool:autoCautionaryKeySig forKey:@"autoCautionaryKeySig"];

		NSMutableArray *tempArray22 = [[NSMutableArray alloc] initWithCapacity:NEW_MAX_STAFF_SPACING];
		for (i = 0; i < NEW_MAX_STAFF_SPACING; ++i) [tempArray22 addObject:[NSNumber numberWithFloat:cCustomStaffSpacing[i]]];
		[aCoder encodeObject:tempArray22 forKey:@"cCustomStaffSpacing"];
		[tempArray22 removeAllObjects];
		CustomNoteHead *cHead;
		for (i = 0; i < NEW_NUM_CUSTOM_HEADS; ++i) {
			cHead = scoreHeads[i];
			[aCoder encodeObject:cHead forKey:[NSString stringWithFormat:@"cHead%d", i + 1]];
		}
    	[aCoder encodeBool:showsFirstMeasure forKey:@"showsFirstMeasure"];
    	[aCoder encodeObject:scoreName forKey:@"scoreName"];
   		[aCoder encodeBool:autoPage forKey:@"autoPage"];
  		[aCoder encodeBool:crescLock forKey:@"crescLock"];
  		[aCoder encodeBool:beamLock forKey:@"beamLock"];
        // Version 340
		[aCoder encodeObject:quickScoreData forKey:@"quickScoreData"];
        // Version 340
	}
	else {
		[aCoder encodeValueOfObjCType:"i" at:&version];
		[aCoder encodeRect:docRect];
		[aCoder encodeObject:printInfo];
		[aCoder encodeObject:pageNumberFont];
		[aCoder encodeObject:measureNumberFont];
		[aCoder encodeValuesOfObjCTypes:"ffff", &labelOffset,
			&currentImageSize, &verseLeading, &tempo];
		[aCoder encodeValuesOfObjCTypes:"iiiiiiiiiii", &cVerse,
			&voicesPerStaff, &globalStaffCounter, &measureNumberType,
			&measureNumberEvery, &measureNumberPosition, &measureNumberStyle,
			&measureNumberDistance, &startMeasureNumber, &startPageNumber,
			&masterID];
		[aCoder encodeValuesOfObjCTypes:"cccccc", &measureNumberAbove, &measureNumberBelow,
			&cacheing,&autoBeamOn, &autoAdjust, &shouldDrawButtons];
		[aCoder encodeValueOfObjCType:"{iiiiiiiifffffffff@@}" at:&cBlock];
		[aCoder encodeValueOfObjCType:"{cc[1600c][1600c][80i][80i][160i][160i]}" at:&cCustomBlock];
		[aCoder encodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&midiChannels];
		[aCoder encodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&midiTranspose];
		[aCoder encodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&midiPatches];
		[aCoder encodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&midiBanks];
		[aCoder encodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&midiPan];
		[aCoder encodeValueOfObjCType:"{iiiii[13i]}" at:&percMap];

		[aCoder encodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&midiVolume];
		[aCoder encodeArrayOfObjCType:"c" count:NEW_MAX_STAVES*QT_NAME_LENGTH at:&qtInstrument];
		[aCoder encodeArrayOfObjCType:"c" count:NEW_MAX_STAVES*QT_NAME_LENGTH at:&qtSynth];
		[aCoder encodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&soundMessageData];

		[aCoder encodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&networkChannel];
		[aCoder encodeArrayOfObjCType:"@" count:NUM_NETWORK_CHANNELS at:&ipAddress];
		[aCoder encodeArrayOfObjCType:"i" count:NUM_NETWORK_CHANNELS at:&ipPort];
		
		//ADDED 286
		[aCoder encodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&dlsBanks];

		
		[aCoder encodeArrayOfObjCType:"i" count:NUM_PERFORMANCE_FIELDS at:&perfControl];

		[aCoder encodeValueOfObjCType:"c" at:&perfMapOn];
		
		[aCoder encodeArrayOfObjCType:"f" count:NEW_NUM_TEMPO_FIELDS at:&tempoControl]; //updated in version 265
		[aCoder encodeArrayOfObjCType:"i" count:MAX_TEMPO_LIST3 at:&tempoMap]; //updated in version 265
		
		
		[aCoder encodeValueOfObjCType:"c" at:&tempoMapOn];
		[aCoder encodeValueOfObjCType:"c" at:&hasSystemDividers];
		[aCoder encodeValuesOfObjCTypes:"ii", &cBlockEncodeNum, &cBlockEncodeDenom];
		[aCoder encodeValuesOfObjCTypes:"iiii", &measureNumberCode, &measureAbove1, &measureAbove2, &measureHOffset];
		[aCoder encodeValueOfObjCType:"{cc[1600c][1600c]}" at:&cCustomBlockExtra];
		[aCoder encodeObject:setupFont];
		[aCoder encodeObject:mM];
		[aCoder encodeObject:staffDataList];
		[aCoder encodeObject:pageViewList];
		[aCoder encodeObject:pageList];
		[aCoder encodeObject:headerList];

	// version 193
		windowFrame = [[self window] frame];
		[aCoder encodeRect:windowFrame];
	// version 244	
		[aCoder encodeObject:soundFontName];
	// version 245
		[aCoder encodeArrayOfObjCType:"@" count:NUM_NETWORK_CHANNELS at:&remotePath];
	// version 247
		[aCoder encodeValueOfObjCType:"c" at:&isNoteWriterScore];
	// version 258
		[aCoder encodeObject:soundFontArray];
	// version 260
		[aCoder encodeValueOfObjCType:"c" at:&metronomeOn];	
	// version 262
		[aCoder encodeObject:customKeySig1];
		[aCoder encodeObject:customKeySig2];
	// version 272	
		[aCoder encodeValueOfObjCType:"{i@@@}" at:&gfwdData];
	// version 274
		[aCoder encodeValuesOfObjCTypes:"ci", &spatialScore, &measureNumberFormat];
	//version 282
		[aCoder encodeObject:mainStrings];
		[aCoder encodeObject:secondStrings];
		[aCoder encodeObject:mainAbbrevStrings];
		[aCoder encodeObject:secondAbbrevStrings];
	//version 285	
		
		[aCoder encodeObject:customStaff1];
		[aCoder encodeObject:customStaff2];
		[aCoder encodeObject:customStaff3];
		[aCoder encodeObject:customStaff4];

		[aCoder encodeValueOfObjCType:"f" at:&pageScale];
	//version 291	
		[aCoder encodeArrayOfObjCType:"i" count:MAX_TEMPO_LIST3 at:&tempoNoteMap];  
		
	//version 297		
		[aCoder encodeValuesOfObjCTypes:"cc", &autoCautionaryTimeSig, &autoCautionaryKeySig];
	//version 299
		[aCoder encodeArrayOfObjCType:"f" count:NEW_MAX_STAFF_SPACING at:&cCustomStaffSpacing];
	// version 307
		int i;
    // version 351 - expanded version
		for (i = 0; i < NEW_NUM_CUSTOM_HEADS; ++i) {
			[aCoder encodeObject:scoreHeads[i]];
		}
    	[aCoder encodeValueOfObjCType:"c" at:&showsFirstMeasure];
	// Version 310
    	[aCoder encodeObject:scoreName];
		[aCoder encodeValuesOfObjCTypes:"ccc", &autoPage, &crescLock, &beamLock];
        // Version 340
		[aCoder encodeObject:quickScoreData];
        // Version 340
	}
	[self setDirty:NO];
}
/*************************/
- (void)createPrintInfoFromData:(PrintInfoStruct *)info
{
    printInfo = [[NSPrintInfo alloc] init];  // create it and retain it here...
    [printInfo setLeftMargin:0.0];
    [printInfo setRightMargin:0.0];
    [printInfo setTopMargin:0.0];
    [printInfo setBottomMargin:0.0];
    [printInfo setHorizontalPagination:NSPrintingPaginationModeClip];
    [printInfo setVerticalPagination:NSPrintingPaginationModeClip];
    [printInfo setOrientation:info->orientation];
	NSSize pSize = NSMakeSize(info->paperWidth, info->paperHeight);
	[printInfo setPaperSize:pSize];    
    [[printInfo dictionary] setObject:[NSNumber numberWithFloat:info->scaleValue] forKey:NSPrintScalingFactor];  // this is scaled to 1.0...
}
/*************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    NSRect scoreViewRect;
	int i, j;
	NSUInteger length;
    NSEnumerator *enum1;
    NSNumber *number;
    NSString *theString;
    int counter = 0;
    const uint8_t *data;
	if ([CONTROLLER importFromIPad] == YES) {
		version = [aDecoder decodeIntForKey:@"version"];
		[CONTROLLER setReadVersion:version];
		if (version < 150) return nil;
		scoreViewRect.origin.x = [aDecoder decodeFloatForKey:@"docRect.x"];  // WAS IOS_MULT
		scoreViewRect.origin.y = [aDecoder decodeFloatForKey:@"docRect.y"];  // WAS IOS_MULT
		scoreViewRect.size.width = [aDecoder decodeFloatForKey:@"docRect.w"];  // WAS IOS_MULT
		scoreViewRect.size.height = [aDecoder decodeFloatForKey:@"docRect.h"];  // WAS IOS_MULT
        self = [super initWithFrame:scoreViewRect];
        [self initVars];
        [self setScoreFrame:scoreViewRect];
		
		PrintInfoStruct info;
		info.orientation = [aDecoder decodeIntForKey: @"pInfo.orientation"];
		info.paperWidth = [aDecoder decodeFloatForKey: @"pInfo.paperWidth"];
		info.paperHeight = [aDecoder decodeFloatForKey: @"pInfo.paperHeight"];
		info.scaleValue = [aDecoder decodeFloatForKey: @"pInfo.scaleValue"];
        
		if (version < 317) {
			info.layoutType = 0;
			info.topMargin = 0.25 * 72;
			info.leftMargin = 0.25 * 72;
		}
		else {
			info.layoutType = [aDecoder decodeIntForKey:@"pInfo.layoutType"];
			info.topMargin = [aDecoder decodeFloatForKey:@"pInfo.topMargin"];
			info.leftMargin = [aDecoder decodeFloatForKey:@"pInfo.leftMargin"];
		}
		[self createPrintInfoFromData:&info];
		NSString *name = [aDecoder decodeObjectForKey:@"pageNumberFont.fontName"];
		float pSize = [aDecoder decodeFloatForKey:@"pageNumberFont.pointSize"];  // WAS IOS_MULT
		pageNumberFont = [NSFont fontWithName:name size:pSize];
 		if (!pageNumberFont) pageNumberFont = [CONTROLLER pageNumberFont];
 		NSString *name2 = [aDecoder decodeObjectForKey:@"measureNumberFont.fontName"];
		pSize = [aDecoder decodeFloatForKey:@"measureNumberFont.pointSize"];  // WAS IOS_MULT
        measureNumberFont = [NSFont fontWithName:name2 size:pSize];
  		if (!measureNumberFont) measureNumberFont = [CONTROLLER measureNumberFont];
		labelOffset = [aDecoder decodeFloatForKey:@"labelOffset"];  // WAS IOS_MULT
		currentImageSize = [aDecoder decodeFloatForKey:@"currentImageSize"];  // WAS IOS_MULT
		verseLeading = [aDecoder decodeFloatForKey:@"verseLeading"];  // WAS IOS_MULT
		tempo = [aDecoder decodeFloatForKey:@"tempo"]; 
		
		cVerse = [aDecoder decodeIntForKey:@"cVerse"];   
		voicesPerStaff = [aDecoder decodeIntForKey:@"voicesPerStaff"];    
		globalStaffCounter = [aDecoder decodeIntForKey:@"globalStaffCounter"];    
		measureNumberType = [aDecoder decodeIntForKey:@"measureNumberType"];    
		measureNumberEvery = [aDecoder decodeIntForKey:@"measureNumberEvery"];    
		measureNumberPosition = [aDecoder decodeIntForKey:@"measureNumberPosition"];    
		measureNumberStyle = [aDecoder decodeIntForKey:@"measureNumberStyle"];    
		measureNumberDistance = [aDecoder decodeIntForKey:@"measureNumberDistance"];    
		startMeasureNumber = [aDecoder decodeIntForKey:@"startMeasureNumber"];    
		startPageNumber = [aDecoder decodeIntForKey:@"startPageNumber"];    
		masterID = [aDecoder decodeIntForKey:@"masterID"];   
		
		measureNumberAbove = [aDecoder decodeBoolForKey:@"measureNumberAbove"];    
		measureNumberBelow = [aDecoder decodeBoolForKey:@"measureNumberBelow"];    
		cacheing = [aDecoder decodeBoolForKey:@"cacheing"];    
		autoBeamOn = [aDecoder decodeBoolForKey:@"autoBeamOn"];    
		autoAdjust = [aDecoder decodeBoolForKey:@"autoAdjust"];    
		shouldDrawButtons = [aDecoder decodeBoolForKey:@"shouldDrawButtons"];    

		cBlock.numBeats = [aDecoder decodeIntForKey:@"cBlock.numBeats"];   
		cBlock.typeBeats = [aDecoder decodeIntForKey:@"cBlock.typeBeats"]; 
		cBlock.systemsPerPage = [aDecoder decodeIntForKey:@"cBlock.systemsPerPage"];   
		cBlock.stavesPerSystem = [aDecoder decodeIntForKey:@"cBlock.stavesPerSystem"];   
		cBlock.measuresPerSystem = [aDecoder decodeIntForKey:@"cBlock.measuresPerSystem"];   
		cBlock.barlineType = [aDecoder decodeIntForKey:@"cBlock.barlineType"];   
		cBlock.braceType = [aDecoder decodeIntForKey:@"cBlock.braceType"];   
		cBlock.pages = [aDecoder decodeIntForKey:@"cBlock.pages"];   
		cBlock.staffSpacing = [aDecoder decodeFloatForKey:@"cBlock.staffSpacing"];   
		cBlock.systemSpacing = [aDecoder decodeFloatForKey:@"cBlock.systemSpacing"];   
		cBlock.tMargin = [aDecoder decodeFloatForKey:@"cBlock.tMargin"];  // WAS IOS_MULT   
		cBlock.bMargin = [aDecoder decodeFloatForKey:@"cBlock.bMargin"];   // WAS IOS_MULT  
		cBlock.rMargin = [aDecoder decodeFloatForKey:@"cBlock.rMargin"];  // WAS IOS_MULT   
		cBlock.lMargin = [aDecoder decodeFloatForKey:@"cBlock.lMargin"];  // WAS IOS_MULT   
		cBlock.pageWidth = [aDecoder decodeFloatForKey:@"cBlock.pageWidth"];  // WAS IOS_MULT   
		cBlock.pageHeight = [aDecoder decodeFloatForKey:@"cBlock.pageHeight"];  // WAS IOS_MULT   
		cBlock.ptSize = [aDecoder decodeFloatForKey:@"cBlock.ptSize"];     // WAS IOS_MUL
		cBlock.keySigTypes = [aDecoder decodeObjectForKey:@"cBlock.keySigTypes"];   // retain?
		cBlock.clefTypes = [aDecoder decodeObjectForKey:@"cBlock.clefTypes"];   // retain?
		cCustomBlock.entireSystem = [aDecoder decodeBoolForKey:@"cCustomBlock.entireSystem"];
		cCustomBlock.eachStaff = [aDecoder decodeBoolForKey:@"cCustomBlock.eachStaff"];
        if ([CONTROLLER readVersion] < 330) {
            data = [aDecoder decodeBytesForKey:@"cCustomBlock.firstLabels" returnedLength:&length];
            for (i = 0; i < MAX_STAVES; ++i) {
                for (j = 0; j < STAFF_LABEL_SIZE; ++j) cCustomBlock.firstLabels[i][j] = data[i * STAFF_LABEL_SIZE + j];
            }
            data = [aDecoder decodeBytesForKey:@"cCustomBlock.secondLabels" returnedLength:&length];
            for (i = 0; i< MAX_STAVES; ++i) {
                for (j = 0; j < STAFF_LABEL_SIZE; ++j) cCustomBlock.secondLabels[i][j] = data[i * STAFF_LABEL_SIZE + j];
            }
            NSMutableArray *tempArray1 = [aDecoder decodeObjectForKey:@"cCustomBlock.braceType"];
            enum1 = [tempArray1 objectEnumerator];
            while ((number = [enum1 nextObject]) && counter < MAX_BRACES ) {
                cCustomBlock.braceType[counter++] = [number intValue];
            }
            [tempArray1 removeAllObjects];
            NSMutableArray *tempArray2 = [aDecoder decodeObjectForKey:@"cCustomBlock.barlineType"];
            enum1 = [tempArray2 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < MAX_BARLINES ) {
                cCustomBlock.barlineType[counter++] = [number intValue];
            }
            [tempArray2 removeAllObjects];
            NSMutableArray *tempArray3 = [aDecoder decodeObjectForKey:@"cCustomBlock.braceData"];
            enum1 = [tempArray3 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < MAX_BRACEDATA ) {
                cCustomBlock.braceData[counter++] = [number intValue];
            }
            [tempArray3 removeAllObjects];
            NSMutableArray *tempArray4 = [aDecoder decodeObjectForKey:@"cCustomBlock.barlineData"];
            enum1 = [tempArray4 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < MAX_BARLINEDATA ) {
                cCustomBlock.barlineData[counter++] = [number intValue];
            }
            [tempArray4 removeAllObjects];
            NSMutableArray *tempArray5 = [aDecoder decodeObjectForKey:@"midiChannels"];
            enum1 = [tempArray5 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < MAX_STAVES ) {
                midiChannels[counter++] = [number intValue];
            }
            [tempArray5 removeAllObjects];
            NSMutableArray *tempArray6 = [aDecoder decodeObjectForKey:@"midiTranspose"];
            enum1 = [tempArray6 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < MAX_STAVES ) {
                midiTranspose[counter++] = [number intValue];
            }
            [tempArray6 removeAllObjects];
            NSMutableArray *tempArray7 = [aDecoder decodeObjectForKey:@"midiPatches"];
            enum1 = [tempArray7 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < MAX_STAVES ) {
                midiPatches[counter++] = [number intValue];
            }
            [tempArray7 removeAllObjects];
            NSMutableArray *tempArray8 = [aDecoder decodeObjectForKey:@"midiBanks"];
            enum1 = [tempArray8 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < MAX_STAVES ) {
                midiBanks[counter++] = [number intValue];
            }
            [tempArray8 removeAllObjects];
            NSMutableArray *tempArray9 = [aDecoder decodeObjectForKey:@"midiPan"];
            enum1 = [tempArray9 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < MAX_STAVES ) {
                midiPan[counter++] = [number intValue];
            }
            [tempArray9 removeAllObjects];
        }
        else {
            data = [aDecoder decodeBytesForKey:@"cCustomBlock.firstLabels" returnedLength:&length];
            for (i = 0; i < NEW_MAX_STAVES; ++i) {
                for (j = 0; j < STAFF_LABEL_SIZE; ++j) cCustomBlock.firstLabels[i][j] = data[i * STAFF_LABEL_SIZE + j];
            }
            data = [aDecoder decodeBytesForKey:@"cCustomBlock.secondLabels" returnedLength:&length];
            for (i = 0; i< NEW_MAX_STAVES; ++i) {
                for (j = 0; j < STAFF_LABEL_SIZE; ++j) cCustomBlock.secondLabels[i][j] = data[i * STAFF_LABEL_SIZE + j];
            }
            NSMutableArray *tempArray1 = [aDecoder decodeObjectForKey:@"cCustomBlock.braceType"];
            NSEnumerator *enum1 = [tempArray1 objectEnumerator];
            NSNumber *number;
            int counter = 0;
            while ((number = [enum1 nextObject]) && counter < NEW_MAX_BRACES ) {
                cCustomBlock.braceType[counter++] = [number intValue];
            }
            [tempArray1 removeAllObjects];
            NSMutableArray *tempArray2 = [aDecoder decodeObjectForKey:@"cCustomBlock.barlineType"];
            enum1 = [tempArray2 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < NEW_MAX_BARLINES ) {
                cCustomBlock.barlineType[counter++] = [number intValue];
            }
            [tempArray2 removeAllObjects];
            NSMutableArray *tempArray3 = [aDecoder decodeObjectForKey:@"cCustomBlock.braceData"];
            enum1 = [tempArray3 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < NEW_MAX_BRACEDATA ) {
                cCustomBlock.braceData[counter++] = [number intValue];
            }
            [tempArray3 removeAllObjects];
            NSMutableArray *tempArray4 = [aDecoder decodeObjectForKey:@"cCustomBlock.barlineData"];
            enum1 = [tempArray4 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < NEW_MAX_BARLINEDATA ) {
                cCustomBlock.barlineData[counter++] = [number intValue];
            }
            [tempArray4 removeAllObjects];
            NSMutableArray *tempArray5 = [aDecoder decodeObjectForKey:@"midiChannels"];
            enum1 = [tempArray5 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < NEW_MAX_STAVES ) {
                midiChannels[counter++] = [number intValue];
            }
            [tempArray5 removeAllObjects];
            NSMutableArray *tempArray6 = [aDecoder decodeObjectForKey:@"midiTranspose"];
            enum1 = [tempArray6 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < NEW_MAX_STAVES ) {
                midiTranspose[counter++] = [number intValue];
            }
            [tempArray6 removeAllObjects];
            NSMutableArray *tempArray7 = [aDecoder decodeObjectForKey:@"midiPatches"];
            enum1 = [tempArray7 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < NEW_MAX_STAVES ) {
                midiPatches[counter++] = [number intValue];
            }
            [tempArray7 removeAllObjects];
            NSMutableArray *tempArray8 = [aDecoder decodeObjectForKey:@"midiBanks"];
            enum1 = [tempArray8 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < NEW_MAX_STAVES ) {
                midiBanks[counter++] = [number intValue];
            }
            [tempArray8 removeAllObjects];
            NSMutableArray *tempArray9 = [aDecoder decodeObjectForKey:@"midiPan"];
            enum1 = [tempArray9 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < NEW_MAX_STAVES ) {
                midiPan[counter++] = [number intValue];
            }
            [tempArray9 removeAllObjects];
            
        }

		
        percMap.channel = [aDecoder decodeIntForKey:@"percMap.channel"];
		percMap.bank = [aDecoder decodeIntForKey:@"percMap.bank"];   
		percMap.set = [aDecoder decodeIntForKey:@"percMap.set"];   
		percMap.reserved = [aDecoder decodeIntForKey:@"percMap.reserved"];   
		percMap.active = [aDecoder decodeIntForKey:@"percMap.active"];   
		NSMutableArray *tempArray20 = [aDecoder decodeObjectForKey:@"percMap.data"];
		enum1 = [tempArray20 objectEnumerator];
		counter = 0;
		while ((number = [enum1 nextObject]) && counter < PERCUSSION_DATA_SIZE ) {
			percMap.data[counter++] = [number intValue];
		}
		[tempArray20 removeAllObjects];

        
        if ([CONTROLLER readVersion] < 330) {
            NSMutableArray *tempArray10 = [aDecoder decodeObjectForKey:@"midiVolume"];
            enum1 = [tempArray10 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < MAX_STAVES ) {
                midiVolume[counter++] = [number intValue];
            }
            [tempArray10 removeAllObjects];

            data = [aDecoder decodeBytesForKey:@"qtInstrument" returnedLength:&length];
            for (i = 0; i < MAX_STAVES; ++i) {
                for (j = 0; j < QT_NAME_LENGTH; ++j) qtInstrument[i][j] = data[i * QT_NAME_LENGTH + j];
            }
            data = [aDecoder decodeBytesForKey:@"qtSynth" returnedLength:&length];
            for (i = 0; i < MAX_STAVES; ++i) {
                for (j = 0; j < QT_NAME_LENGTH; ++j) qtSynth[i][j] = data[i * QT_NAME_LENGTH + j];
            }

            NSMutableArray *tempArray11 = [aDecoder decodeObjectForKey:@"soundMessageData"];
            enum1 = [tempArray11 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < MAX_STAVES ) {
                soundMessageData[counter++] = [number intValue];
            }
            [tempArray11 removeAllObjects];

            NSMutableArray *tempArray12 = [aDecoder decodeObjectForKey:@"networkChannel"];
            enum1 = [tempArray12 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < MAX_STAVES ) {
                networkChannel[counter++] = [number intValue];
            }
            [tempArray12 removeAllObjects];
            
            NSMutableArray *tempArray13 = [aDecoder decodeObjectForKey:@"ipAddress"];
            enum1 = [tempArray13 objectEnumerator];
            counter = 0;
            while ((theString = [enum1 nextObject]) && counter < NUM_NETWORK_CHANNELS ) {
                 ipAddress[counter++] = theString;
            }
            [tempArray13 removeAllObjects];

            NSMutableArray *tempArray14 = [aDecoder decodeObjectForKey:@"ipPort"];
            enum1 = [tempArray14 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < NUM_NETWORK_CHANNELS ) {
                ipPort[counter++] = [number intValue];
            }
            [tempArray14 removeAllObjects];

            NSMutableArray *tempArray15 = [aDecoder decodeObjectForKey:@"dlsBanks"];
            enum1 = [tempArray15 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < MAX_STAVES ) {
                dlsBanks[counter++] = [number intValue];
            }
            [tempArray15 removeAllObjects];
        }
        else {
            NSMutableArray *tempArray10 = [aDecoder decodeObjectForKey:@"midiVolume"];
            enum1 = [tempArray10 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < NEW_MAX_STAVES ) {
                midiVolume[counter++] = [number intValue];
            }
            [tempArray10 removeAllObjects];
            
            data = [aDecoder decodeBytesForKey:@"qtInstrument" returnedLength:&length];
            for (i = 0; i < NEW_MAX_STAVES; ++i) {
                for (j = 0; j < QT_NAME_LENGTH; ++j) qtInstrument[i][j] = data[i * QT_NAME_LENGTH + j];
            }
            data = [aDecoder decodeBytesForKey:@"qtSynth" returnedLength:&length];
            for (i = 0; i < NEW_MAX_STAVES; ++i) {
                for (j = 0; j < QT_NAME_LENGTH; ++j) qtSynth[i][j] = data[i * QT_NAME_LENGTH + j];
            }
            
            NSMutableArray *tempArray11 = [aDecoder decodeObjectForKey:@"soundMessageData"];
            enum1 = [tempArray11 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < NEW_MAX_STAVES ) {
                soundMessageData[counter++] = [number intValue];
            }
            [tempArray11 removeAllObjects];
            
            NSMutableArray *tempArray12 = [aDecoder decodeObjectForKey:@"networkChannel"];
            enum1 = [tempArray12 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < NEW_MAX_STAVES ) {
                networkChannel[counter++] = [number intValue];
            }
            [tempArray12 removeAllObjects];
            
            NSMutableArray *tempArray13 = [aDecoder decodeObjectForKey:@"ipAddress"];
            enum1 = [tempArray13 objectEnumerator];
            counter = 0;
            NSString *theString;
            while ((theString = [enum1 nextObject]) && counter < NUM_NETWORK_CHANNELS ) {
                 ipAddress[counter++] = theString;
            }
            [tempArray13 removeAllObjects];
            
            NSMutableArray *tempArray14 = [aDecoder decodeObjectForKey:@"ipPort"];
            enum1 = [tempArray14 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < NUM_NETWORK_CHANNELS ) {
                ipPort[counter++] = [number intValue];
            }
            [tempArray14 removeAllObjects];
            
            NSMutableArray *tempArray15 = [aDecoder decodeObjectForKey:@"dlsBanks"];
            enum1 = [tempArray15 objectEnumerator];
            counter = 0;
            while ((number = [enum1 nextObject]) && counter < NEW_MAX_STAVES ) {
                dlsBanks[counter++] = [number intValue];
            }
            [tempArray15 removeAllObjects];
            
        }
		NSMutableArray *tempArray16 = [aDecoder decodeObjectForKey:@"perfControl"];
		enum1 = [tempArray16 objectEnumerator];
		counter = 0;
		while ((number = [enum1 nextObject]) && counter < NUM_PERFORMANCE_FIELDS ) {
			perfControl[counter++] = [number intValue];
		}
		[tempArray16 removeAllObjects];
	 
		perfMapOn = [aDecoder decodeBoolForKey:@"perfMapOn"];

		NSMutableArray *tempArray17 = [aDecoder decodeObjectForKey:@"tempoControl"];
		enum1 = [tempArray17 objectEnumerator];
		counter = 0;
		while ((number = [enum1 nextObject]) && counter < NEW_NUM_TEMPO_FIELDS ) {
			tempoControl[counter++] = [number floatValue];
		}
		[tempArray17 removeAllObjects];

		NSMutableArray *tempArray18 = [aDecoder decodeObjectForKey:@"tempoMap"];
		enum1 = [tempArray18 objectEnumerator];
		counter = 0;
		while ((number = [enum1 nextObject]) && counter < MAX_TEMPO_LIST3 ) {
			tempoMap[counter++] = [number intValue];
		}
		[tempArray18 removeAllObjects];

		tempoMapOn = [aDecoder decodeBoolForKey:@"tempoMapOn"];
		hasSystemDividers = [aDecoder decodeBoolForKey:@"hasSystemDividers"];

		cBlockEncodeNum = [aDecoder decodeIntForKey:@"cBlockEncodeNum"];
		cBlockEncodeDenom = [aDecoder decodeIntForKey:@"cBlockEncodeDenom"];
		measureNumberCode = [aDecoder decodeIntForKey:@"measureNumberCode"];
		measureAbove1 = [aDecoder decodeIntForKey:@"measureAbove1"];
		measureAbove2 = [aDecoder decodeIntForKey:@"measureAbove2"];
		measureHOffset = [aDecoder decodeIntForKey:@"measureHOffset"];
		cCustomBlockExtra.indentFirstSystem = [aDecoder decodeBoolForKey:@"cCustomBlockExtra.indentFirstSystem"];
		cCustomBlockExtra.useAbbreviatedLabels = [aDecoder decodeBoolForKey:@"cCustomBlockExtra.useAbbreviatedLabels"];
		
        if ([CONTROLLER readVersion] < 330) {
            data = [aDecoder decodeBytesForKey:@"cCustomBlockExtra.thirdLabels" returnedLength:&length];
            for (i = 0; i < MAX_STAVES; ++i) {
                for (j = 0; j < STAFF_LABEL_SIZE; ++j) cCustomBlockExtra.thirdLabels[i][j] = data[i * STAFF_LABEL_SIZE + j];
            }
            data = [aDecoder decodeBytesForKey:@"cCustomBlockExtra.fourthLabels" returnedLength:&length];
            for (i = 0; i < MAX_STAVES; ++i) {
                for (j = 0; j < STAFF_LABEL_SIZE; ++j) cCustomBlockExtra.fourthLabels[i][j] = data[i * STAFF_LABEL_SIZE + j];
            }
        }
        else {
            
            data = [aDecoder decodeBytesForKey:@"cCustomBlockExtra.thirdLabels" returnedLength:&length];
            for (i = 0; i < NEW_MAX_STAVES; ++i) {
                for (j = 0; j < STAFF_LABEL_SIZE; ++j) cCustomBlockExtra.thirdLabels[i][j] = data[i * STAFF_LABEL_SIZE + j];
            }
            data = [aDecoder decodeBytesForKey:@"cCustomBlockExtra.fourthLabels" returnedLength:&length];
            for (i = 0; i < NEW_MAX_STAVES; ++i) {
                for (j = 0; j < STAFF_LABEL_SIZE; ++j) cCustomBlockExtra.fourthLabels[i][j] = data[i * STAFF_LABEL_SIZE + j];
            }
       }

		NSString *name3 = [aDecoder decodeObjectForKey:@"setupFont.fontName"];
		pSize = [aDecoder decodeFloatForKey:@"setupFont.pointSize"]; // WAS IOS_MULT
		setupFont = [NSFont fontWithName:name3 size:pSize];
		if (!setupFont) setupFont = [CONTROLLER staffFont];

		
		mM = [aDecoder decodeObjectForKey:@"mM"];
		staffDataList = [aDecoder decodeObjectForKey:@"staffDataList"];
		pageViewList = [aDecoder decodeObjectForKey:@"pageViewList"];
		pageList = [aDecoder decodeObjectForKey:@"pageList"];
		headerList = [aDecoder decodeObjectForKey:@"headerList"];
		if ([CONTROLLER readVersion] > 192) {
			windowFrame.origin.x = [aDecoder decodeFloatForKey:@"windowFrame.x"]; // WAS IOS_MULT
			windowFrame.origin.y = [aDecoder decodeFloatForKey:@"windowFrame.y"]; // WAS IOS_MULT
			windowFrame.size.width = [aDecoder decodeFloatForKey:@"windowFrame.w"]; // WAS IOS_MULT
			windowFrame.size.height = [aDecoder decodeFloatForKey:@"windowFrame.h"]; // WAS IOS_MULT
			
		}
		else windowFrame = NSMakeRect(0.0,0.0,0.0,0.0);
		
        if ([CONTROLLER readVersion] < 244) soundFontName =  @"Quicktime Music Synthesizer";
		else soundFontName = [aDecoder decodeObjectForKey:@"soundFontName"];
		
		if ([CONTROLLER readVersion] < 245) [self initRemotePaths];
		else {
			NSMutableArray *tempArray19 = [aDecoder decodeObjectForKey:@"remotePath"];
			enum1 = [tempArray19 objectEnumerator];
			counter = 0;
			while ((theString = [enum1 nextObject]) && counter < NUM_NETWORK_CHANNELS ) {
				remotePath[counter++] = theString;
			}
			[tempArray19 removeAllObjects];
		}

		if ([CONTROLLER readVersion] < 247) isNoteWriterScore = NO;
		else  isNoteWriterScore = [aDecoder decodeBoolForKey:@"isNoteWriterScore"];
		
		if ([CONTROLLER readVersion] < 257) [self updateSoundMessageData];
		if ([CONTROLLER readVersion]< 289) [self updateSoundMessageData2];
		
		if ([CONTROLLER readVersion] < 258) { 
			[self setSoundFont:soundFontName inModule:0];
		} 
		else soundFontArray = [aDecoder decodeObjectForKey:@"soundFontArray"];
		
		if ([CONTROLLER readVersion] < 260) metronomeOn = NO;
		else metronomeOn = [aDecoder decodeBoolForKey:@"metronomeOn"];
		[metronomeOutlet setState:metronomeOn];
		
		if (([CONTROLLER readVersion]) < 262) {
			// since the customKeySignatures will already have been initialized
		}
		else {
			customKeySig1 = [aDecoder decodeObjectForKey:@"customKeySig1"];
			customKeySig2 = [aDecoder decodeObjectForKey:@"customKeySig2"] ;
		}
		if (([CONTROLLER readVersion]) >= 272) {
			gfwdData.dataCount = [aDecoder decodeIntForKey:@"gfwdData.dataCount"];
			gfwdData.nameList = [aDecoder decodeObjectForKey:@"gfwdData.nameList"];
			gfwdData.codeList = [aDecoder decodeObjectForKey:@"gfwdData.codeList"];
			gfwdData.typeList = [aDecoder decodeObjectForKey:@"gfwdData.typeList"];
		 }	
		else if (([CONTROLLER readVersion]) >= 270) {
			gfwdData.dataCount = [aDecoder decodeIntForKey:@"gfwdData.dataCount"];
			gfwdData.nameList = [aDecoder decodeObjectForKey:@"gfwdData.nameList"];
			gfwdData.codeList = [aDecoder decodeObjectForKey:@"gfwdData.codeList"];
			gfwdData.typeList = [[NSMutableArray alloc] initWithCapacity:4];
			for (i = 0; i < [gfwdData.codeList count]; ++i ) {
				[gfwdData.typeList addObject:[NSNumber numberWithInt:0]];
			}
		}
		if (([CONTROLLER readVersion]) < 274) {
			spatialScore = NO;
			measureNumberFormat = REGULAR_MEASURENUMBERS;
		}
		else {
			spatialScore = [aDecoder decodeBoolForKey:@"spatialScore"]; 
			measureNumberFormat = [aDecoder decodeIntForKey:@"measureNumberFormat"]; 
		}
		if (([CONTROLLER readVersion]) < 282) {
			[mainStrings removeAllObjects];
			[secondStrings removeAllObjects];
			[mainAbbrevStrings removeAllObjects];
			[secondAbbrevStrings removeAllObjects];		
            for (i = 0; i < NEW_MAX_STAVES; ++i) {
                //                  [mainStrings addObject:[NSString stringWithUTF8String:(char *)(cCustomBlock.firstLabels[i])]];
                //                  [mainAbbrevStrings addObject:[NSString stringWithUTF8String:(char *)(cCustomBlockExtra.thirdLabels[i])]];
                [mainStrings addObject:[NSString stringWithFormat:@"%s", (char *)(cCustomBlock.firstLabels[i])]];
                [mainAbbrevStrings addObject:[NSString stringWithFormat:@"%s", (char *)(cCustomBlockExtra.thirdLabels[i])]];
            }
            for (i = 0; i < NEW_MAX_STAVES - 1; ++i) {
                [secondStrings addObject:[NSString stringWithFormat:@"%s", (char *)(cCustomBlock.secondLabels[i])]];
                [secondAbbrevStrings addObject:[NSString stringWithFormat:@"%s", (char *)(cCustomBlockExtra.fourthLabels[i])]];
                //                   [secondStrings addObject:[NSString stringWithUTF8String:(char *)(cCustomBlock.secondLabels[i])]];
                //                   [secondAbbrevStrings addObject:[NSString stringWithUTF8String:(char *)(cCustomBlockExtra.fourthLabels[i])]];
            }
		}
		else {
			mainStrings = [aDecoder decodeObjectForKey:@"mainStrings"];
			secondStrings = [aDecoder decodeObjectForKey:@"secondStrings"];
			mainAbbrevStrings = [aDecoder decodeObjectForKey:@"mainAbbrevStrings"];
			secondAbbrevStrings = [aDecoder decodeObjectForKey:@"secondAbbrevStrings"];
			if ([CONTROLLER readVersion] < 330) {
				for (i = 0; i < 40; ++i) {  // add some blank strings...
					[mainStrings addObject:@""];
					[secondStrings addObject:@""];
					[mainAbbrevStrings addObject:@""];
					[mainAbbrevStrings addObject:@""];
				}
             }
		}
		if (([CONTROLLER readVersion]) < 285) {
			// since the customStaves will already have been initialized
		}
		else {
			customStaff1 = [aDecoder decodeObjectForKey:@"customStaff1"];
			customStaff2 = [aDecoder decodeObjectForKey:@"customStaff2"];
			customStaff3 = [aDecoder decodeObjectForKey:@"customStaff3"];
			customStaff4 = [aDecoder decodeObjectForKey:@"customStaff4"];
		}
		if (([CONTROLLER readVersion]) < 289) { }
		else pageScale = [aDecoder decodeFloatForKey:@"pageScale"]; 
		
		if (([CONTROLLER readVersion]) < 291) [self initTempoNoteMap];
		else {
			NSMutableArray *tempArray21 = [aDecoder decodeObjectForKey:@"tempoNoteMap"];
			enum1 = [tempArray21 objectEnumerator];
			counter = 0;
			while ((number = [enum1 nextObject]) && counter < MAX_TEMPO_LIST3 ) {
				tempoNoteMap[counter++] = [number intValue];
			}
			[tempArray21 removeAllObjects];
		}
		if ([CONTROLLER readVersion] < 297) {
			autoCautionaryTimeSig = NO;
			autoCautionaryKeySig = NO;
		}
		else {
			autoCautionaryTimeSig = [aDecoder decodeBoolForKey:@"autoCautionaryTimeSig"];
			autoCautionaryKeySig = [aDecoder decodeBoolForKey:@"autoCautionaryKeySig"];
			
		}
		
		if ([CONTROLLER readVersion] < 299) {
			for (i = 0; i < NEW_MAX_STAFF_SPACING; ++i) cCustomStaffSpacing[i] = cBlock.staffSpacing;
		}
		else {
			if ([CONTROLLER readVersion] < 330) {
				NSMutableArray *tempArray22 = [aDecoder decodeObjectForKey:@"cCustomStaffSpacing"];
				enum1 = [tempArray22 objectEnumerator];
				counter = 0;
				while ((number = [enum1 nextObject]) && counter < MAX_STAFF_SPACING ) {
					cCustomStaffSpacing[counter++] = [number floatValue];
				}
				[tempArray22 removeAllObjects];
			}
			else {
				NSMutableArray *tempArray22 = [aDecoder decodeObjectForKey:@"cCustomStaffSpacing"];
				enum1 = [tempArray22 objectEnumerator];
				counter = 0;
				while ((number = [enum1 nextObject]) && counter < NEW_MAX_STAFF_SPACING ) {
					cCustomStaffSpacing[counter++] = [number floatValue];
				}
				[tempArray22 removeAllObjects];
			}
		}
		CustomNoteHead *cHead;
        if ([CONTROLLER readVersion] < 351) {
            for (i = 0; i < NUM_CUSTOM_HEADS; ++i) {
                cHead = [aDecoder decodeObjectForKey:[NSString stringWithFormat:@"cHead%d", i + 1]];
                if (cHead) scoreHeads[i] = cHead;
            }
        }
        else {
            for (i = 0; i < NEW_NUM_CUSTOM_HEADS; ++i) {
                cHead = [aDecoder decodeObjectForKey:[NSString stringWithFormat:@"cHead%d", i + 1]];
                if (cHead) scoreHeads[i] = cHead;
            }
         }
		if ([CONTROLLER readVersion] < 309) showsFirstMeasure = NO;
		else showsFirstMeasure = [aDecoder decodeBoolForKey:@"showsFirstMeasure"];
		if ([CONTROLLER readVersion] >= 310) {
			scoreName = [aDecoder decodeObjectForKey:@"scoreName"];
		}
		if ([CONTROLLER readVersion] < 334) {
			autoPage = YES;
			crescLock = NO;
			beamLock = NO;
		}
		else {
			autoPage= [aDecoder decodeBoolForKey:@"autoPage"];
			crescLock = [aDecoder decodeBoolForKey:@"crescLock"];
			beamLock = [aDecoder decodeBoolForKey:@"beamLock"];
		}
        if ([CONTROLLER readVersion] < 340) quickScoreData = nil;
		else {
			quickScoreData = [aDecoder decodeObjectForKey:@"quickScoreData"];
		}

	}
	else {
		[aDecoder decodeValueOfObjCType:"i" at:&version];
		[CONTROLLER setReadVersion:version];
	#ifdef DEBUG_NA
		NSLog(@"READING VERSION %d\n", version);
	#endif
		if (version < 150) return nil;
 		[CONTROLLER showLoading:version];
		scoreViewRect = [aDecoder decodeRect];
        self = [super initWithFrame:scoreViewRect];
        [self initVars];
        [self setScoreFrame:scoreViewRect];
		printInfo = [aDecoder decodeObject];
			pageNumberFont = [aDecoder decodeObject];
			measureNumberFont = [aDecoder decodeObject];
			[aDecoder decodeValuesOfObjCTypes:"ffff", &labelOffset,
				&currentImageSize, &verseLeading, &tempo];
			[aDecoder decodeValuesOfObjCTypes:"iiiiiiiiiii", &cVerse,
				&voicesPerStaff, &globalStaffCounter, &measureNumberType,
				&measureNumberEvery, &measureNumberPosition, &measureNumberStyle,
				&measureNumberDistance, &startMeasureNumber, &startPageNumber,
				&masterID];
			[aDecoder decodeValuesOfObjCTypes:"cccccc", &measureNumberAbove,
				&measureNumberBelow, &cacheing,
				&autoBeamOn, &autoAdjust, &shouldDrawButtons];
			[aDecoder decodeValueOfObjCType:"{iiiiiiiifffffffff@@}" at:&cBlock];
            if ([CONTROLLER readVersion] < 330) {
                [aDecoder decodeValueOfObjCType:"{cc[800c][800c][40i][40i][80i][80i]}" at:&cCustomBlock];
                [aDecoder decodeArrayOfObjCType:"i" count:MAX_STAVES at:&midiChannels];
                [aDecoder decodeArrayOfObjCType:"i" count:MAX_STAVES at:&midiTranspose];
                [aDecoder decodeArrayOfObjCType:"i" count:MAX_STAVES at:&midiPatches];
                if ([CONTROLLER readVersion] < 202) [self initMidiBanks];
                else [aDecoder decodeArrayOfObjCType:"i" count:MAX_STAVES at:&midiBanks];
                if ([CONTROLLER readVersion] < 203) [self initMidiPan];
                else [aDecoder decodeArrayOfObjCType:"i" count:MAX_STAVES at:&midiPan];
                if ([CONTROLLER readVersion] < 203) [self initPercussionMap];
                else [aDecoder decodeValueOfObjCType:"{iiiii[13i]}" at:&percMap];
                if ([CONTROLLER readVersion] < 208) {
                    [self initMidiVolume];
                    [self initMidiNames];
                }
                else {
                    [aDecoder decodeArrayOfObjCType:"i" count:MAX_STAVES at:&midiVolume];
                    [aDecoder decodeArrayOfObjCType:"c" count:MAX_STAVES*QT_NAME_LENGTH at:&qtInstrument];
                    [aDecoder decodeArrayOfObjCType:"c" count:MAX_STAVES*QT_NAME_LENGTH at:&qtSynth];
                }
                if ([CONTROLLER readVersion] < 209) [self initSoundMessage];
                else [aDecoder decodeArrayOfObjCType:"i" count:MAX_STAVES at:&soundMessageData];
                if ([CONTROLLER readVersion] < 214) [self initNetwork];
                else {
                    [aDecoder decodeArrayOfObjCType:"i" count:MAX_STAVES at:&networkChannel];
                    [aDecoder decodeArrayOfObjCType:"@" count:NUM_NETWORK_CHANNELS at:&ipAddress];
                    [aDecoder decodeArrayOfObjCType:"i" count:NUM_NETWORK_CHANNELS at:&ipPort];
                }
                if ([CONTROLLER readVersion] < 286) [self initDLSBanks];
                else [aDecoder decodeArrayOfObjCType:"i" count:MAX_STAVES at:&dlsBanks];
            }
            else {  // NEW 80 STAFF FORMAT
                [aDecoder decodeValueOfObjCType:"{cc[1600c][1600c][80i][80i][160i][160i]}" at:&cCustomBlock];
                [aDecoder decodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&midiChannels];
                [aDecoder decodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&midiTranspose];
                [aDecoder decodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&midiPatches];
                if ([CONTROLLER readVersion] < 202) [self initMidiBanks];
                else [aDecoder decodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&midiBanks];
                if ([CONTROLLER readVersion] < 203) [self initMidiPan];
                else [aDecoder decodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&midiPan];
                if ([CONTROLLER readVersion] < 203) [self initPercussionMap];
                else [aDecoder decodeValueOfObjCType:"{iiiii[13i]}" at:&percMap];
                if ([CONTROLLER readVersion] < 208) {
                    [self initMidiVolume];
                    [self initMidiNames];
                }
                else {
                    [aDecoder decodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&midiVolume];
                    [aDecoder decodeArrayOfObjCType:"c" count:NEW_MAX_STAVES*QT_NAME_LENGTH at:&qtInstrument];
                    [aDecoder decodeArrayOfObjCType:"c" count:NEW_MAX_STAVES*QT_NAME_LENGTH at:&qtSynth];
                }
                if ([CONTROLLER readVersion] < 209) [self initSoundMessage];
                else [aDecoder decodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&soundMessageData];
                if ([CONTROLLER readVersion] < 214) [self initNetwork];
                else {
                    [aDecoder decodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&networkChannel];
                    [aDecoder decodeArrayOfObjCType:"@" count:NUM_NETWORK_CHANNELS at:&ipAddress];
                    [aDecoder decodeArrayOfObjCType:"i" count:NUM_NETWORK_CHANNELS at:&ipPort];
                }
                if ([CONTROLLER readVersion] < 286) [self initDLSBanks];
                else [aDecoder decodeArrayOfObjCType:"i" count:NEW_MAX_STAVES at:&dlsBanks];
            }
			if ([CONTROLLER readVersion] < 211) {
				[aDecoder decodeArrayOfObjCType:"i" count:OLD_NUM_PERFORMANCE_FIELDS at:&perfControl];
				[self extendPerformanceData];
			}
			else [aDecoder decodeArrayOfObjCType:"i" count:NUM_PERFORMANCE_FIELDS at:&perfControl];
			[aDecoder decodeValueOfObjCType:"c" at:&perfMapOn];
			if ([CONTROLLER readVersion] < 200) {
				[aDecoder decodeArrayOfObjCType:"f" count:OLD_NUM_TEMPO_FIELDS at:&tempoControl];
				[self initExtendedTempoControl];
			}
			else if ([CONTROLLER readVersion] < 265) {
				[aDecoder decodeArrayOfObjCType:"f" count:NUM_TEMPO_FIELDS at:&tempoControl];
				[self initExtendedTempoControl2];
			}
			else [aDecoder decodeArrayOfObjCType:"f" count:NEW_NUM_TEMPO_FIELDS at:&tempoControl];
			
			if ([CONTROLLER readVersion] < 201) [self initTempoMap];
			else if ([CONTROLLER readVersion] < 265) {
				[aDecoder decodeArrayOfObjCType:"i" count:MAX_TEMPO_LIST at:&tempoMap];
				[self initExtendedTempoMap];
			}	
			else [aDecoder decodeArrayOfObjCType:"i" count:MAX_TEMPO_LIST3 at:&tempoMap];
			[aDecoder decodeValueOfObjCType:"c" at:&tempoMapOn];
			[aDecoder decodeValueOfObjCType:"c" at:&hasSystemDividers];
			if ([CONTROLLER readVersion] < 153) {
				cBlockEncodeNum = cBlock.numBeats;
				cBlockEncodeDenom = cBlock.typeBeats;
			}
			else [aDecoder decodeValuesOfObjCTypes:"ii", &cBlockEncodeNum, &cBlockEncodeDenom];
			if ([CONTROLLER readVersion] < 154) {
				measureNumberCode = (measureNumberAbove ? MNUM_ABOVECODE : MNUM_NONECODE);
				measureNumberCode += (measureNumberBelow ? MNUM_BELOWCODE : MNUM_NONECODE);
				measureAbove1 = 0;
				measureAbove2 = 0;
				measureHOffset = 0;
		   }
			else {
				[aDecoder decodeValuesOfObjCTypes:"iiii", &measureNumberCode, &measureAbove1, &measureAbove2, &measureHOffset];
			}
			if ([CONTROLLER readVersion] < 241) {
				[self initCustomBlockExtra];
			}
			else {
				if ([CONTROLLER readVersion] < 330) {
					[aDecoder decodeValueOfObjCType:"{cc[800c][800c]}" at:&cCustomBlockExtra];
				}
				else {
					[aDecoder decodeValueOfObjCType:"{cc[1600c][1600c]}" at:&cCustomBlockExtra];
				}
			}
			setupFont = [aDecoder decodeObject];
            mM = [aDecoder decodeObject];
			staffDataList = [aDecoder decodeObject];
			pageViewList = [aDecoder decodeObject];
			
			lyricList = [[NSMutableArray alloc] initWithCapacity:TEXT_LIST_SIZE];
			textList = [[NSMutableArray alloc] initWithCapacity:TEXT_LIST_SIZE];
		    titleList = [[NSMutableArray alloc] initWithCapacity:TEXT_LIST_SIZE];
			bpfList = [[NSMutableArray alloc] initWithCapacity:TEXT_LIST_SIZE];
			pageList = [aDecoder decodeObject];
			headerList = [aDecoder decodeObject];
		
        
			if ([CONTROLLER readVersion] > 192) {
				windowFrame = [aDecoder decodeRect];
			}
			else {
			   windowFrame = NSMakeRect(0.0,0.0,0.0,0.0);
			}
			if ([CONTROLLER readVersion] < 244) {
				soundFontName = @"Quicktime Music Synthesizer";
			}
			else soundFontName = [aDecoder decodeObject];
			if ([CONTROLLER readVersion] < 245) [self initRemotePaths];
			else {
				[aDecoder decodeArrayOfObjCType:"@" count:NUM_NETWORK_CHANNELS at:&remotePath];
			}
			
			if ([CONTROLLER readVersion] < 247) isNoteWriterScore = NO;
			else [aDecoder decodeValueOfObjCType:"c" at:&isNoteWriterScore];

			if ([CONTROLLER readVersion] < 257) [self updateSoundMessageData];
			if ([CONTROLLER readVersion] < 289) [self updateSoundMessageData2];

			if ([CONTROLLER readVersion] < 258) { 
				[self setSoundFont:soundFontName inModule:0];
			} 
			else soundFontArray = [aDecoder decodeObject];
			
			if ([CONTROLLER readVersion] < 260) metronomeOn = NO;
			else [aDecoder decodeValueOfObjCType:"c" at:&metronomeOn];
			[metronomeOutlet setState:metronomeOn];
			
			if (([CONTROLLER readVersion]) < 262) {
				// since the customKeySignatures will already have been initialized
			}
			else {
				customKeySig1 = [aDecoder decodeObject];
				customKeySig2 = [aDecoder decodeObject];
			}
			if (([CONTROLLER readVersion]) >= 272) {
				[aDecoder decodeValueOfObjCType:"{i@@@}" at:&gfwdData];
			}
			else if (([CONTROLLER readVersion]) >= 270) {
				[aDecoder decodeValueOfObjCType:"{i@@}" at:&gfwdData];
				gfwdData.typeList = [[NSMutableArray alloc] initWithCapacity:4];
				for (i = 0; i < [gfwdData.codeList count]; ++i ) {
					[gfwdData.typeList addObject:[NSNumber numberWithInt:0]];
				}
			}
			if (([CONTROLLER readVersion]) < 274) {
				spatialScore = NO;
				measureNumberFormat = REGULAR_MEASURENUMBERS;
			}
			else [aDecoder decodeValuesOfObjCTypes:"ci", &spatialScore, &measureNumberFormat];
            if (([CONTROLLER readVersion]) < 282) {
                [mainStrings removeAllObjects];
                [secondStrings removeAllObjects];
                [mainAbbrevStrings removeAllObjects];
                [secondAbbrevStrings removeAllObjects];
                for (i = 0; i < NEW_MAX_STAVES; ++i) {
//                    [mainStrings addObject:[NSString stringWithUTF8String:(char *)(cCustomBlock.firstLabels[i])]];
//                    [mainAbbrevStrings addObject:[NSString stringWithUTF8String:(char *)(cCustomBlockExtra.thirdLabels[i])]];
                    [mainStrings addObject:[NSString stringWithCharacters:(const unichar *)(cCustomBlock.firstLabels[i]) length:strlen((char *)(cCustomBlock.firstLabels[i]))]];
                    [mainAbbrevStrings addObject:[NSString stringWithCharacters:(const unichar *)(cCustomBlockExtra.thirdLabels[i]) length:strlen((char *)(cCustomBlockExtra.thirdLabels[i]))]];
}
                for (i = 0; i < NEW_MAX_STAVES - 1; ++i) {
//                    [secondStrings addObject:[NSString stringWithUTF8String:(char *)(cCustomBlock.secondLabels[i])]];
//                    [secondAbbrevStrings addObject:[NSString stringWithUTF8String:(char *)(cCustomBlockExtra.fourthLabels[i])]];
                    [secondStrings addObject:[NSString stringWithCharacters:(const unichar *)(cCustomBlock.secondLabels[i]) length:strlen((char *)(cCustomBlock.secondLabels[i]))]];
                    [secondAbbrevStrings addObject:[NSString stringWithCharacters:(const unichar *)(cCustomBlockExtra.fourthLabels[i]) length:strlen((char *)(cCustomBlockExtra.fourthLabels[i]))]];
                }
            }
            else {
                
                mainStrings = [aDecoder decodeObject];
                secondStrings = [aDecoder decodeObject];
                mainAbbrevStrings = [aDecoder decodeObject];
                secondAbbrevStrings = [aDecoder decodeObject];
                if ([CONTROLLER readVersion] < 330) {
                    for (i = 0; i < 40; ++i) {  // add some blank strings...
                        [mainStrings addObject:@""];
                        [secondStrings addObject:@""];
                        [mainAbbrevStrings addObject:@""];
                        [mainAbbrevStrings addObject:@""];
                    }
                }
            }
		if (([CONTROLLER readVersion]) < 285) {
			// since the customStaves will already have been initialized
		}
		else {
			customStaff1 = [aDecoder decodeObject];
			customStaff2 = [aDecoder decodeObject];
			customStaff3 = [aDecoder decodeObject];
			customStaff4 = [aDecoder decodeObject];
		}
		if (([CONTROLLER readVersion]) < 289) { }
		else [aDecoder decodeValueOfObjCType:"f" at:&pageScale];
		
		if (([CONTROLLER readVersion]) < 291) [self initTempoNoteMap];
		else [aDecoder decodeArrayOfObjCType:"i" count:MAX_TEMPO_LIST3 at:&tempoNoteMap];
		if ([CONTROLLER readVersion] < 297) {
			autoCautionaryTimeSig = NO;
			autoCautionaryKeySig = NO;
		}
		else [aDecoder decodeValuesOfObjCTypes:"cc", &autoCautionaryTimeSig, &autoCautionaryKeySig];
		
		if ([CONTROLLER readVersion] < 299) {
			for (i = 0; i < MAX_STAFF_SPACING; ++i) cCustomStaffSpacing[i] = cBlock.staffSpacing;
		}
		else {
			if ([CONTROLLER readVersion] < 330) {
				[aDecoder decodeArrayOfObjCType:"f" count:MAX_STAFF_SPACING at:&cCustomStaffSpacing];
			}
			else {
				[aDecoder decodeArrayOfObjCType:"f" count:NEW_MAX_STAFF_SPACING at:&cCustomStaffSpacing];
			}
        }
		if ([CONTROLLER readVersion] < 307) {}
		else if ([CONTROLLER readVersion] < 308 ){
			for (i = 0; i < 16; ++i) {
				scoreHeads[i] = [aDecoder decodeObject];
			}
		}
		else {
            if ([CONTROLLER readVersion] < 351) {
                for (i = 0; i < NUM_CUSTOM_HEADS; ++i) {
                     scoreHeads[i] = [aDecoder decodeObject];
                 }
            }
             else {
                for (i = 0; i < NEW_NUM_CUSTOM_HEADS; ++i) {
                        scoreHeads[i] = [aDecoder decodeObject];
                    }
              }
		}
		if ([CONTROLLER readVersion] < 309) showsFirstMeasure = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&showsFirstMeasure]; 
		if ([CONTROLLER readVersion] >= 310) {
			scoreName = [aDecoder decodeObject]; // save the scorename...
		}
		
		if ([CONTROLLER readVersion] < 334) {
			autoPage = YES;
			crescLock = NO;
			beamLock = NO;
		}
		else {
			[aDecoder decodeValuesOfObjCTypes:"ccc", &autoPage, &crescLock, &beamLock];
		}
        //  KAH QUICKSCOREDATA
		if ([CONTROLLER readVersion] < 340) quickScoreData = nil;
		else {
			quickScoreData = [aDecoder decodeObject];
		}
        //  KAH QUICKSCOREDATA
	}
	for (i = 0; i < NEW_MAX_STAVES; ++i) {
		if (soundMessageData[i] == QT_OUTCODE) soundMessageData[i] = DLS1_OUTCODE;
		if ([CONTROLLER readVersion] < 303 && soundMessageData[i] == OLD_NOTHING_OUTCODE) soundMessageData[i] = NOTHING_OUTCODE;
	}
	

	// QT_OU
// THIS IS FOR CLIPPING A DAMAGED SCORE....
// CLIP FROM THE LAST PAGE TO KEEP (index from 0)

//	[self clipScoreLastPageIs:15];
	
// THIS IS FOR CLIPPING A DAMAGED SCORE....
// CLIP FROM THE LAST PAGE TO KEEP (index from 0)
	
#ifdef DEBUG_NA
	NSLog (@"LINK OBJECTS\n");
#endif
	[self linkAllObjects];
#ifdef DEBUG_NA
	NSLog (@"LINK BUTTONS\n");
#endif
	[self linkAllButtons];
	[self removeTextFromView];
	[self setDirty:NO];
    
    [lockCrescButton setState:crescLock];
    [howardButton setState:beamLock];
    
	[[CONTROLLER activityText] setStringValue:@"File Loaded..."];
	[[CONTROLLER activityText] display]; 
#ifdef DEBUG_NA
	NSLog (@"DONE LOADING FILE...\n");
#endif

	return self;
}

/*******************************/
- (void)checkPageMeasures
{
	NSEnumerator *enum1 = [pageList objectEnumerator];
	Page *page;
	while ((page = [enum1 nextObject])) {
		[page checkMeasures];
	}
}
/*******************************/
- (void)syncToGFWDEditor
{
	[[CONTROLLER gfwdController] syncWithScore:gfwdData];
}
/*******************************/
- (void)syncFromGFWDEditor
{
	int i;
	GFWDController *gc = [controller gfwdController];
	gfwdData.dataCount = [gc dataCount];
	[gfwdData.nameList removeAllObjects];
	[gfwdData.codeList removeAllObjects];
	[gfwdData.typeList removeAllObjects];
	for (i = 0; i < gfwdData.dataCount; ++i) {
		[gfwdData.nameList addObject:[NSString stringWithString:[gc nameAt:i]]];
		[gfwdData.codeList addObject:[NSString stringWithString:[gc codeAt:i]]];
		[gfwdData.typeList addObject:[NSNumber numberWithInt:[gc typeAt:i]]];
	}
}

/*******************************/
- (void)clipScoreLastPageIs:(int)pNum
{
	int lMeasure = (int)[[mM measureInfoList] count] - 1;
	int fMeasure = (int)[[pageList objectAtIndex:pNum] lastMeasure] + 1;
	NSLog(@"deleting from %d to %d\n", fMeasure, lMeasure);
	[mM deleteMeasure:fMeasure through:lMeasure];
	NSLog(@"done deleting from %d to %d\n", fMeasure, lMeasure);
	while ([pageList count] > pNum + 1) {
		[pageList removeLastObject];
		[pageViewList removeLastObject];
	}
	NSLog(@"pageList is %ld\n", (unsigned long)[pageList count]);
}		
/*******************************/
- (void)initCustomBlockExtra
{
	register int i; 
	cCustomBlockExtra.indentFirstSystem = NO;
	cCustomBlockExtra.useAbbreviatedLabels = NO;
	for (i = 0; i < NEW_MAX_STAVES; i++) {
		cCustomBlockExtra.thirdLabels[i][0] = 0;
		cCustomBlockExtra.fourthLabels[i][0] = 0;
	}			
}
/*******************************/
- (void)changeFont:(id)sender
{
    [controller changeFont:sender];
}
/*******************************/
- (NSRect)clearEditList
{
    id image;
	int mNum;
	int prevNum = -1;
	PageView *pView = nil;
    NSRect allRects = NSMakeRect(0.0,0.0,0.0,0.0);
    NSMutableArray *eList = [controller editList];
    NSEnumerator *enum1 = [eList objectEnumerator];
	[controller clearWalkList];
    if (![eList count]) return allRects;
	if (multiPageDisplay) {
		while ((image = [enum1 nextObject])) {
			[image setIsSelected:NO];
			allRects = [image getExtendedEraseRect];
			mNum = [image measureNum];
			if (mNum != prevNum) {
				pView = [self findPageViewOfMeasure:mNum];
				prevNum = mNum;
			}
			[self doCache:allRects onPageView:pView];
		}
		[eList removeAllObjects];
	}
	else {
		image = [enum1 nextObject];
		[image setIsSelected:NO];
		allRects = [image getExtendedEraseRect];
		while ((image = [enum1 nextObject])) {
			[image setIsSelected:NO];
			allRects = NSUnionRect(allRects, [image getExtendedEraseRect]);
		}
		[eList removeAllObjects];
	}
    return allRects;
}
/*******************************/
- (void)clearEditListAndUpdate
{
    id image;
	int mNum;
	int prevNum = -1;
	PageView *pView = nil;
    NSRect allRects = NSMakeRect(0.0,0.0,0.0,0.0);
    NSMutableArray *eList = [controller editList];
    NSEnumerator *enum1 = [eList objectEnumerator];
	[controller clearWalkList];
    if (![eList count]) return;
	if (multiPageDisplay) {
		while ((image = [enum1 nextObject])) {
			[image setIsSelected:NO];
			allRects = [image getExtendedEraseRect];
			mNum = [image measureNum];
			if (mNum != prevNum) {
				pView = [self findPageViewOfMeasure:mNum];
				prevNum = mNum;
			}
			[self doCache:allRects onPageView:pView];
		}
		[eList removeAllObjects];
	}
	else {
		image = [enum1 nextObject];
		[image setIsSelected:NO];
		allRects = [image getExtendedEraseRect];
		while ((image = [enum1 nextObject])) {
			[image setIsSelected:NO];
			allRects = NSUnionRect(allRects, [image getExtendedEraseRect]);
		}
		[eList removeAllObjects];
		[self doCache:allRects];
	}
}
/*******************************/
- (void)reflectScrolledClipView:(NSClipView *)aClipView
{
	PageView *page;
	float newRight, newLeft;
	NSRect visibleRect;
//	NSRect frame;
    [super reflectScrolledClipView:aClipView];
	if (multiPageDisplay && !dragOverview) {
		page = [self cPageView];
		visibleRect = [self documentVisibleRect];
		newRight = [page multiPageStartX] + docRect.size.width;
		newLeft = [page multiPageStartX];
		if (NSMinX(visibleRect) > newRight) {
			[self multiPageSlideNoDisplay:UP];
		}
		else if (NSMaxX(visibleRect) < newLeft) {
			[self multiPageSlideNoDisplay:DOWN];
		}
	}
	[self checkGFWDInScroll];
    [controller doOverview];
}
/***************************/
static int flashMeasure = NO_FLASH;
static int prevFlashMeasure = NO_FLASH;
static int flashBeat = NO_FLASH;
static int prevFlashBeat = NO_FLASH;
static float flashSubBeat = NO_FLASH;
static float prevFlashSubBeat = NO_FLASH;
/***************************/
- (void)stopFlashMeasure;
{
    int flashType = [[controller getPreferences] flashType];    
    if (flashType == FLASH_MEAS) {
        [self flashMeasure:NO_FLASH];
        prevFlashMeasure = NO_FLASH;
		flashMeasure = NO_FLASH;
    }
    else if (flashType == FLASH_BEAT) {
		[self flashBeat:NO_FLASH];
        prevFlashBeat = NO_FLASH;
		flashBeat = NO_FLASH;
    }
    else if (flashType == FLASH_SUBBEAT) {
		[self flashSubBeat:NO_FLASH];
        prevFlashSubBeat = NO_FLASH;
		flashSubBeat = NO_FLASH;
    }
//	[[self window] flushWindow];
	[self doCache:pageRect];
}
/***************************/
#define SOME_WIDTH 24.0
#define SCROLLRECTWIDTH 200.0
#define SOME_HEIGHT 48.0
/***************************/
- (void)checkPlaybackScrollMulti:(NSRect)theRect onPage:(int)pNum
{
    NSRect visibleRect = [self documentVisibleRect];
    float pageStart = [[pageViewList objectAtIndex:pNum] multiPageStartX];
    theRect.origin.x += pageStart;
    float vHeight = visibleRect.size.height;
    float rHeight = theRect.size.height;
    NSRect pRect = NSMakeRect(pageStart, 0, docRect.size.width,  docRect.size.height);
    if (vHeight < rHeight) {
        theRect.origin.y = NSMaxY(theRect) - SOME_HEIGHT;
        theRect.size.height = SOME_HEIGHT * 1.5;
    }
    if ([[controller getPreferences] inPerformanceMode]) {
        if (visibleRect.size.width > pRect.size.width) {
            if (NSMinX(pRect) != NSMinX(visibleRect)) {
                [[self documentView] scrollRectToVisible:pRect];
                return;
            }
        }
    }
    if (theRect.origin.x > NSMaxX(visibleRect)) {
        theRect.origin.x = NSMaxX(pRect) - visibleRect.size.width;
        theRect.size.width = visibleRect.size.width;
        [[self documentView] scrollRectToVisible:theRect];
    }
    else if (theRect.origin.x < NSMinX(visibleRect)) {
        theRect.origin.x = NSMinX(pRect);
        theRect.size.width = visibleRect.size.width;
        [[self documentView] scrollRectToVisible:theRect];	
        
    }
    else if (theRect.origin.y < NSMinY(visibleRect)  || NSMaxY(theRect) > NSMaxY(visibleRect)) {
        [[self documentView] scrollRectToVisible:theRect];	
    }
}
    
/***************************/
- (void)checkPlaybackScroll:(NSRect)theRect
{
	NSRect visibleRect = [self documentVisibleRect];
	float vHeight = visibleRect.size.height;
	float rHeight = theRect.size.height;
	if (vHeight < rHeight) {
		theRect.origin.y = NSMaxY(theRect) - SOME_HEIGHT;
		theRect.size.height = SOME_HEIGHT * 1.5;
	}
	if (theRect.origin.x > NSMaxX(visibleRect)) {
		theRect.origin.x += SCROLLRECTWIDTH;
		[[self documentView] scrollRectToVisible:theRect];	
	}
	else if (theRect.origin.y < NSMinY(visibleRect)) {
		[[self documentView] scrollRectToVisible:theRect];	
	}	
}
/***************************/
- (void)resetAllPageCursors
{
	NSEnumerator *enum1 = [pageViewList objectEnumerator];
	id pageView;
	while ((pageView = [enum1 nextObject])) [pageView resetCursorRect];
	[[pageViewList objectAtIndex:0] setFlashType:[[controller getPreferences] flashType]];

}
/***************************/
/***************************/
/***************************/
- (void)beforePlayback
{
    wasShowingButtons = shouldDrawButtons;
    if ([[controller getPreferences] inPerformanceMode]) shouldDrawButtons = NO;
    [self flushCache];
}
/***************************/
- (void)afterPlayback
{
    if ([[controller getPreferences] inPerformanceMode]) shouldDrawButtons = wasShowingButtons;
    [self flushCache];
}
/***************************/
/***************************/
/***************************/
/*******************************/

/***************************/
- (void)flashSubBeat:(float)combo
{
	int mNum;  
	float beat;
    NSRect mRect;
	int pNum;
    Page *thePage;
    int flashType = [[controller getPreferences] flashType];
	flashSubBeat = combo;
	if (flashType == FLASH_SUBBEAT) {
		mNum = (int)(flashSubBeat / FLASH_MULT);
		beat = fmod(flashSubBeat, FLASH_MULT);
		if (flashSubBeat == NO_FLASH) return;
		if (multiPageDisplay) {
			thePage = [self findPageOfMeasure:mNum];
			mRect = [[self spineFromMeasure:mNum onPage:thePage] subBeatArea:beat];
			pNum = [thePage pageNumber];
            float bMult = [[mInfoList objectAtIndex:mNum] beatMultiplier];
			[self checkPlaybackScrollMulti:mRect onPage:pNum];
            [[pageViewList objectAtIndex:pNum] drawFlashOnly:mRect :playbackTempo :bMult];
		}
		else {
			thePage = CPAGE;
			if ([self findPageOfMeasure:mNum] == thePage) {
				mRect = [[self spineFromMeasure:mNum onPage:thePage] subBeatArea:beat];
				[self checkPlaybackScroll:mRect];
                float bMult = [[mInfoList objectAtIndex:mNum] beatMultiplier];
                [[self cPageView] drawFlashOnly:mRect :playbackTempo :bMult];
			}
		}
	}
}
/***************************/
- (void)flashBeat:(int)combo
{
    int mNum, beat, prevMNum, prevBeat;
    MSpine *spine;
    NSRect mRect, mRect2; 
	int pNum, pNum2;  
    Page *thePage = CPAGE;
    int flashType = [[controller getPreferences] flashType];
    flashBeat = combo;
    mNum = flashBeat / FLASH_MULT;
    beat = flashBeat % FLASH_MULT;
    prevMNum = prevFlashBeat / FLASH_MULT;
    prevBeat = prevFlashBeat % FLASH_MULT;
    if (flashBeat == NO_FLASH && prevFlashBeat == NO_FLASH) return;
    if (multiPageDisplay) {
        if (flashType == FLASH_BEAT) {
            if (prevFlashBeat == NO_FLASH) {
                if (mNum != NO_FLASH) {
                    mRect = [[self spineFromMeasure:mNum] beatArea:beat];
                    pNum = [[self findPageOfMeasure:mNum] pageNumber];
                    [self doCache:mRect onPage:pNum];
                }
            }
            else {
 //             spine = [self spineFromMeasure:prevMNum onPage:thePage];
				spine = [self spineFromMeasure:prevMNum];
                mRect = [spine beatArea:prevBeat];
                pNum = [[self findPageOfMeasure:prevMNum] pageNumber];
                if (flashBeat == NO_FLASH) [self doCache:mRect onPage:pNum];
                else {
                    if (flashBeat != NO_FLASH) { 
                        if (prevMNum == mNum) {
                            mRect2 = [spine beatArea:beat];
                            [self doCache:NSUnionRect(mRect, mRect2) onPage:pNum];
                        }
                        else {
                            mRect2 = [[self spineFromMeasure:mNum] beatArea:beat];
                            pNum2 = [[self findPageOfMeasure:mNum] pageNumber];
                            if (pNum == pNum2) [self doCache:NSUnionRect(mRect, mRect2) onPage:pNum];
                            else {
                                [self doCache:mRect onPage:pNum];
                                [self doCache:mRect2 onPage:pNum2];						
                            }
                        }
                    }
                }
            }
        }
    }
    else {
        if (flashType == FLASH_BEAT) {
            if (prevFlashBeat == NO_FLASH || prevMNum > [thePage lastMeasure] || 
                prevMNum < [thePage firstMeasure]) {
                if (flashBeat != NO_FLASH) {
                    mRect = [[self spineFromMeasure:mNum] beatArea:beat];
					[self doCache:mRect];
                }
            }
            else {
                if (prevFlashBeat != NO_FLASH) {
//                    spine = [self spineFromMeasure:prevMNum onPage:thePage];
					spine = [self spineFromMeasure:prevMNum];
                   mRect = [spine beatArea:prevBeat];
                    if (flashBeat == NO_FLASH) {
						[self doCache:mRect];
					}
                    else {
                        if (prevMNum == mNum) mRect2 = [spine beatArea:beat];
                        else mRect2 = [[self spineFromMeasure:mNum] beatArea:beat];
						[self doCache:mRect];
//						[[self window] flushWindow];
 						[self doCache:mRect2];
                   }
                }
            }
        }
    }
    prevFlashBeat = flashBeat;
}
/***************************/
- (void)flashMeasure:(int)mNum
{
    NSRect mRect, mRect2;    
    Page *thePage = CPAGE;
    int pNum, pNum2;
    int flashType = [[controller getPreferences] flashType];
    flashMeasure = mNum;
    if (flashMeasure == NO_FLASH && prevFlashMeasure == NO_FLASH) return;
    if (multiPageDisplay) {
        if (flashType == FLASH_MEAS) {
            if (prevFlashMeasure == NO_FLASH) {
                if (mNum != NO_FLASH) {
                    mRect = [[self spineFromMeasure:mNum] measureArea];
                    pNum = [[self findPageOfMeasure:mNum] pageNumber];
                    [self doCache:mRect onPage:pNum];
                }
            }
            else {
                if (prevFlashMeasure != NO_FLASH) {
                    mRect = [[self spineFromMeasure:prevFlashMeasure] measureArea];
                    pNum = [[self findPageOfMeasure:prevFlashMeasure] pageNumber];
                    if (flashMeasure == NO_FLASH) [self doCache:mRect onPage:pNum];
                    else {
                        mRect2 = [[self spineFromMeasure:flashMeasure] measureArea];
                        pNum2 = [[self findPageOfMeasure:flashMeasure] pageNumber];
                        if (pNum == pNum2) 
                                [self doCache:NSUnionRect(mRect, mRect2) onPage:pNum];
                        else {
                                [self doCache:mRect onPage:pNum];
                                [self doCache:mRect2 onPage:pNum2];
                        }
                    }
                }
            }
        }	
    }
    else {
        if (flashType == FLASH_MEAS) {
            if (prevFlashMeasure == NO_FLASH || prevFlashMeasure > [thePage lastMeasure] || 
                prevFlashMeasure < [thePage firstMeasure]) {
                if (flashMeasure != NO_FLASH) {
                    mRect = [[self spineFromMeasure:flashMeasure] measureArea];
                    [self doCache:mRect];
                }
            }
            else {
                if (prevFlashMeasure != NO_FLASH) {
                    mRect = [[self spineFromMeasure:prevFlashMeasure] measureArea];
                    if (flashMeasure == NO_FLASH) {
						[self doCache:mRect];
					}
                    else {
                        mRect2 = [[self spineFromMeasure:flashMeasure] measureArea];
                        [self doCache:NSUnionRect(mRect, mRect2)];
                    }
                }
            }
        }
    }
    prevFlashMeasure = flashMeasure;
}
/*******************************/
- (void)setFlashMeasure:(int)fMeas
{
}
/*******************************/
- (void)drawFlashOnPage:(int)pNum
{
    NSRect mRect;
    int mNum;
    int beat;
	float subBeat;
    Page *thePage = [pageList objectAtIndex:pNum];
    PageView *thePageView = [pageViewList objectAtIndex:pNum];
    int flashType = [[controller getPreferences] flashType];
    if (flashType == FLASH_MEAS) {
		if (flashMeasure != NO_FLASH) {
			if (flashMeasure <= [thePage lastMeasure] && flashMeasure >= [thePage firstMeasure]) {
				mRect = [[self spineFromMeasure:flashMeasure] measureArea];
				mRect = NSInsetRect(mRect, 1.0,1.0);
				[flashColor set];
				NSRectFillUsingOperation(mRect, NSCompositingOperationSourceOver );
				[[NSColor blackColor] set];
			}
		}
    }    
    else if (flashType == FLASH_BEAT) {
		if (flashBeat != NO_FLASH) {
			mNum = flashBeat / FLASH_MULT;
			beat = flashBeat % FLASH_MULT;
			if (mNum <= [thePage lastMeasure] && mNum >= [thePage firstMeasure]) {
				mRect = [[self spineFromMeasure:mNum onPage:thePage] beatArea:beat];
                [DRAWER PSFlashArrow:mRect];
			}
		}
    }
	else if (flashType == FLASH_SUBBEAT) {
		if (flashSubBeat != NO_FLASH) {
			mNum = flashSubBeat / FLASH_MULT;
			subBeat = fmod(flashSubBeat, FLASH_MULT);
            
            
			if (mNum <= [thePage lastMeasure] && mNum >= [thePage firstMeasure]) {
				mRect = [[self spineFromMeasure:mNum onPage:thePage] subBeatArea:subBeat];
                float bMult = [[mInfoList objectAtIndex:mNum] beatMultiplier];
                 [thePageView setPlayBackCursor:mRect :playbackTempo :bMult];
			}
		}
	}
}

/*******************************/
- (void)drawFlash
{
    NSRect mRect;
    int mNum;
    int beat;
	float subBeat;
    Page *thePage = CPAGE;
    int flashType = [[controller getPreferences] flashType];
    if (flashType == FLASH_MEAS) {
		if (multiPageDisplay) {
			if (flashMeasure != NO_FLASH) {
				mRect = [[self spineFromMeasure:flashMeasure] measureArea];
				[flashColor set];
                NSRectFillUsingOperation(mRect, NSCompositingOperationSourceOver );
//				NSRectFill(mRect);
				[[NSColor blackColor] set];
			}		
		}
		else {
			if (flashMeasure != NO_FLASH) {
				if (flashMeasure <= [thePage lastMeasure] && flashMeasure >= [thePage firstMeasure]) {
					mRect = [[self spineFromMeasure:flashMeasure] measureArea];
					[flashColor set];
                    NSRectFillUsingOperation(mRect, NSCompositingOperationSourceOver );
//					NSRectFill(mRect);  
					[[NSColor blackColor] set];
				}
			}
		}
    }    
    else if (flashType == FLASH_BEAT) {
		if (multiPageDisplay) {
			if (flashBeat != NO_FLASH) {
				mNum = flashBeat / FLASH_MULT;
				beat = flashBeat % FLASH_MULT;
				mRect = [[self spineFromMeasure:mNum] beatArea:beat];
                [DRAWER PSFlashArrow:mRect];
			}
		}
		else {
			if (flashBeat != NO_FLASH) {
				mNum = flashBeat / FLASH_MULT;
				beat = flashBeat % FLASH_MULT;
				if (mNum <= [thePage lastMeasure] && mNum >= [thePage firstMeasure]) {
					mRect = [[self spineFromMeasure:mNum] beatArea:beat];
                    [DRAWER PSFlashArrow:mRect];
				}
			}
		}
    }
	else if (flashType == FLASH_SUBBEAT) {
		if (multiPageDisplay) {
			if (flashSubBeat != NO_FLASH) {
				mNum = flashSubBeat / FLASH_MULT;
				subBeat = fmod(flashSubBeat, FLASH_MULT);
				mRect = [[self spineFromMeasure:mNum] subBeatArea:subBeat];
				[[NSColor redColor] set];
				NSRectFill(mRect);
				[[NSColor blackColor] set];
			}
		}
		else {
			if (flashSubBeat != NO_FLASH) {
				mNum = flashSubBeat / FLASH_MULT;
				subBeat = fmod(flashSubBeat, FLASH_MULT);
				if (mNum <= [thePage lastMeasure] && mNum >= [thePage firstMeasure]) {
					mRect = [[self spineFromMeasure:mNum] subBeatArea:subBeat];
					[[NSColor redColor] set];
					NSRectFill(mRect);
					[[NSColor blackColor] set];
				}
			}
		}
	}
}
/*******************************/
- (int)totalNumberOfStaves
{
    return (int)[voices count] / voicesPerStaff;
}
/*******************************/
- (void)cleanUp
{
#ifdef DEBUG_NA
	NSLog(@"ScoreView cleanup\n");
#endif
	[self stopCursor];
	[self stopAutoSave];
    [staffDataList removeAllObjects];
    [lyricList removeAllObjects];
    [headerList removeAllObjects];
    [textList removeAllObjects];
    [titleList removeAllObjects];
	[bpfList removeAllObjects];
    [smartSlurList removeAllObjects];
    [splitGraphicList removeAllObjects];
     if (timeList) {
        [timeList removeAllObjects];
    }
    if (tempoList) {
        [tempoList removeAllObjects];
    }
    if (contimbreList) {
        [contimbreList removeAllObjects];
    }
	if (soundFontArray) {
		[soundFontArray removeAllObjects];
	}
	if (mainStrings) {
		[mainStrings removeAllObjects];
	}
	if (secondStrings) {
		[secondStrings removeAllObjects];
	}
	if (mainAbbrevStrings) {
		[mainAbbrevStrings removeAllObjects];
	}
	if (secondAbbrevStrings) {
		[secondAbbrevStrings removeAllObjects];
	}
    [pageList removeAllObjects];
	[midiSetupArray removeAllObjects];
    [pageViewList removeAllObjects];
    [mInfoList removeAllObjects];
    [voices removeAllObjects];

#ifdef DEBUG_NA
	NSLog(@"Score View Release finished\n");
#endif
}
/*******************************/
- (id)commandOutlet { return commandOutlet; }
/*******************************/
- (NSMatrix *)allTools { return allTools; }
/*******************************/
- (NSMutableArray *)textList { return textList; }
/*******************************/
- (id)lastCounterView { return lastCounterView; }
/*******************************/
- (id)lastBeatView { return lastBeatView; }
/*******************************/
- (id)scoreFollowingTempoOutlet { return scoreFollowingTempoOutlet; }
/*******************************/
- (void)positionWindow
{
    if (windowFrame.size.width > 10.0 && windowFrame.size.height > 10.0) {
        [[self window] setFrame:windowFrame display:YES];
    }
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC ScoreView\n");
#endif
    [self cleanUp];
}
/*************************/
- (void)initTextForPrinting
{
// [self resetAllText];
}

/*************************/
- (id)printingPageView
{
	int pNum = [[pageViewList objectAtIndex:0] printingPage]; // this is a static variable so it should always be set
	if (pNum < [pageViewList count]) return [pageViewList objectAtIndex:pNum];
	else return nil;
}
/*************************/
- (float) printPageScale
{
    return printPageScale;
}
/*************************/
- (void)savePageScale
{
    printPageScale = pageScale;
	if (pageScale != 1.0) {
		[self newScale:1.0];
		[self alterScale:1.0];
		[controller alterScale:1.0];
//		NSEraseRect([[self documentView] bounds]);
		[self flushCache];
//		[[self window] flushWindow];
	}
}
/*************************/
- (void)restorePageScale
{
	if (printPageScale != 1.0) {	
		[self newScale:printPageScale];
		[self alterScale:printPageScale];
		[controller alterScale:printPageScale];
		printPageScale = 1.0;
//		NSEraseRect([[self documentView] bounds]);
		[self flushCache];
//		[[self window] flushWindow];
	}
}
/*************************/
- (void)saveJustPageScale
{
    printPageScale = pageScale;
    if (pageScale != 1.0) {
        [self newScale:1.0];
        [self alterScale:1.0];
        [controller alterScale:1.0];
     }
}
/*************************/
- (void)resetPageScale
{
    if (printPageScale != 1.0) {
        [self newScale:printPageScale];
        [self alterScale:printPageScale];
        [controller alterScale:printPageScale];
        printPageScale = 1.0;
    }
}
/*************************/
- (Undoer *)undoer
{
    return undoer;
}
- (id)cPageView { return [pageViewList objectAtIndex:cPage]; }
/*********************************/
- (BOOL)multiPageDisplay { return multiPageDisplay; }
/*********************************/
- (void)awakefromNib
{
	NSLog(@"SCOREVIEW AWAKE");
}
/*********************************/
- (IBAction)miniNoteSelected:(id)sender
{
	[sender selectItemAtIndex:[(NSMenuItem *)sender tag]];
}
/*********************************/
- (NSMutableArray *)midiSetupArray
{
	return midiSetupArray;
}
/*********************************/
/*********************************/
- (void)loadMidiSetupForms
{
    [midiSetupArray addObject:ms1];
    [midiSetupArray addObject:ms2];
    [midiSetupArray addObject:ms3];
    [midiSetupArray addObject:ms4];
    [midiSetupArray addObject:ms5];
    [midiSetupArray addObject:ms6];
    [midiSetupArray addObject:ms7];
    [midiSetupArray addObject:ms8];
    [midiSetupArray addObject:ms9];
    [midiSetupArray addObject:ms10];
    [midiSetupArray addObject:ms11];
    [midiSetupArray addObject:ms12];
    [midiSetupArray addObject:ms13];
    [midiSetupArray addObject:ms14];
    [midiSetupArray addObject:ms15];
    [midiSetupArray addObject:ms16];
    [midiSetupArray addObject:ms17];
    [midiSetupArray addObject:ms18];
    [midiSetupArray addObject:ms19];
    [midiSetupArray addObject:ms20];
    [midiSetupArray addObject:ms21];
    [midiSetupArray addObject:ms22];
    [midiSetupArray addObject:ms23];
    [midiSetupArray addObject:ms24];
    [midiSetupArray addObject:ms25];
    [midiSetupArray addObject:ms26];
    [midiSetupArray addObject:ms27];
    [midiSetupArray addObject:ms28];
    [midiSetupArray addObject:ms29];
    [midiSetupArray addObject:ms30];
    [midiSetupArray addObject:ms31];
    [midiSetupArray addObject:ms32];
    [midiSetupArray addObject:ms33];
    [midiSetupArray addObject:ms34];
    [midiSetupArray addObject:ms35];
    [midiSetupArray addObject:ms36];
    [midiSetupArray addObject:ms37];
    [midiSetupArray addObject:ms38];
    [midiSetupArray addObject:ms39];
    [midiSetupArray addObject:ms40];
    [midiSetupArray addObject:ms41];
    [midiSetupArray addObject:ms42];
    [midiSetupArray addObject:ms43];
    [midiSetupArray addObject:ms44];
    [midiSetupArray addObject:ms45];
    [midiSetupArray addObject:ms46];
    [midiSetupArray addObject:ms47];
    [midiSetupArray addObject:ms48];
    [midiSetupArray addObject:ms49];
    [midiSetupArray addObject:ms50];
    [midiSetupArray addObject:ms51];
    [midiSetupArray addObject:ms52];
    [midiSetupArray addObject:ms53];
    [midiSetupArray addObject:ms54];
    [midiSetupArray addObject:ms55];
    [midiSetupArray addObject:ms56];
    [midiSetupArray addObject:ms57];
    [midiSetupArray addObject:ms58];
    [midiSetupArray addObject:ms59];
    [midiSetupArray addObject:ms60];
    [midiSetupArray addObject:ms61];
    [midiSetupArray addObject:ms62];
    [midiSetupArray addObject:ms63];
    [midiSetupArray addObject:ms64];
    [midiSetupArray addObject:ms65];
    [midiSetupArray addObject:ms66];
    [midiSetupArray addObject:ms67];
    [midiSetupArray addObject:ms68];
    [midiSetupArray addObject:ms69];
    [midiSetupArray addObject:ms70];
    [midiSetupArray addObject:ms71];
    [midiSetupArray addObject:ms72];
    [midiSetupArray addObject:ms73];
    [midiSetupArray addObject:ms74];
    [midiSetupArray addObject:ms75];
    [midiSetupArray addObject:ms76];
    [midiSetupArray addObject:ms77];
    [midiSetupArray addObject:ms78];
    [midiSetupArray addObject:ms79];
    [midiSetupArray addObject:ms80];
    
}
/***************************************/
- (void)buildTempoPopup
{
	NSMenuItem *mi;
	NSImage *n;
	NSPopUpButtonCell *theMenu;
	NSMatrix *tMatrix;
	register int i, j;
	for (j = 0; j < 3; ++j) {
		if (j == 0) tMatrix = tempoNoteMatrix;
		else if (j == 1) tMatrix = tempoNote2Matrix;
		else tMatrix = tempoNote3Matrix;
		for (i = 0; i < MAX_TEMPO_LIST; ++i) {
			theMenu = [tMatrix cellAtRow:i column:0];
            [theMenu  setControlSize:NSControlSizeMini];
			[theMenu removeAllItems];
			n = [NSImage imageNamed:@"note0.tif"];
			mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(miniNoteSelected:) keyEquivalent:@""];
			[mi setImage:n];
			[mi setTarget:self];
			[mi setTag:0];
			[[theMenu menu] addItem:mi];
			n = [NSImage imageNamed:@"note1.tif"];
			mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(miniNoteSelected:) keyEquivalent:@""];
			[mi setImage:n];
			[mi setTag:1];
			[mi setTarget:self];
			[[theMenu menu] addItem:mi];
			n = [NSImage imageNamed:@"note2.tif"];
			mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(miniNoteSelected:) keyEquivalent:@""];
			[mi setImage:n];
			[mi setTag:2];
			[mi setTarget:self];
			[[theMenu menu] addItem:mi];
			n = [NSImage imageNamed:@"note3.tif"];
			mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(miniNoteSelected:) keyEquivalent:@""];
			[mi setImage:n];
			[mi setTag:3];
			[mi setTarget:self];
			[[theMenu menu] addItem:mi];
			n = [NSImage imageNamed:@"note4.tif"];
			mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(miniNoteSelected:) keyEquivalent:@""];
			[mi setImage:n];
			[mi setTag:4];
			[mi setTarget:self];
			[[theMenu menu] addItem:mi];
			n = [NSImage imageNamed:@"note5.tif"];
			mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(miniNoteSelected:) keyEquivalent:@""];
			[mi setImage:n];
			[mi setTag:5];
			[mi setTarget:self];
			[[theMenu menu] addItem:mi];
			n = [NSImage imageNamed:@"note6.tif"];
			mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(miniNoteSelected:) keyEquivalent:@""];
			[mi setImage:n];
			[mi setTag:6];
			[mi setTarget:self];
			[[theMenu menu] addItem:mi];
			n = [NSImage imageNamed:@"note7.tif"];
			mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(miniNoteSelected:) keyEquivalent:@""];
			[mi setImage:n];
			[mi setTag:7];
			[mi setTarget:self];
			[[theMenu menu] addItem:mi];
			[theMenu selectItemAtIndex:3];
			[theMenu setUsesItemFromMenu:YES];
		}
	}
}

#define BOTTOM_WINDOW_HEIGHT 32.0
#define TOP_WINDOW_DISTANCE 158.0
    // this was 110.0
#define VERT_SCROLL_DIST 72.0
#define HOR_SCROLL_DIST 360.0
#define TOTAL_WINDOW_ADD 142.0
    // was 142.0
#define WINDOW_WIDTH_ADD 20.0
#define WINDOW_HEIGHT_ADD 138.0
    // was 90.0
    
#define SIDEVIEW_WIDTH 38.0
/*********************************/
- (void)initializeNewDocument:(Controller *)theController
{
#ifdef NA_VERSION_2
    id theWindow;
#else
//	ScoreWindow *theWindow;
    NSRect frame;
	NSRect cRect;
    NSRect documentRect = [self docRect];
#endif
	[[NSBundle mainBundle] loadNibNamed:@"MainWindow" owner:self topLevelObjects:nil];
//    if (mainWindowObjects) [mainWindowObjects retain];
	[previewWindow setReleasedWhenClosed:YES];
	[previewWindow setFrameAutosaveName:@"MainScoreWindow"];
    
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
    [previewWindow setRestorationClass:[theController class]];
    previewWindow.identifier = @"ScoreWindow";
    [previewWindow setRestorable:YES];
#endif
    
#ifdef NA_VERSION_3
	frame = [previewWindow frame];
	cRect.origin = NSMakePoint(0.0, BOTTOM_WINDOW_HEIGHT);
	cRect.size = frame.size;
	cRect.size.height -= TOP_WINDOW_DISTANCE;
    
    cRect.size.width -= SIDEVIEW_WIDTH;
#endif
	[self setBorderType:NSNoBorder];
	[self setHasHorizontalScroller:YES];
	[self setHasVerticalScroller:YES];
    
//	if (!multiPageDisplay) [previewView retain];
	[self setController:theController];
	[self setCursorInMode:INSERT];		
	[self setImageSize:[[theController setupControl] ptSize]];	// PARTS
	[self setVerticalLineScroll:VERT_SCROLL_DIST];
	[self setHorizontalLineScroll:HOR_SCROLL_DIST];
	[self setAutoresizingMask:NSViewWidthSizable | NSViewHeightSizable];
    
#ifdef NA_VERSION_2
	[previewWindow setContentView:(NSScrollView *)self];
#else
	[previewWindow setScoreDocument:self];	
	[self setFrame:cRect];	
	[[previewWindow contentView] addSubview:self];        
#endif
	[previewWindow setDelegate:theController];
    
//    [[NSBundle mainBundle] loadNibNamed:@"WindowBar" owner:self topLevelObjects:nil];
//    if (windowBarObjects) [windowBarObjects retain];
    
	[self positionWindow];
	[previewWindow setContentSize:NSMakeSize(documentRect.size.width + WINDOW_WIDTH_ADD + SIDEVIEW_WIDTH, documentRect.size.height + WINDOW_HEIGHT_ADD)];
//    [previewWindow setContentSize:NSMakeSize(documentRect.size.width + WINDOW_WIDTH_ADD, documentRect.size.height + WINDOW_HEIGHT_ADD)];


 //   [self setupToolbar];
    
// added these in...  duplicate where needed....
    
    [smartSlider setScoreController:self];
    [smartSlider initValues];
    if (multiPageDisplay) [multiPageButton setState:YES];
    else [multiPageButton setState:NO];
    [self reorderPalette];
    [tempoNoteButton setImage:[NSImage imageNamed:@"note3.tif"]];
    [(NSButton *)tempoNoteButton setTag:3];
// to here
    
    [smartSlider setScoreController:self];
    [smartSlider initValues];
    if (multiPageDisplay) [multiPageButton setState:YES];
    else [multiPageButton setState:NO];
    [self reorderPalette];
    [tempoNoteButton setImage:[NSImage imageNamed:@"note3.tif"]];
    [(NSButton *)tempoNoteButton setTag:3];

 
#ifdef NA_VERSION_3
//	[[previewWindow contentView] addSubview:tempView];
//	[[previewWindow contentView] addSubview:jumpView];
	[tempView setNAScore:self];
	[jumpView setNAScore:self];
	[self alterScale:[self pageScale]];
    [[smartSlider cell] setControlSize:NSControlSizeSmall];
	[[pageButtons cellAtRow:0 column:0] setShowsBorderOnlyWhileMouseInside:YES];
	[[pageButtons cellAtRow:0 column:1] setShowsBorderOnlyWhileMouseInside:YES]; 
	[smartSlider setScoreController:self];
    [smartSlider initValues];
	if (multiPageDisplay) [multiPageButton setState:YES];
	else [multiPageButton setState:NO];
	[self loadMidiSetupForms];
	[self buildTempoPopup];		 
	[self connectDLSInstrument];  
#endif
}
/****************************************/
- (void)setSoundFont:(NSString *)fullPath
{
}
/****************************************/
- (void)setSoundFont:(NSString *)fullPath inModule:(int)whichModule
{
	[soundFontArray replaceObjectAtIndex:whichModule withObject:[NSString stringWithString:fullPath]];
}		
/****************************************/
- (void)loadSoundFont
{
	if (soundFontArray) [[controller dlsController] loadSoundFonts:soundFontArray];
}
/****************************************/
- (void)finishDocumentSetup:(id)theController
{
	[self setAutoBeam:[(NSButton *)[[[theController getPreferences] autoOutlet] cellAtRow:0 column:0] state]];
	[self setAutoFormat:[(NSButton *)[[[theController getPreferences] autoOutlet] cellAtRow:1 column:0] state]];
	[self createAllPages];
	[self setTitle];
	[self initMidiSettings];
	[self initPerformanceData];
	[self initTempoData];
	[self initTempoNoteMap];
	

	if (multiPageDisplay) [self loadMultiPages];
	[self setDocumentView];
	if (multiPageDisplay) [self locatePage:cPage];
	[self setCursorInMode:INSERT];
	[self setShowButtons:[(NSButton *)[[[theController getPreferences] autoOutlet] cellAtRow:2 column:0] state]];
	[self setDirty:YES];
	[self startCursor];
	[self startAutoSave];
	[[theController controlPanel] orderFront:self];
	[[theController inspectorPanel] orderFront:self];
	//    [[noteButtons cellAtRow:0 column:Q_PALETTE] performClick:self];
	[smartSlider setMaxValue:(double)[pageViewList count]];
	[[controller formatter] formatAllPages];
	[[self window] display];
	[[self window] makeKeyAndOrderFront:self];
	[[self window] makeFirstResponder:self];
#ifdef NA_VERSION_3
	[self loadTempViews];
#endif
	[[theController chooser] setClearCommand:YES];
	if (NSAppKitVersionNumber >= OSX_10_3) {
		if (multiPageDisplay) [self setAutohidesScrollers:NO];
		else [self setAutohidesScrollers:NO];
	}
	[lockCrescButton setState:YES];	
    [self enableTracks:(int)([voices count] / voicesPerStaff) + 1];
	[self loadTrackLabels];
    [self setCursor];
}
/****************************************/
- (void)finishSetup:(Controller *)theController using:(ScoreBuilder *)sb
{
	[self setAutoBeam:[(NSButton *)[[[theController getPreferences] autoOutlet] cellAtRow:0 column:0] state]];
	[self setAutoFormat:[(NSButton *)[[[theController getPreferences] autoOutlet] cellAtRow:1 column:0] state]];
	[self createPagesUsing:sb];
	
	[self setTitle];
	[self initMidiSettings];
	[self initPerformanceData];
	[self initTempoData];
	[self initTempoNoteMap];
	if (multiPageDisplay) [self loadMultiPages];
	[self setDocumentView];
	if (multiPageDisplay) [self locatePage:cPage];
	[self setCursorInMode:INSERT];
	[self setShowButtons:[(NSButton *)[[[theController getPreferences] autoOutlet] cellAtRow:2 column:0] state]];
	[self setDirty:YES];
	[self startCursor];
	[self startAutoSave];
	[[theController controlPanel] orderFront:self];
	[[theController inspectorPanel] orderFront:self];
	//    [[noteButtons cellAtRow:0 column:Q_PALETTE] performClick:self];
	[smartSlider setMaxValue:(double)[pageViewList count]];
	[[controller formatter] formatAllPages];
	[[self window] display];
	[[self window] makeKeyAndOrderFront:self];
	[[self window] makeFirstResponder:self];
#ifdef NA_VERSION_3
	[self loadTempViews];
#endif
	[[theController chooser] setClearCommand:YES];
	if (NSAppKitVersionNumber >= OSX_10_3) {
		if (multiPageDisplay) [self setAutohidesScrollers:NO];
		else [self setAutohidesScrollers:NO];
	}	
	[lockCrescButton setState:YES];
	[self enableTracks:(int)([voices count] / voicesPerStaff) + 1];
	[self loadTrackLabels];
    [self setCursor];

}
/****************************************/
- (void)finishNWSetup:(id)theController
{
	System *system;
	PageNumber *pageNumber;
	int i;
	[self setAutoBeam:[(NSButton *)[[[theController getPreferences] autoOutlet] cellAtRow:0 column:0] state]];
	[self setAutoFormat:[(NSButton *)[[[theController getPreferences] autoOutlet] cellAtRow:1 column:0] state]];
	[self createNWPages];
	[self setTitle];
	[self initMidiSettings];
	[self initPerformanceData];
	[self initTempoData];
	[self initTempoNoteMap];
	if (multiPageDisplay) [self loadMultiPages];
	[self setDocumentView];
	if (multiPageDisplay) [self locatePage:cPage];
	[self setCursorInMode:INSERT];
	[self setShowButtons:[(NSButton *)[[[theController getPreferences] autoOutlet] cellAtRow:2 column:0] state]];
	[self setDirty:YES];
	[self startCursor];
	[self startAutoSave];
	[[theController controlPanel] orderFront:self];
	[[theController inspectorPanel] orderFront:self];
	//    [[noteButtons cellAtRow:0 column:Q_PALETTE] performClick:self];
	[smartSlider setMaxValue:(double)[pageViewList count]];
	[[controller formatter] formatAllPages];
	[[self window] display];
	[[self window] makeKeyAndOrderFront:self];
	[[self window] makeFirstResponder:self];
#ifdef NA_VERSION_3
	[self loadTempViews];
#endif
	[[theController chooser] setClearCommand:YES];
	if (NSAppKitVersionNumber >= OSX_10_3) {
		if (multiPageDisplay) [self setAutohidesScrollers:NO];
		else [self setAutohidesScrollers:NO];
	}
//	[alignmentOutlet setState:NO];
	for (i = 0; i < [pageList count]; i++) {
		system = [self findSystemFromMeasure:i];
		if (system) {
			[[system lockButton] setState:YES];
			[[system topStaff] setRoutineCode:NO_LINE_STAFF];
		}
	}
	[theController hideTS:0 :self];
	for (i = 0; i < [pageList count]; i++) {
		pageNumber = [[pageList objectAtIndex:i] pNumber];	
		if (pageNumber) [pageNumber setIsVisible:NO];
    }
	[lockCrescButton setState:YES];
	[self enableTracks:(int)([voices count] / voicesPerStaff) + 1];
	[self loadTrackLabels];
    [self setCursor];

}
/****************************************/
- (void)prepareForDisplay:(id)theController
{
    [theController setImageSize:[self currentImageSize]];
    [self setCursor];
    [self setTitle];
#ifdef NA_VERSION_2
	[[CONTROLLER activityText] setStringValue:@"Loading Pages..."];
	[[CONTROLLER activityText] display]; 
#else
	[newUndoDisplay setStringValue:@"Loading Pages..."];
	[newUndoDisplay display]; 
#endif
	if (multiPageDisplay) [self loadMultiPages];
	[self setDocumentView];
	if (multiPageDisplay) [self locatePage:cPage];
    [self setCursorInMode:INSERT];
    [[self window] display];	
    [self startCursor];
	[self startAutoSave];
    [self setAllControls];
 	[[theController controlPanel] orderFront:self];
	[[theController inspectorPanel] orderFront:self];
	
	[self loadPageScale:pageScale];


    [theController setOverviewScaleFrom:self];
#ifdef NA_VERSION_2
	[[CONTROLLER activityText] setStringValue:@"Ready To Go..."];
	[[CONTROLLER activityText] display]; 
#else
	[[self window] display];
	[[self window] makeKeyAndOrderFront:self];
	[[self window] makeFirstResponder:self];
	[self loadTempViews];
	[newUndoDisplay setStringValue:@"Ready To Go..."];
	[newUndoDisplay display]; 
#endif
//	if (isNoteWriterScore) [alignmentOutlet setState:NO];
	[[theController chooser] setClearCommand:YES];
	if (NSAppKitVersionNumber >= OSX_10_3) {
		if (multiPageDisplay) [self setAutohidesScrollers:NO];
		else [self setAutohidesScrollers:NO];
	}
	[lockCrescButton setState:YES];
	[self enableTracks:(int)([voices count] / voicesPerStaff) + 1];
	[self loadTrackLabels];

}
/*******************************/
#ifdef NA_VERSION_3
- (void)loadTempViews
{
	[tempView addView:tempSubview1];
	[tempView addView:tempSubview2];
	[tempView addView:tempSubview3];
	[tempView jumpViewTo:NOTE_TEMPVIEW];	
}
#endif
/*******************************/
#ifdef NA_VERSION_3
- (void)setTempViewInMode:(int)mode
{
	int cView = [tempView currentView];	
	if ([controller playingScore] != self || [self isPlaybackOptimized]) {
		switch (mode) {
			case INSERT: if (cView != NOTE_TEMPVIEW) [tempView jumpViewTo:NOTE_TEMPVIEW]; break;
			case SELECT:
			case SELECT_SCORE: if (cView != EDIT_TEMPVIEW) [tempView jumpViewTo:EDIT_TEMPVIEW]; break;
			default: if (cView != NOTE_TEMPVIEW) [tempView jumpViewTo:NOTE_TEMPVIEW]; break;
		}
	}
}
#endif
/*******************************/
#ifdef NA_VERSION_3

- (void)jumpTempViewInMode:(int)mode
{
	int cView = [tempView currentView];
	if ([controller playingScore] != self || [self isPlaybackOptimized]) {
		switch (mode) {
			case INSERT: if (cView != 0) [tempView jumpViewTo:0]; break;
			case SELECT:
			case SELECT_SCORE: if (cView != 2) [tempView jumpViewTo:2]; break;
			default: if (cView != 0) [tempView jumpViewTo:0]; break;
		}
	}
}
#endif
/*******************************/
#define AUTOSIZE_TO_FIT 0.0
/*******************************/
#ifdef NA_VERSION_3
- (void)setupTempSubview3
{
/*
	if (NSAppKitVersionNumber >= OSX_10_3) {	// ONLY FOR OS_X 10.3
		[[segmentedMenuBar cell] setTrackingMode:NSSegmentSwitchTrackingMomentary];
		[[segmentedMenuBar cell] setControlSize:NSSmallControlSize];
		[segmentedMenuBar setFont:[NSFont fontWithName:@"Lucida Grande" size:11.0]];
		[segmentedMenuBar setSegmentCount:6];
		[segmentedMenuBar setLabel:@"Notes" forSegment:0];
		[segmentedMenuBar setWidth:AUTOSIZE_TO_FIT forSegment:0];
		[segmentedMenuBar setMenu:submenu1 forSegment:0];
		[segmentedMenuBar setLabel:@"Accidentals" forSegment:1];
		[segmentedMenuBar setWidth:AUTOSIZE_TO_FIT forSegment:1];
		[segmentedMenuBar setMenu:submenu2 forSegment:1];
		[segmentedMenuBar setLabel:@"Tuplets" forSegment:2];
		[segmentedMenuBar setWidth:AUTOSIZE_TO_FIT forSegment:2];
		[segmentedMenuBar setMenu:submenu3 forSegment:2];
		[segmentedMenuBar setLabel:@"Beams" forSegment:3];
		[segmentedMenuBar setWidth:AUTOSIZE_TO_FIT forSegment:3];
		[segmentedMenuBar setMenu:submenu4 forSegment:3];
		[segmentedMenuBar setLabel:@"Text" forSegment:4];
		[segmentedMenuBar setWidth:AUTOSIZE_TO_FIT forSegment:4];
		[segmentedMenuBar setMenu:submenu5 forSegment:4];
		[segmentedMenuBar setLabel:@"Other" forSegment:5];
		[segmentedMenuBar setWidth:AUTOSIZE_TO_FIT forSegment:5];
		[segmentedMenuBar setMenu:submenu6 forSegment:5];
		
	}
*/
}
#endif
#ifdef NA_VERSION_3
enum {
	MENU_ENHARMONIC_ABOVE=1, MENU_ENHARMONIC_BELOW = -1,
	MENU_INSERT_SINGLE_REST=4009,MENU_INSERT_REST_IN_SELECTION, MENU_BUILD_MEASURE_REST, MENU_REMOVE_SELECTED_RESTS,
	MENU_MENSUR=4013, MENU_TICK, MENU_HIDEBARLINE, MENU_HIDE_RESTS=4016, MENU_EXPAND_MEASURE_REST, MENU_TOGGLEBEGINREPEAT,
	MENU_FLIP_STEMS = 5000, MENU_HIDE_STEMS, MENU_HIDE_LEDGERS, MENU_TIE_NOTES=5004, MENU_TIE_EACH, 
	MENU_UNTIE, MENU_FLIP_TIE, MENU_SWALLOW_TIE, MENU_MERGE_NOTES=5010, MENU_BUILD_CHORD=5012, MENU_BUILD_G_CHORD, MENU_SLUR_NOTES,
	MENU_ADD_SLASH=5015, MENU_REMOVE_SLASH, MENU_CONVERT_TO_GRAPHIC, MENU_CONVERT_TO_REGULAR, MENU_CONVERT_TO_RESTS, 
	MENU_CONVERT_TO_NOTES, MENU_CLEAR_SLUR,MENU_FLIP_SLUR, MENU_HALVE_RHYTHM, MENU_DOUBLE_RHYTHM, MENU_SHOW_DURATION_BAR,
	MENU_SET_ARTHARM = 5026, MENU_REMOVE_ARTHARM, MENU_TRANSFER_ABOVE, MENU_TRANSFER_BELOW,
	MENU_FORCE_ACC=6003,MENU_DONT_FORCE_ACC,MENU_FORCE_SHARP_FLAT,MENU_ACC_PARENTESIS=6007, MENU_ACC_FICTA,
	MENU_DFLAT=6010,MENU_FLAT,MENU_NATURAL,MENU_SHARP,MENU_DSHARP, MENU_HIDEACC,MENU_SHOWACC,MENU_QUARTERFLAT=6017,MENU_QUARTERSHARP,
	MENU_SHOW_HIDE_TUPLETS=7000, MENU_SHOW_HIDE_BRACKET, MENU_SHOW_HIDE_RATIO,
	MENU_FLIP_TUPLET=7004, MENU_FORM_TUPLET, MENU_STRAIGHTEN_TUPLETS, MENU_SET_TUPLET, MENU_SET_TUPLET2, MENU_NOTE_RATIO, MENU_FORM_TUPLET2,
	MENU_UNBEAM_NOTES=8000, MENU_BEAM_NOTES, MENU_BEAM_ON_BEAT, MENU_BEAM_EACH_GROUP, MENU_STRAIGHTEN_BEAM,
	MENU_MAKE_TEXT_GLOBAL=9000, MENU_TEXT_ADD_FRAME, MENU_MAKE_HEADER=9003, MENU_REMOVE_HEADER, MENU_MAKE_ANNOTATION,
	MENU_CENTRE_TEXT=9006, MENU_MAKE_FONT_SMALLER, MENU_MAKE_FONT_LARGER,MENU_TEXT_ADD_OVAL,
	MENU_HIDE_SYSTEM_DIVIDERS=10000, MENU_HIDE_PAGE_NUMBERS, MENU_ADD_CAUTIONARY_TS, MENU_BUILD_CRESC, MENU_BUILD_DECRESC, MENU_TOGGLENUMBERS, MENU_CRESCNIENTE, MENU_STRAIGHTEN_CRESC,
	MENU_BUILD_LINE = 10100, MENU_BUILD_TRILL, MENU_BUILD_OCT, MENU_BUILD_OCTB, MENU_BUILD_PED_START, MENU_BUILD_PED_MID, MENU_BUILD_PED_END, MENU_BUILD_PED_MID_END, 
	MENU_EXTEND_BEAM_LEFT = 40001, MENU_EXTEND_BEAM_RIGHT, MENU_CLEAR_BEAM_EXTENSIONS, MENU_BEAM_FLAG_LEFT, MENU_BEAM_FLAG_RIGHT, MENU_CLEAR_BEAM_FLAG
};
#endif
/*******************************/
#ifdef NA_VERSION_3
- (IBAction)doMenuWith:(id)sender
{
	Editor *editor = [controller editor];
	Chooser *chooser = [controller chooser];
	NSInteger tag = [(NSMenuItem *)sender tag];
	switch (tag) {
		case MENU_SLUR_NOTES:[editor smartSlur]; break;
		case MENU_ENHARMONIC_ABOVE: [editor editEnharmonic:UP]; break;
		case MENU_ENHARMONIC_BELOW: [editor editEnharmonic:DOWN]; break;
		case MENU_INSERT_SINGLE_REST: [chooser autoRest]; break;
		case MENU_INSERT_REST_IN_SELECTION: [editor editInsertRests]; break;
		case MENU_BUILD_MEASURE_REST: [editor editBuildMRests]; break;
		case MENU_REMOVE_SELECTED_RESTS: [editor editRemoveAllRests]; break;
		case MENU_MENSUR: [controller toggleMensur:sender]; break;
		case MENU_TICK: [controller toggleTick:sender]; break;
		case MENU_HIDEBARLINE: [controller hideShowBarline:sender]; break;
		case MENU_FLIP_STEMS: [editor flipSelectedStems]; break;
		case MENU_HIDE_STEMS: [editor editShowStems]; break;
		case MENU_HIDE_LEDGERS: [editor editShowLedgers]; break;
		case MENU_TIE_NOTES: [editor editTieNotes]; break;
		case MENU_TIE_EACH: [editor editTieGroups]; break;
		case MENU_UNTIE: [editor editUntieNotes]; break;
		case MENU_FLIP_TIE: [editor flipSelectedTies]; break;
		case MENU_SWALLOW_TIE: [editor editSwallowTies]; break;
		case MENU_MERGE_NOTES: [editor editMergeNotes]; break;
		case MENU_BUILD_CHORD: [editor doBuildChord]; break;
		case MENU_BUILD_G_CHORD: [editor doBuildGraceChord]; break;
		case MENU_ADD_SLASH: [editor doAddSlash]; break;
		case MENU_REMOVE_SLASH: [editor doRemoveSlash]; break;
		case MENU_CONVERT_TO_GRAPHIC: [editor editConvertToGraphic]; break;
		case MENU_CONVERT_TO_REGULAR: [editor editConvertFromGraphic]; break;
		case MENU_CONVERT_TO_RESTS: [editor editConvertNotes]; break;
		case MENU_CONVERT_TO_NOTES: [editor editConvertRests]; break;
		case MENU_CLEAR_SLUR: [controller clearSmartSlurs:self]; break;
		case MENU_FLIP_SLUR:  [controller flipSlurDirection:self]; break;
		case MENU_HALVE_RHYTHM: [editor doHalfRhythm]; break;
		case MENU_DOUBLE_RHYTHM: [editor doDoubleRhythm]; break;
		case MENU_SHOW_DURATION_BAR: [controller showDurationBar:self]; break;
		case MENU_FORCE_ACC: [editor doForceAccidental]; break;
		case MENU_DONT_FORCE_ACC: [editor doUnforceAccidental]; break;
		case MENU_FORCE_SHARP_FLAT: [editor editForceSharpFlat]; break;
		case MENU_ACC_PARENTESIS: [editor editShowAccBrackets]; break;
		case MENU_ACC_FICTA: [editor editToggleFicta]; break;
		
		case MENU_HIDEACC: [editor doHideAccidental]; break;
		case MENU_SHOWACC: [editor doShowAccidental]; break;		
		
		case MENU_DFLAT: [editor editAddAccidental:DBLFLAT]; break;
		case MENU_FLAT: [editor editAddAccidental:FLAT]; break;
		case MENU_NATURAL: [editor editAddAccidental:NATURAL]; break;
		case MENU_SHARP: [editor editAddAccidental:SHARP]; break;
		case MENU_DSHARP: [editor editAddAccidental:DBLSHARP]; break;
		case MENU_QUARTERFLAT:[editor editAddAccidental:DBLSHARP+3]; break;
		case MENU_QUARTERSHARP:[editor editAddAccidental:DBLSHARP+4]; break;
		case MENU_SHOW_HIDE_TUPLETS: [editor editHideTuplets]; break;
		case MENU_SHOW_HIDE_BRACKET: [editor editHideBracket]; break;
		case MENU_SHOW_HIDE_RATIO: [editor editShowRatio]; break;
		case MENU_FLIP_TUPLET: [editor editFlipTuplet]; break;
		case MENU_FORM_TUPLET: [editor editFormTuplet]; break;
		case MENU_STRAIGHTEN_TUPLETS: [editor editStraightenTuplets]; break;
		case MENU_SET_TUPLET: [controller resetTuplet:self]; break;
		case MENU_SET_TUPLET2: [controller resetNestedTuplet:self]; break;		
		case MENU_NOTE_RATIO: [editor editShowNoteRatio]; break;
		case MENU_FORM_TUPLET2: [editor editFormNestedTuplet]; break;
		
		case MENU_UNBEAM_NOTES: [editor editUnbeamNotes]; break;
		case MENU_BEAM_NOTES: [editor beamNotes]; break;
		case MENU_BEAM_ON_BEAT: [editor editBeamOnBeat]; break;
		case MENU_BEAM_EACH_GROUP: [editor editBeamGroups]; break;
		case MENU_STRAIGHTEN_BEAM: [controller straightenAllBeams:self]; break;
		case MENU_MAKE_TEXT_GLOBAL: [controller makeTextGlobal:self]; break;
		case MENU_TEXT_ADD_FRAME: [controller addTextFrame:self]; break;
		case MENU_MAKE_HEADER: [controller makeHeader:self]; break;
		case MENU_REMOVE_HEADER: [controller removeHeader:self]; break;
		case MENU_MAKE_ANNOTATION: [controller toggleTextAnnotation:self]; break;
		case MENU_CENTRE_TEXT: [controller centreTextOnPage:self]; break;
		case MENU_MAKE_FONT_SMALLER: [controller makeTextSmaller:self]; break;
		case MENU_MAKE_FONT_LARGER: [controller makeTextLarger:self]; break;
		case MENU_TEXT_ADD_OVAL: [controller addTextOval:self]; break;
		case MENU_HIDE_SYSTEM_DIVIDERS: [controller hideSystemDividers:self]; break;
		case MENU_HIDE_PAGE_NUMBERS: [controller hidePNumber:self]; break;
		case MENU_ADD_CAUTIONARY_TS: [controller addCautionaryTS:self]; break;
		case MENU_BUILD_CRESC: [controller buildCresc:self]; break;
		case MENU_BUILD_DECRESC: [controller buildDecresc:self]; break;
		case MENU_HIDE_RESTS: [controller hideShowRests:self]; break;
		case MENU_EXPAND_MEASURE_REST: [controller expandMeasureRests:self]; break;
		case MENU_TOGGLENUMBERS: [self toggleMeasureNumberFormat:self]; break;
		case MENU_SET_ARTHARM: [controller createArtificalHarmonic:self]; break;
		case MENU_REMOVE_ARTHARM: [controller removeArtificalHarmonic:self]; break;
		case MENU_BUILD_LINE: [editor editBuildLine]; break;
		case MENU_BUILD_TRILL: [editor editBuildTrill]; break;
		case MENU_BUILD_OCT: [editor editBuildOctava]; break;
		case MENU_BUILD_OCTB: [editor editBuildOctavaBasso]; break;
		case MENU_BUILD_PED_START: [controller createPedal:self]; break;
		case MENU_EXTEND_BEAM_LEFT: [controller extendBeam:sender]; break;
		case MENU_EXTEND_BEAM_RIGHT: [controller extendBeam:sender]; break;
		case MENU_CLEAR_BEAM_EXTENSIONS: [controller clearExtendBeam:sender]; break;
		case MENU_BEAM_FLAG_LEFT: [controller setBeamFlagWith:-1]; break;
		case MENU_BEAM_FLAG_RIGHT: [controller setBeamFlagWith:1]; break;
		case MENU_CLEAR_BEAM_FLAG: [controller clearBeamFlag:sender]; break;
		case MENU_TOGGLEBEGINREPEAT: [controller addRemoveBeginRepeat:sender]; break;
		case MENU_CRESCNIENTE:[controller toggleNienteCresc:sender]; break;
        case MENU_STRAIGHTEN_CRESC: [controller straightenCresc:sender]; break;
        case MENU_TRANSFER_ABOVE: [controller transferToStaffAbove:sender]; break;
        case MENU_TRANSFER_BELOW: [controller transferToStaffBelow:sender]; break;
		default: break;
	}
}
#endif
/*******************************/
- (void)loadMultiPages
{
	NSRect frame, pBounds;
	NSEnumerator *enum1;
	PageView *page;
	int counter = 0;
	NSPoint location = {0.0, 0.0};
	frame = [previewView frame];
	page = [pageViewList objectAtIndex:0];
	pBounds = [page frame];
	frame.size.width = [pageViewList count] * pBounds.size.width;
	frame.size.height = pBounds.size.height;
	[previewView setFrame:frame];
	enum1 = [pageViewList objectEnumerator];
	while ((page = [enum1 nextObject])) {
		[previewView addSubview:page];
		[page setFrameOrigin:location];
		[page setMultiPageStartX:location.x];
		pBounds = [page frame];
		location.x += pBounds.size.width;
		if (counter % 2 == 0) location.x += GAP;
		counter++;
	}
//    for (int i = 0; i < [pageViewList count]; ++i) {
//        [self locatePage:i];
//    }
 }
/*******************************/
- (void)addSinglePageView
{
	PageView *oldPView, *newPView;
	NSPoint location = {0.0, 0.0};
	NSRect frame = [[self documentView] frame];
	NSRect pBounds = docRect;
	if ([pageViewList count] > 1) {
		oldPView = [pageViewList objectAtIndex:[pageViewList count] -2];
		newPView = [pageViewList lastObject];
		frame.size.width += pBounds.size.width * pageScale;  // page Scale....?
		[newPView setFrame:docRect];
		[[self documentView] setFrame:frame];
		location.x = [oldPView multiPageStartX] + (docRect.size.width);	
		[[self documentView] addSubview:newPView];
		[newPView setFrameOrigin:location];
		[newPView setMultiPageStartX:location.x];
	}
}
/*******************************/
- (void)multiPageSwitchTo:(int)pNum
{
	PageView *oldPView = [pageViewList objectAtIndex:cPage];
	NSRect oldBounds = [vABar bounds];
	[oldPView setNeedsDisplayInRect:oldBounds];
	[self saveOldPageValues];
	cPage = pNum;
	[self getNewPageValues];
	[pageOutlet setIntValue:cPage+1];
	[smartSlider setIntValue:cPage+1];
	[self setCursor];
}
/*******************************/
- (void)multiPageSlideNoDisplay:(int)direction
{
	if (![[controller player] scorePlaying]) {
		if (direction == UP && cPage < [pageViewList count] - 1) {
			[self saveOldPageValues];
			cPage++;
			[self getNewPageValues];
			[pageOutlet setIntValue:cPage+1];
			[smartSlider setIntValue:cPage + 1];
		}
		else if (direction == DOWN && cPage > 0) {
			[self saveOldPageValues];
			cPage--;
			[self getNewPageValues];
			[pageOutlet setIntValue:cPage+1];
			[smartSlider setIntValue:cPage + 1];
		}
	}
}
/*******************************/
- (void)multiPageSlide:(int)direction
{
	PageView *oldPView,*newPView;
	NSRect oldBounds;
	
	if (direction == UP && cPage < [pageViewList count] - 1) {
		oldPView = [pageViewList objectAtIndex:cPage];
		newPView = [pageViewList objectAtIndex:cPage+1];
		oldBounds = [vABar bounds];
		[oldPView setNeedsDisplayInRect:oldBounds];
		[self saveOldPageValues];
		cPage++;
		[self getNewPageValues];
		[pageOutlet setIntValue:cPage+1];
		[smartSlider setIntValue:cPage + 1];
	}
	else if (direction == DOWN && cPage > 0) {
		oldPView = [pageViewList objectAtIndex:cPage];
		newPView = [pageViewList objectAtIndex:cPage-1];
		oldBounds = [vABar bounds];
		[oldPView setNeedsDisplayInRect:oldBounds];
		[self saveOldPageValues];
		cPage--;
		[self getNewPageValues];
		[pageOutlet setIntValue:cPage+1];
		[smartSlider setIntValue:cPage + 1];
	}
}
/*******************************/
/********* MULTIPAGE ***********/
/*******************************/
- (void)dragVABarAcrossPages
{
    int checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp | NSEventMaskPeriodic);
    [self placeCursorProc:[[self window] currentEvent] :checkMask withOffset:VADRAG_OFFSET];
}
/*******************************/
- (void)positionCursorOnStaff:(NWStaff *)theStaff atMeasure:(int)mNum atBeat:(float)bPos
{
	cMeasure = mNum;
	staffNumber = [theStaff staffNum];
	gStaffNumber = [theStaff gStaffNum];
	beatCounter = bPos;
	cVoice = (gStaffNumber * voicesPerStaff) + stemDir;
	[self setCursor];
	[beatOutlet setFloatValue:beatCounter+1.0];
	[self displayMeasureNum];
}
/*******************************/
- (BOOL)checkPageBoundaries:(PageView *)page :(NSPoint *)cPos :(float)dist
{
	NSRect bounds = [page bounds];
	cPos->x -= dist;
	if (cPos->x < bounds.origin.x) {
		if (cPage > 0) {
			[self multiPageSlide:DOWN];
			page = [self cPageView];
			bounds = [page bounds];
			cPos->x = NSMaxX(bounds)-4.0 + dist;
			return YES;
		}
		else {
			cPos->x += dist;
			return NO;
		}
	}
	else if (cPos->x > NSMaxX(bounds)) {
			if (cPage < [pageViewList count] - 1) {
			[self multiPageSlide:UP];
			page = [self cPageView];
			cPos->x = 4.0 + dist;
			return YES;
		}
		else {
			cPos->x += dist;
			return NO;
		}
	}
	cPos->x += dist;
	return NO;
}
/**************************/
- (void)positionCursor:(NSPoint)currentPos
{
    System *system = [self systemFrom:currentPos.y];
    NWStaff *theStaff = [self closestStaffInSystem:system :currentPos.y];
    int mNum = [self findMeasureFrom:currentPos.x onSystem:system];
    float bPos = [self getBeatPosFromX:currentPos.x inMeasure:mNum];
    if (bPos < 0.0) bPos = 0.0;
    else if (bPos > [self getBeatMax:mNum])
        bPos = [self getBeatMax:mNum] - 0.25;
    bPos = (khRound(bPos * 4)) / 4;
    [self positionCursorOnStaff:theStaff atMeasure:mNum atBeat:bPos]; // not reposition....
}
/**************************/
- (void)placeCursorProc:(NSEvent *)theEvent :(int)theMask withOffset:(float)dist
{
    BOOL waiting = YES;
	PageView *page = CPAGEVIEW;
	PageView *oldPage;
    NSPoint currentPos = [theEvent locationInWindow];
    NSPoint newPos;
//	dist = 0.0;  // for now remove the offset...
// [page lockFocus];
    currentPos = [page convertPoint:currentPos fromView:nil];
    currentPos.x += dist;
    [self positionCursor:currentPos];
    while (waiting) {
        theEvent = [[self window] nextEventMatchingMask:theMask];
		newPos = [theEvent locationInWindow];
		newPos.x += dist;
		newPos = [page convertPoint:newPos fromView:nil];
		oldPage = page;
			if ([self checkPageBoundaries:page :&newPos :dist]) {
//			[oldPage unlockFocus];
			page = CPAGEVIEW;
//			[page lockFocus];
			[self positionCursor:newPos];
		}
		else [self positionCursor:newPos];
        currentPos = newPos;
        waiting = ([theEvent type] != NSEventTypeLeftMouseUp);
    }
//    [page unlockFocus];

}
/*******************************/
- (BOOL)checkScroll:(NSPoint)cPoint
{
    NSRect visibleRect = [self documentVisibleRect];
	NSRect r;
    r.origin.x = cPoint.x - 5.0;
    r.origin.y = cPoint.y - 5.0;
    r.size.width = r.size.height = 10.0;
    if (!NSPointInRect(cPoint , visibleRect)) {
       [self scrollRectToVisible:r];
	   return YES;
    }
	return NO;
}
/*******************************/
- (void)locatePage:(int)thePage
{	
	PageView *page = [pageViewList objectAtIndex:thePage];
	NSRect pRect = [page bounds];
	NSRect visRect = [self documentVisibleRect];
	if (multiPageDisplay) {
		if (visRect.size.width < pRect.size.width) {
			pRect.size.width = visRect.size.width;
		}
		if (visRect.size.height < pRect.size.height) {
			pRect.origin.y = pRect.size.height - visRect.size.height;
			pRect.size.height = visRect.size.height;
		}
		pRect.origin.x += [page multiPageStartX];
		if (NSMaxX(pRect) > NSMaxX(visRect)) {
			pRect.size.width = visRect.size.width;
		}
        
		[[self documentView] scrollRectToVisible:pRect];
		[self setCursor];
	}
}
/*******************************/
- (void)setDragOverview:(BOOL) yesOrNo { dragOverview = yesOrNo; }
/*******************************/
- (void)makeSinglePageDisplay
{
	id sView;
 	BOOL rulerOn = ([self verticalRulerView] ? YES : NO);
	float oldScale = pageScale;
	[self newScale:1.0];
	if (rulerOn) [[self documentView] removeRulers]; // take the rulers off
	multiPageDisplay = NO;
    [self setTitle];
	NSEnumerator *enum1 = [[previewView subviews] reverseObjectEnumerator];
	while ((sView = [enum1 nextObject])) {
        [sView removeFromSuperview];
    }
    [self setDocumentView];
	if (multiPageDisplay) [self locatePage:cPage];
	else [self setCursor];
	[self newScale:oldScale];
	[self setTitle];
	if (rulerOn) [[self documentView] createRulers]; // put the rulers back on
    [self clearCache];
    [self flushCache];
	if (!multiPageDisplay) [[self pageView] updateRuler];
	[[self horizontalScroller] display];
	[[self verticalScroller] display];
	[multiPageButton setState:NO];
	[controller doOverview];
	[[self window] makeFirstResponder:self];
}
/*******************************/
- (void)resetScaleOnAllPagesTo:(float)checkScale
{
	NSEnumerator *enum1 = [pageViewList objectEnumerator];
	PageView *pView;
	while ((pView = [enum1 nextObject])) {
		[pView setPageScale:checkScale]; // this should always be 1.0
		[pView setFrame:docRect];
	}
}
/*******************************/
- (void)makeMultiPageDisplay
{
	float oldScale = pageScale;
	BOOL rulerOn = ([self verticalRulerView] ? YES : NO);
	[self newScale:1.0];
	if (rulerOn) [[self documentView] removeRulers]; // take the rulers off
	multiPageDisplay = YES;
	[self resetScaleOnAllPagesTo:1.0];
	[self loadMultiPages];	
    [self setDocumentView];
	if (multiPageDisplay) [self locatePage:cPage];
	else [self setCursor];
	[self newScale:oldScale];
	[self setTitle];
	if (rulerOn) [[self documentView] createRulers]; // put the rulers back on
    [self clearCache];
    [self flushCache];
	if (!multiPageDisplay) [[self pageView] updateRuler];
	[[self horizontalScroller] display];
	[[self verticalScroller] display];
	[multiPageButton setState:YES];
	[controller doOverview];
	[[self window] makeFirstResponder:self];
}
/*******************************/
- (void)moveToPage:(int)pNum
{
    int oldPage = cPage;
	
	if (cPage != pNum) {
		[self saveOldPageValues];
		if (pNum < 1) cPage = 0;
		else if (pNum > [pageList count] - 1) cPage = (int)[pageList count] - 1;
		else cPage = pNum;
		[pageOutlet setIntValue:cPage+1];
		[smartSlider setIntValue:cPage+1];        
		[self deselectTextOnPage:oldPage];  
		[self setDocumentView];
		[self checkScale];
		[self getNewPageValues];
		[self setTitle];
		if (!multiPageDisplay) [[self pageView] updateRuler];
		[[self horizontalScroller] display];
		[[self verticalScroller] display];
		[self setAllControls];
		[self setCursorNoScroll];
		if ([controller playingScore] && [[controller getPreferences] flashType] == FLASH_SUBBEAT && multiPageDisplay) {
			[[pageViewList objectAtIndex:cPage] resetCursorRect];
		}	
	}
}
/*******************************/
// at the moment, the cPage is not altered...
- (PageView *)checkButtonPageFromSystem:(id)system
{
	Page *thePage = [self findPageOfSystem:system];
	if (cPage != [thePage pageNumber]) [self moveToPage:[thePage pageNumber]];
	return [pageViewList objectAtIndex:cPage];
}
/*******************************/
- (void)forcePageFromMeasure:(int)mNum
{
	Page *thePage = [self findPageOfMeasure:mNum];
	if (cPage != [thePage pageNumber]) [self moveToPage:[thePage pageNumber]];	
}
/*******************************/
// at the moment, the cPage is not altered...
- (PageView *)checkButtonPageFromPage:(id)thePage
{
	if (cPage != [thePage pageNumber]) [self moveToPage:[thePage pageNumber]];
	return [pageViewList objectAtIndex:cPage];
}
/*******************************/
- (PageView *)findPageViewOfMeasure:(int)mNum
{
	int pNum = [[self findPageOfMeasure:mNum] pageNumber];
	return [pageViewList objectAtIndex:pNum];
}
/*******************************/
/*******************************/
- (void)setPercussionMap:(PercussionMap *)map
{
    int i;
    percMap.channel = map->channel;
    percMap.bank = map->bank;
    percMap.set = map->set;
    percMap.reserved =  map->reserved;
    percMap.active = map->active;
    for (i = 0; i < PERCUSSION_DATA_SIZE; i++) percMap.data[i] = map->data[i];
}
/*******************************/
- (void)initPercussionMap
{
    percMap.channel = DEFAULT_PERC_CHANNEL;
    percMap.bank = 0;
    percMap.set = STANDARD_KIT;
    percMap.reserved = 0;
    percMap.active = NO;
    percMap.data[0] = 60;
    percMap.data[1] = 62;
    percMap.data[2] = 64;
    percMap.data[3] = 65;
    percMap.data[4] = 67;
    percMap.data[5] = 69;
    percMap.data[6] = 71;
    percMap.data[7] = 72;
    percMap.data[8] = 74;
    percMap.data[9] = 76;
    percMap.data[10] = 77;
    percMap.data[11] = 79;
    percMap.data[12] = 81;
}    
/*******************************/
- (int)checkPercussionMap:(int)keyNum :(int)channel :(int)bank
{
	int lChannel = channel % 16;
    if (!percMap.active) return keyNum;
    if (percMap.channel != lChannel) return keyNum;
    if (percMap.bank != bank) return keyNum;
    switch (keyNum) {
        case 60: return percMap.data[0]; break;
        case 62: return percMap.data[1]; break;
        case 64: return percMap.data[2]; break;
        case 65: return percMap.data[3]; break;
        case 67: return percMap.data[4]; break;
        case 69: return percMap.data[5]; break;
        case 71: return percMap.data[6]; break;
        case 72: return percMap.data[7]; break;
        case 74: return percMap.data[8]; break;
        case 76: return percMap.data[9]; break;
        case 77: return percMap.data[10]; break;
        case 79: return percMap.data[11]; break;
        case 81: return percMap.data[12]; break;
       default: return keyNum;
    }
    return keyNum;
}
/*******************************/
- (PercussionMap *)getPercussionMap
{
    return &percMap;
}
- (void)checkDashFrom:(id)lyric
{
    NSEnumerator *enum1 = [lyricList objectEnumerator];
	NWLyric *checkLyric;
	while ((checkLyric = [enum1 nextObject])) {
		if ([checkLyric hasDash] && [checkLyric dashTo] == lyric) {
			[checkLyric setHasDash:NO];
			[checkLyric setDashTo:nil];
		}
	}
}
/*******************************/
- (void)checkUnderscoreFrom:(id)note
{
    NSEnumerator *enum1 = [lyricList objectEnumerator];
	NWLyric *checkLyric;
	while ((checkLyric = [enum1 nextObject])) {
		if ([checkLyric hasUnderscore] && [checkLyric underscoreTo] == note) {
			[checkLyric setHasUnderscore:NO];
			[checkLyric setUnderscoreTo:nil];
		}
	}
}
/*******************************/
- (void)passScoreTempo:(float)newTempo
{
#ifdef NA_VERSION_2
	tempo = newTempo;
#else
	int sliderValue = 0;
    tempo = newTempo;

	[scoreTempoOutlet setFloatValue:newTempo];
	sliderValue = tempoSliderFromValue((int)newTempo);
	[scoreTempoSlider setIntValue:sliderValue];
	[self setSecondTempoDisplay:newTempo];
		
	durationsNeedUpdating = YES;
#endif
}
/*******************************/
- (id)scoreTempoOutlet { return scoreTempoOutlet; }
- (id)scoreTempoSlider { return scoreTempoSlider; }
/*******************************/
/****** VERSION_3 BLOCK ********/
/*******************************/
#ifdef NA_VERSION_3
- (id)tempView { return tempView; }
- (id)tempPlayCounterOutlet { return tempPlayCounterOutlet; }
- (id)tempPlayMeasureOutlet { return tempPlayMeasureOutlet; }
- (id)tempPlayBeatOutlet { return tempPlayBeatOutlet; }
- (id)newUndoDisplay { return newUndoDisplay; }
- (id)jumpView { return jumpView; }
/*******************************/
- (IBAction)showHelp:(id)sender
{
	[NSApp showHelp:sender];
}
/*******************************/

- (void)setScoreNoteKindFrom:(int)omDur
{	
	int newNote = (int)log2f((float)omDur);
	newNote -= 5;
	if (newNote >=0 && newNote < NUM_TRANS) {
		[[controller chooser] setCommand:[NSString stringWithUTF8String:transCom[newNote]]];
		if (newNote >= 1 && newNote < (NUM_TRANS-1)) {
			[controller changeNoteButtonsTo:(newNote * -1) + (NUM_TRANS-1)];
		}
		[self clearScoreDots];
	}
}
/*******************************/
- (IBAction)setScoreNoteKind:(id)sender
{
	int newNote = (int)[sender selectedTag];
    [[controller chooser] setCommand:[NSString stringWithUTF8String:paletteCom[newNote]]];
	[controller changeNoteButtonsTo:newNote];
	[self clearScoreDots];
}
/*******************************/
- (void)changeScoreNoteButtonsTo:(int)newNote
{
	[scoreNoteButtons selectCellWithTag:newNote];
	[self clearScoreDots];
}	
/*******************************/
- (IBAction)doScoreDotButton:(id)sender
{
	[[controller chooser] addCommand:@"."];
}
/*******************************/
- (int)inTimeOf
{
	if ([(NSButton *)scoreTripletOutlet state]) return TRIPLET_DENOM;
	else if ([(NSButton *)scoreQuintupletOutlet state]) return QUINT_DENOM;
	else if ([(NSButton *)scoreTupletOutlet state]) return [scoreTuplet2Form intValue];
	else return 2;
}	
/*******************************/
- (int)getTuplet
{
	if ([(NSButton *)scoreTripletOutlet state]) return 3;
	else if ([(NSButton *)scoreQuintupletOutlet state]) return 5;
	else if ([(NSButton *)scoreTupletOutlet state]) return [scoreTuplet1Form intValue];
	else return 0;
}	
/*******************************/
- (IBAction)scoreUpdateTuplet:(id)sender
{
	if ([(NSButton *)sender tag] == 0) {
		[scoreTuplet1Form setIntValue:[sender intValue]];
	}
	else {
		[scoreTuplet2Form setIntValue:[sender intValue]];
	}
	[self setCursor];
	[self doCache:[[self vABar] bounds]];
}
/*******************************/
- (IBAction)doScoreTuplet:(id)sender
{	
	NSInteger tupletType = [(NSButton *)sender tag];
	switch (tupletType) {
		case TRIPLET_SWITCH:
			[scoreQuintupletOutlet setState:NO];
			[scoreTupletOutlet setState:NO];
			break;
		case QUINTUPLET_SWITCH:
			[scoreTripletOutlet setState:NO];
			[scoreTupletOutlet setState:NO];
			break;
		case TUPLET_SWITCH:
			[scoreTripletOutlet setState:NO];
			[scoreQuintupletOutlet setState:NO];
			break;
	}
	[self setCursor];
	[self doCache:[[self vABar] bounds]];
    [controller changeTupletTo:(int)tupletType :[(NSButton *)sender state]];
}
/*******************************/
- (int)currentNoteButton { return (int)[scoreNoteButtons selectedTag]; }
- (id)scoreNoteButtons { return scoreNoteButtons; }
- (id)scoreDotButton { return scoreDotButton; }
/*******************************/
- (void)clearScoreDots
{
	[scoreDotButton setState:NO];
}
/*******************************/
- (void)clearScoreTuplets
{
	if ([(NSButton *)scoreTripletOutlet state] || [(NSButton *)scoreQuintupletOutlet state] || [(NSButton *)scoreTupletOutlet state]) {
        [scoreTripletOutlet setState:NO];
        [scoreQuintupletOutlet setState:NO];
        [scoreTupletOutlet setState:NO];
    }
    else [scoreTripletOutlet setState:YES];	
}
/*******************************/
- (void)toggleTuplet:(int)whichTuplet
{
	switch (whichTuplet) {
		case TRIPLET_SWITCH:
			[scoreTripletOutlet setState:![(NSButton *)scoreTripletOutlet state]];
			[scoreQuintupletOutlet setState:NO];
			[scoreTupletOutlet setState:NO];
			break;
		case QUINTUPLET_SWITCH:
			[scoreQuintupletOutlet setState:![(NSButton *)scoreQuintupletOutlet state]];
			[scoreTripletOutlet setState:NO];
			[scoreTupletOutlet setState:NO];				
			break;
		case TUPLET_SWITCH:
			[scoreTupletOutlet setState:![(NSButton *)scoreTupletOutlet state]];
			[scoreQuintupletOutlet setState:NO];
			[scoreTripletOutlet setState:NO];				
			break;
	}
	[self doCache:[vABar bounds]];
}
/*******************************/
- (void)changeScoreTupletTo:(int)newTuplet :(BOOL)state
{
	switch (newTuplet) {
		case TRIPLET_SWITCH:
			[scoreTripletOutlet setState:state];				
			[scoreQuintupletOutlet setState:NO];
			[scoreTupletOutlet setState:NO];
			break;
		case QUINTUPLET_SWITCH:
			[scoreQuintupletOutlet setState:state];
			[scoreTripletOutlet setState:NO];
			[scoreTupletOutlet setState:NO];
			break;
		case TUPLET_SWITCH:
			[scoreTupletOutlet setState:state];
			[scoreTripletOutlet setState:NO];
			[scoreQuintupletOutlet setState:NO];
			break;
	}	
}
/*******************************/
- (void)tempPlay:(NSButtonCell *)sender
{
	[controller hitPlay:tempPlay];
}
/*******************************/
- (void)tempPlayFrom:(NSButtonCell *)sender
{
	[controller hitPlayFrom:tempPlayFrom];
}
/*******************************/
- (void)tempPause:(NSButtonCell *)sender
{
	[controller hitPause:tempPause];
}
- (NSButtonCell *)tempPlay { return tempPlay; }
- (NSButtonCell *)tempPlayFrom { return tempPlayFrom; }
- (NSButtonCell *)tempPause { return tempPause; }
/*******************************/
- (IBAction)setScoreTempo:(id)sender
{
    int sValue;
    float cValue;
    if ([sender isKindOfClass:[NSSlider class]]) {
        sValue = [sender intValue];
        if (sValue > TEMPO_BREAK_3)  cValue = ((sValue - TEMPO_BREAK_3) * TEMPO_MUL_3) + TEMPO_3;
        else if (sValue > TEMPO_BREAK_2) cValue = ((sValue-TEMPO_BREAK_2) * TEMPO_MUL_2) + TEMPO_2;
        else if (sValue > TEMPO_BREAK_1) cValue = ((sValue-TEMPO_BREAK_1) * TEMPO_MUL_1) + TEMPO_1;
        else cValue = (sValue * TEMPO_MUL_0) + TEMPO_0;
		[scoreTempoOutlet setFloatValue:cValue];
    }
    else {
        cValue = [sender intValue];
        sValue = tempoSliderFromValue((int)cValue);
        [scoreTempoSlider setIntValue:sValue];
    }
    if ([controller midiProc] == PLAYBACK) {
        [[controller player] changeScoreTempo:(float)cValue];
    }
	[self setSecondTempoDisplay:(float)cValue];	
	[controller updateTempo:(float)cValue];
}
/*******************************/
- (void)updateTempo:(float)tValue
{
	[scoreTempoOutlet setFloatValue:tValue];
	[scoreTempoSlider setIntValue:tempoSliderFromValue((int)tValue)];
	[self setSecondTempoDisplay:tValue];
}
/*******************************/
- (IBAction)addThisAccidental:(id)sender
{
    [[controller editor] editAddAccidental:(int)[sender selectedTag]];
}
/*******************************/
- (id)alignmentOutlet { return alignmentOutlet; }
/*******************************/
- (BOOL)alignmentOn
{
    return [(NSButton *)alignmentOutlet state];
}
/*******************************/
- (IBAction)toggleAlignment:(id)sender
{
	[self doCache:[vABar bounds]];
}
/*******************************/
- (BOOL)autoIncrement
{
    return [(NSButton *)incrementOutlet state];
}
/*******************************/
- (BOOL)autoPageTurns
{
    return [(NSButton *)autoPageTurnOutlet state];
}
/*******************************/
- (BOOL)howardLock
{
	return [(NSButton *)howardButton state];
}
/*******************************/
- (IBAction)toggleSpeechOn:(id)sender
{
}
/*******************************/
- (void)setSpeechButtonTo:(BOOL)yesOrNo
{
}
/*******************************/
- (id)incrementOutlet { return incrementOutlet; }
/*******************************/
- (id)midiToggle
{
	return midiToggle;
}
/*******************************/
- (IBAction)setOptimize:(id)sender
{
	// at the moment this does not do anything -- could be a score variable....
}
/*******************************/
- (BOOL)isPlaybackOptimized
{
    return NO;
}
/*******************************/
- (BOOL)redrawEverything
{
 	if ([controller playingScore]) return NO;
   return [(NSButton *)optimizeOutlet state];
}
/*******************************/
- (void)deleteThisPage
{
	int i;
	NSRect bRect;
	int sMeasure, eMeasure, delMeasures, whichPage;
	whichPage = cPage;
	if (cPage == 0) [self nextPage];
	else [self previousPage];
	Page *page = [pageList objectAtIndex:whichPage];
	sMeasure = [page firstMeasure];
	eMeasure = [page lastMeasure];
	delMeasures = eMeasure - sMeasure + 1;
	[pageList removeObjectAtIndex:whichPage];
	if (multiPageDisplay) {
		[[pageViewList objectAtIndex:whichPage] removeFromSuperview];
		bRect = [[self documentView] frame];
		bRect.size.width -= docRect.size.width;
		[previewView setFrame:bRect];
	}
	[pageViewList removeObjectAtIndex:whichPage];
	
	[self checkSplitGraphicsInDelete:sMeasure :eMeasure];	
	[self adjustCrescBetween:sMeasure and:eMeasure];
	
	[mM deleteMeasure:sMeasure through:eMeasure];
	[mM adjustMeasuresStarting:sMeasure by:delMeasures];	
	for (i = whichPage; i < [pageList count]; i++) {
		[[pageList objectAtIndex:i] updateAfterDelete:delMeasures];
		[[pageViewList objectAtIndex:i] setPageNumber:[[pageViewList objectAtIndex:i] pageNumber] - 1];
		[[pageViewList objectAtIndex:i] setCMeasure:[[pageViewList objectAtIndex:i] cMeasure] - delMeasures];
	}
	[self adjustSlursBetween:sMeasure and:eMeasure];
	cBlock.keySigTypes = [[[mInfoList lastObject] keySigTypeList] mutableCopy];
	[self getLastClefs];
	
	[self adjustBarlinesStarting:sMeasure by:delMeasures];
	
	[self adjustTextOnOrAfter:whichPage];
	[self adjustBPFOnOrAfter:whichPage];	
	[self checkCautionaryTimeSigs];
	[self checkCautionaryKeySigs];
	[self decrementPedalsAfter:sMeasure by:delMeasures];
 }
 
/*******************************/
- (void)adjustTextOnOrAfter:(int)delPage
{
    id tImage;
	int onPage;
    NSEnumerator *tEnum = [titleList reverseObjectEnumerator];
    [self endEditingInText];
	NSMutableArray *imagesToRemove = [NSMutableArray array];
    while ((tImage = [tEnum nextObject])) {
		onPage = [tImage onPage];
		if (onPage == delPage) {
			[imagesToRemove addObject:tImage];
		}
		else if (onPage > delPage) {
			[tImage setPageNum:onPage-1];
			[tImage adjustNewText];
		}
    }
	[titleList removeObjectsInArray:imagesToRemove];
	NSMutableArray *imagesToRemove1 = [NSMutableArray array];
	tEnum = [textList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
		onPage = [tImage onPage];
		if (onPage == delPage) {
			[imagesToRemove1 addObject:tImage];
		}
		else if (onPage > delPage) {
			[tImage setPageNum:onPage-1];
			[tImage adjustNewText];
		}
    }
	[textList removeObjectsInArray:imagesToRemove1];
    tEnum = [headerList objectEnumerator];
	NSMutableArray *imagesToRemove2 = [NSMutableArray array];
    while ((tImage = [tEnum nextObject])) {
		onPage = [tImage onPage];
		if (onPage == delPage) [imagesToRemove2 addObject:tImage];
		else if (onPage > delPage) {
			[tImage setPageNum:onPage-1];
			[tImage adjustNewText];
		}
    }
	[headerList removeObjectsInArray:imagesToRemove2];
}
/*******************************/
- (void)adjustBPFOnOrAfter:(int)delPage
{
	id bImage;
	NSEnumerator *tEnum = [bpfList objectEnumerator];
	while ((bImage = [tEnum nextObject])) {
		[bImage adjustNewBPF];  // adjust them all since they may cross the page...
	}
}	
// may also have to deal with text onPage...
/****** VERSION_3 BLOCK ********/
/*******************************/
#endif
/*******************************/
/******************************/
#ifdef SMART_SLUR
- (NSMutableArray *)recentNotes { return recentList; }
/******************************/
- (void)clearRecentNotes 
{ 
	[recentList removeAllObjects]; 
}
/******************************/
- (void)linkSlurs
{
	NSMutableArray *aVoice;
	id aNote;
	Measure *aMeasure;
	NSEnumerator *enumerator = [voices objectEnumerator];
	NSEnumerator *vEnumerator, *nEnumerator;
	while ((aVoice = [enumerator nextObject])) {
		vEnumerator = [aVoice objectEnumerator];
		while ((aMeasure = [vEnumerator nextObject])) {
			if ([aMeasure isKindOfClass:[Measure class]]) {
				nEnumerator = [[aMeasure noteList] objectEnumerator];
				while ((aNote = [nEnumerator nextObject])) {
					if ([aNote routineCode] == SMARTSLUR) {
						[aNote rebuildNoteList];
					}
				}
			}
		}
	}
}
/*******************************/
- (void)quickSmartSlurCheck
{
    id slurImage;
    NSEnumerator *enum1 = [smartSlurList objectEnumerator];
    while ((slurImage = [enum1 nextObject])) {
        if ([slurImage routineCode] == SMARTSLUR) [slurImage calcCoords];
    }
	[self quickBPFCheck]; // added to check all BPFs
}
/*******************************/
- (void)addSlurToScore:(NWSmartSlur *)aSlur
{
    if (![smartSlurList containsObject:aSlur]) [smartSlurList addObject:aSlur];
}
/*******************************/
- (void)removeSlurFromScore:(NWSmartSlur *)aSlur
{
    [smartSlurList removeObject:aSlur];
}
/******************************/
- (BOOL)measure:(int)mNum isOnPage:(int)dPage
{
	Page *page = [pageList objectAtIndex:dPage];
	if ([page lastMeasure] < mNum || [page firstMeasure] > mNum) return NO;
	return YES;
}
/******************************/
- (BOOL)isFirstMeasure:(int)mNum onPage:(int)dPage
{
	Page *page = [pageList objectAtIndex:dPage];
	if ([page firstMeasure] == mNum) return YES;
	return NO;
}
/******************************/
#define NO_PAGE -1
- (int)measureStartsPage:(int)mNum
{
	NSEnumerator *pEnum = [pageList objectEnumerator];
	Page *page;
	while ((page = [pEnum nextObject])) {
		if ([page firstMeasure] > mNum) return NO_PAGE;
		else if ([page firstMeasure] == mNum) return [page pageNumber];
	}
	return NO_PAGE;
}
/******************************/
- (BOOL)measureStartsSystem:(int)mNum
{
	NSEnumerator *pEnum = [pageList objectEnumerator];
	NSEnumerator *sEnum;
	Page *page;
	System *system;
	while ((page = [pEnum nextObject])) {
		sEnum = [[page systemList] objectEnumerator];
		while ((system = [sEnum nextObject])) {
			if ([system firstMeasure] > mNum) return NO;
			else if ([system firstMeasure] == mNum) return YES;
		}
	}
	return NO;
}	
/******************************/
#endif
/******************************/
#ifdef SMART_CRESC
/******************************/
- (void)drawCrescFromPreviousPage:(int)mNum
{
	Page *page;
	NSLog(@"DEPRECATED drawCrescFromPreviousPage");
	if (mNum < 0) return;
	page = [self pageFromMeasure:mNum];
	if (page) [page	drawCrescAndTrillsCrossing:mNum+1]; 
}
/******************************/
- (void)drawCrescFromNextPage:(int)mNum
{
	NSLog(@"DEPRECATED drawCrescFromNextPage");
	if (mNum >= [mInfoList count]) return;
	[[self findSystemFromMeasure:mNum] drawDecrescBeginnings];
}
/******************************/

// KAH this needs to be fixed as well....

- (void)adjustSlursBetween:(int)startNum and:(int)endNum
{
	id image;
	NSEnumerator *enum1 = [smartSlurList objectEnumerator];
	while ((image = [enum1 nextObject])) {
		if ([image routineCode] == SMARTSLUR) {
			if (([image measureNum] < startNum && [image lastMeasureNum] >= startNum) ||
				([image measureNum] <= endNum && [image lastMeasureNum] > endNum)) {
				[image calcCoords];
			}
		}
	}
}
/******************************/
- (void)adjustCrescBetween:(int)startNum and:(int)endNum
{
	NWGraphics *gImage;
	int mNum, gNum;
	System *newSystem;
	NSEnumerator *enum1 = [splitGraphicList reverseObjectEnumerator];
	while ((gImage = [enum1 nextObject])) {
		if (isAGraphic([gImage routineCode])) {
			if ([self imageCrossesSpan:gImage :startNum : endNum]) {
				if ((([gImage isSplitCresc] && [gImage isSplit] == SPLIT_CRESC) || [gImage isSplitTrill] || [gImage isSplitLine] || [gImage isSplitOctava] || [gImage isSplitPedal]) && startNum > 0) {
					mNum = [[self findSystemFromMeasure:startNum - 1] lastMeasure];
					[gImage setBeatPos2:((float)([[mInfoList objectAtIndex:mNum] numBeats]) - SECOND_POINT_INSET)];
					[gImage setMeasureNum2:mNum];
					[gImage setx2:[self getXPosFromBeatPos: [gImage beatPos2] inMeasure:mNum]];
					if ([self findSystemFromMeasure:[gImage measureNum]] == [self findSystemFromMeasure:[gImage measureNum2]]) {
						[gImage setStaffAssoc2:nil];
						[gImage setIsSplit:NO_SPLIT];
//						[splitGraphicList removeObject:gImage];
					}
					else {
						newSystem = [self findSystemFromMeasure:mNum];
						gNum = [[gImage staffAssoc] gStaffNum];
						[gImage setStaffAssoc2:[newSystem findStaffObjWithGNum:gNum]];
					}
					[gImage adjustToStaff];
				}
				if ([gImage isSplitCresc] && [gImage isSplit] == SPLIT_DECRESC) {
					if (endNum < [mInfoList count] - 1) {
						mNum = [[self findSystemFromMeasure:endNum + 1] firstMeasure];
						[gImage setMeasureNum2:mNum];
						[gImage setBeatPos2:SECOND_POINT_START];
						[gImage setx2:[self getXPosFromBeatPos: [gImage beatPos2] inMeasure:mNum]];
						if ([self findSystemFromMeasure:[gImage measureNum]] == [self findSystemFromMeasure:[gImage measureNum2]]) {
							[gImage setStaffAssoc2:nil];
							[gImage setIsSplit:NO_SPLIT];
//							[splitGraphicList removeObject:gImage];
						}
						else {
							newSystem = [self findSystemFromMeasure:[gImage measureNum2]];
							gNum = [[gImage staffAssoc] gStaffNum];
							[gImage setStaffAssoc2:[newSystem findStaffObjWithGNum:gNum]];
						}
						[gImage adjustToStaff];					
					}
				}
			}
        }		
	}
/*	
	if (startNum > 0) {
		prevSystem = [self findSystemFromMeasure:startNum - 1];
		if (prevSystem) [prevSystem truncateSplitCresc];
	}
	if (startNum < [mInfoList count] - 1) {
		nextSystem = [self findSystemFromMeasure:startNum];
		if (nextSystem) [nextSystem truncateSplitDecresc];
	}
*/
}
#endif
/******************************/
- (void)autosave:(NSTimer *)timer
{
	if ([controller activity] == NULL_ACTIVITY && [controller playingScore] == nil) {
		if (autoSaveDirty) {
			[controller performAutoSaveWith:self];
			autoSaveDirty = NO;
		}
	}
}
/*******************************/
- (void)startAutoSave
{
	float autoSaveInterval = [[controller getPreferences] autoSaveInterval] * AUTOSAVE_MINUTE;
	if (autoSaveInterval < AUTOSAVE_MIN || autoSaveInterval > AUTOSAVE_MAX) autoSaveInterval = AUTOSAVE_DEFAULT;
	autoSaveRef = [NSTimer scheduledTimerWithTimeInterval:autoSaveInterval target:self selector:@selector(autosave:)
		userInfo:nil repeats:YES];
}
/*******************************/
- (void)stopAutoSave
{
    if (autoSaveRef && [autoSaveRef isValid]) {
        [autoSaveRef invalidate];
 		autoSaveRef = nil;
    }
}
/*******************************/
- (void)setHasPath:(BOOL)yesOrNo { hasPath = yesOrNo; }
/*******************************/
- (void)autoSaveOnOff:(BOOL)onOrOff
{
	if (![autoSaveIndicator usesThreadedAnimation]) [autoSaveIndicator setUsesThreadedAnimation:YES];
	if (onOrOff) {
		[autoSaveIndicator startAnimation:self];
	}
	else {
		[autoSaveIndicator stopAnimation:self];
	}
}
/*******************************/
static int convertNWPos(int yPos, int pHeight)
{
	return iRound((pHeight * 3.0 / 4.0) - (yPos * 3.0 / 4.0));
}
/*******************************/
- (void)loadNWStaffData:(GlobalFileData *) nwData
{
	int i;
	for (i = 0; i < StdArraySize+1; i++) {
		if (nwData->StaffPosition[i]) 
			nwGlobalStaffPos[i] =  convertNWPos(nwData->StaffPosition[i], nwData->PageHeight);
		else nwGlobalStaffPos[i] = 0;	
	}		 
}
/*******************************/
- (short)getNWGlobalStaffPosAt:(int)index { return nwGlobalStaffPos[index];  }

- (void)resetStaffCounter { gStaffCounter = 0; }
- (void)incStaffCounter { gStaffCounter++; }
- (int)getStaffCounter { return gStaffCounter; }
- (BOOL)isNoteWriterScore { return isNoteWriterScore; }
- (id)scoreTupletOutlet { return scoreTupletOutlet; }
- (id)scoreTuplet1Form { return scoreTuplet1Form; }
- (id)scoreTuplet2Form { return scoreTuplet2Form; }
/*******************************/
- (BOOL)scoreCheckAndModifyBPF:(NSPoint)currentPos :(NSEvent *)event onPage:(int)pNum
{
    int i;
	BOOL didFind = NO;
    id image;
    Measure *measure;
    NSMutableArray *aVoice;
//	int fMeasure = [ firstMeasure];
    int lMeasure = [[pageList objectAtIndex:pNum] lastMeasure];
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *nEnumerator;
    [self clearEditListAndUpdate];
    while ((aVoice = [enumerator nextObject])) {
        for (i = 0; i <= lMeasure; i++) {
            measure = [aVoice objectAtIndex:i];
            if (![measure hidden]) {
                nEnumerator = [[measure noteList] objectEnumerator];
                while ((image = [nEnumerator nextObject])) {
					if ([image routineCode] == IMPORT_BPF) {					
						didFind = [image findAndAdjustMarker:currentPos:event onPage:pNum];
                        if (didFind) return YES;
					}
				}
			}
		}
	}
   	return NO;
}
/*******************************/
- (int)defaultBraceType
{
	return cBlock.braceType;
}
/*******************************/
- (setupBlock *)getCBlock { return &cBlock; }
/*******************************/
- (void)setCustomKeySig:(CustomKeySig *)cKS :(int)whichKS
{
	if (whichKS == 0) {
		if (customKeySig1) {
			customKeySig1 = nil;
		}
		customKeySig1 = [cKS copy];
	}
	else {
		if (customKeySig2) {
			customKeySig2 = nil;
		}
		customKeySig2 = [cKS copy];
	}
}
- (CustomKeySig *)customKeySig1 { return customKeySig1; }
- (CustomKeySig *)customKeySig2 { return customKeySig2; }
/*******************************/
/*******************************/
-(void)setCustomStaff:(NSMatrix *)buttons :(NSColor *)lc :(NSColor *)bc :(int)whichStaff
{
	switch (whichStaff) {
		case 0:
			if (customStaff1) {
				customStaff1 = nil;
			}
			customStaff1 = [[CustomStaff alloc] init];
			[customStaff1 setLineArrayFromButtons:buttons];
			[customStaff1 setLineColor:lc];
			[customStaff1 setBackgroundColor:bc];
			break;
			
		case 1:
			if (customStaff2) {
				customStaff2 = nil;
			}
			customStaff2 = [[CustomStaff alloc] init];
			[customStaff2 setLineArrayFromButtons:buttons];
			[customStaff2 setLineColor:lc];
			[customStaff2 setBackgroundColor:bc];
			break;
		case 2:
				if (customStaff3) {
				customStaff3 = nil;
			}
			customStaff3 = [[CustomStaff alloc] init];
			[customStaff3 setLineArrayFromButtons:buttons];
			[customStaff3 setLineColor:lc];
			[customStaff3 setBackgroundColor:bc];
			break;
			
		case 3:
			if (customStaff4) {
				customStaff4 = nil;
			}
			customStaff4 = [[CustomStaff alloc] init];
			[customStaff4 setLineArrayFromButtons:buttons];
			[customStaff4 setLineColor:lc];
			[customStaff4 setBackgroundColor:bc];
			break;
	}
			
}
/*******************************/
- (CustomStaff *)customStaff1 { return customStaff1; }
- (CustomStaff *)customStaff2 { return customStaff2; }
- (CustomStaff *)customStaff3 { return customStaff3; }
- (CustomStaff *)customStaff4 { return customStaff4; }

/*******************************/
- (void)addBPF:(id)bpfImage
{
	if (![bpfList containsObject:bpfImage]) [bpfList addObject:bpfImage];
}
/***************************/
- (void)removeFromBPFList:(id)bpfImage
{
	[bpfList removeObject:bpfImage];
}
/***************************/
- (void)quickBPFCheck
{
    id bpfImage;
    NSEnumerator *enum1 = [bpfList objectEnumerator];
    while ((bpfImage = [enum1 nextObject])) {
        if ([bpfImage routineCode] == IMPORT_BPF) {
			[bpfImage setX2FromBeatPos];
			[bpfImage setY2FromHeight];
		}
    }
}
/*******************************/
- (NSMutableArray *)bpfList { return bpfList; }	
/*******************************/
- (void)checkDurationBarsCrossingPage:(int)pageNumber
{
	id image, cNote;
	Measure *measure;
	int lastMeasure = [[pageList objectAtIndex:pageNumber] firstMeasure];
	int startPage = pageNumber <= 2 ? 0 : pageNumber - 1;
	int startMeasure = [[pageList objectAtIndex:startPage] firstMeasure];
	NSMutableArray *aVoice;
	NSEnumerator *enumerator = [voices objectEnumerator];
	NSEnumerator *nEnumerator, *vEnumerator, *cEnumerator;
	while ((aVoice = [enumerator nextObject])) {
		vEnumerator = [aVoice objectEnumerator];
		while ((measure = [vEnumerator nextObject])) {
			if ([measure measureNum] >= lastMeasure) break;
			if (![measure hidden] && [measure measureNum] >= startMeasure) {
				nEnumerator = [[measure noteList] objectEnumerator];
				while ((image = [nEnumerator nextObject])) {
					if (isAnyNote([image routineCode])) {
						if (isAChord([image routineCode])) {
							cEnumerator = [[image noteList] objectEnumerator];
							while ((cNote = [cEnumerator nextObject])) {
								if ([cNote drawsDuration]) {
									if ([cNote measureNum2] >= lastMeasure) {									
										[cNote drawPartialDurationBarFrom:lastMeasure];
									}
								}
							}
                            if ([image fermata] && [[image fermata] routineCode] == SYMBOLTRILL) {
                                 if ([[image fermata] crossesMeasure:lastMeasure]) {
                                     [[image fermata] drawPartialTrillLine:lastMeasure];
                                }
                            }
						}
						if ([image drawsDuration]) {
							if ([image measureNum2] >= lastMeasure) {
								[image drawPartialDurationBarFrom:lastMeasure];
							}
						}
                        if ([image fermata] && [[image fermata] routineCode] == SYMBOLTRILL) {
                            if ([[image fermata] crossesMeasure:lastMeasure]) {
                                [[image fermata] drawPartialTrillLine:lastMeasure];
                            }
                        }
					}
				}
			}
		}
	}	
}
/*******************************/
- (void)checkSplitGraphicsCrossingPage:(int)pageNumber
{
    id graphic;
    int fMeasure = [[pageList objectAtIndex:pageNumber] firstMeasure];
    int lMeasure = [[pageList objectAtIndex:pageNumber] lastMeasure];
    NSEnumerator *enum1 = [splitGraphicList objectEnumerator];
    while ((graphic = [enum1 nextObject])) {
        if ([graphic isSplit] == SPLIT_DECRESC && [graphic measureNum2] <= lMeasure && [graphic measureNum] > lMeasure) {
            [graphic drawImage];
        }
        else if ([graphic isSplitGraphic] && [graphic measureNum] < fMeasure && [graphic measureNum2] >= fMeasure) {
            [graphic drawImage];
        }
    }
}
/*******************************/
- (void)checkBPFsCrossingPage:(int)pageNumber
{
    id bpfImage;
	int fMeasure = [[pageList objectAtIndex:pageNumber] firstMeasure];
    NSEnumerator *enum1 = [bpfList objectEnumerator];
    while ((bpfImage = [enum1 nextObject])) {
        if ([bpfImage routineCode] == IMPORT_BPF) {
			if ([bpfImage measureNum] < fMeasure && [bpfImage measureNum2] >= fMeasure) {
				[bpfImage drawPartialBPFFrom:fMeasure];
			}
		}
	}
}
/*******************************/
- (void)checkFWDsCrossingPage:(int)pageNumber
{
	id fwdImage;
	int fMeasure = [[pageList objectAtIndex:pageNumber] firstMeasure];
	NSEnumerator *enum1 = [textList objectEnumerator];
	while ((fwdImage = [enum1 nextObject])) {
		if ([fwdImage routineCode] == AS_FWDTEXT || [fwdImage routineCode] == AS_GFWDTEXT || [fwdImage routineCode] == AS_LFWDTEXT) {
			if ([fwdImage measureNum] < fMeasure && [fwdImage measureNum2] >= fMeasure) {
				[fwdImage drawPartialFWDFrom:fMeasure];
			}
		}
	}
}
/*******************************/
- (void)checkGFWDInScroll
{
	id fwdImage;
	NSEnumerator *enum1 = [textList objectEnumerator];
	while ((fwdImage = [enum1 nextObject])) {
		if ([fwdImage routineCode] == AS_GFWDTEXT || [fwdImage routineCode] == AS_LFWDTEXT) {
			if ([fwdImage attachedWindow]) {
				[fwdImage adjustAttachedWindow];
			}
		}	
	}
}
/*******************************/
- (void)updateGFWDsThisPage
{
	int sMeasure = [CPAGE firstMeasure];
	int eMeasure = [CPAGE lastMeasure];
	id fwdImage;
	[self syncFromGFWDEditor]; // make sure we are updated...
	NSEnumerator *enum1 = [textList objectEnumerator];
	while ((fwdImage = [enum1 nextObject])) {
		if ([fwdImage routineCode] == AS_GFWDTEXT || [fwdImage routineCode] == AS_LFWDTEXT) {
			if ([fwdImage measureNum] >= sMeasure && [fwdImage measureNum]  <= eMeasure) {
				[fwdImage forceRedraw];
			}
		}
	}
}
/*******************************/
- (void)findKillForwardWith:(NSString *)name :(int *)endMeasure :(float *)endBeat
{
	float dur = 0.0;
	id fwdImage;
	NSString *newName = [[controller antescofoConverter] stripLFWDName:name :&dur];
	NSString *killText;
	NSEnumerator *enum1 = [textList objectEnumerator];
	if (dur > 0.0) {  // there needs to be a repeating duration...
		while ((fwdImage = [enum1 nextObject])) {
			if ([fwdImage routineCode] == AS_KILLFWDTEXT) {
				killText = [[controller antescofoConverter] stripGFWDName:[[(NWText *)fwdImage text] string] :&dur];
				if ([killText isEqualToString:newName]) {
					*endMeasure = [fwdImage measureNum];
					*endBeat = [fwdImage beatPos];
					return;
				}
			}			
		}
		*endMeasure = (int)[mInfoList count] - 1;
		*endBeat = (float)[[mInfoList lastObject] numBeats];
	}
}
/*******************************/
- (void)checkKillFwdMove:(NSString *)killString
{
	float dur;
	id fwdImage;
	NSString *loopString;
	NSString *newName = [[controller antescofoConverter] stripGFWDName:killString :&dur];
	NSEnumerator *enum1 = [textList objectEnumerator];
	while ((fwdImage = [enum1 nextObject])) {
		if ([fwdImage routineCode] == AS_LFWDTEXT) {
			loopString = [[controller antescofoConverter] stripLFWDName:[[(NWText *)fwdImage text] string] :&dur];
			if ([loopString isEqualToString:newName]) {
				[fwdImage forceRedraw];			
				[fwdImage calcFWDDuration];
				[fwdImage forceRedraw];
				return;
			}
		}
	}
}	
/*******************************/
- (void)lockThisObject:(KHTextView *)inText
{
	NSEnumerator *enum1 = [textList reverseObjectEnumerator];
	id textImage;
	while (( textImage = [enum1 nextObject])) {
		if ([textImage text] == [inText string] && ([textImage routineCode] == AS_GFWDTEXT || [textImage routineCode] == AS_LFWDTEXT)) {
			[textImage setIsLocked:YES];
			return;
		}
	}
}
/*******************************/
- (IBAction)sendBPFs:(id)sender
{
	[[controller converter ]convertAndSendBPFs:self];
}
/*******************************/
- (IBAction)showNetwork:(id)sender
{
	[controller showNetworkPortPanel:sender];
}
/*******************************/
- (BOOL)spatialScore { return spatialScore; }
- (void)setSpatialScore:(BOOL)yesOrNo 
{
	spatialScore = yesOrNo;
	if (spatialScore) {
		tempo = 60.0;
		measureNumberFormat = TIME_MEASURENUMBERS;
		startMeasureNumber = 0;		
	}
}
/*******************************/
- (void)removeFivosID:(NSMutableArray *)numbers
{
	NSMutableArray *eList = [controller editList];
	id note = nil;
	id nextNote;
	id num;
	int fID;
	NSEnumerator *enum1 = [numbers objectEnumerator];
	[[self pageView] unShowSelectedNotes];
	[eList removeAllObjects];
	while ((num = [enum1 nextObject])) {
		fID = [num intValue];
		if (fID) {
			note = [self findImageFromFivosID:fID];
			if (note) [eList addObject:note];
			if (isAnyNote([note routineCode])) {
				nextNote = [note tiedTo];
				while (nextNote) {
					[[controller editList] addObject:nextNote];
					nextNote = [nextNote tiedTo];
				}
			}
		}
	}
	[[controller editor] doCut];
}
/***********************************/
- (id)findImageFromFivosID:(int)fID
{
	id image, cNote;
	Measure *measure;
	NSMutableArray *aVoice;
	NSEnumerator *enumerator = [voices objectEnumerator];
	NSEnumerator *nEnumerator, *vEnumerator, *cEnumerator;
	while ((aVoice = [enumerator nextObject])) {
			vEnumerator = [aVoice objectEnumerator];
			while ((measure = [vEnumerator nextObject])) {
			if (![measure hidden]) {
				nEnumerator = [[measure noteList] objectEnumerator];
				while ((image = [nEnumerator nextObject])) {
					if (isAnyNoteOrRest([image routineCode])) {
						if (isAChord([image routineCode])) {
							cEnumerator = [[image noteList] objectEnumerator];
							while ((cNote = [cEnumerator nextObject])) {
								if ([cNote fivosID] == fID) return cNote;
							}
						}
						else if ([image fivosID] == fID) return image;
					}
				}
			}
		}
	}
	return nil;
}
/*********************************/
- (void)selectFivosID:(NSMutableArray *)numbers
{
	int fId;
	NSNumber *num;
	id note, nextNote;
	int pNum;
	NSMutableArray *eList = [controller editList];
	NSEnumerator *enum1 = [numbers objectEnumerator];
	[[self pageView] unShowSelectedNotes];
	[eList removeAllObjects];
	while ((num = [enum1 nextObject])) {
		fId = [num intValue];
		note = [self findImageFromFivosID:fId];
		if (note) [eList addObject:note];
		if (isAnyNote([note routineCode])) {
			nextNote = [note tiedTo];
			while (nextNote) {
				[[controller editList] addObject:nextNote];
				nextNote = [nextNote tiedTo];
			}
		}
	}
	if ([eList count]) {
		pNum = [[self findPageOfMeasure:[[eList objectAtIndex:0] measureNum]] pageNumber];
		[self jumpPage:pNum];
		[[self pageView] showSelectedNotes];
	}
}
/*********************************/
- (void)transposeFivosID:(int)distance :(NSMutableArray *)numbers
{
	int fId;
	NSNumber *num;
	id note, nextNote, image;
	NSMutableArray *eList = [controller editList];
	NSEnumerator *enum1 = [numbers objectEnumerator];
	[[self pageView] unShowSelectedNotes];
	[eList removeAllObjects];
	while ((num = [enum1 nextObject])) {
		fId = [num intValue];
		note = [self findImageFromFivosID:fId];
		if (note) [eList addObject:note];
		if (isAnyNote([note routineCode])) {
			nextNote = [note tiedTo];
			while (nextNote) {
				[[controller editList] addObject:nextNote];
				nextNote = [nextNote tiedTo];
			}
		}
	}
	if ([eList count]) {
	    [undoer setUndoType:TRANSPOSE_NOTES];
    	[[undoer undoObject] setTransInterval:distance];
     	NSEnumerator *enum2 = [eList objectEnumerator];
   		while ((image = [enum2 nextObject])) {
        	[undoer addNextImage:image];
   		 }
	    [[controller editor] performTranspose:eList :distance];
    	[[controller editor] setRedrawMeasures:eList];
	}
}
/*********************************/
- (void)slurFivosID:(NSMutableArray *)numbers
{
	int fId;
	NSNumber *num;
	id note, nextNote;
	NSMutableArray *eList = [controller editList];
	NSEnumerator *enum1 = [numbers objectEnumerator];
	[[self pageView] unShowSelectedNotes];
	[eList removeAllObjects];
	while ((num = [enum1 nextObject])) {
		fId = [num intValue];
		note = [self findImageFromFivosID:fId];
		if (note) [eList addObject:note];
		if (isAnyNote([note routineCode])) {
			nextNote = [note tiedTo];
			while (nextNote) {
				[[controller editList] addObject:nextNote];
				nextNote = [nextNote tiedTo];
			}
		}
	}
	[undoer setUndoType:ADD_IMAGE];
	[[controller editor] doSingleSlur];
	[[controller editor] setRedrawMeasures:eList];
}

/*********************************/
- (float)measurePortion :(int)whichPage :(int)whichMeasure
{
	Page *page = [pageList objectAtIndex:whichPage];
	int fMeasure = [page firstMeasure];
	int lMeasure = [page lastMeasure];
	int numMeasures = lMeasure - fMeasure + 1;
	if (whichMeasure >= fMeasure && whichMeasure <= lMeasure) {
		return ((float)(whichMeasure - fMeasure + 0.5) / (float)numMeasures);		
	}
	return 0.0; 
}	
/*********************************/
#define FINALE_ADJUST 4.0
- (void)adjustDynamicOffsets
{
	NSMutableArray *aVoice;
	Measure *aMeasure;
	System *system;
	id image;
	NSRect bounds;
	float xStart;
	NSEnumerator *enumerator = [voices objectEnumerator];
	NSEnumerator *vEnumerator, *nEnumerator;
	while ((aVoice = [enumerator nextObject])) {
		vEnumerator = [aVoice objectEnumerator];
		while ((aMeasure = [vEnumerator nextObject])) {
			if ([aMeasure isKindOfClass:[Measure class]]) {
				nEnumerator = [[aMeasure noteList] objectEnumerator];
				while ((image = [nEnumerator nextObject])) {
					if (isADynamic([image routineCode])) {
						system = [self findSystemFromMeasure:[image measureNum]];
						xStart = [system startOfMeasure:[image measureNum]];
						[image setx1:(xStart + [image xOffset] + FINALE_ADJUST)];
						[image setBeatPos:[self getBeatPosFromX:[image x1] inMeasure:[image measureNum]]];
						if ([image beatPos] < 0.065) {
							[image setx1:[system firstBeatPos:[image measureNum]]];
							[image setBeatPos:0.0];
						 } 
						[image setXOffset:0.0];
						bounds = [image getExtendedEraseRect];
					}
				}
			}
		}
	}
}
/***************************************/
- (void)adjustLineOffsets
{
	NSMutableArray *aVoice;
	Measure *aMeasure;
	id image;
	NSRect bounds;
//	float xStart;
	NSEnumerator *enumerator = [voices objectEnumerator];
	NSEnumerator *vEnumerator, *nEnumerator;
	while ((aVoice = [enumerator nextObject])) {
		vEnumerator = [aVoice objectEnumerator];
		while ((aMeasure = [vEnumerator nextObject])) {
			if ([aMeasure isKindOfClass:[Measure class]]) {
				nEnumerator = [[aMeasure noteList] objectEnumerator];
				while ((image = [nEnumerator nextObject])) {
					if ([image routineCode] == LINE || [image routineCode] == DIMTEXT || [image routineCode] == LINEHOR) {
						if ([image xOffset] != 0.0) {
//							xStart = [[self findSystemFromMeasure:[image measureNum]] startOfMeasure:[image measureNum]];
							[image setx1:[image x1] + [image xOffset]];
							[image setBeatPos:[self getBeatPosFromX:[image x1] inMeasure:[image measureNum]]];
							[image setXOffset:0.0];
							if (([image routineCode] == LINE || [image routineCode] == LINEHOR) && [image fillMethod] != 0) {
								[image setx2:([image x2] + (float)[image fillMethod])];
								[image setBeatPos2:[self getBeatPosFromX:[image x2] inMeasure:[image measureNum2]]];
							}
							bounds = [image getExtendedEraseRect];
						}
					}
				}
			}
		}
	}
}

/***************************************/
- (NWImage *)findLyricNoteAfter:(NWLyric *)lyric
{
	NWNote *note = nil;
	int startVoice = [lyric voiceNum];
	NSMutableArray *aVoice;
	Measure *aMeasure;
	int startMeasure = [lyric measureNum];
	int maxMeasure = (int)[mInfoList count];
	float beatPos = [lyric beatPos];
	aVoice = [voices objectAtIndex:startVoice];
	startMeasure = [lyric measureNum];
	while (note == nil && startMeasure < maxMeasure) {
		aMeasure = [aVoice objectAtIndex:startMeasure];
		note = [aMeasure nextNoteAfter:beatPos];
		startMeasure++;
		beatPos = -.01;
	}
	if (note) {
		while ([note startsTie] && [note tiedTo]) note = [note tiedTo];
	}
	return note;
}
/***************************************/
- (void)adjustAllLyrics
{
	NSMutableArray *aVoice;
	Measure *aMeasure;
	id image;
	NSEnumerator *enumerator = [voices objectEnumerator];
	NSEnumerator *vEnumerator, *nEnumerator;
	while ((aVoice = [enumerator nextObject])) {
		vEnumerator = [aVoice objectEnumerator];
		while ((aMeasure = [vEnumerator nextObject])) {
			if ([aMeasure isKindOfClass:[Measure class]]) {
				nEnumerator = [[aMeasure noteList] objectEnumerator];
				while ((image = [nEnumerator nextObject])) {
					if ([image routineCode] == LYRICS) {
						if ([image hasUnderscore]) {
							[image setUnderscoreTo:[self findLyricNoteAfter:image]];
						}
					}
				}
			}
		}
	}
}
/***************************************/
- (IBAction)toggleMeasureNumberFormat:(id)sender
{
	NSEnumerator *enum1 = [mInfoList objectEnumerator];
	MeasureInfo *mn;
	if (measureNumberFormat == REGULAR_MEASURENUMBERS) measureNumberFormat = TIME_MEASURENUMBERS;
	else if(measureNumberFormat == TIME_MEASURENUMBERS) measureNumberFormat = REGULAR_MEASURENUMBERS;
	while ((mn = [enum1 nextObject])) {
		if ([mn measureNumber]) [[mn measureNumber] setMeasureNumberFormat:measureNumberFormat];
	}
	[self display];
}
/***************************************/
- (void)setMuteTrack:(int)gNum to:(BOOL)state
{
	System *sys;
	Page *page;
	NSEnumerator *enum1 = [pageList objectEnumerator];
	NSEnumerator *enum2;
	muteTracks[gNum] = state;
	if (state == YES && soloTracks[gNum] == YES) {
		soloTracks[gNum] = NO;
		while ((page = [enum1 nextObject])) {
			enum2 = [[page systemList] objectEnumerator];
			while ((sys = [enum2 nextObject])) {
				[sys setMuteTrackWith:gNum to:state];
				[sys setSoloTrackWith:gNum to:NO];
			}
		}
	}
	else {
		while ((page = [enum1 nextObject])) {
			enum2 = [[page systemList] objectEnumerator];
			while ((sys = [enum2 nextObject])) {
				[sys setMuteTrackWith:gNum to:state];
			}
		}
	}
}
/***************************************/
- (void)setSoloTrack:(int)gNum to:(BOOL)state
{
	System *sys;
	Page *page;
	NSEnumerator *enum1 = [pageList objectEnumerator];
	NSEnumerator *enum2;
	soloTracks[gNum] = state;
	if (state == YES && muteTracks[gNum] == YES) {
		muteTracks[gNum] = NO;
		while ((page = [enum1 nextObject])) {
			enum2 = [[page systemList] objectEnumerator];
			while ((sys = [enum2 nextObject])) {
				[sys setSoloTrackWith:gNum to:state];
				[sys setMuteTrackWith:gNum to:NO];
			}
		}
	}
	else {
		while ((page = [enum1 nextObject])) {
			enum2 = [[page systemList] objectEnumerator];
			while ((sys = [enum2 nextObject])) {
				[sys setSoloTrackWith:gNum to:state];
			}
		}
	}
}
/***************************************/
- (void)updateMuteSoloButtonsOn:(Page *)page
{
	int i;
	for (i = 0; i < NEW_MAX_STAVES; ++i) {
		if (soloTracks[i]) [self setSoloTrack:i onPage:page to:YES];
		if (muteTracks[i]) [self setMuteTrack:i onPage:page to:YES];
	}
}
/***************************************/
- (void)setSoloTrack:(int)gNum onPage:(Page *)page to:(BOOL)state
{
	System *sys;
	NSEnumerator *enum2;
	enum2 = [[page systemList] objectEnumerator];
	while ((sys = [enum2 nextObject])) {
		[sys setSoloTrackWith:gNum to:state];
	}
}
/***************************************/
- (void)setMuteTrack:(int)gNum onPage:(Page *)page to:(BOOL)state
{
	System *sys;
	NSEnumerator *enum2;
	enum2 = [[page systemList] objectEnumerator];
	while ((sys = [enum2 nextObject])) {
		[sys setMuteTrackWith:gNum to:state];
	}
}
/***************************************/
- (BOOL)muteIsOnStaff:(int)gNum { return muteTracks[gNum]; }
- (BOOL)soloIsOnStaff:(int)gNum { return soloTracks[gNum]; }
- (BOOL)isCrescLocked { return [lockCrescButton state]; }
/***************************************/
- (BOOL)imageCrossesSystem:(id)image :(System *)sys
{
	int sNum, eNum;
	if (!isAGraphic([image routineCode])) return NO;
	else {
		if([image isSplit] == SPLIT_DECRESC) {
			sNum = [image measureNum2];
			eNum = [image measureNum];
		}
		else {
			sNum = [image measureNum];
			eNum = [image measureNum2];
		}
		if ([sys firstMeasure] > eNum) return NO; // before
		if ([sys lastMeasure] < sNum) return NO; // after
		return YES;
	}
}
/***************************************/
- (BOOL)imageCrossesMeasure:(id)image :(int)mNum
{
	int sNum, eNum;
	if (!isAGraphic([image routineCode])) return NO;
	else {
		if([image isSplit] == SPLIT_DECRESC) {
			sNum = [image measureNum2];
			eNum = [image measureNum];
		}
		else {
			sNum = [image measureNum];
			eNum = [image measureNum2];
		}
		if (mNum > eNum) return NO; // before
		if (mNum < sNum) return NO; // after
		return YES;
	}
}
/***************************************/
- (BOOL)imageCrossesSpan:(id)image :(int)startNum :(int)endNum
{
	int sNum, eNum;
	if (!isAGraphic([image routineCode])) return NO;
	else {
		if([image isSplit] == SPLIT_DECRESC) {
			sNum = [image measureNum2];
			eNum = [image measureNum];
		}
		else {
			sNum = [image measureNum];
			eNum = [image measureNum2];
		}
		if (sNum < startNum && eNum >= startNum) return YES;
		if (eNum > endNum && sNum <= endNum) return YES;
		return NO;
	}
}
/***************************************/
- (void)addSplitGraphic:(id)gImage
{
	if (![splitGraphicList containsObject:gImage]) [splitGraphicList addObject:gImage];
}
/***************************/
- (void)removeFromSplitGraphicList:(id)gImage
{
	[splitGraphicList removeObject:gImage];
}
/***************************/
- (void)quickSplitGraphicCheck
{
    NSMutableArray *copyArray = [[NSMutableArray alloc]  initWithCapacity:[splitGraphicList count]];
    [copyArray addObjectsFromArray:splitGraphicList];
	NSEnumerator *enum1 = [copyArray objectEnumerator];
	id gImage;
	while ((gImage = [enum1 nextObject])) {
		if (isAGraphic([gImage routineCode])) {
			[gImage adjustToSpine];
			[gImage adjustToStaff];
		}
	}
    [copyArray removeAllObjects];
}
/*******************************/
- (NSMutableArray *)splitGraphicList { return splitGraphicList; }	
/*******************************/
#define SCORE_TEMPO_RESOLUTION .25
#define SCORE_TEMPO_INC_PER_BEAT 4
#define NO_MEASURE -1
/***************************/
- (void)calcScoreDurations
{
    NSEnumerator *mEnumerator = [mInfoList objectEnumerator];
	MeasureInfo *mInfo;
	float bMult;
	float tempoMult = 1.0;
	int mNum = 0;
	int prevMNum = -1;
	float startTime = 0.0;
	[tempoList removeAllObjects];
	[timeList removeAllObjects];
	if (![self shouldUseTempoMap]) {
		[tempoList addObject:[NSNumber numberWithFloat:tempo]];
		
		[timeList addObject:[NSNumber numberWithFloat:0.0]];
	}
	else {
		while ((mInfo = [mEnumerator nextObject])) {	
			tempoMult = [mInfo tempoMultiplier];
			bMult = [mInfo beatMultiplier];		
			[self calcTempoChangesIn:mNum :prevMNum at:startTime with:bMult];
			startTime += [mInfo realFullMeasureDur];
			prevMNum = mNum;
			mNum++;
		}
	}
	mEnumerator = [mInfoList objectEnumerator];
	startTime = 0.0;
	float endTime = 0.0;
	float startBeatTime = 0.0;
	float endBeatTime = 0.0;	
	while ((mInfo = [mEnumerator nextObject])) {	
		tempoMult = [mInfo tempoMultiplier];
		endBeatTime = [mInfo realFullMeasureDur] + startBeatTime;
		endTime = [self calculateDurationBetween:startBeatTime :endBeatTime] + startTime;
		[mInfo setScoreDurations:startTime :endTime];
		startBeatTime = endBeatTime;
		startTime = endTime;
	}
	
}
/***************************/
- (float)calculateDurationBetween:(float)startBeatTime :(float)endBeatTime
{
	NSEnumerator *enum1 = [tempoList objectEnumerator];
	NSEnumerator *enum2 = [timeList objectEnumerator];
	float cTempo, cTime;
	NSNumber *aTime, *aTempo;
	float result = 0.0;
	float prevBeatLoc = startBeatTime;
	if ([tempoList count]) {
		cTempo = [[enum1 nextObject] floatValue];
		cTime = [[enum2 nextObject] floatValue];
		if ([tempoList count] < 2) return (endBeatTime - startBeatTime) * 60.0 / cTempo;
		while ((aTime = [enum2 nextObject])) {
			aTempo = [enum1 nextObject];
			if ([aTime floatValue] >= endBeatTime) {
				result += (endBeatTime - prevBeatLoc) * 60.0 / cTempo;
				return result;
			}
			else if ([aTime floatValue] > prevBeatLoc && [aTime floatValue] <= endBeatTime) {
				result += ([aTime floatValue] - prevBeatLoc) * 60.0 / cTempo;
				prevBeatLoc = [aTime floatValue];
			}
			cTempo = [aTempo floatValue];
		}
		return (endBeatTime - startBeatTime) * 60.0 / cTempo; 
	}
	return result;
}
/***************************/
- (void)createInterpolationForDisplay:(int)interpStart :(int)mNum at:(float)time with:(float)bMult startingBeat:(float)sBeat
{
	float maxBeats = [[mInfoList objectAtIndex:mNum] numBeats];
	float newTempo, bNum;
	register int i;
	newTempo = [self interpolateBetween:interpStart-1 and:interpStart with:mNum :sBeat];
	bNum = sBeat * bMult;
	[tempoList addObject:[NSNumber numberWithFloat:newTempo]];
	[timeList addObject:[NSNumber numberWithFloat:(time + bNum)]];
	for (i = (sBeat * SCORE_TEMPO_INC_PER_BEAT) + 1; i < maxBeats * SCORE_TEMPO_INC_PER_BEAT; i++) {
		interpStart = [self findTempoInterp:mNum :(i * SCORE_TEMPO_RESOLUTION) :[self shouldUseTempoMap]];
		if (interpStart != NO_MEASURE) {
			newTempo = [self interpolateBetween:interpStart-1 and:interpStart with:mNum :i*SCORE_TEMPO_RESOLUTION];
			bNum = (i * SCORE_TEMPO_RESOLUTION) * bMult;
			[tempoList addObject:[NSNumber numberWithFloat:newTempo]];
			[timeList addObject:[NSNumber numberWithFloat:(time + bNum)]];
		}
		else {
			newTempo = [self getTempoAt:mNum :i*SCORE_TEMPO_RESOLUTION :[self shouldUseTempoMap]];		
			bNum = (i * SCORE_TEMPO_RESOLUTION) * bMult;
			[tempoList addObject:[NSNumber numberWithFloat:newTempo]];
			[timeList addObject:[NSNumber numberWithFloat:(time + bNum)]];
			break;
		}
	}
}
/***************************/
- (void)checkNextTempoForDisplay:(int)mCounter :(float)startTime :(int)mNum :(float)bMult
{
	float realBeat = [self getTempoBeat:mCounter] - 1.0;
	float bNum = realBeat * bMult;
	float aTempo = [self getModifiedTempoTempo:mCounter];
	
	if (mCounter+1 < MAX_TEMPO_LIST3 && [self getMapType:mCounter] != 0 && realBeat != 0.0) {
		[self createInterpolationForDisplay:mCounter+1 :mNum at:startTime with:bMult startingBeat:realBeat];
	}
	else {
		if (aTempo) {
			[tempoList addObject:[NSNumber numberWithFloat:(float)aTempo]];
			[timeList addObject:[NSNumber numberWithFloat:(startTime + bNum)]];
		}
	}
}
/***************************/
- (void)calcTempoChangesIn:(int)mNum :(int)pNum at:(float)time with:(float)bMult
{
	float aTempo;
	int interpStart = [self findTempoInterp:mNum :0.0 :[self shouldUseTempoMap]];
	int mCounter = [self findTempoInMeasure:mNum :[self shouldUseTempoMap]];
	if (interpStart != NO_MEASURE) {		
		[self createInterpolationForDisplay:interpStart :mNum at:time with:bMult startingBeat:0.0];
	}
	else if (mCounter != NO_MEASURE) {
		[self checkNextTempoForDisplay:mCounter :time :mNum :bMult];
		mCounter++;
/* we only need to put in discrete tempo changes since any interpolations will already be generated by the method above... */
		while (mCounter < MAX_TEMPO_LIST3 && mNum == ([self getTempoMeasure:mCounter] - 1) && [self getMapType:mCounter-1] == 0) {
			[self checkNextTempoForDisplay:mCounter :time :mNum :bMult];
			mCounter++;
		}
	}
	else if (mNum != pNum + 1) {
		aTempo = [self getTempoAt:mNum :0.0 :[self shouldUseTempoMap]];
		[tempoList addObject:[NSNumber numberWithFloat:aTempo]];
		[timeList addObject:[NSNumber numberWithFloat:time]];
	}
}
/***************************/
- (void)setDurationsNeedUpdating:(BOOL)yesOrNo { durationsNeedUpdating = yesOrNo; }
/***************************/
- (void)checkScoreDurations
{
	if (durationsNeedUpdating) {
		[self calcScoreDurations];
		durationsNeedUpdating = NO;
	}
}
/***************************/
- (NSButton *)lockCrescButton { return lockCrescButton; }
/***************************/
- (void)autoChangeTempoNote:(int)whichNote
{
	[(NSButton *)tempoNoteButton setTag:whichNote];
	switch (whichNote) {
		case TEMPO_HNOTEDOT:
			[tempoNoteButton setImage:[NSImage imageNamed:@"note0.tif"]]; break;
		case TEMPO_HNOTE:
			[tempoNoteButton setImage:[NSImage imageNamed:@"note1.tif"]]; break;
		case TEMPO_QNOTEDOT:
			[tempoNoteButton setImage:[NSImage imageNamed:@"note2.tif"]]; break;
		case TEMPO_QNOTE:
			[tempoNoteButton setImage:[NSImage imageNamed:@"note3.tif"]]; break;
		case TEMPO_ENOTEDOT:
			[tempoNoteButton setImage:[NSImage imageNamed:@"note4.tif"]]; break;
		case TEMPO_ENOTE:
			[tempoNoteButton setImage:[NSImage imageNamed:@"note5.tif"]]; break;
		case TEMPO_SNOTEDOT:
			[tempoNoteButton setImage:[NSImage imageNamed:@"note6.tif"]]; break;
		case TEMPO_SNOTE:
			[tempoNoteButton setImage:[NSImage imageNamed:@"note7.tif"]]; break;
		default:
			[tempoNoteButton setImage:[NSImage imageNamed:@"note3.tif"]]; break;			
	}
	[self setSecondTempoDisplay:[scoreTempoOutlet floatValue]];									
}
/***************************/
- (void)setSecondTempoDisplay:(float)aTempo
{
	NSInteger tag = [(NSButton *)tempoNoteButton tag];
    float alteredTempo = aTempo;
    switch (tag) {
        case TEMPO_HNOTEDOT: alteredTempo = aTempo / 3.0; break;
        case TEMPO_HNOTE: alteredTempo = aTempo  / 2.0; break;
        case TEMPO_QNOTEDOT: alteredTempo = aTempo / 1.5; break;
        case TEMPO_QNOTE:  alteredTempo = aTempo ; break;
        case TEMPO_ENOTEDOT: alteredTempo = aTempo / .75; break;
        case TEMPO_ENOTE: alteredTempo = aTempo /  .5; break;
        case TEMPO_SNOTEDOT: alteredTempo = aTempo / .375; break;
        case TEMPO_SNOTE: alteredTempo = aTempo / .25; break;
        default: alteredTempo = aTempo;
    }
    playbackTempo = alteredTempo;
    [tempoNoteOutlet setIntValue:alteredTempo];
    [controller updateTempoFromScore:aTempo :(int)tag];
}
/***************************/
- (void)deleteExtraPagesAfter:(int)lastMeasure
{
	int firstMeasure = [[pageList lastObject] firstMeasure];
	while (firstMeasure > lastMeasure) {
		[self deletePage:(int)[pageList count] - 1];
		firstMeasure = [[pageList lastObject] firstMeasure];	
	}	
}
/***************************/
- (void)checkSplitGraphicsInDelete:(int)start :(int)end
{
	id image;
	NSEnumerator *enum1 = [splitGraphicList reverseObjectEnumerator];
	NSMutableArray *imagesToRemove = [NSMutableArray array];	
	while ((image = [enum1 nextObject])) {
		if ([image measureNum] >= start && [image measureNum] <= end) {
			[imagesToRemove addObject:image];
		}
	}
	[splitGraphicList removeObjectsInArray:imagesToRemove];	
}
/******************************/
/******************************/
/******************************/
/******************************/
/******************************/
- (BOOL)autoCautionaryTimeSig { return autoCautionaryTimeSig; }
- (BOOL)autoCautionaryKeySig { return autoCautionaryKeySig; }
- (void)setAutoCautionaryTimeSig:(BOOL)yesOrNo { autoCautionaryTimeSig = yesOrNo; }
- (void)setAutoCautionaryKeySig:(BOOL)yesOrNo { autoCautionaryKeySig = yesOrNo; }
/******************************/
- (void)checkCautionaryTimeSigs:(System *)start
{
	System *last = [self nextSystem:start];
	if (last) [self checkCautionaryTimeSigsFrom:start to:last];
}
/******************************/
- (void)checkCautionaryKeySigs:(System *)start
{
	System *last = [self nextSystem:start];
	if (last) [self checkCautionaryKeySigsFrom:start to:last];
}	
/******************************/
- (void)checkCautionaryTimeSigsFrom:(System *)start
{
	System *last = [self lastSystemInScore];
	[self checkCautionaryTimeSigsFrom:start to:last];
}
/******************************/
- (void)checkCautionaryKeySigsFrom:(System *)start
{
	System *last = [self lastSystemInScore];
	[self checkCautionaryKeySigsFrom:start to:last];
}
/******************************/
- (void)checkCautionaryTimeSigs
{
	System *system, *prevSystem;
	int encodeNum, encodeDenom;
	MeasureInfo *last, *first;
	if (autoCautionaryTimeSig) {
		prevSystem = [[[pageList objectAtIndex:0] systemList] objectAtIndex:0];
		system = [self nextSystem:prevSystem];
		while (system != nil) {
			if ([prevSystem hideCautionaryTimeSig] == NO) {
				last = [mInfoList objectAtIndex:[prevSystem lastMeasure]];
				first = [mInfoList objectAtIndex:[system firstMeasure]];
				encodeNum = [last encodeNum];
				encodeDenom = [last encodeDenom];
				if ((encodeNum != [first encodeNum] || encodeDenom != [first encodeDenom]) && [first displayTimeSig]) {
					if (![prevSystem displayCautionaryTimeSig]) {
						[prevSystem createCautionaryTimeSigWith:first];
						[prevSystem setDisplayCautionaryTimeSig:YES];
					}
				}
				else {
					if ([prevSystem displayCautionaryTimeSig]) {		
						[prevSystem removeCautionaryTimeSig];
						[prevSystem setDisplayCautionaryTimeSig:NO];
					}
				}
			}
			prevSystem = system;
			system = [self nextSystem:prevSystem];
		}
	}
}
/******************************/
- (void)checkCautionaryKeySigs
{
	System *system, *prevSystem;
	int lastType;
	MeasureInfo *last, *first;
	if (autoCautionaryKeySig) {
		prevSystem = [[[pageList objectAtIndex:0] systemList] objectAtIndex:0];
		system = [self nextSystem:prevSystem];
		while (system != nil) {
			if ([prevSystem hideCautionaryKeySig] == NO) {
				last = [mInfoList objectAtIndex:[prevSystem lastMeasure]];
				first = [mInfoList objectAtIndex:[system firstMeasure]];
				lastType = [last topKeySig];
				if (lastType != [first topKeySig]) { 
					if (![prevSystem displayCautionaryKeySig]) {
						[prevSystem createCautionaryKeySigWith:first];
						[prevSystem setDisplayCautionaryKeySig:YES];
					}
				}
				else {
					if ([prevSystem displayCautionaryKeySig]) {		
						[prevSystem removeCautionaryKeySig];
						[prevSystem setDisplayCautionaryKeySig:NO];
					}
				}
			}
			prevSystem = system;
			system = [self nextSystem:prevSystem];
		}
	}
}
/******************************/
- (void)checkCautionaryTimeSigsFrom:(System *)prevSystem to:(System *)end
{
	System *system = [self nextSystem:prevSystem];
	int encodeNum, encodeDenom;
	MeasureInfo *last, *first;
	if (autoCautionaryTimeSig) {
		while (system != nil) {
			if ([prevSystem hideCautionaryTimeSig] == NO) {
				last = [mInfoList objectAtIndex:[prevSystem lastMeasure]];
				first = [mInfoList objectAtIndex:[system firstMeasure]];
				encodeNum = [last encodeNum];
				encodeDenom = [last encodeDenom];
				if ((encodeNum != [first encodeNum] || encodeDenom != [first encodeDenom]) && [first displayTimeSig]) {
					if (![prevSystem displayCautionaryTimeSig]) {
						[prevSystem createCautionaryTimeSigWith:first];
						[prevSystem setDisplayCautionaryTimeSig:YES];
					}
				}
				else {
					if ([prevSystem displayCautionaryTimeSig]) {		
						[prevSystem removeCautionaryTimeSig];
						[prevSystem setDisplayCautionaryTimeSig:NO];
					}
				}
			}
			prevSystem = system;
			system = [self nextSystem:prevSystem];
		}
	}
}
/******************************/
- (void)checkCautionaryKeySigsFrom:(System *)prevSystem to:(System *)end
{
	int lastType;
	MeasureInfo *last, *first;
	System *system;
	if (autoCautionaryKeySig) {
		system = [self nextSystem:prevSystem];
		while (system != nil) {
			if ([prevSystem hideCautionaryKeySig] == NO) {
				last = [mInfoList objectAtIndex:[prevSystem lastMeasure]];
				first = [mInfoList objectAtIndex:[system firstMeasure]];
				lastType = [last topKeySig];
				if (lastType != [first topKeySig]) {  //topKeySig
					if (![prevSystem displayCautionaryKeySig]) {
						[prevSystem createCautionaryKeySigWith:first];
						[prevSystem setDisplayCautionaryKeySig:YES];
					}
				}
				else {
					if ([prevSystem displayCautionaryKeySig]) {		
						[prevSystem removeCautionaryKeySig];
						[prevSystem setDisplayCautionaryKeySig:NO];
					}
				}
			}
			prevSystem = system;
			system = [self nextSystem:prevSystem];
		}
	}
}
/******************************/
- (void)adjustStaffLabelsBeginning:(System *)start withOffset:(float)offset
{
	while (start != nil) {
		[start adjustThisSystemLabel:offset];
		start = [self nextSystem:start];
	}
	[self updateCache];
}
/******************************/
- (void)addGraphicalBarlines
{
	NSEnumerator *enum1, *enum2, *enum3, *enum4;
	Page *page;
	NWMoveableBarline *cImage;
	System *system;
	MSpine *spine;
	NWStaff *staff;
	int voiceNum, mNum;
	float beatPos, xPos;
	enum1 = [pageList objectEnumerator];
	while ((page = [enum1 nextObject])) {
		enum2 = [[page systemList] objectEnumerator];
		while ((system = [enum2 nextObject])) {
			enum3 = [[system staffList] objectEnumerator];
			while ((staff = [enum3 nextObject])) {
				enum4 = [[system systemSpine] objectEnumerator];
				while ((spine = [enum4 nextObject])) {
					cImage = [[NWMoveableBarline alloc] init];
					[cImage setRoutineCode:MOVEBARLINE];
					[cImage setPointSize:[staff pointSize]];
					[cImage setStaffAssoc:staff];
					[cImage sety1:[staff top]];
					[cImage sety2:[staff bottom]];
					[cImage setNAScore:self];
					[cImage setImageID:[self nextID]];
					beatPos = ((float)[spine numBeats]);  // right on the barline...
					mNum = [spine measureNum];
					[cImage setBeatPos:beatPos];
					[cImage setMeasureNum:mNum];
					[cImage setSteps:8];
					[cImage setSteps2:0];
					xPos = [self getXPosFromBeatPos:beatPos inMeasure:[spine measureNum]];
					[cImage setx1:xPos];
					voiceNum = ([staff gStaffNum] * voicesPerStaff);
					[[[voices objectAtIndex:voiceNum] objectAtIndex:mNum] addImage:cImage];

				}
			}		
		}
	}
	[self updateCache];
}
/***********************/
- (IBAction)clearMuteButtons:(id)sender
{
	NSEnumerator *enum1 = [pageList objectEnumerator];
	Page *page;
	int i;
	int numStaves = (int)[voices count] / voicesPerStaff;
	for (i = 0; i < numStaves; ++i) muteTracks[i] = NO;
	while ((page = [enum1 nextObject])) {
		for (i = 0; i < numStaves; ++i) {
			[self setMuteTrack:i onPage:page to:NO];
		}
	}
}
/***********************/
- (IBAction)clearSoloButtons:(id)sender
{
	NSEnumerator *enum1 = [pageList objectEnumerator];
	Page *page;
	int i;
	int numStaves = (int)[voices count] / voicesPerStaff;
	for (i = 0; i < numStaves; ++i) soloTracks[i] = NO;
	while ((page = [enum1 nextObject])) {
		for (i = 0; i < numStaves; ++i) {
			[self setSoloTrack:i onPage:page to:NO];
		}
	}
}
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
#define TRACK_WIDTH 345.0
#define TRACK_HEIGHT 860.0

- (IBAction)showTracks:(id)sender
{
    if ([popupDirection state])
        [trackPopover showRelativeToRect:[sender bounds] ofView:sender preferredEdge:NSMaxXEdge];
    else
        [trackPopover showRelativeToRect:[sender bounds] ofView:sender preferredEdge:NSMinXEdge];

}

#define TEMPO_WIDTH 266.0
#define TEMPO_HEIGHT 560.0
/***********************/
- (IBAction)showTempoMap:(id)sender
{
    if ([popupDirection state])
        [tempoPopover showRelativeToRect:[sender bounds] ofView:sender preferredEdge:NSMaxXEdge];
    else
        [tempoPopover showRelativeToRect:[sender bounds] ofView:sender preferredEdge:NSMinXEdge];

}
/***********************/
/***************************/
- (BOOL)shouldUseTempoMap
{
	return [(NSButton *)useTempoMap state];
}
/***************************/
- (id)useTempoMap { return useTempoMap; }
- (id)tempoAllOutlet { return tempoAllOutlet; }
- (id)tempoAll2Outlet{ return tempoAll2Outlet; }
- (id)tempoAll3Outlet { return tempoAll3Outlet; }
- (id)tempoNoteMatrix { return tempoNoteMatrix;}
- (id)tempoNote2Matrix { return tempoNote2Matrix; }
- (id)tempoNote3Matrix { return tempoNote3Matrix; }
- (id)tempoMapPathOutlet { return tempoMapPathOutlet; }
- (id)tempoMapPath2Outlet { return tempoMapPath2Outlet; }
- (id)tempoMapPath3Outlet { return tempoMapPath3Outlet; }
/*******************************/
- (IBAction)sortTempoMap:(id)sender
{
	int i, j, mNum, smallest;
	float bPos, minValue, checkValue;
	for (i = 1; i < MAX_TEMPO_LIST3-1; i++) {
		mNum = [self getTempoMeasure:i];
		bPos = [self getTempoBeat:i];
		if (mNum == 0) mNum = MAP_ZERO_VALUE;
		minValue = (mNum * MAP_MAX_BEATS) + bPos;
		smallest = 0;
		for (j = i + 1; j < MAX_TEMPO_LIST3; j++) {
			mNum = [self getTempoMeasure:j];
			bPos = [self getTempoBeat:j];
			if (mNum == 0) mNum = MAP_ZERO_VALUE;
			checkValue = (mNum * MAP_MAX_BEATS) + bPos;
			if (checkValue < minValue) {
				smallest = j;
				minValue = checkValue;
			}
		}
		if (smallest) [self tempoSwap:i :smallest];
	}
}
/*******************************/
- (IBAction)clearTempoMap:(id)sender
{
	register int index;
	for (index = 0; index < MAX_TEMPO_LIST; ++index) {
		if (index < MAX_TEMPO_LIST - 1) {
			[[tempoMapPathOutlet cellAtRow:index column:0] setState:YES];
			[[tempoMapPathOutlet cellAtRow:index column:1] setState:NO];
			[[tempoMapPathOutlet cellAtRow:index column:2] setState:NO];
			[[tempoMapPathOutlet cellAtRow:index column:3] setState:NO];
			[[tempoMapPathOutlet cellAtRow:index column:4] setState:NO];
		}
		[[tempoMapPath2Outlet cellAtRow:index column:0] setState:YES];
		[[tempoMapPath3Outlet cellAtRow:index column:0] setState:YES];
		[[tempoMapPath2Outlet cellAtRow:index column:1] setState:NO];
		[[tempoMapPath3Outlet cellAtRow:index column:1] setState:NO];
		[[tempoMapPath2Outlet cellAtRow:index column:2] setState:NO];
		[[tempoMapPath3Outlet cellAtRow:index column:2] setState:NO];
		[[tempoMapPath2Outlet cellAtRow:index column:3] setState:NO];
		[[tempoMapPath3Outlet cellAtRow:index column:3] setState:NO];
		[[tempoMapPath2Outlet cellAtRow:index column:4] setState:NO];
		[[tempoMapPath3Outlet cellAtRow:index column:4] setState:NO];
		[[tempoNoteMatrix cellAtRow:index column:0] selectItemAtIndex:TEMPO_QNOTE];
		[[tempoNote2Matrix cellAtRow:index column:0] selectItemAtIndex:TEMPO_QNOTE];
		[[tempoNote3Matrix cellAtRow:index column:0] selectItemAtIndex:TEMPO_QNOTE];
		if (index > 0) {
			[[tempoAllOutlet cellAtRow:index column:TEMPO_M_COL] setIntValue:0];
			[[tempoAllOutlet cellAtRow:index column:TEMPO_B_COL] setFloatValue:1.0];
			[[tempoAllOutlet cellAtRow:index column:TEMPO_T_COL] setFloatValue:0];
		}
		[[tempoAll2Outlet cellAtRow:index column:TEMPO_M_COL] setIntValue:0];
		[[tempoAll3Outlet cellAtRow:index column:TEMPO_M_COL] setIntValue:0];
		[[tempoAll2Outlet cellAtRow:index column:TEMPO_B_COL] setFloatValue:1.0];
		[[tempoAll3Outlet cellAtRow:index column:TEMPO_B_COL] setFloatValue:1.0];
		[[tempoAll2Outlet cellAtRow:index column:TEMPO_T_COL] setFloatValue:0];
		[[tempoAll3Outlet cellAtRow:index column:TEMPO_T_COL] setFloatValue:0];
	}
}
/*******************************/
/***************************/
- (int)getTempoNoteType:(int)index
{
	if (index < MAX_TEMPO_LIST) return (int)[[[tempoNoteMatrix cellAtRow:index column:0] selectedItem] tag];
	else if (index < MAX_TEMPO_LIST2) return (int)[[[tempoNote2Matrix cellAtRow:index-MAX_TEMPO_LIST column:0] selectedItem] tag];
	else return (int)[[[tempoNote3Matrix cellAtRow:index-MAX_TEMPO_LIST2 column:0] selectedItem] tag];
}
/***************************/
- (void)setTempoNoteType:(int)index :(int)tag
{
	NSMatrix *withOutlet = tempoNoteMatrix;
	if (index >= MAX_TEMPO_LIST2) {
		withOutlet = tempoNote3Matrix;
		index -= MAX_TEMPO_LIST2;
	}
	else if (index >= MAX_TEMPO_LIST) {
		withOutlet = tempoNote2Matrix;
		index -= MAX_TEMPO_LIST;
	}
	[[withOutlet cellAtRow:index column:0] selectItemWithTag:tag];
}
/***************************/
- (int)getMapType:(int)index
{
	if (index < MAX_TEMPO_TYPES) {
		if ([(NSButton *)[tempoMapPathOutlet cellAtRow:index column:0] state]) return 0;
		if ([(NSButton *)[tempoMapPathOutlet cellAtRow:index column:1] state]) return 1;
		if ([(NSButton *)[tempoMapPathOutlet cellAtRow:index column:2] state]) return 2;
		if ([(NSButton *)[tempoMapPathOutlet cellAtRow:index column:3] state]) return 3;
		if ([(NSButton *)[tempoMapPathOutlet cellAtRow:index column:4] state]) return 4;
		return 0;
	}
	else if (index < MAX_TEMPO_TYPES2) {
		if ([(NSButton *)[tempoMapPath2Outlet cellAtRow:index-MAX_TEMPO_TYPES column:0] state]) return 0;
		if ([(NSButton *)[tempoMapPath2Outlet cellAtRow:index-MAX_TEMPO_TYPES column:1] state]) return 1;
		if ([(NSButton *)[tempoMapPath2Outlet cellAtRow:index-MAX_TEMPO_TYPES column:2] state]) return 2;
		if ([(NSButton *)[tempoMapPath2Outlet cellAtRow:index-MAX_TEMPO_TYPES column:3] state]) return 3;
		if ([(NSButton *)[tempoMapPath2Outlet cellAtRow:index-MAX_TEMPO_TYPES column:4] state]) return 4;
		return 0;
	}
	else {
		if ([(NSButton *)[tempoMapPath3Outlet cellAtRow:index-MAX_TEMPO_TYPES2 column:0] state]) return 0;
		if ([(NSButton *)[tempoMapPath3Outlet cellAtRow:index-MAX_TEMPO_TYPES2 column:1] state]) return 1;
		if ([(NSButton *)[tempoMapPath3Outlet cellAtRow:index-MAX_TEMPO_TYPES2 column:2] state]) return 2;
		if ([(NSButton *)[tempoMapPath3Outlet cellAtRow:index-MAX_TEMPO_TYPES2 column:3] state]) return 3;
		if ([(NSButton *)[tempoMapPath3Outlet cellAtRow:index-MAX_TEMPO_TYPES2 column:4] state]) return 4;
		return 0;
	}
	return 0;
}
/***************************/
extern float globalTempoMult;
/***************************/
- (float)interpolateBetween:(int)index1 and:(int)index2 with:(int)mNum :(float)bPos
{
	float totalDur, partialDur, bPos1, bPos2, newTempo, value;
	int tempo1, tempo2, mNum1, mNum2;
	int tempoPath = [self getMapType:index2-1];
	tempo1 = [self getModifiedTempoTempo:index1];
	tempo2 = [self getModifiedTempoTempo:index2];	
	newTempo = tempo1;
	if (tempoPath == TEMPO_JUMP) return tempo1 * globalTempoMult;
	if (tempo2 == 0) return tempo1 * globalTempoMult;
	mNum1 = [self getTempoMeasure:index1] - 1;
	mNum2 = [self getTempoMeasure:index2] - 1;
	bPos1 = [self getTempoBeat:index1] - 1.0;
	bPos2 = [self getTempoBeat:index2] - 1.0;
	totalDur = [[controller editor] calcExDurFrom:mNum1 :bPos1 to:mNum2 :bPos2 inScore:self];
	partialDur = [[controller editor] calcExDurFrom:mNum1 :bPos1 to:mNum :bPos inScore:self];
	if (totalDur == 0.0 || partialDur == 0.0) return tempo1;
	if (tempo1 == tempo2) return tempo1;
	if (tempoPath == TEMPO_LINEAR)
		newTempo = ((partialDur / totalDur) * (tempo2 - tempo1)) + tempo1;
	else if (tempoPath == TEMPO_EXP1) 
		newTempo = (pow((double)(partialDur / totalDur), 2.0) * (tempo2 - tempo1)) + tempo1;
	else if (tempoPath == TEMPO_EXP2) 
		newTempo = ((pow(1.0-(partialDur / totalDur), 2.0)) * (tempo1 - tempo2)) + tempo2;
	else if (tempoPath == TEMPO_SIGM) { // sigmoid 1/(1+5^(-3x))
		if (partialDur == 0.0) newTempo = tempo1;
		else if (partialDur == totalDur) newTempo = tempo2;
		else {
			value = ((partialDur / totalDur) * 2) - 1.0;
			value = (1.0 / (1 + pow(5.0, -3*value)));
			newTempo = (value * (tempo2 - tempo1)) + tempo1;
		}
	}
	return (newTempo * globalTempoMult);	// Interpolation..... modified.
}
/***************************/
- (float)getTempoAtDurationPos:(float)dur
{
	int measureNum = 0;
	float beatPos = [[controller editor] calcNewPos:&measureNum with:dur];
	return [self getTempoAt:measureNum :beatPos :[self shouldUseTempoMap]];
}
/***************************/
- (float)getTempoAt:(int)mNum :(float)bPos :(BOOL)engaged;
{
	int mCounter = 0;
	if (engaged) {
		while (mCounter < MAX_TEMPO_LIST3 && [self getTempoMeasure:mCounter] != 0) {
			if ([self getTempoMeasure:mCounter] - 1 > mNum) {
				return [self interpolateBetween:mCounter-1 and:mCounter with:mNum :bPos];  // KAH removed the globalTempoMult here...
			}
			else if ([self getTempoMeasure:mCounter] - 1 == mNum) {
				if (([self getTempoBeat:mCounter] - 1.0) > bPos) {
					return [self interpolateBetween:mCounter-1 and:mCounter with:mNum :bPos]; // KAH removed the globalTempoMult here..
				}
			}
			mCounter++;
		}
		//       return (float)[self getTempoTempo:mCounter-1];
		return [self getModifiedTempoTempo:mCounter-1] * globalTempoMult;
	}	
	return [[controller tempoOutlet] floatValue] * globalTempoMult;
}
/***************************/
- (int)findTempoNoteInMeasure:(int)mNum :(BOOL)engaged
{
	int mCounter = 0;
	if (mNum == 0) return [self getTempoNoteType:0];
	if (engaged) {
		while (mCounter < MAX_TEMPO_LIST3 && [self getTempoMeasure:mCounter] != 0) {
			if ([self getTempoMeasure:mCounter] - 1 > mNum) return [self getTempoNoteType:mCounter-1];
			else if ([self getTempoMeasure:mCounter] - 1 == mNum &&
					 ([self getTempoBeat:mCounter] - 1.0) == 0.0) return [self getTempoNoteType:mCounter];
			mCounter++;
		}
	}
	return TEMPO_QNOTE;
}
/***************************/
// CHECK ANY IRRATIONAL TIME SIGS
- (void)addModifiedTempoFrom:(int)sMeasure :(int)eMeasure withDelay:(float)delay :(perfList *)perfArray
{
	int mNum = sMeasure;
	int prevMNum = sMeasure - 1;
	int prevNoteType = [self getTempoNoteType:0];
	Player *player = [controller player];
	int i = 0;
	float bMult;
	float startTime = 0.0;
	float prevTempoMult = 1.0;
	MeasureInfo *mInfo;
	globalTempoMult = 1.0;	// assume it is always 1.0 to start....
    
	if ([self shouldUseTempoMap])[player addTempoNoteChange:[self findTempoNoteInMeasure:sMeasure :[self shouldUseTempoMap]] at:delay];
    
	if (sMeasure != 0) {
		[player addTempoChange:(float)[self getTempoAt:sMeasure :0.0 :[self shouldUseTempoMap]] at:delay];
	}
	while ((*perfArray)[i] != DONE_MEASURES && (*perfArray)[i] <= eMeasure) {
		mNum = (*perfArray)[i++];
		mInfo = [mInfoList objectAtIndex:mNum];
		bMult = [mInfo beatMultiplier];
		globalTempoMult = [mInfo tempoMultiplier];		
		if (globalTempoMult != prevTempoMult) {
			prevTempoMult = globalTempoMult;
			[player addTempoChange:(float)([self getTempoAt:mNum :0.0 :[self shouldUseTempoMap]]) at:startTime + delay];
		}
		[self sendTempoChangesIn:mNum :prevMNum at:startTime + delay with:bMult];
		[self checkTempoNote:mNum :&prevNoteType :startTime + delay];
		startTime += [[mInfoList objectAtIndex:mNum] fullMeasureDur];
		prevMNum = mNum;
	}
}	

/***************************/
- (void)addTempoMapFrom:(int)sMeasure :(int)eMeasure withDelay:(float)delay :(perfList *)perfArray
{
	int mNum = sMeasure;
	int prevMNum = sMeasure - 1;
	int prevNoteType = [self getTempoNoteType:0];
	Player *player = [controller player];
	int i = 0;
	float bMult;
	float startTime = 0.0;
	[player addTempoNoteChange:[self findTempoNoteInMeasure:sMeasure :[self shouldUseTempoMap]] at:delay];		
	if (sMeasure != 0) {
		[player addTempoChange:(float)[self getTempoAt:sMeasure :0.0 :[self shouldUseTempoMap]] at:delay];
	}
	while ((*perfArray)[i] != DONE_MEASURES && (*perfArray)[i] <= eMeasure) {
		mNum = (*perfArray)[i++];
		bMult = [[mInfoList objectAtIndex:mNum] beatMultiplier];		
		[self sendTempoChangesIn:mNum :prevMNum at:startTime + delay with:bMult];
		[self checkTempoNote:mNum :&prevNoteType :startTime + delay];
		startTime += [[mInfoList objectAtIndex:mNum] fullMeasureDur];
		prevMNum = mNum;
	}
}
/***************************/
#define NO_MEASURE -1
#define TEMPO_RESOLUTION 0.125
#define TEMPO_INC_PER_BEAT 8
/***************************/
- (void)checkTempoNote:(int)mNum :(int *)preType :(float)startTime
{
	int index, newType;
	Player *player = [controller player];
	index = [self findTempoInMeasure:mNum :[self shouldUseTempoMap]];
	if (index != NO_MEASURE) {
		newType = [self getTempoNoteType:index];
		if (newType != *preType) {
			[player addTempoNoteChange:newType at:startTime];
			*preType = newType;
		}
	}
}
/***************************/
- (int)findTempoInMeasure:(int)mNum :(BOOL)engaged
{
	int mCounter = 0;
	int checkMNum = -1;
	if (engaged) {
		while (mCounter < MAX_TEMPO_LIST3) {
			checkMNum = [self getTempoMeasure:mCounter];
			if (checkMNum == 0) return NO_MEASURE;
			if (checkMNum - 1 == mNum) return mCounter;
			mCounter++;
		}
	}
	return NO_MEASURE;
}
/***************************/
- (int)findTempoInterp:(int)mNum :(float)bPos :(BOOL)engaged
{
	int mCounter = 1;  // start at second element...
	int type = 0;
	int cMeas = 0;
	int prevM = 0;
	float cBeat = 0.0;
	float prevBeat = 0.0;
	if (engaged) {
		while (mCounter < MAX_TEMPO_LIST3) {
			type = [self getMapType:mCounter-1];
			if (type) {
				prevM = cMeas;
				prevBeat = cBeat;
				cMeas = [self getTempoMeasure:mCounter] - 1 ;
				cBeat = [self getTempoBeat:mCounter] - 1.0;
				if (prevM < mNum || (prevM == mNum && prevBeat <= bPos)) {  //ALTERED >=
					if (cMeas > mNum || (cMeas == mNum && cBeat > bPos)) return mCounter;  // ALTERED >=
				}
			}
			else {
				cMeas = [self getTempoMeasure:mCounter] - 1 ;
				cBeat = [self getTempoBeat:mCounter] - 1.0;
			}
			mCounter++;
		}
	}
	return NO_MEASURE;
}
/***************************/
- (void)createInterpolation:(int)interpStart :(int)mNum at:(float)time with:(float)bMult startingBeat:(float)sBeat
{
	float maxBeats = [[mInfoList objectAtIndex:mNum] numBeats];
	float newTempo, bNum;
	register int i;
	Player *player = [controller player];
	newTempo = [self interpolateBetween:interpStart-1 and:interpStart with:mNum :sBeat];
	bNum = sBeat * bMult;
	[player addTempoChange:newTempo at:(time + bNum)];
	for (i = (sBeat * TEMPO_INC_PER_BEAT) + 1; i < maxBeats * TEMPO_INC_PER_BEAT; i++) {
		interpStart = [self findTempoInterp:mNum :(i * TEMPO_RESOLUTION) :[self shouldUseTempoMap]];
		if (interpStart != NO_MEASURE) {
			newTempo = [self interpolateBetween:interpStart-1 and:interpStart with:mNum :i*TEMPO_RESOLUTION];
			bNum = (i * TEMPO_RESOLUTION) * bMult;
			[player addTempoChange:newTempo at:(time + bNum)];
		}
		else {
			newTempo = [self getTempoAt:mNum :i*TEMPO_RESOLUTION :[self shouldUseTempoMap]];		
			bNum = (i * TEMPO_RESOLUTION) * bMult;
			[player addTempoChange:newTempo at:(time + bNum)];
			break;
		}
	}
}

/***************************/
- (void)checkNextTempo:(int)mCounter :(float)startTime :(int)mNum :(float)bMult
{
	Player *player = [controller player];
	float realBeat = [self getTempoBeat:mCounter] - 1.0;
	float bNum = realBeat * bMult;
	//	float aTempo = [self getTempoTempo:mCounter];
	float aTempo = [self getModifiedTempoTempo:mCounter] * globalTempoMult;
	if (mCounter+1 < MAX_TEMPO_LIST3 && [self getMapType:mCounter] != 0 && realBeat != 0.0) {
		[self createInterpolation:mCounter+1 :mNum at:startTime with:bMult startingBeat:realBeat];
	}
	else {
		if (aTempo) {
			[player addTempoChange:aTempo at:startTime + bNum];
		}
	}
}
/***************************/
- (void)checkTempoSameMeasure:(int)mNum :(int)mCounter :(float)bMult :(float)time
{
	mCounter++;
	while (mCounter < MAX_TEMPO_LIST3 && mNum == ([self getTempoMeasure:mCounter] - 1)) {
		[self checkNextTempo:mCounter :time :mNum :bMult];
		mCounter++;
	}		
}
/***************************/
- (void)sendTempoChangesIn:(int)mNum :(int)pNum at:(float)time with:(float)bMult
{
	float aTempo;
	Player *player = [controller player];
	int interpStart = [self findTempoInterp:mNum :0.0 :[self shouldUseTempoMap]];
	int mCounter = [self findTempoInMeasure:mNum :[self shouldUseTempoMap]];
	if (interpStart != NO_MEASURE) {	
		[self createInterpolation:interpStart :mNum at:time with:bMult startingBeat:0.0];
		[self checkTempoSameMeasure:mNum :interpStart :bMult :time];
		
	}
	else if (mCounter != NO_MEASURE) {
		[self checkNextTempo:mCounter :time :mNum :bMult];
		mCounter++;
		while (mCounter < MAX_TEMPO_LIST3 && mNum == ([self getTempoMeasure:mCounter] - 1) && [self getMapType:mCounter-1] == 0) {
			[self checkNextTempo:mCounter :time :mNum :bMult];
			mCounter++;
		}
	}
	else if (mNum != pNum + 1) {
		aTempo = [self getTempoAt:mNum :0.0 :[self shouldUseTempoMap]];
		[player addTempoChange:aTempo at:time];
	}
}
/*******************************/
- (IBAction)setTempoMapPath:(id)sender
{
	int theMatrix = (int)[(NSMatrix *)sender tag];
	int tag = (int)[sender selectedTag];
	int row = tag / 5;
	int column = tag % 5;
	if (theMatrix == 1) row += MAX_TEMPO_TYPES;
	else if (theMatrix == 2) row += MAX_TEMPO_TYPES2;
	[self setMapPath:row :column];
}
/*******************************/
- (void)setMapPath:(int)index :(int)column
{
	NSMatrix *withOutlet = tempoMapPathOutlet;
	if (index >= MAX_TEMPO_TYPES2) {
		withOutlet = tempoMapPath3Outlet;
		index -= MAX_TEMPO_TYPES2;
	}
	else if (index >= MAX_TEMPO_TYPES) {
		withOutlet = tempoMapPath2Outlet;
		index -= MAX_TEMPO_TYPES;
	}
	[[withOutlet cellAtRow:index column:column] setState:YES];
	if (column != 0)  [[withOutlet cellAtRow:index column:0] setState:NO];
	if (column != 1)  [[withOutlet cellAtRow:index column:1] setState:NO];
	if (column != 2)  [[withOutlet cellAtRow:index column:2] setState:NO];
	if (column != 3)  [[withOutlet cellAtRow:index column:3] setState:NO];
	if (column != 4)  [[withOutlet cellAtRow:index column:4] setState:NO];
}
/*******************************/
- (void)tempoSwap:(int)a :(int)b
{
	int tempM = [self getTempoMeasure:a];
	float tempB = [self getTempoBeat:a];
	int tempS = [self getTempoTempo:a];
	int tempN = [self getTempoNoteType:a];
	int tempT = [self getMapType:a-1];
	[self setTempoMeasure:a :[self getTempoMeasure:b]];
	[self setTempoBeat:a :[self getTempoBeat:b]];
	[self setTempoTempo:a :[self getTempoTempo:b]];	
	[self setTempoNoteType:a :[self getTempoNoteType:b]];	
	[self setMapPath:a-1 :[self getMapType:b-1]];
	[self setTempoMeasure:b :tempM];
	[self setTempoBeat:b :tempB];
	[self setTempoTempo:b :tempS];
	[self setTempoNoteType:b :tempN];	
	[self setMapPath:b-1 :tempT];  
}
/*******************************/
- (void)setTempoBeat:(int)index :(float)newBeat
{
	if (index >= MAX_TEMPO_LIST2) 
		[[tempoAll3Outlet cellAtRow:index-MAX_TEMPO_LIST2 column:TEMPO_B_COL] setFloatValue:newBeat];
	else if (index >= MAX_TEMPO_LIST) 
		[[tempoAll2Outlet cellAtRow:index-MAX_TEMPO_LIST column:TEMPO_B_COL] setFloatValue:newBeat];
	else
		[[tempoAllOutlet cellAtRow:index column:TEMPO_B_COL] setFloatValue:newBeat];
}
/*******************************/
- (void)setTempoMeasure:(int)index :(int)newMeasure
{
	if (index >= MAX_TEMPO_LIST2) 
		[[tempoAll3Outlet cellAtRow:index-MAX_TEMPO_LIST2 column:TEMPO_M_COL] setIntValue:newMeasure];
	else if (index >= MAX_TEMPO_LIST) 
		[[tempoAll2Outlet cellAtRow:index-MAX_TEMPO_LIST column:TEMPO_M_COL] setIntValue:newMeasure];
	else
		[[tempoAllOutlet cellAtRow:index column:TEMPO_M_COL] setIntValue:newMeasure];
}
/*******************************/
- (void)setTempoTempo:(int)index :(float)newTempo
{
	if (index >= MAX_TEMPO_LIST2) 
		[[tempoAll3Outlet cellAtRow:index-MAX_TEMPO_LIST2 column:TEMPO_T_COL] setIntValue:newTempo];
	else if (index >= MAX_TEMPO_LIST) 
		[[tempoAll2Outlet cellAtRow:index-MAX_TEMPO_LIST column:TEMPO_T_COL] setIntValue:newTempo];
	else
		[[tempoAllOutlet cellAtRow:index column:TEMPO_T_COL] setIntValue:newTempo];
}
/*******************************/
- (float)getTempoTempo:(int)index
{
	if (index >= MAX_TEMPO_LIST2) 
		return [[tempoAll3Outlet cellAtRow:index-MAX_TEMPO_LIST2 column:TEMPO_T_COL] intValue];
	else if (index >= MAX_TEMPO_LIST) 
		return [[tempoAll2Outlet cellAtRow:index-MAX_TEMPO_LIST column:TEMPO_T_COL] intValue];
	else
		return [[tempoAllOutlet cellAtRow:index column:TEMPO_T_COL] intValue];
}
/*******************************/
- (float)getModifiedTempoTempo:(int)index
{
	float aTempo = 120.0;
	float newTempo;
	if (index >= MAX_TEMPO_LIST2) 
		aTempo = [[tempoAll3Outlet cellAtRow:index-MAX_TEMPO_LIST2 column:TEMPO_T_COL] floatValue];
	else if (index >= MAX_TEMPO_LIST) 
		aTempo = [[tempoAll2Outlet cellAtRow:index-MAX_TEMPO_LIST column:TEMPO_T_COL] floatValue];
	else
		aTempo = [[tempoAllOutlet cellAtRow:index column:TEMPO_T_COL] floatValue];
	newTempo = [self tempoMod:aTempo :index];
	return newTempo;
}
/*******************************/
- (float)tempoMod:(float)inTempo :(int)noteIndex
{
	NSInteger whichNote = TEMPO_QNOTE;
	if (noteIndex >= MAX_TEMPO_LIST2) whichNote = [[[tempoNote3Matrix cellAtRow:noteIndex-MAX_TEMPO_LIST2 column:0] selectedItem] tag];
	else if (noteIndex >= MAX_TEMPO_LIST) whichNote = [[[tempoNote2Matrix cellAtRow:noteIndex-MAX_TEMPO_LIST column:0] selectedItem] tag];
	else whichNote = [[[tempoNoteMatrix cellAtRow:noteIndex column:0] selectedItem] tag];
	switch (whichNote) {
		case TEMPO_HNOTEDOT: return inTempo * 3.0;
		case TEMPO_HNOTE: return inTempo * 2.0;
		case TEMPO_QNOTEDOT: return inTempo * 1.5;
		case TEMPO_QNOTE: return inTempo * 1.0;
		case TEMPO_ENOTEDOT: return inTempo * .75;
		case TEMPO_ENOTE: return inTempo * .5;
		case TEMPO_SNOTEDOT: return inTempo * .375;
		case TEMPO_SNOTE: return inTempo * .25;
	}
	return inTempo;
}
/*******************************/
- (int)getTempoMeasure:(int)index
{
	if (index >= MAX_TEMPO_LIST2) 
		return [[tempoAll3Outlet cellAtRow:index-MAX_TEMPO_LIST2 column:TEMPO_M_COL] intValue];
	else if (index >= MAX_TEMPO_LIST) 
		return [[tempoAll2Outlet cellAtRow:index-MAX_TEMPO_LIST column:TEMPO_M_COL] intValue];
	else
		return [[tempoAllOutlet cellAtRow:index column:TEMPO_M_COL] intValue];
}
/*******************************/
- (float)getTempoBeat:(int)index
{
	if (index >= MAX_TEMPO_LIST2) 
		return [[tempoAll3Outlet cellAtRow:index-MAX_TEMPO_LIST2 column:TEMPO_B_COL] floatValue];
	else if (index >= MAX_TEMPO_LIST) 
		return [[tempoAll2Outlet cellAtRow:index-MAX_TEMPO_LIST column:TEMPO_B_COL] floatValue];
	else
		return [[tempoAllOutlet cellAtRow:index column:TEMPO_B_COL] floatValue];
}
/*******************************/
/*******************************/
#define PLAYBACK_WIDTH 135.0
#define PLAYBACK_HEIGHT 325.0
/*******************************/


    
- (IBAction)showPerformanceMap:(id)sender
{
    if ([popupDirection state])
        [performanceMapPopover showRelativeToRect:[sender bounds] ofView:sender preferredEdge:NSMaxXEdge];
    else
        [performanceMapPopover showRelativeToRect:[sender bounds] ofView:sender preferredEdge:NSMinXEdge];

}
/***********************/
/***************************/
- (BOOL)shouldUsePerfMap
{
	return [(NSButton *)perfMapUse state];
}
/***************************/
- (id)perfMapData
{
	return perfMapData;
}
/***************************/
- (id)perfMapUse
{
	return perfMapUse;
}
/***************************/
- (void)readPerformanceDataFrom:(int)mNum with:(perfList *)perfArray
{
	int i, j, startNum, endNum;
	int counter = 0;
	const char *str1,*str2;
	int last = (int)[mInfoList count];
	int first = mNum;
	BOOL doneFirst = NO;
	if ([self shouldUsePerfMap]) {
		for (i = 0; i < NUM_PERFORMANCE_SEGS; i++) {
			str1 = [[[perfMapData cellAtRow:i column:START_FIELD] stringValue] UTF8String];
			str2 = [[[perfMapData cellAtRow:i column:END_FIELD] stringValue] UTF8String];
			if (!strcmp("first", str1)) startNum = 1;
			else startNum = [[perfMapData cellAtRow:i column:START_FIELD] intValue];
			if (!strcmp("last", str2)) endNum = last;
			else endNum = [[perfMapData cellAtRow:i column:END_FIELD] intValue];
            
            if (endNum > last) endNum = last;
            
			for (j = startNum; j <= endNum; j++) {
				if (j <= mNum && !doneFirst) {}
				else {
					(*perfArray)[counter++] = j - 1;
					doneFirst = YES;
				}
			}
		}
		(*perfArray)[counter] = DONE_MEASURES;
	}
	else {
		for (j = first; j < last; j++) {
			(*perfArray)[counter++] = j;
		}
		(*perfArray)[counter] = DONE_MEASURES;
	}
}
/***************************/
#define NETWORK_WIDTH 275.0
#define NETWORK_HEIGHT 720.0

- (IBAction)showNetworkPanel:(id)sender
{
    if ([popupDirection state])
        [networkPopover showRelativeToRect:[sender bounds] ofView:sender preferredEdge:NSMaxXEdge];
    else
        [networkPopover showRelativeToRect:[sender bounds] ofView:sender preferredEdge:NSMinXEdge];

}
/***************************************/
- (IBAction)loadRemotePatch:(id)sender
{
	int tag = (int)[sender selectedTag];
	NSString *path = [[remotePatchMatrix cellAtRow:tag column:0] stringValue];
	if (![path isEqualToString:@""]) {
		[[controller player] startNetworkConnections:SCORE];
		[[[controller player] netConnector] setNetMessage:[NSString stringWithFormat:@"loadPath %@", path] onChannel:tag+1 inScore:self];
		[[controller player] closeNetworkConnections];
	}
}
/***************************************/
#define MAX_NETWORK_CHANNELS 16
- (IBAction)loadAllRemotePatches:(id)sender
{
	NSString *path;
	int i;
	[[controller player] startNetworkConnections:self];
	for (i = 0; i < MAX_NETWORK_CHANNELS; i++) {
		path = [[remotePatchMatrix cellAtRow:i column:0] stringValue];
		if (![path isEqualToString:@""]) {
            [[[controller player] netConnector] setNetMessage:[NSString stringWithFormat:@"loadPath %@", path] onChannel:i+1 inScore:self];
		}		
	}
	[[controller player] closeNetworkConnections];		
}
/***************************************/
- (NSMatrix *)remotePatchMatrix { return remotePatchMatrix; }
/***************************************/
- (NSString *)getFirstNetworkAddress
{
	return [[ipAddressOutlet cellAtRow:0 column:0] stringValue];
}
/***************************************/
- (int)getFirstNetworkPort
{
	return [[ipPortOutlet cellAtRow:0 column:0] intValue];
}
- (NSMatrix *)ipAddressOutlet { return ipAddressOutlet; }
- (NSMatrix *)ipPortOutlet { return ipPortOutlet; }

/***************************************/
/***************************************/
/***************************************/
/***************************************/
/***************************************/
/***************************************/
/***************************************/
/***************************************/
#pragma mark newAudio

    
- (int)networkChannelOnStaff:(int)gNum
{
	if (gNum > NEW_MAX_STAVES) return 0;
    return networkChannel[gNum];
//	return [[netConnectOutlet cellAtRow:gNum column:0] intValue];
}
/***************************************/
/***************************************/
- (IBAction)chooseDLSPatch:(id)sender
{
	int tag = (int)[sender selectedTag];
	whichDLSStaff = tag;
	whichDLSChannel = [self retrieveAndCheckChannel:tag];
	whichDLSModule = [trackController currentSettingAt:tag] - DLS1_OUT;
	int whichPatch = [[[midiSetupArray objectAtIndex:tag] cellAtRow:0 column:MIDI_PATCH] intValue];
	if (whichDLSModule < 0 || whichDLSModule > 5) whichDLSModule = 0;
	[self switchDisplayToModule:whichDLSModule withPatch:whichPatch];
    
    [dlsPopover showRelativeToRect:[anchorButton bounds] ofView:anchorButton preferredEdge:NSMinYEdge];
}
    
/***************************************/
/***************************************/
- (IBAction)takeDLSKeyFrom:(id)sender
{

	int key = [sender intValue];
	int num = [self selectedInstrument];
	int chan = whichDLSChannel;
	int tag = (int)[(NSButton *)sender tag];
	int module = whichDLSModule;
	if (chan < 1) chan = 1;
	if (chan > 16) chan = 16;
	if (num < 0) num = 0;
	int keyNum = key + SEMITONES_PER_OCTAVE * (3 + tag);
	if ([(NSButton *)sender state] == ON) {
		[[controller dlsController] playScreenNote:keyNum :DEFAULT_DLS_VEL :chan inModule:module];  
	}
	else {
		[[controller dlsController] lastNoteOff:chan inModule:module];
	}
}
/**************************/
- (void)switchDisplayToModule:(int)whichModule
{
	int activeDLS = [[controller dlsController] activeDLS];
	if (whichModule != activeDLS) {
		[instrumentsTable deselectAll:self];
		switch(whichModule) {
			case 0: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem0]]; break;
			case 1: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem1]]; break;
			case 2: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem2]]; break;
			case 3: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem3]]; break;
			case 4: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem4]]; break;
			case 5: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem5]]; break;
		}
		[[controller dlsController] setActiveDLS:whichModule];
		[instrumentsTable reloadData];
		[instrumentsTable setNeedsDisplay:YES];
		[self updateInstrument];
	}
}
/**************************/
- (void)switchDisplayToModule:(int)whichModule withPatch:(int)patchNum
{
    int activeDLS = [[controller dlsController] activeDLS];
    if (whichModule != activeDLS) {
        [instrumentsTable deselectAll:self];
        switch(whichModule) {
            case 0: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem0]]; break;
            case 1: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem1]]; break;
            case 2: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem2]]; break;
            case 3: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem3]]; break;
            case 4: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem4]]; break;
            case 5: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem5]]; break;
        }
        [[controller dlsController] setActiveDLS:whichModule];
        [instrumentsTable reloadData];
        [instrumentsTable setNeedsDisplay:YES];
        int selectedIndex = [(InstrumentsDataSource *)[instrumentsTable dataSource] findPatchNumber:patchNum];
        NSIndexSet *indexSet = [NSIndexSet indexSetWithIndex:selectedIndex];
        [instrumentsTable selectRowIndexes:indexSet byExtendingSelection:NO];
        
        [self updateInstrument];
    }
}
/**************************/
- (int)selectedInstrument
{
	return (int)[instrumentsTable selectedRow];
}
/***************************************/
- (void)reloadInstrumentTable
{
	[instrumentsTable reloadData];
	[instrumentsTable setNeedsDisplay:YES];
	[self updateInstrument];
}
/***************************************/
- (int)whichDLSStaff
{
	return whichDLSStaff;
}
/***************************************/
- (int)whichDLSChannel 
{ 
	return whichDLSChannel; 
}
/***************************************/
- (int)whichAUChannel 
{ 
	return whichDLSChannel; 
}
/***************************************/
- (int)whichDLSModule
{ 
	return whichDLSModule; 
}
- (NSMatrix *)midiVolumeOutlet { return midiVolumeOutlet; }
- (NSMatrix *)synthNameForm { return synthNameForm; }
- (NSMatrix *)qtNameForm { return qtNameForm; }
/***************************************/
- (int)volumeValueAt:(int)staffID
{
    if (staffID >= NEW_MAX_STAVES) staffID = 0;
	return [[midiVolumeOutlet cellAtRow:staffID column:0] intValue];
}
/*************************/
/*************************/
/*************************/
- (int)volumeOn:(int)staffID at:(int)mNum onDevice:(int)device
{
    int vel = DEFAULT_VELOCITY;
    if (staffID >= NEW_MAX_STAVES) return DEFAULT_VELOCITY;
    if (mNum == 0) return [[midiVolumeOutlet cellAtRow:staffID column:0] intValue];
    if (device == CONTIMBRE_OUTCODE  || [controller playsDynamics]) {
        vel = [self findLastVelocityBefore:mNum on:staffID :device];
        if (vel == -1) return [[midiVolumeOutlet cellAtRow:staffID column:0] intValue];
        else return vel;
    }
    else return [[midiVolumeOutlet cellAtRow:staffID column:0] intValue];
}
/*************************/
- (int)findLastVelocityBefore:(int)mNum on:(int)staffID :(int)device
{
    int vel = DEFAULT_VELOCITY;
    NSInteger i;
    int gNum = staffID * voicesPerStaff;
    id aMeasure, image;
    NSEnumerator *enum1 = [[voices objectAtIndex:gNum] reverseObjectEnumerator];
    NSEnumerator *enum2;
    for (i = [[voices objectAtIndex:gNum] count] - 1; i >= mNum; i--) aMeasure = [enum1 nextObject];
    while ((aMeasure = [enum1 nextObject])) {
        enum2 = [[aMeasure noteList] reverseObjectEnumerator];
        while ((image = [enum2 nextObject])) {
            if (isADynamic([image routineCode])) {
                int dyn = [image routineCode];
                if ([CTStaff isDoubleDynamic:dyn]) {
                    if (device == CONTIMBRE_OUT) return [CTStaff secondValueFromCTDynamic:dyn];
                    else return [CTStaff secondValueFromDynamic:dyn];
                }
                else {
                    if (device == CONTIMBRE_OUT) return [CTStaff valueFromCTDynamic:dyn];
                    else return [CTStaff valueFromDynamic:dyn];
                    
                }
            }
        }
    }
    return vel;
}
/*************************/
/*************************/

/*******************************/
- (int)panningPositionAt:(int)staffID
{
    if (staffID >= NEW_MAX_STAVES) staffID = 0;
	return [[panningOutlet cellAtRow:staffID column:0] intValue];
}
/*******************************/
- (id)panningOutlet
{
	return panningOutlet;
}
/*******************************/
enum {MIDI_TAG = 0, QT_TAG, DLS_TAG, DLS2_TAG, DLS3_TAG, DLS4_TAG, DLS5_TAG, DLS6_TAG, AU_TAG, AU1_TAG, AU2_TAG, AU3_TAG, AU4_TAG, AU5_TAG, AUDIO_TAG, NETWORK_TAG, CONTIMBRE_TAG, NOTHING_TAG};
- (IBAction)clearSoundMessage:(id)sender
{
	register int i;
	int tag = (int)[sender selectedTag];
	int patch = 1;
	int channel = 1;	
	int net = 0;
	int bank = 0;
	char *name;
	for (i = 0; i < NEW_MAX_STAVES; i++) {
		if ([[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:0] isEnabled]) {
			patch = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
			channel = [self retrieveAndCheckChannel:i];
			bank = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
			if (tag == MIDI_TAG) {
				[trackController setSoundMessage:MIDI_TAG onTrack:i];				
				[[qtNameForm cellAtRow:i column:0] setTextColor:midiColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:midiColor];
				name = (char *)[[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_BANK] stringValue] UTF8String];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[NSString stringWithFormat:@"Patch %d", patch]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:[NSString stringWithFormat:@"Midi Bank %s", name]];
			}
			else if (tag == DLS_TAG) {
				[trackController setSoundMessage:DLS_TAG onTrack:i];
				[self selectInstrumentWithPatchNum:patch :bank onChannel:channel inModule:0];
				[[qtNameForm cellAtRow:i column:0] setTextColor:dlsColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:dlsColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[controller dlsController] instrumentNameOnChannel:channel inModule:0]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:@"DLSMusicDevice"];
			}
			else if (tag == AU_TAG) {
				[trackController setSoundMessage:AU_TAG onTrack:i];
				[[controller audioSystem] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[controller audioSystem] auInstrumentNameOnChannel:channel]]; 
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[controller audioSystem] getSynthName]];
			}
			else if (tag == AU1_TAG) {
				[trackController setSoundMessage:AU1_TAG onTrack:i];
				[[[controller dlsController] audioSystem1] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem1] auInstrumentNameOnChannel:channel]]; 
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem1] getSynthName]];
			}
			else if (tag == AU2_TAG) {
				[trackController setSoundMessage:AU1_TAG onTrack:i];
				[[[controller dlsController] audioSystem2] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem2] auInstrumentNameOnChannel:channel]]; 
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem2] getSynthName]];
			}
			else if (tag == AU3_TAG) {
				[trackController setSoundMessage:AU1_TAG onTrack:i];
				[[[controller dlsController] audioSystem3] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem3] auInstrumentNameOnChannel:channel]]; 
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem3] getSynthName]];
			}
			else if (tag == AU4_TAG) {
				[trackController setSoundMessage:AU1_TAG onTrack:i];
				[[[controller dlsController] audioSystem4] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem4] auInstrumentNameOnChannel:channel]]; 
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem4] getSynthName]];
			}
			else if (tag == AU5_TAG) {
				[trackController setSoundMessage:AU1_TAG onTrack:i];
				[[[controller dlsController] audioSystem5] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem5] auInstrumentNameOnChannel:channel]]; 
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem5] getSynthName]];
			}
			else if (tag == AUDIO_TAG) {
				[trackController setSoundMessage:AUDIO_TAG onTrack:i];
				[[qtNameForm cellAtRow:i column:0] setTextColor:audioColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:audioColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[NSString stringWithFormat:@"Audio %d", channel]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:@"Audio Track"];
			}
			else if (tag == NETWORK_TAG) {
				net = [[netConnectOutlet cellAtRow:i column:0] intValue];
				[trackController setSoundMessage:NETWORK_TAG onTrack:i];
				[[qtNameForm cellAtRow:i column:0] setTextColor:networkColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:networkColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[NSString stringWithFormat:@"Network %d", net]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:@"Network Track"];
			}
			else if (tag == CONTIMBRE_TAG) {
				[trackController setSoundMessage:CONTIMBRE_TAG onTrack:i];
				[[qtNameForm cellAtRow:i column:0] setTextColor:[NSColor redColor]];
				[[synthNameForm cellAtRow:i column:0] setTextColor:[NSColor redColor]];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[NSString stringWithFormat:@"Contimbre %d", channel]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:@"ePlayer"];
			}
			else if (tag == NOTHING_TAG) {
				[trackController setSoundMessage:NOTHING_TAG onTrack:i];
				[[qtNameForm cellAtRow:i column:0] setTextColor:nothingColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:nothingColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:@"No Patch"];
				[[synthNameForm cellAtRow:i column:0] setStringValue:@"No Output"];
			}
		}
	}
}
/***************************************/
/***************************************/
- (int)soundMessageAt:(int)staffID
{
	int type;
	type = [trackController soundMessageOnTrack:staffID];
	switch (type) {
		case MIDI_OUT: return MIDI_OUTCODE; break;
		case QT_OUT: return QT_OUTCODE; break;
		case DLS1_OUT: return DLS1_OUTCODE; break;
		case DLS2_OUT: return DLS2_OUTCODE; break;
		case DLS3_OUT: return DLS3_OUTCODE; break;
		case DLS4_OUT: return DLS4_OUTCODE; break;
		case DLS5_OUT: return DLS5_OUTCODE; break;
		case DLS6_OUT: return DLS6_OUTCODE; break;
		case AU_OUT: return AU_OUTCODE; break;
		case AU1_OUT: return AU1_OUTCODE; break;
		case AU2_OUT: return AU2_OUTCODE; break;
		case AU3_OUT: return AU3_OUTCODE; break;
		case AU4_OUT: return AU4_OUTCODE; break;
		case AU5_OUT: return AU5_OUTCODE; break;
		case AUDIO_OUT: return AUDIO_OUTCODE; break;
		case NETWORK_OUT: return NETWORK_OUTCODE; break;
		case CONTIMBRE_OUT: return CONTIMBRE_OUTCODE; break;
		case NOTHING_OUT: return NOTHING_OUTCODE; break;
		default: return DLS1_OUTCODE; break;
	}
}
/***************************************/
/***************************************/
- (void)setSoundMessage:(int)code at:(int)staffID
{
	if (code >= NOTHING_OUTCODE) {
		[trackController setSoundMessage:NOTHING_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:nothingColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:nothingColor];
		code -= NOTHING_OUTCODE;
	}
	if (code >= CONTIMBRE_OUTCODE) {
		[trackController setSoundMessage:CONTIMBRE_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:[NSColor redColor]];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:[NSColor redColor]];
		code -= CONTIMBRE_OUTCODE;
	}
	if (code >= NETWORK_OUTCODE) {
		[trackController setSoundMessage:NETWORK_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:networkColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:networkColor];
		[[qtNameForm cellWithTag:staffID] setStringValue:[NSString stringWithFormat:@"Network %d", [[netConnectOutlet cellAtRow:staffID column:0] intValue]]];
		code -= NETWORK_OUTCODE;
	}
	if (code >= AUDIO_OUTCODE) {
		[trackController setSoundMessage:AUDIO_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:audioColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:audioColor];
		code -= AUDIO_OUTCODE;
	}
	if (code >= AU5_OUTCODE) {
		[trackController setSoundMessage:AU5_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:auColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:auColor];
		code -= AU5_OUTCODE;
	}
	if (code >= AU4_OUTCODE) {
		[trackController setSoundMessage:AU4_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:auColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:auColor];
		code -= AU4_OUTCODE;
	}
	if (code >= AU3_OUTCODE) {
		[trackController setSoundMessage:AU3_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:auColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:auColor];
		code -= AU3_OUTCODE;
	}
	if (code >= AU2_OUTCODE) {
		[trackController setSoundMessage:AU2_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:auColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:auColor];
		code -= AU2_OUTCODE;
	}
	if (code >= AU1_OUTCODE) {
		[trackController setSoundMessage:AU1_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:auColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:auColor];
		code -= AU1_OUTCODE;
	}
	if (code >= AU_OUTCODE) {
		[trackController setSoundMessage:AU_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:auColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:auColor];
		code -= AU_OUTCODE;
	}
	if (code >= DLS6_OUTCODE) {
		[trackController setSoundMessage:DLS6_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:dlsColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:dlsColor];
		code -= DLS6_OUTCODE;
	}
	if (code >= DLS5_OUTCODE) {
		[trackController setSoundMessage:DLS5_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:dlsColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:dlsColor];
		code -= DLS5_OUTCODE;
	}
	if (code >= DLS4_OUTCODE) {
		[trackController setSoundMessage:DLS4_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:dlsColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:dlsColor];
		code -= DLS4_OUTCODE;
	}
	if (code >= DLS3_OUTCODE) {
		[trackController setSoundMessage:DLS3_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:dlsColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:dlsColor];
		code -= DLS3_OUTCODE;
	}
	if (code >= DLS2_OUTCODE) {
		[trackController setSoundMessage:DLS2_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:dlsColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:dlsColor];
		code -= DLS2_OUTCODE;
	}
	if (code >= DLS1_OUTCODE) {
		[trackController setSoundMessage:DLS1_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:dlsColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:dlsColor];
		code -= DLS1_OUTCODE;
	}
	if (code >= QT_OUTCODE) {
		[trackController setSoundMessage:QT_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:qtColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:qtColor];
		code -= QT_OUTCODE;
	}
	if (code >= MIDI_OUTCODE) {
		if (trackController) [trackController setSoundMessage:MIDI_OUT onTrack:staffID];
		[[qtNameForm cellAtRow:staffID column:0] setTextColor:midiColor];
		[[synthNameForm cellAtRow:staffID column:0] setTextColor:midiColor];
		code -= MIDI_OUTCODE;
	}
}	
/***************************************/
- (BOOL)soundMessageMatch:(int)messageType onStaff:(int)staffID
{
	if (staffID >= NEW_MAX_STAVES) staffID = 0;
	if ([trackController soundMessageOnTrack:staffID] == messageType) return YES;
	return NO;
}
/***************************************/
/***************************************/
- (void)passSoundMessage:(int)staffID :(int)type
{
	int channel, patch, bank, net;
	staffID = (staffID % NEW_MAX_STAVES);
	channel = [self retrieveAndCheckChannel:staffID];
	patch = [[[midiSetupArray objectAtIndex:staffID] cellAtRow:0 column:MIDI_PATCH] intValue];
	bank = [[[midiSetupArray objectAtIndex:staffID] cellAtRow:0 column:DLS_BANK] intValue];
	net = [[netConnectOutlet cellAtRow:staffID column:0] intValue];
	char *name;
	if (patch < 1) patch = 1;
	int module = moduleFromCode(type);
	if (channel <= 0) {
		channel = 1;
	}
	switch(module) {
		case MIDI_OUT:
			name = (char *)[[[[midiSetupArray objectAtIndex:staffID] cellAtRow:0 column:MIDI_BANK] stringValue] UTF8String];
			[[qtNameForm cellAtRow:staffID column:0] setTextColor:midiColor];
			[[synthNameForm cellAtRow:staffID column:0] setTextColor:midiColor];
			[[qtNameForm cellAtRow:staffID column:0] setStringValue:[NSString stringWithFormat:@"Patch %d", patch]];
			[[synthNameForm cellAtRow:staffID column:0] setStringValue:[NSString stringWithFormat:@"Midi Bank %s", name]];
			break;
		case QT_OUT:
		case DLS1_OUT:
		case DLS2_OUT:
		case DLS3_OUT:
		case DLS4_OUT:
		case DLS5_OUT:
		case DLS6_OUT:
			[[qtNameForm cellAtRow:staffID column:0] setTextColor:dlsColor];
			[[synthNameForm cellAtRow:staffID column:0] setTextColor:dlsColor];
			[self selectInstrumentWithPatchNum:patch :bank onChannel:channel inModule:(module-DLS1_OUT)];
			[[qtNameForm cellAtRow:staffID column:0] setStringValue:[[controller dlsController] instrumentNameOnChannel:channel inModule:(module-DLS1_OUT)]];
			[[synthNameForm cellAtRow:staffID column:0] setStringValue:@"DLSMusicDevice"];
			break;
		case AU_OUT:
			[[qtNameForm cellAtRow:staffID column:0] setTextColor:auColor];
			[[synthNameForm cellAtRow:staffID column:0] setTextColor:auColor];
			[[[controller dlsController] audioSystem] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];  // FIX
			[[qtNameForm cellAtRow:staffID column:0] setStringValue:[[[controller dlsController] audioSystem] auInstrumentNameOnChannel:channel]];  // FIX
			[[synthNameForm cellAtRow:staffID column:0] setStringValue:[[[controller dlsController] audioSystem] getSynthName]];
			break;
		case AU1_OUT:
			[[qtNameForm cellAtRow:staffID column:0] setTextColor:auColor];
			[[synthNameForm cellAtRow:staffID column:0] setTextColor:auColor];
			[[[controller dlsController] audioSystem1] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];  // FIX
			[[qtNameForm cellAtRow:staffID column:0] setStringValue:[[[controller dlsController] audioSystem1] auInstrumentNameOnChannel:channel]];  // FIX
			[[synthNameForm cellAtRow:staffID column:0] setStringValue:[[[controller dlsController] audioSystem1] getSynthName]];
			break;
		case AU2_OUT:
			[[qtNameForm cellAtRow:staffID column:0] setTextColor:auColor];
			[[synthNameForm cellAtRow:staffID column:0] setTextColor:auColor];
			[[[controller dlsController] audioSystem2] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];  // FIX
			[[qtNameForm cellAtRow:staffID column:0] setStringValue:[[[controller dlsController] audioSystem2] auInstrumentNameOnChannel:channel]];  // FIX
			[[synthNameForm cellAtRow:staffID column:0] setStringValue:[[[controller dlsController] audioSystem2] getSynthName]];
			break;
		case AU3_OUT:
			[[qtNameForm cellAtRow:staffID column:0] setTextColor:auColor];
			[[synthNameForm cellAtRow:staffID column:0] setTextColor:auColor];
			[[[controller dlsController] audioSystem3] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];  // FIX
			[[qtNameForm cellAtRow:staffID column:0] setStringValue:[[[controller dlsController] audioSystem3] auInstrumentNameOnChannel:channel]];  // FIX
			[[synthNameForm cellAtRow:staffID column:0] setStringValue:[[[controller dlsController] audioSystem3] getSynthName]];
			break;
		case AU4_OUT:
			[[qtNameForm cellAtRow:staffID column:0] setTextColor:auColor];
			[[synthNameForm cellAtRow:staffID column:0] setTextColor:auColor];
			[[[controller dlsController] audioSystem4] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];  // FIX
			[[qtNameForm cellAtRow:staffID column:0] setStringValue:[[[controller dlsController] audioSystem4] auInstrumentNameOnChannel:channel]];  // FIX
			[[synthNameForm cellAtRow:staffID column:0] setStringValue:[[[controller dlsController] audioSystem4] getSynthName]];
			break;
		case AU5_OUT:
			[[qtNameForm cellAtRow:staffID column:0] setTextColor:auColor];
			[[synthNameForm cellAtRow:staffID column:0] setTextColor:auColor];
			[[[controller dlsController] audioSystem5] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];  // FIX
			[[qtNameForm cellAtRow:staffID column:0] setStringValue:[[[controller dlsController] audioSystem5] auInstrumentNameOnChannel:channel]];  // FIX
			[[synthNameForm cellAtRow:staffID column:0] setStringValue:[[[controller dlsController] audioSystem5] getSynthName]];
			break;
		case AUDIO_OUT:
			[[qtNameForm cellAtRow:staffID column:0] setTextColor:audioColor];
			[[synthNameForm cellAtRow:staffID column:0] setTextColor:audioColor];
			[[qtNameForm cellAtRow:staffID column:0] setStringValue:[NSString stringWithFormat:@"Audio %d", channel]];
			[[synthNameForm cellAtRow:staffID column:0] setStringValue:@"Audio Track"];
			break;
		case NETWORK_OUT:
			[[qtNameForm cellAtRow:staffID column:0] setTextColor:networkColor];
			[[synthNameForm cellAtRow:staffID column:0] setTextColor:networkColor];
			[[qtNameForm cellAtRow:staffID column:0] setStringValue:[NSString stringWithFormat:@"Network %d", net]];
			[[synthNameForm cellAtRow:staffID column:0] setStringValue:@"Network Track"];
			break;
		case CONTIMBRE_OUT:		
			[[qtNameForm cellAtRow:staffID column:0] setTextColor:[NSColor redColor]];
			[[synthNameForm cellAtRow:staffID column:0] setTextColor:[NSColor redColor]];
			[[qtNameForm cellAtRow:staffID column:0] setStringValue:@"Contimbre"];
			[[synthNameForm cellAtRow:staffID column:0] setStringValue:@"ePlayer"];
			break;
		case NOTHING_OUT:		
			[[qtNameForm cellAtRow:staffID column:0] setTextColor:nothingColor];
			[[synthNameForm cellAtRow:staffID column:0] setTextColor:nothingColor];
			[[qtNameForm cellAtRow:staffID column:0] setStringValue:@"No Patch"];
			[[synthNameForm cellAtRow:staffID column:0] setStringValue:@"No Output"];
			break;
	}
}
/***************************************/
- (int)retrieveAndCheckChannel:(int)row
{
	int channel = [[[midiSetupArray objectAtIndex:row] cellAtRow:0 column:MIDI_CHAN] intValue];
	if (channel < 1) { 
		channel = 1;
		[[[midiSetupArray objectAtIndex:row] cellAtRow:0 column:MIDI_CHAN] setIntValue:channel];
	}
	if (channel > 16) {
		channel = 16;
		[[[midiSetupArray objectAtIndex:row] cellAtRow:0 column:MIDI_CHAN] setIntValue:channel];
	}
	return channel;
}
/***************************************/
static int moduleFromCode(int code) 
{
	if (code == MIDI_OUTCODE) return MIDI_OUT;
	else if (code == QT_OUTCODE) return QT_OUT;
	else if (code == DLS1_OUTCODE) return DLS1_OUT;
	else if (code == DLS2_OUTCODE) return DLS2_OUT;
	else if (code == DLS3_OUTCODE) return DLS3_OUT;
	else if (code == DLS4_OUTCODE) return DLS4_OUT;
	else if (code == DLS5_OUTCODE) return DLS5_OUT;
	else if (code == DLS6_OUTCODE) return DLS6_OUT;
	else if (code == AU_OUTCODE) return AU_OUT;
	else if (code == AU1_OUTCODE) return AU1_OUT;
	else if (code == AU2_OUTCODE) return AU2_OUT;
	else if (code == AU3_OUTCODE) return AU3_OUT;
	else if (code == AU4_OUTCODE) return AU4_OUT;
	else if (code == AU5_OUTCODE) return AU5_OUT;
	else if (code == AUDIO_OUTCODE) return AUDIO_OUT;
	else if (code == NETWORK_OUTCODE) return NETWORK_OUT;
	else if (code == NOTHING_OUTCODE) return NOTHING_OUT;
	else if (code == CONTIMBRE_OUTCODE) return CONTIMBRE_OUT;
	else return DLS1_OUT;
}
/***************************************/
/*******************************/
- (int)playbackTransAt:(int)gNum
{
	if (gNum >= NEW_MAX_STAVES) return 0;
    return midiTranspose[gNum];
//	return [[[midiSetupArray objectAtIndex:(gNum % NEW_MAX_STAVES)] cellAtRow:0 column:MIDI_TRANS] intValue];
}
/*******************************/
- (int)patchAt:(int)gNum
{
	if (gNum >= NEW_MAX_STAVES) return 1;
    return midiPatches[gNum];
//	return [[[midiSetupArray objectAtIndex:(gNum % NEW_MAX_STAVES)] cellAtRow:0 column:MIDI_PATCH] intValue];
}
/*******************************/
- (int)patchOn:(int)gNum at:(int)mNum
{
    int pNum = -1;
    if (gNum >= NEW_MAX_STAVES) return 1;
    if (mNum == 0) return midiPatches[gNum];
    //    if (mNum == 0) return [[[midiSetupArray objectAtIndex:(gNum % NEW_MAX_STAVES)] cellAtRow:0 column:MIDI_PATCH] intValue];
    pNum = [self findLastPatchBefore:mNum on:gNum * 3];
    //    if (pNum == -1) return [[[midiSetupArray objectAtIndex:(gNum % NEW_MAX_STAVES)] cellAtRow:0 column:MIDI_PATCH] intValue];
    if (pNum == -1) return midiPatches[gNum];
    else return pNum;
}
/*******************************/
- (int)bankOn:(int)gNum at:(int)mNum
{
	int pNum = 0;
	if (gNum >= NEW_MAX_STAVES) return 0;
	pNum = [self findLastBankBefore:mNum on:(gNum % NEW_MAX_STAVES) * 3];
//	if (pNum == 0) return [[[midiSetupArray objectAtIndex:(gNum % NEW_MAX_STAVES)] cellAtRow:0 column:DLS_BANK] intValue];
    if (pNum == -1) return [self getBankAt:(gNum % NEW_MAX_STAVES)];
    else return pNum;
}
/*******************************/
//- (id)midiSetupForm
//{
//	return midiSetupForm;
//}
/*******************************/
/***************************************/
- (int)outputDeviceOnStaff:(int)staffID
{
	if (staffID >= NEW_MAX_STAVES) staffID = 0;
    return moduleFromCode(soundMessageData[staffID]);
//	if (![[[midiSetupArray objectAtIndex:staffID] cellAtRow:0 column:0] isEnabled]) return -1;
//	return [trackController soundMessageOnTrack:staffID];
}
/***************************************/
- (void)passDLSInstrument:(int)pNum :(int)bankData :(NSString *)name
{
	[[qtNameForm cellAtRow:whichDLSStaff column:0] setTextColor:dlsColor];
	[[synthNameForm cellAtRow:whichDLSStaff column:0] setTextColor:dlsColor];
	[[qtNameForm cellWithTag:whichDLSStaff] setStringValue:name];
	[[synthNameForm cellWithTag:whichDLSStaff] setStringValue:@"DLSMusicDevice"];
	[[[midiSetupArray objectAtIndex:whichDLSStaff] cellAtRow:0 column:MIDI_PATCH] setIntValue:pNum];	
	[[[midiSetupArray objectAtIndex:whichDLSStaff] cellAtRow:0 column:DLS_BANK] setIntValue:bankData];	
	
}
/***************************************/
- (void)passAUInstrument:(int)pNum :(int)bankData :(NSString *)name  // needs to be modified for multiple AUS

{
	[[qtNameForm cellAtRow:whichAUStaff column:0] setTextColor:auColor];
	[[synthNameForm cellAtRow:whichAUStaff column:0] setTextColor:auColor];
	[[qtNameForm cellWithTag:whichAUStaff] setStringValue:name];
	[[synthNameForm cellWithTag:whichAUStaff] setStringValue:[[[controller dlsController] audioSystem] getSynthName]];  // HERE....
	[[[midiSetupArray objectAtIndex:whichAUStaff] cellAtRow:0 column:MIDI_PATCH] setIntValue:pNum];	
	[[[midiSetupArray objectAtIndex:whichAUStaff] cellAtRow:0 column:DLS_BANK] setIntValue:bankData];	
	
}
/***************************************/
- (BOOL)qtOnStaffID:(int)gNum
{
	int sm = [trackController soundMessageOnTrack:gNum];
	return (sm == QT_OUT ? YES : NO );
}
/***************************************/
- (BOOL)dlsOnStaffID:(int)gNum
{
	int sm = [trackController soundMessageOnTrack:gNum];
	return (sm >= DLS1_OUT && sm <= DLS6_OUT ? YES : NO );
}
/***************************************/
- (BOOL)auOnStaffID:(int)gNum
{
	int sm = [trackController soundMessageOnTrack:gNum];
	return (sm >= AU_OUT && sm <= AU5_OUT ? YES : NO );
}
/***************************************/
- (BOOL)midiOnStaffID:(int)gNum
{
	int sm = [trackController soundMessageOnTrack:gNum];
	return (sm == MIDI_OUT ? YES : NO );
}
/***************************************/
- (BOOL)networkOnStaffID:(int)gNum
{
	int sm = [trackController soundMessageOnTrack:gNum];
	return (sm == NETWORK_OUT ? YES : NO );
}
/***************************************/
- (BOOL)audioOnStaffID:(int)gNum
{
	int sm = [trackController soundMessageOnTrack:gNum];
	return (sm == AUDIO_OUT ? YES : NO );
}
/***************************************/
- (BOOL)nothingOnStaffID:(int)gNum
{
	int sm = [trackController soundMessageOnTrack:gNum];
	return (sm == NOTHING_OUT ? YES : NO );
}
/***************************************/
- (BOOL)contimbreOnStaffID:(int)gNum
{
	int sm = [trackController soundMessageOnTrack:gNum];
	return (sm == CONTIMBRE_OUT ? YES : NO );
}
/***************************************/
- (IBAction)updateVolume:(id)sender
{
	int staffID = (int)[sender selectedTag];
	int vol = [self volumeValueAt:staffID];
	int channel = [self retrieveAndCheckChannel:staffID];
	int dev = [self outputDeviceOnStaff:staffID];
	if ([self midiOnStaffID:staffID]) {
#ifdef DEBUG_NA
		NSLog(@"set MIDI volume - Not implemented..\n");
#endif
	}
	else if ([self dlsOnStaffID:staffID]) {
		[[controller dlsController] changeVolume:vol :channel inModule:(dev-DLS1_OUT)];
	}
}
/**************************/
#define NUM_DLS_MODULES 6
#define LAST_MODULE 5
- (void)selectInstrumentWithPatchNum:(int)patch :(int)bank onChannel:(int)channel inModule:(int)whichModule
{	
	MusicDeviceInstrumentID instrumentID = patch-1;
//    NSLog(@"instrumentID is %d", instrumentID);
	int count;
	switch (whichModule) {
		case 0:  count = [[[controller dlsController] dlsAudioSystem0] highestPatchNumber]; break;
		case 1:  count = [[[controller dlsController] dlsAudioSystem1] highestPatchNumber]; break;
		case 2:  count = [[[controller dlsController] dlsAudioSystem2] highestPatchNumber]; break;
		case 3:  count = [[[controller dlsController] dlsAudioSystem3] highestPatchNumber]; break;
		case 4:  count = [[[controller dlsController] dlsAudioSystem4] highestPatchNumber]; break;
		case 5:  count = [[[controller dlsController] dlsAudioSystem5] highestPatchNumber]; break;
		default: count = [[[controller dlsController] dlsAudioSystem0] highestPatchNumber];
	}
	if (patch > count) instrumentID = 0;
	if (bank > 0) instrumentID += (bank << 8);
	if (whichModule > LAST_MODULE) whichModule = 0;	
	[instrumentsTable deselectAll:self];
	switch(whichModule) {
		case 0: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem0]]; break;
		case 1: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem1]]; break;
		case 2: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem2]]; break;
		case 3: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem3]]; break;
		case 4: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem4]]; break;
		case 5: [(InstrumentsDataSource *)[instrumentsTable dataSource] replaceAudioSystem:[[controller dlsController] dlsAudioSystem5]]; break;
	}
	[instrumentsTable reloadData];
	switch(whichModule) {
		case 0: [[[controller dlsController] dlsAudioSystem0] setInstrument:instrumentID forChannel:channel-1]; break;
		case 1: [[[controller dlsController] dlsAudioSystem1] setInstrument:instrumentID forChannel:channel-1]; break;
		case 2: [[[controller dlsController] dlsAudioSystem2] setInstrument:instrumentID forChannel:channel-1]; break;
		case 3: [[[controller dlsController] dlsAudioSystem3] setInstrument:instrumentID forChannel:channel-1]; break;
		case 4: [[[controller dlsController] dlsAudioSystem4] setInstrument:instrumentID forChannel:channel-1]; break;
		case 5: [[[controller dlsController] dlsAudioSystem5] setInstrument:instrumentID forChannel:channel-1]; break;
	}
}

/***************************************/
- (void)updateDLSAndAUTracks
{
	register int i;
	int channel;
	int patch;
	int bank;
	int whichModule; 
	for (i = 0; i < NEW_MAX_STAVES; i++) {
		if ([[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:0] isEnabled]) {		
			whichModule = [trackController soundMessageOnTrack:i];
			if (whichModule >= DLS1_OUT && whichModule <= DLS6_OUT) {
				channel = [self retrieveAndCheckChannel:i];
				patch = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
				bank = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
                
				if (patch < 1) patch = 1;
				[self selectInstrumentWithPatchNum:patch :bank onChannel:channel inModule:(whichModule-DLS1_OUT)];
				[[qtNameForm cellAtRow:i column:0] setTextColor:dlsColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:dlsColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[controller dlsController] instrumentNameOnChannel:channel inModule:(whichModule-DLS1_OUT)]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:@"DLSMusicDevice"];
			}			
			else if (whichModule == AU_OUT) {
				channel = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_CHAN] intValue];
				patch = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
				bank = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
				[[[controller dlsController] audioSystem] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem] auInstrumentNameOnChannel:channel]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem] getSynthName]];
			}
			else if (whichModule == AU1_OUT) {
				channel = [self retrieveAndCheckChannel:i];
				patch = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
				bank = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
				[[[controller dlsController] audioSystem1] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem1] auInstrumentNameOnChannel:channel]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem1] getSynthName]];
			}
			else if (whichModule == AU2_OUT) {
				channel = [self retrieveAndCheckChannel:i];
				patch = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
				bank = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
				[[[controller dlsController] audioSystem2] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem2] auInstrumentNameOnChannel:channel]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem2] getSynthName]];
			}
			else if (whichModule == AU3_OUT) {
				channel = [self retrieveAndCheckChannel:i];
				patch = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
				bank = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
				[[[controller dlsController] audioSystem3] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem3] auInstrumentNameOnChannel:channel]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem3] getSynthName]];
			}
			else if (whichModule == AU4_OUT) {
				channel = [self retrieveAndCheckChannel:i];
				patch = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
				bank = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
				[[[controller dlsController] audioSystem4] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem4] auInstrumentNameOnChannel:channel]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem4] getSynthName]];
			}
			else if (whichModule == AU5_OUT) {
				channel = [self retrieveAndCheckChannel:i];
				patch = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
				bank = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
				[[[controller dlsController] audioSystem5] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[synthNameForm cellAtRow:i column:0] setTextColor:auColor];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem5] auInstrumentNameOnChannel:channel]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem5] getSynthName]];
			}
		}
	}
}
/**************************************/
- (void)updateAllTracks
{
	register int i;
	int channel;
	int patch;
	int bank;
	for (i = 0; i < NEW_MAX_STAVES; i++) {
		if ([[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:0] isEnabled]) {
 			if ([trackController soundMessageOnTrack:i] == AU_OUT) {
				channel = [self retrieveAndCheckChannel:i];
				patch = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
				bank = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
				[[[controller dlsController] audioSystem] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem] auInstrumentNameOnChannel:channel]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem] getSynthName]];
			}
			else if ([trackController soundMessageOnTrack:i] == AU1_OUT) {
				channel = [self retrieveAndCheckChannel:i];
				patch = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
				bank = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
				[[[controller dlsController] audioSystem1] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem1] auInstrumentNameOnChannel:channel]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem1] getSynthName]];
			}
			else if ([trackController soundMessageOnTrack:i] == AU2_OUT) {
				channel = [self retrieveAndCheckChannel:i];
				patch = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
				bank = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
				[[[controller dlsController] audioSystem2] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem2] auInstrumentNameOnChannel:channel]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem2] getSynthName]];
			}
			else if ([trackController soundMessageOnTrack:i] == AU3_OUT) {
				channel = [self retrieveAndCheckChannel:i];
				patch = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
				bank = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
				[[[controller dlsController] audioSystem3] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem3] auInstrumentNameOnChannel:channel]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem3] getSynthName]];
			}
			else if ([trackController soundMessageOnTrack:i] == AU4_OUT) {
				channel = [self retrieveAndCheckChannel:i];
				patch = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
				bank = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
				[[[controller dlsController] audioSystem4] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem4] auInstrumentNameOnChannel:channel]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem4] getSynthName]];
			}
			else if ([trackController soundMessageOnTrack:i] == AU5_OUT) {
				channel = [self retrieveAndCheckChannel:i];
				patch = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
				bank = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
				[[[controller dlsController] audioSystem5] auSelectInstrumentWithPatchNum:patch :bank onChannel:channel];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem5] auInstrumentNameOnChannel:channel]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:[[[controller dlsController] audioSystem5] getSynthName]];
			}
		}
	}
}	
/***************************************/
- (void)updateAllDLSTracks
{
    
	register int i;
	int channel;
	int patch;
	int bank;
	int whichModule = 0; 
	for (i = 0; i < NEW_MAX_STAVES; i++) {
		if ([[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:0] isEnabled]) {			whichModule = [trackController soundMessageOnTrack:i];
			if (whichModule >= DLS1_OUT && whichModule <= DLS6_OUT) {
				channel = [self retrieveAndCheckChannel:i];
				patch = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
				bank = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
				[self selectInstrumentWithPatchNum:patch :bank onChannel:channel inModule:(whichModule-DLS1_OUT)];
				[[qtNameForm cellAtRow:i column:0] setStringValue:[[controller dlsController] instrumentNameOnChannel:channel inModule:(whichModule-DLS1_OUT)]];
				[[synthNameForm cellAtRow:i column:0] setStringValue:@"DLSMusicDevice"];
			}
		}
	}
}	
/***************************************/
- (void)enableTracks:(int)numTracks
{
	register int i;
	for (i = NEW_MAX_STAVES-1; i >= 0; i--) {
		if (i < numTracks - 1) {
			if (![[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_CHAN] isEnabled]) {
				[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_CHAN] setEnabled:YES];
				[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] setEnabled:YES];
				[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_TRANS] setEnabled:YES];
				[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_BANK] setEnabled:YES];
				[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] setEnabled:YES];
				[[qtNameForm cellAtRow:i column:0] setEnabled:YES];
				[[synthNameForm cellAtRow:i column:0] setEnabled:YES];
				[[midiVolumeOutlet cellAtRow:i column:0] setEnabled:YES];
				[[panningOutlet cellAtRow:i column:0] setEnabled:YES];
				[[dlsButtonMatrix cellAtRow:i column:0] setEnabled:YES];
				[[netConnectOutlet cellAtRow:i column:0] setEnabled:YES];
				[trackController enableMenuAt:i :YES];
			}
		}
		else {
			if ([[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_CHAN] isEnabled]) {
				[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_CHAN] setEnabled:NO];
				[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] setEnabled:NO];
				[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_TRANS] setEnabled:NO];
				[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_BANK] setEnabled:NO];
				[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] setEnabled:NO];
				[[qtNameForm cellAtRow:i column:0] setEnabled:NO];
				[[synthNameForm cellAtRow:i column:0] setEnabled:NO];
				[[midiVolumeOutlet cellAtRow:i column:0] setEnabled:NO];
				[[panningOutlet cellAtRow:i column:0] setEnabled:NO];
//				[[qtButtonMatrix cellAtRow:i column:0] setEnabled:NO];
				[[dlsButtonMatrix cellAtRow:i column:0] setEnabled:NO];
				[[netConnectOutlet cellAtRow:i column:0] setEnabled:NO];
				[trackController enableMenuAt:i :NO];
			}
		}
	}
}
/***************************************/
/****************************************/
- (void)setAllDLSPatches:(int)slider
{
	register int i;
	int dev, num, channel;
	for (i = 0; i < NEWER_SETUP_FORM_LENGTH; i++) {
		dev = [self outputDeviceOnStaff:i];
		if (dev >= DLS1_OUT && dev <= DLS6_OUT) {
			channel = [self retrieveAndCheckChannel:i];
			num = [[controller dlsController] instrumentNumberAtPatch:slider inModule:(dev-DLS1_OUT)];
			[self selectInstrumentWithPatchNum:num :0 onChannel:channel inModule:(dev-DLS1_OUT)];
			[[qtNameForm cellWithTag:i] setStringValue:[[controller dlsController] instrumentNameOnChannel:channel inModule:(dev-DLS1_OUT)]];
			[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] setIntValue:num];
			[[synthNameForm cellWithTag:i] setStringValue:@"DLSMusicDevice"];
		}
	}	
}        
/****************************************/
- (IBAction)setPatch:(id)sender
{
//	int whichTag = ([sender selectedTag] - 3) / 4;
	int whichTag = (int)[(NSButton *)sender tag];
	int pNum =  [[[midiSetupArray objectAtIndex:whichTag] cellAtRow:0 column:MIDI_PATCH] intValue];
	int bank = [[[midiSetupArray objectAtIndex:whichTag] cellAtRow:0 column:DLS_BANK] intValue];
	int dev = [self outputDeviceOnStaff:whichTag];
	int net = [[netConnectOutlet cellAtRow:whichTag column:0] intValue];
	int channel;
	char *name;
	if (dev == MIDI_OUT) {
		name = (char *)[[[[midiSetupArray objectAtIndex:whichTag] cellAtRow:0 column:MIDI_BANK] stringValue] UTF8String];
		[[qtNameForm cellAtRow:whichTag column:0] setStringValue:[NSString stringWithFormat:@"Patch %d", pNum]];
		[[synthNameForm cellAtRow:whichTag column:0] setStringValue:[NSString stringWithFormat:@"Midi Bank %s", name]];
	}
	else if (dev == QT_OUT) {
		[[qtNameForm cellWithTag:whichTag] setStringValue:@""];
		[[synthNameForm cellWithTag:whichTag] setStringValue:@"Default Synth"];
	}
	else if (dev >= DLS1_OUT && dev <= DLS6_OUT) {
		channel = [self retrieveAndCheckChannel:whichTag];
		[self selectInstrumentWithPatchNum:pNum :bank onChannel:channel inModule:(dev-DLS1_OUT)];
		[[qtNameForm cellWithTag:whichTag] setStringValue:[[controller dlsController] instrumentNameOnChannel:channel inModule:(dev-DLS1_OUT)]];
		[[synthNameForm cellWithTag:whichTag] setStringValue:@"DLSMusicDevice"];
	}
	else if (dev == AU_OUT) {
		channel = [self retrieveAndCheckChannel:whichTag];
		[[[controller dlsController] audioSystem] auSelectInstrumentWithPatchNum:pNum :bank onChannel:channel];
		[[qtNameForm cellWithTag:whichTag] setStringValue:[[[controller dlsController] audioSystem] auInstrumentNameOnChannel:channel]];
		[[synthNameForm cellWithTag:whichTag] setStringValue:[[[controller dlsController] audioSystem] getSynthName]];
	}
	else if (dev == AU1_OUT) {
		channel = [self retrieveAndCheckChannel:whichTag];
		[[[controller dlsController] audioSystem1] auSelectInstrumentWithPatchNum:pNum :bank onChannel:channel];
		[[qtNameForm cellWithTag:whichTag] setStringValue:[[[controller dlsController] audioSystem1] auInstrumentNameOnChannel:channel]];
		[[synthNameForm cellWithTag:whichTag] setStringValue:[[[controller dlsController] audioSystem1] getSynthName]];
	}
	else if (dev == AU2_OUT) {
		channel = [self retrieveAndCheckChannel:whichTag];
		[[[controller dlsController] audioSystem2] auSelectInstrumentWithPatchNum:pNum :bank onChannel:channel];
		[[qtNameForm cellWithTag:whichTag] setStringValue:[[[controller dlsController] audioSystem2] auInstrumentNameOnChannel:channel]];
		[[synthNameForm cellWithTag:whichTag] setStringValue:[[[controller dlsController] audioSystem2] getSynthName]];
	}
	else if (dev == AU3_OUT) {
		channel = [self retrieveAndCheckChannel:whichTag];
		[[[controller dlsController] audioSystem3] auSelectInstrumentWithPatchNum:pNum :bank onChannel:channel];
		[[qtNameForm cellWithTag:whichTag] setStringValue:[[[controller dlsController] audioSystem3] auInstrumentNameOnChannel:channel]];
		[[synthNameForm cellWithTag:whichTag] setStringValue:[[[controller dlsController] audioSystem3] getSynthName]];
	}
	else if (dev == AU4_OUT) {
		channel = [self retrieveAndCheckChannel:whichTag];
		[[[controller dlsController] audioSystem4] auSelectInstrumentWithPatchNum:pNum :bank onChannel:channel];
		[[qtNameForm cellWithTag:whichTag] setStringValue:[[[controller dlsController] audioSystem4] auInstrumentNameOnChannel:channel]];
		[[synthNameForm cellWithTag:whichTag] setStringValue:[[[controller dlsController] audioSystem4] getSynthName]];
	}
	else if (dev == AU5_OUT) {
		channel = [self retrieveAndCheckChannel:whichTag];
		[[[controller dlsController] audioSystem5] auSelectInstrumentWithPatchNum:pNum :bank onChannel:channel];
		[[qtNameForm cellWithTag:whichTag] setStringValue:[[[controller dlsController] audioSystem5] auInstrumentNameOnChannel:channel]];
		[[synthNameForm cellWithTag:whichTag] setStringValue:[[[controller dlsController] audioSystem5] getSynthName]];
	}
	else if (dev == AUDIO_OUT) {
		channel = [self retrieveAndCheckChannel:whichTag];
		[[qtNameForm cellWithTag:whichTag] setStringValue:[NSString stringWithFormat:@"Audio %d", channel]];
		[[synthNameForm cellWithTag:whichTag] setStringValue:@"Audio Track"];
	}
	else if (dev == NETWORK_OUT) {
		[[qtNameForm cellWithTag:whichTag] setStringValue:[NSString stringWithFormat:@"Network %d", net]];
		[[synthNameForm cellWithTag:whichTag] setStringValue:@"Network Track"];
	}
	else if (dev == CONTIMBRE_OUT) {
		[[qtNameForm cellWithTag:whichTag] setStringValue:[NSString stringWithFormat:@"Contimbre"]];
		[[synthNameForm cellWithTag:whichTag] setStringValue:@"ePlayer"];
	}
	else if (dev == NOTHING_OUT) {
		[[qtNameForm cellWithTag:whichTag] setStringValue:@"No Patch"];
		[[synthNameForm cellWithTag:whichTag] setStringValue:@"No Output"];
	}
}
/*******************************/
- (BOOL)midiOn
{
	return YES;
}
/*******************************/
- (BOOL)dspOn
{
	return NO;
}
/*******************************/
- (BOOL)quicktimeOn
{
	if (NSAppKitVersionNumber <= NSAppKitVersionNumber10_5) return YES;
	else return NO;
}
/*******************************/
- (void)connectDLSInstrument
{
	NSPoint p = NSMakePoint(0.0, 4000.0);
	[[midiScrollView documentView] scrollPoint:p];

	[pnoOctaveD1 setTag:0];
	[pnoOctaveD2 setTag:1];
	[pnoOctaveD3 setTag:2];
	[pnoOctaveD4 setTag:3];	
	instrumentsDataSource = [[InstrumentsDataSource alloc] initWithAudioSystem:[[controller dlsController] dlsAudioSystem0]];
	[instrumentsTable setDataSource:instrumentsDataSource];
		
	[[NSNotificationCenter defaultCenter]
		 addObserver:self selector:@selector(instrumentsTableSelectionChanged:)
		 name:@"NSTableViewSelectionDidChangeNotification" object:instrumentsTable];
}
/**************************/
- (void)loadTrackLabels
{
	NSString *label0, *label1, *label2;
	int numStaves = (int)[voices count] / voicesPerStaff;
	int i;
	System *sys = [self findSystemFromMeasure:0];
	for (i = 0; i < numStaves; ++i) {
		if (i > 0 ) label0 = [[sys findStaffObjIfPresentOrHiddenWithGNum:i-1] secondString];
		else label0 = @"";
		label1 = [[sys findStaffObjIfPresentOrHiddenWithGNum:i] mainString];
		label2 = [[sys findStaffObjIfPresentOrHiddenWithGNum:i] secondString];
		if ([label2 isEqualToString:@""] && [label0 isEqualToString:@""]) [[trackLabelOutlet cellAtRow:i column:0] setStringValue:label1];
		else if ([label0 isEqualToString:@""]) 
			[[trackLabelOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithFormat:@"%@ %@", label2, label1]];
		else if ([label2 isEqualToString:@""]) 
			[[trackLabelOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithFormat:@"%@ %@", label0, label1]];
		else [[trackLabelOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithFormat:@"%@ %@ %@", label0, label2, label1]];
	}
}
/**************************/
/**************************/
- (void)updateInstrument
{
    int channel = [self whichDLSChannel];
	int activeDLS = [[controller dlsController] activeDLS];
    int instrumentIndex = (int)[instrumentsTable selectedRow];
    MusicDeviceInstrumentID instrumentID;
	DLSAudioSystem *whichSystem = [[controller dlsController] dlsAudioSystem0];
	switch (activeDLS) {
		case 0: whichSystem = [[controller dlsController] dlsAudioSystem0]; break;
		case 1: whichSystem = [[controller dlsController] dlsAudioSystem1]; break;
		case 2: whichSystem = [[controller dlsController] dlsAudioSystem2]; break;
		case 3: whichSystem = [[controller dlsController] dlsAudioSystem3]; break;
		case 4: whichSystem = [[controller dlsController] dlsAudioSystem4]; break;
		case 5: whichSystem = [[controller dlsController] dlsAudioSystem5]; break;
	}
	instrumentID = [whichSystem instrumentIDAtIndex:instrumentIndex];
	[self updateMIDIDetails];
	[whichSystem setInstrument:instrumentID forChannel:channel-1];
}
/**************************/

- (void)instrumentsTableSelectionChanged:(NSNotification*)notification
{
    int channel = [self whichDLSChannel];
	int activeDLS = [[controller dlsController] activeDLS];
    int instrumentIndex = (int)[instrumentsTable selectedRow];
    MusicDeviceInstrumentID instrumentID;
	DLSAudioSystem *whichSystem = [[controller dlsController] dlsAudioSystem0];
	switch (activeDLS) {
		case 0: whichSystem = [[controller dlsController] dlsAudioSystem0]; break;
		case 1: whichSystem = [[controller dlsController] dlsAudioSystem1]; break;
		case 2: whichSystem = [[controller dlsController] dlsAudioSystem2]; break;
		case 3: whichSystem = [[controller dlsController] dlsAudioSystem3]; break;
		case 4: whichSystem = [[controller dlsController] dlsAudioSystem4]; break;
		case 5: whichSystem = [[controller dlsController] dlsAudioSystem5]; break;
	}
	instrumentID = [whichSystem instrumentIDAtIndex:instrumentIndex];
	[self updateMIDIDetails];
	[whichSystem setInstrument:instrumentID forChannel:channel-1];
}
/**************************/
- (void)updateMIDIDetails
{
	int activeDLS = [[controller dlsController] activeDLS];
    int instrumentIndex = (int)[instrumentsTable selectedRow];
    MusicDeviceInstrumentID instrumentID;
	MIDIInstrumentKH instrumentKH;
	switch (activeDLS) {
		case 0: 
			instrumentID = [[[controller dlsController] dlsAudioSystem0] instrumentIDAtIndex:instrumentIndex];
			instrumentKH = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
			[self passDLSInstrument:instrumentKH.programChange + 1 :instrumentKH.bankData :[[[controller dlsController] dlsAudioSystem0] nameOfInstrument:instrumentID]];
			break;
		case 1:
			instrumentID = [[[controller dlsController] dlsAudioSystem1] instrumentIDAtIndex:instrumentIndex];
			instrumentKH = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
			[self passDLSInstrument:instrumentKH.programChange + 1 :instrumentKH.bankData :[[[controller dlsController] dlsAudioSystem1] nameOfInstrument:instrumentID]];
			break;
		case 2:
			instrumentID = [[[controller dlsController] dlsAudioSystem2] instrumentIDAtIndex:instrumentIndex];
			instrumentKH = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
			[self passDLSInstrument:instrumentKH.programChange + 1 :instrumentKH.bankData :[[[controller dlsController] dlsAudioSystem2] nameOfInstrument:instrumentID]];
			break;
		case 3:
			instrumentID = [[[controller dlsController] dlsAudioSystem3] instrumentIDAtIndex:instrumentIndex];
			instrumentKH = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
			[self passDLSInstrument:instrumentKH.programChange + 1 :instrumentKH.bankData :[[[controller dlsController] dlsAudioSystem3] nameOfInstrument:instrumentID]];
			break;
		case 4:
			instrumentID = [[[controller dlsController] dlsAudioSystem4] instrumentIDAtIndex:instrumentIndex];
			instrumentKH = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
			[self passDLSInstrument:instrumentKH.programChange + 1 :instrumentKH.bankData :[[[controller dlsController] dlsAudioSystem4] nameOfInstrument:instrumentID]];
			break;
		case 5:
			instrumentID = [[[controller dlsController] dlsAudioSystem5] instrumentIDAtIndex:instrumentIndex];
			instrumentKH = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
			[self passDLSInstrument:instrumentKH.programChange + 1 :instrumentKH.bankData :[[[controller dlsController] dlsAudioSystem5] nameOfInstrument:instrumentID]];
			break;
	}
}

/*******************************/
- (int)octave { return 3; }
/*******************************/
- (int)getBankAt:(int)gNum
{
    char c = midiBanks[gNum];
//	const char *bank = [[[[midiSetupArray objectAtIndex:(gNum % NEW_MAX_STAVES)] cellAtRow:0 column:MIDI_BANK] stringValue] UTF8String];
	if (c == 'A') return 0;
	else if (c == 'a') return 0;
	else if (c == 'B') return 1;
	else if (c == 'b') return 1;
	else if (c == 'C') return 2;
	else if (c == 'c') return 2;
	else if (c == 'D') return 3;
	else if (c == 'd') return 3;
	else if (c == 'E') return 4;
	else if (c == 'e') return 4;
	else if (c == 'F') return 5;
	else if (c == 'f') return 5;
	else if (c == 'G') return 6;
	else if (c == 'g') return 6;
	else if (c == 'H') return 7;
	else if (c == 'h') return 7;
	else return 0;
}
/***************************/	
- (int)getChannelOfGStaff:(int)gNum
{
	int rawChannel, rawBank;
	rawBank  = [self getBankAt:gNum];
	rawChannel = [self retrieveAndCheckChannel:(gNum % NEW_MAX_STAVES)];
	
	return (rawBank * 16) + rawChannel;
}
/***************************************/
/****************************************/
- (int)channelOnStaff:(int)staffID
{
	if (staffID >= NEW_MAX_STAVES) staffID = 0;
	if (![[[midiSetupArray objectAtIndex:staffID] cellAtRow:0 column:0] isEnabled]) return -1;
	return [self retrieveAndCheckChannel:staffID];
}
/***************************************/
/****************************************/
- (BOOL)dlsOn 
{ 
	return YES; 
}
/***************************************/
/***************************************/
- (void)updateInstrumentDisplay
{
	[self switchDisplayToModule:[[controller dlsController] activeDLS]];
}

/****************************************/
- (BOOL)auOn 
{ 
	return YES; 
}
/***************************************/	
- (IBAction)changeNetwork:(id)sender
{
	int whichOne = [sender selectedRow] % NEW_MAX_STAVES;
	if ([trackController soundMessageOnTrack:whichOne] == NETWORK_TAG) {
		int net = [sender intValue];
		[[qtNameForm cellAtRow:whichOne column:0] setStringValue:[NSString stringWithFormat:@"Network %d", net]];
		[[synthNameForm cellAtRow:whichOne column:0] setStringValue:@"Network Track"];
	}
}
/****************************************/
- (BOOL)knowsPagesFirst:(int *)firstPageNum last:(int *)lastPageNum
{
    *firstPageNum = 1;
    *lastPageNum = (int)[pageViewList count];
    return YES;
}
/*****************************/
- (void)scoreAccidentalUp
{
    [[controller editor] rotateAccidental:1];
}
/*****************************/
- (void)scoreAccidentalDown
{
   [[controller editor] rotateAccidental:-1];
 }
/*****************************/
- (void)scoreInsertRest
{
    [[controller chooser] autoRest];
}
/**************************/
- (void)setCustomNoteHead:(CustomNoteHead *)cHead :(int)tag
{
	CustomNoteHead *newHead = [cHead copy];
	scoreHeads[tag] = newHead;
}
/**************************/
- (void)changeCustomNoteHeadTo:(int)tag
{
	CustomNoteHead *whichHead = scoreHeads[tag];
	if (!whichHead) return;
	NSImage *theImage = [whichHead headImage];
	if (!theImage) return;
	[[controller editor] changeNoteheadTo:tag + CUSTOM_HEAD1];
}
/**************************/
- (CustomNoteHead *)getNoteHeadAt:(int)whichHead
{
	return scoreHeads[whichHead]; 
}
    
/**************************/
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
    
- (BOOL)isRestorable { return YES; }

    
- (void)encodeRestorableStateWithCoder:(NSCoder *)coder {
    [super encodeRestorableStateWithCoder:coder];
}
/************************/
- (void)restoreStateWithCoder:(NSCoder *)coder {
    [super restoreStateWithCoder:coder];
    
    
}
- (void)tryInvalidateRestorableState {
    if ([previewWindow respondsToSelector:@selector(invalidateRestorableState)]) {
        [previewWindow invalidateRestorableState];
    }
}
#endif
/****************************/
- (void)scrollMeasure:(int)mNum
{
    id page;
    mNum = mNum - 1;
    if (mNum < 0) mNum = 0;
    if (mNum >= [mInfoList count]) mNum = (int)[mInfoList count] - 1;
    page = [self findPageOfMeasure:mNum];
    if (page != CPAGE) {
        [self shiftPage:[page pageNumber]];
    }
    [self setBeatCounter:0.0];
    cMeasure = mNum;
    [self displayMeasureNum];
    if ([self alignmentOn]) [self setCursor];
    
    NSRect rect = [[mInfoList objectAtIndex:mNum] scrollRect];
    rect = NSInsetRect(rect, -24.0, -24.0);
    rect.origin.x -= 48.0;
    rect.size.width += 48.0;
    NSRect visRect = [self documentVisibleRect];
    if (rect.size.width > visRect.size.width) rect.size.width = visRect.size.width;
    if (rect.size.height > visRect.size.height) {
        rect.origin.y += (rect.size.height - visRect.size.height - 12.0);
        rect.size.height = visRect.size.height;
    }
    
    
    if (multiPageDisplay) rect.origin.x += [CPAGEVIEW multiPageStartX];
//    float topVis = NSMaxY(visRect);
//    float topRect = NSMaxY(rect);
//    float delta = topVis - topRect;
//   float deltaX = NSMaxX(visRect) - NSMaxX(rect);
    
    if (!NSIsEmptyRect(visRect)) {
        if (!NSContainsRect(visRect, rect)) {
            [[self documentView] scrollRectToVisible:rect];

   //         [self animatedScrollBy:NSMakeSize(deltaX, delta)];
            [[self horizontalScroller] display];
            [[self verticalScroller] display];
        }
    }
    [self doMomentaryFlashMeasure:mNum];
}
/****************************/
// this moves the measure to the top of the visible region without a measure flash
- (void)scrollTopMeasure:(int)mNum
{
    id page;
    mNum = mNum - 1;
    if (mNum < 0) mNum = 0;
    if (mNum >= [mInfoList count]) mNum = (int)[mInfoList count] - 1;
    page = [self findPageOfMeasure:mNum];
    if (page != CPAGE) {
        [self shiftPage:[page pageNumber]];
    }
    [self setBeatCounter:0.0];
    cMeasure = mNum;
    [self displayMeasureNum];
    if ([self alignmentOn]) [self setCursor];
    
    NSRect rect = [[mInfoList objectAtIndex:mNum] scrollRect];
    rect = NSInsetRect(rect, -12.0, -12.0);
    NSRect visRect = [self documentVisibleRect];
    if (multiPageDisplay) rect.origin.x += [CPAGEVIEW multiPageStartX];
    float topVis = NSMaxY(visRect);
    float topRect = NSMaxY(rect);
    float delta = topVis - topRect;

    if (!NSIsEmptyRect(visRect)) {
        [self animatedScrollBy:NSMakeSize(0.0, delta)];
        [[self horizontalScroller] display];
        [[self verticalScroller] display];        
    }
}
/***************************************/
- (void)highlightMeasure:(int)mNum
{
    if (mNum == NO_FLASH_MEASURE) {
        if (momentaryFlashMeasure != NO_FLASH_MEASURE) {
            NSRect oldRect = [[mInfoList objectAtIndex:momentaryFlashMeasure] measureRect];
            momentaryFlashMeasure = NO_FLASH_MEASURE;
            [self doCache:oldRect];
        }
        return;
    }
    mNum = mNum - 1;
    if (mNum < 0) mNum = 0;
    if (mNum >= [mInfoList count]) mNum = (int)[mInfoList count] - 1;
     if (momentaryFlashMeasure != NO_FLASH_MEASURE) {
        NSRect oldRect = [[mInfoList objectAtIndex:momentaryFlashMeasure] measureRect];
        momentaryFlashMeasure = NO_FLASH_MEASURE;
        [self doCache:oldRect];
    }
    momentaryFlashMeasure = mNum;
    NSRect updateRect = [[mInfoList objectAtIndex:momentaryFlashMeasure] measureRect];
    updateRect = NSInsetRect(updateRect, -8.0, -8.0);
    [self doCache:updateRect];
}
/***************************************/
- (void)doMomentaryFlashMeasure:(int)mNum
{
    if (momentaryFlashMeasure != NO_FLASH_MEASURE) {
        NSRect oldRect = [[mInfoList objectAtIndex:momentaryFlashMeasure] measureRect];
        momentaryFlashMeasure = NO_FLASH_MEASURE;
        [self doCache:oldRect];
    }    
    momentaryFlashMeasure = mNum;
    [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(stopMomentaryFlash:) userInfo:nil repeats:NO];
    NSRect updateRect = [[mInfoList objectAtIndex:momentaryFlashMeasure] measureRect];
    updateRect = NSInsetRect(updateRect, -8.0, -8.0);
    [self doCache:updateRect];
    
}
- (int)momentaryFlashMeasure { return momentaryFlashMeasure; }
/***************************************/
- (void)stopMomentaryFlash:(NSTimer *)timer
{
    NSRect updateRect;
    if (momentaryFlashMeasure != NO_FLASH_MEASURE) {
        updateRect = [[mInfoList objectAtIndex:momentaryFlashMeasure] measureRect];
        [self doCache:updateRect] ;
    }
    momentaryFlashMeasure = NO_FLASH_MEASURE;
}
/***************************************/    
- (void)showFlashMeasure:(int)pNum
{
    if (momentaryFlashMeasure != NO_FLASH_MEASURE) {
        Page *thePage = [pageList objectAtIndex:pNum];
        if (momentaryFlashMeasure <= [thePage lastMeasure] && momentaryFlashMeasure >= [thePage firstMeasure]) {
            NSRect mRect = [[self spineFromMeasure:momentaryFlashMeasure] measureArea];
            mRect = NSInsetRect(mRect, 1.0,1.0);
            [ltYellowColor set];
            NSRectFill(mRect);
            [[NSColor blackColor] set];
        }
    }
}
/***************************************/
/***************************************/
/***************************************/
/***************************************/
- (int)momentaryFlashPage { return momentaryFlashPage; }
/***************************************/
- (void)flashPage:(int)pNum
{
    momentaryFlashPage = pNum;
    if (pNum > [pageViewList count]) pNum = (int)[pageViewList count] - 1;
    NSRect updateRect = [[pageViewList objectAtIndex:pNum] bounds];
    [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(stopMomentaryPageFlash:) userInfo:nil repeats:NO];
    [self doCache:updateRect];
}
/***************************************/
- (void)stopMomentaryPageFlash:(NSTimer *)timer
{
    NSRect updateRect = [CPAGEVIEW bounds];
    if (momentaryFlashPage != NO_FLASH_MEASURE) {
        [self doCache:updateRect];
    }
    momentaryFlashPage = NO_FLASH_MEASURE;
}
/***************************************/
- (void)showFlashPage:(int)pNum
{
    if (momentaryFlashPage != NO_FLASH_MEASURE) {
        NSRect updateRect = [[pageViewList objectAtIndex:pNum] bounds];
        [ltYellowColor set];
        NSRectFill(updateRect);
        [[NSColor blackColor] set];
    }
}
/***************************************/
- (void)scrollPage:(int)pNum
{
    int oldPage = cPage;
    [self saveOldPageValues];
    [self clearCache];
    if (pNum < 1) cPage = 0;
    else if (pNum > [pageList count] - 1) cPage = (int)[pageList count] - 1;
    else cPage = pNum;
    [pageOutlet setIntValue:cPage+1];
    [smartSlider setIntValue:cPage + 1];
    
    [self deselectTextOnPage:oldPage]; // ADDED JULY28/01
    
    [self setDocumentView];
    [self checkScale];
    [self getNewPageValues];
	
    if (multiPageDisplay) {
        [self animateMultiPage:cPage];
    }
    else [self setCursor];
    
    
    if (!multiPageDisplay) [[self pageView] updateRuler];
    [[self horizontalScroller] display];
    [[self verticalScroller] display];
    [controller doOverview];
    [self setAllControls];
}
/*******************************/
- (void)animateMultiPage:(int)thePage
{
    PageView *page = [pageViewList objectAtIndex:thePage];
    NSRect pRect = [page bounds];
    NSRect visRect = [self documentVisibleRect];
   
    if (multiPageDisplay) {
        pRect.origin.x += [page multiPageStartX];
        if (visRect.size.width < pRect.size.width) {
            pRect.size.width = visRect.size.width;
        }
        if (visRect.size.height < pRect.size.height) {
            pRect.origin.y = NSMaxY(pRect) - visRect.size.height;
            pRect.size.height = visRect.size.height;
        }
        if (NSMaxX(pRect) > NSMaxX(visRect)) {
            pRect.size.width = visRect.size.width;
        }                
        pRect.origin.x *= pageScale;
        pRect.origin.y *= pageScale;
        pRect.size.width *= pageScale;
        pRect.size.height *= pageScale;
        [self animatedScrollToRect:pRect];
        [self setCursor];
    }
}
/***************************************/
- (void)animatedScrollBy:(NSSize)size
{
    [NSAnimationContext beginGrouping];
    [[NSAnimationContext currentContext] setDuration:animationDuration];
    NSClipView* clipView = [self contentView];
    NSPoint newOrigin = clipView.bounds.origin;
    newOrigin.y -= size.height;
    newOrigin.x -= size.width;
    [[clipView animator] setBoundsOrigin:newOrigin];
    [NSAnimationContext endGrouping];
}
/***************************************/
 - (void)animatedScrollToRect:(NSRect)rect
 {
     [NSAnimationContext beginGrouping];
     [[NSAnimationContext currentContext] setDuration:animationDuration];
     NSClipView* clipView = [self contentView];
     NSPoint newOrigin = rect.origin;
     [[clipView animator] setBoundsOrigin:newOrigin];
     [NSAnimationContext endGrouping];
 }
/***************************************/
- (void)setAnimationDuration:(float)dur { animationDuration  = dur; }
    
    
/*******************************/
- (void)checkSlurFourthPoint:(NWSlur *)image
{
    System *system1,*system2;
    int mNum = [image measureNum];
    if (mNum != [image measureNum4]) {
        system1 = [self findSystemFromMeasure:mNum];
        system2 = [self findSystemFromMeasure:[image measureNum4]];
        if (system1 != system2) {
            [image setMeasureNum4:[system1 lastMeasure]];
            [image setBeatPos4:(float)([[mInfoList objectAtIndex:mNum] numBeats] - 1.0)];
            [image setx4:[self getXPosFromBeatPos:[image beatPos4] inMeasure:mNum]];
        }
    }
}
/*******************************/
- (void)checkSlurFifthPoint:(NWSlur *)image
{
    System *system1,*system2;
    int mNum = [image measureNum];
    if (mNum != [image measureNum5]) {
        system1 = [self findSystemFromMeasure:mNum];
        system2 = [self findSystemFromMeasure:[image measureNum5]];
        if (system1 != system2) {
            [image setMeasureNum5:[system1 lastMeasure]];
            [image setBeatPos5:(float)([[mInfoList objectAtIndex:mNum] numBeats])];
            [image setx5:[self getXPosFromBeatPos:[image beatPos5] inMeasure:mNum]];
        }
    }
}
 /*******************************/
/*******************************/
- (BOOL)isPrinting
{
    if ([NSGraphicsContext currentContextDrawingToScreen]) return NO;
    return YES;
}
/*******************************/
- (int)currentTempoNoteButton
{
    return (int)[(NSButton *)tempoNoteButton tag];
}
/*******************************/
- (void)updateTempoNoteTag:(int)whichNote
{
    float aTempo = tempo;
    [(NSButton *)tempoNoteButton setTag:whichNote];
    switch (whichNote) {
        case TEMPO_HNOTEDOT:
            [tempoNoteButton setImage:[NSImage imageNamed:@"note0.tif"]]; break;
        case TEMPO_HNOTE:
            [tempoNoteButton setImage:[NSImage imageNamed:@"note1.tif"]]; break;
        case TEMPO_QNOTEDOT:
            [tempoNoteButton setImage:[NSImage imageNamed:@"note2.tif"]]; break;
        case TEMPO_QNOTE:
            [tempoNoteButton setImage:[NSImage imageNamed:@"note3.tif"]]; break;
        case TEMPO_ENOTEDOT:
            [tempoNoteButton setImage:[NSImage imageNamed:@"note4.tif"]]; break;
        case TEMPO_ENOTE:
            [tempoNoteButton setImage:[NSImage imageNamed:@"note5.tif"]]; break;
        case TEMPO_SNOTEDOT:
            [tempoNoteButton setImage:[NSImage imageNamed:@"note6.tif"]]; break;
        case TEMPO_SNOTE:
            [tempoNoteButton setImage:[NSImage imageNamed:@"note7.tif"]]; break;
        default:
            [tempoNoteButton setImage:[NSImage imageNamed:@"note3.tif"]]; break;
    }
    switch (whichNote) {
        case TEMPO_HNOTEDOT: [tempoNoteOutlet setIntValue:(int)(aTempo / 3.0)]; break;
        case TEMPO_HNOTE: [tempoNoteOutlet setIntValue:(int)(aTempo / 2.0)]; break;
        case TEMPO_QNOTEDOT: [tempoNoteOutlet setIntValue:(int)(aTempo / 1.5)]; break;
        case TEMPO_QNOTE:  [tempoNoteOutlet setIntValue:(int)aTempo]; break;
        case TEMPO_ENOTEDOT: [tempoNoteOutlet setIntValue:(int)(aTempo / .75)]; break;
        case TEMPO_ENOTE: [tempoNoteOutlet setIntValue:(int)(aTempo / .5)]; break;
        case TEMPO_SNOTEDOT: [tempoNoteOutlet setIntValue:(int)(aTempo / .375)]; break;
        case TEMPO_SNOTE: [tempoNoteOutlet setIntValue:(int)(aTempo / .25)]; break;
        default: [tempoNoteOutlet setIntValue:(int)aTempo];
    }
}
/******************************/
- (void)drawExtendedSlursCrossing:(int)mNum
{
    int mNum1, mNum2;
    NSEnumerator *enum1 = [smartSlurList objectEnumerator];
    NWSmartSlur *slur;
    while ((slur = [enum1 nextObject])) {
        if ([slur nextSlur]) {
            mNum1 = [slur measureNum];
            mNum2 = [[slur nextSlur] measureNum];
            if (mNum1 < mNum && mNum2 >= mNum) {
                [[slur nextSlur] drawImage];
            }
        }
    }
}
/******************************/
/******************************/
- (BOOL)findClosestPedal:(NSPoint)pt
{
    System *theSystem = [CPAGE findSystemAboveFromY:pt.y];
    NWStaff *theStaff;
//    NWStaff *bottomStaff = [[theSystem staffList] lastObject];
//    yStart = [[theSystem lyricButtonOn:staffAssoc2] yPos];

    int mNum = [self findMeasureSameSystemFromCoords:[theSystem firstMeasure] :pt.x :pt.y];
//    int mNum = [self findMeasureFromCoords:pt.x :pt.y];
    float bPos = [self getBeatPosFromX:pt.x inMeasure:mNum];
    NWExtendedPedal *foundPedal = nil;
    float distance = 1000.0;
    NWGraphics *image;
    NSEnumerator *enum1 = [splitGraphicList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == EXTENDED_PEDAL) {
            if ([image measureNum] == [image measureNum2]) {
                if ([image measureNum] == mNum && bPos > [image beatPos] && bPos < [image beatPos2]) {
                    if (fabs(pt.y - [image y1]) < distance) {
                        distance = fabs(pt.y - [image y1]);
                        foundPedal = (NWExtendedPedal *)image;
                    }
                }
            }
            if ([image measureNum] == mNum) {
                if (bPos > [image beatPos]) {
                    if (fabs(pt.y - [image y1]) < distance) {
                        distance = fabs(pt.y - [image y1]);
                        foundPedal = (NWExtendedPedal *)image;
                    }
                }
            }
            else if ([image measureNum2] == mNum) {
                if (bPos < [image beatPos2]) {
                    if (fabs(pt.y - [image y1]) < distance) {
                        distance = fabs(pt.y - [image y1]);
                        foundPedal = (NWExtendedPedal *)image;
                    }
                }
            }
            else if ([image measureNum] < mNum && [image measureNum2] > mNum) {
                
                theStaff = [theSystem findGlobalStaff:[[image staffAssoc] gStaffNum]];
                if (theStaff) {
                    float imageY = [[theSystem lyricButtonOn:theStaff] yPos];
                    if (fabs(pt.y - imageY) < distance) {
                        distance = fabs(pt.y - imageY);
                        foundPedal = (NWExtendedPedal *)image;
                    }
                }
            }
        }
    }
    if (foundPedal) {
        [ undoer setUndoType:UNDO_ADD_PEDAL_MARKER];
        [undoer setNAScore:self];
        [undoer emptyCopyList];
        [undoer saveCopy:foundPedal];
        [foundPedal addNewPoint:mNum :bPos :pt.x];
        [self doCache:[foundPedal getExtendedEraseRect]];
        return YES;
    }
    return NO;
}
/*************************/
- (void)buildPedalWith:(NWExtendedPedal *)pedal beginningWith:(float)startTime :(float)bMult inVoice:(int)vNum
{
    float beatDistance;
    int offVel;
    Player *player = [controller player];
    Editor *editor = [controller editor];
    startTime += ([pedal beatPos] * bMult);
    if ([pedal pedalType] != NO_BAR) {
        [player sendPedalChange:PED_DOWN  inVoice:vNum at:startTime];
    }
    if ([pedal pedalType] == END_BAR) {
        beatDistance = [editor calcDurFrom:[pedal measureNum] :[pedal beatPos] to:[pedal measureNum2] :[pedal beatPos2] inScore:self];
        [player sendPedalChange:PED_UP inVoice:vNum at:startTime + beatDistance];
    }
    PointData *data;
    NSEnumerator *enum1 = [[pedal pointList] objectEnumerator];
    while ((data = [enum1 nextObject])) {
        beatDistance = [editor calcDurFrom:[pedal measureNum] :[pedal beatPos] to:[data measureNum] :[data beatPos] inScore:self];
        offVel = [data other];
        if (offVel < 0 || offVel > 127) offVel = 0;
        [player sendPedalChange:offVel inVoice:vNum at:startTime + beatDistance - 0.1];
        [player sendPedalChange:PED_DOWN inVoice:vNum at:startTime + beatDistance + 0.1];
    }
}
/*******************************/
/******************************/
- (void)buildDynamicsFrom:(int)startM :(perfList *)perfArray withDelay:(float)delay

{
    int i = 0;
    int mNum;
    int device = DLS1_OUT;
    float bMult;
    NWImage *note;
    MeasureInfo *mInfo;
    NSEnumerator *nEnumerator;
    NSMutableArray *aVoice, *nList;
    NSEnumerator *enumerator = [voices objectEnumerator];
    [contimbreList removeAllObjects];
    float startTime = 0.0;
    while ((aVoice = [enumerator nextObject])) {
        if ([self checkMutesAndSolos:i]) {
            device = [self soundMessageAt:(i / voicesPerStaff)];
            if (device == CONTIMBRE_OUTCODE  || [controller playsDynamics] ) {
                if (i % voicesPerStaff == 0) {
                    CTStaff *staff = [[CTStaff alloc] init];
                    [staff setStaffID: i /voicesPerStaff];
                    [contimbreList addObject:staff];
                }
                int j = 0;
                while ((*perfArray)[j] != DONE_MEASURES) {
                    mNum = (*perfArray)[j++];
                    mInfo = [mInfoList objectAtIndex:mNum];
                    bMult = [mInfo beatMultiplier];
                    nEnumerator = [[[aVoice objectAtIndex:mNum] noteList] objectEnumerator];
                    nList = [[aVoice objectAtIndex:mNum] noteList];
                    while ((note = [nEnumerator nextObject])) {
                        if (isADynamic([note routineCode])) {
                            float roundBeat = ((int)([note beatPos] * 4.0)) / 4.0;
                            roundBeat *= bMult;
                            [[contimbreList lastObject] addDynamicMarker:[note routineCode] :roundBeat + startTime + delay :device];
                        }
                        else if ([note routineCode] == CRESC) {
                            float crescDur = [[controller editor] calcDurFrom:[note measureNum] :[note beatPos] to:[(NWGraphics *)note measureNum2] :[(NWGraphics *)note beatPos2] inScore:self];
                            
                            if ([(NWGraphics *)note hasNiente]) {
                                if (crescDur > 0.0) {
                                     [[contimbreList lastObject] addDynamicMarker:PPPP :([note beatPos] * bMult) + startTime + delay - 0.1 :device];
                                }
                            }
                            
                            [[contimbreList lastObject] addCrescMarker:([note beatPos] * bMult) + startTime + delay : crescDur];
                            
                            if ([(NWGraphics *)note hasNiente]) {
                                if (crescDur < 0.0) {
                                    [[contimbreList lastObject] addDynamicMarker:PPPP :([note beatPos] * bMult) + startTime + delay + 0.1 :device];
                                }
                            }
                           
                        }
                    }
                    startTime += [[mInfoList objectAtIndex:mNum] fullMeasureDur];
                    
                }
            }
        }
        i++;
		startTime = 0.0;
    }
}
/***********************************/
- (float)findContimbreDynamic:(NWNote *)note
{
    int i;
    float velocity = 0.7;
    float startDur = [[controller editor] calcDurFrom:0 :0.0 to:[note measureNum] :[note beatPos] inScore:self];
    int staffID = [note voiceNum] / voicesPerStaff;
    for (i = 0; i < [contimbreList count]; ++i) {
        if ([(CTStaff *)[contimbreList objectAtIndex:i] staffID] == staffID) {
            velocity = [[contimbreList objectAtIndex:i] findVelocityAt:startDur];
            return velocity;
        }
    }
    return velocity;
}
/***********************************/
- (CTStaff *)findCTStaffWith:(int)staffID
{
    int i;
    for (i = 0; i < [contimbreList count]; ++i) {
        if ([(CTStaff *)[contimbreList objectAtIndex:i] staffID] == staffID) return [contimbreList objectAtIndex:i];
    }
    return nil;
}
/***********************************/
- (void)addContimbreDynamics
{
    CTStaff *ctStaff = nil;
    NSEnumerator *enum1 = [contimbreList objectEnumerator];
    while ((ctStaff = [enum1 nextObject])) {
        [self sendDynamicsOnCTStaff:ctStaff];
    }
}
/***********************************/
#define CRESC_STEP 16.0
#define MAX_DYN 127.0
#define CT_TIME_OFFSET 0.05
/***********************************/
- (void)sendDynamicsOnCTStaff:(CTStaff *)ctStaff
{
    float prevDyn = 64.0;
    float startCresc, endCresc;
    Player *player = [controller player];
    float vel, scorePos;
    NSMutableArray *dynList = [ctStaff dynamicMarkers];
    DynamicMarker *dm;
    int staffID = [ctStaff staffID];
    int counter;
    int maxCount = (int)[dynList count];
    for (counter = 0; counter < [dynList count]; ++counter) {
        dm = [dynList objectAtIndex:counter];
        int type = [dm dynamicType];
        if (type == CRESC_START || type == DIM_START) {
            startCresc = [dm scorePos];
            counter++;
            if (counter < maxCount){
                dm = [dynList objectAtIndex:counter];
                if ([dm dynamicType] == CRESC_END || [dm dynamicType] == DIM_END) {
                    endCresc = [dm scorePos];
                    counter++;
                    if (counter < maxCount){
                         dm = [dynList objectAtIndex:counter];
                        if ([dm dynamicType] == NORMAL_DYN) {
                            vel = [dm dynamicValue];
                            scorePos = [dm scorePos];
                             if (scorePos - endCresc < 0.5) {
                                endCresc = scorePos;
                                [self buildCresc:player :startCresc :prevDyn :endCresc :vel :staffID];
                                [player addDynamic:vel :staffID at:scorePos - CT_TIME_OFFSET inVoice:staffID * voicesPerStaff inScore:self];
                                prevDyn = vel;
                            }
                            else {
                                int nextVel = (type == CRESC_START ? prevDyn + CRESC_STEP : prevDyn - CRESC_STEP);
                                if (nextVel < 0.0) nextVel = 0.0;
                                if (nextVel > MAX_DYN) nextVel = MAX_DYN;
                                [self buildCresc:player :startCresc :prevDyn :endCresc :nextVel :staffID];
                                [player addDynamic:vel :staffID at:scorePos - CT_TIME_OFFSET inVoice:staffID * voicesPerStaff inScore:self];
                                prevDyn = nextVel;
                            }
                        }
                        else if ([dm dynamicType] == CRESC_START || [dm dynamicType] == DIM_START) {  // decrement the counter and just do the previous cresc/dim
                            int nextVel = (type == CRESC_START ? prevDyn + CRESC_STEP : prevDyn - CRESC_STEP);
                            if (nextVel < 0.0) nextVel = 0.0;
                            if (nextVel > MAX_DYN) nextVel = MAX_DYN;
                            [self buildCresc:player :startCresc :prevDyn :endCresc :nextVel :staffID];
                            prevDyn = nextVel;
                            counter--;
                        }
                    }
                    else { // this must be the last cresc or descres in the list...
                        int nextVel = (type == CRESC_START ? prevDyn + CRESC_STEP : prevDyn - CRESC_STEP);
                        if (nextVel < 0.0) nextVel = 0.0;
                        if (nextVel > MAX_DYN) nextVel = MAX_DYN;
                        [self buildCresc:player :startCresc :prevDyn :endCresc :nextVel :staffID];
                        prevDyn = nextVel;
                    }
                }
            }
        }
        else if (type == NORMAL_DYN) {
            vel = [dm dynamicValue];
            scorePos = [dm scorePos];
            [player addDynamic:vel :staffID at:scorePos - CT_TIME_OFFSET inVoice:staffID * voicesPerStaff inScore:self];
            prevDyn = vel;
        }
    }
}
#define TIMER_INC 0.05
/***********************************/
- (void)buildCresc:(Player *)player :(float)startScore :(float)startDyn :(float)endScore :(float)endDyn :(int)staffID
{
    float timer = startScore;
    float diff = endDyn - startDyn;
    float durDiff = endScore - startScore;
    float newDyn;
    while (timer < endScore) {
        newDyn = (diff * (timer - startScore) / durDiff) + startDyn;
        [player addDynamic:newDyn :staffID at:timer - CT_TIME_OFFSET inVoice:staffID * voicesPerStaff inScore:self];        
        timer += TIMER_INC;
    }
}
/***********************************/

- (void)drawHeaderTextInView:(PageView *)pView
{
    NSEnumerator *enum1 = [headerList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
        [image drawImageInView:pView];
    }
}
/*************************/
/***********************************/
- (BOOL)shouldColourVoices
{
    BOOL cv = [[controller getPreferences] colourVoices];
    BOOL pm = [[controller getPreferences] inPerformanceMode];
    if (!cv) return NO;
    else {
        if ([controller playingScore] == self && pm) return NO;
    }
    return YES;
}
/***********************************/
/***********************************/
- (void)metroStrongButton:(int)onOff
{
    [[metroStrongButton cell] setStrength:METRO_STRONG_BUTTON];
    [metroStrongButton setState:onOff];
    
}
/***********************************/
- (void)metroWeakButton:(int)onOff
{
    [[metroStrongButton cell] setStrength:METRO_WEAK_BUTTON];
    [metroStrongButton setState:onOff];
}
/***********************************/
/***********************************/
- (void)setScoreButtons
{
    [autoPageTurnOutlet setState:autoPage];
    [howardButton setState:beamLock];
    [lockCrescButton setState:crescLock];
}
/***********************************/
/***********************************/
- (void)checkForErrors:(NSTextView *)display :(NSTextField *)comment :(BOOL)includeEmpty
{
    [display setEditable:YES];
    [display setSelectable:YES];
    [display setString:[NSString stringWithFormat:@"Checking %@\n\n", scoreName]];
    [display display];
    NSMutableArray *checkArray = [[NSMutableArray alloc] initWithCapacity:16];
    NSEnumerator *nEnumerator;
    id note;
    Measure *vm;
    NSTextStorage *storage = [display textStorage];
    [storage beginEditing];
    int maxStaff = (int)[voices count] / voicesPerStaff;
    int i, j, k;
    for (i = 0; i < maxStaff; ++i) {
        for (j = 0; j < [mInfoList count]; ++j) {
            [checkArray removeAllObjects];
            if (![[[voices objectAtIndex:i * voicesPerStaff] objectAtIndex:j] hidden]) {
                for (k = (i * voicesPerStaff); k < (i * voicesPerStaff) + voicesPerStaff; ++k) {
                    vm = [[voices objectAtIndex:k] objectAtIndex:j];
                    if (![vm hidden]) {
                        nEnumerator = [[vm noteList] objectEnumerator];
                        while ((note = [nEnumerator nextObject])) {
                            if (isANoteOrRest([note routineCode])) {
                                [checkArray addObject:note];
                            }
                        }
                    }
                }
                [comment setStringValue:[NSString stringWithFormat:@"Checking Staff %d Measure %d", i + 1, j + 1]];
                [comment display];
                [self sortAndCheck:checkArray :display :i :j :includeEmpty :storage];
             }
        }
    }
    [comment setStringValue:@"Error Check Completed"];
    [storage endEditing];
    [display display];
    
    [checkArray removeAllObjects];
     [display setEditable:NO];
    [display setSelectable:NO];
}
/***********************************/
- (void)sortAndCheck:(NSMutableArray *)checkArray :(NSTextView *)display :(int)sNum :(int)mNum :(BOOL)includeEmpty :(NSTextStorage *)storage
{
    float beatStart = 0.0;
    float beatEnd = 0.0;
    float prevBeatStart = -1.0;
    id aNote;
    MeasureInfo *mInfo = [mInfoList objectAtIndex:mNum];
    float bMult = [[mInfoList objectAtIndex:mNum] beatMultiplier];
    float fullMeasure = [mInfo fullBeats];
    MSpine *mSpine = [self spineFromMeasure:mNum];
    NSDictionary *redText = @{NSForegroundColorAttributeName : [NSColor redColor]};
    if ([mSpine compressionFactor] == 0) {	// no measure compression...
        [checkArray sortUsingSelector:@selector(compareByBeatPos:)];
        NSEnumerator *enum1 = [checkArray objectEnumerator];
        while ((aNote = [enum1 nextObject])) {
            beatStart = [aNote beatPos] * bMult;
            if (beatStart == prevBeatStart) {
            }
            else if (roundThree(beatStart) != roundThree(beatEnd)) {
                if (roundThree(beatStart) < roundThree(beatEnd)) {
                    [storage appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"Staff %d Measure %d\n", sNum + 1, mNum + 1]]];
                    [storage appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"\tOverlap Beat %.2f to %.2f\n", (beatStart / bMult) + 1.0, (beatEnd / bMult) + 1.0] attributes:redText]];
                }
                else {
                    [storage appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"Staff %d Measure %d\n",sNum + 1, mNum + 1]]];
                    [storage appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"\tGap (missing rest) Beat %.2f to %.2f\n", (beatEnd / bMult) + 1.0, (beatStart / bMult) + 1.0]attributes:redText]];
                }
            }
            if (beatStart == 0.0 && [aNote routineCode] == WHOLEREST) beatEnd = fullMeasure;
            else if (isANote([aNote routineCode]) && ([aNote startsTremoloBeam] || [aNote endsTremoloBeam])) {
                if ([aNote routineCode] == CHORD) beatEnd = (beatStart + ([[aNote mainNote] noteDuration] / 2.0));
                else beatEnd = (beatStart + ([aNote noteDuration] / 2.0));
            }
            else if ([aNote routineCode] == CHORD) beatEnd = (beatStart + [[aNote mainNote] noteDuration]);
            else beatEnd = (beatStart + [aNote noteDuration]);
            prevBeatStart = beatStart;
        }
        if (roundThree(beatEnd) != fullMeasure) {
            if (beatEnd == 0.0) {
                if (includeEmpty) {
                    [storage appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"Staff %d Measure %d\n", sNum + 1, mNum + 1]]];
                    [storage appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"\tEmpty Measure (no rest)\n"] attributes:redText]];
                }
            }
            else {
                if ( roundThree(beatEnd) > fullMeasure) {
                    [storage appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"Staff %d Measure %d\n", sNum + 1, mNum + 1]]];
                    [storage appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"\tOverlap (exceeds measure) at Beat %.2f \n", (beatStart / bMult) + 1.0] attributes:redText]];                }
                else {
                    [storage appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"Staff %d Measure %d\n", sNum + 1, mNum + 1]]];
                    [storage appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"\tIncomplete Measure (missing rest) at Beat %.2f \n", (beatEnd / bMult) + 1.0] attributes:redText]];
                }
            }
        }
    }
}
/***********************************/
- (void)collectCyphers:(NSMutableArray *)array :(int)mNum :(int)vNum :(float)beatPos including:(NWCypher *)cypher
{
    NSEnumerator *enum1 = [[[[voices objectAtIndex:vNum] objectAtIndex:mNum] noteList] objectEnumerator];
    id image;
    int steps = [cypher steps];
    float minBeat = (float)(int)[cypher beatPos];
    float maxBeat = (minBeat + 1.0);
    if ([cypher tupletValue] == 5 && [cypher noteDuration] >= 0.4) {
        minBeat = ((int)(minBeat / 2.0)) * 2.0;
        maxBeat = minBeat + 2.0;
    }
    while ((image = [enum1 nextObject])) {
        if ([image beatPos] >= maxBeat) return;
        if ([image beatPos] >= minBeat) {
            if ([image routineCode] == CYPHER && steps == [image steps] && [image beamsFromType:[[image cypher] noteType]] > 0) {
                [array addObject:image];
            }
        }
    }
}
/***********************************/
- (float)checkForExtensionsPast:(NWCypher *)firstImage
{
    float addDur = 0.0;
    Measure *vm = [[voices objectAtIndex:[firstImage voiceNum]] objectAtIndex: [firstImage measureNum]];
    float  bPos = [firstImage beatPos];
    int steps = [firstImage steps];
    NSEnumerator *enum1 = [[vm noteList] objectEnumerator];
    id image;
    if ([firstImage pitch] > 0) {
        while ((image = [enum1 nextObject])) {
            if ([image routineCode] == CYPHER && [image beatPos] > bPos) {
                if ([image beatPos] > bPos + [firstImage noteDuration] + addDur) return addDur;
                else if ([[image cypher] scaleDegree] == EXTENDER && [image steps] == steps) {
                    addDur += [image noteDuration];
                }
            }
            
        }
    }
    return addDur;
}
/***********************************/
- (void)findTuplets:(int)tValue :(NSMutableArray *)array including:(NWCypher *)orig
{
    Measure *vm = [[voices objectAtIndex:[orig voiceNum]] objectAtIndex: [orig measureNum]];
    int steps = [orig steps];
    float minBeat = (float)(int)[orig beatPos];
    float maxBeat = (minBeat + 1.0);
    if ([orig noteDuration] >= .8) {
        minBeat = ((int)(minBeat / 4.0)) * 4.0;
        maxBeat = minBeat + 4.0;
    }
    else if ([orig noteDuration] >= .4) {
        minBeat = ((int)(minBeat / 2.0)) * 2.0;
        maxBeat = minBeat + 2.0;
    }
    NSEnumerator *enum1 = [[vm noteList] objectEnumerator];
    id image;
//    int bPos = (int)[orig beatPos];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == CYPHER) {
            if ([image tupletValue] == tValue && [image beatPos] >= minBeat && [image beatPos] < maxBeat) {
                if ([image steps] == steps) [array addObject:image];
            }
            else {
                if ([array count]) {
                    if ([array indexOfObject:orig] == NSNotFound) {
                        [array removeAllObjects];
                    }
                    else return;
                }
            }
        }
    }
    if ([array count]) {
        if ([array indexOfObject:orig] == NSNotFound) {
            [array removeAllObjects];
        }
    }
}
/***********************************/
/************************/
- (void)checkStaffTypesOnNewPage
{
    if ([pageViewList count] < 2) return;
    Page *newPage = [pageList lastObject];
    Page *oldPage = [pageList objectAtIndex:[pageList count] - 2];
    System *lastSystem = [[oldPage systemList] lastObject];
    NSEnumerator *enum1 = [[lastSystem staffList] objectEnumerator];
    NWStaff *staff;
    int type;
    int gNum;
    while ((staff = [enum1 nextObject])) {
        gNum = [staff gStaffNum];
        type = [staff lastStaffType];
        [self forceStaffType:type :gNum onPage:newPage];
    }
}
/************************/
- (void)forceStaffType:(int)type :(int)gNum onPage:(Page *)page
{
    NSEnumerator *enum1 = [[page systemList] objectEnumerator];
    System *system;
    int sNum;
    while ((system = [enum1 nextObject])) {
        sNum = [system findStaffWithGNum:gNum];
        if (sNum != NO_STAFF) [[[system staffList] objectAtIndex:sNum] setRoutineCode:type];
        
    }
}
/************************/
- (void)drawTitleText:(int)pNum
{
    id tImage;
    NSEnumerator *tEnum = [titleList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
        if ([tImage routineCode] == TEXT && [tImage onPage] == pNum) {
            [tImage drawImage];
            
        }
    }
}

/************************/
/***************************************/
- (void)addObjectIfAbsent:(id)obj :(NSMutableArray *)arr
{
    if (![arr containsObject:obj]) [arr addObject:obj];
}
/***************************************/
- (void)shiftImageToDifferentVoice:(id)image :(int)oldV :(int)oldM :(int)newV :(int)newM
{
    if (isATextImage([image routineCode])) {
        if (oldM < [mInfoList count]) [[[voices objectAtIndex:oldV] objectAtIndex:oldM] softRemoveImage:image];
    }
    else if (oldM < [mInfoList count]) [[[voices objectAtIndex:oldV] objectAtIndex:oldM] removeImage:image];
    if (newM < [mInfoList count]) [[[voices objectAtIndex:newV] objectAtIndex:newM] addImage:image];
}
/***************************************/
- (void)decrementPedalsAfter:(int)mNum by:(int)num
{
    int i, j;
    int max = (int)[mInfoList count];
    Measure *vm;
    NSEnumerator *enum1, *enum2;
    PointData *data;
    id image;
    for (i = 0; i < [voices count]; ++i) {
        for (j = mNum; j < max; ++j) {
            vm = [[voices objectAtIndex:i] objectAtIndex:j];
            enum1 = [[vm noteList] objectEnumerator];
            while ((image = [enum1 nextObject])) {
                if ([image routineCode] == EXTENDED_PEDAL) {
                    enum2 = [[image pointList] objectEnumerator];
                    while ((data = [enum2 nextObject])) {
                        if ([data measureNum] - num >= 0) [data setMeasureNum:[data measureNum] - num];
                    }
                }
            }
        }
    }
}
/***************************************/
- (void)incrementPedalsAfter:(int)mNum by:(int)num
{
    int i, j;
    int max = (int)[mInfoList count];
    Measure *vm;
    NSEnumerator *enum1, *enum2;
    PointData *data;
    id image;
    for (i = 0; i < [voices count]; ++i) {
        for (j = mNum; j < max; ++j) {
            vm = [[voices objectAtIndex:i] objectAtIndex:j];
            enum1 = [[vm noteList] objectEnumerator];
            while ((image = [enum1 nextObject])) {
                if ([image routineCode] == EXTENDED_PEDAL) {
                    enum2 = [[image pointList] objectEnumerator];
                    while ((data = [enum2 nextObject])) {
                        if ([data measureNum] + num < max) [data setMeasureNum:[data measureNum] + num];
                    }
                }
            }
        }
    }
}
/***************************************/
/*******************************/
- (void)adjustBarlinesStarting:(int)sMeasure by:(int)delMeasures
{
    MSpine *spine;
    int i;
    NWSystemBarline *bl;
    int lastMeasure = (int)[mInfoList count];
    for (i = sMeasure; i < lastMeasure; ++i) {
        spine = [self spineFromMeasure:i];
        if (spine) {
            bl = [spine barline];
            [bl setMeasureNum:[bl measureNum] - delMeasures];
        }
        
    }
}
/*******************************/
/************************/
- (int)convertToOutcode:(int)inValue
{
    switch (inValue) {
        case MIDI_OUT: return MIDI_OUTCODE; break;
        case QT_OUT: return QT_OUTCODE; break;
        case DLS1_OUT: return DLS1_OUTCODE; break;
        case DLS2_OUT: return DLS2_OUTCODE; break;
        case DLS3_OUT: return DLS3_OUTCODE; break;
        case DLS4_OUT: return DLS4_OUTCODE; break;
        case DLS5_OUT: return DLS5_OUTCODE; break;
        case DLS6_OUT: return DLS6_OUTCODE; break;
        case AU_OUT: return AU_OUTCODE; break;
        case AU1_OUT: return AU1_OUTCODE; break;
        case AU2_OUT: return AU2_OUTCODE; break;
        case AU3_OUT: return AU3_OUTCODE; break;
        case AU4_OUT: return AU4_OUTCODE; break;
        case AU5_OUT: return AU5_OUTCODE; break;
        case AUDIO_OUT: return AUDIO_OUTCODE; break;
        case NETWORK_OUT: return NETWORK_OUTCODE; break;
        case CONTIMBRE_OUT: return CONTIMBRE_OUTCODE; break;
        case NOTHING_OUT: return NOTHING_OUTCODE; break;
        default: return DLS1_OUTCODE; break;
    }
}
/************************/
- (void)setupTracksUsing:(NSMutableArray *)ensembleArray :(BOOL)transposed
{
    int staffCounter = 0;
    int channelCounter = 1;
    int channelCounter2 = 1;
    InstrumentData *instr;
    InstrumentController *ic;
    int whichChannel = 1;
    int increment = 0;
    int increment2 = 0;
    NSEnumerator *enum1 = [ensembleArray objectEnumerator];
//    [soundFontArray replaceObjectAtIndex:1 withObject:@"Quicktime Music Synthesizer"];
//    [soundFontArray replaceObjectAtIndex:3 withObject:@"Quicktime Music Synthesizer"];
    [self loadSoundFont];
    while(( ic = [enum1 nextObject]))  {
        instr = [ic data];
        int patch = [instr patch];
        int trans = [instr transposition];
        int device = [instr device];
        int dlsBank = 30976;
        if (device == DLS2_OUT && patch == 128) {
            patch = 1;
            dlsBank = 30720;
        }
        
        whichChannel = (device == DLS1_OUT ? channelCounter++ : channelCounter2++);
        
        
        midiChannels[staffCounter] = whichChannel;
        midiPatches[staffCounter] = patch;
        if (device == DLS1_OUT) device += increment;
        else device += increment2;
        device = [self convertToOutcode:device];
        
        [[[midiSetupArray objectAtIndex:staffCounter] cellAtRow:0 column:MIDI_CHAN] setIntValue:whichChannel];
        [[[midiSetupArray objectAtIndex:staffCounter] cellAtRow:0 column:MIDI_PATCH] setIntValue:patch];
        [[[midiSetupArray objectAtIndex:staffCounter] cellAtRow:0 column:DLS_BANK] setIntValue:dlsBank];
        
        if (transposed) {
            midiTranspose[staffCounter] = trans;
            [[[midiSetupArray objectAtIndex:staffCounter] cellAtRow:0 column:MIDI_TRANS] setIntValue:trans];
        }
        else {
            midiTranspose[staffCounter] = 0;
            [[[midiSetupArray objectAtIndex:staffCounter] cellAtRow:0 column:MIDI_TRANS] setIntValue:0];
        }
        
        [self setSoundMessage:device at:staffCounter];
        
        if ([instr numStaves] == 2) {
            staffCounter++;
            midiChannels[staffCounter] = channelCounter;
            midiPatches[staffCounter] = patch;
            [[[midiSetupArray objectAtIndex:staffCounter] cellAtRow:0 column:MIDI_CHAN] setIntValue:whichChannel];
            [[[midiSetupArray objectAtIndex:staffCounter] cellAtRow:0 column:MIDI_PATCH] setIntValue:patch];
            [[[midiSetupArray objectAtIndex:staffCounter] cellAtRow:0 column:DLS_BANK] setIntValue:dlsBank];
            if (transposed) {
                midiTranspose[staffCounter] = trans;
                [[[midiSetupArray objectAtIndex:staffCounter] cellAtRow:0 column:MIDI_TRANS] setIntValue:trans];
            }
            else {
                midiTranspose[staffCounter] = 0;
                [[[midiSetupArray objectAtIndex:staffCounter] cellAtRow:0 column:MIDI_TRANS] setIntValue:0];
            }
            [self setSoundMessage:device at:staffCounter];
        }
        staffCounter++;
        if (channelCounter > 16) {
            channelCounter = 1;
            increment += 2;
        }
        if (channelCounter2 > 16) {
            channelCounter2 = 1;
            increment2 += 2;
        }
        
    }
    [self localLoadMidiSettings];
    [self updateAllDLSTracks];
}

/*******************************/
- (void)copyQuickScoreData:(QuickScoreController *)qsc
{
    quickScoreData = qsc;
}
/*******************************/
- (QuickScoreController *)quickScoreData { return quickScoreData; }

/*******************************/
- (id)findLastControllerBefore:(int)mNum on:(int)gNum
{
    NSInteger i;
    id aMeasure, image;
    NSEnumerator *enum1 = [[voices objectAtIndex:gNum] reverseObjectEnumerator];
    NSEnumerator *enum2;
    for (i = [[voices objectAtIndex:gNum] count] - 1; i >= mNum; i--) aMeasure = [enum1 nextObject];
    while ((aMeasure = [enum1 nextObject])) {
        enum2 = [[aMeasure noteList] reverseObjectEnumerator];
        while ((image = [enum2 nextObject])) {
            if ([image routineCode] == CONTROLLERDATA) {
                return image;
            }
        }
    }
    return nil;
}
/*******************************/
- (IBAction)paulGrid:(NSButton *)sender
{
    NSInteger tag = [sender tag];
    if (tag == 1) [paulGrid2Button setState:NO];
    else if (tag == 2) [paulGrid1Button setState:NO];
    [self updateCache];
}
/*******************************/
- (int)paulGridType
{
    if ([paulGrid1Button state] == YES)  return 1;
    else if ([paulGrid2Button state] == YES) return 2;
    else return 0;
}
/*******************************/
- (PageView *)findPageViewInMulti:(NSPoint)point
{
    if (![ self multiPageDisplay]) return nil;
    float check = point.x;
    PageView *last = nil;
    PageView *p;
    NSEnumerator *enum1 = [pageViewList objectEnumerator];
    while ((p = [enum1 nextObject])) {
        if  ([p multiPageStartX] > check) return last;
        last = p;
    }
    return last;
}
/*******************************/
- (NSString *)scoreTitle
{
    return [[scoreName  lastPathComponent] stringByDeletingPathExtension];
}
/*******************************/
- (IBAction)sendToOM:(NSButton *)sender
{
    [controller sendOMFromScore:self];
    
}
/*******************************/
- (int)lastMeasureWithNotesInVoice:(NSMutableArray *)vList
{
    int mCount =(int)[vList count] - 1;
    Measure *aMeasure;
    NSEnumerator *enum1 = [vList reverseObjectEnumerator];
    while ((aMeasure = [enum1 nextObject])) {
        if ([self measureContainsNotes:aMeasure]) return mCount;
        mCount--;
    }
    return -1;
}
/*******************************/
- (BOOL)shouldUpdateOM
{
    if (!omAutoUpdateButton) return NO;
    return [omAutoUpdateButton state];
}
/*******************************/
- (void)doOMUpdate
{
    if (omDirty) {
//        NSLog(@"doOMUpdate");
        [controller sendOMFromScore:self];
    }
    omDirty = NO;
}
/*******************************/
- (void)setOMDirty:(BOOL)yesOrNo
{
    if ([self shouldUpdateOM]) omDirty = yesOrNo;
    else omDirty = NO;
}
/*******************************/
- (float)findBarlineXAfter:(NWAncient *)image
{
    float xPos = 0.0;
    int mNum = [image measureNum];
    if (mNum >= 0 && mNum < [mInfoList count]) {
         xPos = [[[self spineFromMeasure:mNum] barline] x1];
    }
    return xPos;
}
/*******************************/
- (void)insertNewTempo:(int)noteType :(float)tempoValue :(int)mNum :(float)beatPos
{
    if (noteType == 0) {
        noteType = 2;
        tempoValue *= 2.0;
    }
    else if (noteType == 1) {
        noteType = 3;
        tempoValue *= 2.0;
    }
    else if (noteType == 10) {
        noteType = 6;
        tempoValue *= 0.5;
    }
    else if (noteType == 11) {
        noteType = 7;
        tempoValue *= 0.5;
    }
    else noteType -= 2;
    if (mNum == 0) {
        beatPos = 0.0; // shift it to beat 0
        tempoMap[0] = 0;
        tempoNoteMap[0] = noteType;
        tempoControl[0] =  mNum + 1;
        tempoControl[1] =  beatPos + 1.0;
        tempoControl[2] = tempoValue;
    }
    else {
        int whichRow = [self findFirstEmptyRow];
        tempoMap[whichRow] = 0;
        tempoNoteMap[whichRow] = noteType;
        tempoControl[whichRow * 3] =  mNum + 1;
        tempoControl[whichRow * 3 + 1] =  beatPos + 1.0;
        tempoControl[whichRow * 3 + 2] = tempoValue;
        [self setShouldUseTempoMap:YES];
        [self sortTempoMap:self];
    }
    [self setShouldUseTempoMap:YES];
    [self localTransferTempoData];
    [self calcScoreDurations];
}
/*******************************/
- (int)findFirstEmptyRow
{
    int i;
    for (i = 1; i < MAX_TEMPO_LIST3-1; i++) {
        if ([self getTempoMeasure:i] == 0) return i;
    }
    return MAX_TEMPO_LIST3-1;
}
/*******************************/
#define NO_ROW -1
- (NSPoint)getLinkPoint:(int)measureLink :(float)beatLink
{
    float y = [[[self findSystemFromMeasure:measureLink] topStaff] topLine];
    float x =  [self getXPosFromBeatPos:beatLink inMeasure:measureLink];
    return NSMakePoint(x, y);
}
/*******************************/
- (void)adjustTempoMapFrom:(int)oldM :(float)oldB to:(int)measureLink :(float)beatLink
{
    if (oldM == 0 && measureLink != 0)  {
        // we need to add a new one since we can't remove the original one....
        int nType = tempoNoteMap[0] + 2;
        float tValue = tempoControl[2];
        [self insertNewTempo:nType :tValue :measureLink :beatLink];
    }
    else {
        int whichRow = [self findRowWith:oldM :oldB];
        if (whichRow != NO_ROW) {
            [self setTempoMeasure:whichRow :measureLink + 1.0];
            [self setTempoBeat:whichRow :beatLink + 1.0];
        }
        else {
            NSLog(@"we probably need to add a new one");
        }
    }
}
/******************************/
- (void)setShouldUseTempoMap:(BOOL)yesOrNo
{
    [useTempoMap setState:yesOrNo];
}
/******************************/
- (int)findRowWith:(int)oldM :(float)oldB
{
    for (int i = 1; i < MAX_TEMPO_LIST3-1; i++) {
        if ([self getTempoMeasure:i] == oldM + 1 && [self getTempoBeat:i] == oldB + 1.0) return i;
        if ([self getTempoMeasure:i] == 0) return NO_ROW;
    }
    return NO_ROW;
}
/*******************************/
- (void)removeFromTempoMap:(NWTempoText *)textImage
{
    int mNum = [textImage measureLink];
    float bPos = [textImage beatLink];
    if (mNum == 0) return;  // don't remove the first tempo marking...
    int row = [self findRowWith:mNum :bPos];
    if (row != NO_ROW) {
        [self setTempoMeasure:row :0];
        [self setTempoBeat:row :1.0];
        [self setTempoTempo:row :0];
        [self sortTempoMap:self];
    }
}
/*******************************/
- (void)rebuildTempoMap
{
    float saveTempo = tempoControl[2];
    int saveNote = tempoNoteMap[0];
    [self initTempoData];
    [self initTempoNoteMap];
    NSEnumerator *tEnum = [textList objectEnumerator];
    NWText *tImage;
    while ((tImage = [tEnum nextObject])) {
        if ([tImage routineCode] == TEMPO_TEXT) {
            [(NWTempoText *)tImage insertNewTempo];
        }
    }
    [self sortTempoMap:nil];
    if (tempoControl[2] != saveTempo || tempoNoteMap[0] != saveNote) {
        tempoControl[2] = saveTempo;
        tempoMap[0] = saveNote;
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
 - (NSString *)getStaffLabelFromVoice:(int)vNum
 {
     int gNum = vNum / VOICES_PER_STAFF;
     NSString *str = [self findMStringFromGNum:gNum];
     if (!str || [str length] == 0) {
         str = [self findSStringFromGNum:gNum];
         if (!str || [str length] == 0) {
             str = [NSString stringWithFormat:@"staff %d", gNum + 1];
         }
     }
     return str;
 }
/*---------------------------------------*/
/*---------------------------------------*/
- (void)updateVABar:(BOOL)yesOrNo
{
    [alignmentOutlet setState:yesOrNo];
    PageView *pv = CPAGEVIEW;
    NSRect oldBounds = [vABar bounds];
    [pv setNeedsDisplayInRect:oldBounds];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void) boundsDidChange:(NSNotification *)notification
{
    NSRect newClip = [[notification object] bounds];
    if (multiPageDisplay) {
        float pageWidth = docRect.size.width * pageScale;
        float minX = NSMinX(newClip);
        float maxX = NSMaxX(newClip);
        int numberOfPages = newClip.size.width / pageWidth;
        numberOfPages += 2;
         float pageX1 = 0.0;
        float pageX2 = pageWidth;
        for (PageView *p in pageViewList) {
            pageX1 = [p multiPageStartX] * pageScale;
            pageX2 = pageX1 + pageWidth;
            if (pageX2 > minX && pageX1 < maxX) {
                [p display];
            }
            else if (pageX1 < maxX && pageX2 > minX)
            {
               [p display];
            }
        }
    }
    else {
        [CPAGEVIEW display];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)moveToNextGraphicNote
{
    int newMNum;
    float newBCounter;
    prevBeatCounter = beatCounter;
    beatCounter = [[[voices objectAtIndex:cVoice] objectAtIndex:cMeasure]
            nextBeatPositionIncludingGraphicNotesAfter:beatCounter];
    if (beatCounter == NO_BEAT_POS) {
        if (cMeasure == [mInfoList count] - 1) [self addANewPage];
        cMeasure++;
        beatCounter = [[[voices objectAtIndex:cVoice] objectAtIndex:cMeasure]
            firstBeatIncludingGraphicNotesInMeasure];
    }
    if (beatCounter == NO_BEAT_POS) {
        cMeasure--;
        beatCounter = prevBeatCounter;
        [self incrementCursorBy:[[mInfoList objectAtIndex:cMeasure] getBeatSize]];
    }
    newMNum = cMeasure;
    newBCounter = beatCounter;
    [self checkScroll];
    beatCounter = newBCounter;
    cMeasure = newMNum;
    [self setCursor];
    [beatOutlet setFloatValue:beatCounter+1.0];
    [self displayMeasureNum];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (id)findNextNoteIncludingGraphicNotes
{
    id nextNote = [[[voices objectAtIndex:cVoice] objectAtIndex:cMeasure]
        nextNoteIncludingGraphicNotesAfter:beatCounter];
    if (nextNote == nil) {
        nextNote = [[[voices objectAtIndex:cVoice] objectAtIndex:cMeasure + 1]
            firstNoteInMeasureIncludingGraphicNotes];
    }
    return nextNote;
}

/*---------------------------------------*/
/*---------------------------------------*/
- (NSRect)documentUnscaledVisibleRect
{
    NSRect vRect = self.documentVisibleRect;
    return NSIntersectionRect(vRect, docRect);
}
/*---------------------------------------*/
/*---------------------------------------*/
static CGRect lastEditMenuLocation;
    
- (void)showEditMenuAt:(CGRect)location
{
    if ([[controller getPreferences] shouldShowPopups]) {
        if (!editMenu) {
            editMenu = [[EditMenuController alloc] initWithNibName:@"EditMenuController" bundle:nil];
             editMenu.delegate = self;
        }
        if (!editMenuVisible)
            [CPAGEVIEW addSubview:editMenu.view];
        [editMenu adjustFrame:location in:self];
        editMenuVisible = YES;
        lastEditMenuLocation = location;
    }
}
/*---------------------------------------*/
- (void)showEditMenu2At:(CGRect)location
{
    if ([[controller getPreferences] shouldShowPopups]) {
        if (!editMenu2) {
            editMenu2 = [[EditMenu2Controller alloc] initWithNibName:@"EditMenu2Controller" bundle:nil];
             editMenu2.delegate = self;
        }
        if (!editMenu2Visible)
            [CPAGEVIEW addSubview:editMenu2.view];
        [editMenu2 adjustFrame:location in:self];
        editMenu2Visible = YES;
        lastEditMenuLocation = location;
    }
}

/*---------------------------------------*/
- (void)disableEditMenuLink
{
    if (editMenu) [editMenu.linkButton setState:NO];
}
/*---------------------------------------*/
- (void)enableEditMenuLink
{
    if (editMenu) [editMenu.linkButton setState:YES];
    }
/*---------------------------------------*/
- (void)hideEditMenu
{
    if (editMenuVisible) {
        editMenu.linkButton.state = NO;
        editLinkOn = NO;
        [editMenu.view removeFromSuperview];
    }
    editMenuVisible = NO;
    if (editMenu2Visible) {
        [editMenu2.view removeFromSuperview];
    }
    editMenu2Visible = NO;
}
/*---------------------------------------*/
- (void)resetEditMenu
{
    if (editMenuVisible) {
         [editMenu.view removeFromSuperview];
    }
    editMenuVisible = NO;
    if (editMenu2Visible) {
         [editMenu2.view removeFromSuperview];
    }
    editMenu2Visible = NO;
}
    /*---------------------------------------*/
enum { EDITMENU_DELETE, EDITMENU_CUT, EDITMENU_COPY, EDITMENU_PASTE, EDITMENU_SLUR, EDITMENU_BEAM, EDITMENU_ACCENT, EDITMENU_STACC,
    EDITMENU_TEN, EDITMENU_TIE, EDITMENU_ACC, EDITMENU_CRESC, EDITMENU_DECRESC, EDITMENU_OCT, EDITMENU_OCTB, EDITMENU_REST,
    EDITMENU_MREST, EDITMENU_PEDAL, EDITMENU_TRILL, EDITMENU_LINE1, EDITMENU_LINE2, EDITMENU_LINE3, EDITMENU_LINE4,
    EDITMENU_LINK, EDITMENU_LEFT, EDITMENU_RIGHT, EDITMENU_UP, EDITMENU_DOWN};

- (IBAction)doEditOperation:(NSButton *)sender
{
    NSInteger tag = [sender tag];
    switch (tag) {
        case EDITMENU_CRESC:
            [[controller editor] editBuildCresc]; break;
        case EDITMENU_DECRESC:
            [[controller editor] editBuildDecresc]; break;
        case EDITMENU_OCT:
            [[controller editor] editBuildOctava]; break;
         case EDITMENU_OCTB:
            [[controller editor] editBuildOctavaBasso]; break;
        case EDITMENU_REST:
            [[controller editor] editInsertRests]; break;
        case EDITMENU_MREST:
            [[controller editor] editBuildMRests]; break;
        case EDITMENU_PEDAL:
            [[controller editor] editBuildNewPedal :3]; break;
        case EDITMENU_TRILL:
            [[controller editor] editBuildTrill]; break;
        case EDITMENU_LINE1:
            [[controller editor] editBuildLineWithType:NORMAL_LINE :NO]; break;
        case EDITMENU_LINE2:
            [[controller editor] editBuildLineWithType:NORMAL_LINE :YES]; break;
        case EDITMENU_LINE3:
            [[controller editor] editBuildLineWithType:ARROW :NO]; break;
//            [[controller editor] editBuildLineWithType:ARROW :YES]; break;
        case EDITMENU_DELETE:
            [CONTROLLER delete:nil]; break;
        case EDITMENU_CUT:
            [CONTROLLER cut:nil]; break;
        case EDITMENU_COPY:
            [CONTROLLER copy:nil]; break;
        case EDITMENU_PASTE:
            if ([[controller editList] count] > 0) {
                [CONTROLLER paste:nil];
            }
             break;
        case EDITMENU_LINE4:
        case EDITMENU_SLUR:
            [controller slurNotes:nil]; break;
        case EDITMENU_BEAM:
            [[controller editor] editBeamGroups]; break;
        case EDITMENU_ACCENT:
            [[controller editor] addArticulations:0 :ABOVE_OR_BELOW :3];
            break;
        case EDITMENU_STACC:
            [[controller editor] addArticulations:1 :ABOVE_OR_BELOW :3];
               break;
        case EDITMENU_TEN:
            [[controller editor] addArticulations:2 :ABOVE_OR_BELOW :3];
               break;
        case EDITMENU_TIE:
            [controller tieNotes:nil];
            break;
        case EDITMENU_ACC:
            [controller showAccidental:nil];
            break;
        case EDITMENU_UP:
            [[CONTROLLER editor] arrowMove:KEYARROW_UP];
            [self showEditMenuAt:lastEditMenuLocation];
            break;
        case EDITMENU_DOWN:
            [[CONTROLLER editor] arrowMove:KEYARROW_DOWN];
            [self showEditMenuAt:lastEditMenuLocation];
             break;
        case EDITMENU_LEFT:
             [[CONTROLLER editor] arrowMove:KEYARROW_LEFT];
             [self showEditMenuAt:lastEditMenuLocation];
             break;
        case EDITMENU_RIGHT:
             [[CONTROLLER editor] arrowMove:KEYARROW_RIGHT];
            [self showEditMenuAt:lastEditMenuLocation];
            break;
        case EDITMENU_LINK:
            if (editLinkOn) editLinkOn = NO;
            else editLinkOn = YES;
            [editMenu.linkButton setState:editLinkOn];
            break;
    }
    if (tag < EDITMENU_LINK)[self hideEditMenu];

}
/*---------------------------------------*/
- (void)scaleEditMenu
{
    if (editMenuVisible && editMenu) {
        [editMenu scaleLocation:[CONTROLLER scoreView]];
    }
}
/*---------------------------------------*/
- (void)switchMode
{
    if (whatFlag != INSERT) {
        [self changeMode:INSERT];    // was controller
        [self setWhatFlag:INSERT];    // was controller
        [[controller chooser] setClearCommand:YES];
    }
    else {
        [self changeMode:SELECT];
        [self setWhatFlag:SELECT];  // KAH added this 12/12/23
    }
}
/*---------------------------------------*/
- (BOOL)isShiftKeyDown:(NSEvent *)theEvent
{
    if ([theEvent modifierFlags] & NSEventModifierFlagShift) return YES;
    if (editLinkOn) return YES;
    return NO;
}
- (NSArray<NSAttributedStringKey>* )validAttributesForMarkedText
{
    return nil;
}
    
/******************************/
    
    //DEAL WItH CHORDS....
- (void)drawDurationBarsCrossing:(int)mNum
{
//    int maxBack = 3;
    int startMNum = mNum - 1;
    NSMutableArray *aVoice;
    NSEnumerator *enumerator = [voices objectEnumerator];
    NSEnumerator *nEnumerator;
    NWImage *image;
    for (int i = 0; i < 2; ++i) {
        if (startMNum >= 0 && [self measuresOnSamePage:mNum :startMNum]) {
            while ((aVoice = [enumerator nextObject])) {
                nEnumerator = [[[aVoice objectAtIndex:startMNum] noteList] objectEnumerator];
                while ((image = [nEnumerator nextObject])) {
                    if (isAnyNote([image routineCode])) {
                        if ([(NWNote *)image drawsDuration]){
                             [image drawImage];
                        }
                    }
                }
            }
        }
        startMNum--;
    }
}
/******************************/


@end
