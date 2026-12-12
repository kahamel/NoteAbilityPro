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

/************ 
CONTENTS OF FILE:
		Class definitions for ScoreView (subclass of SyncScrollView
		which is a subclass of View)
*************/
/*********************************************************************/

#import "NWAll.h"
#import "KHScore.h"
#import "EditMenuController.h"
#import "EditMenu2Controller.h"
#import "TrackViewController.h"

@class Controller;
@class Editor;
@class MeasureMaster;
@class Undoer;
@class ScoreBuilder;
@class CustomKeySig;
@class NWLyric;
@class CustomStaff;
@class PianoOctave;
@class InstrumentsDataSource;
@class PrintCanvas;
@class CustomNoteHead;
@class ScoreWindow;
@class CTStaff;
@class NWCypher;
@class QuickScoreController;
@class CounterView;
@class NWTempoText;
@class KHScore;
@class EditMenuController;
@class ToolbarView;
/*******************************/
@interface ScoreView : NSScrollView	<NSToolbarDelegate, EditControllerDelegate,NSFontChanging, NSTextInputClient, NSPopoverDelegate>
{
	setupBlock 	cBlock;						// the crucial setup data 
	customBlock	cCustomBlock;				// the customized setupdata
	MeasureMaster	*mM;					// the MeasureMaster Object 
	NSMutableArray 	*voices;				// the voiceList in MeasureMaster 
	NSMutableArray 	*mInfoList;				// the List of measureInfo objects 
	NSMutableArray 	*pageList;				// a list of Pages 
	NSMutableArray 	*headerList;				// the headerList 
	Controller		*controller;				// a pointer to the controller 
	NSMutableArray 	*pageViewList;			// a list of pageViews
	NSCursor		*currentCursor;			// the current cursor
	VABar			*vABar;					// the VABar object
	NSPrintInfo 	*printInfo;				// the printInfo object for the score
	NSMutableArray 	*beamList;				// temporary beam list
	NSMutableArray 	*tupletList;				// temporary tuplet list
	NSMutableArray 	*lyricList;				// list of all lyrics objects used in the score
	NSMutableArray 	*textList;				// list of all text objects used in the score
	NSMutableArray 	*staffDataList;			// a list of the global staff data
#ifdef SMART_SLUR
	NSMutableArray 	*smartSlurList;			// list of all slur objects used in the score
	NSMutableArray	*splitGraphicList;		// list of all split graphics in the score...
#endif
	NSFont			*pageNumberFont;		// the font used for page numbers
	NSFont			*measureNumberFont;		// the font used for measure numbers
	NSFont			*setupFont;				// the default font
	float			labelOffset;			// distance that staff labels are offset
	float			pageScale;				// the current page scale
	float			scoreCursorPos;			// the current VABar position (x pos)
	float			beatCounter;			// the current beat position
	float			prevBeatCounter;		// the previous beat position
	float			currentImageSize;		// the current image size
	float			verseLeading;			// the current verse leading
	float			tempo;					// the tempo of the score
	int				cMeasure;				// the current measure
	int				cVoice;					// the current voice
	int				cPage;					// the current page number
	int				cVerse;					// the current verse number (for lyrics)
	int				prevMeasure;			// the previous measure number
	int				staffNumber;			// the current staff number
	int				gStaffNumber;			// the ID number of the current staff
	int				voicesPerStaff;			// the number of voices per staff (3)
	int				stemDir;				// the setting of the stem direction
	int				globalStaffCounter;		// the total number of staves 
	int				measureNumberType;		// the measure Number type
	int				measureNumberEvery;		// how often measure numbers appear
	int				measureNumberPosition;  // where the measure numbers appear
	int				measureNumberStyle;		// the style of measure numbers
	int				measureNumberDistance;  // the distance above or below the staff
	int				startMeasureNumber;		// the starting measure number
	int				startPageNumber;		// the starting page number
	int				editMode;				// the current edit mode 
	int				version;				// the version number of the score
	int				masterID;				// the master ID counter
	BOOL			measureNumberAbove;		// is there a measure number above the staff
	BOOL			measureNumberBelow;		// is there a measure number below the staff
	BOOL			cacheing;				// is cacheing on
	BOOL			printing;				// is the score being printed
	BOOL			autoBeamOn;				// is auto beam on
	BOOL			autoAdjust;				// is auto formatting on
	BOOL			shouldDrawButtons;		// should the buttons be drawn
	BOOL			hasPath;				// does the score have a file path
	BOOL			dirty;					// does the score need to be saved
	NSString		*realName;				// the full name of the score
	NSString		*scoreName;				// the short name of the score
	NSTimer			*vARef;					// the routine that updates the VABar
	NSRect			pageRect;				// the page rectangle (scaled)
	NSRect			docRect;				// the document rectangle
    
    
    
    /****** CHANGES TO DATA STRUCTURE *******/
	int				midiChannels[NEW_MAX_STAVES];  // the midu channels of all staves
	int				midiTranspose[NEW_MAX_STAVES]; // the semitone transpositions
	int				midiPatches[NEW_MAX_STAVES];   // the starting patches of all staves
	int				midiBanks[NEW_MAX_STAVES];
	int				midiPan[NEW_MAX_STAVES];
	int				midiVolume[NEW_MAX_STAVES];
	QTString		qtSynth[NEW_MAX_STAVES];
	QTString		qtInstrument[NEW_MAX_STAVES];
	int				soundMessageData[NEW_MAX_STAVES];
	int				dlsBanks[NEW_MAX_STAVES];
	int				networkChannel[NEW_MAX_STAVES];	// added for version 214...
	BOOL 			muteTracks[NEW_MAX_STAVES];
	BOOL 			soloTracks[NEW_MAX_STAVES];
    /****** CHANGES TO DATA STRUCTURE *******/

	int				perfControl[NUM_PERFORMANCE_FIELDS];  // the playback map
	BOOL			perfMapOn;				// flag to turn on or off playback map
	
	float			tempoControl[NEW_NUM_TEMPO_FIELDS];  // the tempo map
	
	BOOL			tempoMapOn;				// flag to turn on or off tempo map
	BOOL			isScrolling;			// temporary, so not saved
	BOOL			hasSystemDividers;		// should automatically add systemDividers
	BOOL			cursorOn;
	int				cBlockEncodeNum;		// setup block extension (encodes Num)
	int				cBlockEncodeDenom;		// setup block extension (encodes Denom)
	int				measureNumberCode;		// new code for mNum position
	int				measureAbove1;			// above which staff ID 1
	int				measureAbove2;			// above which staff ID 2
	int				measureHOffset;			// horizontal position of measure number (offset)
	int				measureNumberFormat;		// regular or timings....
	int				tempoMap[MAX_TEMPO_LIST3];// stores the tempo path types  increased to 120
	
	PercussionMap	percMap;
	NSString*		ipAddress[NUM_NETWORK_CHANNELS];	// added for version 214...
	int				ipPort[NUM_NETWORK_CHANNELS];	// added for version 214...
	BOOL			isNoteWriterScore;
// VERSION 1.910 - NEW TOOLBAR CONNECTIONS
    IBOutlet id		commandOutlet;
    IBOutlet id		commandBox;
    IBOutlet NSMatrix		*allTools;
    int				whatFlag;
    IBOutlet id		toolsView;
    IBOutlet id		measureControlView;
    IBOutlet id		pageControlView;
    IBOutlet id		pageOutlet;
    IBOutlet id		staffOutlet;
    IBOutlet id		measureOutlet;
    IBOutlet id		staffIDOutlet;
    IBOutlet id		smartSlider;
    IBOutlet id		beatOutlet;
    IBOutlet id		stemDirOutlet;
    IBOutlet id		playbackView;
    IBOutlet id	    toolPlay;
    IBOutlet id	    toolPlayFrom;
    IBOutlet id	    toolPause;
    IBOutlet id		scoreScaleView;
    IBOutlet id		scaleButton;
    NSRect			windowFrame;
// 1.940
    Undoer			*undoer;
    IBOutlet id		undoOutlet;
    IBOutlet id		redoOutlet;
    IBOutlet id		counterOutlet;
    IBOutlet id		realMeasureOutlet;
// 1.942
    float			printPageScale;
	
// 1.961
	IBOutlet ScoreWindow	*previewWindow;
	IBOutlet NSView		*previewView;
	BOOL			multiPageDisplay;
	IBOutlet id				multiPageButton;
	IBOutlet CounterView	*counterView;
#ifdef NA_VERSION_3
// 1.988
    IBOutlet id				activityOutlet;
//2.001
	IBOutlet id				tempView;
	IBOutlet id				tempSubview1;
	IBOutlet id				tempSubview2;
	IBOutlet id				tempSubview3;
	IBOutlet id				tempPlayCounterOutlet;
	IBOutlet id				tempPlayMeasureOutlet;
	IBOutlet id				tempPlayBeatOutlet;
    IBOutlet id	    tempPlay;
    IBOutlet id	    tempPlayFrom;
    IBOutlet id	    tempPause;
//NEW WINDOW OUTLETS 2.002
	IBOutlet id		newUndoDisplay;
	IBOutlet id		scoreDotButton;
	IBOutlet id		scoreNoteButtons;
	IBOutlet id		scoreTripletOutlet;
	IBOutlet id		scoreQuintupletOutlet;
	IBOutlet id		scoreTupletOutlet;
	IBOutlet id		scoreTuplet1Form;
	IBOutlet id		scoreTuplet2Form;
	IBOutlet id		pageButtons;
	IBOutlet id		toolButtonView;
	IBOutlet id		scoreTempoOutlet;
	IBOutlet id		scoreTempoSlider;
	IBOutlet id		incrementOutlet;
	IBOutlet id		howardButton;
	IBOutlet id		autoPageTurnOutlet;
	IBOutlet id		alignmentOutlet;
	IBOutlet id		midiToggle;
	IBOutlet id		measureBeatOutlet;
	IBOutlet id		scoreHB1;
	IBOutlet id		scoreHB2;
	IBOutlet id		scoreHB3;
	IBOutlet id		scoreHB4;
	IBOutlet id		optimizeOutlet;
	IBOutlet NSButton *lockCrescButton;
	IBOutlet KHMeteringView	*volumeMeter;
    IBOutlet NSTabView *sideView;
	AudioUnit		masterMixerUnit;
	NSTimer			*volumeTimer;
#endif	
#ifdef SMART_SLUR
	NSMutableArray	*recentList;			// added for version 238
#endif
	NSTimer			*autoSaveRef;
	BOOL			autoSaveDirty;
	IBOutlet id		autoSaveText;
	IBOutlet id		autoSaveIndicator;
	customBlockExtra	cCustomBlockExtra;				// the customized setupdata
	NSString		*soundFontName;						// no longer used --- the soundFontArray is used...
	NSString*		remotePath[NUM_NETWORK_CHANNELS];	// added for version 245...
	IBOutlet id		lastCounterOutlet;
	IBOutlet id		lastCounterView;
	IBOutlet id		lastBeatView;
	short			nwGlobalStaffPos[StdArraySize+1];
	int				gStaffCounter;
	NSMutableArray	*soundFontArray;
	BOOL			metronomeOn;
	IBOutlet id		metronomeOutlet;
	CustomKeySig	*customKeySig1;
	CustomKeySig	*customKeySig2;
	NSMutableArray	*bpfList;
	GFWDStruct		gfwdData;
	int 			modeList[NUM_TOOLS];
	int				spatialScore;				// BOOLEAN TO SET SPACIAL SCORE CHARACTERISTICS
	IBOutlet id		jumpView;
	IBOutlet id 	scoreFollowingBox;
	IBOutlet id		scoreFollowingTempoOutlet;
	NSMutableArray	*mainStrings;
	NSMutableArray	*secondStrings;
	NSMutableArray	*mainAbbrevStrings;
	NSMutableArray	*secondAbbrevStrings;
	CustomStaff 	*customStaff1;
	CustomStaff 	*customStaff2;
	CustomStaff 	*customStaff3;
	CustomStaff 	*customStaff4;
	BOOL			dataSaved;
	int				lastDrawCounter;
	NSMutableArray 	*tempoList;
	NSMutableArray 	*timeList;
	BOOL			durationsNeedUpdating;
	int				tempoNoteMap[MAX_TEMPO_LIST3]; // stores the NoteTypes for tempo
	IBOutlet id 	tempoNoteButton;
	IBOutlet NSTextField *tempoNoteOutlet;
	BOOL			autoCautionaryTimeSig;
	BOOL			autoCautionaryKeySig;
	CustomSpacing	cCustomStaffSpacing;
	NSMutableArray  *midiSetupArray;
//	float			cCustomStaffSpacing[MAX_STAFF_SPACING];
	int whichDLSStaff;
	int whichDLSChannel;
	int whichAUStaff;
	int whichDLSModule;

	/* NEW Connections for Tempo and Tracks... */
	IBOutlet NSScrollView *midiScrollView;
	IBOutlet id		useTempoMap;
	IBOutlet id		tempoAllOutlet;
	IBOutlet id		tempoAll2Outlet;
	IBOutlet id		tempoAll3Outlet;
	IBOutlet id		tempoNoteMatrix;
	IBOutlet id		tempoNote2Matrix;
	IBOutlet id		tempoNote3Matrix;
	IBOutlet id		tempoMapPathOutlet;
	IBOutlet id		tempoMapPath2Outlet;
	IBOutlet id		tempoMapPath3Outlet;
	
	IBOutlet id		perfMapData;
	IBOutlet id		perfMapUse;	
	IBOutlet NSMatrix *ipAddressOutlet;
	IBOutlet NSMatrix *ipPortOutlet;
	IBOutlet TrackController *trackController;
	IBOutlet NSMatrix *midiVolumeOutlet;
	IBOutlet NSMatrix *synthNameForm;
	IBOutlet NSMatrix *qtNameForm;
	IBOutlet NSMatrix *netConnectOutlet;
	IBOutlet NSMatrix *panningOutlet;
	IBOutlet NSMatrix *remotePatchMatrix;
	IBOutlet NSMatrix *dlsButtonMatrix;
    

	IBOutlet NSTableView *instrumentsTable;
	IBOutlet PianoOctave *pnoOctaveD1;
	IBOutlet PianoOctave *pnoOctaveD2;
	IBOutlet PianoOctave *pnoOctaveD3;
	IBOutlet PianoOctave *pnoOctaveD4;
	InstrumentsDataSource *instrumentsDataSource;
	IBOutlet NSMatrix *trackLabelOutlet;
	IBOutlet NSMatrix *ms1;
	IBOutlet NSMatrix *ms2;
	IBOutlet NSMatrix *ms3;
	IBOutlet NSMatrix *ms4;
	IBOutlet NSMatrix *ms5;
	IBOutlet NSMatrix *ms6;
	IBOutlet NSMatrix *ms7;
	IBOutlet NSMatrix *ms8;
	IBOutlet NSMatrix *ms9;
	IBOutlet NSMatrix *ms10;
	IBOutlet NSMatrix *ms11;
	IBOutlet NSMatrix *ms12;
	IBOutlet NSMatrix *ms13;
	IBOutlet NSMatrix *ms14;
	IBOutlet NSMatrix *ms15;
	IBOutlet NSMatrix *ms16;
	IBOutlet NSMatrix *ms17;
	IBOutlet NSMatrix *ms18;
	IBOutlet NSMatrix *ms19;
	IBOutlet NSMatrix *ms20;
	IBOutlet NSMatrix *ms21;
	IBOutlet NSMatrix *ms22;
	IBOutlet NSMatrix *ms23;
	IBOutlet NSMatrix *ms24;
	IBOutlet NSMatrix *ms25;
	IBOutlet NSMatrix *ms26;
	IBOutlet NSMatrix *ms27;
	IBOutlet NSMatrix *ms28;
	IBOutlet NSMatrix *ms29;
	IBOutlet NSMatrix *ms30;
	IBOutlet NSMatrix *ms31;
	IBOutlet NSMatrix *ms32;
	IBOutlet NSMatrix *ms33;
	IBOutlet NSMatrix *ms34;
	IBOutlet NSMatrix *ms35;
	IBOutlet NSMatrix *ms36;
	IBOutlet NSMatrix *ms37;
	IBOutlet NSMatrix *ms38;
	IBOutlet NSMatrix *ms39;
	IBOutlet NSMatrix *ms40;	
	IBOutlet NSMatrix *ms41;
	IBOutlet NSMatrix *ms42;
	IBOutlet NSMatrix *ms43;
	IBOutlet NSMatrix *ms44;
	IBOutlet NSMatrix *ms45;
	IBOutlet NSMatrix *ms46;
	IBOutlet NSMatrix *ms47;
	IBOutlet NSMatrix *ms48;
	IBOutlet NSMatrix *ms49;
	IBOutlet NSMatrix *ms50;
	IBOutlet NSMatrix *ms51;
	IBOutlet NSMatrix *ms52;
	IBOutlet NSMatrix *ms53;
	IBOutlet NSMatrix *ms54;
	IBOutlet NSMatrix *ms55;
	IBOutlet NSMatrix *ms56;
	IBOutlet NSMatrix *ms57;
	IBOutlet NSMatrix *ms58;
	IBOutlet NSMatrix *ms59;
	IBOutlet NSMatrix *ms60;
	IBOutlet NSMatrix *ms61;
	IBOutlet NSMatrix *ms62;
	IBOutlet NSMatrix *ms63;
	IBOutlet NSMatrix *ms64;
	IBOutlet NSMatrix *ms65;
	IBOutlet NSMatrix *ms66;
	IBOutlet NSMatrix *ms67;
	IBOutlet NSMatrix *ms68;
	IBOutlet NSMatrix *ms69;
	IBOutlet NSMatrix *ms70;
	IBOutlet NSMatrix *ms71;
	IBOutlet NSMatrix *ms72;
	IBOutlet NSMatrix *ms73;
	IBOutlet NSMatrix *ms74;
	IBOutlet NSMatrix *ms75;
	IBOutlet NSMatrix *ms76;
	IBOutlet NSMatrix *ms77;
	IBOutlet NSMatrix *ms78;
	IBOutlet NSMatrix *ms79;
	IBOutlet NSMatrix *ms80;
	CustomNoteHead *scoreHeads[NEW_NUM_CUSTOM_HEADS];
	BOOL showsFirstMeasure;
    int momentaryFlashMeasure;
    int momentaryFlashPage;
    float animationDuration;
	BOOL wasShowingButtons;
        
    IBOutlet NSPopover *performanceMapPopover;
    IBOutlet NSPopover *trackPopover;
    __weak IBOutlet NSButton *anchorButton;
    IBOutlet NSPopover *dlsPopover;
    IBOutlet NSPopover *tempoPopover;
    IBOutlet NSPopover *networkPopover;
    
    NSMutableArray 	*contimbreList;
    IBOutlet NSButton *metroStrongButton;
	BOOL autoPage;
	BOOL crescLock;
	BOOL beamLock;
	NSMutableArray 	*titleList;				// list of all Page text objects used in the score
	QuickScoreController *quickScoreData;

    IBOutlet NSButton *paulGrid1Button;
    IBOutlet NSButton *paulGrid2Button;
    IBOutlet NSBox *omToolbarOutlet;
    IBOutlet NSButton *omAutoUpdateButton;
    BOOL omDirty;
    NSArray *mainWindowObjects;
    NSArray *windowBarObjects;
    int whichMessageProtocol;
    float playbackTempo;
    BOOL editLinkOn;
    IBOutlet NSView *toolbarItems;
    IBOutlet ToolbarView *toolbarView;
    IBOutlet NSButton *popupDirection;
    
}

@property (nonatomic) BOOL editMenuVisible;
@property (strong, nonatomic) EditMenuController *editMenu;
@property (nonatomic) BOOL editMenu2Visible;
@property (strong, nonatomic) EditMenu2Controller *editMenu2;
@property (strong, nonatomic) NSPopover *performanceMapPopover;
@property (strong, nonatomic) NSPopover *trackPopover;
@property (strong, nonatomic) NSPopover *dlsPopover;
@property (strong, nonatomic) NSPopover *tempoPopover;
@property (strong, nonatomic) NSPopover *networkPopover;
@property (weak, nonatomic) NSButton *anchorButton;


/*********************************************************************/
- (void)adjustToPointSize:(float *)pos :(float)pSize;
- (void)update:(id)timer;
- (void)doTimedEntry;
- (int)cMeasure;
- (int)cVoice;
- (id)initWithFrame:(NSRect)frameRect;
- (void)dealloc;
- (void)createAllPages;
- (float)addSystemOnPage:(Page *)thePage :(float)startY :(int)mCounter;
- (void)updateCache;
- (void)flushCache;
- (void)updateStaffOf:(id)image;
- (void)resetCursorRects;
- (void)checkForBarline;
- (void)checkSecondPoint:(id)image;
- (void)checkThirdPoint:(id)image;
- (void)drawCursor;
- (void)setCursor;
- (void)resetCursor;
- (void)startCursor;
- (void)undrawCursor;
- (void)createPages;
- (IBAction)setDisplaySize:(id)sender;
- (void)setPageScale:(float)perScale;
- (void)createStaves:(int)mCounter;
- (void)createPartsStaves:(int)mCounter :(NSMutableArray *)mInfoCopy :(ScoreView *)oldScore;
- (void)setScoreMeasure:(int)measure;
- (void)setScoreBeat:(float)beat;
- (void)setScoreVoice:(int)voice;
- (void)scoreStepBack;
- (void)scoreNextBeat:(int)direction;
- (void)scoreNextSubBeat:(int)direction;
- (void)scoreNextMeasure:(int)direction;
- (void)scoreNextVoice:(int)direction;
- (void)scoreNextStaff:(int)direction;
- (void)scoreCrossStaff:(int)direction;
- (void)setController:(Controller *)theController;
- (void)nextBeat;
- (void)previousBeat;
- (id)controller;
- (void)checkInSameMeasure:(id)theImage;
- (void)checkGraceInSameMeasure:(id)theImage;
- (Page *)page;
- (NSMutableArray *)voices;
- (void)adjustNotesInMeasure:(int)theMeasure;
- (void)drawVoicesInMeasure:(int)mNum;
- (void)playAllVoicesFrom:(int)mNum;
- (NSMutableArray *)mInfoList;
- (void)doCache:(NSRect)rect;
- (void)setCacheing:(BOOL)val;
- (BOOL)cacheing;
- (BOOL)cPOn;
- (BOOL)printing;
- (BOOL) onThisPage:(int)mNum;
- (float)width;
- (float)height;
- (void)shiftVAUp;
- (void)shiftVADown;
- (PageView *)pageView;
- (void)setDocumentView;
- (void)previousPage;
- (void)nextPage;
- (void)checkScroll;
- (void)clearCache;
- (void)imageToCache:(id)image;
- (void)listToCache:(NSMutableArray *)list;
- (void)buildClefTypes;
- (void)initSetupBlock;
- (void)undrawImageInCache:(id)image;
- (void)setTitle;
- (BOOL)checkVABox:(NSPoint)cPos;
- (void)saveOldPageValues;
- (void)getNewPageValues;
- (Page *)pageFromMeasure:(int)measure;
- (System *)nextSystemOnPage:(System *)system;
- (System *)nextSystem:(System *)system;
- (System *)previousSystem:(System *)system;
- (System *)getNextSystem:(System *)system;
- (int)whatFlag;
- (void)findImage:(NSPoint)pos;
- (MSpine *)spineFromMeasure:(int)mNum;
- (float)getBeatPosFromX:(float)xPos inMeasure:(int)theMeasure;
- (float)getBeatPosFromX:(float)xPos inMeasure:(int)theMeasure onPage:(Page *)page;
- (int)findMeasureFromCoords:(float)xPos :(float)yPos;
- (int)findMeasureSameSystemFromCoords:(int)mNum :(float)xPos :(float)yPos;
- (int)findMeasureFromCoords:(float)xPos :(float)yPos onPage:(Page *)page;
- (int)findMeasureFrom:(float)xPos onSystem:(System *)system;
- (NWStaff *)closestStaffAbove:(float)YPos;
- (NWStaff *)closestStaff:(float)yPos;
- (void)buildKeySigTypes:(int)kSig;
- (void)buildTimeSigOn:(int)mNum;
- (void)removeTimeSigOn:(int)mNum;
- (void)printPages;
- (void)setPrintInfo:(NSPrintInfo *)thePInfo;
- (void)setImageSize:(float)pSize;
- (float)currentImageSize;
- (void)setPreviousPos:(float)savedBeatPos :(int)savedMeasure;
- (void)keyDown:(NSEvent *)theEvent;
- (Chooser *)chooser;
- (void)adjustGraphicsInMeasure:(int)mNum;
- (NSMutableArray *)beamList;
- (int)staffNumber;
- (int)voicesPerStaff;
- (float)scoreCursorPos;
- (void)goToNextMeasure;
- (void)checkNextMeasure;
- (void)goToPreviousMeasure;
- (void)addToBeamArray:(id)theImage;
- (BOOL)addToExistingBeam:(id)theImage;
- (void)incrementCursorBy:(float)dur;
- (void)incrementCursorPast:(id)note;
- (void)updateImage:(id)theImage;
- (float)beatCounter;
- (void)buildBeamList:(int)theVoice :(int)theMeasure from:(float)startDur to:(float)endBeat;
- (BOOL)checkBeamedNote:(id)theImage;
- (void)doBeamUpTo:(float)finalDur;
- (int)cPage;
- (void)scoreNextPage:(int)direction;	
- (void)setScorePage:(int)page;
- (void)setScoreStaff:(int)staff;
- (void)newScale:(float)sValue;
- (float)pageScale;
- (void)addANewPage;
- (void)checkScale;
- (void)findImageFromRect:(NSRect)rect;
- (void)addImageFromRect:(NSRect)rect; 
- (float)getBeatMax:(int)mNum;
- (void)repositionCursorOnStaff:(NWStaff *)theStaff atMeasure:(int)mNum atBeat:(float)bPos;
- (void)addLyric:(id)lyricImage;
- (void)addText:(id)textImage;
- (void)checkPreviousLyric:(id)nextLyric;
- (void)adjustLyricsIn:(NWStaff *)theStaff to:(float)newYPos;
- (void)moveToNextNote;
- (id)findNextNote;
- (Page *)findPageOfMeasure:(int)mNum;
- (Page *)findPageOfSystem:(System *)system;
- (int)cVerse;
- (float)verseLeading;
- (void)endEditingInText;
- (void)removeTextFromView;
- (void)addTextToView;
- (void)setScoreVerse:(int)theVerse;
- (void)setScoreLeading:(float)theLeading;
- (void)setStemDirFromVoice;
- (void)adjustLyrics;
- (void)redrawLyrics;
- (int)insertNote:(int)keyNum :(int)vel :(float)duration atTime:(float)startTime
	onStaffNum:(int)gStaffNum inVoice:(int)vNum;
- (int)insertNoteWithTuplet:(int)keyNum :(int)vel :(float)duration :(int)tuplet atTime:(float)startTime
	onStaffNum:(int)gStaffNum inVoice:(int)vNum;
- (int)findMeasureOfStartTime:(float)startTime :(float *)remainder;
- (float)getXPosFromBeatPos:(float)beatPos inMeasure:(int)measure;
- (float)startTimeOfMeasure:(int)measure;
- (NWStaff *)findStaffOfMeasure:(int)mNum :(int)sNum;
- (System *)findSystemFromMeasure:(int)mNum;
- (System *)existingSystemFromMeasure:(int)mNum;
- (void)insertNewNote:(id)theImage;
- (id)insertNewGraceNote:(id)theImage;
- (void)insertNewRest:(id)theImage;
- (id)findLongestNoteAfter:(float)bPos :(int)mNum :(NWStaff *)staff;
- (void)fillRestInMeasure:(int)mNum onStaff:(int)sNum;
- (void)scoreSetStemDir:(int)whatDirection;
- (int)whatStemDirection;
- (id)barlineBeforeMeasure:(int)mNum;
- (Editor *)editor;
- (NSMutableArray *)pageList;
- (NSMutableArray *)pageViewList;
- (void)setCMeasure:(int)theMeasure;
- (void)adjustNotesInMeasure:(int)mNum from:(float)bPos;
- (float)roundCounter:(float)counter;
- (void)buildTuplet:(int)theVoice :(int)theMeasure from:(float)startDur to:(float)endBeat;
- (void)checkTuplets:(id)theImage;
- (void)doTuplet;
- (void)moveNotesInMeasure:(int)mNum toSystem:(System *)system;
- (int)systemNumOf:(System *)system;
- (void)addNewMeasures:(int)addNum;
- (void)deleteMeasures:(int)delNum;
- (System *)lastSystemInScore;
- (PageView *)viewFromSystem:(System *)system;
- (VABar *)vABar;
- (MeasureMaster *)mM;
- (void)setControls;
- (void)setAllControls;
- (int)maxVoices;
- (void)moveVoicesinMeasure:(int)mNum startingStaff:(int)startStaff :(System *)system;
- (void)removeVoicesinMeasure:(int)mNum startingStaff:(int)startStaff :(System *)system;
- (void)removeImagesOnStaff:(NWStaff *)theStaff inMeasure:(int)mNum;
- (void)setCursorFromMode;
- (void)setCursorInMode:(int)mode;
- (int)nextGStaff;
- (void)initStaffData:(NSMutableArray *)staffList;
- (void)insertStaffData:(int)gNum before:(int)sNum;
- (void)setStaffNumberFromPrevious:(int)pMeasure;
- (NSMutableArray *)staffDataList;
- (int)indexOfGNum:(int)gNum;
- (int)gStaffNumber;
- (void)setGStaffNumber:(int)gNum;
- (void)setStaffDataTemplate:(NWStaff *)sTemplate;
- (void)hideVoicesOnStaff:(NWStaff *)theStaff inMeasure:(int)mNum;
- (void)showVoicesOnStaff:(NWStaff *)theStaff inMeasure:(int)mNum;
- (NSFont *)pageNumberFont;
- (NSFont *)measureNumberFont;
- (int)measureNumberType;
- (int)measureNumberEvery;
- (int)measureNumberPosition;
- (int)measureNumberStyle;
- (int)measureNumberDistance;
- (BOOL)measureNumberAbove;
- (BOOL)measureNumberBelow;
- (int)measureAbove1;
- (int)measureAbove2;
- (int)measureHOffset;
- (int)measureNumberCode;
- (int)measureNumberFormat;
- (void)setPageNumberFont:(NSFont *)theFont;
- (void)setMeasureNumberFont:(NSFont *)theFont;
- (void)changeMeasureNumbers:font :(int)location :(int)which :(int)style
     :(int)distance :(int)every :(id)matrix :(int)startM :(int)above1 :(int)above2 :(int)hOffset  :(int)format;
- (void)changeMeasureNumbersFrom:(int)startNum beginningAt:(int)newNum;
- (void)calcMeasureNumbersCodeFrom:(id)matrix;
- (BOOL)showFirstMeasure;
- (void)rebuildMeasureNumbersFrom:(int)startM to:(int)endM;
- (float)labelOffset;
- (int)labelJust;
- (void)adjustRightMarginsFromPage:(int)pNum :(float)newRight;
- (void)adjustLeftMarginsFromPage:(int)pNum :(float)newLeft;
- (void)adjustTopMarginsFromPage:(int)pNum :(float)newTop;
- (void)adjustBottomMarginsFromPage:(int)pNum :(float)newBottom;
- (void)setEditMode:(int)newMode;
- (int)editMode;
- (BOOL)shouldDrawButtons;
- (void)setShowButtons:(BOOL)yesOrNo;
- (void)setAutoBeam:(BOOL)yesOrNo;
- (void)setAutoFormat:(BOOL)yesOrNo;
- (void)collectImagesFrom:(int)startMeasure :(float)startX :(int)startStaffNum
		to:(int)endMeasure :(float)endX :(int)endStaffNum;
- (void)appendImagesInMeasure:(int)mNum from:(float)sBeat :(int)sStaff 
	to:(float)eBeat :(int)eStaff;
- (int)nextGlobalStaff:(int)gNum;
- (int)previousGlobalStaff:(int)gNum;
- (BOOL)isValidStaff:(int)staffNum :(int)startGNum :(int)endGNum;
- (float)calcTiedFromDur:(id)theImage;
- (void)drawTextOnPage:(int)pNum;
- (void)removeFromTextList:(id)textImage;
- (void)buildExistingKeySigInMeasure:(int)mNum;
- (void)buildKeySig:(int)kSig inMeasure:(int)mNum;
- (void)removeKeySigOn:(int)mNum;
- (void)recalcAccidentalsInMeasure:(int)mNum;
- (void)alterKeySig:(int)keySig inMeasure:(int)mNum onStaff:(int)sNum;
- (NSMutableArray *)previousKeySig:(int)mNum;
- (void)copyKeySig:(NSMutableArray *)kSigList toMeasure:(int)mNum;
- (void)appendNewKeySigType:(int)kSType;
- (void)rebuildKeySigFrom:(int)startM to:(int)endM;
- (void)resetAllPages;
- (void)checkPageSettings;
- (void)createAllVoicesFrom:(int)mNum withDelay:(float)delay;
- (KHScore *)generateScore;
- (void)writeNWImagesInMeasure:(NSMutableData *)outStream :(int)mNum;
- (void)changePageNumbers :(NSFont *)pNumFont :(int)pNumLoc :(int)pNumCorner 
	:(int)firstPNum :(float)XOffset :(float)YOffset;
- (int)startPageNumber;
- (int)startMeasureNumber;
- (NSString *)scoreName; 
- (void)copyTitle:(NSString *)filePath;
- (void)removeAllButtons;
- (void)linkAllButtons;
- (void)linkAllObjects;
- (void)linkNotesToStaves;
- (void)linkNotesToBeams;
- (void)linkLyrics;
- (BOOL)hasPath;
- (NSFont *)setupFont;
- (int)getBraceDataAt:(int)index;
- (int)getBarlineDataAt:(int)index;
- (int)getBraceTypeAt:(int)index;
- (int)getBarlineTypeAt:(int)index;
- (staffLabel *)getMainLabelAt:(int)index;
- (staffLabel *)getSecondLabelAt:(int)index;
- (BOOL)entireSystem;
- (BOOL)eachStaff;
- (float)staffSpacing;
- (float)systemSpacing;
- (int)measuresPerSystem;
- (int)stavesPerSystem;
- (int)systemsPerPage;
- (int)nextID;
- (void)getLastClefs;
- (id)findAnyImageWithID:(int)lostID;
- (id)findNoteImageWithID:(int)lostID;
- (id)findNoteImageWithID:(int)lostID beginningAt:(int)mNum;
- (id)findStructureImageWithID:(int)lostID;
- (id)findMeasureImageWithID:(int)lostID;
- (float)findNextClefChange:(int)wasClef :(int)gNum :(int)startM 
	:(float)startBeat :(int *)endM;
- (void)collectImagesOnGStaff:(int)gStaffNum :(int)startM :(float)startBeat
	:(int)endM :(float)endBeat;
- (void)collectImagesOnMultipleStaves:(int)gStaffNum :(int)nStaves :(int)startM :(float)startBeat :(int)endM :(float)endBeat;
- (void)appendImagesOnMultipleStaves:(int)gStaffNum :(int)nStaves :(int)startM :(float)startBeat :(int)endM :(float)endBeat;
- (void)appendToEditList:(id)image;
- (void)insert:(id)image inList:(NSMutableArray *)eList;
- (void)collectImagesBeginning:(int)sMeas :(float)sBeat :(int)sVoice 
	ending:(int)eMeas :(float)eBeat :(int)eVoice;
- (void)forceNewClef:(int)newClef :(int)gNum from:(int)startM to:(int)endM 
	:(float)endBeat;
- (void)drawGraphicsInMeasure:(int)mNum;
- (void)changeStaffFont:(NSFont *)staffFont;
- (void)changeLyricFont:(NSFont *)lyricFont;
- (void)cleanUp;
- (void)setDirty:(BOOL)yesOrNo;
- (void)checkUnderscores:(id)removedImage;
- (void)removeFromLyricList:(id)lyricImage; 
- (BOOL)dirty;
- (float)scoreTempo;
- (NSRect)docRect;
- (NWStaff *)currentStaff;
- (System *)currentSystem;
- (void)printTextOnPage:(int)pNum :(PrintCanvas *)pView;
- (BOOL)knowsPagesFirst:(int *)firstPageNum last:(int *)lastPageNum;
- (NSPrintInfo *)printInfo;
- (void)deletePage:(int)whichPage;
- (int)lastPage;
- (int)lastMeasure;
- (void)removeTextOnPage:(int)whichPage;
- (System *)findSystemWithStaff:(NWStaff *)sAssoc;
- (NWStaff *)findGStaffOfMeasure:(int)mNum :(int)gNum;
- (void)addVoicesForNewStaff:(int)gNum;
- (void)drawBGraphicsFromMeasure:(int)firstMeasure to:(int)lastMeasure;
- (void)checkHiddenStavesIn:(System *)system :(int)mNum;
- (void)drawPageOutline:(id)page;
- (void)checkSystemShift:(System *)newSystem on:(Page *)page;
- (void)quickTextCheck;
- (float)calcWidthDuration:(id)image;
- (void)buildSetupBlock:(int)sPP :(int)sPS :(float)width :(float) height 
	:(int)imageSize :(int)numBeats :(int)typeBeats :(float)tMargin 
	:(float)bMargin :(float)lMargin :(float)rMargin :(NSMutableArray *)mInfoCopy :(ScoreView *)oldScore;
- (staffLabel *)findMLabelFromGNum:(int)gNum;
- (staffLabel *)findSLabelFromGNum:(int)gNum;
- (void)createPagesFrom:(NSMutableArray *)mInfoCopy :(ScoreView *)oldScore;
- (int)addPartsPage:(int)startMeasure :(NSMutableArray *)mInfoCopy :(ScoreView *)oldScore;
- (float)addSystemToPart:(Page *)thePage :(float)startY :(int)mCounter :(int)numMeasures :(NSMutableArray *)mInfoCopy;
- (void)buildStaves:(float *)startY :(int)mCounter onPage:(Page *)thePage;
- (void)buildStaves:(float *)startY :(int)mCounter onPage:(Page *)thePage using:(ScoreBuilder *)sb;
- (void)buildPartStavesFrom:(NSMutableArray *)mInfoCopy :(float *)startY :(int)mCounter onPage:(Page *)thePage;
- (void)setGNumArray:(NSMutableArray *)sDList :(int)startGNum :(int)numStaves;
- (BOOL)reallyNeedsNewKeySig:(NSMutableArray *)mInfoCopy :(int)mNum;
- (int)getGNumArrayAt:(int)pos;
- (int)nextGNumArray:(int)gNum;
- (int)calcLineDensity:(int)sMeasure :(NSMutableArray *)mInfoCopy :(ScoreView *)oldScore;
- (int)getSNumWithGNum:(int)gNum from:(NSMutableArray *)staffList;
- (void)undoCursor :(int)mNum :(int)sNum :(float)bPos;
- (void)removeImages:(NSMutableArray *)imageList;
- (void)addImages:(NSMutableArray *)imageList;
- (void)extractImages:(NSMutableArray *)imageList;
- (void)reinstateImages:(NSMutableArray *)imageList;
- (void)transferMidiSettings;
- (void)initMidiSettings;
- (System *)systemFrom:(float)yPos;
- (void)shiftPage:(int)pNum;
- (NWStaff *)closestStaffInSystem:(System *)system :(float)yPos;
- (void)setBeatCounter:(float)bPos;
- (void)selectEntireDocument;
- (void)initMidiPatches;
- (BOOL)onSamePage:(id)image1 :(id)image2;
- (void)turnRulerOn:(BOOL)yesOrNo;
- (BOOL)autoFormat;
- (setupBlock *)getSetupData;
- (customBlock*)getCustomData;
- (void)newDocSize:(float)width :(float)height;
- (void)calcNewSetupValues;
- (int)getVelocity:image;
- (void)resizeText:(id)textObject;
- (void)playSelectedNotes:(NSMutableArray *)eList;
- (void)initPerformanceData;
- (BOOL) shouldDrawShortTie:(int)mNum;
- (id)lastText;
- (void)checkMidiBuffer;
- (void)jumpPage:(int)pNum;
- (void)initTempoData;
- (BOOL)isScrolling;
- (void)afterPlayback;
- (BOOL)hasSystemDividers;
- (void)incrementCursorPastTies:(id)note;
- (void)checkClefsFrom:(System *)firstSystem to:(System *)lastSystem;
- (void)scrollToOrigin:(float)originX :(float)originY;
- (void)updateWindow;
- (void)createMorePagesFrom:(NSMutableArray *)mInfoMaster :(NSMutableArray *)scoreMaster;
- (int)addPartsPageMultiple:(int)startMeasure :(NSMutableArray *)mInfoCopy :(NSMutableArray *)scoreList;
- (void)createPartsStavesMultiple:(int)mCounter :(NSMutableArray *)mInfoCopy :(NSMutableArray *)scoreList;
- (int)calcLineDensityMult:(int)sMeasure :(NSMutableArray *)mInfoCopy :(NSMutableArray *)scoreList;
- (void)appendImagesOnGStaff:(int)gStaffNum :(int)startM :(float)startBeat
	:(int)endM :(float)endBeat;
- (void)stopCursor;
- (void)vaAdjust:(int)whichDir;
- (void)linkDashFrom:(id)image toDur:(float)dur;
- (void)linkUnderscoreFrom:(id)image toDur:(float)dur;
- (void)addHeaderTextToView;
- (void)drawHeaderText;
- (void)convertToHeader:(id)nAText;
- (void)convertToText;
- (void)recreateTie:(id)theImage :(float)tiedFromDur;
- (BOOL)acceptsFirstResponder;
- (BOOL)acceptsFirstMouse:(NSEvent *)theEvent;
- (void)changeFont:(id)sender;
- (int)version;
- (void)getPageDimensions:(float *)w :(float *)h :(float *)lm :(float *)tm :(float *)rm :(float *)bm onPage:(int)pNum;
- (BOOL)voiceContainsNotes:(int)vNum;
- (void)getSystemInset:(int)whichS :(float *)inset;
- (void)getStartEndStaves:(int)whichS :(int *)startS :(int *)endS;
- (float)startOfSystem:(int)whichS;
- (BOOL)isLastMeasureInSystem:(int)mNum;
- (float)distanceBetweenStaves:(int)whichS :(int)gNum;
- (float)distanceToNextSystem:(int)whichS;
- (NWStaff *)getStaffInSystem:(int)whichS :(int)gNum;
- (System *)firstSystem;
- (int)getBraceInSystem:(int)whichS :(int *)sStaff :(int *)eStaff :(int)gNum;
- (BOOL)startsNewPage:(int)whichS;
- (BOOL)whichPageOf:(int)whichS;
- (NWNote*) nextNoteAfterOnStaff:(int)mNum :(float)bPos :(int)gStaff :(NWNote *)lastNote;
- (void)drawVABar;
- (NSRect)clearEditList;
- (void)clearEditListAndUpdate;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (int)calcNewStaff:(int)imageStaff from:(int)pinStaff;
- (NWStaff *)closestStaffAboveOnAnyPage:(int)mNum :(float)yPos;
- (void)flashMeasure:(int)mNum;
- (void)drawFlash;
- (void)setFlashMeasure:(int)fMeas;
- (void)stopFlashMeasure;
- (int)totalNumberOfStaves;
- (void)printHeaderTextOnly:(PageView *)pView;
- (void)deselectTextOnPage:(int)thePage;
- (id)commandOutlet;
- (NSMatrix *)allTools;
- (void)resizeAllText;
- (void)processHomeKey:(unsigned short)cCode :(BOOL)shiftOn;
- (NSMutableArray *)textList;
- (void)positionWindow;
- (void)initTextForPrinting;
- (id)findNoteImageWithID:(int)lostID beginningAt:(int)mNum :(int)vNum;
- (Undoer *)undoer;
- (void)displayMeasureNum;
- (float)printPageScale;
- (void)savePageScale;
- (void)restorePageScale;
- (void)saveJustPageScale;
- (void)resetPageScale;
- (void)flashBeat:(int)combo;
- (void)flashSubBeat:(float)combo;
- (NSFont *)lyricFont;
- (NSFont *)textFont;
- (int)getClefForVoice:(int)vNum;
- (void)initExtendedTempoControl;
- (void)initTempoMap;
/*********/
//1.962
- (void)initMidiBanks;
- (void)initializeNewDocument:(Controller *)controller;
- (void)loadMultiPages;
- (BOOL)multiPageDisplay;
- (id)cPageView;
- (void)dragVABarAcrossPages;
- (void)placeCursorProc:(NSEvent *)theEvent :(int)theMask withOffset:(float)dist;
- (void)positionCursor:(NSPoint)currentPos;
- (BOOL)checkScroll:(NSPoint)cPoint;
- (void)multiPageSlide:(int)direction;
- (void)multiPageSwitchTo:(int)pNum;
- (BOOL)checkPageBoundaries:(PageView *)page :(NSPoint *)cPos :(float)dist;
- (void)positionCursorOnStaff:(NWStaff *)theStaff atMeasure:(int)mNum atBeat:(float)bPos;
- (void)locatePage:(int)thePage;
- (void)addSinglePageView;
- (void)finishDocumentSetup:(id)theController;
- (void)prepareForDisplay:(id)theController;
- (void)multiPageSlideNoDisplay:(int)direction;
- (void)setDragOverview:(BOOL)yesOrNo;
- (void)makeSinglePageDisplay;
- (void)makeMultiPageDisplay;
- (PageView *)checkButtonPageFromSystem:(id)system;
- (PageView *)checkButtonPageFromPage:(id)thePage;
- (void)doCache:(NSRect)rect onPage:(int)pNum;
- (void)moveToPage:(int)pNum;
- (void)drawFlashOnPage:(int)pNum;
- (void)doCache:(NSRect)rect onPageView:(PageView *)pView;
- (void)setCursorNoScroll;
- (PageView *)findPageViewOfMeasure:(int)mNum;
- (id)printingPageView;
- (void)resetAllText;
- (void)initMidiPan;
- (void)setPercussionMap:(PercussionMap *)map;
- (void)initPercussionMap;
- (int)checkPercussionMap:(int)keyNum :(int)channel :(int)bankhan;
- (PercussionMap *)getPercussionMap;
- (void)passScoreTempo:(float)newTempo;
- (void)doCache:(NSRect)rect onSystem:(System *)sys;
//2.001
#ifdef NA_VERSION_3
- (void)resetScaleOnAllPagesTo:(float)checkScale;
- (int)globalStaffCounter;
- (id)tempView;
- (id)tempPlayCounterOutlet;
- (id)tempPlayMeasureOutlet;
- (id)tempPlayBeatOutlet;
- (id)newUndoDisplay;
- (void)loadTempViews;
- (IBAction)setScoreNoteKind:(id)sender;
- (IBAction)doScoreDotButton:(id)sender;
- (IBAction)doScoreTuplet:(id)sender;
- (void)changeScoreNoteButtonsTo:(int)newNote;
- (int)currentNoteButton;
- (id)scoreNoteButtons;
- (id)scoreDotButton;
- (void)clearScoreDots;
- (void)clearScoreTuplets;
- (void)toggleTuplet:(int)whichTuplet;
- (void)changeScoreTupletTo:(int)tupletType :(BOOL)state;
- (IBAction)scoreUpdateTuplet:(id)sender;
- (int)inTimeOf;
- (int)getTuplet;
- (IBAction)tempPlay:(id)sender;
- (IBAction)tempPlayFrom:(id)sender;
- (IBAction)tempPause:(id)sender;
- (id)tempPlay;
- (id)tempPlayFrom;
- (id)tempPause;
- (IBAction)setScoreTempo:(id)sender;
- (void)updateTempo:(float)tValue;
- (void)setupTempSubview3;
- (IBAction)doMenuWith:(id)sender;
- (void)setTempViewInMode:(int)mode;
- (IBAction)addThisAccidental:(id)sender;
- (IBAction)toggleSpeechOn:(id)sender;
- (void)setSpeechButtonTo:(BOOL)yesOrNo;
- (BOOL)alignmentOn;
- (BOOL)autoIncrement;
- (BOOL)autoPageTurns;
- (BOOL)howardLock;
- (id)midiToggle;
- (id)alignmentOutlet;
- (id)incrementOutlet;
- (void)jumpTempViewInMode:(int)mode;
- (void)deleteThisPage;
- (void)adjustTextOnOrAfter:(int)delPage;
#endif
- (void)checkDashFrom:(id)lyric;
- (void)checkUnderscoreFrom:(id)note;
- (BOOL)voiceHasNotes:(int)vNum;
- (void)initMidiNames;
- (void)initMidiVolume;
- (void)initSoundMessage;
- (void)loadQTData:(BoolArray *)array;
- (void)extendPerformanceData;
- (void)initNetwork;
- (IBAction)setOptimize:(id)sender;
- (BOOL)isPlaybackOptimized;
- (BOOL)redrawEverything;
- (int)findLastPatchBefore:(int)mNum on:(int)gNum;
- (IBAction)toggleAlignment:(id)sender;
#ifdef SMART_SLUR
- (void)linkSlurs;
- (NSMutableArray *)recentNotes;
- (void)clearRecentNotes;
- (void)checkSmartSlursFromPreviousPageInRect:(NSRect)rect;
- (void)checkSmartSlurs:(NSMutableArray *)eList;
- (BOOL)measure:(int)mNum isOnPage:(int)dPage;
- (BOOL)isFirstMeasure:(int)mNum onPage:(int)dPage;
- (void)quickSmartSlurCheck;
- (void)addSlurToScore:(NWSmartSlur *)aSlur;
- (void)removeSlurFromScore:(NWSmartSlur *)aSlur;
#endif
#ifdef SMART_CRESC
- (void)adjustCrescBetween:(int)startNum and:(int)endNum;
- (void)checkCrescFromPreviousPageInRect:(NSRect)rect;
- (void)drawCrescFromPreviousPage:(int)mNum;
- (void)drawCrescFromNextPage:(int)mNum;
#endif
- (void)autosave:(NSTimer *)timer;
- (void)startAutoSave;
- (void)stopAutoSave;
- (void)setHasPath:(BOOL)yesOrNo;
- (void)autoSaveOnOff:(BOOL)onOrOff;
- (staffLabel *)getAbbreviatedMainLabelAt:(int)index;
- (staffLabel *)getAbbreviatedSecondLabelAt:(int)index;
- (void)initCustomBlockExtra;
- (customBlockExtra *)getCustomExtraData;
- (void)loadSoundFont;
- (void) setSoundFont:(NSString *)fullPath;
- (void)setSoundFont:(NSString *)fullPath inModule:(int)whichModule;
- (void)initRemotePaths;
- (void)addHeaderTextFromRect:(NSRect)theRect;
- (id)lastCounterView;
- (id)lastBeatView;
- (void)finishNWSetup:(id)theController;
- (void)createNWPages;
- (void)initSetupBlockforNW;
- (void)loadNWStaffData:(GlobalFileData *)nwData;
- (void)resetStaffCounter;
- (void)incStaffCounter;
- (int)getStaffCounter;
- (BOOL)isNoteWriterScore;
- (NWStaff *)topStaffOnPage:(int)pNum;
- (void)finishSetup:(Controller *)theController using:(ScoreBuilder *)sb;
- (void)createPagesUsing:(ScoreBuilder *)sb;
- (void)initSetupBlockFrom:(ScoreBuilder *)sb;
- (int)createStaves:(int)mCounter :(int)sCounter using:(ScoreBuilder *)sb;
- (void)createPagesUntilMeasure:(int)finalMeasure using:(ScoreBuilder *)sb;
- (float)addSystemOnPage:(Page *)thePage :(float)startY :(int)mCounter :(int)numMeasures using:(ScoreBuilder *)sb;

- (id)scoreTupletOutlet;
- (id)scoreTuplet1Form;
- (id)scoreTuplet2Form;
- (void)setScoreNoteKindFrom:(int)omDur;
- (BOOL)scoreCheckAndModifyBPF:(NSPoint)currentPos :(NSEvent *)event onPage:(int)pNum;
- (void)insertNewClef:(int)cType :(int)mNum :(int)staffNum :(float)beatPos;
- (void)updateSoundMessageData;
- (void)updateSoundMessageData2;
- (void)initSoundFontArray;
- (void)clipScoreLastPageIs:(int)pNum;
- (int)defaultBraceType;
- (setupBlock *)getCBlock;
- (void)buildStaves:(float *)startY :(int)mCounter inSystem:(System *)theSystem onPage:(Page *)thePage;
- (void)updateCBlockFrom:(int)mNum;
- (void)addANewPageDuplicatingSystems;
- (void)adjustDurationTuplet:(int)tuplet :(float *)duration :(float *)beatPos;
- (BOOL)metronomeOn; 
- (IBAction)setMetronome:(id)sender;
- (void)forceRemoveTimeSigOn:(int)mNum;
- (IBAction)showHelp:(id)sender;
- (void)initCustomKeySigs;
- (void)setCustomKeySig:(CustomKeySig *)cKS :(int)whichKS;
- (CustomKeySig *)customKeySig1;
- (CustomKeySig *)customKeySig2;
- (void)recordAllVoicesFrom:(int)mNum into:(NSString *)recordPath withType:(int)fileType;
- (void)doTimer: (NSTimer*) timer;
- (void)startMeters;
- (void)stopMeters;
- (void)initExtendedTempoControl2;
- (void)initExtendedTempoMap;
- (float)barlinePositionInMeasure:(int)mNum;
- (void)checkInSameMeasureRestrictSystem:(id)theImage;
- (void)adjustAllBPFEndingInMeasure:(int)theMeasure;
- (void)addBPF:(id)bpfImage;
- (void)removeFromBPFList:(id)bpfImage;
- (NSMutableArray *)bpfList;
- (void)quickBPFCheck;
- (BOOL)measuresOnSamePage:(int)mNum1 :(int)mNum2;
- (void)checkBPFsCrossingPage:(int)pageNumber;
- (void)checkBFPFromPreviousPageInRect:(NSRect)rect;
- (NWStaff *)topStaffOnThisPage;
- (id)scoreTempoOutlet;
- (id)scoreTempoSlider;
- (void)checkPlaybackScrollMulti:(NSRect)theRect onPage:(int)pNum;
- (void)checkPlaybackScroll:(NSRect)theRect;
- (void)checkFWDsCrossingPage:(int)pageNumber;
- (void)lockThisObject:(KHTextView *)inText;
- (void)syncFromGFWDEditor;
- (void)syncToGFWDEditor;
- (void)checkGFWDInScroll;
- (void)forcePageFromMeasure:(int)mNum;
- (void)adjustBPFOnOrAfter:(int)delPage;
- (void)updateGFWDsThisPage;
- (void)findKillForwardWith:(NSString *)name :(int *)endMeasure :(float *)endBeat;
- (void)checkKillFwdMove:(NSString *)killString;
- (IBAction)sendBPFs:(id)sender;
- (IBAction)showNetwork:(id)sender;
- (BOOL)checkBeamCandidate:(NSMutableArray *)bList :(MeasureInfo *)mInfo :(float)endPos :(float)finalDur;
- (BOOL)spatialScore;
- (void)setSpatialScore:(BOOL)yesOrNo;
- (id)jumpView;
- (id)findImageFromFivosID:(int)fID;
- (float)measurePortion :(int)whichPage :(int)whichMeasure;	
- (void)removeFivosID:(NSMutableArray *)numbers;
- (BOOL)checkForNumber:(NSEvent *)theEvent;
- (void)selectFivosID:(NSMutableArray *)numbers;
- (void)adjustDynamicOffsets;
- (NWStaff *)closestStaffOnAnyPage:(int)mNum :(float)yPos;
- (IBAction)toggleMeasureNumberFormat:(id)sender;
- (NWImage *)findLyricNoteAfter:(NWLyric *)lyric;
- (void)adjustAllLyrics;
- (void)checkDurationBarsCrossingPage:(int)pageNumber;
- (void)buildCustomBracesUsingScoreBuilder:(ScoreBuilder *)sb :(int)totalStaves;
- (void)adjustLineOffsets;
- (id)scoreFollowingTempoOutlet;
- (NSString *)getMainStringAt:(int)index;
- (NSString *)getSecondStringAt:(int)index;
- (NSString *)getAbbreviatedMainStringAt:(int)index;
- (NSString *)getAbbreviatedSecondStringAt:(int)index;
- (NSString *)findMStringFromGNum:(int)gNum;
- (NSString *)findSStringFromGNum:(int)gNum;
- (NSMutableArray *) mainStrings;
- (NSMutableArray *) secondStrings;
- (NSMutableArray *) mainAbbrevStrings;
- (NSMutableArray *) secondAbbrevStrings;
-(void)setCustomStaff:(NSMatrix *)buttons :(NSColor *)lc :(NSColor *)bc :(int)whichStaff;
- (CustomStaff *)customStaff1;
- (CustomStaff *)customStaff2;
- (CustomStaff *)customStaff3;
- (CustomStaff *)customStaff4;
- (void)initDLSBanks;
- (int)findLastBankBefore:(int)mNum on:(int)gNum;
- (void)checkPageMeasures;
- (BOOL)checkCrossesBeat:(NSMutableArray *)bList :(MeasureInfo *)mInfo;
- (int)findLastKeySwitchBefore:(int)mNum on:(int)gNum;
- (void)setMuteTrack:(int)gNum  to:(BOOL)state;
- (void)setSoloTrack:(int)gNum  to:(BOOL)state;
- (void)setSoloTrack:(int)gNum onPage:(Page *)page to:(BOOL)state;
- (void)setMuteTrack:(int)gNum onPage:(Page *)page to:(BOOL)state;
- (void)updateMuteSoloButtonsOn:(Page *)page;
- (BOOL)muteIsOnStaff:(int)gNum;
- (BOOL)soloIsOnStaff:(int)gNum;
- (BOOL)checkMutesAndSolos:(int)vNum;
- (BOOL)isCrescLocked;
- (BOOL)imageCrossesSystem:(id)image :(System *)sys;
- (BOOL)imageCrossesMeasure:(id)image :(int)mNum;
- (void)adjustSplitCrescTrillCrossing:(int)mNum startingAt:(int)sNum;
- (void)spineAdjustAllSplitGraphicsCrossing:(int)mNum;
- (void)staffAdjustAllSplitGraphicsCrossing:(int)mNum;
- (void)staffAdjustAllSplitGraphicsCrossingSystem:(System *)sys;
- (void)addSplitGraphic:(id)gImage;
- (void)removeFromSplitGraphicList:(id)gImage;
- (void)quickSplitGraphicCheck;
- (NSMutableArray *)splitGraphicList;	
- (void)drawCrescOnPage:(Page *)page;
- (void)checkSplitImagesInRect:(NSRect)rect;
- (void)spineAdjustAllSplitGraphicsCrossingSystem:(System *)sys;
- (void)calcScoreDurations;
- (void)calcTempoChangesIn:(int)mNum :(int)pNum at:(float)time with:(float)bMult;
- (void)createInterpolationForDisplay:(int)interpStart :(int)mNum at:(float)time with:(float)bMult startingBeat:(float)sBeat;
- (float)calculateDurationBetween:(float)startBeatTime :(float)endBeatTime;
- (void)checkNextTempoForDisplay:(int)mCounter :(float)startTime :(int)mNum :(float)bMult;
- (void)checkScoreDurations;
- (void)setDurationsNeedUpdating:(BOOL)yesOrNo;
- (NSButton *)lockCrescButton;
- (void)initTempoNoteMap;
- (void)autoChangeTempoNote:(int)whichNote;
- (void)setSecondTempoDisplay:(float)aTempo;
- (NWStaff *)closestStaffAboveInSystem:(System *)system :(float)yPos;
- (void)checkInSameMeasureRestrictSystemNotStaff:(id)theImage;
- (int)measureStartsPage:(int)mNum;
- (BOOL)measureStartsSystem:(int)mNum;
- (void)deleteExtraPagesAfter:(int)lastMeasure;
- (void)checkSplitGraphicsInDelete:(int)start :(int)end;
- (BOOL)imageCrossesSpan:(id)image :(int)startNum :(int)endNum;
- (void)adjustSlursBetween:(int)startNum and:(int)endNum;
- (id)findNextNoteAfter:(id)note;
- (id) findFirstNoteIn:(int)mNum onStaff:(int)gStaff;
- (void)initStaffDataWithHidden:(System *)system;
- (void)removeHiddenStaves;
- (id)findFirstNoteOrRestIn:(int)mNum onStaff:(int)staffNum;
- (id)findNextNoteOrRestAfter:(id)note;
- (MSpine *)spineFromMeasure:(int)mNum onPage:(Page *)thePage;
- (void)resetAllPageCursors;
- (void)checkCautionaryTimeSigs;
- (void)checkCautionaryKeySigs;
- (void)checkCautionaryTimeSigsFrom:(System *)start to:(System *)end;
- (void)checkCautionaryKeySigsFrom:(System *)start to:(System *)end;
- (void)checkCautionaryTimeSigs:(System *)start;
- (void)checkCautionaryKeySigs:(System *)start;
- (void)checkCautionaryTimeSigsFrom:(System *)start;
- (void)checkCautionaryKeySigsFrom:(System *)start;
- (void)setAutoCautionaryTimeSig:(BOOL)yesOrNo;
- (void)setAutoCautionaryKeySig:(BOOL)yesOrNo;
- (void)adjustStaffLabelsBeginning:(System *)start withOffset:(float)offset;
- (CustomSpacing *)getCustomSpacing;
- (void)addGraphicalBarlines;
- (IBAction)clearMuteButtons:(id)sender;
- (IBAction)clearSoloButtons:(id)sender;

- (IBAction)showTracks:(id)sender;
- (IBAction)showTempoMap:(id)sender;
- (IBAction)showPerformanceMap:(id)sender;

- (BOOL)shouldUseTempoMap;
- (id)useTempoMap;
- (id)tempoAllOutlet;
- (id)tempoAll2Outlet;
- (id)tempoAll3Outlet;
- (id)tempoNoteMatrix;
- (id)tempoNote2Matrix;
- (id)tempoNote3Matrix;
- (id)tempoMapPathOutlet;
- (id)tempoMapPath2Outlet;
- (id)tempoMapPath3Outlet;

- (IBAction)sortTempoMap:(id)sender;
- (IBAction)clearTempoMap:(id)sender;
- (int)getTempoNoteType:(int)index;
- (void)setTempoNoteType:(int)index :(int)tag;
- (int)getMapType:(int)index;
- (float)interpolateBetween:(int)index1 and:(int)index2 with:(int)mNum :(float)bPos;
- (float)getTempoAt:(int)mNum :(float)bPos :(BOOL)engaged;
- (int)findTempoNoteInMeasure:(int)mNum :(BOOL)engaged;
- (void)addModifiedTempoFrom:(int)sMeasure :(int)eMeasure withDelay:(float)delay :(perfList *)perfArray;
- (void)addTempoMapFrom:(int)sMeasure :(int)eMeasure withDelay:(float)delay :(perfList *)perfArray;
- (void)checkTempoNote:(int)mNum :(int *)preType :(float)startTime;
- (int)findTempoInMeasure:(int)mNum :(BOOL)engaged;
- (int)findTempoInterp:(int)mNum :(float)bPos :(BOOL)engaged;
- (void)createInterpolation:(int)interpStart :(int)mNum at:(float)time with:(float)bMult startingBeat:(float)sBeat;
- (void)checkNextTempo:(int)mCounter :(float)startTime :(int)mNum :(float)bMult;
- (void)checkTempoSameMeasure:(int)mNum :(int)mCounter :(float)bMult :(float)time;
- (void)sendTempoChangesIn:(int)mNum :(int)pNum at:(float)time with:(float)bMult;
- (IBAction)setTempoMapPath:(id)sender;
- (void)setMapPath:(int)index :(int)column;
- (void)tempoSwap:(int)a :(int)b;
- (void)setTempoBeat:(int)index :(float)newBeat;
- (void)setTempoMeasure:(int)index :(int)newMeasure;
- (void)setTempoTempo:(int)index :(float)newTempo;
- (float)getTempoTempo:(int)index;
- (float)getModifiedTempoTempo:(int)index;
- (float)tempoMod:(float)inTempo :(int)noteIndex;
- (int)getTempoMeasure:(int)index;
- (float)getTempoBeat:(int)index;
- (void)localLoadTempoData;
- (void)localTransferTempoData;
- (IBAction)miniNoteSelected:(id)sender;
- (void)buildTempoPopup;

- (id)perfMapData;
- (id)perfMapUse;
- (BOOL)shouldUsePerfMap;
- (void)readPerformanceDataFrom:(int)mNum with:(perfList *)perfArray;
- (void)localLoadPerformanceData;
- (void)localTransferPerformanceData;

- (IBAction)showNetworkPanel:(id)sender;
- (NSString *)getFirstNetworkAddress;
- (int)getFirstNetworkPort;
- (NSMatrix *)ipAddressOutlet;
- (NSMatrix *)ipPortOutlet;
/****************/
- (int)networkChannelOnStaff:(int)gNum;
- (IBAction)chooseDLSPatch:(id)sender;
- (IBAction)takeDLSKeyFrom:(id)sender;

- (int)whichDLSStaff;
- (int)whichDLSChannel; 
- (int)whichAUChannel;
- (int)whichDLSModule;
- (NSMatrix *)midiVolumeOutlet;
- (NSMatrix *)synthNameForm;
- (NSMatrix *)qtNameForm;
/***************************************/
- (int)volumeValueAt:(int)staffID;
- (int)panningPositionAt:(int)staffID;
- (id)panningOutlet;
- (IBAction)clearSoundMessage:(id)sender;
- (int)soundMessageAt:(int)staffID;
- (void)setSoundMessage:(int)code at:(int)staffID;
- (BOOL)soundMessageMatch:(int)messageType onStaff:(int)staffID;
- (void)passSoundMessage:(int)staffID :(int)type;
- (int)retrieveAndCheckChannel:(int)row;
- (int)playbackTransAt:(int)gNum;
- (int)patchAt:(int)gNum;
- (int)patchOn:(int)gNum at:(int)mNum;
- (int)bankOn:(int)gNum at:(int)mNum;
//- (id)midiSetupForm;
- (int)outputDeviceOnStaff:(int)staffID;
- (void)passDLSInstrument:(int)pNum :(int)bankData :(NSString *)name;
- (void)passAUInstrument:(int)pNum :(int)bankData :(NSString *)name;
- (BOOL)qtOnStaffID:(int)gNum;
- (BOOL)dlsOnStaffID:(int)gNum;
- (BOOL)auOnStaffID:(int)gNum;
- (BOOL)midiOnStaffID:(int)gNum;
- (BOOL)networkOnStaffID:(int)gNum;
- (BOOL)audioOnStaffID:(int)gNum;
- (BOOL)nothingOnStaffID:(int)gNum;
- (IBAction)updateVolume:(id)sender;
- (void)localLoadMidiSettings;
- (void)localTransferMidiSettings;
- (void)updateDLSAndAUTracks;
- (void)updateAllTracks; 
- (void)updateAllDLSTracks;
- (void)enableTracks:(int)numTracks;
- (void)setAllDLSPatches:(int)slider;
- (IBAction)setPatch:(id)sender;
- (BOOL)midiOn;
- (BOOL)dspOn;
- (BOOL)quicktimeOn;
- (void)connectDLSInstrument;
- (int)octave;
- (int)getBankAt:(int)gNum;
- (int)getChannelOfGStaff:(int)gNum;
- (BOOL)dlsOn;
- (BOOL)auOn;
- (int)channelOnStaff:(int)staffID;
- (void)updateMIDIDetails;
- (void)instrumentsTableSelectionChanged:(NSNotification*)notification;
- (int)selectedInstrument;
- (void)reloadInstrumentTable;
- (void)updateInstrument;
- (void)selectInstrumentWithPatchNum:(int)patch :(int)bank onChannel:(int)channel inModule:(int)whichModule;
- (void)switchDisplayToModule:(int)whichModule;
- (IBAction)loadAllRemotePatches:(id)sender;
- (IBAction)loadRemotePatch:(id)sender;
- (NSMatrix *)remotePatchMatrix;
- (void)updateInstrumentDisplay;
- (void)loadTrackLabels;
- (void)loadMidiSetupForms;
- (NSMutableArray *)midiSetupArray;
- (void)jumpStartAllVoicesFrom:(int)vNum;
- (float)getTempoAtDurationPos:(float)dur;
- (void)setDocumentViewToPage:(int)pNum;
- (IBAction)changeNetwork:(id)sender;
- (short)getNWGlobalStaffPosAt:(int)index;
- (void)scoreAccidentalUp;
- (void)scoreAccidentalDown;
- (void)scoreInsertRest;
- (BOOL)contimbreOnStaffID:(int)gNum;
- (void)createPrintInfoFromData:(PrintInfoStruct *)info;
- (void)transposeFivosID:(int)distance :(NSMutableArray *)numbers;
- (void)slurFivosID:(NSMutableArray *)numbers;
- (void)setCustomNoteHead:(CustomNoteHead *)cHead :(int)tag;
- (void)changeCustomNoteHeadTo:(int)tag;
- (CustomNoteHead *)getNoteHeadAt:(int)whichHead;
- (void)checkFourthPoint:(id)image;
- (void)checkFifthPoint:(id)image;
- (void)adjustAllDoubleSlursEndingInMeasure:(int)theMeasure;

#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder;
- (void)restoreStateWithCoder:(NSCoder *)coder;
- (void)tryInvalidateRestorableState;
- (BOOL)isRestorable;
#endif

- (void)scrollMeasure:(int)mNum;
- (void)scrollTopMeasure:(int)mNum;
- (void)scrollPage:(int)mNum;
- (void)animateMultiPage:(int)thePage;
- (void)animatedScrollToRect:(NSRect)rect;
- (void)animatedScrollBy:(NSSize)size;
- (void)doMomentaryFlashMeasure:(int)mNum;
- (void)stopMomentaryFlash:(NSTimer *)timer;
- (int)momentaryFlashMeasure;
- (void)showFlashMeasure:(int)pNum;
- (void)setAnimationDuration:(float)dur;
- (void)highlightMeasure:(int)mNum;


- (void)checkSlurFourthPoint:(NWSlur *)image;
- (void)checkSlurFifthPoint:(NWSlur *)image;
- (BOOL)isPrinting;
- (int)currentTempoNoteButton;
- (void)updateTempoNoteTag:(int)whichNote;


- (void)adjustAllFreeGraphicsInMeasure:(int)theMeasure;
- (void)checkSmartSlursFromPreviousPageAtPoint:(NSPoint)point;
- (void)drawExtendedSlursCrossing:(int)mNum;
- (void)checkSplitGraphicsCrossingPage:(int)pageNumber;
- (void)switchDisplayToModule:(int)whichModule withPatch:(int)patchNum;
- (BOOL)findClosestPedal:(NSPoint)pt;

//- (void)buildContimbreDynamicsFrom:(int)startM :(perfList *)perfArray withDelay:(float)delay;
- (float)findContimbreDynamic:(NWNote *)note;
- (CTStaff *)findCTStaffWith:(int)staffID;
- (void)addContimbreDynamics;
- (void)sendDynamicsOnCTStaff:(CTStaff *)ctStaff;
- (void)buildCresc:(Player *)player :(float)startScore :(float)startDyn :(float)endScore :(float)endDyn :(int)staffID;
- (void)drawHeaderTextInView:(PageView *)pView;
- (void)buildPedalWith:(NWExtendedPedal *)pedal beginningWith:(float)startTime :(float)bMult inVoice:(int)vNum;

- (void)beforePlayback;
- (BOOL)shouldColourVoices;
- (void)metroStrongButton:(int)onOff;
- (void)metroWeakButton:(int)onOff;
- (int)volumeOn:(int)staffID at:(int)mNum onDevice:(int)device;
- (int)findLastVelocityBefore:(int)mNum on:(int)staffID :(int)device;
- (void)setScoreButtons;

- (int)momentaryFlashPage;
- (void)flashPage:(int)pNum;
- (void)stopMomentaryPageFlash:(NSTimer *)timer;
- (void)showFlashPage:(int)pNum;

- (void)checkForErrors:(NSTextView *)display :(NSTextField *)comment :(BOOL)includeEmpty;
- (void)sortAndCheck:(NSMutableArray *)checkArray :(NSTextView *)display :(int)sNum :(int)mNum :(BOOL)includeEmpty :(NSTextStorage *)storage;
- (void)collectCyphers:(NSMutableArray *)array :(int)mNum :(int)vNum :(float)beatPos including:(NWCypher *)cypher;
- (float)checkForExtensionsPast:(NWCypher *)firstImage;
- (void)findTuplets:(int)tValue :(NSMutableArray *)array including:(NWCypher *)orig;
- (void)checkStaffTypesOnNewPage;
- (void)forceStaffType:(int)type :(int)gNum onPage:(Page *)page;
- (void)drawTitleText:(int)pNum;
- (void)addObjectIfAbsent:(id)obj :(NSMutableArray *)arr;
- (void)addTitleText:(id)textImage;
- (void)shiftImageToDifferentVoice:(id)image :(int)oldV :(int)oldM :(int)newV :(int)newM;
- (void)decrementPedalsAfter:(int)mNum by:(int)num;
- (void)incrementPedalsAfter:(int)mNum by:(int)num;
- (void)adjustBarlinesStarting:(int)sMeasure by:(int)delMeasures;
- (void)copyQuickScoreData:(QuickScoreController *)qsc;
- (QuickScoreController *)quickScoreData;
- (int)convertToOutcode:(int)inValue;
- (void)setupTracksUsing:(NSMutableArray *)ensembleArray :(BOOL)transposed;
- (id)findLastControllerBefore:(int)mNum on:(int)gNum;
- (int)paulGridType;

- (IBAction)paulGrid:(NSButton *)sender;
- (PageView *)findPageViewInMulti:(NSPoint)point;
- (NSString *)scoreTitle;
- (IBAction)sendToOM:(NSButton *)sender;
- (BOOL)measureContainsNotes:(Measure *)aMeasure;
- (int)lastMeasureWithNotesInVoice:(NSMutableArray *)vList;
- (BOOL)shouldUpdateOM;
- (void)doOMUpdate;
- (void)setOMDirty:(BOOL)yesOrNO;
- (void)buildTimeSigOn:(int)mNum ifNot:(int)numerator :(int)denom;
- (float)findBarlineXAfter:(NWAncient *)image;

- (int)whichMessageProtocol;


- (void)insertNewTempo:(int)noteType :(float)tempoValue :(int)mNum :(float)beatPos;
- (int)findFirstEmptyRow;
- (NSPoint)getLinkPoint:(int)measureLink :(float)beatLink;
- (void)adjustTempoMapFrom:(int)oldM :(float)oldB to:(int)measureLink :(float)beatLink;
- (void)setShouldUseTempoMap:(BOOL)yesOrNo;
- (int)findRowWith:(int)oldM :(float)oldB;
- (void)removeFromTempoMap:(NWTempoText *)textImage;
- (void)rebuildTempoMap;
- (NSString *)getStaffLabelFromVoice:(int)vNum;
- (void)updateVABar:(BOOL)yesOrNo;
- (void)setScoreFrame:(NSRect)frameRect;
- (void)boundsDidChange:(NSNotification *)notification;
- (void)moveToNextGraphicNote;
- (id)findNextNoteIncludingGraphicNotes;
- (NSRect)documentUnscaledVisibleRect;
- (void)showEditMenuAt:(CGRect)location;
- (void)disableEditMenuLink;
- (void)enableEditMenuLink;
- (void)hideEditMenu;
- (IBAction)doEditOperation:(NSButton *)sender;
- (void)scaleEditMenu;
- (void)switchMode;
- (BOOL)isShiftKeyDown:(NSEvent *)theEvent;
- (void)resetEditMenu;
- (void)showEditMenu2At:(CGRect)location;
- (void)rebuildTimeSigFrom:(int)startM to:(int)endM;
- (void)drawDurationBarsCrossing:(int)mNum;
@end

#import "sVDrag.h"
#import "sVToolbar.h"
#import "sVXML.h"
#import "sVArchive.h"
