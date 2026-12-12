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

/************
CONTENTS OF FILE:	implementation of Controller (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
#import "localStrings.h"
#import "commands.h"
#import "PDFImageView.h"
#import "ImageLibraryController.h"
#import "MeasureBeatView.h"
#import "Extracter.h"
#import "RollingButtonCell.h"


#import "AntescofoConverter.h"
#import "GFWDController.h"
#import "XMLConverter.h"
#import "ScoreBuilder.h"
#import "TupletController.h"
#import "OMConverter.h"
#import "AudioSystem.h"
#import "GFWDNoteController.h"
#import "TupletView.h"
#import "SpatialTimeView.h"
/***************************/
#import "imageInfo.h"
#import "InspectorView.h"
#import "RollingButtonCell.h"
#import "ScoreWindow.h"
#import "TempView.h"
#import "ExtendedNoteController.h"
#import "TransportController.h"
#import "AntescofoController.h"
#import "NetConnector.h"
#import "PrintCanvas.h"
#import "CustomNoteHeadView.h"
#import "PageLayoutController.h"
#import "AntescofoView.h"
#import "CypherView.h"
#import "TS2View.h"
#import "MidiRecorderPanel.h"
/***************************/
#define SCOREVIEW [self scoreView]

// extern NString guidoString
/***************************/
/***************************/
/***************************/
/***************************/

NSString *proVersion = @"Version: 4.018";
NSString *fileVersion = @"File version: 353";

/***************************/
/***************************/
/***************************/
/***************************/
//static BOOL whichSubviews[NUM_SUBVIEWS] = {YES,YES,YES,YES,YES,NO, NO};
char *const paletteCom[NUM_NOTE_PALETTES] =
{"w","h","q","e","s","t",""};
static	char *const natPaletteCom[NUM_NAT_PALETTES] =
{"nl","nd","nw","nh","nq","ne","ns","nt"};
static	char *const gNatPaletteCom[NUM_NAT_PALETTES] =
{"&nl","&nd","&nw","&nh","&nq","&ne","&ns","&nt"};
#define CUSTOMSIZE 24
int paperWidthArray[NUM_PAPER_SIZES] = {
612,612,792,1224,0,522,842,0,842,595,420,298,0,1032,729,516,516,0,649,279,459,0,684,792,3168

};
int paperHeightArray[NUM_PAPER_SIZES] = {
792,1008,1224,792,0,756,1224,0,1191,842,595,420,0,1460,1032,729,363,0,1008,639,649,0,900,1080,6912
};

static BOOL initialized = NO;
#define NUM_LUTE_INCREMENTS 8
static float incrementConvert[NUM_LUTE_INCREMENTS] =
{2.0, 1.5, 1.0, 0.75, 0.5, 0.375, 0.25, 0.125};
#define NUM_DULCIMER_INCREMENTS 10
static float dulcimerConvert[NUM_DULCIMER_INCREMENTS] =
{4.0, 3.0, 2.0, 1.5, 1.0, 0.75, 0.5, 0.375, 0.25, 0.125};
static	char *const dulcimerCom[NUM_DULCIMER_INCREMENTS] =
{"w", "h.","h","q.","q","e.","e","s.","s","t"};

float scaleConvert[SCALE_ITEMS] = {TWENTYFIVE_PERC_VALUE, THIRTYSEVEN_PERC_VALUE, FIFTY_PERC_VALUE, SIXTYTWO_PERC_VALUE, SEVENTYFIVE_PERC_VALUE, EIGHTYSEVEN_PERC_VALUE,
    HUNDRED_PERC_VALUE, HUNDREDTWENTYFIVE_PERC_VALUE, HUNDREDFIFTY_PERC_VALUE,
    HUNDREDSEVENTYFIVE_PERC_VALUE, TWOHUNDRED_PERC_VALUE};
static int exBraceArray[NUM_EX_BRACES] = {PIANO_BRACE,STRAIGHT_BRACE, NO_BRACE};

float globalTempoMult = 1.0;

static	char *const dotCom[NUM_DOT_BUTTONS] = {".","..",""};
static	int velArray[NUM_VEL] = {20, 35, 50, 64, 80, 95, 120};

static NSMutableArray *restoreList = nil;

/***************************************/
/***************************************/

NSArray *gColorArray; /// setup a global color array for quick access...

/**** JUST A FEW GLOBAL VARIABLES FOR QUICK ACCESS ******/
NSMutableString *gString = nil;
NSColor *buttonColor = nil;
NSColor *barlineColor = nil;
NSColor *spineColor = nil;
NSColor *naBlueColor = nil;
NSColor *naRedColor = nil;
NSColor *lizColor = nil;
NSColor *nathanColor = nil;
NSColor *naYellowColor = nil;
NSColor *keithColor = nil;
NSColor *soundColor = nil;
NSColor *ltYellowColor = nil;
NSColor *flashColor = nil;
NSColor *midiColor = nil;
NSColor *qtColor = nil;
NSColor *dlsColor = nil;
NSColor *auColor = nil;
NSColor *audioColor = nil;
NSColor *networkColor = nil;
NSColor *nothingColor = nil;
NSColor *backgroundColor = nil;
NSColor *darkGreenColor = nil;
NSColor *voiceTwoColor = nil;
NSColor *voiceThreeColor = nil;

int defaultFont = NO_FONT;
NSMutableData *outStream = nil;
BOOL runningInBackground = NO;

/************************/
extern int measurementUnit;
extern int defaultPaperSize;
extern MNStructure prefMN;
extern BOOL gSMFEvaluateTempo;

/************************/
#ifdef NA_VERSION_3
char *const allControls[17] =
{
	"Playback Controls","Image Attributes","Note Attributes","Accidentals & Articulations","Clefs & Keys",
	"Time Signatures","Barlines & Braces","Graphics","Symbols & Glissandi","Measure/Page Numbers",
	"Staff Hide/Show","Staff Attributes", "Performance Settings", "Beams, Ties, Tremolo", "Transpose / Shift Images",
	"Edit Filter", "Lyrics"
};
#endif
/***************************/
/***************************/
/***************************/
/***************************/

@implementation Controller

/***************************/
- (id)init
{
    NSBundle   *bundle;
    NSPoint hotSpot;
    self = [super init];
    if (self) {
        [NSColor setIgnoresAlpha:NO];
        
        editList = [[NSMutableArray alloc] initWithCapacity:16];
        subviewList = [[NSMutableArray alloc] initWithCapacity:4];
        walkList = [[NSMutableArray alloc] initWithCapacity:4];
        restoreList = [[NSMutableArray alloc] initWithCapacity:4];

        hotSpot.x = 7.0; hotSpot.y = 7.0;
        myCrossCursor = [[NSCursor alloc] initWithImage:[NSImage imageNamed:@"crossC.tiff"] hotSpot:hotSpot];
        moveCursor = [[NSCursor alloc] initWithImage:[NSImage imageNamed:@"moveC.tiff"] hotSpot:hotSpot];
        hotSpot.x = 6.0; hotSpot.y = 9.0;
        noteCursor = [[NSCursor alloc] initWithImage:[NSImage imageNamed:@"noteC.tiff"] hotSpot:hotSpot];
        hotSpot.x = 1.0; hotSpot.y = 15.0;
        pencilCursor = [[NSCursor alloc] initWithImage:[NSImage imageNamed:@"pencilC.tiff"] hotSpot:hotSpot];
        gridOn = YES;
        controlPointsOn = NO;
        hotButton = 0;
        activity = NULL_ACTIVITY;
        bundle = [NSBundle mainBundle];
        libraryPath = [bundle pathForResource:@"default" ofType:@"nl"];
        ownerPath = [bundle pathForResource:@"owner" ofType:@"nr"];
        buttonColor = [NSColor colorWithCalibratedRed:0.1 green:.65 blue:.8 alpha:1.0];
        barlineColor = [NSColor colorWithCalibratedRed:0.065 green:0.6 blue:.8 alpha:1.0];
        spineColor = [NSColor colorWithCalibratedRed:0.703 green:0.796 blue:0.875 alpha:1.0];
        naRedColor = [NSColor colorWithCalibratedRed:1.0 green:0.0 blue:0.0 alpha:1.0];
        naBlueColor = [NSColor colorWithCalibratedRed:0.0 green:0.0 blue:1.0 alpha:1.0];
        nathanColor = [NSColor colorWithCalibratedRed:0.0 green:0.4 blue:0.2 alpha:1.0];
        naYellowColor = [NSColor colorWithCalibratedRed:1.0 green:1.0 blue:0.0 alpha:1.0];
        lizColor = [NSColor colorWithCalibratedRed:.387 green:.387 blue:.776 alpha:1.0];
        keithColor = [NSColor colorWithCalibratedRed:1.0 green:.89 blue:.784 alpha:1.0];
        flashColor = [NSColor colorWithCalibratedRed:1.0 green:1.0 blue:0.6 alpha:0.25];
        ltYellowColor = [NSColor colorWithCalibratedRed:1.0 green:1.0 blue:0.8 alpha:1.0];
        soundColor = [NSColor colorWithCalibratedRed:.8 green:.8 blue:1.0 alpha:0.4];
        darkGreenColor = [NSColor colorWithCalibratedRed:0.0 green:0.5 blue:0.0 alpha:1.0];
        midiColor = [NSColor colorWithCalibratedRed:0.5 green:0.0 blue:0.0 alpha:1.0];
        qtColor = [NSColor colorWithCalibratedRed:0.5 green:0.0 blue:0.5 alpha:1.0];
        dlsColor = [NSColor colorWithCalibratedRed:0.25 green:0.0 blue:0.5 alpha:1.0];
        auColor = [NSColor colorWithCalibratedRed:0.0 green:0.0 blue:0.5 alpha:1.0];
        audioColor = [NSColor colorWithCalibratedRed:0.0 green:0.5 blue:0.5 alpha:1.0];
        networkColor = [NSColor colorWithCalibratedRed:0.0 green:0.5 blue:0.0 alpha:1.0];
        nothingColor = [NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:1.0];
        backgroundColor = [NSColor colorWithCalibratedRed:0.90 green:0.90 blue:0.90 alpha:1.0];
        voiceTwoColor = [NSColor colorWithCalibratedRed:0.35 green:0.0 blue:0.0 alpha:1.0];
        voiceThreeColor = [NSColor colorWithCalibratedRed:0.0 green:0.35 blue:0.0 alpha:1.0];
        lastHotButton = NULL;
        newFont = TEXT_FONT;
        docNumber = 1;
        windowOffset = DOC_OFFSET;
        readVersion = 0;
        docTopLeft = NSMakePoint(66.0, 820.0);
        hasOpenedFiles = NO;
        runAsDemo = YES;
        registerCode = MAGIC_CODE;
        serial = 0;
        hostID = BAD_HOST;
        subviewCode = 31;
        nAOwner = NULL;
        optimized = YES;	// set this to yes for testing
        networkVersion = YES;
        playingScore = NULL;
        backgroundScore = NULL;
        lastImage = NULL;
        exOrientation = NSPaperOrientationPortrait;
        exPaperSelection = 0;
        exPrintReduction = 100;
        exPaperSize = NSMakeSize(612.0, 702.0);
        pageArray = NULL;
    }
    return self;
}

/***************************/
- (void)checkRegistration
{
    if (!ownerOutlet) {
        [[self getInfoPanel] orderFront:self];
        
    }

    [ownerOutlet setStringValue:@"NAPro Free Version"];
    [serialOutlet setIntValue:923999];
#ifdef __LP64__
    if (bitSizeOutlet) [bitSizeOutlet setStringValue:@"64-bit Version"];
#else
    if (bitSizeOutlet) [bitSizeOutlet setStringValue:@"32-bit Version"];
#endif
  
    runAsDemo = NO; // FOR FREE VERSION JUST SET RUNASDEMO to NO
    

}
/***************************/
- (int)readOwner
{
    int rCode = 0;    
    nAOwner = [NSUnarchiver unarchiveObjectWithFile:ownerPath];
    if (nAOwner) {
        rCode = [nAOwner regCode];
        hostID = [nAOwner hostID];
        serial = [nAOwner serial];
        if (!ownerOutlet) {
            [[self getInfoPanel] orderFront:self];

        }
        [ownerOutlet setStringValue:[nAOwner ownerString]];
        if (serial) [serialOutlet setIntValue:serial];
#ifdef __LP64__
        if (bitSizeOutlet) [bitSizeOutlet setStringValue:@"64-bit Version"];
#else      
        if (bitSizeOutlet) [bitSizeOutlet setStringValue:@"32-bit Version"];
#endif
        
    }
    return rCode;
}
/***************************/
- (void)writeOwner
{
    if (nAOwner){
        [nAOwner setRegCode:registerCode];
        [nAOwner setHostID:(int)gethostid()];
        [nAOwner setSerial:serial];
        if (!ownerOutlet) {
            [[NSBundle mainBundle] loadNibNamed:@"Info" owner:self topLevelObjects:nil];
			[infoPanel center];
			[infoVersionOutlet setStringValue:proVersion];
            [fileVersionOutlet setStringValue:fileVersion];
        }
        [nAOwner setOwnerString:[ownerOutlet stringValue]];
        [NSArchiver archiveRootObject:nAOwner toFile:ownerPath];
    }
}
/***************************/
- (void)applicationWillFinishLaunching:(NSNotification *)notification
{
    [self checkRegistration];
}
/***************************/
- (IBAction)yesRegister:(id)sender
{
    [self checkLicense];
    [NSApp stopModal];
    [registerPanel orderOut:self];
}
/***************************/
- (IBAction)cancelRegister:(id)sender
{
    [registerPanel orderOut:self];
    [NSApp stopModal];
    if (!ownerOutlet) {
        [[NSBundle mainBundle] loadNibNamed:@"Info" owner:self topLevelObjects:nil];
    }
    [ownerOutlet setStringValue:@"Unregistered"];
    runAsDemo = YES;
    [registerPanel orderOut:self];	
}
/***************************/
- (BOOL)isValidLicense
{
    char hiddenString[10] = {'F','A','T','N','U','M','B','E','R','S'};
    const char *licenseString;
    char numString[10] = {0,0,0,0,0,0,0,0,0,0};
    int checkChar, num, mulNum;
    if ([[licenseOutlet stringValue] length] > 13) {
        return NO;
    }
    else {
        licenseString = [[licenseOutlet stringValue] UTF8String]; 
		if (licenseString[6] < '0' || licenseString[6] > '9') return NO;
		if (licenseString[7] < '0' || licenseString[7] > '9') return NO;
 		if (licenseString[8] < '0' || licenseString[8] > '9') return NO;
		if (licenseString[9] < '0' || licenseString[9] > '9') return NO;
		if (licenseString[10] < '0' || licenseString[10] > '9') return NO;
		if (licenseString[11] < '0' || licenseString[11] > '9') return NO;
		num = atoi(&(licenseString[7]));
        mulNum = num * 7;
        mulNum += 123456;
		
        sprintf(numString,"%d", mulNum);
        checkChar = numString[0]-48;
        if (hiddenString[checkChar] != licenseString[3]) return NO;
        checkChar = numString[1]-48;
        if (hiddenString[checkChar] != licenseString[1]) return NO;
        checkChar = numString[2]-48;
        if (hiddenString[checkChar] != licenseString[5]) return NO;
        checkChar = numString[3]-48;
        if (hiddenString[checkChar] != licenseString[2]) return NO;
        checkChar = numString[4]-48;
        if (hiddenString[checkChar] != licenseString[4]) return NO;
        checkChar = numString[5]-48;
        if (hiddenString[checkChar] != licenseString[0]) return NO;
        return YES;
    }
    return NO;
}
/* 
 CHECK FOR A VALID LICENSE CODE - if valid, write registerCode (includes Version number into the Owner - this means that the license code is only valid for a single version and must be reentered   when upgrading.    
*/
- (void)checkLicense
{
/*
//    char value[CP_LEN] = "srebmuNnihtgnertS";
    char number[NUM_LEN];
    int version = [NSApp noteAbilityVersion];
    NSString *license;
    char serialString[12];
    int i;
    version = (version / 2) + MAGIC_CODE;
    sprintf(number, "%d", version);
    if ([self isValidLicense]) {
        if (!ownerOutlet) {
             [[NSBundle mainBundle] loadNibNamed:@"Info" owner:self topLevelObjects:nil];
        }
        [ownerOutlet setStringValue:[userOutlet stringValue]];
        registerCode = ([NSApp noteAbilityVersion] / 2) + MAGIC_CODE;
        license = [licenseOutlet stringValue];
        for (i = 0; i < 6; i++) serialString[i] = [license characterAtIndex:i+6];
        serialString[6] = 0;
        serial = atoi((char *)(serialString));
        [serialOutlet setIntValue:serial];
        [self writeOwner];
        runAsDemo = NO;
    }
    else {
        if (NSRunAlertPanel(@"", BADCODE_STRING, OK_STRING, nil, nil, NULL)) {}
        if (!ownerOutlet) {
            [[NSBundle mainBundle] loadNibNamed:@"Info" owner:self topLevelObjects:nil];
        }
        [ownerOutlet setStringValue:@"Unregistered"];
        registerCode = MAGIC_CODE;
        serial = 0;
        [self writeOwner];
        runAsDemo = YES;
    }
 */
}
/***************************/
//FIXME There needs to be a called routine if the window is going to close
- (void)demoAlert
{
/*
    if ([SCOREVIEW isKindOfClass:[ScoreView class]])
        NSBeginAlertSheet(@"", OK_STRING, NULL, NULL, [SCOREVIEW window],  
            self, NULL, NULL, NULL, DEMO_STRING);
    else NSBeginAlertSheet(@"", OK_STRING, NULL, NULL, NULL,  
            self, NULL, NULL, NULL, DEMO_STRING);
 */
}
/***************************/
- (void)applicationDidFinishLaunching:(NSNotification *)notification
{

    [self finalInit];
    if (restoreList && [restoreList count] > 0) {
         for (NSDictionary *dict in restoreList) {
            NSString *path = [dict objectForKey:@"scoreName"];

            BOOL success = [self doOpenFile:path withDictionary:dict];
            if (success) {
                 hasOpenedFiles = YES;
            }
        }
    }
    [self performSelector:@selector(timedSplash) withObject:nil afterDelay:2.0];
}
/***************************/
- (void)timedSplash
{
    [[self getInfoPanel] orderOut:self];
}
/***************************/
- (void)loadPreferences
{
    if (!preferences) {
        preferences = [[Preferences alloc] init];
        [[preferences prefsPanel] setDelegate:self];
        [preferences checkFonts];
        if (defaultFont != NO_FONT) [DRAWER newLoadFontGlyphs:defaultFont];
        [preferences setupFonts];
        [preferences setPreferences];
    }
}
/***************************/
- (void)showLoadingText:(NSString *)text
{
	[loadingOutlet setStringValue:text];
	[loadingOutlet display];
}
/***************************/
- (void)finalInit
{

    if (NSAppKitVersionNumber < NSAppKitVersionNumber10_8) {
        NSAlert *alert = [[NSAlert alloc] init];
        [alert setMessageText:@""];
        [alert setInformativeText:APPKITVERSION];
        [alert addButtonWithTitle:OK_STRING];
        [alert setAlertStyle:NSAlertStyleWarning];
        NSModalResponse returnCode = [alert runModal];
        if (returnCode == NSAlertFirstButtonReturn) {
            [NSApp terminate:nil];
            return;
        }
        else {
            [NSApp terminate:nil];
            return;
        }
    }
    
    if (!initialized) {
        initialized = YES;
        [[self getInfoPanel] orderFront:self];
        
        [[NSBundle mainBundle] loadNibNamed:@"Control" owner:self topLevelObjects:nil];
		
		[self showLoadingText:@"loading audio support..."];
		
		dlsController = [[DLSController alloc] init];  // use a spearate and unique DLSController

		if (!midiSetupPanel) [self loadMidiSetupPanel];  // still needed for DLS I think....
		
        drawer = [[Drawer alloc] init];

		[self showLoadingText:@"loading preferences..."];
        [self loadPreferences];
		[self showLoadingText:@"loading inspectors..."];
        
        [[NSBundle mainBundle] loadNibNamed:@"Inspector" owner:self topLevelObjects:nil];
 
		[self showLoadingText:@"creating editors..."];
        if (!player) player = [[Player alloc] init];
        editor = [[Editor alloc] init];
        chooser = [[Chooser alloc] init];
        formatter = [[Formatter alloc] init];
        converter = [[Converter alloc] init];
        guidoConverter = [[GuidoConverter alloc] init];
        csoundConverter = [[CsoundConverter alloc] init];
        extracter = [[Extracter alloc] init];
 //       scheduler = [[Scheduler alloc] init];
        noteWriterConverter = [[NoteWriterConverter alloc] init];
        antescofoConverter = [[AntescofoConverter alloc] init];
		omConverter = [[OMConverter alloc] init];
		xmlConverter = [[XMLConverter alloc] init];
 
        [editor setController:self];
        [chooser setController:self];
        [formatter setController:self];
        [converter setController:self];
        [extracter setController:self];
        [player setController:self];
        [player setChooser:chooser];
        [guidoConverter setController:self];
        [noteWriterConverter setController:self];
        [antescofoConverter setController:self];
        [omConverter setController:self];
		[xmlConverter setController:self];

		[self showLoadingText:@"loading control views..."];
		[self setupControlView];		
        [controlPanel orderFront:self];
        [controlPanel setFrameAutosaveName:@"ControlPanel"];
        [editPanel orderFront:self];
        [editPanel setFrameAutosaveName:@"EditPanel"];
		[player setDLSController:dlsController];
        [self setMidiProc:KEYBOARD];
		[self showLoadingText:@"starting playback..."];
        [player startKeyboardPlayer];
        [fillColor setColor:[NSColor whiteColor]];
        [lineColor setColor:[NSColor blackColor]];
        [textFillColor setColor:[NSColor blackColor]];
 		[self showLoadingText:@"loading printer settings..."];
        pLayout = [[NSPageLayout alloc] init];
        
        pageLayoutController = [[PageLayoutController alloc] initWithNibName:@"PageLayoutController" bundle:nil];
        [pLayout addAccessoryController:pageLayoutController];
		[self showLoadingText:@"loading other panels..."];
        
        [[NSBundle mainBundle] loadNibNamed:@"Setup" owner:self topLevelObjects:nil];
        [docSetup setFrameAutosaveName:@"SetupPanel"];
        [customPanel setFrameAutosaveName:@"CustomPanel"];
        [[self setupControl] setScrolls];
        [[self setupControl] setMeasureUnitFrom:NSInchUnit];
        [self setLayoutMarginsFrom:NSInchUnit];
        [[self quickScoreController] setMeasureUnitFrom:NSInchUnit];

		[self showLoadingText:@"loading libraries..."];
        
        [[NSBundle mainBundle] loadNibNamed:@"Library" owner:self topLevelObjects:nil];
        [textLibraryPanel setFrameAutosaveName:@"TextLibraryPanel"];
        [textLibraryPanel setFloatingPanel:YES];
        [textLibraryPanel setDelegate:self];
        [[libraryScrollView documentView] scrollPoint:NSMakePoint(0.0, 800.0)];
        [self autoLoadLibrary];
		[self showLoadingText:@"positioning windows..."];
        [self loadOpenWindows];
        [self setInspectorMeasureNum:prefMN];
        [self setInspectorLineWidth:[preferences defaultLineWidth]];
		[self showLoadingText:@"startup complete..."];
		[[self getInfoPanel] orderOut:self];
		if (!extendedNoteController) {
			[[NSBundle mainBundle] loadNibNamed:@"ExtendedNotes" owner:self topLevelObjects:nil];
		}
		if (!transportController) {
			[[NSBundle mainBundle] loadNibNamed:@"Transport" owner:self topLevelObjects:nil];
		}
		if (!gfwdNoteController) {
			[[NSBundle mainBundle] loadNibNamed:@"GFWDNotes" owner:self topLevelObjects:nil];
		}
		if (!antescofoController) {
			[[NSBundle mainBundle] loadNibNamed:@"AntescofoTransport" owner:self topLevelObjects:nil];
		}
		[[NSBundle mainBundle] loadNibNamed:@"NoteWriter" owner:self topLevelObjects:nil];
		[[NSBundle mainBundle] loadNibNamed:@"BreakPoint" owner:self topLevelObjects:nil];
		[[NSBundle mainBundle] loadNibNamed:@"Antescofo" owner:self topLevelObjects:nil];
		[[NSBundle mainBundle] loadNibNamed:@"GFWD" owner:self topLevelObjects:nil];
		[self loadAntescofoPreferences];
		[[NSBundle mainBundle] loadNibNamed:@"Tuplet" owner:self topLevelObjects:nil];
        [scoreMenu setFont:[NSFont fontWithName:@"Helvetica" size:10.0]];
		[self setupGlobalColors];
        [self buildTempoPopup];
        initialized = YES;
		importFromIPad = NO;
    }
}
/************************/
/************************/
/************************/
#ifdef NA_VERSION_3
- (void)setupControlView
{
	NSInteger cViews, cVisible, eViews, eVisible;
    [[NSBundle mainBundle] loadNibNamed:@"SaveAccessory" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"PlaybackPane" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"ImageSizePane" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"NotesPaneJAG" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"AccidentalPane" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"ClefKeyPane" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"TimeSigPane" owner:self topLevelObjects:nil];
	[[NSBundle mainBundle] loadNibNamed:@"BarlinePaneJAG" owner:self topLevelObjects:nil];
	[[NSBundle mainBundle] loadNibNamed:@"GraphicsPaneJAG" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"FermatiPane" owner:self topLevelObjects:nil];
	[[NSBundle mainBundle] loadNibNamed:@"NumbersPane" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"StaffPane" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"StaffAttributesPane" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"MeasuresPane" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"PerformancePane" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"EditPane" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"Action1Pane" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"Action2Pane" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"LyricPane" owner:self topLevelObjects:nil];
    [[NSBundle mainBundle] loadNibNamed:@"ToolbarPane" owner:self topLevelObjects:nil];
    [beamView setController:self];
	cViews = [preferences controlPanelViews];
	cVisible = [preferences controlPanelVisible];
	eViews = [preferences editPanelViews];
	eVisible = [preferences editPanelVisible];
    [controlPanel setFloatingPanel:YES];
    [controlPanel setBecomesKeyOnlyIfNeeded:YES];
	[controlInspectorView setInitialState];
	[controlInspectorView loadControlView:playbackSubview menuItem:0 visible:(cViews & ITEM0_MASK) collapse:(cVisible & ITEM0_MASK)];
	[controlInspectorView loadControlView:imageSizeSubview menuItem:1 visible:(cViews & ITEM1_MASK) collapse:(cVisible & ITEM1_MASK)];
	[controlInspectorView loadControlView:notesSubview menuItem:2 visible:(cViews & ITEM2_MASK) collapse:(cVisible & ITEM2_MASK)];
	[controlInspectorView loadControlView:accSubview menuItem:3 visible:(cViews & ITEM3_MASK) collapse:(cVisible & ITEM3_MASK)];
	[controlInspectorView loadControlView:graphicsSubview menuItem:4 visible:(cViews & ITEM4_MASK) collapse:(cVisible & ITEM4_MASK)];
	[controlInspectorView loadControlView:fermataSubview menuItem:5 visible:(cViews & ITEM5_MASK) collapse:(cVisible & ITEM5_MASK)];
	[controlInspectorView loadControlView:lyricSubview menuItem:6 visible:(cViews & ITEM6_MASK) collapse:(cVisible & ITEM6_MASK)];
	[controlInspectorView loadControlView:performanceSubview menuItem:7 visible:(cViews & ITEM7_MASK) collapse:(cVisible & ITEM7_MASK)];
//	cViews = (cViews >> 8);
//	cVisible = (cVisible >> 8);
	[controlInspectorView loadControlView:editSubview menuItem:8 visible:(cViews & ITEM8_MASK) collapse:(cVisible & ITEM8_MASK)];
    
    [editPanel setFloatingPanel:YES];
    [editPanel setBecomesKeyOnlyIfNeeded:YES];    
	[editInspectorView setInitialState];
	[editInspectorView loadControlView:timeSigSubview menuItem:0 visible:(eViews & ITEM0_MASK) collapse:(eVisible & ITEM0_MASK)];
	[editInspectorView loadControlView:clefKeySubview menuItem:1 visible:(eViews & ITEM1_MASK) collapse:(eVisible & ITEM1_MASK)];
	[editInspectorView loadControlView:barlineSubview menuItem:2 visible:(eViews & ITEM2_MASK) collapse:(eVisible & ITEM2_MASK)];
	[editInspectorView loadControlView:numbersSubview menuItem:3 visible:(eViews & ITEM3_MASK) collapse:(eVisible & ITEM3_MASK)];
	[editInspectorView loadControlView:staffSubview menuItem:4 visible:(eViews & ITEM4_MASK) collapse:(eVisible & ITEM4_MASK)];
	[editInspectorView loadControlView:staffAttributesSubview menuItem:5 visible:(eViews & ITEM5_MASK) collapse:(eVisible & ITEM5_MASK)];
	[editInspectorView loadControlView:measuresSubview menuItem:6 visible:(eViews & ITEM6_MASK) collapse:(eVisible & ITEM6_MASK)];
	[editInspectorView loadControlView:action1Subview menuItem:7 visible:(eViews & ITEM7_MASK) collapse:(eVisible & ITEM7_MASK)];
//	eViews = (eViews >> 8);
//	eVisible = (eVisible >> 8);
	[editInspectorView loadControlView:action2Subview menuItem:8 visible:(eViews & ITEM8_MASK) collapse:(eVisible & ITEM8_MASK)];
	[editInspectorView loadControlView:toolbarSubview menuItem:9 visible:(eViews & ITEM9_MASK) collapse:(eVisible & ITEM9_MASK)];
}
#endif
/***************************/
/***************************/
/* THIS IS PASSED FROM THE PAGE LAYOUT PANEL */
/***************************/
- (void)setMeasureUnits:(int)newType
{
    int oldType = measurementUnit;
    measurementUnit = newType;
    [[self setupControl] setMeasureUnitFrom:oldType];
    [self setLayoutMarginsFrom:oldType];
    [preferences updateMeasurementUnit];
}
/***************************/
- (void)setLayoutMarginsFrom:(int)oldType
{
    float value;
    float oldMul = (POINTS_PER_INCH / measureDiv[oldType]);
    float mMul = (POINTS_PER_INCH / measureDiv[measurementUnit]) / oldMul;
    if (!extractPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"Extract" owner:self topLevelObjects:nil];
        [extractPanel setFrameAutosaveName:@"ExtractPanel"];
        [extractPanel setFloatingPanel:YES];
        [extractPanel setDelegate:self]; 
        exPaperSelection = defaultPaperSize; 
        [exPaperOutlet selectItemAtIndex:exPaperSelection];
    }
    if (!docSizePanel) {
        [[NSBundle mainBundle] loadNibNamed:@"DocSize" owner:self topLevelObjects:nil];
        [docSizePanel setFrameAutosaveName:@"DocSizePanel"];
        [docSizePanel setDelegate:self];    
    }
    if (measurementUnit == NSInchUnit) {
        [tMarginText setStringValue:@"Inches"];
        [lMarginText setStringValue:@"Inches"];
        [oddText setStringValue:@"in"];
        [evenText setStringValue:@"in"];
        [ex1Text setStringValue:@"in"];
        [ex2Text setStringValue:@"in"];
        [inch7Outlet setStringValue:@"in"];
        [inch8Outlet setStringValue:@"in"];
        [inch9Outlet setStringValue:@"in"];
        [inch10Outlet setStringValue:@"in"];
        [[pageLayoutController tMarginText] setStringValue:@"in."];
        [[pageLayoutController lMarginText] setStringValue:@"in."];
        [[pageLayoutController oddPagesText] setStringValue:@"in."];
        [[pageLayoutController evenPagesText] setStringValue:@"in."];
    }
    else if (measurementUnit == NSCentimeterUnit) {
        [tMarginText setStringValue:@"Centimeters"]; // this is null
        [lMarginText setStringValue:@"Centimeters"];  // this is null
        [oddText setStringValue:@"cm"];  // this is null
        [evenText setStringValue:@"cm"];  // this is null
        [ex1Text setStringValue:@"cm"];
        [ex2Text setStringValue:@"cm"];
        [inch7Outlet setStringValue:@"cm"];
        [inch8Outlet setStringValue:@"cm"];
        [inch9Outlet setStringValue:@"cm"];
        [inch10Outlet setStringValue:@"cm"];
        [[pageLayoutController tMarginText] setStringValue:@"cm."];
        [[pageLayoutController lMarginText] setStringValue:@"cm."];
        [[pageLayoutController oddPagesText] setStringValue:@"cm."];
        [[pageLayoutController evenPagesText] setStringValue:@"cm."];
    }
    else if (measurementUnit == NSPointUnit) {
        [tMarginText setStringValue:@"Points"];
        [lMarginText setStringValue:@"Points"];
        [oddText setStringValue:@"pt."];
        [evenText setStringValue:@"pt."];
        [ex1Text setStringValue:@"pt."];
        [ex2Text setStringValue:@"pt."];
        [inch7Outlet setStringValue:@"pt."];
        [inch8Outlet setStringValue:@"pt."];
        [inch9Outlet setStringValue:@"pt."];
        [inch10Outlet setStringValue:@"pt."];
        [[pageLayoutController tMarginText] setStringValue:@"pt."];
        [[pageLayoutController lMarginText] setStringValue:@"pt."];
        [[pageLayoutController oddPagesText] setStringValue:@"pt."];
        [[pageLayoutController evenPagesText] setStringValue:@"pt."];
    }
    else if (measurementUnit == NSPicaUnit) {
        [tMarginText setStringValue:@"Picas"];
        [lMarginText setStringValue:@"Picas"];
        [oddText setStringValue:@"pic."];
        [evenText setStringValue:@"pic."];
        [ex1Text setStringValue:@"pic."];
        [ex2Text setStringValue:@"pic."];
        [inch7Outlet setStringValue:@"pic."];
        [inch8Outlet setStringValue:@"pic."];
        [inch9Outlet setStringValue:@"pic."];
        [inch10Outlet setStringValue:@"pic."];
        [[pageLayoutController tMarginText] setStringValue:@"pic."];
        [[pageLayoutController lMarginText] setStringValue:@"pic."];
        [[pageLayoutController oddPagesText] setStringValue:@"pic."];
        [[pageLayoutController evenPagesText] setStringValue:@"pic."];
    }
    value = [[pageLayoutController topMargin] floatValue];
    [[pageLayoutController topMargin] setFloatValue:quarterRound(value * mMul)];
    value = [[pageLayoutController leftMargin] floatValue];
    [[pageLayoutController leftMargin] setFloatValue:quarterRound(value * mMul)];
    
    value = [[pageLayoutController oddEven0] floatValue];
    [[pageLayoutController oddEven0] setFloatValue:quarterRound(value * mMul)];
    value = [[pageLayoutController oddEven1] floatValue];
    [[pageLayoutController oddEven1] setFloatValue:quarterRound(value * mMul)];

    
    
    
    
    value = [exPageSizeWOutlet  floatValue];
    [exPageSizeWOutlet setFloatValue:quarterRound(value * mMul)];
    value = [exPageSizeHOutlet floatValue]; [exPageSizeHOutlet setFloatValue:quarterRound(value * mMul)];
    value = [exMarginTOutlet floatValue];
    [exMarginTOutlet setFloatValue:quarterRound(value * mMul)];
    value = [exMarginBOutlet floatValue];
    [exMarginBOutlet setFloatValue:quarterRound(value * mMul)];
    value = [exMarginLOutlet floatValue];
    [exMarginLOutlet setFloatValue:quarterRound(value * mMul)];
    value = [exMarginROutlet floatValue];
    [exMarginLOutlet setFloatValue:quarterRound(value * mMul)];
    value = [docSizeWOutlet floatValue];
    [docSizeWOutlet setFloatValue:quarterRound(value * mMul)];
    value = [docSizeHOutlet floatValue];
    [docSizeHOutlet setFloatValue:quarterRound(value * mMul)];
    value = [insetLROutlet floatValue];
    [insetLROutlet setFloatValue:quarterRound(value * mMul)];
    value = [insetTBOutlet  floatValue];
    [insetTBOutlet setFloatValue:quarterRound(value * mMul)];
}
/***************************/
/***************************/
- (ScoreView *)score
{
    return [self scoreView];
}
/***************************/
- (BOOL)acceptsFirstResponder
{
    return YES;
}
/*******************************/
- (void)changeFont:(id)sender
{
    switch (newFont) {
        case TEXT_FONT: [self changeTextFont:sender]; break;
        case LYRIC_FONT: [self changeTheLyric:sender]; break;
        case STAFF_FONT: [self changeTheStaffFont:sender]; break;
        case MEASURENUM_FONT: [self changeMNumFont:sender]; break;
        case PAGENUM_FONT: [self changePNumFont:sender]; break;
    }
}
/***************************/
- (IBAction)selectStaffFont:(id)sender
{
    newFont = STAFF_FONT;
    [[NSFontManager sharedFontManager] setSelectedFont:[preferences staffFont] isMultiple:NO];
    [[NSFontManager sharedFontManager] orderFrontFontPanel:self];
    [[[self scoreView] window] makeKeyWindow];

}
/***************************/
- (IBAction)selectLyricFont:(id)sender
{
    newFont = LYRIC_FONT;
    [[NSFontManager sharedFontManager] setSelectedFont:[preferences lyricFont] isMultiple:NO];
    [[NSFontManager sharedFontManager] orderFrontFontPanel:self];
    [[[self scoreView] window] makeKeyWindow];
}
/***************************/
- (IBAction)setMNumFont:(id)sender
{
    newFont = MEASURENUM_FONT;
    [[NSFontManager sharedFontManager] setSelectedFont:[preferences measureNumberFont] isMultiple:NO];
    [[NSFontManager sharedFontManager] orderFrontFontPanel:self];
    [[[self scoreView] window] makeKeyWindow];

}
/***************************/
- (IBAction)setPNumFont:(id)sender
{
    newFont = PAGENUM_FONT;
    [[NSFontManager sharedFontManager] setSelectedFont:[preferences pageNumberFont] isMultiple:NO];      
    [[NSFontManager sharedFontManager] orderFrontFontPanel:self];
    [[[self scoreView] window] makeKeyWindow];

}
/***************************/
- (IBAction)changeTextFont:(id)sender
{
//    [[NSFontPanel sharedFontPanel] orderOut:self];
    [preferences changeTextFont:sender];
    newFont = TEXT_FONT;
}
/*******************************/
- (IBAction)changeTheLyric:(id)sender
{	
    [preferences changeTheLyric:sender];
}
/***************************/
- (IBAction)changeTheStaffFont:(id)sender
{
//    [[NSFontPanel sharedFontPanel] orderOut:self];
    [preferences changeTheStaffFont:sender];
//    newFont = TEXT_FONT;
}
/***************************/
- (IBAction)changeMNumFont:(id)sender
{
    [preferences changeMNumFont:sender];
    [mNumViewOutlet drawMNumber:self];
    [mNumView2Outlet drawMNumber:self];
}
/***************************/
- (IBAction)changePNumFont:(id)sender
{
    [preferences changePNumFont:sender];
}
/***************************/
- (IBAction)playScore:(id)sender
{
    ScoreView *theScore = SCOREVIEW;
    if (theScore) {
        playingScore = theScore;
        if ([playingScore toolPlay])
            [[playingScore toolPlay] setState:![[playingScore toolPlay] state]];
#ifdef NA_VERSION_3
        if ([playingScore tempPlay])
            [[playingScore tempPlay] setState:![[playingScore tempPlay] state]];
#endif
        [playButtonOutlet setState:![playButtonOutlet state]];
        if ([playButtonOutlet state]) {
            [player sendImmediateMessage:@"play" :theScore];
        }
        [SCOREVIEW playAllVoicesFrom:[self playStart]];
     }   
}
/***************************/
- (IBAction)playSelection:(id)sender
{
    ScoreView *theScore = SCOREVIEW;
    if (theScore) {
        playingScore = theScore;
        if ([playingScore toolPlay])
            [[playingScore toolPlay] setState:![[playingScore toolPlay] state]];
        [playButtonOutlet setState:![playButtonOutlet state]];
        [theScore playSelectedNotes:editList];
        [[theScore pageView] removeEditRect];
    }
}
/***************************/
/***************************/
- (IBAction)recordToDiskFromCursor:(id)sender
{
	ScoreView *theScore = SCOREVIEW;
	NSString *thePath = nil;
    if (theScore) {
        playingScore = theScore;
        if ([playingScore toolPlay])
            [[playingScore toolPlay] setState:![[playingScore toolPlay] state]];  
        if ([playingScore tempPlay])
            [[playingScore tempPlay] setState:![[playingScore tempPlay] state]];
        [playButtonOutlet setState:![playButtonOutlet state]];
		thePath = [self recordPath];
		if (thePath) [theScore recordAllVoicesFrom:[theScore cMeasure] into:thePath withType:(int)[[audioFileMenu selectedItem] tag]];
	}
}

/***************************/
- (IBAction)recordToDisk:(id)sender
{
	ScoreView *theScore = SCOREVIEW;
	NSString *thePath = nil;
    if (theScore) {
        playingScore = theScore;
        if ([playingScore toolPlay])
            [[playingScore toolPlay] setState:![[playingScore toolPlay] state]];  
        if ([playingScore tempPlay])
            [[playingScore tempPlay] setState:![[playingScore tempPlay] state]];
        [playButtonOutlet setState:![playButtonOutlet state]];
		thePath = [self recordPath];
		if (thePath) [theScore recordAllVoicesFrom:[self playStart] into:thePath withType:(int)[[audioFileMenu selectedItem] tag]];
	}
}
/***************************/
- (NSString *)recordPath
{
    
	NSString *path = nil;
    NSArray *aiffTypes = [[NSArray alloc] initWithObjects:@"aif", @"aiff", @"AIF", @"AIFF", NULL ];
    NSArray *cafTypes = [[NSArray alloc] initWithObjects:@"caf", NULL ];
    NSArray *m4aTypes = [[NSArray alloc] initWithObjects:@"m4a", NULL ];
    NSArray *wavTypes = [[NSArray alloc] initWithObjects:@"wav", @"WAV", NULL ];
    if (!runAsDemo) {
        NSSavePanel *saveReq = [NSSavePanel savePanel];
        [saveReq setDirectoryURL:[NSURL fileURLWithPath:[[[preferences directoryOutlet] stringValue] stringByStandardizingPath]]];
		[saveReq setTitle:@"Record Score As Audio File"];
		[saveReq setAccessoryView:audioFileMenuView];
		switch ([[audioFileMenu selectedItem] tag]) {
			case 0:[saveReq setAllowedFileTypes:m4aTypes]; break;
			case 1:[saveReq setAllowedFileTypes:cafTypes]; break;
			case 2:[saveReq setAllowedFileTypes:aiffTypes]; break;
			case 3:[saveReq setAllowedFileTypes:wavTypes]; break;
			default: [saveReq setAllowedFileTypes:m4aTypes]; break;
		}
        NSInteger result = [saveReq runModal];
        if (result == NSModalResponseOK) {
            path = [[saveReq URL] path];
  		}
    }
    else [self demoAlert];
	return path;
}
/***************************/
- (IBAction)changeAudioFileType:(id)sender
{
    NSLog(@" changeAudioFileType removed because it seemed redundant");
/*
    NSArray *aiffTypes = [[NSArray alloc] initWithObjects:@"aif", @"aiff", @"AIF", @"AIFF", NULL ];
    NSArray *cafTypes = [[NSArray alloc] initWithObjects:@"caf", NULL ];
    NSArray *m4aTypes = [[NSArray alloc] initWithObjects:@"m4a", NULL ];
    NSArray *wavTypes = [[NSArray alloc] initWithObjects:@"wav", @"WAV", NULL ];
	if (saveReq) {
		switch ([[audioFileMenu selectedItem] tag]) {
			case 0:[saveReq setAllowedFileTypes:m4aTypes]; break;
			case 1:[saveReq setAllowedFileTypes:cafTypes]; break;
			case 2:[saveReq setAllowedFileTypes:aiffTypes]; break;
			case 3:[saveReq setAllowedFileTypes:wavTypes]; break;
			default: [saveReq setAllowedFileTypes:m4aTypes]; break;
		}
	}
*/
}
/***************************/
- (IBAction)playFrom:(id)sender
{
	ScoreView *theScore = SCOREVIEW;
    if (theScore) {
        playingScore = theScore;
        if ([playingScore toolPlayFrom])
            [[playingScore toolPlayFrom] setState:![[playingScore toolPlayFrom] state]];
        [stopButtonOutlet setState:![stopButtonOutlet state]];
        if ([stopButtonOutlet state]) {
            float beginBeatTime = [editor calcDurFrom:0 :0.0 to:[theScore cMeasure] :0.0 inScore:theScore];
            [player sendImmediateMessage:[NSString stringWithFormat:@"playFrom %.2f", beginBeatTime] :theScore];
        }
        [theScore playAllVoicesFrom:[theScore cMeasure]];
    }
}
/***************************/
- (void)shutOff
{
	id prevScore = playingScore;
	[[NSApp mainWindow] makeKeyAndOrderFront:self];
    [playMenu setTitle:@"Play Score"];	
    if ([playButtonOutlet state]) [playButtonOutlet setState:NO];
    if ([pauseButtonOutlet state]) [pauseButtonOutlet setState:NO];
    if ([stopButtonOutlet state]) [stopButtonOutlet setState:NO];
    if ([playingScore toolPlay]) {
        if ([[playingScore toolPlay] state]) [[playingScore toolPlay] setState:NO];
        if ([[playingScore toolPlayFrom] state]) [[playingScore toolPlayFrom] setState:NO];
        if ([[playingScore tempPlay] state]) [[playingScore tempPlay] setState:NO];
        if ([[playingScore tempPlayFrom] state]) [[playingScore tempPlayFrom] setState:NO];
        if ([[playingScore tempPause] state]) [[playingScore tempPause] setState:NO];
    }
	if ((transportController && [transportController isVisible])) {
        if ([(NSButton *)[transportController playButton] state]) [(NSButton *)[transportController playButton] setState:NO];
		if ([(NSButton *)[transportController playFromButton] state]) [(NSButton *)[transportController playFromButton] setState:NO];
		if ([(NSButton *)[transportController pauseButton] state]) [(NSButton *)[transportController pauseButton] setState:NO];
	}
    [player sendImmediateMessage:@"stop" :playingScore];
    [self stopPlayingFromVelocityEditor];
    playingScore = nil;
#ifdef NA_VERSION_3
	[prevScore jumpTempViewInMode:[prevScore whatFlag]];
#endif
	
}
/***************************/
- (void)enableTextDuringPlayback
{
	int what = [playingScore whatFlag];
	if (what == INSERT_TEXT || what == INSERT_DIM || what == INSERT_MAX || what >= INSERT_FWD) {}
	else [playingScore addTextToView];
}	
/***************************/
- (void)disableTextAfterPlayback
{
	int what = [playingScore whatFlag];
	if (what == INSERT_TEXT || what == INSERT_DIM || what == INSERT_MAX || what >= INSERT_FWD) {}
	else [playingScore removeTextFromView];
}
/***************************/
- (IBAction)clavier:(id)sender
{
    if (!clavier) {
        clavier = [[Clavier alloc] init];
        [clavier setController:self];
        [[clavier window] setFrameAutosaveName:@"ClavierPanel"];
        [(NSPanel *)[clavier window] setFloatingPanel:YES];
        [[clavier window] setDelegate:self];
    }
	if ([[clavier window] isVisible]) {
		[[clavier window] orderOut:self];
        [[tbpAll cellWithTag:KEYBOARD_PANEL] setIntValue:0];
	}
    else {
		if (SCOREVIEW) [[clavier window] setNextResponder:SCOREVIEW];
		[[clavier window] orderFront:self];
        [[tbpAll cellWithTag:KEYBOARD_PANEL] setIntValue:1];
	}
}
/***************************/
- (IBAction)prefsPanel:(id)sender
{
    if (preferences == nil) {
        preferences = [[Preferences alloc] init];
        [[preferences prefsPanel] setDelegate:self];
    }
	if ([[preferences prefsPanel] isVisible]) {
		[[preferences prefsPanel] orderOut:self];
		[[tbpAll cellWithTag:PREFERENCE_PANEL] setIntValue:0];
	}
    else {
		if (SCOREVIEW) [SCOREVIEW changeWhatFlag:INSERT];	// force us out of text editing...
		[preferences showPanel:sender];
		[[tbpAll cellWithTag:PREFERENCE_PANEL] setIntValue:1];
	}
}
/***************************/
- (IBAction)showCommandList:(id)sender
{
    if (commandList == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"Command" owner:self topLevelObjects:nil];
        [commandList setFrameAutosaveName:@"CommandListPanel"];
        [commandList setFloatingPanel:YES];
        [commandList setDelegate:self];
    }
    if ([commandList isVisible]) {
		[commandList orderOut:self];
		[[tbpAll cellWithTag:IMAGE_LIST_PANEL] setIntValue:0];
	}
	else {
		[commandList orderFront:sender];
		[[tbpAll cellWithTag:IMAGE_LIST_PANEL] setIntValue:1];
	}
}
/***************************/
/***************************/
- (IBAction)passCommand:(id)sender
{
    int tag = (int)[sender selectedTag];
    if (tag < NUM_COMMANDS) {
        [SCOREVIEW changeWhatFlag:INSERT];
        [chooser setCommand:[NSString stringWithUTF8String:commandText[tag]]];
    }
    if ([(NSButton *)hideImageList state]) {
        [commandList orderOut:sender];
    }
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)infoPanel:(id)sender
{
    if (infoPanel == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"Info" owner:self topLevelObjects:nil];
		[infoPanel center];
		[infoVersionOutlet setStringValue:proVersion];
        [fileVersionOutlet setStringValue:fileVersion];
   }
    [loadingOutlet setStringValue:@""];
    if ([infoPanel isVisible]) [infoPanel orderOut:self];
    else [infoPanel orderFront:sender];
}
/***************************/
- (id)getInfoPanel
{
    if (infoPanel == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"Info" owner:self topLevelObjects:nil];
		[infoPanel center];
		[infoVersionOutlet setStringValue:proVersion];
        [fileVersionOutlet setStringValue:fileVersion];
   }
   return infoPanel;
}
/***************************/
- (IBAction)extractPanel:(id)sender
{
	
    if (extractPanel == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"Extract" owner:self topLevelObjects:nil];
        [extractPanel setFrameAutosaveName:@"ExtractPanel"];
        [extractPanel setFloatingPanel:YES];
        [extractPanel setDelegate:self];
        exPaperSelection = defaultPaperSize; 
        [exPaperOutlet selectItemAtIndex:exPaperSelection];
    }
	if ([extractPanel isVisible]) {
		[extractPanel orderOut:self];
        [[tbpAll cellWithTag:EXTRACT_PANEL] setIntValue:0];
	}
	else {
        if (exOrientation == NSPaperOrientationPortrait) {
			[exPortraitButton setState:YES];
			[exLandscapeButton setState:NO];
		}
		else {
			[exPortraitButton setState:NO];
			[exLandscapeButton setState:YES];
		}
		[self exCalcPaperSize];
		[self exCalcDistance:self];
		[extractPanel orderFront:sender];
        [[tbpAll cellWithTag:EXTRACT_PANEL] setIntValue:1];
	}
}
/***************************/
- (IBAction)printAll:(id)sender
{
    id document;
    id cScore = SCOREVIEW;
#ifdef NA_VERSION_2
	NSWindow *window;
#else
    ScoreWindow *window;
#endif
    NSArray *windowArray = [NSApp windows];
    NSEnumerator *enum1 = [windowArray objectEnumerator];
    while ((window = [enum1 nextObject])) {
#ifdef NA_VERSION_2
        document = [window contentView];
        if (document && ([document isKindOfClass:[ScoreView class]])) {
            [window makeKeyAndOrderFront:self];
            [self printDocument:self];
            activity = PRINTING_ALL_FILES;
		}
#else
		if ([window isKindOfClass:[ScoreWindow class]]) {
			document = [window scoreDocument];
			if (document && ([document isKindOfClass:[ScoreView class]])) {
				[window makeKeyAndOrderFront:self];
				[self printDocument:self];
				activity = PRINTING_ALL_FILES;
			}
        }
#endif
    }
    activity = NULL_ACTIVITY;	
    [[cScore window] makeKeyAndOrderFront:self];
}
/***************************/
- (void)setupPrintCanvasWith:(ScoreView *)score
{
	NSRect docRect = [score docRect];
	printCanvas = [[PrintCanvas alloc] initWithFrame:docRect];
	[printCanvas setNAScore:score];
}
/***************************/
- (void)clearPrintCanvas
{
	if (printCanvas) {
		[printCanvas clearScore];
		printCanvas = nil;
	}
}
- (PrintCanvas *)printCanvas { return printCanvas; }
/***************************/
float savePrintScale = 1.0;
- (IBAction)printDocument:(id)sender
{
    NSPrintInfo *pInfo;
    NSSize pSize;
    BOOL doneFirst = NO;
    BOOL showPanel = YES;
    NSPrintOperation *operation;
    ScoreView *score = SCOREVIEW;
    int what;
    if ([score isKindOfClass:[ScoreView class]]) {
        [score hideEditMenu];  // just in case
        what = [score whatFlag];
        if (what == INSERT_TEXT || what == INSERT_DIM || what == INSERT_MAX || what >= INSERT_FWD) [score changeMode:INSERT];
        [score savePageScale]; 
        [score initTextForPrinting]; 
		       
        pInfo = [self printInfo];
        pSize = [pInfo paperSize];
        
        
        [pInfo setJobDisposition:NSPrintSpoolJob]; // needed to avoid cancel print bug
		

		[pInfo setHorizontalPagination:0];
		[pInfo setVerticalPagination:0];


        if (activity == PRINTING_ALL_FILES) {
       /////// fix this in OS-10.2 /////
            [pInfo setPrinter:[NSPrintInfo defaultPrinter]];
       /////// fix this in OS-10.2 /////
           if (doneFirst) showPanel = NO;
            doneFirst = YES;
        } 
        [[pInfo dictionary] setObject:[NSNumber numberWithInt:1] forKey:NSPrintFirstPage];
        [[pInfo dictionary] setObject:[NSNumber numberWithInt:(int)[[score pageViewList] count]] forKey:NSPrintLastPage];
 //       NSLog(@"about to print to %d", (int)[[score pageViewList] count]);
        
		[self setupPrintCanvasWith:score];
		operation = [NSPrintOperation printOperationWithView:printCanvas];

        [operation setPrintInfo:pInfo];
        [operation setShowsPrintPanel:showPanel];
        [operation setCanSpawnSeparateThread:NO];
        [operation runOperationModalForWindow:[score window] delegate:self didRunSelector:@selector(printOperationDidRun:success:contextInfo:) contextInfo:(void *)score];
	}
}
/***************************/
- (void)printOperationDidRun:(NSPrintOperation *)printOperation success:(BOOL)success contextInfo:(void *)contextInfo;
{
    ScoreView *score = (__bridge ScoreView *)contextInfo;
	[score restorePageScale];
	[self clearPrintCanvas];
}
/***************************/
- (float)getPrintScale
{
    return ([[pageLayoutController scalingFactor] floatValue] / 100.0);
}
/*******************************/
- (void)updatePrintInfoWith:(NSPrintInfo *)pInfo
{
//    NSSize size = [pInfo paperSize];
//    NSString *name = [pInfo paperName];
    if (floor(NSAppKitVersionNumber) <= NSAppKitVersionNumber10_1) { // 10.1 or less 
        [pInfo setOrientation:[[pageLayoutController pageLayoutView] orientation]];
    }
    switch ([self pagePosition]) {
        case CENTRED_ON_PAGE:
            [pInfo setHorizontallyCentered:YES];		
            [pInfo setVerticallyCentered:YES];
            [pInfo setLeftMargin:0.0];
            [pInfo setRightMargin:0.0];
            [pInfo setTopMargin:0.0];
            [pInfo setBottomMargin:0.0]; break;
        case DRAW_FROM_TOP:
            [pInfo setHorizontallyCentered:NO];		
            [pInfo setVerticallyCentered:NO];
            [pInfo setLeftMargin:0.0];
            [pInfo setRightMargin:0.0];
            [pInfo setTopMargin:0.0];
            [pInfo setBottomMargin:0.0]; break;
        case DRAW_FROM_ORIGIN:
            [pInfo setHorizontallyCentered:NO];		
            [pInfo setVerticallyCentered:NO];
            [pInfo setLeftMargin:[[pageLayoutController leftMargin] floatValue] *
                measureDiv[measurementUnit]];
            [pInfo setRightMargin:0.0];
            [pInfo setTopMargin:[[pageLayoutController topMargin] floatValue] * measureDiv[measurementUnit]];
            [pInfo setBottomMargin:0.0];
            break;
    }    
    [[pInfo dictionary] setObject:[NSNumber numberWithFloat:[self getPrintScale]] forKey:NSPrintScalingFactor];
}
/***************************/
- (int)pagePosition { return (int)[[pageLayoutController pagePositionOutlet] selectedTag]; }
/***************************/
// Pass measurement unit
- (id)docSetup
{
    if (docSetup == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"Setup" owner:self topLevelObjects:nil];
        [customPanel setFrameAutosaveName:@"CustomPanel"];
    }
    return docSetup;
}
/***************************/
// Pass measurement unit
- (id)setupControl
{
    if (setupControl == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"Setup" owner:self topLevelObjects:nil];
//        if (setupObjects) [setupObjects retain];
        [docSetup setFrameAutosaveName:@"SetupPanel"];
        [customPanel setFrameAutosaveName:@"CustomPanel"];
        [setupControl setScrolls];
   }
    return setupControl;
}
/***************************/
- (IBAction)newDocument:(id)sender
{
#ifdef NA_VERSION_2
    [controlPanel orderOut:self];
    [inspectorPanel orderOut:self];
#endif
    if ([SCOREVIEW isKindOfClass:[ScoreView class]]) {
        [[self setupControl] copySetupFrom:SCOREVIEW];
    }
    else [[self setupControl] revert:self];
    [[self docSetup] orderFront:self];
    [setupControl setScrolls];
}

/***************************/
- (IBAction)changeDocSize:(id)sender
{
    NSRect wFrame, wRect;
    float width, height, originY, originX;
    float newHeight = [docSizeHOutlet floatValue] *
        measureDiv[measurementUnit];
    float newWidth = [docSizeWOutlet floatValue] *
        measureDiv[measurementUnit];
    ScoreView *theScore = SCOREVIEW;
    [theScore undrawCursor];
    [docSizePanel orderOut:self];
    if ([theScore pageScale] != 1.0) {
        [theScore newScale:1.0];
        [theScore alterScale:1.0];  // ADDED FEB 5/02
        [self alterScale:1.0];		
    }
// this needs to be different in the new version...
#ifdef NA_VERSION_2
#endif
    wFrame = [[theScore window] frame];
    if (newWidth < wFrame.size.width)	
        width = newWidth + SCROLL_WIDTH;
    else width = wFrame.size.width + SCROLL_WIDTH;
    if (newHeight < wFrame.size.height)	
        height =  newHeight + SCROLL_WIDTH;
    else height = wFrame.size.height + SCROLL_HEIGHT;
    originY = NSMaxY(wFrame) - height;
    originX = wFrame.origin.x + 4.0;
    if (originY < MIN_BOTTOM) {
        height -= (MIN_BOTTOM - originY);
        originY = MIN_BOTTOM;
    }
    if (width + originX > MAX_RIGHT) width = MAX_RIGHT - originX;
    wRect = NSMakeRect(originX, originY, width, height);	
    [theScore newDocSize:newWidth :newHeight];
	if (![theScore multiPageDisplay]) {
		[[theScore window] setFrame:wRect display:YES];
		[[theScore window] display];
	}
    [theScore newDocSize:newWidth :newHeight];	
    [theScore updateWindow];
    [theScore setCursor];
    [theScore drawCursor];
}
/***************************/
- (IBAction)newHeight:(id)sender
{
    float inches;
    if ([sender isKindOfClass:[NSSlider class]]) {
        inches = quarterRound([sender floatValue] *
                           (INCH / measureDiv[measurementUnit]));
        [docSizeHOutlet setFloatValue:inches];
    }
    else [newHeightSlider setFloatValue:[sender floatValue]
        * (measureDiv[measurementUnit] / INCH)];
}
/***************************/
- (IBAction)newWidth:(id)sender
{
    float inches;
    if ([sender isKindOfClass:[NSSlider class]]) {
        inches = quarterRound([sender floatValue] *
                           (INCH / measureDiv[measurementUnit]));
        [docSizeWOutlet setFloatValue:inches];
    }
    else [newWidthSlider setFloatValue:[sender floatValue]
        * (measureDiv[measurementUnit] / INCH)];
}
/***************************/
//* MUST ADD MEASUREMENT UNIT SETTING WHEN PANEL IS SHOWN
- (IBAction)showDocSizePanel:(id)sender
{
    float height, width;
    if (!docSizePanel) {
        [[NSBundle mainBundle] loadNibNamed:@"DocSize" owner:self topLevelObjects:nil];
//        if (docSizeObjects) [docSizeObjects retain];
        [docSizePanel setFrameAutosaveName:@"DocSizePanel"];
        [docSizePanel setDelegate:self];
    }
	if ([docSizePanel isVisible]) {
		[docSizePanel orderOut:self];
		[[tbpAll cellWithTag:DOC_SIZE_PANEL] setIntValue:0];
	}
	else {
		if (SCOREVIEW) {
			height = [SCOREVIEW height] / measureDiv[measurementUnit];
			width = [SCOREVIEW width] / measureDiv[measurementUnit];
			if (height != 0.0 && width != 0.0) {
				[docSizeWOutlet setFloatValue:width];
				[docSizeHOutlet setFloatValue:height];
			}
			[docSizePanel orderFront:self];
			[[tbpAll cellWithTag:DOC_SIZE_PANEL] setIntValue:1];
		}
		else [docSizePanel orderFront:self];
	}
}
/***************************/
- (id)createPartDocument:(float)width :(float)height
{

    NSPrintInfo *printInfo;
    id newScore;
    NSRect pageRect;
    NSString *pName;
    pageRect = NSMakeRect(0.0, 0.0, width, height);
    newScore = [[ScoreView alloc] initWithFrame:pageRect];
    printInfo = [[NSPrintInfo alloc] init];
    [printInfo setLeftMargin:0.0];
    [printInfo setRightMargin:0.0];
    [printInfo setTopMargin:0.0];
    [printInfo setBottomMargin:0.0];
    [printInfo setHorizontalPagination:NSPrintingPaginationModeClip];
    [printInfo setVerticalPagination:NSPrintingPaginationModeClip];
    [printInfo setOrientation:exOrientation];
    [printInfo setPaperSize:exPaperSize];
     
    
    if (floor(NSAppKitVersionNumber) > NSAppKitVersionNumber10_1) { // 10.2 or more
        pName = [[self setupControl] paperNameUsing:exPaperSelection];
        [printInfo setPaperName:pName];
    }
    [[printInfo dictionary] setObject:[NSNumber numberWithFloat:(float)exPrintReduction / 100.0] forKey:NSPrintScalingFactor];
    [[printInfo dictionary] setObject:[NSNumber numberWithInt:1] forKey:NSPrintFirstPage];
    [newScore setPrintInfo:printInfo];
    [newScore setPageNumberFont:[preferences pageNumberFont]];
    [newScore setMeasureNumberFont:[preferences measureNumberFont]];

    [newScore initializeNewDocument:self];
	
	docNumber++;
    docTopLeft.x += windowOffset;
    docTopLeft.y -= windowOffset;
    windowOffset = -windowOffset;

    [newScore setTitle];
    [newScore initMidiSettings];
	[newScore initPerformanceData];
    [newScore initTempoData];
	[newScore initTempoNoteMap];
	[newScore calcScoreDurations];

    return newScore;
}
/***************************/
- (IBAction)createDocument:(id)sender
{
    NSPrintInfo *printInfo;
    NSSize pSize;
    id newScore;
    NSString *pName;
    NSRect pageRect;
    [[self setupControl] getPageRect:&pageRect];
	newScore = [[ScoreView alloc] initWithFrame:pageRect];
    printInfo = [[NSPrintInfo alloc] init];
    [printInfo setLeftMargin:0.0];
    [printInfo setRightMargin:0.0];
    [printInfo setTopMargin:0.0];
    [printInfo setBottomMargin:0.0];
    [printInfo setHorizontalPagination:NSPrintingPaginationModeClip];
    [printInfo setVerticalPagination:NSPrintingPaginationModeClip];
    [[printInfo dictionary] setObject:[NSNumber numberWithFloat:([[[self setupControl]
        printDisplayOutlet] floatValue] / 100.0)] forKey:NSPrintScalingFactor];
    [printInfo setOrientation:[[self setupControl] paperOrientation]];
    pSize = [[self setupControl] paperSize];
    [printInfo setPaperSize:pSize];
    if (floor(NSAppKitVersionNumber) > NSAppKitVersionNumber10_1) { // 10.2 or more
        pName = [[self setupControl] paperName];
        [printInfo setPaperName:pName];
    }
    [newScore setPrintInfo:printInfo];
    [newScore setPageNumberFont:[self pageNumberFont]];
    [newScore setMeasureNumberFont:[preferences measureNumberFont]];
	[newScore setSpatialScore:[[self setupControl] isSpatialScore]];
    [newScore initializeNewDocument:self];
    [newScore finishDocumentSetup:self];
    docNumber++;
    docTopLeft.x += windowOffset;
    docTopLeft.y -= windowOffset;
    windowOffset = -windowOffset;

#ifdef NA_VERSION_3
    [newScore setMenu:scoreMenu];
    [[newScore cPageView] setMenu:scoreMenu];
	[newScore calcScoreDurations];

#endif
}
/***************************/
- (ScoreView *)createDocumentAndSave:(NSString *)path :(int)numStaves
{
    NSPrintInfo *printInfo;
    NSSize pSize;
    ScoreView *newScore;
    NSString *pName;
    NSRect pageRect;
    [[self setupControl] revert:self];
    
    [[self setupControl] createSetupWith:numStaves];
    
    [[self setupControl] getPageRect:&pageRect];
    newScore = [[ScoreView alloc] initWithFrame:pageRect];
    printInfo = [[NSPrintInfo alloc] init];
    [printInfo setLeftMargin:0.0];
    [printInfo setRightMargin:0.0];
    [printInfo setTopMargin:0.0];
    [printInfo setBottomMargin:0.0];
    [printInfo setHorizontalPagination:NSPrintingPaginationModeClip];
    [printInfo setVerticalPagination:NSPrintingPaginationModeClip];
    [[printInfo dictionary] setObject:[NSNumber numberWithFloat:([[[self setupControl]
                                                                   printDisplayOutlet] floatValue] / 100.0)] forKey:NSPrintScalingFactor];
    [printInfo setOrientation:[[self setupControl] paperOrientation]];
    pSize = [[self setupControl] paperSize];
    [printInfo setPaperSize:pSize];
    if (floor(NSAppKitVersionNumber) > NSAppKitVersionNumber10_1) { // 10.2 or more
        pName = [[self setupControl] paperName];
        [printInfo setPaperName:pName];
    }
    [newScore setPrintInfo:printInfo];
    [newScore setPageNumberFont:[self pageNumberFont]];
    [newScore setMeasureNumberFont:[preferences measureNumberFont]];
    [newScore setSpatialScore:[[self setupControl] isSpatialScore]];
    [newScore initializeNewDocument:self];
    [newScore finishDocumentSetup:self];
    docNumber++;
    docTopLeft.x += windowOffset;
    docTopLeft.y -= windowOffset;
    windowOffset = -windowOffset;
    
#ifdef NA_VERSION_3
    [newScore setMenu:scoreMenu];
    [[newScore cPageView] setMenu:scoreMenu];
    [newScore calcScoreDurations];
    [[newScore window] makeKeyAndOrderFront:self];
#endif
    if ([newScore isKindOfClass:[ScoreView class]]) {
        if ([self canWriteToPath:path]) {
            scoreFilePath = path;
            [self saveNoteAbility:newScore];
            [[NSDocumentController sharedDocumentController] noteNewRecentDocumentURL:[NSURL fileURLWithPath:scoreFilePath]];
        }
    }

    return newScore;
}
/***************************/
- (IBAction)createNWDocument:(id)sender
{
    NSPrintInfo *printInfo;
    NSSize pSize;
    id newScore;
    NSString *pName;
    NSRect pageRect;
    [[self setupControl] getPageRect:&pageRect];
	newScore = [[ScoreView alloc] initWithFrame:pageRect];
    printInfo = [[NSPrintInfo alloc] init];
    [printInfo setLeftMargin:0.0];
    [printInfo setRightMargin:0.0];
    [printInfo setTopMargin:0.0];
    [printInfo setBottomMargin:0.0];
    [printInfo setHorizontalPagination:NSPrintingPaginationModeClip];
    [printInfo setVerticalPagination:NSPrintingPaginationModeClip];
    [[printInfo dictionary] setObject:[NSNumber numberWithFloat:([[[self setupControl]
        printDisplayOutlet] floatValue] / 100.0)] forKey:NSPrintScalingFactor];
    [printInfo setOrientation:[[self setupControl] paperOrientation]];
    pSize = [[self setupControl] paperSize];
    [printInfo setPaperSize:pSize];
    if (floor(NSAppKitVersionNumber) > NSAppKitVersionNumber10_1) { // 10.2 or more 
        pName = [[self setupControl] paperName];
        [printInfo setPaperName:pName];
    }
	[newScore setPrintInfo:printInfo];
    [newScore setPageNumberFont:[self pageNumberFont]];
    [newScore setMeasureNumberFont:[preferences measureNumberFont]];	
    [newScore initializeNewDocument:self];
    [newScore finishNWSetup:self];
    docNumber++;
    docTopLeft.x += windowOffset;
    docTopLeft.y -= windowOffset;
    windowOffset = -windowOffset;
    [newScore setMenu:scoreMenu];
    [[newScore cPageView] setMenu:scoreMenu];
	[newScore calcScoreDurations];
}
/*******************************/
- (void)buildScoreUsing:(ScoreBuilder *)sb
{
    NSPrintInfo *printInfo;
    NSSize pSize;
    id newScore;
    NSString *pName;
    NSRect pageRect; // this should come from the pageFormat...
//    [[self setupControl] getPageRect:&pageRect];
	[sb getPageRect:&pageRect];
	newScore = [[ScoreView alloc] initWithFrame:pageRect];
    printInfo = [[NSPrintInfo alloc] init];
    [printInfo setLeftMargin:0.0];
    [printInfo setRightMargin:0.0];
    [printInfo setTopMargin:0.0];
    [printInfo setBottomMargin:0.0];
    [printInfo setHorizontalPagination:NSPrintingPaginationModeClip];
    [printInfo setVerticalPagination:NSPrintingPaginationModeClip];
    [[printInfo dictionary] setObject:[NSNumber numberWithFloat:([[[self setupControl]
        printDisplayOutlet] floatValue] / 100.0)] forKey:NSPrintScalingFactor];
    [printInfo setOrientation:[[self setupControl] paperOrientation]];
    pSize = [[self setupControl] paperSize];
    [printInfo setPaperSize:pSize];
    if (floor(NSAppKitVersionNumber) > NSAppKitVersionNumber10_1) { // 10.2 or more 
        pName = [[self setupControl] paperName];
        [printInfo setPaperName:pName];
    }
    [newScore setPrintInfo:printInfo];
    [newScore setPageNumberFont:[self pageNumberFont]];
    [newScore setMeasureNumberFont:[preferences measureNumberFont]];
	
    [newScore initializeNewDocument:self];  // use the page layout info for this...
    [newScore finishSetup:self using:sb];
    docNumber++;
    docTopLeft.x += windowOffset;
    docTopLeft.y -= windowOffset;
    windowOffset = -windowOffset;
    [newScore setMenu:scoreMenu];
    [[newScore cPageView] setMenu:scoreMenu];
	[newScore calcScoreDurations];
}
/*******************************/
- (int)docNumber
{
    return docNumber;
}
/*******************************/
- (id)makeEnclosingWindow:(NSRect)docRect
{
    NSRect wRect;
    id aWindow;
    float width, height, originY;
    width = docRect.size.width + SCROLL_WIDTH;
    height = docRect.size.height + SCROLL_HEIGHT;
    originY = docTopLeft.y - height;
    if (originY < MIN_BOTTOM) {
        height -= (MIN_BOTTOM - originY);
        originY = MIN_BOTTOM;
    }
    if (width + docTopLeft.x > MAX_RIGHT) width = MAX_RIGHT - docTopLeft.x;
    wRect = NSMakeRect(docTopLeft.x, originY, width, height);
//    if (floor(NSAppKitVersionNumber) <= NSAppKitVersionNumber10_1) // 10.1 or less 
    aWindow = [[NSWindow alloc] initWithContentRect:wRect styleMask:NSWindowStyleMaskResizable|(NSWindowStyleMaskClosable|NSWindowStyleMaskMiniaturizable) backing:NSBackingStoreBuffered defer:NO];
    [aWindow setBackgroundColor:[NSColor colorWithCalibratedWhite:NSWhite alpha:1.0]];
    [aWindow setReleasedWhenClosed:YES];
    docTopLeft.x += windowOffset;
    docTopLeft.y -= windowOffset;
    windowOffset = -windowOffset;
    return aWindow;
}
/***************************/
- (ScoreView *)scoreView
{
	id window = [NSApp mainWindow];
    ScoreView *theScore;
	if (runningInBackground && backgroundScore) return backgroundScore;
	if ([window isKindOfClass:[ScoreWindow class]]) {
		theScore = (ScoreView *)[window scoreDocument];    
		if ([theScore isKindOfClass:[ScoreView class]]) {
			return theScore;
		}
		else {
			if (runningInBackground && backgroundScore) return backgroundScore;
			else return nil;
		}
	}
	return nil;
}
/***************************/
- (IBAction)setVoice:(id)sender
{
    int voice = [voiceOutlet intValue];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [SCOREVIEW setScoreVoice:voice];
}
/***************************/
- (IBAction)setSubBeat:(id)sender
{
}
/***************************/
- (IBAction)setCrossStaff:(id)sender
{
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [SCOREVIEW scoreCrossStaff:(int)[sender selectedTag]];
}
/***************************/
- (IBAction)stepBack:(id)sender
{
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [SCOREVIEW scoreStepBack];
}
/***************************/
- (IBAction)nextVoice:(id)sender
{
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [SCOREVIEW scoreNextVoice:(int)[sender selectedTag]];
}
/***************************/
- (IBAction)nextSubBeat:(id)sender
{
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [SCOREVIEW scoreNextSubBeat:(int)[sender selectedTag]];
}
/***************************/
- (IBAction)pageSetup:(id)sender
{
    NSPrintInfo *tempPrintInfo;
    NSPrintInfo *pInfo = [self printInfo];  // from score
    if ([SCOREVIEW isKindOfClass:[ScoreView class]]) {
        tempPrintInfo = [pInfo copy];
        [pageLayoutController loadView];
        [[pageLayoutController pageLayoutView] setSizeAndOrientationWith:pInfo];
		[pageSetupButton  setEnabled:NO];
        [pLayout beginSheetWithPrintInfo:pInfo modalForWindow:[SCOREVIEW window] delegate:self didEndSelector:@selector(didEndPageLayout:returnCode:contextInfo:) contextInfo:(void *)tempPrintInfo];
    }
}
/***************************/
- (void)didEndPageLayout:(NSPageLayout *)pageLayout returnCode:(int)result contextInfo:(void *)contextInfo 
{
    NSPrintInfo *pInfo = [pageLayout printInfo]; 
//    NSPrintInfo *tempPrintInfo = (__bridge NSPrintInfo *)contextInfo;
    if (result == NSModalResponseOK) {
        [self updatePrintInfoWith:pInfo];
        if (floor(NSAppKitVersionNumber) <= NSAppKitVersionNumber10_1) { // 10.1 or less 
            [[pageLayoutController pageLayoutView] setPaperSizeIn:pInfo];
        } 
   }
    else {
//        [SCOREVIEW setPrintInfo:tempPrintInfo];  // use the backup copy
        pInfo = [self printInfo];  // from score
    }
	[pageSetupButton setEnabled:YES];
}
/***************************/
- (void)setTool:(int)which :(BOOL)yesOrNo
{
}
/***************************/
- (IBAction)setWhat:(id)sender
{
}
/***************************/
- (void)setWhatFlag:(int)mode
{
}
/***************************/
- (int)whatFlag
{
    return whatFlag;
}
/***************************/
- (void)changeMode:(int)newMode
{
    if (newMode != whatFlag) {
        [self setTool:whatFlag :NO];
        [self setTool:newMode :YES];
        [self setWhatFlag:newMode];
    }
}
/***************************/
- (void)changeWhatFlag:(int)newFlag
{
//    fprintf(stderr, "ERROR - old changeWhatFlag\n");
    if (whatFlag != newFlag) {
        [self changeMode:newFlag];
        [self setWhatFlag:newFlag];
    }
}
/***************************/
- (void)keyboardNote:(int)key
{
    [chooser noteFromClavier:key];
}
/***************************/
- (id)commandOutlet
{
    ScoreView *theScore = SCOREVIEW;
    if ([theScore isKindOfClass:[ScoreView class]]) {
        return [theScore commandOutlet];
    }
    else return nil;
}
/***************************/
- (id)player
{
    return player;
}
/***************************/
- (IBAction)insertRest:(id)sender
{
    [chooser autoRest];		
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (id)voiceOutlet
{
    return voiceOutlet;
}	
/***************************/
- (void)setCurrentPointSize:(float)pSize
{
    [SCOREVIEW setImageSize:pSize];
}
/***************************/
- (IBAction)setScale:(id)sender
{
}
/***************************/
- (IBAction)alterScale:(float)scaleValue
{
}		
/***************************/
- (id)clavier
{	
    return clavier;
}
/***************************/
- (IBAction)flipStem:(id)sender
{
    [editor flipSelectedStems];
}
/***************************/
- (IBAction)flipTie:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor flipSelectedTies];
//	[SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
}
/***************************/
- (IBAction)setLeading:(id)sender // should work properly in both versions
{
    float roundVal;
	if ([sender isKindOfClass:[NSSlider class]]) {
		roundVal = ((float)((int)([sender floatValue] * 2.0)))/ 2.0;
		[leadingForm setFloatValue:roundVal];
	}
	else roundVal = [sender floatValue];
    [SCOREVIEW setScoreLeading:roundVal];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)setVerse:(id)sender
{
    [SCOREVIEW setScoreVerse:[sender intValue]];
    [verseForm setIntValue:[sender intValue]];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)lyricPanel:(id)sender
{
    if (lyricPanel == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"Lyrics" owner:self topLevelObjects:nil];
//        if (lyricPanelObjects) [lyricPanelObjects retain];
        [lyricPanel setFrameAutosaveName:@"LyricPanel"];
        [lyricPanel setFloatingPanel:YES];
        [lyricPanel setDelegate:self];
    }
    if ([lyricPanel isVisible]) {
		[lyricPanel orderOut:self];
		[[tbpAll cellWithTag:LYRIC_PANEL] setIntValue:0];
	}
	else {
		[lyricPanel orderFront:self];
		[[tbpAll cellWithTag:LYRIC_PANEL] setIntValue:1];
	}
}
/***************************/
- (int) midiProc
{
    return midiProc;
}
/***************************/
- (void)setMidiProc:(int)newProc
{
    midiProc = newProc;
}
/***************************/
- (IBAction)alterImageSize:(id)sender
{
    float imageSize = [SCOREVIEW currentImageSize];
    [editor changeImageSize:imageSize];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)restoreImageSize:(id)sender
{
    float pSize = (setupControl ? [setupControl ptSize] : STANDARD_POINTSIZE);
    [imageView setImageSizeTo:(int)pSize];
    [SCOREVIEW setImageSize:pSize];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (void)setImageSize:(float)newSize
{
    [imageView setImageSizeTo:(int)newSize];
}	
/***************************/
- (id)editor
{
    return editor;
}
/***************************/
- (id)transposeDisplay
{
    return transposeDisplay;
}
/***************************/
- (id)toKeyDisplay
{
    return toKeyDisplay;
}
/***************************/
- (id)fromKeyDisplay
{
    return fromKeyDisplay;
}
/***************************/
- (id)chooser
{
    return chooser;
}
/***************************/
- (id)formatter
{
    return formatter;
}
/***************************/
- (IBAction)beamNotes:(id)sender
{
    [editor beamNotes];
}
/***************************/
- (IBAction)beamGroups:(id)sender
{
    [editor editBeamGroups];
}
/***************************/
- (IBAction)tieGroups:(id)sender
{
    [editor editTieGroups];
}
/***************************/
#ifdef NA_VERSION_3
- (IBAction)doEnharmonicWith:(int)type
{
    [editor editEnharmonic:type];
}
#endif
/***************************/
- (IBAction)enharmonic:(id)sender
{
    NSInteger tag;
    if ([sender isKindOfClass:[NSMatrix class]]) tag = [(NSMatrix *)sender selectedTag];
    else tag = [(NSButton *)sender tag];
    [editor editEnharmonic:(int)tag];
}
/***************************/
- (IBAction)unbeamNotes:(id)sender
{
    [editor editUnbeamNotes];
}
/***************************/
- (IBAction)beamOnBeat:(id)sender
{
    [editor editBeamOnBeat];
}
/***************************/
- (IBAction)insertRests:(id)sender
{
    [editor editInsertRests];
}
/***************************/
- (IBAction)forceSharpsFlats:(id)sender
{
    [editor editForceSharpFlat];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)addAccidental:(id)sender
{
    NSInteger tag;
    if ([sender isKindOfClass:[NSMatrix class]]) tag = [(NSMatrix *)sender selectedTag];
    else tag = [(NSButton *)sender tag];
    [editor editAddAccidental:(int)(tag - MENU_ADDNATURAL)];
}
/***************************/
- (IBAction)addThisAccidental:(id)sender
{
#ifdef NA_VERSION_2
	[editor editAddAccidental:[accidentalOutlet selectedTag]];
#else
    NSInteger tag;
    if ([sender isKindOfClass:[NSMatrix class]]) tag = [(NSMatrix *)sender selectedTag];
    else tag = [(NSMatrix *)accidentalOutlet selectedTag];
    [editor editAddAccidental:(int)tag];
#endif
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)setNoteKind:(id)sender
{
#ifdef NA_VERSION_2
    [natNoteButtons selectCellWithTag:NNO_PALETTE];
    [self clearNatDots];
    [self clearDots];
    [chooser setCommand:[NSString stringWithUTF8String:paletteCom[[sender selectedTag]]]];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
#endif
}
/***************************/
#ifdef NA_VERSION_3
- (void)changeNoteButtonsTo:(int)newNote
{
	[natNoteButtons selectCellWithTag:NNO_PALETTE];
    [self clearNatDots];
    [self clearDots];
}
#endif
/***************************/
- (IBAction)addDots:(id)sender
{
	ScoreView *score = SCOREVIEW;
    if (score) {
        [chooser addCommand:[NSString stringWithUTF8String:dotCom[[sender selectedTag]]]];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************/
- (void)clearDots
{
#ifdef NA_VERSION_2
    [dotButtons selectCellWithTag:NO_DOT];	
#else
	ScoreView *score = SCOREVIEW;
    if (score) {
		[[score scoreDotButton] setState:NO];		
	}
#endif
}
/***************************/
- (void)clearPalette
{
#ifdef NA_VERSION_2
	[noteButtons selectCellWithTag:NO_PALETTE];
    [natNoteButtons selectCellWithTag:NNO_PALETTE];
    [self clearDots];
    [self clearNatDots];
#else	
	ScoreView *score = SCOREVIEW;
	if (score) {
		[[score scoreNoteButtons] selectCellWithTag:NO_PALETTE];
		[self clearDots];
	}
    [natNoteButtons selectCellWithTag:NNO_PALETTE];
    [self clearNatDots];
#endif
}
/***************************/
- (void)setPalette:(NSString *)theCommand
{
	ScoreView *score = SCOREVIEW;
	id nButtons;
	if (score) {
#ifdef NA_VERSION_2
		nButtons = noteButtons;
#else
		nButtons = [score scoreNoteButtons];
#endif
		switch ([theCommand UTF8String][0]){
			case 'w': [nButtons selectCellWithTag:W_PALETTE]; break;
			case 'h': [nButtons selectCellWithTag:H_PALETTE]; break;			
			case 'q': [nButtons selectCellWithTag:Q_PALETTE]; break;			
			case 'e': [nButtons selectCellWithTag:E_PALETTE]; break;			
			case 's': [nButtons selectCellWithTag:S_PALETTE]; break;
			case 't': [nButtons selectCellWithTag:TS_PALETTE]; break;
			default: 
				[nButtons selectCellWithTag:NO_PALETTE];
				[natNoteButtons selectCellWithTag:NNO_PALETTE]; 
					break;
		}
		[self clearDots];
		[self clearNatDots];
	}
	if (dulcimerPanel != nil) {
		switch ([theCommand UTF8String][0]){
			case 'w': [dulcimerIncrement selectCellWithTag:0]; break;
			case 'h': [dulcimerIncrement selectCellWithTag:2]; break;
			case 'q': [dulcimerIncrement selectCellWithTag:4]; break;
			case 'e': [dulcimerIncrement selectCellWithTag:6]; break;
			case 's': [dulcimerIncrement selectCellWithTag:8]; break;
			case 't': [dulcimerIncrement selectCellWithTag:9]; break;
		}
	}
	if (guitarPanel != nil) {
		switch ([theCommand UTF8String][0]){
			case 'w': [guitarIncrement selectCellWithTag:0]; break;
			case 'h': [guitarIncrement selectCellWithTag:2]; break;
			case 'q': [guitarIncrement selectCellWithTag:4]; break;
			case 'e': [guitarIncrement selectCellWithTag:6]; break;
			case 's': [guitarIncrement selectCellWithTag:8]; break;
			case 't': [guitarIncrement selectCellWithTag:9]; break;
		}
	}
}
/***************************/
- (void)passPalette:(NSString *)theCommand
{
	ScoreView *score = SCOREVIEW;
	id nButtons;
	if (score) {
#ifdef NA_VERSION_2
		nButtons = noteButtons;
#else
		nButtons = [score scoreNoteButtons];
#endif
		switch ([theCommand UTF8String][0]){
		case 'w': [noteButtons selectCellWithTag:W_PALETTE]; break;
			case 'h': [nButtons selectCellWithTag:H_PALETTE]; break;
			case 'q': [nButtons selectCellWithTag:Q_PALETTE]; break;
			case 'e': [nButtons selectCellWithTag:E_PALETTE]; break;
			case 's': [nButtons selectCellWithTag:S_PALETTE]; break;
			case 't': [nButtons selectCellWithTag:TS_PALETTE]; break;
			default: [noteButtons selectCellWithTag:NO_PALETTE];
				[natNoteButtons selectCellWithTag:NNO_PALETTE]; break;
        }
        [self clearDots];
        [self clearNatDots];
	}
}
/***************************/
- (void)setPalette2:(NSString *)theCommand
{
	ScoreView *score = SCOREVIEW;
	id dButton;
    char char1 = ([theCommand UTF8String][0]);
    char char2 = ([theCommand UTF8String][1]);
	if (score) {
#ifdef NA_VERSION_2
		dButton = dotButtons;
#else
		dButton = [score scoreDotButton];
#endif
		if ((int)([theCommand UTF8String][0]) == 'n') {
			switch ([theCommand UTF8String][1]) {
				case 'd': [natNoteButtons selectCellWithTag:ND_PALETTE]; break;
				case 'w': [natNoteButtons selectCellWithTag:NW_PALETTE]; break;
				case 'h': [natNoteButtons selectCellWithTag:NH_PALETTE]; break;
				case 'q': [natNoteButtons selectCellWithTag:NQ_PALETTE]; break;
				case 'e': [natNoteButtons selectCellWithTag:NE_PALETTE]; break;
				case 's': [natNoteButtons selectCellWithTag:NS_PALETTE]; break;
				case 'l': [natNoteButtons selectCellWithTag:NL_PALETTE]; break;
				default:  [natNoteButtons selectCellWithTag:NNO_PALETTE]; break;
			}
			[self clearNatDots];
		}
		else if (char1 == 'h' && char2 == '.') {
			[dulcimerIncrement selectCellWithTag:1]; 
#ifdef NA_VERSION_2
			[dButton selectCellWithTag:ONE_DOT];
#else			
			[dButton setState:YES];
#endif
		}
		else if (char1 == 'q' && char2 == '.') {
			[dulcimerIncrement selectCellWithTag:3]; 
#ifdef NA_VERSION_2
			[dButton selectCellWithTag:ONE_DOT];
#else			
			[dButton setState:YES];
#endif
		}
		else if (char1 == 'e' && char2 == '.') {
			[dulcimerIncrement selectCellWithTag:5]; 
#ifdef NA_VERSION_2
			[dButton selectCellWithTag:ONE_DOT];
#else			
			[dButton setState:YES];
#endif
		}
		else if (char1 == 's' && char2 == '.') {
			[dulcimerIncrement selectCellWithTag:7]; 
#ifdef NA_VERSION_2
			[dButton selectCellWithTag:ONE_DOT];
#else			
			[dButton setState:YES];
#endif
		}
		else if ((char1 == 'w' && char2 == '.') ||(char1 == 't' && char2 == '.')) {
#ifdef NA_VERSION_2
			[dButton selectCellWithTag:ONE_DOT];
#else			
			[dButton setState:YES];
#endif
		}
	}
}
/***************************/
- (void)updateTuplet
{
    [SCOREVIEW undrawCursor];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}	
/***************************/
- (IBAction)setTuplet:(id)sender
{
	ScoreView *score = SCOREVIEW;
	if ([(NSButton *)sender state]) {
        switch ([sender selectedTag]) {
            case TRIPLET_SWITCH:
                [quintOutlet setState:NO];
                [tupletOutlet setState:NO];
                break;
            case QUINTUPLET_SWITCH:
                [tripletOutlet setState:NO];
                [tupletOutlet setState:NO];
                break;
            case TUPLET_SWITCH:
                [tripletOutlet setState:NO];
                [quintOutlet setState:NO];
                break;
        }
    }
    if (score) {
		[score setCursor];
		[score doCache:[[score vABar] bounds]];
#ifdef NA_VERSION_2
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
#else
		[score changeScoreTupletTo:(int)[(NSButton *)sender selectedTag] :(int)[(NSButton *)sender state]];
#endif
	}
}
/***************************/
#ifdef NA_VERSION_3
- (void)changeTupletTo:(int)newTuplet :(BOOL)state
{
	switch (newTuplet) {
		case TRIPLET_SWITCH:
			[tripletOutlet setState:state];
			[quintOutlet setState:NO];
			[tupletOutlet setState:NO];
			break;
		case QUINTUPLET_SWITCH:
			[quintOutlet setState:state];
			[tripletOutlet setState:NO];
			[tupletOutlet setState:NO];
			break;
		case TUPLET_SWITCH:
			[tupletOutlet setState:state];
			[tripletOutlet setState:NO];
			[quintOutlet setState:NO];
			break;
	}   
}
#endif
/***************************/
- (IBAction)clearTuplets:(id)sender
{
	ScoreView *score = SCOREVIEW;
    if ([(NSButton *)tripletOutlet state] || [(NSButton *)quintOutlet state] || [(NSButton *)tupletOutlet state]) {
        [tripletOutlet setState:NO];
        [quintOutlet setState:NO];
        [tupletOutlet setState:NO];
    }
    else [tripletOutlet setState:YES];
	if (score) {
#ifdef NA_VERSION_3
		[score clearScoreTuplets];
#endif		
		[score setCursor];
		[score doCache:[[score vABar] bounds]];
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
	}
}
/***************************/
- (int)getTuplet
{
	ScoreView *score = SCOREVIEW;
	if (score) return [score getTuplet];
	return 0;
}
/***************************/
- (IBAction)formatPage:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter forceFormatPage:[SCOREVIEW page]];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)formatSystem:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter forceFormatSystem:[SCOREVIEW findSystemFromMeasure:
        [SCOREVIEW cMeasure]]];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)formatMeasures:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter formatMeasuresWithinSystem:[SCOREVIEW findSystemFromMeasure:
        [SCOREVIEW cMeasure]]];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (int)tuplet
{
    return [self getTuplet];
}
/***************************/
- (int)inTimeOf
{
	ScoreView *score = SCOREVIEW;
	if (score) return [score inTimeOf];
	else return 2;

}
/***************************/
- (float)getCompressionFactor
{
    // LORI FORCE CHANGE
    //return (0.4 * COMPRESSION_MULT) + COMPRESSION_BASE;
    // LORI FORCE CHANGE
    
    return ([[preferences compressionOutlet] floatValue] * COMPRESSION_MULT) + COMPRESSION_BASE;

}
/***************************/
- (int)clickChannel
{
    return [[preferences clickChannelOutlet] intValue];
//    return [[Preferences objectFromKey:ClickChannel] intValue];
}
/***************************/
- (int)inputChannel
{
    return [[preferences inputChannelOutlet]  intValue];
//    return [[Preferences objectFromKey:MidiInputChannel] intValue];
}
/***************************/
- (int)soundWhat
{
//    return [[preferences soundWhatOutlet] selectedTag];
	return MIDI_AND_QT;
}
/***************************/
- (IBAction)swallowTie:(id)sender
{
    [editor editSwallowTies];
}
/***************************/
- (IBAction)hideTuplets:(id)sender
{
    [editor editHideTuplets];
}
/***************************/
- (IBAction)hideBracket:(id)sender
{
    [editor editHideBracket];
}
/***************************/
- (IBAction)showNoteRatio:(id)sender
{
    [editor editShowNoteRatio];
}
/***************************/
- (IBAction)showRatio:(id)sender
{
    [editor editShowRatio];
}

/***************************/
- (IBAction)flipTuplet:(id)sender
{
    [editor editFlipTuplet];
}
/***************************/
- (IBAction)formTuplet:(id)sender
{
    [editor editFormTuplet];
}
/***************************/
- (IBAction)formNestedTuplet:(id)sender
{
    [editor editFormNestedTuplet];
}
/***************************/
- (IBAction)setTransposeDir:(id)sender
{
    [[editor transposer] setTransDirection:sender];
}
/***************************/
- (IBAction)calcIntervalString:(id)sender
{
    [transposeDisplay setStringValue:[[editor transposer] getTransposeText:[sender intValue]]];
}
/***************************/
- (IBAction)intervalFromKey:(id)sender
{
    if ([(NSButton *)sender tag]) {
        [toKeyDisplay setStringValue:[[editor transposer] getKeyToText:[sender intValue]]];
    }
    else {
        [fromKeyDisplay setStringValue:[[editor transposer] getKeyFromText:[sender intValue]]];
    }
    [[editor transposer] calcIntervalFromKey];
}		
/***************************/
- (IBAction)doTranspose:(id)sender
{
    [editor editDoTranspose];
}
/***************************/
- (IBAction)untieNotes:(id)sender
{
    [editor editUntieNotes];
}	
/***************************/
- (IBAction)tieNotes:(id)sender
{
    [editor editTieNotes];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}	
/***************************/
- (IBAction)wrapForward:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter wrapMeasureForward];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)wrapBackward:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter wrapMeasureBackward];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (id)mInSystemOutlet
{
    return mInSystemOutlet;
}
/***************************/
- (IBAction)doMeasuresInSystem:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter formatMeasuresInSystem:(int)[(NSMatrix *)mInSWhereOutlet selectedTag]];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)doSystemsOnPage:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter formatSystemsOnPage:[(NSButton *)centreStavesOutlet state]];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)wrapSysForward:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter wrapSystemForward:[(NSButton *)centreStavesOutlet state]];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)wrapSysBackward:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter wrapSystemBackward:[(NSButton *)centreStavesOutlet state]];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)setThisPageOnly:(id)sender
{
    [formatter setSysWrapType:(int)[(NSMatrix *)sender selectedTag]];
}
/***************************/
- (id)sysOnPageOutlet
{
    return sysOnPageOutlet;
}
/***************************/
- (id)sInSystemOutlet
{
    return sInSystemOutlet;
}
/***************************/
- (IBAction)sISChangeStaff:(id)sender  // change all attributes...
{
    [SCOREVIEW undrawCursor];
#ifdef NA_VERSION_2	
    [formatter changeStaff:[staffWhereOutlet selectedTag]];
    [self clearStaffLabels];
#else
    [formatter changeStaff:[staffView staffType] :(int)[(NSMatrix *)staffWhereOutlet selectedTag] :[staffNumberOutlet intValue] - 1
        :sISStaffLabels :(int)[staffLineDashOutlet selectedTag]];
    [self clearStaffLabels]; // remove with Inspector
    [self clearNewStaffLabels];
#endif	
    [[SCOREVIEW vABar] resetSize];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)changeLabels:(id)sender
{
    [SCOREVIEW undrawCursor];
#ifdef NA_VERSION_2	
    [formatter changeStaffLabels:[staffWhereOutlet selectedTag]];
#else
    [formatter changeStaffLabels:[staffLabelsNumOutlet intValue] - 1: (int)[(NSMatrix *)staffLabelsWhereOutlet selectedTag] :sISStaffLabels];
#endif
    [self clearStaffLabels];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)addStaff:(id)sender
{
//    int sType = [newStaffTypeOutlet selectedTag];
    int sType = [newStaffView staffType];
    int where = (int)[newStaffWhereOutlet selectedTag];
    int cType = [newStaffClefOutlet intValue];	// Changed to Use clef View
    float sSize = 24.0;
    float lSize = [[self staffFont] pointSize];
    [SCOREVIEW undrawCursor];
    [formatter addNewStaff:sType :where :cType :sSize :lSize
                          :newStaffLabelsOutlet :(int)[staffLineDashOutlet selectedTag]];
    [self clearNewStaffLabels];
    [SCOREVIEW resetCursor];
    [[SCOREVIEW vABar] resetSize];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)insertStaff:(id)sender
{
    int sNum = [newStaffNumberOutlet intValue] - 1;   // THIS IS NOW THE GNUM...
    float sSize = 24.0;
    float lSize = [[self staffFont] pointSize];
    int sType = [newStaffView staffType];
    int where = (int)[newStaffWhereOutlet selectedTag];
    int cType = [newStaffClefOutlet intValue];
	
    [SCOREVIEW undrawCursor];
    [formatter insertNewStaff:sNum :sType :where :cType :sSize :lSize
                             :newStaffLabelsOutlet :(int)[staffLineDashOutlet selectedTag]];
    [self clearNewStaffLabels];
    [SCOREVIEW resetCursor];
    [[SCOREVIEW vABar] resetSize];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)setStaffClef:(id)sender
{
    [formatter setThisClef:(int)[sender selectedTag]];
}
/***************************/
- (IBAction)setThisStaffOnly:(id)sender
{
    [formatter setThisStaff:(int)[sender selectedTag]];
}
/***************************/
- (ImageView2 *)imageView
{
    return imageView;
}
/***************************/
- (IBAction)customizeScore:(id)sender
{
    [customPanel makeKeyAndOrderFront:self];
}
/***************************/
- (NSPanel *)customPanel
{
    return customPanel;
}
/***************************/
- (IBAction)setCustomSystem:(id)sender
{
    [customPanel orderOut:self];
    [setupControl readCustomData];
	[[setupControl miniPageViewOutlet] display];
}
/***************************/
- (void)clearStaffLabels
{
    [[sISStaffLabels cellAtRow:0 column:0] setStringValue:@""];
    [[sISStaffLabels cellAtRow:1 column:0] setStringValue:@""];
}
/***************************/
- (void)clearNewStaffLabels
{
    [[newStaffLabelsOutlet cellAtRow:0 column:0] setStringValue:@""];
    [[newStaffLabelsOutlet cellAtRow:1 column:0] setStringValue:@""];
}
/***************************/
- (IBAction)sISShowStaff:(id)sender
{
    [SCOREVIEW undrawCursor];
#ifdef NA_VERSION_2
    [formatter showStaff];
#else
    [formatter showStaff:(int)[showStaffWhereOutlet selectedTag] :[showStaffIDOutlet intValue]-1
        :(int)[showStaffBraceOutlet selectedTag] :(int)[showStaffBarlineOutlet selectedTag]];
#endif
    [self clearStaffLabels];
    [SCOREVIEW resetCursor];
    [[SCOREVIEW vABar] resetSize];
    [SCOREVIEW setCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
/****** CHANGE THIS ******/
- (IBAction)sISHideStaff:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter hideStaff:[(NSButton *)centreStaves2Outlet state]
        :(int)[hideStaffWhereOutlet selectedTag]
        :[hideStaffIDOutlet intValue]-1];
    [SCOREVIEW resetCursor];
    [SCOREVIEW setCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)sISSetBrace:(id)sender
{
    [formatter setBrace:(int)[sender selectedTag]];
}
/***************************/
- (IBAction)sISSetBarline:(id)sender
{
    [formatter setTheBarline:(int)[sender selectedTag]];
}
/***************************/
- (id)sISStaffLabels
{
    return sISStaffLabels;
}
/***************************/
- (id)voiceIDOutlet
{
    return voiceIDOutlet;
}
/***************************/
- (IBAction)doMeasureNumbers:(id)sender
{
	int firstM;
	firstM = [firstMeasureOutlet intValue];
    [[NSFontPanel sharedFontPanel] orderOut:self];
    [SCOREVIEW changeMeasureNumbers:[self measureNumberFont] 
                               :(int)[mNumBarlineOutlet selectedTag]
                               :(int)[mNumWhichOutlet selectedTag]
                               :(int)[mNumStyleOutlet selectedTag]
                               :[distanceOutlet intValue]
                               :[everyMOutlet intValue]
                               :aboveSystemOutlet
                               :firstM
                               :[mNumAbove1Outlet intValue] - 1
                               :[mNumAbove2Outlet intValue] - 1
                               :[horizontalOutlet intValue]
							   :(int)[mNumTypeOutlet selectedTag]];
    newFont = TEXT_FONT;
}
/***************************/
- (IBAction)setMNumAbove:(id)sender
{
    int mWhich = (int)[sender selectedTag];
    if ([(NSButton *)[(NSMatrix *)sender cellWithTag:mWhich] state]){
        switch(mWhich){
            case MNUM_ABOVE:
            case MNUMABOVE1:
            case MNUMABOVE2:
                [[aboveSystemOutlet cellAtRow:MNUM_ALL column:0] setState:NO]; break;
            case MNUM_ALL:
                [[aboveSystemOutlet cellAtRow:MNUM_ABOVE column:0] setState:NO];
                [[aboveSystemOutlet cellAtRow:MNUMABOVE1 column:0] setState:NO];
                [[aboveSystemOutlet cellAtRow:MNUMABOVE2 column:0] setState:NO]; break;
            case MNUM_BELOW:
                break;
        }
    }
    [mNumViewOutlet drawMNumber:self];
    [mNumView2Outlet drawMNumber:self];
}
/***************************/
- (IBAction)setMNumLocation:(id)sender
{
    [mNumViewOutlet drawMNumber:self];
    [mNumView2Outlet drawMNumber:self];
}
/***************************/
- (IBAction)setMNumType:(id)sender
{
    [mNumViewOutlet drawMNumber:self];
    [mNumView2Outlet drawMNumber:self];
}
/***************************/
- (IBAction)setMNumWhich:(id)sender
{
    [mNumViewOutlet drawMNumber:self];
    [mNumView2Outlet drawMNumber:self];
}
/***************************/
- (IBAction)setMNumStyle:(id)sender
{
    [mNumViewOutlet drawMNumber:self];
    [mNumView2Outlet drawMNumber:self];
}
/***************************/
- (NSFont *)measureNumberFont
{
    return [preferences measureNumberFont];
}
/***************************/
- (NSFont *)pageNumberFont
{
    return [preferences pageNumberFont];
}
/***************************/
- (NSFont *)staffFont
{
    return [preferences staffFont];
}
/***************************/
- (NSFont *)textFont
{
    return [preferences textFont];
}
/***************************/
- (NSFont *)lyricFont
{
    return [preferences lyricFont];
}
/***************************/
- (int)mNumStyle
{
    return (int)[mNumStyleOutlet selectedTag];
}
/***************************/
- (int)mNumType
{
    return (int)[mNumTypeOutlet selectedTag];
}
/***************************/
- (IBAction)setMNumOffset:(id)sender
{
//    mNumOffset = [sender intValue];
    [horizontalOutlet setIntValue:[sender intValue]];
    [mNumViewOutlet drawMNumber:self];
    [mNumView2Outlet drawMNumber:self];
}
/***************************/
- (IBAction)setMNumDistance:(id)sender
{
//    mNumDistance = [sender intValue];
    [distanceOutlet setIntValue:[sender intValue]];
    [mNumViewOutlet drawMNumber:self];
    [mNumView2Outlet drawMNumber:self];
}
/***************************/
- (int)horizontalOffset
{
    return  [horizontalOutlet intValue];
}
/***************************/
- (int)mNumLocation
{
    return (int)[mNumBarlineOutlet selectedTag];
}
/***************************/
- (int)mNumWhich
{
    return (int)[mNumWhichOutlet selectedTag];
}
/***************************/
- (id)distanceOutlet
{
    return distanceOutlet;
}
/***************************/
- (id)aboveSystemOutlet
{
    return aboveSystemOutlet;
}
/***************************/
- (IBAction)doIrrationalTimeSignature:(id)sender
{
    int num = [(TS2View *)tS2ViewOutlet numerator];
    int denom = [(TS2View *)tS2ViewOutlet denominator];
    int endM = [tS2ToMeasureOutlet intValue] - 1;
    int tsAdjust = (int)[tS2AdjustOutlet selectedTag];
    int thisM = (int)[tS2ThisMeasureOutlet selectedTag];
    BOOL rBeam = [tS2BeamOutlet state];
    [SCOREVIEW undrawCursor];
    [formatter changeTimeSignatureIrrational:thisM :num :denom :num :denom :endM :tsAdjust :rBeam];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];	
    [changeSpine2Outlet setIntValue:0];
}

/***************************/
- (IBAction)doTimeSignature:(id)sender
{
    int num = [tSViewOutlet numerator];
    int denom = [tSViewOutlet denominator];
    int endM = [tSToMeasureOutlet intValue] - 1;
    int tsAdjust = (int)[tSAdjustOutlet selectedTag];
    int thisM = (int)[tSThisMeasureOutlet selectedTag];
    BOOL rBeam = [(NSButton *)tSBeamOutlet state];
    [SCOREVIEW undrawCursor];
    [formatter changeTimeSignature:thisM :num :denom :num :denom :endM :tsAdjust :rBeam];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];	
    [changeSpineOutlet setIntValue:0];
}
/***************************/
- (IBAction)doMTimeSignature:(id)sender
{
    int numBeats = 32;
    int typeBeats = 32;
    int num = [mtsViewOutlet numerator];	// encoded value - pass it on for TS
    int denom = [mtsViewOutlet denominator];	// encoded value - pass it on for TS
    int endM = [tSToMeasureOutlet intValue] - 1;   /// ALTERED IN 1.990 to use only one set of settings
    int tsAdjust = (int)[tSAdjustOutlet selectedTag];
    int thisM = (int)[tSThisMeasureOutlet selectedTag];
    BOOL rBeam = [(NSButton *)tSBeamOutlet state];
    numBeats = meterFromCode(num,denom);
    if (numBeats % 8 == 0) { numBeats /= 8; typeBeats /= 8; }
    else if (numBeats % 4 == 0) { numBeats /= 4; typeBeats /= 4; }
    else if (numBeats % 2 == 0) { numBeats /= 2; typeBeats /= 2; }
    [SCOREVIEW undrawCursor];
    [formatter changeTimeSignature:thisM :numBeats :typeBeats :num :denom :endM :tsAdjust :rBeam];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [changeSpineMOutlet setIntValue:0];
}
/***************************/
- (BOOL)spineOnly // YES if any are set (always temp anyway)
{
    return ([changeSpineOutlet intValue] || [changeSpineMOutlet intValue] || [changeSpine2Outlet intValue]);
}
/***************************/
- (IBAction)cut:(id)sender
{
    activity = COPYING;
    [editor doCut];
    activity = NULL_ACTIVITY;
}
/***************************/
- (IBAction)copy:(id)sender
{
    activity = COPYING;
    [editor doCopy];
    activity = NULL_ACTIVITY;
}
/***************************/
- (IBAction)copyAll:(id)sender
{
    activity = COPYING;
    [editor doCopyAll];
    activity = NULL_ACTIVITY;
}
/***************************/
- (IBAction)delete:(id)sender
{
    activity = COPYING;
    [editor doDelete];
    activity = NULL_ACTIVITY;
}
/***************************/
- (IBAction)insert:(id)sender
{
    activity = PASTING;
    [editor doInsertion];
    activity = NULL_ACTIVITY;
}
/***************************/
- (IBAction)paste:(id)sender
{
    activity = PASTING;
    [editor doPaste];
     activity = NULL_ACTIVITY;
}
/***************************/
- (IBAction)pasteExact:(id)sender
{
    activity = EXACT_PASTING;
    [editor doPasteExact];
    activity = NULL_ACTIVITY;
}
/***************************/
- (IBAction)pasteOver:(id)sender
{
    activity = PASTING;
    [editor doPasteOver];
    activity = NULL_ACTIVITY;
}
/***************************/
- (IBAction)pasteAndSelect:(id)sender
{
    activity = PASTING;
    [editor doPasteAndSelect];
    activity = NULL_ACTIVITY;
}
/***************************/
- (IBAction)toTop:(id)sender
{
    [playFromOutlet setIntValue:1];

    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (int)playStart
{
	int max;
	int mNum =[playFromOutlet intValue] - 1;
	if (SCOREVIEW) {
		max = (int)[[SCOREVIEW mInfoList] count] - 1;
		if (mNum <= max) return mNum;
		else return max;
	}
	return 0;
}   
/***************************/
- (id)playMenu
{
    return playMenu;
}
/***************************/
- (IBAction)changeKeySig:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter newKeySig:(int)[keySigStaffOutlet selectedTag]
                        :(int)[keySigMeasureOutlet selectedTag] :[kSViewOutlet keySig]];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)showKeySig:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter showCurrentKeySig];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)hideKeySig:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter hideCurrentKeySig];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)hideKeySigOneStaff:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter hideKeySigThisStaff];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)blJoinAbove:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter barlineWithAbove:(int)[blWhereOutlet selectedTag]];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)blBreakAbove:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter breakWithAbove:(int)[blWhereOutlet selectedTag]];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)doBarline:(id)sender
{
    int tag = (int)[sender selectedTag];
    if ([(NSButton *)changeThisBarlineOutlet state]) {
        [self setThisBarline:tag];
    }
    else { 
        [SCOREVIEW undrawCursor];
        [formatter changeBarline:tag
                            :(int)[blFormatOutlet selectedTag] :(int)[blWhereOutlet selectedTag]];
        [SCOREVIEW drawCursor];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
}
/***************************/
#ifdef NA_VERSION_3
- (void)setBarlineWith:(int)type
{
   [SCOREVIEW undrawCursor];
   if ([(NSButton *)changeThisBarlineOutlet state]) {
		[self setThisBarline:type];
    }
    else { 
        [SCOREVIEW undrawCursor];
        [formatter changeBarline:type
                            :(int)[blFormatOutlet selectedTag] :(int)[blWhereOutlet selectedTag]];
        [SCOREVIEW drawCursor];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
     	[SCOREVIEW drawCursor];
	}
}
#endif
/***************************/
- (IBAction)hideShowBarline:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter hideBarline];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (void)setThisBarline:(int)type
{
    [SCOREVIEW undrawCursor];
    [formatter setSingleBarline:type :(int)[blWhereOutlet selectedTag]];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)toggleMensur:(id)sender
{
    int mNum = [SCOREVIEW cMeasure];
    [SCOREVIEW undrawCursor];
    [[SCOREVIEW spineFromMeasure:mNum] toggleMensurBL];
    [[SCOREVIEW findSystemFromMeasure:mNum] updateSystem];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)toggleTick:(id)sender
{
    int mNum = [SCOREVIEW cMeasure];
    [SCOREVIEW undrawCursor];
    [[SCOREVIEW spineFromMeasure:mNum] toggleTickBL];
    [[SCOREVIEW findSystemFromMeasure:mNum] updateSystem];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (void)loadMidiSetupPanel
{
	if (!midiSetupPanel) {
		[[NSBundle mainBundle] loadNibNamed:@"MidiSetup" owner:self topLevelObjects:nil];
//        if (midiRecorderObjects) [midiRecorderObjects retain];
		[midiSetupPanel setFrameAutosaveName:@"MidiSetupPanel"];
		[midiSetupPanel setDelegate:self];
	#ifdef NA_VERSION_3
		[[NSBundle mainBundle] loadNibNamed:@"MidiPorts" owner:self topLevelObjects:nil];
 //       if (midiPortsObjects) [midiPortsObjects retain];
		[midiPortsPanel setDelegate:self];
	#endif
	}
}	
/***************************/
- (IBAction)showMidiSetupPanel:(id)sender
{
	ScoreView *score = [self scoreView];
	if (score) {
		[score showTracks:sender];		
	}
}
/***************************/
- (IBAction)showPercussionMapPanel:(id)sender
{
    if (midiSetupPanel == nil) [self loadMidiSetupPanel];
    if ([midiSetupPanel isVisible]) {
		[midiSetupPanel orderOut:self];
	}
	else {
		[midiSetupPanel orderFront:self];
	}
}
/***************************/
- (IBAction)showCopyTypesPanel:(id)sender
{
    if (copyTypesPanel == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"CopyTypes" owner:self topLevelObjects:nil];
//        if (copyTypesObjects) [copyTypesObjects retain];
        [copyTypesPanel setFrameAutosaveName:@"CopyTypesPanel"];
        [copyTypesPanel setDelegate:self];
    }
    if ([copyTypesPanel isVisible]) {
		[copyTypesPanel orderOut:self];
        [[tbpAll cellWithTag:COPY_TYPES_PANEL] setIntValue:0];
	}
    else {
		[copyTypesPanel orderFront:self];
        [[tbpAll cellWithTag:COPY_TYPES_PANEL] setIntValue:1];
	}
}
/***************************/
- (IBAction)showQListPanel:(id)sender
{
    if (qlistPanel == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"QList" owner:self topLevelObjects:nil];
//        if (qListObjects) [qListObjects retain];
        [qlistPanel setFrameAutosaveName:@"QListPanel"];
        [qlistPanel setDelegate:self];
    }
    if ([qlistPanel isVisible]) [qlistPanel orderOut:self];
	else [qlistPanel orderFront:self];
}
/***************************/
- (IBAction)showControlPanel:(id)sender
{
    if ([controlPanel isVisible]) [controlPanel orderOut:self];
	else [controlPanel orderFront:self];
//#ifdef NA_VERSION_3
//	if ([editPanel isVisible]) [editPanel orderOut:self];
//	else [editPanel orderFront:self];
//#endif
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/****************************/
/*      SAVE ROUTINES       */
/***************************/
/*
 * Directory where NoteAbility is currently "working." -- REMOVED
 */
/***************************/
- (NSURL *)currentDirectory
{
    if ([self scoreView]) {
        scoreFilePath = [[self scoreView] scoreName];
        NSString *path = [scoreFilePath stringByDeletingLastPathComponent];
        if ([self canWriteToPath:path]) {
            return [NSURL fileURLWithPath:[path stringByStandardizingPath]];
        }
    }
    return [NSURL fileURLWithPath:[[[preferences directoryOutlet] stringValue] stringByStandardizingPath]];
}
/***************************/
- (IBAction)saveToDocument:(id)sender
{
    ScoreView *theScore = SCOREVIEW;
    if ([theScore isKindOfClass:[ScoreView class]]) {
        activity = SAVING_FILE;
        NSSavePanel *saveReq = [NSSavePanel savePanel];
        [saveReq setDirectoryURL:[self currentDirectory]];
        [saveReq setTitle:@"NoteAbility Save"];
        [saveReq setAccessoryView:saveAccessory];
        
 //       [self setFileType:saveReq :(int)[fileTypeOutlet selectedTag]];
        [saveReq setNameFieldStringValue:[[[theScore scoreName] lastPathComponent] stringByDeletingPathExtension]];
        NSInteger result = [saveReq runModal];
        if (result == NSModalResponseOK) {
            if ([self canWriteToPath:[[saveReq URL] path]]) {
                scoreFilePath = [[saveReq URL] path];
                    switch ([fileTypeOutlet selectedTag]) {
                        case NOTEABILITY_TYPE:
                            [saveReq setAllowedFileTypes:[NSArray arrayWithObject:@"na"]];
                            [self saveNoteAbility:theScore];
                            [[NSDocumentController sharedDocumentController] noteNewRecentDocumentURL:[NSURL fileURLWithPath:scoreFilePath]];
                             break;
                       case STANDARD_MIDI_TYPE:
                            [saveReq setAllowedFileTypes:[NSArray arrayWithObject:@"mid"]];
                            [self saveAsMidiFile:sender]; break;
                        case NEXT_SCORE_TYPE:
                            [saveReq setAllowedFileTypes:[NSArray arrayWithObject:@"score"]];
                           [self saveAsScoreFile:sender]; break;
                        case NOTEWRITER_TYPE:
                            [saveReq setAllowedFileTypes:[NSArray arrayWithObject:@"nwr"]];
                            [self saveAsNoteWriterFile:sender]; break;
                        case MAX_QLIST_TYPE:
                            [saveReq setAllowedFileTypes:[NSArray arrayWithObject:@"maxpat"]];
                          [self saveAsMaxQListFile:sender]; break;
                        case MAX_EXPLODE_TYPE:
                            [saveReq setAllowedFileTypes:[NSArray arrayWithObject:@"maxpat"]];
                          [self saveAsMaxExplodeFile:sender]; break;
                        case GUIDO_TYPE:
                            [saveReq setAllowedFileTypes:[NSArray arrayWithObject:@"gmn"]];
                           [self saveAsGuidoFile:sender]; break;
                        case CSOUND_TYPE:
                            [saveReq setAllowedFileTypes:[NSArray arrayWithObject:@"sco"]];
                            [self saveAsCsoundFile:sender]; break;
                        case PDF_TYPE:
                            [saveReq setAllowedFileTypes:[NSArray arrayWithObject:@"pdf"]];
                            [self saveAsPDFFile:sender]; break;
                        case TIFF_TYPE:
                            [saveReq setAllowedFileTypes:[NSArray arrayWithObject:@"tiff"]];
                           [self saveAsTIFFFile:sender]; break;
                        case EPS_TYPE:
                            [saveReq setAllowedFileTypes:[NSArray arrayWithObject:@"eps"]];
                            [self saveAsEPSFile:sender]; break;
                        case ANTESCOFO_TYPE:
                            [saveReq setAllowedFileTypes:[NSArray arrayWithObject:@"txt"]];
                            [self saveAsAntescofoFile:sender]; break;
                        case OM_TYPE:
                            [saveReq setAllowedFileTypes:[NSArray arrayWithObject:@"om"]];
                            [self saveAsOMFile:sender]; break;
                        case XML_TYPE:
                            [saveReq setAllowedFileTypes:[NSArray arrayWithObject:@"xml"]];
                            [self saveXMLFile:sender]; break;
                        case IPAD_TYPE:
                            [saveReq setAllowedFileTypes:[NSArray arrayWithObject:@"nap"]];
                           [self saveNoteAbilityIPad:theScore];
                            [[NSDocumentController sharedDocumentController] noteNewRecentDocumentURL:[NSURL fileURLWithPath:scoreFilePath]];
                            break;
                       default: break;
                }
            }
            else {
                NSAlert *alert = [[NSAlert alloc] init];
                [alert setMessageText:@""];
                [alert setInformativeText:NOWRITE_STRING];
                [alert addButtonWithTitle:OK_STRING];
                [alert setAlertStyle:NSAlertStyleWarning];
                NSModalResponse returnCode = [alert runModal];
                if (returnCode == NSAlertFirstButtonReturn) {}
            }
        }
        else {
            [saveReq close];
        }
    }
    activity = NULL_ACTIVITY;
}

/****************************************/
- (void)saveAsMidiFile:(id)sender
{
    KHScore *theScore;
    if (!runAsDemo) {
        activity = SAVING_FILE;
        if (SCOREVIEW != nil) {
            theScore = [SCOREVIEW generateScore];
            [theScore writeMidifile:scoreFilePath];
		}
        activity = NULL_ACTIVITY;
    }
    else [self demoAlert];
}
/****************************************/
- (void)saveAsMidiFile2:(id)sender
{
}
/****************************************/
- (void)saveAsGuidoFile:(id)sender
{
    NSFileManager *fManager;
    int gLevel = [self guidoLevel];
	ScoreView *theScore = SCOREVIEW;
    NSDictionary *guidoAttributes = [[NSDictionary alloc] initWithObjectsAndKeys:
       [NSNumber numberWithInt:0x3f3f3f3f], NSFileHFSCreatorCode,
       [NSNumber numberWithInt:'TEXT'], NSFileHFSTypeCode, nil];
    if (!runAsDemo) {
        activity = SAVING_FILE;
        if (theScore != nil) {
            gString = [NSMutableString stringWithCapacity:4096];
            [gString appendFormat:@"%@ %d\n", @"%% GMN Converted from NoteAbilityPro File Version ", [theScore version]];
            if (gLevel == GUIDO_NOTESONLY) 
                [gString appendFormat:@"%@\n", @"%% Basic Guido - Notes and Rests Only"];
            else if (gLevel == GUIDO_BASIC) {
                [gString appendFormat:@"%@\n", @"%% Basic Guido"];
                if ([self shouldIncludeGraphics])
                    [gString appendFormat:@"%@\n", @"%% Graphics Voice Included..."];                
                else
                   [gString appendFormat:@"%@\n", @"%% Graphics Voice Excluded..."];                
            }
            else if (gLevel == GUIDO_ADVANCED) {
                [gString appendFormat:@"%@\n", @"%% Advanced Guido"];
                if ([self shouldIncludeGraphics])
                    [gString appendFormat:@"%@\n", @"%% Graphics Voice Included..."];                
                else
                   [gString appendFormat:@"%@\n", @"%% Graphics Voice Excluded..."];                
            }
            [converter convertToGuido:gString];
            [gString writeToFile:scoreFilePath atomically:YES encoding:NSUTF8StringEncoding error:NULL];
             fManager = [NSFileManager defaultManager];
             [fManager setAttributes:guidoAttributes ofItemAtPath:scoreFilePath error:NULL];

        }
        activity = NULL_ACTIVITY;
    }
    else [self demoAlert];
}
/****************************************/
- (void)saveXMLFile:(id)sender
{
	ScoreView *score = SCOREVIEW;
    if (score) {
        activity = SAVING_FILE;
        gString = [NSMutableString stringWithCapacity:4096];
        [xmlConverter writeXMLUsingScore:score into:gString];
        [gString writeToFile:scoreFilePath atomically:YES encoding:NSUTF8StringEncoding error:NULL];
    }
    activity = NULL_ACTIVITY;
}
/****************************************/
- (void)saveAsCsoundFile:(id)sender
{
    if (!runAsDemo) {
        activity = SAVING_FILE;
        if (SCOREVIEW != nil) {
            gString = [NSMutableString stringWithCapacity:4096];
            [csoundConverter parseScore:SCOREVIEW];
            [gString writeToFile:scoreFilePath atomically:YES encoding:NSUTF8StringEncoding error:NULL];
        }
        activity = NULL_ACTIVITY;
    }
    else [self demoAlert];
}
/****************************************/
- (void)saveAsScoreFile:(id)sender
{
    NSLog(@" NO LONGER SUPPORTED");
}
/****************************************/
- (void)saveAsNoteWriterFile:(id)sender
{
    NSFileManager *fManager;
    NSDictionary *nwrAttributes = [[NSDictionary alloc] initWithObjectsAndKeys:
       [NSNumber numberWithInt:'MUSS'], NSFileHFSCreatorCode,
       [NSNumber numberWithInt:'MUSF'], NSFileHFSTypeCode, nil];
    if (!runAsDemo) {
        activity = SAVING_FILE;
        if (SCOREVIEW) {
            NSMutableData *aStream = [NSMutableData dataWithCapacity:4096];
            [converter convertToNoteWriter:aStream];
            [aStream writeToFile:scoreFilePath atomically:YES];
            fManager = [NSFileManager defaultManager];
            [fManager setAttributes:nwrAttributes ofItemAtPath:scoreFilePath error:NULL];
        }
        activity = NULL_ACTIVITY;
    }
    else [self demoAlert];
}
/****************************************/
- (void)saveAsAntescofoFile:(id)sender
{
        activity = SAVING_FILE;
        if (SCOREVIEW) {
            NSMutableString *aString = [NSMutableString stringWithCapacity:4096];
            [antescofoConverter parseScore:SCOREVIEW :aString];
            [aString writeToFile:scoreFilePath atomically:YES encoding:NSUTF8StringEncoding error:NULL];
        }
        activity = NULL_ACTIVITY;
}
/****************************************/
/****************************************/
- (void)linkAntescofo
{
    NSArray *antescofoTypes = [NSArray arrayWithObjects:@"txt", nil];
	if ([SCOREVIEW isKindOfClass:[ScoreView class]]) {
		activity = SAVING_FILE;
		NSSavePanel *saveReq = [NSSavePanel savePanel];
        [saveReq setDirectoryURL:[self currentDirectory]];
		[saveReq setTitle:@"Save Antescofo File"];
		[saveReq setAccessoryView:nil];
		[saveReq setAllowedFileTypes:antescofoTypes];
        NSInteger result = [saveReq runModal];
        if (result == NSModalResponseOK) {
            scoreFilePath = [[saveReq URL] path];
		}
		activity = NULL_ACTIVITY;
	}
}
/****************************************/
- (void)saveAntescofoFirst
{
    NSArray *antescofoTypes = [NSArray arrayWithObjects:@"txt", nil];
    if ([SCOREVIEW isKindOfClass:[ScoreView class]]) {
        activity = SAVING_FILE;
        NSSavePanel *saveReq = [NSSavePanel savePanel];
        [saveReq setTitle:@"Save Antescofo File"];
        [saveReq setAccessoryView:nil];
        [saveReq setAllowedFileTypes:antescofoTypes];
        NSInteger result = [saveReq runModal];
        if (result == NSModalResponseOK) {
            scoreFilePath = [[saveReq URL] path];
            [self remoteAntescofoSave:scoreFilePath];
        }
        activity = NULL_ACTIVITY;
    }
}
/****************************************/
- (void)remoteAntescofoSave:(NSString *)path
{
    if (!runAsDemo) {
        activity = SAVING_FILE;
		if ([SCOREVIEW isKindOfClass:[ScoreView class]]) {
            NSMutableString *aString = [NSMutableString stringWithCapacity:4096];
            [antescofoConverter parseScore:SCOREVIEW :aString];
            [aString writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:NULL];
        }
        activity = NULL_ACTIVITY;
    }
    else [self demoAlert];
}
/****************************************/
- (NSString *)getScoreFilePath 
{
	return scoreFilePath;
}
/****************************************/
- (void)saveAsOMFile:(id)sender
{
    activity = SAVING_FILE;
    if (SCOREVIEW) {
        gString = [NSMutableString stringWithCapacity:4096];
        [converter convertToOM:gString withScore:SCOREVIEW];
        [gString writeToFile:scoreFilePath atomically:YES encoding:NSUTF8StringEncoding error:NULL];		
     }
    activity = NULL_ACTIVITY;
}
/****************************************/
- (void)saveAsMaxQListFile:(id)sender
{
    NSFileManager *fManager;
    NSDictionary *maxAttributes = [[NSDictionary alloc] initWithObjectsAndKeys:
       [NSNumber numberWithInt:'max2'], NSFileHFSCreatorCode,
       [NSNumber numberWithInt:'TEXT'], NSFileHFSTypeCode, nil];
    if (!runAsDemo) {
        activity = SAVING_FILE;
        if (SCOREVIEW) {
            gString = [NSMutableString stringWithCapacity:4096];
            [converter convertToQList:gString];
            [gString writeToFile:scoreFilePath atomically:YES encoding:NSUTF8StringEncoding error:NULL];		
			fManager = [NSFileManager defaultManager];
            [fManager setAttributes:maxAttributes ofItemAtPath:scoreFilePath error:NULL];
        }
        activity = NULL_ACTIVITY;
    }
    else [self demoAlert];
}
/****************************************/
- (void)saveAsMaxExplodeFile:(id)sender
{
    NSFileManager *fManager;
    NSDictionary *maxAttributes = [[NSDictionary alloc] initWithObjectsAndKeys:
       [NSNumber numberWithInt:'max2'], NSFileHFSCreatorCode,
       [NSNumber numberWithInt:'TEXT'], NSFileHFSTypeCode, nil];
    if (!runAsDemo) {
        activity = SAVING_FILE;
        if (SCOREVIEW) {
            gString = [NSMutableString stringWithCapacity:4096];
            [converter convertToExplode:gString];
            [gString writeToFile:scoreFilePath atomically:YES encoding:NSUTF8StringEncoding error:NULL];		
			fManager = [NSFileManager defaultManager];
            [fManager setAttributes:maxAttributes ofItemAtPath:scoreFilePath error:NULL];
        }
        activity = NULL_ACTIVITY;
    }
    else [self demoAlert];
}
/****************************************/
- (void)saveAsPDFFile:(id)sender
{
    NSData *data;
	ScoreView *score = SCOREVIEW;
    if (!runAsDemo) {
        activity = SAVING_FILE;
        if (score) {
			[self setupPrintCanvasWith:score];
			NSRect eRect = [score docRect];
			if (printCanvas) {
				data = [editor newCopyPDFInside:eRect with:printCanvas];
            	[data writeToFile:scoreFilePath atomically:YES];
				[self clearPrintCanvas];
			}
        }
        activity = NULL_ACTIVITY;
    }
    else [self demoAlert];
}
/****************************************/
/****************************************/
- (void)saveSelectionAsPDF:(id)sender
{
	NSString *path; 
	ScoreView *score = SCOREVIEW;
    NSArray *pdfTypes = [NSArray arrayWithObjects:@"pdf", nil];
    if (!runAsDemo) {
        if ([score isKindOfClass:[ScoreView class]]) {        
            activity = SAVING_FILE;
            NSSavePanel *saveReq = [NSSavePanel savePanel];
            [saveReq setDirectoryURL:[self currentDirectory]];
 			path = [NSString stringWithString:[score scoreName]];
            [saveReq setTitle:@"Save Selection as PDF"];
            [saveReq setAccessoryView:nil];
            [saveReq setAllowedFileTypes:pdfTypes];            
            [saveReq setDirectoryURL:[NSURL fileURLWithPath:[path stringByDeletingLastPathComponent]]];
            [saveReq setNameFieldStringValue:[[path lastPathComponent] stringByDeletingPathExtension]];
            activity = NULL_ACTIVITY;
            [saveReq beginSheetModalForWindow:[score window] completionHandler:^(NSInteger result) {
                if (result == NSModalResponseOK) {
                    if ([self canWriteToPath:[[saveReq URL] path]]) {
                        NSString *newPath = [[saveReq URL] path];
                        [self setupPrintCanvasWith:score];
                        NSRect eRect = [[score pageView] editRect];
                        if (self->printCanvas) {
                            NSData *data = [self->editor newCopyPDFInside:eRect with:self->printCanvas];
                            if (data) {
                                [data writeToFile:newPath atomically:YES];
                            }
                            [self clearPrintCanvas];	
                        }
                    }
                    else {
                        NSAlert *alert = [[NSAlert alloc] init];
                        [alert setMessageText:@""];
                        [alert setInformativeText:NOWRITE_STRING];
                        [alert addButtonWithTitle:OK_STRING];
                        [alert setAlertStyle:NSAlertStyleWarning];
                        NSModalResponse returnCode = [alert runModal];
                        if (returnCode == NSAlertFirstButtonReturn) {}
                    }
                }
                else {
                    [saveReq close];
                }
            }];
            activity = NULL_ACTIVITY;
        }
    }
    else [self demoAlert];
}
/****************************************/
void createResourceFork(NSString * aPath, NSData *pictData)
{
/*	NDResourceFork		* theResourceFork;
	ResType			resType = 'PICT';
	unsigned int	resID = PICT_PREVIEW_ID;	
	if( ![[NSFileManager defaultManager] fileExistsAtPath:aPath] )
		[[NSFileManager defaultManager] createFileAtPath:aPath contents:nil attributes:nil];	
	theResourceFork = [NDResourceFork resourceForkForWritingAtPath:aPath];
	[theResourceFork addPictData:pictData type:resType Id:resID];
 */
}
/****************************************/
/****************************************/
- (void)saveSelectionAsEPS:(id)sender
{
 	ScoreView *score = SCOREVIEW;
	NSString *path; 
    NSArray *epsTypes = [NSArray arrayWithObjects:@"eps", nil];
    if (!runAsDemo) {
        if ([score isKindOfClass:[ScoreView class]]) {        
            activity = SAVING_FILE;
            NSSavePanel *saveReq = [NSSavePanel savePanel];
            [saveReq setDirectoryURL:[self currentDirectory]];
			path = [NSString stringWithString:[score scoreName]];
            [saveReq setTitle:@"Save Selection as EPS"];
            [saveReq setAccessoryView:nil];
            [saveReq setAllowedFileTypes:epsTypes];
            [saveReq setDirectoryURL:[NSURL fileURLWithPath:[path stringByDeletingLastPathComponent]]];
            [saveReq setNameFieldStringValue:[[path lastPathComponent] stringByDeletingPathExtension]];
            activity = NULL_ACTIVITY;
            [saveReq beginSheetModalForWindow:[score window] completionHandler:^(NSInteger result) {
                if (result == NSModalResponseOK) {
                    if ([self canWriteToPath:[[saveReq URL] path]]) {
                        NSString *newPath = [[saveReq URL] path];
                        [self setupPrintCanvasWith:score];
                        NSRect eRect = [[score pageView] editRect];
                        if (self->printCanvas) {
                            NSData *data = [self->editor newCopyEPSInside:eRect with:self->printCanvas];
                            if (data) {
                                [data writeToFile:newPath atomically:YES];
                            }
                            [self clearPrintCanvas];
                        }
                    }
                    else {
                        NSAlert *alert = [[NSAlert alloc] init];
                        [alert setMessageText:@""];
                        [alert setInformativeText:NOWRITE_STRING];
                        [alert addButtonWithTitle:OK_STRING];
                        [alert setAlertStyle:NSAlertStyleWarning];
                        NSModalResponse returnCode = [alert runModal];
                        if (returnCode == NSAlertFirstButtonReturn) {}
                    }
                }
                else {
                    [saveReq close];
                }
            }];
            activity = NULL_ACTIVITY;
        }
    }
    else [self demoAlert];
}
/****************************************/
/****************************************/
/****************************************/
- (NSData *)pictDataForImage:(NSData *)imageData
{
    return nil;
}
/****************************************/
/****************************************/
- (void)saveAsEPSFile:(id)sender
{
    NSData *data;
	ScoreView *score = SCOREVIEW;
    if (!runAsDemo) {
        activity = SAVING_FILE;
        if (score) {
			[self setupPrintCanvasWith:score];
			NSRect eRect = [score docRect];
			if (printCanvas) {
				data = [editor newCopyEPSInside:eRect with:printCanvas];
            	[data writeToFile:scoreFilePath atomically:NO];
				[self clearPrintCanvas];
			}
		}
        activity = NULL_ACTIVITY;
    }
    else [self demoAlert];
}
/****************************************/
- (void)saveAsTIFFFile:(id)sender
{
    NSData *data;
    if (!runAsDemo) {
		activity = SAVING_AS_GRAPHICS;
        if (SCOREVIEW) {
            data = [editor copyTIFFInside:[[SCOREVIEW pageView] bounds]];
            [data writeToFile:scoreFilePath atomically:YES];		
        }
        activity = NULL_ACTIVITY;
    }
    else [self demoAlert];
}
/****************************************/
- (IBAction)importFromIPad:(id)sender
{
	ScoreView *newScore;
    NSArray *nAFileTypes = [[NSArray alloc] initWithObjects:@"nap", nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
    [openReq setDirectoryURL:[self currentDirectory]];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setAllowedFileTypes:nAFileTypes];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
        scoreFilePath = [[[openReq URLs] objectAtIndex:0] path];
		activity = OPENING_FILE;
		importFromIPad = YES;
        
 //               NSURL *url = [NSURL fileURLWithPath:scoreFilePath];
 //               NSData *data = [NSData dataWithContentsOfURL:url];
 //               newScore = [NSKeyedUnarchiver unarchivedObjectOfClass:[ScoreView class] fromData:data error:nil];

       newScore = [NSKeyedUnarchiver unarchiveObjectWithFile:scoreFilePath];
        
		if (newScore) {
			[newScore copyTitle:scoreFilePath];
			[newScore initializeNewDocument:self];
			[newScore prepareForDisplay:self];
			docNumber++;
			docTopLeft.x += windowOffset;
			docTopLeft.y -= windowOffset;
			windowOffset = -windowOffset;
			[[NSDocumentController sharedDocumentController] noteNewRecentDocumentURL:[NSURL fileURLWithPath:scoreFilePath]];
			[[newScore window] makeKeyAndOrderFront:self];
			[[newScore window] makeFirstResponder:newScore];
			[newScore loadSoundFont];

			[newScore localTransferTempoData];  // load it from the file...
			[newScore localTransferPerformanceData];  // load it from the file...
			[newScore localTransferMidiSettings];  // load it from the file...			
            [newScore setScoreButtons];
			[newScore calcScoreDurations];
		}
		activity = NULL_ACTIVITY;
		importFromIPad = NO;
	}
}
/****************************************/
- (BOOL)readNAPFile:(NSString *)path
{
	activity = OPENING_FILE;
	importFromIPad = YES;
	BOOL success = NO;
	ScoreView *newScore = [NSKeyedUnarchiver unarchiveObjectWithFile:path];
	if (newScore) {
		[newScore copyTitle:path];
		[newScore initializeNewDocument:self];
		[newScore prepareForDisplay:self];
		docNumber++;
		docTopLeft.x += windowOffset;
		docTopLeft.y -= windowOffset;
		windowOffset = -windowOffset;
		[[NSDocumentController sharedDocumentController] noteNewRecentDocumentURL:[NSURL fileURLWithPath:path]];
		[[newScore window] makeKeyAndOrderFront:self];
		[[newScore window] makeFirstResponder:newScore];
		[newScore loadSoundFont];
		[newScore localTransferTempoData];  // load it from the file...
		[newScore localTransferPerformanceData];  // load it from the file...
		[newScore localTransferMidiSettings];  // load it from the file...			
		[newScore setScoreButtons];
		[newScore calcScoreDurations];
		[newScore setCursor];
        success = YES;
	}
	activity = NULL_ACTIVITY;
	importFromIPad = NO;
	return success;
}
/****************************************/
- (IBAction)exportForIPad:(id)sender
{
	ScoreView *whichScore = SCOREVIEW;
    NSArray *nAFileTypes = [[NSArray alloc] initWithObjects:@"nap", nil];
    if (!runAsDemo) {
		if ([whichScore isKindOfClass:[ScoreView class]]) {
			activity = EXPORTING_IPAD;
            NSSavePanel *saveReq = [NSSavePanel savePanel];
            [saveReq setDirectoryURL:[self currentDirectory]];
			[saveReq setTitle:@"NoteAbility Save For IPad"];
			[saveReq setAllowedFileTypes:nAFileTypes];
            NSInteger result = [saveReq runModal];
            if (result == NSModalResponseOK) {
 				if ([self canWriteToPath:[[saveReq URL] path]]) {
                    scoreFilePath = [[saveReq URL] path];
					result = [NSKeyedArchiver archiveRootObject:whichScore toFile:scoreFilePath];
					[whichScore copyTitle:scoreFilePath];
					[whichScore setTitle];
                    
                    [self generateCustomIcon:whichScore :scoreFilePath :NAP_FILE];
					activity = NULL_ACTIVITY;
				}
			}
		}
	}
	else [self demoAlert];
}
/****************************************/
- (void)generateCustomIcon:(ScoreView *)whichScore :(NSString *)path :(int)whichFile
{
    NSWorkspace *ws = [NSWorkspace sharedWorkspace];
    NSSize imageSize = NSMakeSize(128.0, 128.0);
    NSImage *test = [[NSImage alloc] initWithSize:imageSize];
    NSData *data;
    
    if (@available(macOS 14.0, *)) {
        NSRect visRect = [whichScore documentVisibleRect];
        
        [self setupPrintCanvasWith:whichScore];
        NSRect eRect = [[whichScore pageView] bounds];
        if (eRect.size.width > eRect.size.height) {
            float diff = eRect.size.width - eRect.size.height;
            eRect.origin.y -= diff / 2.0;
            eRect.size.height = eRect.size.width;
        }
        else {
            float diff = eRect.size.height - eRect.size.width;
            eRect.origin.x -= diff / 2.0;
            eRect.size.width = eRect.size.height;
        }
        
        if (printCanvas) {
            data = [editor newCopyPDFInsideWithGraphic:eRect with:printCanvas fileType:whichFile];
            if (data) {
                NSPDFImageRep *rep = [NSPDFImageRep imageRepWithData:data];
                [test addRepresentation:rep];
            }
            [self clearPrintCanvas];
            [ws setIcon:test forFile:path options:NSExcludeQuickDrawElementsIconCreationOption];
        }
        [[whichScore documentView] scrollRectToVisible:visRect];
    } else {
        // Fallback on earlier versions
    }
}

/****************************************/
- (void)saveNoteAbility:(ScoreView *)whichScore
{
	int result;
    if ([whichScore isKindOfClass:[ScoreView class]]) {
        if (!runAsDemo) {
            activity = SAVING_FILE;
            result = [NSArchiver archiveRootObject:whichScore toFile:scoreFilePath];
            [whichScore copyTitle:scoreFilePath];
            [whichScore setTitle];
            [self generateCustomIcon:whichScore :scoreFilePath :NA_FILE];
            activity = NULL_ACTIVITY;
        }
        else [self demoAlert];
    }
}
/****************************************/
- (void)saveNoteAbilityIPad:(ScoreView *)whichScore
{
	int result;
    if ([SCOREVIEW isKindOfClass:[ScoreView class]]) {
        if (!runAsDemo) {
            activity = EXPORTING_IPAD;
            result = [NSKeyedArchiver archiveRootObject:whichScore toFile:scoreFilePath];
            [whichScore copyTitle:scoreFilePath];
            [whichScore setTitle];            
            [self generateCustomIcon:whichScore :scoreFilePath :NAP_FILE];
            activity = NULL_ACTIVITY;
         }
        else [self demoAlert];
    }
}

/****************************************/
- (BOOL)modalSaveThisDocument:(id)theScore
{
    NSArray *nAFileTypes = [[NSArray alloc] initWithObjects:@"na", nil];
    if ([theScore isKindOfClass:[ScoreView class]]) {
        if (!runAsDemo) {
            if ([theScore hasPath]) {
				if ([self canWriteToPath:[theScore scoreName]]) {
					scoreFilePath = [theScore scoreName];
					if ([[scoreFilePath pathExtension] isEqualToString:@"na"]) {
						[self saveNoteAbility:theScore];
						return YES;
					}
					else if ([[scoreFilePath pathExtension] isEqualToString:@"nap"]) {
						[self saveNoteAbilityIPad:theScore];
						return YES;
					}
				}
				else {
                    NSAlert *alert = [[NSAlert alloc] init];
                    [alert setMessageText:@""];
                    [alert setInformativeText:NOWRITE_STRING];
                    [alert addButtonWithTitle:OK_STRING];
                    [alert setAlertStyle:NSAlertStyleWarning];
                    NSModalResponse returnCode = [alert runModal];
                    if (returnCode == NSAlertFirstButtonReturn) {}
					return NO;
				}
            }
            else {
                NSSavePanel *saveReq = [NSSavePanel savePanel];
                [saveReq setDirectoryURL:[self currentDirectory]];
                [saveReq setTitle:@"NoteAbility Save"];
                [saveReq setAllowedFileTypes:nAFileTypes];
                [saveReq setAccessoryView:nil];
                NSInteger result = [saveReq runModal];
                if (result == NSModalResponseOK) {
                    if ([self canWriteToPath:[[saveReq URL] path]]) {
                        scoreFilePath = [[saveReq URL] path];
 						[self saveNoteAbility:theScore];
						[[NSDocumentController sharedDocumentController] noteNewRecentDocumentURL:[NSURL fileURLWithPath:scoreFilePath]];
						return YES;
					}
					else {
                        NSAlert *alert = [[NSAlert alloc] init];
                        [alert setMessageText:@""];
                        [alert setInformativeText:NOWRITE_STRING];
                        [alert addButtonWithTitle:OK_STRING];
                        [alert setAlertStyle:NSAlertStyleWarning];
                        NSModalResponse returnCode = [alert runModal];
                        if (returnCode == NSAlertFirstButtonReturn) {}
						return NO;
					}
				
                }
                else return NO;
            }
        }
        else [self demoAlert];
        return YES;
    }
    return NO;
}
/****************************************/
- (BOOL)saveThisDocument:(id)theScore
{
    NSArray *nAFileTypes = [[NSArray alloc] initWithObjects:@"na", nil];
    if ([theScore isKindOfClass:[ScoreView class]]) {
        if (!runAsDemo) {
            if ([theScore hasPath]) {
 				if ([self canWriteToPath:[theScore scoreName]]) {
					scoreFilePath = [theScore scoreName];
					if ([[scoreFilePath pathExtension] isEqualToString:@"na"]) {
						[self saveNoteAbility:theScore];
						return YES;
					}
					else if ([[scoreFilePath pathExtension] isEqualToString:@"nap"]) {
						[self saveNoteAbilityIPad:theScore];
						return YES;
					}
				}
				else {
                    NSAlert *alert = [[NSAlert alloc] init];
                    [alert setMessageText:@""];
                    [alert setInformativeText:NOWRITE_STRING];
                    [alert addButtonWithTitle:OK_STRING];
                    [alert setAlertStyle:NSAlertStyleWarning];
                    NSModalResponse returnCode = [alert runModal];
                    if (returnCode == NSAlertFirstButtonReturn) {}
					return NO;
				}
            }
            else {
                NSSavePanel *saveReq = [NSSavePanel savePanel];
                [saveReq setDirectoryURL:[self currentDirectory]];
                [saveReq setTitle:@"NoteAbility Save"];
                [saveReq setAllowedFileTypes:nAFileTypes];
                [saveReq setAccessoryView:nil];
                [saveReq setNameFieldStringValue:[[theScore scoreName] lastPathComponent]];
                [saveReq beginSheetModalForWindow:[theScore window] completionHandler:^(NSInteger result) {
                    if (result == NSModalResponseOK) {
                        if ([theScore isKindOfClass:[ScoreView class]]) {
                            if ([self canWriteToPath:[[saveReq URL] path]]) {
                                self->scoreFilePath = [[saveReq URL] path];
                                [self saveNoteAbility:theScore];
                                [[NSDocumentController sharedDocumentController] noteNewRecentDocumentURL:[NSURL fileURLWithPath:self->scoreFilePath]];
                            }
                            else {
                                NSAlert *alert = [[NSAlert alloc] init];
                                [alert setMessageText:@""];
                                [alert setInformativeText:NOWRITE_STRING];
                                [alert addButtonWithTitle:OK_STRING];
                                [alert setAlertStyle:NSAlertStyleWarning];
                                NSModalResponse returnCode = [alert runModal];
                                if (returnCode == NSAlertFirstButtonReturn) {}
                           }
                        }
                    }
                    else {
                        [saveReq close];
                    }
                }];
             }
        }
        else [self demoAlert];
        return YES;
    }
    return NO;
}
/****************************************/
- (BOOL)canWriteToPath:(NSString *)thePath 
{
	BOOL writeSafely = NO;
	NSFileManager * fm = [NSFileManager defaultManager];
	if ([fm fileExistsAtPath:thePath]) {
		writeSafely = ([fm isWritableFileAtPath:thePath] && 
					   [fm isWritableFileAtPath:[thePath stringByDeletingLastPathComponent]]);
	} 
	else {
		writeSafely = ([fm isWritableFileAtPath:[thePath stringByDeletingLastPathComponent]]);
	}
	return writeSafely;
}

/****************************************/
- (IBAction)saveDocument:(id)sender
{
    [self saveThisDocument:SCORE];
}
/****************************************/
- (IBAction)saveAsDocument:(id)sender
{
    NSArray *nAFileTypes = [[NSArray alloc] initWithObjects:@"na", nil];
    NSArray *iPadFileTypes = [[NSArray alloc] initWithObjects:@"nap", nil];
    ScoreView *theScore = SCOREVIEW;
    if ([theScore isKindOfClass:[ScoreView class]]) {
        if (!runAsDemo) {
            NSSavePanel *saveReq = [NSSavePanel savePanel];
            [saveReq setDirectoryURL:[self currentDirectory]];
			scoreFilePath = [SCOREVIEW scoreName];
			if ([[scoreFilePath pathExtension] isEqualToString:@"nap"]) {
                [saveReq setTitle:@"NoteAbility IPad Save"];
                [saveReq setAllowedFileTypes:iPadFileTypes];
                [saveReq setAccessoryView:nil];
                [saveReq setNameFieldStringValue:[[theScore scoreName] lastPathComponent]];
                [saveReq beginSheetModalForWindow:[theScore window] completionHandler:^(NSInteger result) {
                    if (result == NSModalResponseOK) {
                        if ([theScore isKindOfClass:[ScoreView class]]) {
                            if ([self canWriteToPath:[[saveReq URL] path]]) {
                                self->scoreFilePath = [[saveReq URL] path];
                                [self saveNoteAbilityIPad:theScore];
                                [[NSDocumentController sharedDocumentController] noteNewRecentDocumentURL:[NSURL fileURLWithPath:self->scoreFilePath]];
                            }
                            else {
                                NSAlert *alert = [[NSAlert alloc] init];
                                [alert setMessageText:@""];
                                [alert setInformativeText:NOWRITE_STRING];
                                [alert addButtonWithTitle:OK_STRING];
                                [alert setAlertStyle:NSAlertStyleWarning];
                                NSModalResponse returnCode = [alert runModal];
                                if (returnCode == NSAlertFirstButtonReturn) {}
                            }
                        }
                    }
                    else {
                        [saveReq close];
                    }
                }];
			}
			else {
                [saveReq setTitle:@"NoteAbility Save"];
                [saveReq setAllowedFileTypes:nAFileTypes];
                [saveReq setAccessoryView:nil];
                [saveReq setNameFieldStringValue:[[theScore scoreName] lastPathComponent]];
                [saveReq beginSheetModalForWindow:[theScore window] completionHandler:^(NSInteger result) {
                    if (result == NSModalResponseOK) {
                        if ([theScore isKindOfClass:[ScoreView class]]) {
                            if ([self canWriteToPath:[[saveReq URL] path]]) {
                                self->scoreFilePath = [[saveReq URL] path];
                                [self saveNoteAbility:theScore];
                                [[NSDocumentController sharedDocumentController] noteNewRecentDocumentURL:[NSURL fileURLWithPath:self->scoreFilePath]];
                            }
                            else {
                                NSAlert *alert = [[NSAlert alloc] init];
                                 [alert setMessageText:@""];
                                 [alert setInformativeText:NOWRITE_STRING];
                                 [alert addButtonWithTitle:OK_STRING];
                                 [alert setAlertStyle:NSAlertStyleWarning];
                                 NSModalResponse returnCode = [alert runModal];
                                 if (returnCode == NSAlertFirstButtonReturn) {}
                            }
                        }
                    }
                    else {
                        [saveReq close];
                    }
                }];
            }
        }
        else [self demoAlert];
    }
}
/****************************************/
- (IBAction)importGuido:(id)sender
{
    NSArray *nAFileTypes = [[NSArray alloc] initWithObjects:@"gmn", @"txt", nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
    [openReq setDirectoryURL:[self currentDirectory]];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setAllowedFileTypes:nAFileTypes];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
		scoreFilePath = [[[openReq URLs] objectAtIndex:0] path];
		[guidoConverter readGuidoFile:[scoreFilePath UTF8String]];
		[SCOREVIEW flushCache];
	}
}
/****************************************/
- (void)buildNWDocument:(float)width :(float)height :(int)numPages
{
	[setupControl setFeaturesFromNW:width :height :numPages];
	[self createNWDocument:self];	
}
/****************************************/
- (IBAction)importNoteWriter:(id)sender
{
    NSArray *nAFileTypes = [[NSArray alloc] initWithObjects:@"nwr", @"", nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
    [openReq setDirectoryURL:[self currentDirectory]];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setAllowedFileTypes:nAFileTypes];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
		scoreFilePath = [[[openReq URLs] objectAtIndex:0] path];
		[noteWriterConverter readNoteWriter:scoreFilePath];
		[SCOREVIEW flushCache];
	}
}
/****************************************/ 
- (IBAction)importXML:(id)sender
{
    NSArray *xmlFileTypes = [[NSArray alloc] initWithObjects:@"xml", @"txt", nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
    [openReq setDirectoryURL:[self currentDirectory]];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setAllowedFileTypes:xmlFileTypes];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
		scoreFilePath = [[[openReq URLs] objectAtIndex:0] path];
		[xmlConverter readXMLFile:scoreFilePath];
		[SCOREVIEW flushCache];
	}
}

/****************************************/
- (IBAction)openDocument:(id)sender
{
    int numFiles;
    int success;
    int index = 0;
    NSArray *files;
    NSArray *nAFileTypes = [[NSArray alloc] initWithObjects:@"na", @"nap", nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
    [openReq setDirectoryURL:[self currentDirectory]];
    [openReq setAllowsMultipleSelection:YES];
    [openReq setAllowedFileTypes:nAFileTypes];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
        files = [openReq URLs];
        numFiles = (int)[files count];
        while (index < numFiles) {
            scoreFilePath = [[files objectAtIndex:index] path];
            success = [self doOpenFile:scoreFilePath];
            index++;
        }
    }
    hasOpenedFiles = YES;
}
/****************************************/
- (IBAction)revertToSaved:(id)sender
{
     id oldScore = SCOREVIEW;
    if (!runAsDemo) {
        if ([oldScore isKindOfClass:[ScoreView class]] && [oldScore hasPath]) {
            NSAlert *alert = [[NSAlert alloc] init];
             [alert setMessageText:REVERT_TITLE];
            NSString *iText = [NSString stringWithFormat:@"%@ has been edited.  Are you sure you want to revert to the previously saved version of the file?", [[oldScore scoreName] lastPathComponent]];
             [alert setInformativeText:iText];
             [alert addButtonWithTitle:@"Revert"];
             [alert addButtonWithTitle:CANCEL];
             [alert setAlertStyle:NSAlertStyleWarning];
             [alert beginSheetModalForWindow:[oldScore  window] completionHandler:^(NSModalResponse returnCode) {
                if (returnCode == NSAlertSecondButtonReturn) {
                     return;
                }
                else if (returnCode == NSAlertFirstButtonReturn) {
                      ScoreView *newScore;
                      NSWindow *oldWindow = [oldScore window];
                      if (returnCode == NSAlertFirstButtonReturn) {
                          self->activity = OPENING_FILE;
                          newScore = [NSUnarchiver unarchiveObjectWithFile:[oldScore scoreName]];
                          if (newScore) {
                              [newScore copyTitle:[oldScore scoreName]];
                              [oldScore setDirty:NO];
                              [oldWindow close];
                              [newScore initializeNewDocument:self];
                              [newScore prepareForDisplay:self];
                              self->docNumber++;
                              self->docTopLeft.x += self->windowOffset;
                              self->docTopLeft.y -= self->windowOffset;
                              self->windowOffset = -self->windowOffset;
                              [[newScore window] makeKeyAndOrderFront:self];
                              [[newScore window] makeFirstResponder:newScore];
                              [newScore loadSoundFont];
                              [newScore localTransferTempoData];  // load it from the file...
                              [newScore localTransferPerformanceData];  // load it from the file...
                              [newScore localTransferMidiSettings];  // load it from the file...
                              [newScore setScoreButtons];
                              
                              [newScore calcScoreDurations];
                              [newScore setCursor];
                          }
                          self->activity = NULL_ACTIVITY;
                      }
                  }
            }];
        }
        else {
            NSAlert *alert = [[NSAlert alloc] init];
            [alert setMessageText:@"Could not load file"];
            [alert addButtonWithTitle:OK_STRING];
            [alert setAlertStyle:NSAlertStyleWarning];
            NSModalResponse returnCode = [alert runModal];
            if (returnCode == NSAlertFirstButtonReturn) {
            }
        }
    }
    else [self demoAlert];
}
/****************************************/
/****************************************/
- (IBAction)saveTheTemplate:(id)sender
{
    NSArray *templateTypes = [[NSArray alloc] initWithObjects:@"nt", nil];
    NSArchiver *ts = NULL;
    NSMutableData *data = [[NSMutableData alloc] initWithCapacity:1024];
    NSString *fileName;
    NSSavePanel *saveReq = [NSSavePanel savePanel];
    [saveReq setDirectoryURL:[self currentDirectory]];
    [saveReq setTitle:@"NoteAbility Save Template"];
    [saveReq setAllowedFileTypes:templateTypes];
    [saveReq setAccessoryView:nil];
    NSInteger result = [saveReq runModal];
    if (result == NSModalResponseOK) {
        fileName = [[saveReq URL] path];
        ts = [[NSArchiver alloc] initForWritingWithMutableData:data];
        if (ts) {
            [sender writeTemplate:ts];
            [data writeToFile:fileName atomically:YES];
        }
    }
}	
/****************************************/
- (IBAction)openTheTemplate:(id)sender
{
    NSArray *templateTypes = [[NSArray alloc] initWithObjects:@"nt", nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
    [openReq setDirectoryURL:[self currentDirectory]];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setAllowedFileTypes:templateTypes];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
 		[self readTemplatePath:[[[openReq URLs] objectAtIndex:0] path]];
	}
}

/****************************************/
- (void)readTemplatePath:(NSString *)path
{
    BOOL success = NO;
    NSUnarchiver *ts = NULL;
    NSData *dataStream;
	dataStream = [[NSData alloc] initWithContentsOfFile:path];	
	if (dataStream) {
		ts = [[NSUnarchiver alloc] initForReadingWithData:dataStream];
		if (ts) {
			[[self setupControl] readTemplate:ts];
			success = YES;
		}
	}
	if (!success) {
        NSAlert *alert = [[NSAlert alloc] init];
         [alert setMessageText:@""];
         [alert setInformativeText:CANTOPENFILE_STRING];
         [alert addButtonWithTitle:OK_STRING];
         [alert setAlertStyle:NSAlertStyleWarning];
         NSModalResponse returnCode = [alert runModal];
         if (returnCode == NSAlertFirstButtonReturn) {}
	}
}	
/***************************/
- (IBAction)close:(id)sender
{
    if ([SCOREVIEW isKindOfClass:[ScoreView class]]) {
        [[SCOREVIEW window] performClose:self];
    }
}
/***************************/
- (void)doClose:byeScore
{
    [self checkVelocityEditor:byeScore];
    [editList removeAllObjects];
	[walkList removeAllObjects];
    [chooser clearPrevLyric];
    [byeScore removeAllButtons];
    [byeScore cleanUp];
    byeScore = nil;
}
- (void)doFinalClose:(id)byeScore
{
    [byeScore removeAllButtons];
//    [byeScore cleanUp];  // don't do final cleanup
    byeScore = nil;
}

/****************************************/
static NSWindow *findDocWindow(NSString *name) {
    id document;
    NSString *filePath;
#ifdef NA_VERSION_2
	NSWindow *window;
#else
    ScoreWindow *window;
#endif
    NSArray *windowArray = [NSApp windows];
    NSEnumerator *enum1 = [windowArray objectEnumerator];
    while ((window = [enum1 nextObject])) {
#ifdef NA_VERSION_2
        document = [window contentView];
        if (document && ([document isKindOfClass:[ScoreView class]])) {
            filePath = [document scoreName];
            if ([filePath isEqualToString:name])
                return window;
        }
#else		
		if ([window isKindOfClass:[ScoreWindow class]]) {
			document = [window scoreDocument];
			if (document && ([document isKindOfClass:[ScoreView class]])) {
				filePath = [document scoreName];
				if ([filePath isEqualToString:name])
					return window;
			}
		}
#endif
    }
    return nil;
}
/***************************/
- (BOOL)application:(NSApplication *)sender openFile:(NSString *)path
{
    if (!preferences) {
        preferences = [[Preferences alloc] init];
        [[preferences prefsPanel] setDelegate:self];
        [preferences checkFonts];
        if (defaultFont != NO_FONT) [DRAWER newLoadFontGlyphs:defaultFont];
        [preferences setupFonts];
        [preferences setPreferences];
    }
   if ([self doOpenFile:path]) {
        return YES;
    }
    return NO;
}
/***************************/
- (BOOL)application:(NSApplication *)sender printFile:(NSString *)path
{
    NSWindow *win;
    if ((win = findDocWindow(path))) {
        [win makeKeyAndOrderFront:self];
        [self printDocument:self];
        return YES;
    }
    else {
    }
    return NO;
}
/***************************/
- (void)workspaceWillPowerOff:(NSNotification *)notification
{
    [NSApp terminate:nil];
}
/************************/
- (BOOL)doOpenFile:(NSString *)path
{
    BOOL success = NO;
    NSWindow *win;
    NSString *type = [path pathExtension];
    id newScore = nil;
    activity = OPENING_FILE;
    if (type) {
        if ((win = findDocWindow(path))) {
            [win orderFront:self];
            success = YES;
        }
        else if ([type isEqualToString:@"na"]) {
			if (!initialized) [self finalInit];
            newScore = [NSUnarchiver unarchiveObjectWithFile:path];
			if (newScore) {
				if (![scoreFilePath isEqualToString:path]){
					scoreFilePath = [NSString stringWithString:path];
				}
				[newScore copyTitle:scoreFilePath];
				[newScore initializeNewDocument:self];
				[newScore prepareForDisplay:self];
				docNumber++;
				docTopLeft.x += windowOffset;
				docTopLeft.y -= windowOffset;
				windowOffset = -windowOffset;
				[[NSDocumentController sharedDocumentController] noteNewRecentDocumentURL:[NSURL fileURLWithPath:path]];
				success = YES;
				[[newScore window] makeKeyAndOrderFront:self];
				[[newScore window] makeFirstResponder:newScore];
				[newScore loadSoundFont];
                
				[newScore localTransferTempoData];  // load it from the file...
				[newScore localTransferPerformanceData];  // load it from the file...
				[newScore localTransferMidiSettings];  // load it from the file...
                [newScore setScoreButtons];
				
				[newScore calcScoreDurations];
                [newScore setCursor];
			}
			if (!success) {
                NSAlert *alert = [[NSAlert alloc] init];
                [alert setMessageText:@""];
                [alert setInformativeText:CANTOPENFILE_STRING];
                [alert addButtonWithTitle:OK_STRING];
                [alert setAlertStyle:NSAlertStyleWarning];
                NSModalResponse returnCode = [alert runModal];
                if (returnCode == NSAlertFirstButtonReturn) {}
			}
		}
        else if ([type isEqualToString:@"nap"]) {
			if (!initialized) [self finalInit];
			if (![scoreFilePath isEqualToString:path]){
				scoreFilePath = [NSString stringWithString:path];
			}
			success = [self readNAPFile:path];
			if (!success) {
                NSAlert *alert = [[NSAlert alloc] init];
                [alert setMessageText:@""];
                [alert setInformativeText:CANTOPENFILE_STRING];
                [alert addButtonWithTitle:OK_STRING];
                [alert setAlertStyle:NSAlertStyleWarning];
                NSModalResponse returnCode = [alert runModal];
                if (returnCode == NSAlertFirstButtonReturn) {}
			}
        }
		else if ([type isEqualToString:@"ni"]) {
			if (!initialized) [self finalInit];
			[[self imageLibraryController] readImageLibrary:path];
			[[self imageLibPanel] orderFront:self];
		}
		else if ([type isEqualToString:@"nl"]) {
			if (!initialized) [self finalInit];
			[self readLibrary:path];
			if (textLibraryPanel) [textLibraryPanel orderFront:self];
			else [self showTextLibrary:self];
		}
		else if ([type isEqualToString:@"nt"]) {
			if (!initialized) [self finalInit];
			[[self docSetup] orderFront:self];
			[self readTemplatePath:path]; /// this is not done yet
			[[self setupControl] transferCustomData];
		}
        // MIDI FILE INPUT NEEDS TO BE ADDED BACK IN
        /*
		else if ([type isEqualToString:@"mid"] || [type isEqualToString:@"midi"] ||
                 [type isEqualToString:@"MID"] || [type isEqualToString:@"MIDI"]) {
			if (!initialized) [self finalInit];
			if (midiRecorder) [[midiRecorder window] orderFront:self];
			else [self recorderPanel:self];
			success = [midiRecorder appOpenMidiFile:path];
		}
         */
    }
    activity = NULL_ACTIVITY;
    return success;
}

/************************/
- (BOOL)doOpenFile:(NSString *)path withDictionary:(NSDictionary *)dict
{
    BOOL success = NO;
    NSWindow *win;
    NSString *type = [path pathExtension];
    id newScore = nil;
    activity = OPENING_FILE;
    if (type) {
        if ((win = findDocWindow(path))) {
            [win orderFront:self];
            success = YES;
        }
        else if ([type isEqualToString:@"na"]) {		
			if (!initialized) [self finalInit];		
            newScore = [NSUnarchiver unarchiveObjectWithFile:path];
			if (newScore) {
				if (![scoreFilePath isEqualToString:path]){
					scoreFilePath = [NSString stringWithString:path];
				}
				[newScore copyTitle:scoreFilePath];
				[newScore initializeNewDocument:self];
				[newScore prepareForDisplay:self];
				docNumber++;
				docTopLeft.x += windowOffset;
				docTopLeft.y -= windowOffset;
				windowOffset = -windowOffset;
				[[NSDocumentController sharedDocumentController] noteNewRecentDocumentURL:[NSURL fileURLWithPath:path]];
				success = YES;
				[[newScore window] makeKeyAndOrderFront:self];
				[[newScore window] makeFirstResponder:newScore];
				[newScore loadSoundFont];

				[newScore localTransferTempoData];  // load it from the file...
				[newScore localTransferPerformanceData];  // load it from the file...
				[newScore localTransferMidiSettings];  // load it from the file...
                [newScore setScoreButtons];
				
				[newScore calcScoreDurations];
                
                NSString *frameStr = [dict objectForKey:@"frameStr"];
                NSNumber *pNum = [dict objectForKey:@"pNum"];
                NSNumber *mNum = [dict objectForKey:@"mNum"];
                NSNumber *gStaffNum = [dict objectForKey:@"gStaffNum"];
                NSNumber *beatPos = [dict objectForKey:@"beatPos"];
                NSNumber *multiPage = [dict objectForKey:@"multiPage"];
                NSRect newFrame = NSRectFromString(frameStr);
//                NSLog(@"page %d mNum %d gNum %d bPos %f", [pNum intValue],
//                      [mNum intValue], [gStaffNum intValue], [beatPos floatValue]);
                if (pNum) {
                    if ([pNum intValue] < [[newScore pageList] count])
                        [newScore jumpPage:[pNum intValue]];
                }
                if (mNum) {
                    if ([mNum intValue] < [[newScore mInfoList] count])
                        [newScore setCMeasure:[mNum intValue]];
                }
                if (gStaffNum) [newScore setGStaffNumber:[gStaffNum intValue]];
                if (beatPos)[newScore setBeatCounter:[beatPos floatValue]];
                if (frameStr)[[newScore window] setFrame:newFrame display:YES];
                if (multiPage) {
                    if ([newScore multiPageDisplay] && ![multiPage boolValue]) [newScore makeSinglePageDisplay];
                    else if (![newScore multiPageDisplay] && [multiPage boolValue]) [newScore makeMultiPageDisplay];                    
                }
                [newScore setCursor];
			}
		}
        else if ([type isEqualToString:@"nap"]) {		
			if (!initialized) [self finalInit];		
			if (![scoreFilePath isEqualToString:path]){
				scoreFilePath = [NSString stringWithString:path];
			}
			success = [self readNAPFile:path];
       }
    }
    activity = NULL_ACTIVITY;
    return success;
}
/****************************************/
- (IBAction)changeFileType:(id)sender
{
    [self setFileType:[sender window] :(int)[(NSButton *)[(NSMatrix *)sender selectedCell] tag]];
}
/****************************************/
- (void)setFileType:panel :(int)whichType
{
    switch (whichType) {
        case 0: [panel setAllowedFileTypes:[NSArray arrayWithObject:@"na"]]; break;
        case 1: [panel setAllowedFileTypes:[NSArray arrayWithObject:@"mid"]]; break;
        case 2: [panel setAllowedFileTypes:[NSArray arrayWithObject:@"score"]]; break;
        case 3: [panel setAllowedFileTypes:[NSArray arrayWithObject:@"nwr"]]; break;
        case 4: [panel setAllowedFileTypes:[NSArray arrayWithObject:@"maxpat"]]; break;
        case 5: [panel setAllowedFileTypes:[NSArray arrayWithObject:@"maxpat"]]; break;
        case 6: [panel setAllowedFileTypes:[NSArray arrayWithObject:@"gmn"]]; break;
        case 7: [panel setAllowedFileTypes:[NSArray arrayWithObject:@"sco"]]; break;
        case 8: [panel setAllowedFileTypes:[NSArray arrayWithObject:@"pdf"]]; break;
        case 9: [panel setAllowedFileTypes:[NSArray arrayWithObject:@"tiff"]]; break;
        case 10: [panel setAllowedFileTypes:[NSArray arrayWithObject:@"eps"]]; break;
        case 11: [panel setAllowedFileTypes:[NSArray arrayWithObject:@"txt"]]; break;
		case 12: [panel setAllowedFileTypes:[NSArray arrayWithObject:@"om"]]; break;
		case 13: [panel setAllowedFileTypes:[NSArray arrayWithObject:@"xml"]]; break;
		case 14: [panel setAllowedFileTypes:[NSArray arrayWithObject:@"nap"]]; break;
  }
}
/****************************************/
- (id)converter
{
    return converter;
}
/****************************************/
- (id)extracter
{
    return extracter;
}
/***************************/
- (IBAction)doPageNumbers:(id)sender
{

    [[NSFontPanel sharedFontPanel] orderOut:self];
    [SCORE changePageNumbers :[preferences pageNumberFont]
                             :(int)[pNumLocOutlet selectedTag] :(int)[pNumCornerOutlet selectedTag]
                             :[firstPageOutlet intValue] :[self pNumX] :[self pNumY]];	
    newFont = TEXT_FONT;
}
/***************************/
- (id)firstPageOutlet
{
    return firstPageOutlet;
}
/***************************/
- (id)firstMeasureOutlet
{
    return firstMeasureOutlet;
}
/***************************/
- (float)pNumX
{
    return [insetLROutlet floatValue] * measureDiv[measurementUnit];
}
/***************************/
- (float)pNumY
{
    return [insetTBOutlet floatValue] * measureDiv[measurementUnit];
}
/***************************/
- (id)pNumCornerOutlet
{
    return pNumCornerOutlet;
}
/***************************/
- (id)pNumLocOutlet
{
    return pNumLocOutlet;
}
/***************************/
- (IBAction)includeMeasure:(id)sender
{
    int mNum = [SCOREVIEW cMeasure];
    if ([[[SCOREVIEW mInfoList] objectAtIndex:mNum] excluded]) {
        [[[SCOREVIEW mInfoList] objectAtIndex:mNum] setExcluded:NO];
        [[SCOREVIEW mM] includeMeasureFrom:mNum];
    }
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)excludeMeasure:(id)sender
{
    int mNum = [SCOREVIEW cMeasure];
    if (![[[SCOREVIEW mInfoList] objectAtIndex:mNum] excluded]) {
        [SCOREVIEW undrawCursor];
        [[[SCOREVIEW mInfoList] objectAtIndex:mNum] setExcluded:YES];
        [[SCOREVIEW mM] excludeMeasureFrom:mNum];
        [SCOREVIEW clearCache];
        [SCOREVIEW flushCache];
        [SCOREVIEW drawCursor];
    }
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)deleteTimeSigs:(id)sender
{
    id image;
    ScoreView *score = SCOREVIEW;
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (score) {
        [score undrawCursor];
        [[score pageView] removeEditRect];
        [editor setEraseRect:editList inScore:score];
        [[score undoer] setUndoType:DELETE_IMAGE];
        [[score undoer] setNAScore:score];
        while ((image = [enum1 nextObject])) {
            if ([image routineCode] == TIMESIG ||
                [image routineCode] == MOVETIMESIG) {
                [[score undoer] addNextImage:image];
                [[[[score voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] reversibleRemoveImage:image];
            }
        }
        [[score pageView] removeEditRect];
        [editor setRedrawMeasures:editList];
        [score drawCursor];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************/
- (void)updateNestedTuplet
{
	ScoreView *score;
	if ([editList count]) {	
		[[NSApp mainWindow] makeKeyAndOrderFront:self]; 		
		score = [[editList objectAtIndex:0] score];
        [[score pageView] removeEditRect];
        [editor setEraseRect:editList inScore:score];
        [editor setRedrawMeasures:editList];
	}
}	
/***************************/
- (IBAction)showThisTimeSig:(id)sender
{
    ScoreView *score = SCOREVIEW;
    int mNum;
    if (score) {
        mNum = [score cMeasure];
        [self showTS:mNum :score];
        [[score undoer] setUndoType:UNDO_SHOWTIME];
        [[score undoer] setNAScore:score];
        [[score undoer] setMeasureNum:mNum];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************/
- (IBAction)hideThisTimeSig:(id)sender;
{
    int mNum;
    ScoreView *score = SCOREVIEW;
    if (score) {
        mNum = [score cMeasure];
        [self hideTS:mNum :score];
        [[score undoer] setUndoType:UNDO_HIDETIME];
        [[score undoer] setNAScore:score];
        [[score undoer] setMeasureNum:mNum];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************/
- (void)hideTS:(int)mNum :score
{
    id mInfo;
    if (score) {
        mInfo = [[score mInfoList] objectAtIndex:mNum];
        if ([mInfo displayTimeSig]) { 		
            [score undrawCursor];
            [score removeTimeSigOn:mNum];
            [score clearCache];
            [score flushCache];
            [score setCursor];
            [score drawCursor];
        }
    }
}
/***************************/
- (void)showTS:(int)mNum :score
{
    [score undrawCursor];
    [score buildTimeSigOn:mNum];
    [score clearCache];
    [score flushCache];
    [score setCursor];
    [score drawCursor];
}
/***************************/
- (NSMutableArray *)editList
{
    return editList;
}
/***************************/
- (int)activity
{
    return activity;
}
/***************************/
- (void)setActivity:(int)newActivity;
{
    activity = newActivity;
}
/***************************/
- (IBAction)removeClef:(id)sender
{
    int endM, startM, gStaffNum, wasClef, prevClef;
    float startBeat, endBeat;
    [SCOREVIEW undrawCursor];
    startM = endM = [SCOREVIEW cMeasure];
    startBeat = endBeat = [SCOREVIEW beatCounter];
    gStaffNum = [SCOREVIEW gStaffNumber];
    if (startBeat == 0.0 && startM > 0) {
        startM--;
        startBeat = (float)[[[SCOREVIEW mInfoList] objectAtIndex:startM] numBeats];
    }
    if (!(startM == 0 && startBeat == 0.0)) {
        wasClef = [[[SCOREVIEW mInfoList] objectAtIndex:startM]
                        clefOn:gStaffNum at:startBeat];
        prevClef = [[[SCOREVIEW mInfoList] objectAtIndex:startM]
                        clefOn:gStaffNum at:startBeat-.001];
        endBeat = [SCOREVIEW findNextClefChange:wasClef :gStaffNum :startM
                                           :startBeat :&endM];
        [[[[SCOREVIEW voices] objectAtIndex:(gStaffNum * [SCOREVIEW voicesPerStaff])] objectAtIndex:startM] removeClef:wasClef at:startBeat];
        [[[SCOREVIEW mInfoList] objectAtIndex:startM]
                        removeClefPointOn:gStaffNum at:startBeat];
        [SCOREVIEW collectImagesOnGStaff:gStaffNum :startM :startBeat
                                    :endM :endBeat];
        [SCOREVIEW forceNewClef:prevClef :gStaffNum from:startM+1
                         to:endM :endBeat];
        [editor adjustNotesToNewClef:prevClef];
        [SCOREVIEW clearCache];
        [SCOREVIEW flushCache];
    }
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)changeClef:(id)sender
{
    float durOff = [clefBeatsOutlet floatValue];
    BOOL forceChange = YES;
    id theImage;
    int endM, startM, gStaffNum, wasClef, newMClef, newClef;
    int wasMClef,forceStart;
    float startBeat, endBeat, pSize;
    startM = endM = [SCOREVIEW cMeasure];
    startBeat = endBeat = [SCOREVIEW beatCounter];
    gStaffNum = [SCOREVIEW gStaffNumber];
    pSize = [SCOREVIEW currentImageSize];
    wasClef = [[[SCOREVIEW mInfoList] objectAtIndex:startM]
                clefOn:gStaffNum at:startBeat];
    newClef = clefConvert[[clefTypeOutlet intValue]];	
    newMClef = moveClefConvert[[clefTypeOutlet intValue]];
    wasMClef = wasClef + (MOVETREBLECLEF - TREBLECLEF);
    if (wasClef == newClef) {
        NSAlert *alert = [[NSAlert alloc] init];
        [alert setMessageText:@"Alert"];
        [alert setInformativeText:INSERT_CLEF];
        [alert addButtonWithTitle:INSERT_CLEF_YES];
        [alert addButtonWithTitle:INSERT_CLEF_NO];
        [alert setAlertStyle:NSAlertStyleWarning];
        NSModalResponse returnCode = [alert runModal];
        if (returnCode == NSAlertSecondButtonReturn) {
            forceChange = NO;
        }
    }
    if (forceChange) {
        if (startBeat == 0.0 && startM > 0) {
            startM--;
            startBeat = (float)[[[SCOREVIEW mInfoList] objectAtIndex:startM] numBeats];
        }	
        [SCOREVIEW undrawCursor];
        forceStart = (startM == 0 && startBeat == 0.0 ? startM : startM + 1);
        [[[[SCOREVIEW voices] objectAtIndex:(gStaffNum * [SCOREVIEW voicesPerStaff])] objectAtIndex:startM] removeClef:wasClef at:startBeat];
        endM = startM;
        startBeat = [[[SCOREVIEW mInfoList] objectAtIndex:startM] realBeat:startBeat];
        endBeat = [editor calcNewPos:&endM with:startBeat + durOff];
        endBeat = [[[SCOREVIEW mInfoList] objectAtIndex:endM] beatsFromDuration:endBeat];
        [SCOREVIEW collectImagesOnGStaff:gStaffNum :startM :startBeat
                                    :endM :endBeat];
        if (forceStart != startM) {
            theImage = [chooser addClef:newMClef :pSize :startM :startBeat
                                       :gStaffNum];
            [[[SCOREVIEW mInfoList] objectAtIndex:[theImage measureNum]]
                                addClefPoint:[chooser realClef:[theImage routineCode]]
                                          on:gStaffNum at:[theImage beatPos]];
        }
        if (endBeat == 0.0 && endM > 0) {
            endM--;
            endBeat = (float)[[[SCOREVIEW mInfoList] objectAtIndex:endM] numBeats];
        }	
        theImage = [chooser addClef:wasMClef :pSize :endM :endBeat :gStaffNum];
        [[[SCOREVIEW mInfoList] objectAtIndex:[theImage measureNum]]
                        addClefPoint:[chooser realClef:[theImage routineCode]]
                                  on:gStaffNum at:[theImage beatPos]];
        [SCOREVIEW forceNewClef:newClef :gStaffNum from:forceStart
                         to:endM :endBeat];
        [editor adjustNotesToNewClef:newClef];
        [SCOREVIEW clearCache];
        [SCOREVIEW flushCache];
        [SCOREVIEW drawCursor];
    }
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)insertClef:(id)sender
{
//    NSInteger choice;
    BOOL forceChange = YES;
    id theImage;
    int endM, startM, gStaffNum, wasClef, newMClef,newClef, forceStart;
    float startBeat, endBeat, pSize;
    startM = endM = [SCOREVIEW cMeasure];
    startBeat = endBeat = [SCOREVIEW beatCounter];
    gStaffNum = [SCOREVIEW gStaffNumber];
    pSize = [SCOREVIEW currentImageSize];
    wasClef = [[[SCOREVIEW mInfoList] objectAtIndex:startM]
                clefOn:gStaffNum at:startBeat];
    newClef = clefConvert[[clefTypeOutlet intValue]];	
    newMClef = moveClefConvert[[clefTypeOutlet intValue]];
    if (wasClef == newClef) {
        NSAlert *alert = [[NSAlert alloc] init];
        [alert setMessageText:@"Alert"];
        [alert setInformativeText:INSERT_CLEF];
        [alert addButtonWithTitle:INSERT_CLEF_YES];
        [alert addButtonWithTitle:INSERT_CLEF_NO];
        [alert setAlertStyle:NSAlertStyleWarning];
        NSModalResponse returnCode = [alert runModal];
        if (returnCode == NSAlertSecondButtonReturn) {
            forceChange = NO;
        }
    }
    if (forceChange) {
        if (startBeat == 0.0 && startM > 0) {
            startM--;
            startBeat = (float)[[[SCOREVIEW mInfoList] objectAtIndex:startM] numBeats];
        }	
        [SCOREVIEW undrawCursor];
        forceStart = (startM == 0 && startBeat == 0.0 ? startM : startM + 1);
        switch ([clefAdjustOutlet selectedTag]) {
            case TO_NEXT_CLEF:
                [[[[SCOREVIEW voices] objectAtIndex:(gStaffNum * [SCOREVIEW voicesPerStaff])] objectAtIndex:startM] removeClef:wasClef at:startBeat];
                endBeat = [SCOREVIEW findNextClefChange:wasClef :gStaffNum :startM
                                                   :startBeat :&endM];
                [SCOREVIEW collectImagesOnGStaff:gStaffNum :startM :startBeat
                                            :endM :endBeat];
                if (forceStart != startM) {
                    theImage = [chooser addClef:newMClef :pSize :startM :startBeat
                                               :gStaffNum];
                    [[[SCOREVIEW mInfoList] objectAtIndex:[theImage measureNum]]
                                                addClefPoint:[chooser realClef:[theImage routineCode]]
                                                          on:gStaffNum at:[theImage beatPos]];
                }
                    [SCOREVIEW forceNewClef:newClef :gStaffNum from:forceStart
                                     to:endM :endBeat];
                [editor adjustNotesToNewClef:newClef];
                [SCOREVIEW clearCache];
                [SCOREVIEW flushCache];
                break;
            case TO_END_OF_SCORE:
                [[[[SCOREVIEW voices] objectAtIndex:(gStaffNum * [SCOREVIEW voicesPerStaff])] objectAtIndex:startM] removeClef:wasClef at:startBeat];
                endM = (int)[[SCOREVIEW mInfoList] count] - 1;
                endBeat = (float)[[[SCOREVIEW mInfoList] lastObject] numBeats];
                [SCOREVIEW collectImagesOnGStaff:gStaffNum :startM :startBeat
                                            :endM :endBeat];
                if (forceStart != startM) {
                    theImage = [chooser addClef:newMClef :pSize :startM :startBeat
                                               :gStaffNum];
                    [[[SCOREVIEW mInfoList] objectAtIndex:[theImage measureNum]]
                                                addClefPoint:[chooser realClef:[theImage routineCode]]
                                                          on:gStaffNum at:[theImage beatPos]];
                }
                    [SCOREVIEW forceNewClef:newClef :gStaffNum from:forceStart
                                     to:endM :endBeat];
                [editor adjustNotesToNewClef:newClef];
                [SCOREVIEW clearCache];
                [SCOREVIEW flushCache];
                break;
            case NO_CLEF_ADJUST:
                [[[[SCOREVIEW voices] objectAtIndex:(gStaffNum * [SCOREVIEW voicesPerStaff])] objectAtIndex:startM] removeClef:wasClef at:startBeat];
                theImage = [chooser addClef:newMClef :pSize :startM :startBeat
                                           :gStaffNum];
 //               [editList removeAllObjects];
                [SCOREVIEW clearEditListAndUpdate];
                [editList addObject:theImage];
                [editor setRedrawMeasures:editList];
                break;
        }
        [SCOREVIEW drawCursor];
    }
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
/***************************/
- (void)loadOpenWindows
{
    int openCode = [preferences openWindows];
	if (openCode >= ANTESCOFO_CODE) {
        [self showAntescofoTransportPanel:self];
		openCode -= ANTESCOFO_CODE;
	}
	if (openCode >= NETWORK_CODE) {
        [self showNetworkPortPanel:self];
		openCode -= NETWORK_CODE;
	}
	if (openCode >= TRANSPORT_CODE) {
        [self showTransportPanel:self];
		openCode -= TRANSPORT_CODE;
	}
	if (openCode >= EXTENDNOTES_CODE) {
        [self showExtendedNotePanel:self];
		openCode -= EXTENDNOTES_CODE;
	}
	if (openCode >= IMAGELIBRARY_CODE) {
        [self showImageLibrary:self];
		openCode -= IMAGELIBRARY_CODE;
	}
    if (openCode >= TOOLBAR_CODE) {
        openCode -=TOOLBAR_CODE;
    }
    if (openCode >= COLOR_CODE) {
        [[NSColorPanel sharedColorPanel] orderFront:self];
        openCode -= COLOR_CODE;
    }
    if (openCode >= FONT_CODE) {
        [[NSFontPanel sharedFontPanel] orderFront:self];
        openCode -= FONT_CODE;
    }
    if (openCode >= SPACING_CODE) {
        [self showSpacingPanel:self];
        openCode -= SPACING_CODE;
    }
    if (openCode >= DOCSIZE_CODE) {
		[self showDocSizePanel:self];
        openCode -= DOCSIZE_CODE;
    }
    if (openCode >= EXTRACT_CODE) {
        [self extractPanel:self];
        openCode -= EXTRACT_CODE;
    }
    if (openCode >= RECORDER_CODE) {
        [self recorderPanel:self];
        openCode -= RECORDER_CODE;
    }
    if (openCode >= OVERVIEW_CODE) {
        [self showOverview:self];
        openCode -= OVERVIEW_CODE;
    }
    if (openCode >= PANIC_CODE) {
        [self showPanicPanel:self];
        openCode -= PANIC_CODE;
    }
    if (openCode >= GUIDO_CODE) {
        [self showGuidoPanel:self];
        openCode -= GUIDO_CODE;
    }
    if (openCode >= PERFMAP_CODE) {
//        [self showPerfMapPanel:self];
       openCode -= PERFMAP_CODE;
    }
    if (openCode >= TEXTLIBRARY_CODE) {
        [self showTextLibrary:self];
        openCode -= TEXTLIBRARY_CODE;
    }
   if (openCode >= TEMPO_CODE) {
//        [self showTempoPanel:self];
        openCode -= TEMPO_CODE;
    }
    if (openCode >= COPYTYPES_CODE) {
        [self showCopyTypesPanel:self];
        openCode -= COPYTYPES_CODE;
    }
    if (openCode >= COMMANDLIST_CODE) {
        [self showCommandList:self];
        openCode -= COMMANDLIST_CODE;
    }
    if (openCode >= PREFERENCE_CODE) {
        [self prefsPanel:self];
        openCode -= PREFERENCE_CODE;
    }
    if (openCode >= MIDISETUP_CODE) {
//        [self recorderPanel:self];
         openCode -= MIDISETUP_CODE;
    }
    if (openCode >= LYRIC_CODE) {
        [self showImageLibrary:self];
        openCode -= LYRIC_CODE;		
    }
    if (openCode >= CLAVIER_CODE) {
        [self clavier:self];
        openCode -= CLAVIER_CODE;
    }
}
/***************************/
- (void)calcOpenWindows
{
    int openCode = 0;
    if (clavier && [[clavier window] isVisible]) {
        openCode += CLAVIER_CODE;
    }
    if (lyricPanel && [lyricPanel isVisible]) {
        openCode += LYRIC_CODE;
    }
    if (midiSetupPanel  && [midiSetupPanel isVisible]) {
        openCode += MIDISETUP_CODE;
    }
    if ([[preferences prefsPanel] isVisible]) {
        openCode += PREFERENCE_CODE;
    }
    if (commandList && [commandList isVisible]) {
        openCode += COMMANDLIST_CODE;
    }
    if (copyTypesPanel && [copyTypesPanel isVisible]) {
        openCode += COPYTYPES_CODE;
    }
    if (textLibraryPanel && [textLibraryPanel isVisible]) {
        openCode += TEXTLIBRARY_CODE;
    }
    if (guidoPanel && [guidoPanel isVisible]) {
        openCode += GUIDO_CODE;
    }
    if (panicPanel && [panicPanel isVisible]) {
        openCode += PANIC_CODE;
    }
    if (overviewPanel && [overviewPanel isVisible]) {
        openCode += OVERVIEW_CODE;
    }
    if (newMidiRecorder && [[newMidiRecorder window] isVisible]) {
        openCode += RECORDER_CODE;
    }
    if (extractPanel && [extractPanel isVisible]) {
        openCode += EXTRACT_CODE;
    }
    if (docSizePanel && [docSizePanel isVisible]) {
        openCode += DOCSIZE_CODE;
    }
    if (spacingPanel && [spacingPanel isVisible]) {
        openCode += SPACING_CODE;
    }
    if ([[NSFontPanel sharedFontPanel] isVisible]) {
        openCode += FONT_CODE;
    }
//    if ([[NSColorPanel sharedColorPanel] isVisible]) {
//       openCode += COLOR_CODE;
//    }
#ifdef NA_VERSION_2
    if ([toolPanel isVisible]) {
        openCode += TOOLBAR_CODE;
    }
#endif
    if (imageLibraryController) {
		if ([[self imageLibPanel] isVisible]) {
			openCode += IMAGELIBRARY_CODE;
		}
    }
#ifdef NA_VERSION_3
	if (extendedNoteController && [extendedNoteController isVisible]) openCode += EXTENDNOTES_CODE;
	if (transportController && [transportController isVisible]) openCode += TRANSPORT_CODE;
	if (networkPortPanel && [networkPortPanel isVisible]) openCode += NETWORK_CODE;
	if (antescofoController && [antescofoController isVisible]) openCode += ANTESCOFO_CODE;
#endif
    [preferences setOpenWindows:openCode];
#ifdef NA_VERSION_2
    [preferences savePreferences:self];
#endif
}
/***************************/
- (void)applicationWillTerminate:(NSNotification *)notification 
{
#ifdef DEBUG_NA
	NSLog(@"applicationWillTerminate\n");
#endif
	[self cleanUp];
}
/***************************/
-(NSApplicationTerminateReply)applicationShouldTerminate:(NSApplication *)sender
{
#ifdef DEBUG_NA
	NSLog(@"applicationShouldTerminate\n");
#endif	
    [self calcOpenWindows];
	[self calcControlViews];
	if (dlsController) [dlsController calcAUConfiguration];
    NSApplicationTerminateReply result = [self shouldTerminate];
    return result;
}
/***************************/
- (NSApplicationTerminateReply)shouldTerminate
{
    NSArray *windowArray = [NSApp windows];
    ScoreWindow *window;
    id document;
    BOOL somethingIsDirty = NO;
    NSEnumerator *enum1 = [windowArray reverseObjectEnumerator];
    while ((window = [enum1 nextObject])) {
		if ([window isKindOfClass:[ScoreWindow class]]) {
			document = [window scoreDocument];
			if ([document isKindOfClass:[ScoreView class]]) {
				if ([document dirty]) somethingIsDirty = YES;
            }
        }
    }
    if (somethingIsDirty) {
        NSAlert *alert = [[NSAlert alloc] init];
        [alert setMessageText:QUIT];
        [alert setInformativeText:UNSAVED_DOCUMENTS];
        [alert addButtonWithTitle:REVIEW_UNSAVED];
        [alert addButtonWithTitle:QUIT_ANYWAY];
        [alert addButtonWithTitle:CANCEL];
        [alert setAlertStyle:NSAlertStyleWarning];
        NSModalResponse returnCode = [alert runModal];
        if (returnCode == NSAlertThirdButtonReturn) {
            return NSTerminateCancel; // we have cancelled out...
        }
        else if (returnCode == NSAlertSecondButtonReturn) {  // quit nyway
            NSEnumerator *enum1 = [windowArray reverseObjectEnumerator];
            while ((window = [enum1 nextObject])) {
                if ([window isKindOfClass:[ScoreWindow class]]) {
                    document = [window scoreDocument];
                    if ([document isKindOfClass:[ScoreView class]]) {
                        [self doClose:document];
                        [window close];
                    }
                }
            }
            return NSTerminateNow;
        }
        else if (returnCode == NSAlertFirstButtonReturn) {
            
            
            NSMutableArray *openScores = [[NSMutableArray alloc] initWithCapacity:4];
            NSEnumerator *enum1 = [windowArray reverseObjectEnumerator];
            while ((window = [enum1 nextObject])) {
                 if ([window isKindOfClass:[ScoreWindow class]]) {
                    document = [window scoreDocument];
                    if ([document isKindOfClass:[ScoreView class]]) {
                        if ([document dirty]) {
                            [openScores addObject:window];
                        }
                        else {
                            [self doClose:document];
                            [window close];
                        }
                    }
                }
            }
            NSEnumerator *enum2 = [openScores reverseObjectEnumerator];
            while ((window = [enum2 nextObject])) {
                if ([window isKindOfClass:[ScoreWindow class]]) {
                     document = [window scoreDocument];
                    NSAlert *alert2 = [[NSAlert alloc] init];
                    [alert2 setMessageText:CLOSE];
                    [alert2 setInformativeText:[NSString stringWithFormat:@"%@ has changes. Save them?", [document scoreName]]];
                    [alert2 addButtonWithTitle:SAVE];
                    [alert2 addButtonWithTitle:DONT_SAVE];
                    [alert2 addButtonWithTitle:CANCEL];
                    [alert2 setAlertStyle:NSAlertStyleWarning];
                    NSModalResponse returnCode2 = [alert2 runModal];
                    if (returnCode2 == NSAlertFirstButtonReturn) {
                        if (![self modalSaveThisDocument:document]) return NSTerminateCancel;
                            [self doFinalClose:document];
                            [window close];
                    }
                    else if (returnCode2 == NSAlertSecondButtonReturn) {
                        [self doClose:document];
                        [window close];
                    }
                    else if (returnCode2 == NSAlertThirdButtonReturn) return NSTerminateCancel;
                }
            }
        }
         return NSTerminateNow;
    }
    else {  // nothing is dirty
        while ((window = [enum1 nextObject])) {
             if ([window isKindOfClass:[ScoreWindow class]]) {
                 document = [window scoreDocument];
                 if ([document isKindOfClass:[ScoreView class]]) {
                     [self doClose:document];
                     [window close];
                 }
             }
         }
         return NSTerminateNow;
    }
    return NSTerminateNow;
}
/***************************/
- (BOOL)windowShouldClose:(id)sender
{
	id documentView;
    if (!runAsDemo) {
		if ([sender isKindOfClass:[ScoreWindow class]]) {
			documentView = [sender scoreDocument];
			if ([documentView isKindOfClass:[ScoreView class]]) {
				if ([documentView dirty]) {
                    NSAlert *alert = [[NSAlert alloc] init];
                    [alert setMessageText:CLOSE];
                    [alert setInformativeText:[NSString stringWithFormat:@"%@ has changes. Save them?", [documentView scoreName]]];
                    [alert addButtonWithTitle:SAVE];
                    [alert addButtonWithTitle:DONT_SAVE];
                    [alert addButtonWithTitle:CANCEL];
                    [alert setAlertStyle:NSAlertStyleWarning];
                    NSModalResponse returnCode = [alert runModal];
                    if (returnCode == NSAlertFirstButtonReturn) {
                         if (![self modalSaveThisDocument:documentView]) return NO;
                         [self doClose:documentView];
                    }
                    else if (returnCode == NSAlertSecondButtonReturn) [self doClose:documentView];
                    else if (returnCode == NSAlertThirdButtonReturn) return NO;
				}
				else  [self doClose:documentView];
			}
		}
	}
	return YES;
}
/*******************************/
/* set the maincontrols tag to 0 and the toolbar control tags to -1 */
- (IBAction)hitPlay:(id)sender
{
    ScoreView *theScore = SCOREVIEW;
	NSInteger tag = 0;
	BOOL state = NO;
	BOOL transportOn = (transportController && [transportController isVisible]);
    if ([sender isKindOfClass:[NSMatrix class]]) sender = [sender selectedCell];
	state = [(NSButton *)sender state];
	tag = [(NSButton *)sender tag];
    if (theScore) {
        [theScore hideEditMenu];
        if (tag == TOOLBAR_TAG) {
            [playButtonOutlet setState:state];
			if (transportOn) [[transportController playButton] setState:state];
            if ([theScore tempPlay])
                [[theScore tempPlay] setState:state];
        }
        else if (tag == CONTROL_TAG) {
            if ([theScore toolPlay])
                [[theScore toolPlay] setState:state];
			if (transportOn) [[transportController playButton] setState:state];
            if ([theScore tempPlay])
                [[theScore tempPlay] setState:state];
        }
		else if (tag == TEMPVIEW_TAG) {
            [playButtonOutlet setState:state];
			if (transportOn) [[transportController playButton] setState:state];
            if ([theScore toolPlay])
                [[theScore toolPlay] setState:state];
		}
		else if (tag == TRANSPORT_TAG) {
            [playButtonOutlet setState:state];
            if ([theScore toolPlay])
                [[theScore toolPlay] setState:state];
            if ([theScore tempPlay])
                [[theScore tempPlay] setState:state];
		}
        playingScore = theScore;
        [pauseButtonOutlet setState:NO];
        if ([theScore toolPause]) [[theScore toolPause] setState:NO];
        if (state) {
            [player sendImmediateMessage:@"play" :theScore];
        }
        [theScore playAllVoicesFrom:[self playStart]];
    }
    else {
        [playButtonOutlet setState:NO];
	}
}
/*******************************/
- (IBAction)hitPause:(id)sender
{
    BOOL isPaused;
	BOOL transportOn = (transportController && [transportController isVisible]);
    if ([sender isKindOfClass:[NSMatrix class]]) sender = [sender selectedCell];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];	
    if ([player scorePlaying]) {
		isPaused = [player pausePlayback];
		if (!isPaused) {
			[pauseButtonOutlet setState:NO];
			if (transportOn) [[transportController pauseButton] setState:NO];
			if ([playingScore tempPause]) [[playingScore tempPause] setState:NO];
		}
        else {
            if (transportOn) [[transportController pauseButton] setState:YES];
            if ([playingScore tempPause]) [[playingScore tempPause] setState:YES];
        }
    }
	else {
		[pauseButtonOutlet setState:NO];
		if (transportOn) [[transportController pauseButton] setState:NO];
		if ([playingScore tempPause]) [[playingScore tempPause] setState:NO];
	}
}
/*******************************/
- (void)turnPlayFromOn
{
    ScoreView *theScore = SCOREVIEW;
	BOOL transportOn = (transportController && [transportController isVisible]);
	[stopButtonOutlet setState:YES];
	if ([theScore toolPlayFrom])
		[[theScore toolPlayFrom] setState:YES];
	if (transportOn) [[transportController playFromButton] setState:YES];
	if ([theScore tempPlayFrom])
		[[theScore tempPlayFrom] setState:YES];
//	stopListening();
	playingScore = theScore;
}
/*******************************/
- (void)forcePlayButtonsOff
{
    ScoreView *theScore = SCOREVIEW;
	BOOL transportOn = (transportController && [transportController isVisible]);
    if (theScore) {
		[playButtonOutlet setState:NO];
		[stopButtonOutlet setState:NO];
		if (transportOn) {
			[[transportController playButton] setState:NO];
			[[transportController playFromButton] setState:NO];
		}
		if ([theScore tempPlay]) [[theScore tempPlay] setState:NO];
		if ([theScore tempPlayFrom]) [[theScore tempPlayFrom] setState:NO];
		if ([theScore toolPlay])[[theScore toolPlay] setState:NO];
		if ([theScore toolPlayFrom]) [[theScore toolPlayFrom] setState:NO];
	}
}
/*******************************/
- (IBAction)hitPlayFrom:(id)sender	/* really playFrom */
{
    ScoreView *theScore = SCOREVIEW;
	NSInteger tag = 0;
	BOOL state = NO;
	BOOL transportOn = (transportController && [transportController isVisible]);
    if ([sender isKindOfClass:[NSMatrix class]]) sender = [sender selectedCell];
	state = [(NSButton *)sender state];
	tag = [(NSButton *)sender tag];
    if (theScore) {
        if (tag == TOOLBAR_TAG) {
            [stopButtonOutlet setState:state];
			if (transportOn) [[transportController playFromButton] setState:state];
            if ([theScore tempPlayFrom])
                [[theScore tempPlayFrom] setState:state];
        }
        else if (tag == CONTROL_TAG) {
            if ([theScore toolPlayFrom])
                [[theScore toolPlayFrom] setState:state];
			if (transportOn) [[transportController playFromButton] setState:state];
            if ([theScore tempPlayFrom])
                [[theScore tempPlayFrom] setState:state];
        }
		else if (tag == TEMPVIEW_TAG) {
            [stopButtonOutlet setState:state];
			if (transportOn) [[transportController playFromButton] setState:state];
            if ([theScore toolPlayFrom])
                [[theScore toolPlayFrom] setState:[(NSButton *)sender state]];
		}
		else if (tag == TRANSPORT_TAG) {
            [stopButtonOutlet setState:state];
            if ([theScore toolPlayFrom])
                [[theScore toolPlayFrom] setState:state];
            if ([theScore tempPlayFrom])
                [[theScore tempPlayFrom] setState:state];
		}
        playingScore = theScore;
        [pauseButtonOutlet setState:NO];
        if ([theScore toolPause]) [[theScore toolPause] setState:NO];
        if (state) {
            float beginBeatTime = [editor calcDurFrom:0 :0.0 to:[theScore cMeasure] :0.0 inScore:theScore];
            [player sendImmediateMessage:[NSString stringWithFormat:@"playFrom %.2f", beginBeatTime] :theScore];
        }
        [theScore playAllVoicesFrom:[theScore cMeasure]];
    }
    else {
        [stopButtonOutlet setState:NO];
    }
}
/*******************************/
/*******************************/
- (id)tempoOutlet
{
    return tempoOutlet;
}
/*******************************/
- (id)soloFormOutlet;
{
    return soloFormOutlet;
}
/*******************************/
- (id)soloOutlet
{
    return soloOutlet;
}
/*******************************/
- (id)solo2FormOutlet;
{
    return solo2FormOutlet;
}
/*******************************/
- (id)solo2Outlet
{
    return solo2Outlet;
}
/*******************************/
- (NSButton *)playButtonOutlet
{
    return playButtonOutlet;
}
/*******************************/
- (NSButton *)pauseButtonOutlet
{
    return pauseButtonOutlet;
}
/*******************************/
- (NSButton *)stopButtonOutlet
{
    return stopButtonOutlet;
}
/*******************************/
- (IBAction)changeArtPosition:(id)sender
{
    [editor changeArticulations:(int)[articulationPos selectedTag]
                               :[articulationOffset intValue]];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)clearArticulation:(id)sender
{
    [editor removeArticulations];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)addArticulation:(id)sender
{
    int which;
    int pos = (int)[articulationPos selectedTag];
    int distance = [articulationOffset intValue];
    if ([sender isKindOfClass:[NSMatrix class]]) which = (int)[sender selectedTag];
    else which = (int)[articulationOutlet selectedTag];
	if (which == -1) which = 0;
    [editor addArticulations:which :pos :distance];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)removeBrace:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter removeThisBrace:(int)[braceWhereOutlet selectedTag]];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)addBrace:(id)sender
{
    int tag = (int)[sender selectedTag];
    if ([(NSButton *)changeThisBraceOutlet state]) {
        [self changeBrace:tag];
    } 
    else {
        [SCOREVIEW undrawCursor];
        [formatter addNewBrace:tag
           :(int)[braceWhereOutlet selectedTag] :[braceStartOutlet intValue] - 1
           :[braceEndOutlet intValue] - 1];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/*******************************/
- (void)addOrChangeBraceWith:(int)type
{
    if ([(NSButton *)changeThisBraceOutlet state]) {
        [self changeBrace:type];
    } 
    else {
        [SCOREVIEW undrawCursor];
        [formatter addNewBrace:type
			:(int)[braceWhereOutlet selectedTag] :[braceStartOutlet intValue] - 1
			:[braceEndOutlet intValue] - 1];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}		
/*******************************/
#ifdef NA_VERSION_3
- (void)addBraceWith:(int)type
{
    [SCOREVIEW undrawCursor];
    [formatter addNewBrace:type
        :(int)[braceWhereOutlet selectedTag] :[braceStartOutlet intValue] - 1
        :[braceEndOutlet intValue] - 1];
    [SCOREVIEW drawCursor];	
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
#endif
/*******************************/
#ifdef NA_VERSION_2
- (IBAction)changeBrace:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter changeThisBrace:[braceTypeOutlet selectedTag]
                              :[braceWhereOutlet selectedTag]];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
#else
- (void)changeBrace:(int)type
{
    [SCOREVIEW undrawCursor];
    [formatter changeThisBrace:type :(int)[braceWhereOutlet selectedTag]];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
#endif
/*******************************/  /* MUST BE AFTER oldBeam */
- (id)nextBeam:(id)oldBeam
{
    id note;
    NSEnumerator *enum1 = [editList objectEnumerator];
    BOOL passedOld = NO;
	if (SCOREVIEW) {
		if (oldBeam == nil) passedOld = YES;
		while ((note = [enum1 nextObject])) {
			if (isAnyNoteOrRest([note routineCode])) {
				if ([note isBeamed] && [note isFirstNote]) {
					if ([note beam] == oldBeam) passedOld = YES;
					else if (passedOld) return [note beam];
				}
			}
		}
	}
    return nil;
}
/*******************************/
- (id)nextImage:(id)prevImage
{
    id note;
    NSEnumerator *enum1 = [editList objectEnumerator];
    BOOL passedOld = NO;
	if (SCOREVIEW) {
		if (prevImage == nil) passedOld = YES;
		while ((note = [enum1 nextObject])) {
			if (note == prevImage) passedOld = YES;
			else if (passedOld) return note;
		}
		if ([editList count]) return [editList objectAtIndex:0];
		else return nil;
	}
	return nil;
}
//- (int)midiPort
//{
//    return [[[preferences midiPortOutlet] selectedCell] tag];
//}
/*******************************/
- (BOOL)receiveMidi
{
    if (([self midiOn] || [self isMidiInputOn]) && midiProc == KEYBOARD) return YES;
    return NO;
}
/*******************************/
- (void)readDefaults
{

}
/*******************************/
- (void)setNewFont:(int)whichFont
{
    newFont = whichFont;
}
/*******************************/
- (IBAction)changeTheLyricFont:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor changeLyrics:[preferences lyricFont]];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)linkLyrics:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor linkLyrics];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [SCOREVIEW drawCursor];
}
/*******************************/
- (IBAction)underscoreLyrics:(id)sender;
{
    [SCOREVIEW undrawCursor];
    [editor extendUnderscore];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
//	[SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
}
/*******************************/
- (IBAction)forceAccidental:(id)sender
{
//    [SCOREVIEW undrawCursor];
    [editor doForceAccidental];
//    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)unforceAccidental:(id)sender
{
//    [SCOREVIEW undrawCursor];
    [editor doUnforceAccidental];
//    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)slurNotes:(id)sender
{
    [SCOREVIEW undrawCursor];
    if ([editList count] > 1) [editor smartSlur];
    else [editor editSlurLastNote];
     [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/    
-(void)windowWillClose:(NSNotification *)notification
{
    NSWindow *theWindow = [notification object];
	if ([theWindow isKindOfClass:[ScoreWindow class]]) {
	}
	else if ([gfwdController gfwdEditorPanel] == theWindow) {
		if ([self scoreView]) [[self scoreView] updateGFWDsThisPage];
	}
    else if (clavier && [clavier window] == theWindow) {
        [[tbpAll cellWithTag:KEYBOARD_PANEL] setIntValue:0];
    }
    else if (lyricPanel && (NSWindow *)lyricPanel == theWindow) {
        [[tbpAll cellWithTag:LYRIC_PANEL] setIntValue:0];
    }
    else if ([newMidiRecorder window] == theWindow) {
        [[tbpAll cellWithTag:MIDI_PANEL] setIntValue:0];
    }
    else if ([preferences prefsPanel] == theWindow) {
        [[tbpAll cellWithTag:PREFERENCE_PANEL] setIntValue:0];
    }
    else if (commandList && commandList == theWindow) {
        [[tbpAll cellWithTag:IMAGE_LIST_PANEL] setIntValue:0];
    }
    else if (copyTypesPanel && copyTypesPanel == theWindow) {
        [[tbpAll cellWithTag:COPY_TYPES_PANEL] setIntValue:0];
    }
    else if (textLibraryPanel && (NSWindow *)textLibraryPanel == theWindow) {
        [[tbpAll cellWithTag:TEXT_LIB_PANEL] setIntValue:0];
    }
    else if (guidoPanel && guidoPanel == theWindow) {
        [[tbpAll cellWithTag:GUIDO_PANEL] setState:0];
    }
    else if (panicPanel && panicPanel == theWindow) {
        [[tbpAll cellWithTag:PANIC_PANEL] setIntValue:0];
    }
    else if (overviewPanel && overviewPanel == theWindow) {
        [[tbpAll cellWithTag:OVERVIEW_PANEL] setIntValue:0];
    }
    else if (newMidiRecorder && [newMidiRecorder window] == theWindow) {
        [[tbpAll cellWithTag:RECORDER_PANEL] setIntValue:0];
    }
    else if (extractPanel && (NSWindow *)extractPanel == theWindow) {
        [[tbpAll cellWithTag:EXTRACT_PANEL] setIntValue:0];
    }
    else if (docSizePanel && docSizePanel == theWindow) {
        [[tbpAll cellWithTag:DOC_SIZE_PANEL] setIntValue:0];
    }
    else if (spacingPanel && (NSWindow *)spacingPanel == theWindow) {
        [[tbpAll cellWithTag:STAFF_SPACING_PANEL] setIntValue:0];
    }
    else if (midiPortsPanel && (NSWindow *)midiPortsPanel == theWindow) {
        [[tbpAll cellWithTag:MIDI_PORT_PANEL] setIntValue:0];
    }
    else if ([dlsController  audioUnitPanel] && (NSWindow *)[dlsController audioUnitPanel] == theWindow) {
		[[tbpAll cellWithTag:AUDIO_UNIT_PANEL] setIntValue:0];
    }
    else if (extendedNoteController && [extendedNoteController extendedNotePanel] && (NSWindow *)[extendedNoteController extendedNotePanel] == theWindow) {
		[[tbpAll cellWithTag:EXTENDED_NOTE_PANEL] setIntValue:0];
    }
    else if (theWindow == [NSFontPanel sharedFontPanel]) {
        newFont = TEXT_FONT;
    }
}
/*******************************/
/***  PUT DOCUMENT SPECIFIC DATA IN CONTROL PANEL HERE ***/
- (void)windowDidBecomeMain:(NSNotification *)notification
{
    ScoreWindow *theWindow = [notification object];
	if ([theWindow isKindOfClass:[ScoreWindow class]]) {
		[self updateControls:[theWindow scoreDocument]];
		if (noteHeadView) [noteHeadView updateFromScore:self];
	}
}
/*******************************/
- (void)updateControls:(id)fromScore
{	
    float imageSize;
    float tValue;
    if ([fromScore isKindOfClass:[ScoreView class]]) {
        imageSize = [fromScore currentImageSize];
        if (imageSize < MINIMUM_POINTSIZE) imageSize = STANDARD_POINTSIZE;
        
        [fromScore setAllControls];
        
        
        tValue = [fromScore scoreTempo];
        [fromScore updateTempo:tValue];
        
		if (hotButton < 4) [fromScore setHotButton:hotButton];
        [imageView setImageSizeTo:(int)imageSize];
        [self alterScale:[fromScore pageScale]];
		
	      [fromScore transferMidiSettings];  // still load the soundfonts...
		
		
        [self transferPercussionMapFrom:[fromScore getPercussionMap]];
		
		[fromScore syncToGFWDEditor];
		
        [self doOverview];
        [chooser clearPrevLyric];
        [self updateStaffNumbers:[[fromScore vABar] gStaffNum]];
        if ([fromScore shouldDrawButtons]) [hideButtonsMenu setTitle:@"Hide All Buttons"];
        else [hideButtonsMenu setTitle:@"Show All Buttons"];
        if (clavier) [[clavier window] setNextResponder:fromScore];
        if (whatFlag == INSERT_TEXT || whatFlag == INSERT_DIM || whatFlag == INSERT_MAX || whatFlag >= INSERT_FWD) {
             [fromScore addTextToView];
        }
        if ([[fromScore undoer] canUndo]) {
            [controllerUndoOutlet setEnabled:YES];
            [undoMenu setEnabled:YES];
        }
        else {
            [controllerUndoOutlet setEnabled:NO];
            [undoMenu setEnabled:NO];
        }
        if ([[fromScore undoer] canRedo]) {
            [controllerRedoOutlet setEnabled:YES];
            [redoMenu setEnabled:YES];
        }
        else {
            [controllerRedoOutlet setEnabled:NO];
            [redoMenu setEnabled:NO];
        }
		if ([fromScore hasVerticalRuler]) {
			[[NSApp rulerMenu] setTitle:@"Hide Rulers"];
			[showRulerButton setState:YES];
		}
		else {
			[[NSApp rulerMenu] setTitle:@"Show Rulers"];
			[showRulerButton setState:NO];
		}
    }
}
/*******************************/
- (NSPrintInfo *)printInfo
{
    if ([SCOREVIEW isKindOfClass:[ScoreView class]]) 
        return [SCOREVIEW printInfo];
    else {
         return [NSPrintInfo sharedPrintInfo];
    }
}
/*******************************/
- (void)windowDidResignMain:(NSNotification *)notification
{
//    NSLog(@"window resign");
    NSWindow *theWindow = [notification object];
    id documentView;
    if ([theWindow isKindOfClass:[ScoreWindow class]]) {
        documentView = [(ScoreWindow *)theWindow scoreDocument];
        if ([documentView isKindOfClass:[ScoreView class]]) {
            [documentView syncFromGFWDEditor];
            [tupletView clearTuplet:self];
            [gfwdNoteController clearData:self];

            if (clavier) [[clavier window] setNextResponder:nil];
            if (whatFlag == INSERT_TEXT || whatFlag == INSERT_DIM || whatFlag == INSERT_MAX || whatFlag >= INSERT_FWD) {
                [[theWindow contentView] removeTextFromView];
            }
        }
    }
}
/*******************************/
- (IBAction)shiftImages:(id)sender
{
    float distance = [shiftDistance floatValue];
    int direction = (int)[shiftDirection selectedTag];
    int which = (int)[shiftWhich selectedTag];
    int clear = (int)[(NSButton *)shiftClearImages state];
    [SCOREVIEW undrawCursor];
    [editor doShift:distance * direction :clear :which];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)changeVoice:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor switchVoice:(int)[[SCOREVIEW stemDirOutlet] selectedTag]];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (void)incrementVoice
{
    int cVoice, nVoice;
    if ([SCOREVIEW isKindOfClass:[ScoreView class]]) {
        cVoice = (int)[[SCOREVIEW stemDirOutlet] selectedTag];
        nVoice = (cVoice + 1) % [SCOREVIEW voicesPerStaff];
        [[SCOREVIEW stemDirOutlet] selectCellWithTag:nVoice];
        [SCOREVIEW scoreSetStemDir:(int)[[SCOREVIEW stemDirOutlet] selectedTag]];
    }
}
/*******************************/
- (void)flashError
{
    [errorButton setState:YES];
}
/*******************************/
- (id)activityText
{
#ifdef NA_VERSION_2
	return activityText;
#else
    ScoreView *theScore = [self scoreView];
    if (theScore) return [theScore newUndoDisplay];
    else return nil;
#endif
}
/*******************************/
- (void)clearActivityText
{
    [[self activityText] setStringValue:@"No Undo"];
}
/*******************************/
- (void)showLoading:(int)theVersion
{
    char loading[32];
    sprintf(loading,"Loading file version %d", theVersion);
    [[self activityText] setStringValue:[NSString stringWithUTF8String:loading]];
    [[self activityText] display];
}
/*******************************/
- (IBAction)changeStaffAssociation:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor doChangeStaff];
    [SCOREVIEW drawCursor];
}
/*******************************/
- (IBAction)setToVoice:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor doChangeVoice];
    [SCOREVIEW drawCursor];
}
/*******************************/
- (IBAction)buildGraceChord:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor doBuildGraceChord];
//	[SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
}	
/*******************************/
- (IBAction)buildChord:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor doBuildChord];
//	[SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
}	
/*******************************/
- (IBAction)toggleGrid:(id)sender
{
    if (gridOn) {
        gridOn = NO;
        [gridMenu setTitle:@"Grid On"];
    }
    else {
        gridOn = YES;
        [gridMenu setTitle:@"Grid Off"];
    }
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (BOOL)gridOn
{
    return gridOn;
}
/*******************************/
- (IBAction)changeRhythm:(id)sender
{
    if ([sender isKindOfClass:[NSMatrix class]]) 
        [editor changeRhythmTo:(int)[sender selectedTag]];
    else [editor changeRhythmTo:(int)[rhythmOutlet selectedTag]];
	[[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)changeDot:(id)sender
{
    [SCOREVIEW undrawCursor];
    switch([(NSButton *)sender tag]) {
        case ADD_A_DOT:
            [editor editAddDot]; break;
        case REMOVE_A_DOT:
            [editor editRemoveDot]; break;
    }
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
#ifdef NA_VERSION_3
- (void)doChangeDotWith:(int)which
{
    switch(which) {
        case ADD_A_DOT:
            [editor editAddDot]; break;
        case REMOVE_A_DOT:
            [editor editRemoveDot]; break;
    }
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
#endif
/*******************************/
- (IBAction)changeNotehead:(id)sender
{
    [editor changeNoteheadTo:(int)[noteheadOutlet selectedTag]];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)toggleNotehead:(id)sender
{
    NSMutableArray *imageList = [self editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
	id image;
    [editor setEraseRect:imageList inScore:SCOREVIEW]; 
    [[self undoer] setUndoType:CHANGE_NOTEHEAD];
    [[self undoer] emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [[self undoer] saveCopy:image];
			if ([image headType] == NO_HEAD) [image setHeadType:NORMAL_HEAD];
			else [image setHeadType:NO_HEAD];
        }
    }
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:imageList];
}	
/*******************************/
#ifdef NA_VERSION_3
- (void)setNoteheadTo:(int)type
{
    [editor changeNoteheadTo:type];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
#endif
/*******************************/
- (IBAction)removeTuplet:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor editRemoveTuplet];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)shiftAccidental:(id)sender
{
	NSInteger tag = [(NSButton *)sender tag];
    [SCOREVIEW undrawCursor];
	if ([sender isKindOfClass:[NSMatrix class]]) tag = [sender selectedTag];
    [editor doShiftAccidental:(int)tag];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
#ifdef NA_VERSION_2
- (BOOL)alignmentOn
{
    return [alignmentOutlet state];
}
#endif
/*******************************/
#ifdef NA_VERSION_2
- (BOOL)autoIncrement
{
    return [incrementOutlet state];
}
#endif
/*******************************/
#ifdef NA_VERSION_2
- (IBAction)togglePageTurn:(id)sender
{
    autoPageTurns = [sender state];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
#endif
/*******************************/
#ifdef NA_VERSION_2
- (BOOL)autoPageTurns
{
    return autoPageTurns;
}
#endif
/*******************************/
- (IBAction)toggleIncrement:(id)sender
{
#ifdef NA_VERSION_2
	if ([sender isKindOfClass:[NSMenuItem class]]) {
		[incrementOutlet setState:![incrementOutlet state]];
	}
	[[NSApp mainWindow] makeKeyAndOrderFront:self];
#else
	if (SCOREVIEW) {
		if ([sender isKindOfClass:[NSMenuItem class]]) {
			[[SCOREVIEW incrementOutlet] setState:![(NSButton *)[SCOREVIEW incrementOutlet] state]];
		}
		[SCOREVIEW doCache:[[SCOREVIEW vABar] bounds]];
	}
#endif	
}	
/*******************************/
- (void)forceAlignmentBar:(BOOL)onOrOff
{
#ifdef NA_VERSION_2
    [alignmentOutlet setState:onOrOff];
    if (onOrOff) {
        [SCOREVIEW setCursor];
        [SCOREVIEW drawCursor];
    }
    else [SCOREVIEW undrawCursor];		
#else
    if (SCOREVIEW) {
		[[SCOREVIEW alignmentOutlet] setState:onOrOff];
		if (onOrOff) {
			[SCOREVIEW setCursor];
			[SCOREVIEW drawCursor];
		}
		else [SCOREVIEW undrawCursor];
	}
#endif
}
/*******************************/
- (IBAction)toggleAlignment:(id)sender
{
#ifdef NA_VERSION_2
	if ([sender isKindOfClass:[NSMenuItem class]]) {
		[alignmentOutlet setState:![alignmentOutlet state]];
	}
    if (SCOREVIEW) {
        [SCOREVIEW setCursor];
        [SCOREVIEW doCache:[[SCOREVIEW vABar] bounds]];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
#else
    if (SCOREVIEW) {
		if ([sender isKindOfClass:[NSMenuItem class]]) {
			[[SCOREVIEW alignmentOutlet] setState:![(NSButton *)[SCOREVIEW alignmentOutlet] state]];
		}
        [SCOREVIEW setCursor];
        [SCOREVIEW doCache:[[SCOREVIEW vABar] bounds]];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
#endif
}
/*******************************/
- (void)setCPState:(BOOL)newState
{
    controlPointsOn = newState;
}
/*******************************/
- (BOOL)controlPointsOn
{
    return controlPointsOn;
}
/*******************************/
- (IBAction)shiftDot:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor doShiftDot:(int)[(NSButton *)sender tag]];
//	[SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}	
/*******************************/
- (IBAction)changeSpacing:(id)sender
{
    float dist = ((int)([numLedgersOutlet floatValue] * 2.0)) / 2.0;
    [SCOREVIEW undrawCursor];
    [editor doChangeSpacing:(int)[changeSpacingType selectedTag]
                           :(int)[spacingWhereOutlet selectedTag] :dist];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
}
/*******************************/
- (IBAction)setSpacingDistance:(id)sender
{
    float rounded = ((int)([sender floatValue] * 2.0)) / 2.0;
    [numLedgersOutlet setFloatValue:rounded];
}
/***************************/
- (void)setDefaultFont:(int)theFont
{
    if (defaultFont != theFont) {
        defaultFont = theFont;
        [DRAWER newLoadFontGlyphs:defaultFont];
        if (SCOREVIEW) {
            [SCOREVIEW undrawCursor];
            [SCOREVIEW clearCache];
            [SCOREVIEW flushCache];
            [SCOREVIEW drawCursor];
        }
    }
}
/*******************************/
- (IBAction)changeStaffType:(id)sender
{
    [formatter doChangeStaff:[staffView staffType]
        :[staffNumberOutlet intValue] 
        :(int)[staffWhereOutlet selectedTag]
		:(int)[changeFromCursorOutlet selectedTag] :(int)[staffLineDashOutlet selectedTag]];
}
/***************************/
- (IBAction)addGraceSlash:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor doAddSlash];
    [SCOREVIEW drawCursor];	
}
/***************************/
- (IBAction)removeGraceSlash:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor doRemoveSlash];
    [SCOREVIEW drawCursor];
}
/***************************/
- (IBAction)showInspectorPanel:(id)sender
{
#ifdef NA_VERSION_2
	if ([inspectorPanel isVisible]) [inspectorPanel orderOut:self];
    else [inspectorPanel orderFront:sender];
#else
	if ([editPanel isVisible]) [editPanel orderOut:self];
    else [editPanel orderFront:sender];
#endif
}
/***************************/
- (id)beamView
{
    return beamView;
}
/***************************/
- (IBAction)changeLineWidth:(id)sender
{
    float roundVal = ((float)((int)([sender floatValue] * 4.0))) / 4.0;
    [lineWidthField setFloatValue:roundVal];
}
/*******************************/
- (float)lineWidth
{
    return [lineWidthField floatValue];
}
/*******************************/
- (float)fillGray
{
    CGFloat gray;
    [[[fillColor color] colorUsingColorSpace:[NSColorSpace genericGrayColorSpace]] getWhite:&gray alpha:NULL];
    return (float)gray;
}
/*******************************/
- (float)lineGray
{
    CGFloat gray;
    [[lineColor color] getWhite:&gray alpha:NULL];
    return (float)gray;
}
/*******************************/
- (NSColor *)lineColor
{	
    NSColor *theColor = [lineColor color];
    return theColor;
}
/*******************************/
- (NSColor *)getTextColor
{	
    NSColor *theColor = [textFillColor color];
    return theColor;
}
/*******************************/
- (NSColor *)fillColor
{	
    NSColor *theColor = [fillColor color];
    return theColor;
}
/*******************************/
- (float)textGray
{
    CGFloat gray;
    [[textFillColor color] getWhite:&gray alpha:NULL];
    return (float)gray;
}
/*******************************/
- (float)fillAlpha
{
    CGFloat alpha, gray;
    [[fillColor color] getWhite:&gray alpha:&alpha];
    return (float)alpha;
}
/*******************************/
- (int)fillMethod
{
    return (int)[rectMethodOutlet selectedTag];
}
/***************************/
- (id)staffNumberOutlet
{
    return staffNumberOutlet;
}
/***************************/
- (IBAction)doGraphics:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor alterGraphics:[self fillMethod] :[self lineColor] :[self fillColor] :[self getTextColor]];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (void)resetTSView
{
    MeasureInfo *mInfo;
    if (SCOREVIEW) {
        mInfo = [[SCOREVIEW mInfoList] objectAtIndex:[SCOREVIEW cMeasure]];
        [changeSpineOutlet setIntValue:0];
        [tSToMeasureOutlet setIntValue:[SCOREVIEW cMeasure] + 1];
        [tSViewOutlet setInitialValues:[mInfo numBeats] :[mInfo typeBeats]];
    }
}
/***************************/
- (void)resetMTSView
{
    MeasureInfo *mInfo;
    if (SCOREVIEW) {
        mInfo = [[SCOREVIEW mInfoList] objectAtIndex:[SCOREVIEW cMeasure]];
        [changeSpineMOutlet setIntValue:0];
#ifdef NA_VERSION_2
        [mtsToMeasureOutlet setIntValue:[SCOREVIEW cMeasure] + 1];
#else
        [tSToMeasureOutlet setIntValue:[SCOREVIEW cMeasure] + 1];
#endif
        [mtsViewOutlet setInitialValues:[mInfo encodeNum] :[mInfo encodeDenom]];
    }
}
/***************************/
- (void)setBeatGroupView
{
    MeasureInfo *mInfo;
    if (SCOREVIEW) {
        mInfo = [[SCOREVIEW mInfoList] objectAtIndex:[SCOREVIEW cMeasure]];
        [beatGroupView setValuesWith:mInfo];
    }
}
/***************************/
- (IBAction)setJustification:(id)sender
{
    [formatter changeJust:(int)[staffLabelsWhereOutlet selectedTag]
                         :(int)[justifyOutlet selectedTag]];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)deleteLastPage:(id)sender
{
    int lPage;
    NSNumber *savePage;
    ScoreView *score = SCOREVIEW;
    if ([score isKindOfClass:[ScoreView class]]) {
        lPage = (int)[[score pageList] count] - 1;
        if (lPage > 0) {
            savePage = [NSNumber numberWithInt:lPage];
            NSAlert *alert = [[NSAlert alloc] init];
            [alert setMessageText:@"Delete Page"];
            [alert setInformativeText:DELETEPAGE_STRING];
            [alert addButtonWithTitle:DELETE_ANYWAY];
            [alert addButtonWithTitle:DONT_DELETE];
            [alert setAlertStyle:NSAlertStyleWarning];
            [alert beginSheetModalForWindow:score.window completionHandler:^(NSModalResponse returnCode) {
                if (returnCode == NSAlertFirstButtonReturn) {
                    [SCOREVIEW deletePage:lPage];    // should be passed as lpage
                    [self->lastPageOutlet setIntValue:[SCOREVIEW lastPage]];
                    [self->lastMeasureOutlet setIntValue:[SCOREVIEW lastMeasure]];
                    [SCOREVIEW checkCautionaryTimeSigs];
                    [SCOREVIEW checkCautionaryKeySigs];
                    [SCOREVIEW setTitle]; // update the window title bar
                    [[SCOREVIEW window] makeKeyAndOrderFront:self];
                    [SCOREVIEW setCursor];
                }
            }];
        }
  	}
}
- (IBAction)deleteAllPages:(id)sender
{
    NSNumber *savePage;
    ScoreView *score = SCOREVIEW;
	int afterPage = [deleteAllPagesOutlet intValue];
    int lPage = (int)[[score pageList] count] - 1;
	if (afterPage > 0 && lPage >= afterPage) {
        savePage = [NSNumber numberWithInt:afterPage];
        NSAlert *alert = [[NSAlert alloc] init];
         [alert setMessageText:@"Delete Page"];
         [alert setInformativeText:DELETEPAGE_STRING];
         [alert addButtonWithTitle:DELETE_ANYWAY];
         [alert addButtonWithTitle:DONT_DELETE];
         [alert setAlertStyle:NSAlertStyleWarning];
         [alert beginSheetModalForWindow:score.window completionHandler:^(NSModalResponse returnCode) {
            if (returnCode == NSAlertFirstButtonReturn) {
                for (int i = lPage; i >= afterPage; --i) [score deletePage:i];
                [self->lastPageOutlet setIntValue:[score lastPage]];
                [self->lastMeasureOutlet setIntValue:[score lastMeasure]];
                [score checkCautionaryTimeSigs];
                [score checkCautionaryKeySigs];
                [score setTitle]; // update the window title bar
                [[score window] makeKeyAndOrderFront:self];
                [score setCursor];
            }
        }];
	}
}
/***************************/
/***************************/
- (id)labelJustOutlet
{
    return [preferences labelJustOutlet];
}
/***************************/
- (id)showFirstOutlet
{
    return showFirstOutlet;
}
/***************************/
- (void)setDeletePage
{
	if (SCOREVIEW) {
		[lastPageOutlet setIntValue:[SCOREVIEW lastPage]];
		[lastMeasureOutlet setIntValue:[SCOREVIEW lastMeasure]];	
	}
}
/***************************/
- (NSCursor *)crossCursor
{
    return myCrossCursor;
}
/*******************************/
- (NSCursor *)noteCursor
{
    return noteCursor;
}
/*******************************/
- (NSCursor *)moveCursor
{
    return moveCursor;
}
/***************************/
- (NSCursor *)pencilCursor
{
    return pencilCursor;
}
/*******************************/
- (IBAction)removeTremolo:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor removeTrem];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)addTremolo:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor addTrem:(int)[tremTypeOutlet selectedTag]];
//	[SCORE setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)adjustTremolo:(id)sender
{
    int dir = (int)[sender selectedTag];
    [SCOREVIEW undrawCursor];
    [editor adjustTrem:dir];
//	[SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)forceTremolo:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor forceTrem:(int)[tremTypeOutlet selectedTag]];
//	[SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)bringToFront:(id)sender
{
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    [SCOREVIEW undrawCursor];
    while ((image = [enum1 nextObject])) {
        if (isADrawOrImportGraphic([image routineCode])) {
            [image setAtFront:YES];
        }
    }
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}	
/*******************************/
- (IBAction)sendToBack:(id)sender
{
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    [SCOREVIEW undrawCursor];
    while ((image = [enum1 nextObject])) {
		if (isADrawOrImportGraphic([image routineCode])) {
           [image setAtFront:NO];
        }
    }
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/*******************************/
- (id)qlistWhatOutlet
{
    if (!qlistWhatOutlet) {
        [[NSBundle mainBundle] loadNibNamed:@"QList" owner:self topLevelObjects:nil];
//        if (qListObjects) [qListObjects retain];
        [qlistPanel setFrameAutosaveName:@"QListPanel"];
        [qlistPanel setDelegate:self];
    }
    return qlistWhatOutlet;
}
/*******************************/
- (id)qlistTimeOutlet
{
    if (!qlistTimeOutlet) {
        [[NSBundle mainBundle] loadNibNamed:@"QList" owner:self topLevelObjects:nil];
        [qlistPanel setFrameAutosaveName:@"QListPanel"];
        [qlistPanel setDelegate:self];
    }
    return qlistTimeOutlet;
}
/*******************************/
- (BOOL)useScoreTempo
{
    return [useScoreTempo intValue];
}
/*******************************/
- (BOOL)includeQListDelta
{
    return [deltaTimeOutlet intValue];
}
/*******************************/
- (BOOL)shouldGenerateExplode
{
    return [generateExplode intValue];
}
/*******************************/
- (int)isSolidOrDashed
{
    return (int)[dottedLineOutlet selectedTag];
}
static int reorderedArray [NUM_LINE_TYPES] =
{
    NORMAL_LINE, ARROW, DOUBLE_ARROW, GLISS_LINE, GLISS_ARROW, BRACKET_SINGLE,
    BRACKET_ABOVE, BRACKET_BELOW, TUPLET_ABOVE, TUPLET_BELOW,  BRACKET_SINGLE_UP, BRACKET_SINGLE_LEFT,
    EVAN_ABOVE,  EVAN_BELOW, FIRST_END, SECOND_END, NO_END, OTHER_END,
    EIGHT_ABOVE, EIGHT_BELOW, FIFTEEN_ABOVE, FIFTEEN_BELOW,
    PED_DOWN_UP, PED_START, PED_END, PED_MID_END, PED_MID_ARROW,
    SQUIGGLE1, SQUIGGLE2, SQUIGGLE3, SQUIGGLE4, SQUIGGLE5, SQUIGGLE6
};
/*******************************/
- (int)getLineType
{
    return reorderedArray[[lineTypeOutlet intValue]];
}
/*******************************/
- (int)lineType
{
    return [self getLineType];
}
/*******************************/
- (IBAction)changeLineType:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor alterLines:[self getLineType] :[self isSolidOrDashed]];
    //	[SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
- (IBAction)doLineWidth:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor alterLineWidth:[self lineWidth]]; 
//	[SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (BOOL)copyTypeAt:(int)whichType
{
    if (copyTypesPanel == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"CopyTypes" owner:self topLevelObjects:nil];
//        if (copyTypesObjects) [copyTypesObjects retain];
        [copyTypesPanel setFrameAutosaveName:@"CopyTypesPanel"];
        [copyTypesPanel setDelegate:self];
    }
    NSCell *aCell = [copyTypes cellWithTag:whichType];
    if (aCell) return [aCell state];
    else return NO;
}
/***************************/
- (BOOL)shouldPlayMax
{
    return [(NSButton *)[preferences playMaxOutlet] state];
}
/***************************/
- (IBAction)selectPage:(id)sender
{
    if ([SCOREVIEW isKindOfClass:[ScoreView class]]) {
        [[SCOREVIEW pageView] selectEntirePage];
    }
}
/***************************/
- (IBAction)selectDocument:(id)sender
{
    if ([SCOREVIEW isKindOfClass:[ScoreView class]]) {
        [[SCOREVIEW pageView] removeEditRect];
        [editor collectAllImagesBeginning:0 :-1.0];
        [[SCOREVIEW pageView] graySelectedNotes];
        [SCOREVIEW updateCache];	// OR setNeedsDisplay...
    }
}
/***************************/
- (NSPanel *)controlPanel
{
    return controlPanel;
}
/***************************/
- (float)firstBeatDistance
{
  return [[preferences firstBeatPosOutlet] floatValue];

}
/***************************/
- (float)exMarginTop
{
    return [exMarginTOutlet floatValue] * measureDiv[measurementUnit];
}
/***************************/
- (float)exMarginBottom
{
    return [exMarginBOutlet floatValue] * measureDiv[measurementUnit];
}
/***************************/
- (float)exMarginLeft
{
    return [exMarginLOutlet floatValue] * measureDiv[measurementUnit];
}
/***************************/
- (float)exMarginRight
{
    return [exMarginROutlet floatValue] * measureDiv[measurementUnit];
}
/***************************/
- (IBAction)exStavesPer:(id)sender
{
    [exSPSOutlet setIntValue:[sender intValue]];
    [self exCalcDistance:self];
}
/***************************/
- (IBAction)exImageSize:(id)sender
{
    if ([sender isKindOfClass:[NSSlider class]]) {
        [exImageSizeOutlet setIntValue:[sender intValue]];
    }
    [self exCalcDistance:self];
}
/***************************/
- (IBAction)exSetOrientation:(id)sender
{
    exOrientation = (int)[sender selectedTag];
    if (exOrientation == NSPaperOrientationLandscape) {
        [exLandscapeButton setState:YES];
        [exPortraitButton setState:NO];
    }
    else {
        [exLandscapeButton setState:NO];
        [exPortraitButton setState:YES];
    }
    [self exCalcPaperSize];
    [self exCalcDistance:self];
}
/***************************/
- (void)exCalcPaperSize
{
    float mMul = measureDiv[measurementUnit];
    float red = 100.0/(float)exPrintReduction;
	if (exPaperSelection == CUSTOMSIZE) {
		paperWidthArray[exPaperSelection] = (int)([setupControl customSizeWidth] * 72.0);
		paperHeightArray[exPaperSelection] = (int)([setupControl customSizeHeight] * 72.0);
	}
    if (exOrientation == NSPaperOrientationPortrait) {
        exPaperSize.width = (float)paperWidthArray[exPaperSelection];
        exPaperSize.height = (float)paperHeightArray[exPaperSelection];
    }
    else {
        exPaperSize.width = (float)paperHeightArray[exPaperSelection];
        exPaperSize.height = (float)paperWidthArray[exPaperSelection];
    }
    [exPageSizeWOutlet setFloatValue:quarterRound(exPaperSize.width/mMul*red)];
    [exPageSizeHOutlet setFloatValue:quarterRound(exPaperSize.height/mMul*red)];
}
/***************************/
- (IBAction)exSetPrintReduction:(id)sender
{
    exPrintReduction = [sender intValue] * 2;
    [exPrintDisplay setIntValue:exPrintReduction];
    [self exCalcPaperSize];
    [self exCalcDistance:self];
}
/***************************/
- (IBAction)exSetPaperSize:(id)sender
{
    exPaperSelection = (int)[sender selectedTag];
    [self exCalcPaperSize];
    [self exCalcDistance:self];
}
/***************************/
- (IBAction)exCalcDistance:(id)sender
{
    float docH, tStaves, iSize, halfLedgers;
    int numStaves;
    if ([sender isKindOfClass:[NSSlider class]]) {
        [exSPPOutlet setIntValue:[sender intValue]];
    }
//    iSize = 24.0;
	iSize = (float)[exImageSizeOutlet intValue];
    numStaves = [exSPPOutlet intValue] * [exSPSOutlet intValue];
    docH = (([exPageSizeHOutlet floatValue] - [exMarginTOutlet floatValue]) - [exMarginBOutlet floatValue]) * measureDiv[measurementUnit];
    tStaves = (float)(numStaves * iSize);
    halfLedgers = khRound(((docH - tStaves) / (numStaves - 1)) / (iSize / 8));
    [exDistanceOutlet  setFloatValue:(halfLedgers * .5)];
}

/*******************************/
- (int)countImagesInMeasure:(int)mNum :(int)numStaves in:(id)oldScore :(BOOL)willCompress
{
    register int i;
    NSEnumerator *enum1, *enum2;
    id aVoice, image;
    int vNum, gNum;
    int nCount;
    int minImages = [emptyMeasuresOutlet intValue];
    int maxCount = 0;
    if (mNum < [[oldScore mInfoList] count]) {
        for (i = 0; i < numStaves; i++) {
            vNum = [oldScore getGNumArrayAt:i] * [oldScore voicesPerStaff];
            gNum = [oldScore getGNumArrayAt:i];
            nCount = 0;
            enum1 = [[oldScore voices] objectEnumerator];
            while ((aVoice = [enum1 nextObject])) {
                 enum2 = [[[aVoice objectAtIndex:mNum] noteList] objectEnumerator];
                 while ((image = [enum2 nextObject])) {
                    if (isAnyNoteOrRestOrCypher([image routineCode])) {
                        if ([[image staffAssoc] gStaffNum] == gNum) nCount++;
                    }
                }
            }
            if (nCount > maxCount) maxCount = nCount;
        }
    }
	if (maxCount == 0 && willCompress) return 1;  // this could even be 0.5....
    if (maxCount < minImages) maxCount = minImages;
    return maxCount;
}			
/***************************/
- (IBAction)doExtract:(id)sender
{
    [extracter extractPart:[exPageSizeWOutlet floatValue] *
    measureDiv[measurementUnit]
                          :[exPageSizeHOutlet floatValue] * measureDiv[measurementUnit]
                          :[exImageSizeOutlet intValue]
                          :[exSPPOutlet intValue]
                          :[exSPSOutlet intValue]
                          :[exStaffIDOutlet intValue] - 1];
}
/***************************/
- (int)exBraceType
{
    return exBraceArray[[exBraceOutlet selectedTag]];
}
/***************************/
- (int)exLabelType
{
    return (int)[exLabelOutlet selectedTag];
}
/***************************/
- (id)exCalcMeasuresOutlet
{
    return exCalcMeasuresOutlet;
}
/***************************/
- (id)exCompressRestsOutlet
{
    return exCompressRestsOutlet;
}
/***************************/
- (float)exDistanceBetween
{
    return ([exDistanceOutlet floatValue] * [exImageSizeOutlet intValue]) / 4;
}
/***************************/
- (int)exDensity
{
    // return densityArray[[exDensityOutlet selectedTag]];
    return [densityField intValue];
}
/***************************/
- (int)exCreateType
{
    return (int)[exCreateOutlet selectedTag];
}
/***************************/
- (IBAction)measureRests:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor editBuildMRests];
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [SCOREVIEW drawCursor];
}
/***************************/
- (IBAction)expandMeasureRests:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor editExpandMeasureRests:editList];
    [editor setRedrawMeasures:editList];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [SCOREVIEW drawCursor];	
}
/***************************/
- (IBAction)undo:(id)sender
{
    ScoreView *theScore = SCOREVIEW;
    if (theScore) {
        [[theScore undoer] undoLast];
    }
}
/***************************/
- (id)undoer
{
    ScoreView *theScore = SCOREVIEW;
    if (theScore) {
        return [theScore undoer];
    }
    return nil;
}
/***************************/
- (IBAction)redo:(id)sender
{
    ScoreView *theScore = SCOREVIEW;
    if (theScore) {
        [[theScore undoer] redoLast];
    }
}
/***************************/
- (int)readVersion
{
    return readVersion;
}
/***************************/
- (void)setReadVersion:(int)thisVersion
{
    readVersion = thisVersion;
}
/***************************/
- (IBAction)removeDash:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor unlinkLyrics];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
//	[SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
}
/*******************************/
- (IBAction)removeUnderscore:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor removeUnderscoreFromLyrics];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
//	[SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
}
/*******************************/
- (IBAction)hidePageNumber:(id)sender
{
    id pageNumber = [[[SCOREVIEW pageList] objectAtIndex:[SCOREVIEW cPage]] pNumber];	
    if (pageNumber) {
        [SCOREVIEW undrawCursor];
        [pageNumber setIsVisible:NO];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
        [SCOREVIEW clearCache];
        [SCOREVIEW flushCache];
        [SCOREVIEW drawCursor];
    }
}
/*******************************/
- (IBAction)showPageNumber:(id)sender
{
    id pageNumber = [[[SCOREVIEW pageList] objectAtIndex:[SCOREVIEW cPage]] pNumber];	
    if (pageNumber) {
        [SCOREVIEW undrawCursor];
        [pageNumber setIsVisible:YES];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
        [SCOREVIEW clearCache];
        [SCOREVIEW flushCache];
        [SCOREVIEW drawCursor];
    }
}
/*******************************/
- (IBAction)setMeasureNumberTo:(id)sender
{
    int setTo = [firstMeasureOutlet intValue] - 1;
    [SCOREVIEW changeMeasureNumbersFrom:[SCOREVIEW cMeasure] beginningAt:setTo];
    [firstMeasureOutlet setIntValue:1];
}
/*******************************/
- (IBAction)showLutePanel:(id)sender
{
    if (lutePanel == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"Lute" owner:self topLevelObjects:nil];
//        if (luteObjects) [luteObjects retain];
        [lutePanel setFrameAutosaveName:@"LutePanel"];
        [lutePanel setDelegate:self];
		[lutePanel setFloatingPanel:YES];
    }
	if ([lutePanel isVisible]) [lutePanel orderOut:self];
	else [lutePanel orderFront:sender];
}
/*******************************/
- (IBAction)luteEvent:(id)sender
{
    NSInteger event;
    int row, col;
    int keyNum = 0;
    if ([sender isKindOfClass:[NSMatrix class]]) event = [(NSButton *)[(NSMatrix *)sender selectedCell] tag];
    else event = [(NSButton *)sender tag];
    row = (int)event / LUTE_PITCHES;
    col = (int)event % LUTE_PITCHES;
	
	keyNum = [self getPitchOfLuteString:row fret:col];
    if (keyNum) [player playSingleNote:keyNum for:0.5 inScore:[self scoreView]];
    [chooser enterLute:row :col :incrementConvert[[luteIncrement selectedTag]]];
}
/*******************************/
- (float)luteIncrement
{
    return incrementConvert[[luteIncrement selectedTag]];
}
/*******************************/
- (BOOL)luteChordOn
{
    return [(NSButton *)luteChordOutlet state];
}
/*******************************/
- (IBAction)luteShiftLeft:(id)sender
{
    [SCOREVIEW scoreStepBack];
}
/*******************************/
- (IBAction)luteShiftRight:(id)sender
{
    [SCOREVIEW incrementCursorBy:incrementConvert[[luteIncrement selectedTag]]];
}
/*******************************/
- (IBAction)luteInsertFlag:(id)sender
{
    int code = (int)[luteIncrement selectedTag] + LUTE_FLAG_CODE;
    [chooser enterLute:LUTE_FLAG_POSITION :code :0.0];
}
/*******************************/
- (IBAction)hideShowLedgers:(id)sender
{
    [editor editShowLedgers];
}
/*******************************/
- (IBAction)hideShowStems:(id)sender
{
    [editor editShowStems];
}
/*******************************/
- (IBAction)toggleAccBrackets:(id)sender
{
    [editor editShowAccBrackets];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)toggleFicta:(id)sender
{
    [editor editToggleFicta];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)cReturn:(id)sender
{
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (void)checkButtonsMenu:(BOOL)isOn
{
    if (isOn) [hideButtonsMenu setTitle:@"Hide All Buttons"];
    else [hideButtonsMenu setTitle:@"Show All Buttons"];
}
/*******************************/
- (IBAction)showHideButtons:(id)sender
{
    if ([SCOREVIEW shouldDrawButtons]) {
//        [[[preferences autoOutlet] cellAtRow:2 column:0] setState:NO];
        [hideButtonsMenu setTitle:@"Show All Buttons"];
        [SCOREVIEW setShowButtons:NO];	
    }
    else {
//        [[[preferences autoOutlet] cellAtRow:2 column:0] setState:YES];
        [hideButtonsMenu setTitle:@"Hide All Buttons"];
        [SCOREVIEW setShowButtons:YES];	
    }
}
/*******************************/
- (IBAction)showHideCP:(id)sender
{
    [SCOREVIEW undrawCursor];
    if (controlPointsOn) {	
        [hideCPMenu setTitle:@"Show Control Points"];
        controlPointsOn = NO;
    }
    else {
        [hideCPMenu setTitle:@"Hide Control Points"];
        controlPointsOn = YES;	
    }
    [SCOREVIEW clearCache];
    [SCOREVIEW flushCache];
    [SCOREVIEW drawCursor];
}
/*******************************/
- (IBAction)mergeNotes:(id)sender
{
    [editor editMergeNotes];
}
/*******************************/
- (BOOL)shouldFormatLyrics
{
    return [preferences shouldFormatLyrics];
}
/*******************************/
- (BOOL)shouldCountGraphicNotes
{
    return [preferences shouldCountGraphicNotes];
}
/*******************************/
- (BOOL)shouldFormatNotes
{
    return [preferences shouldFormatNotes];
}
/*******************************/
- (BOOL)rectHasFixedSize
{
    return [(NSButton *)fixedSizeOutlet state];
}
/*******************************/;
- (IBAction)offsetStartNote:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    id image;
    NSInteger code = [(NSButton *)sender tag];
    int which = (code == 1 || code == 2 ? LEFTRIGHT : UPDOWN) ;
    int direction = (code == 1 || code == 4 ? DOWN : UP);
    [SCOREVIEW undrawCursor];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            if (which == LEFTRIGHT) [image alterTieStartX:direction];
            else [image alterTieYOffset:direction];
        }
    }
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [SCOREVIEW drawCursor];
    /********************/
//    [undoer clearUndo];
    /********************/
}
/*******************************/
- (IBAction)offsetEndNote:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    id image;
    NSInteger code = [(NSButton *)sender tag];
    int which = (code == 1 || code == 2 ? LEFTRIGHT : UPDOWN) ;
    int direction = (code == 1 || code == 4 ? DOWN : UP);
    [SCOREVIEW undrawCursor];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            if (which == LEFTRIGHT) [image alterTieEndX:direction];
            else [image alterTieYOffset2:direction];
        }
    }
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [SCOREVIEW drawCursor];
    /********************/
//    [undoer clearUndo];
    /********************/
}
/*******************************/
- (IBAction)offsetHeight:(id)sender;
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    id image;
    [SCOREVIEW undrawCursor];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [image alterTieHeight:(int)[(NSButton *)sender tag]];
        }
    }
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [SCOREVIEW drawCursor];
    /********************/
//    [undoer clearUndo];
    /********************/
}
/*******************************/
- (IBAction)tieHeight:(id)sender;
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    id image;
    [SCOREVIEW undrawCursor];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [image shiftTieHeight:(int)[(NSButton *)sender tag]];
        }
    }
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [SCOREVIEW drawCursor];
    /********************/
//    [undoer clearUndo];
    /********************/
}
/*******************************/
- (BOOL)shouldSendPatch;
{
	return YES;
}
/*******************************/
- (BOOL)shouldPlaySolo
{
    return [(NSButton *)playThisStaffOutlet state];
}
/*******************************/
- (int)playWhichSolo
{
    return [SCOREVIEW gStaffNumber];
}
/*******************************/
- (IBAction)alignVertical:(id)sender
{
    [editor editAlignVertical];
}
/*******************************/
- (IBAction)alignHorizontal:(id)sender
{
    [editor editAlignHorizontal];	
}
/*******************************/
- (IBAction)showPanicPanel:(id)sender
{
    if (panicPanel == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"Panic" owner:self topLevelObjects:nil];
//        if (panicObjects) [panicObjects retain];
        [panicPanel setFrameAutosaveName:@"PanicPanel"];
        [panicPanel setDelegate:self];
    }
	if ([panicPanel isVisible]) {
		[panicPanel orderOut:self];
		[[tbpAll cellWithTag:PANIC_PANEL] setIntValue:0];
	}
    else {
		[panicPanel orderFront:self];
		[[tbpAll cellWithTag:PANIC_PANEL] setIntValue:1];
	}
}
/***************************/
- (IBAction)rebuildSpine:(id)sender
{	
    NSEnumerator *enum1, *enum2;
    id page, system;
    enum1 = [[SCOREVIEW pageList] objectEnumerator];
    [SCOREVIEW undrawCursor];
    while ((page = [enum1 nextObject])) {
        enum2 = [[page systemList] objectEnumerator];
        while ((system = [enum2 nextObject])) {
             if ([recalcHowOutlet selectedTag] == RECALC_ENTIRE)
                [system rebuildSystemSpine];
            else [system rebuildMeasureSpines];
//			[formatter formatSystemNoRefresh:system];
            [system refreshSingleSystem];
        }
    }
    [SCOREVIEW clearCache];
    [SCOREVIEW flushCache];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [SCOREVIEW drawCursor];
}	
/***************************/
- (IBAction)rebuildSpineOnSystem:(id)sender
{
    id system;
    [SCOREVIEW undrawCursor];
    system = [SCOREVIEW findSystemFromMeasure:[SCOREVIEW cMeasure]];
    if ([recalcHowOutlet selectedTag] == RECALC_ENTIRE) {
        [system rebuildSystemSpine];
    }
    else [system rebuildMeasureSpines];
//	[formatter formatSystemNoRefresh:system];
    [system refreshSystem];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [SCOREVIEW drawCursor];
}
/***************************/
/***************************/
- (IBAction)refreshPage:(id)sender
{
    [panicPanel orderOut:self];
    if ([SCOREVIEW isKindOfClass:[ScoreView class]]) {
        [SCOREVIEW undrawCursor];
        [SCOREVIEW clearCache];
        [SCOREVIEW flushCache];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
        [SCOREVIEW drawCursor];
    }
}
/***************************/
- (IBAction)setVelocity:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    id image;
    int newVel = [velOutlet intValue];
    ScoreView *score = SCOREVIEW;
    if (score) {
        [[score undoer] setUndoType:UNDO_VELOCITY];
        [[score undoer] setNAScore:score];
        [[score undoer] emptyCopyList];
        if ([editList count]) {
            [[score undoer] saveList:editList];	
            while ((image = [enum1 nextObject]))  {
                if (isAnyNote([image routineCode])) {
                    [(NWNote *)image setNoteVelocity:newVel];
                }
            }
        }
        [[score pageView] removeEditRect];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************/
- (IBAction)setRelDur:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    id image;
    float relDur = [relDurOutlet floatValue];
    ScoreView *score = SCOREVIEW;
    if (score) {
        [[score undoer] setUndoType:UNDO_RELDUR];
        [[score undoer] setNAScore:score];
        [[score undoer] emptyCopyList];
        if ([editList count]) {
            [[score undoer] saveList:editList];
            while ((image = [enum1 nextObject]))  {
                if (isAnyNote([image routineCode])) {
                    [image setRelDuration:relDur];
                }
            }
        }
        [[score pageView] removeEditRect];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************/
- (IBAction)changeRelDur:(id)sender
{
    float rValue = ((int)([sender floatValue] * 8)) / 8.0;
    [relDurOutlet setFloatValue:rValue];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (int)currentVel
{
    return [velOutlet intValue];
}
/***************************/
- (IBAction)setDynamic:(id)sender
{
    int vel = velArray[[sender selectedTag]];
    [velOutlet setIntValue:vel];
    [velScroller setIntValue:vel];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}	
/***************************/
- (IBAction)createCresc:(id)sender
{
    int startVel = [crescSOutlet intValue];
    int endVel = [crescEOutlet intValue];
    [editor crescendoFrom:startVel to:endVel];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)setMuteNotes:(id)sender
{
    int onOff = (int)[sender selectedTag];
    [self doMuteNotes:onOff];
}
/***************************/
- (void)doMuteNotes:(int)onOff
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    id image;
    ScoreView *score = SCOREVIEW;
    if (score) {
        [[score undoer] setUndoType:UNDO_MUTENOTES];
        [[score undoer] setNAScore:score];
        [[score undoer] emptyCopyList];
        if ([editList count]) {
            [[score undoer] saveList:editList];
            while ((image = [enum1 nextObject]))  {
                if (isAnyNote([image routineCode])) {
                    [image setIsMuted:onOff];
                }
            }
        }
        [[score pageView] removeEditRect];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************/
- (BOOL)accentDownbeat
{
    return [(NSButton *)accentDownbeatOutlet state];
}
/***************************/
- (BOOL)shouldAllowPitchBend
{
    return [(NSButton *)allowPitchBendOutlet state];
}
/***************************/
//MIDI Pitch Bend Range: +-
    
- (int)pitchBendRange
{
    return [pitchBendRangeOutlet intValue];
}
/***************************/
- (IBAction)midiReset:(id)sender
{
    [player sendNotesOff];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)doHotButton:(id)sender
{
    int which;
#ifdef NA_VERSION_2
    which = [sender tag];
    if (lastHotButton) {
        [lastHotButton setImage:[NSImage imageNamed:@"miniButton"]];
        [lastHotButton setState:NO];
        [self turnOffButton:hotButton];
    }
    [self turnOnButton:which];
    lastHotButton = sender;
    hotButton = which;
    if ([sender state] == NO) [sender setState:YES];
#else	
    if (lastHotButton) {
        [lastHotButton setState:NO];
    }
	if (hotButton < 4) {
		if (SCOREVIEW) [SCOREVIEW setHotButton:-1];			
	}
    if ([sender isKindOfClass:[NSMatrix class]]) {
        which = (int)[(NSButton *)[(NSMatrix *)sender selectedCell] tag];
        if ([(NSButton *)[(NSMatrix *)sender selectedCell] state] == NO) [[sender selectedCell] setState:YES];
        lastHotButton = (NSButton *)[(NSMatrix *)sender cellAtRow:0 column:0];
        hotButton = which;
    }
    else {
        which = (int)[(NSButton *)sender tag];
        if ([(NSButton *)sender state] == NO) [sender setState:YES];
        lastHotButton = sender;
        hotButton = which;
    }
	if (hotButton < 4) {
		lastHotButton = nil;
	}
#endif
    if (which <= LAST_CONTROL_BUTTON || which >= FIRST_INSPECTOR_BUTTON)
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
    /***************************/
- (IBAction)hotAction:(id)sender
{
    if (hotButton != NO_HOT_BUTTON && SCORE) {
        switch (hotButton) {
            case 0: [self slurNotes:self]; break;
            case 1: [self tieNotes:self]; break;
            case 2: [self insertRest:self]; break;
            case 3: [self stepBack:self]; break;
            case 4: [self changeVoice:self]; break;
            case 5: [self formatSystem:self]; break;
            case 6: [self formatPage:self]; break;
            case 7: [self alterImageSize:self]; break;
            case 8: [self restoreImageSize:self]; break;
            case 9: [self toTop:self]; break;
            case 10: [self midiReset:self]; break;
            case 11: [self formatMeasures:self]; break;
            case 12: [self stepBack:self]; break;
            case 13: [self clearTuplets:self]; break;
            case 14: [self doExtract:self]; break;
            case 15: [self enterText:self]; break;
            case 16: [self luteInsertFlag:self]; break;
            case 17: [self linkLyrics:self]; break;
            case 18: [self removeDash:self]; break;
            case 19: [self underscoreLyrics:self]; break;
            case 20: [self removeUnderscore:self]; break;
            case 21: [self createMeters:self]; break;
//               case 22: [midiRecorder requantize:self]; break;
//               case 23: [midiRecorder insertInScore:self]; break;
//               case 24: [midiRecorder sendNotesOff]; break;
            case 25: [self rebuildSpine:self]; break;
            case 26: [self rebuildSpineOnSystem:self]; break;
            case 27: [self resetPositions:self]; break;
            case 28: [self refreshPage:self]; break;
            case 29: [self changeDocSize:self]; break;
            case 31: [preferences savePreferences:self]; break;
            case 32: [preferences changePreferences:self]; break;
            case 34: [[self setupControl] revert:self]; break;
            case 35: [[self setupControl] cancel:self]; break;
            case 36: [[self setupControl] done:self]; break;
            case 37: [self setCustomSystem:self]; break;
            case 38: [self findNextImage:self]; break;
            case 39: [self doMuteNotes:YES]; break;
            case 40: [self doMuteNotes:NO]; break;
            case 56: [self doChangeDotWith:ADD_A_DOT]; break;
            case 57: [self doChangeDotWith:REMOVE_A_DOT]; break;
            case 94: [self doEnharmonicWith:1]; break;
            case 95: [self doEnharmonicWith:-1]; break;
            case 106: [self setThisBarline:0]; break;
            case 108: [beamView clearBeam:self]; break;
            case 109: [beamView displayBeam:self]; break;
            case 110: [beamView changeBeam:self]; break;
            case 111: [self changeBrace:0]; break;
            case 120: [beamView loadNextBeam:self]; break;
            case 41: [self setRelDur:self]; break;
            case 42: [self setVelocity:self]; break;
            case 43: [self createCresc:self]; break;
            case 44: [self changeSpacing:self]; break;
            case 45: [self doSystemsOnPage:self]; break;
            case 46: [self wrapSysForward:self]; break;
            case 47: [self wrapSysBackward:self]; break;
            case 48: [self doTimeSignature:self]; break;
            case 49: [self deleteTimeSigs:self]; break;
            case 50: [self showThisTimeSig:self]; break;
            case 51: [self hideThisTimeSig:self]; break;
            case 52: [self doTranspose:self]; break;
            case 53: [self removeTremolo:self]; break;
            case 54: [self forceTremolo:self]; break;
            case 55: [self addTremolo:self]; break;
            case 58: [self changeRhythm:self]; break;
            case 59: [self removeTuplet:self]; break;
            case 60: [self changeNotehead:self]; break;
            case 61: [self hidePageNumber:self]; break;
            case 62: [self showPageNumber:self]; break;
            case 63: [self setPNumFont:self]; break;
            case 64: [self doPageNumbers:self]; break;
            case 65: [self shiftImages:self]; break;
            case 66: [self insertStaff:self]; break;
            case 67: [self addStaff:self]; break;
            case 68: [self changeStaffType:self]; break;
            case 69: [self changeLabels:self]; break;
            case 70: [self sISChangeStaff:self]; break;
            case 71: [self setJustification:self]; break;
            case 72: [self sISHideStaff:self]; break;
            case 73: [self sISShowStaff:self]; break;
            case 74: [self doLineWidth:self]; break;
            case 75: [self doGraphics:self]; break;
            case 76: [self bringToFront:self]; break;
            case 77: [self sendToBack:self]; break;
            case 78: [self removeClef:self]; break;
            case 79: [self insertClef:self]; break;
            case 80: [self showKeySig:self]; break;
            case 81: [self hideKeySig:self]; break;
            case 82: [self hideKeySigOneStaff:self]; break;
            case 83: [self changeKeySig:self]; break;
            case 84: [self changeLineType:self]; break;
            case 85: [self doMTimeSignature:self]; break;
            case 86: [self wrapForward:self]; break;
            case 87: [self wrapBackward:self]; break;
            case 88: [self doMeasuresInSystem:self]; break;
            case 89: [self setMeasureNumberTo:self]; break;
            case 90: [self excludeMeasure:self]; break;
            case 91: [self includeMeasure:self]; break;
            case 92: [self setMNumFont:self]; break;
            case 93: [self doMeasureNumbers:self]; break;
            case 96: [self addThisAccidental:self]; break;
            case 97: [self forceAccidental:self]; break;
            case 98: [self unforceAccidental:self]; break;
            case 99: [self toggleAccBrackets:self]; break;
            case 100: [self changeArtPosition:self]; break;
            case 101: [self clearArticulation:self]; break;
            case 102: [self addArticulation:self]; break;
            case 103: [self hideShowBarline:self]; break;
            case 104: [self blJoinAbove:self]; break;
            case 105: [self blBreakAbove:self]; break;
            case 107: [self doBarline:self]; break;
            case 112: [self removeBrace:self]; break;
            case 113: [self addBrace:self]; break;
            case 114: [self deleteLastPage:self]; break;
            case 115: [self changeClef:self]; break;
            case 116: [self hideShowStems:self]; break;
            case 117: [self showHideNotePar:self]; break;
            case 118: [self removeGraphicClef:self]; break;
            case 119: [self showHideGraphics:self]; break;
            case 121: [self convertToTablature:self]; break;
            case 122: [self shiftCourse:self]; break;
            case 123: [self shiftCourseUp:self]; break;
            case 124: [self calcTransDirection:self]; break;
            case 125: [self mapPitches:self]; break;
            case 126: [self showAccidental:self]; break;
            case 127: [self hideAccidental:self]; break;
            case 128: [self setBeatGrouping:self]; break;
            case 129: [preferences changeCrescThickness:self]; break;
            case 130: [self loadSpacing:self]; break;
            case 131: [self setSpacing:self]; break;
            case 132: [preferences associateToStaff:self]; break;
            case 133: [self hideThisStaffOnly:self]; break;
            case 134: [self doMeasureNumbers:self]; break;
            case 135: [self createPartialMeasure:self]; break;
            case 136: [self transposePlayback:self]; break;
            case 137: [self cancelTranspose:self]; break;
            case 138: [self fillDown:self]; break;
            case 139: [self fillAcross:self]; break;
            case 141: [self removeGliss:self]; break;
            case 142: [self changeGlissType:self]; break;
            case 143: [self filterImages:self]; break;
            case 144: [self fermChangePos:self]; break;
            case 145: [self fermRemoveImage:self]; break;
            case 146: [self fermAddImage:self]; break;
            case 147: [self symbolChangePos:self]; break;
            case 148: [self symbolRemoveImage:self]; break;
            case 149: [self symbolAddImage:self]; break;
            case 151: [self makeTiesDashed:self]; break;
            case 152: [self makeTiesSolid:self]; break;
            case 161: [self alterNoteDuration:self]; break;
            case 200: [self setArticulationTo:0]; break;
            case 201: [self setArticulationTo:1]; break;
            case 202: [self setArticulationTo:2]; break;
            case 203: [self setArticulationTo:3]; break;
            case 204: [self setArticulationTo:4]; break;
            case 205: [self setArticulationTo:60]; break;
            case 206: [self setArticulationTo:61]; break;
            case 207: [self setArticulationTo:5]; break;
            case 208: [self setArticulationTo:6]; break;
            case 209: [self setArticulationTo:7]; break;
            case 210: [self setArticulationTo:8]; break;
            case 211: [self setArticulationTo:9]; break;
            case 212: [self setArticulationTo:62]; break;
            case 213: [self setArticulationTo:63]; break;
            case 216: [self setImageColour:self]; break;
            case 217: [self restoreImageColour:self]; break;
            case 220: [self setNoteheadTo:0]; break;
            case 221: [self setNoteheadTo:1]; break;
            case 222: [self setNoteheadTo:2]; break;
            case 223: [self setNoteheadTo:3]; break;
            case 224: [self setNoteheadTo:4]; break;
            case 225: [self setNoteheadTo:5]; break;
            case 226: [self setNoteheadTo:6]; break;
            case 227: [self setNoteheadTo:7]; break;
            case 228: [self setNoteheadTo:8]; break;
            case 229: [self setNoteheadTo:9]; break;
            case 230: [self setNoteheadTo:10]; break;
            case 231: [self setNoteheadTo:11]; break;
            case 232: [self setNoteheadTo:12]; break;
            case 233: [self setNoteheadTo:13]; break;
            case 234: [self setNoteheadTo:14]; break;
            case 235: [self setNoteheadTo:15]; break;
            case 238: [self flipStem:self]; break;
            case 239: [self hideShowLedgers:self]; break;
            case 240: [editor editAddAccidental:-2]; break;
            case 241: [editor editAddAccidental:-1]; break;
            case 242: [editor editAddAccidental:0]; break;
            case 243: [editor editAddAccidental:1]; break;
            case 244: [editor editAddAccidental:2]; break;
            case 245: [editor editAddAccidental:4]; break;
            case 246: [editor editAddAccidental:5]; break;
            case 247: [editor editAddAccidental:6]; break;
            case 248: [editor editAddAccidental:7]; break;
            case 260: [self setBarlineWith:0]; break;
            case 261: [self setBarlineWith:1]; break;
            case 262: [self setBarlineWith:2]; break;
            case 263: [self setBarlineWith:3]; break;
            case 264: [self setBarlineWith:4]; break;
            case 265: [self setBarlineWith:5]; break;
            case 266: [self setBarlineWith:6]; break;
            case 267: [self setBarlineWith:7]; break;
            case 268: [self setBarlineWith:8]; break;
            case 270: [self addOrChangeBraceWith:0]; break;
            case 271: [self addOrChangeBraceWith:1]; break;
            case 272: [self addOrChangeBraceWith:2]; break;
            case 273: [self addOrChangeBraceWith:3]; break;
            case 274: [self addOrChangeBraceWith:4]; break;
            case 280: [self fermAddWith:0]; break;
            case 281: [self fermAddWith:1]; break;
            case 282: [self fermAddWith:2]; break;
            case 283: [self fermAddWith:3]; break;
            case 284: [self fermAddWith:4]; break;
            case 285: [self fermAddWith:5]; break;
            case 286: [self fermAddWith:6]; break;
            case 287: [self fermAddWith:7]; break;
            case 290: [self symbolAddWith:10]; break;
            case 291: [self symbolAddWith:11]; break;
            case 292: [self symbolAddWith:12]; break;
            case 293: [self symbolAddWith:13]; break;
            case 294: [self symbolAddWith:14]; break;
            case 295: [self symbolAddWith:15]; break;
            case 296: [self symbolAddWith:16]; break;
            case 297: [self symbolAddWith:17]; break;
            case 298: [self symbolAddWith:18]; break;
            case 299: [self symbolAddWith:19]; break;
            case 300: [self doGlissWith:0]; break;
            case 301: [self doGlissWith:1]; break;
            case 302: [self doGlissWith:2]; break;
            case 303: [self doGlissWith:3]; break;
            case 304: [self doGlissWith:4]; break;
            case 305: [self doGlissWith:5]; break;
            case 306: [self doGlissWith:6]; break;
            case 307: [self doGlissWith:7]; break;
            case 308: [self clearTheStaffLabels:sender]; break;
            case 310: [self symbolAddWith:30]; break;
            case 311: [self symbolAddWith:31]; break;
            case 312: [self symbolAddWith:32]; break;
            case 313: [self symbolAddWith:33]; break;
            case 314: [self symbolAddWith:34]; break;
            case 320: [self toggleNotehead:self]; break;
            case 321: [self sendToOM:self]; break;
            case 322: [self createTremoloBeam:self]; break;
            case 323: [self clearTremoloBeam:self]; break;
            case 400: [self setTuning:self]; break;
            case 401: [self clearTuning:self]; break;
            case 402: [self loadNextTuning:self]; break;
            case 405: [self sendSelectedNotes:self]; break;
        }
    }
}
/***************************/
 - (void)turnOnButton:(int)onButton
{
#ifdef NA_VERSION_2
    if (onButton != NO_HOT_BUTTON) {
        switch(onButton) {
            case 0: [hotButton0 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 1: [hotButton1 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 2: [hotButton2 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 3: [hotButton3 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 4: [hotButton4 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 5: [hotButton5 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 6: [hotButton6 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 7: [hotButton7 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 8: [hotButton8 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 9: [hotButton9 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 10: [hotButton10 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 11: [hotButton11 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 12: [[clavier hotButton12] setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 13: [[clavier hotButton13] setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 14: [hotButton14 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 15: [hotButton15 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 16: [hotButton16 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 17: [hotButton17 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 18: [hotButton18 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 19: [hotButton19 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 20: [hotButton20 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 21: [hotButton21 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 22: [[midiRecorder hotButton22] setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 23: [[midiRecorder hotButton23] setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 24: [[midiRecorder hotButton24] setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 25: [hotButton25 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 26: [hotButton26 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 27: [hotButton27 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 28: [hotButton28 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 29: [hotButton29 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 34: [hotButton34 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 35: [hotButton35 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 36: [hotButton36 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 37: [hotButton37 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 38: [hotButton38 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 39: [hotButton39 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 40: [hotButton40 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 41: [hotButton41 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 42: [hotButton42 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 43: [hotButton43 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 44: [hotButton44 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 45: [hotButton45 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 46: [hotButton46 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 47: [hotButton47 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 48: [hotButton48 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 49: [hotButton49 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 50: [hotButton50 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 51: [hotButton51 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 52: [hotButton52 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 53: [hotButton53 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 54: [hotButton54 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 55: [hotButton55 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 56: [hotButton56 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 57: [hotButton57 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 58: [hotButton58 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 59: [hotButton59 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 60: [hotButton60 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 61: [hotButton61 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 62: [hotButton62 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 63: [hotButton63 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 64: [hotButton64 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 65: [hotButton65 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 66: [hotButton66 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 67: [hotButton67 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 68: [hotButton68 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 69: [hotButton69 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 70: [hotButton70 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 71: [hotButton71 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 72: [hotButton72 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 73: [hotButton73 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 74: [hotButton74 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 75: [hotButton75 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 76: [hotButton76 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 77: [hotButton77 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 78: [hotButton78 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 79: [hotButton79 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 80: [hotButton80 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 81: [hotButton81 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 82: [hotButton82 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 83: [hotButton83 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 84: [hotButton84 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 85: [hotButton85 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 86: [hotButton86 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 87: [hotButton87 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 88: [hotButton88 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 89: [hotButton89 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 90: [hotButton90 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 91: [hotButton91 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 92: [hotButton92 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 93: [hotButton93 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 94: [hotButton94 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 95: [hotButton95 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 96: [hotButton96 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 97: [hotButton97 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 98: [hotButton98 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 99: [hotButton99 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 100: [hotButton100 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 101: [hotButton101 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 102: [hotButton102 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 103: [hotButton103 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 104: [hotButton104 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 105: [hotButton105 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 106: [hotButton106 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 107: [hotButton107 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 108: [hotButton108 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 109: [hotButton109 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 110: [hotButton110 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 111: [hotButton111 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 112: [hotButton112 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 113: [hotButton113 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 114: [hotButton114 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 115: [hotButton115 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 116: [hotButton116 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 117: [hotButton117 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 118: [hotButton118 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 119: [hotButton119 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 120: [hotButton120 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 121: [hotButton121 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 122: [hotButton122 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 123: [hotButton123 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 124: [hotButton124 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 125: [hotButton125 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 126: [hotButton126 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 127: [hotButton127 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 128: [hotButton128 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 129: [[preferences hotButton129] setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 130: [hotButton130 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 131: [hotButton131 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 132: [[preferences hotButton132] setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 133: [hotButton133 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 134: [hotButton134 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 135: [hotButton135 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 136: [hotButton136 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 137: [hotButton137 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 138: [hotButton138 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 139: [hotButton139 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 140: [hotButton140 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 141: [hotButton141 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 142: [hotButton142 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 143: [hotButton143 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 144: [hotButton144 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 145: [hotButton145 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 146: [hotButton146 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 147: [hotButton147 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 148: [hotButton148 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 149: [hotButton149 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 150: [hotButton150 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 151: [hotButton151 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 152: [hotButton152 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 161: [hotButton161 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 239: [hotButton239 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 320: [hotButton320 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 321: [hotButton321 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 322: [hotButton322 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 323: [hotButton323 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 400: [hotButton400 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 401: [hotButton401 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 402: [hotButton402 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;
            case 405: [hotButton405 setImage:[NSImage imageNamed:@"miniButtonH"]]; break;

        }
    }
#endif
}
/***************************/
- (void)turnOffButton:(int)offButton
{
#ifdef NA_VERSION_2
    if (offButton != NO_HOT_BUTTON) {
        switch(offButton) {
            case 0: [hotButton0 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 1: [hotButton1 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 2: [hotButton2 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 3: [hotButton3 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 4: [hotButton4 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 5: [hotButton5 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 6: [hotButton6 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 7: [hotButton7 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 8: [hotButton8 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 9: [hotButton9 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 10: [hotButton10 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 11: [hotButton11 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 12: [[clavier hotButton12] setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 13: [[clavier hotButton13] setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 14: [hotButton14 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 15: [hotButton15 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 16: [hotButton16 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 17: [hotButton17 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 18: [hotButton18 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 19: [hotButton19 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 20: [hotButton20 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 21: [hotButton21 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 22: [[midiRecorder hotButton22] setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 23: [[midiRecorder hotButton23] setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 24: [[midiRecorder hotButton24] setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 25: [hotButton25 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 26: [hotButton26 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 27: [hotButton27 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 28: [hotButton28 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 29: [hotButton29 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 30: [[preferences hotButton30] setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 31: [[preferences hotButton31] setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 32: [[preferences hotButton32] setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 33: [[preferences hotButton33] setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 34: [hotButton34 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 35: [hotButton35 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 36: [hotButton36 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 37: [hotButton37 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 38: [hotButton38 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 39: [hotButton39 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 40: [hotButton40 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 41: [hotButton41 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 42: [hotButton42 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 43: [hotButton43 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 44: [hotButton44 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 45: [hotButton45 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 46: [hotButton46 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 47: [hotButton47 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 48: [hotButton48 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 49: [hotButton49 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 50: [hotButton50 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 51: [hotButton51 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 52: [hotButton52 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 53: [hotButton53 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 54: [hotButton54 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 55: [hotButton55 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 56: [hotButton56 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 57: [hotButton57 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 58: [hotButton58 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 59: [hotButton59 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 60: [hotButton60 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 61: [hotButton61 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 62: [hotButton62 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 63: [hotButton63 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 64: [hotButton64 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 65: [hotButton65 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 66: [hotButton66 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 67: [hotButton67 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 68: [hotButton68 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 69: [hotButton69 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 70: [hotButton70 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 71: [hotButton71 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 72: [hotButton72 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 73: [hotButton73 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 74: [hotButton74 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 75: [hotButton75 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 76: [hotButton76 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 77: [hotButton77 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 78: [hotButton78 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 79: [hotButton79 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 80: [hotButton80 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 81: [hotButton81 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 82: [hotButton82 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 83: [hotButton83 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 84: [hotButton84 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 85: [hotButton85 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 86: [hotButton86 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 87: [hotButton87 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 88: [hotButton88 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 89: [hotButton89 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 90: [hotButton90 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 91: [hotButton91 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 92: [hotButton92 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 93: [hotButton93 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 94: [hotButton94 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 95: [hotButton95 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 96: [hotButton96 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 97: [hotButton97 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 98: [hotButton98 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 99: [hotButton99 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 100: [hotButton100 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 101: [hotButton101 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 102: [hotButton102 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 103: [hotButton103 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 104: [hotButton104 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 105: [hotButton105 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 106: [hotButton106 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 107: [hotButton107 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 108: [hotButton108 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 109: [hotButton109 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 110: [hotButton110 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 111: [hotButton111 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 112: [hotButton112 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 113: [hotButton113 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 114: [hotButton114 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 115: [hotButton115 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 116: [hotButton116 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 117: [hotButton117 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 118: [hotButton118 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 119: [hotButton119 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 120: [hotButton120 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 121: [hotButton121 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 122: [hotButton122 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 123: [hotButton123 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 124: [hotButton124 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 125: [hotButton125 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 126: [hotButton126 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 127: [hotButton127 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 128: [hotButton128 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 129: [[preferences hotButton129] setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 130: [hotButton130 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 131: [hotButton131 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 132: [[preferences hotButton132] setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 133: [hotButton133 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 134: [hotButton134 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 135: [hotButton135 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 136: [hotButton136 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 137: [hotButton137 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 138: [hotButton138 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 139: [hotButton139 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 140: [hotButton140 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 141: [hotButton141 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 142: [hotButton142 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 143: [hotButton143 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 144: [hotButton144 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 145: [hotButton145 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 146: [hotButton146 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 147: [hotButton147 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 148: [hotButton148 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 149: [hotButton149 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 150: [hotButton150 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 151: [hotButton151 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 152: [hotButton152 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 161: [hotButton161 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 239: [hotButton239 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 320: [hotButton320 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 321: [hotButton321 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 322: [hotButton322 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 323: [hotButton323 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 400: [hotButton400 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 401: [hotButton401 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 402: [hotButton402 setImage:[NSImage imageNamed:@"miniButton"]]; break;
            case 405: [hotButton405 setImage:[NSImage imageNamed:@"miniButton"]]; break;
        }
    }
#endif
}
/*******************************/
- (IBAction)makeTextGlobal:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    id image;
    ScoreView *score = SCOREVIEW;
    if (score) {
        [score undrawCursor];
        [editor setEraseRect:editList inScore:score];
        [[score undoer] setUndoType:GLOBAL_TEXT];
        [[score undoer] setNAScore:score];
        while ((image = [enum1 nextObject])) {
            if (isATextImage([image routineCode]) ||
                [image routineCode] == IMPORT_GRAPHIC) {
                [[score undoer] addNextImage:image];
                [image toggleGlobal];
            }
        }
        [[score pageView] removeEditRect];
        [editor setRedrawMeasures:editList];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
        [score drawCursor];
    }
}
/***************************/
- (IBAction)addTextFrame:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    id image;
    ScoreView *score = SCOREVIEW;
    if (score) {
        [score undrawCursor];
        [editor setEraseRect:editList inScore:score];
        [[score undoer] setUndoType:FRAME_TEXT];
        [[score undoer] setNAScore:score];
        while ((image = [enum1 nextObject])) {
            if (isATextImage([image routineCode])) {
                [[score undoer] addNextImage:image];
                [image toggleHasBox];
            }
        }
        [[score pageView] removeEditRect];
        [editor setRedrawMeasures:editList];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
        [score drawCursor];
    }
}
/***************************/
- (IBAction)addTextOval:(id)sender
{
	NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
	ScoreView *score = SCOREVIEW;
	if (score) {
		[score undrawCursor];
		[editor setEraseRect:editList inScore:score];
		[[score undoer] setUndoType:OVAL_TEXT];
		[[score undoer] setNAScore:score];
		while ((image = [enum1 nextObject])) {
			if (isATextImage([image routineCode])) {
				[[score undoer] addNextImage:image];
				[image toggleHasCircle];
			}
		}
		[[score pageView] removeEditRect];
		[editor setRedrawMeasures:editList];
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
		[score drawCursor];
	}
}
/***************************/
- (IBAction)showMeterMap:(id)sender
{
    if (meterMapPanel == nil) [self loadMaps];
	if ([meterMapPanel isVisible]) [meterMapPanel orderOut:self];
    else [meterMapPanel orderFront:self];
}
/***************************/
// PRIOR TO 1.972 this was 16
#define NUM_METER_CHANGES 40
#define NUMERATOR_FIELD 1
#define DENOM_FIELD 2
- (IBAction)clearMeterForm:(id)sender
{
	register int i;
	for (i = 0; i < NUM_METER_CHANGES; i++) {
      [[meterMapData cellAtRow:i column:0] setIntValue:0];
      [[meterMapData cellAtRow:i column:1] setIntValue:0];
      [[meterMapData cellAtRow:i column:2] setIntValue:0];
 	}
}
/***************************/
- (IBAction)createMeters:(id)sender
{
    register int i;
    System *system;
    Page *page;
    int num, denom, startNum, endNum;
    NSMutableArray *mInfo = [SCOREVIEW mInfoList];
    NSEnumerator *enum1, *enum2;
    int last = (int)[mInfo count];
    for (i = 0; i < NUM_METER_CHANGES; i++) {
        startNum = [[meterMapData cellAtRow:i column:0] intValue];
        num = [[meterMapData cellAtRow:i column:NUMERATOR_FIELD] intValue];
        denom = [[meterMapData cellAtRow:i column:DENOM_FIELD] intValue];
        if (startNum == 0) break;
        if (startNum && denom && num) {
            while (startNum >= [mInfo count] - 1) {
                [SCOREVIEW addANewPage];
                last = (int)[mInfo count];
            }
            if (i == NUM_METER_CHANGES-1) endNum = last;
            else endNum = [[meterMapData cellAtRow:i+1 column:0] intValue];
            endNum == 0 ?  endNum = last : endNum--;
            [formatter changeTSig:startNum-1 :endNum-1: num :denom];
            if ([(NSButton *)meterMapHideTS state]) {
                if ([[[SCOREVIEW mInfoList] objectAtIndex:startNum-1] displayTimeSig])
                    [SCOREVIEW removeTimeSigOn:startNum-1];
            }
        }
    }
    [meterMapPanel orderOut:sender];
    enum1  = [[SCOREVIEW pageList] objectEnumerator];
    while ((page = [enum1 nextObject])) {
        enum2 = [[page systemList] objectEnumerator];
        while ((system = [enum2 nextObject])) {
             [system rebuildSystemSpine];
             [system refreshSingleSystem];
        }
    }
	[SCOREVIEW checkCautionaryTimeSigs];
    [SCOREVIEW clearCache];
    [SCOREVIEW flushCache];
}
/***************************/
- (IBAction)showPerfMapPanel:(id)sender
{
	ScoreView *score = [self scoreView];
	if (score) [score showPerformanceMap:sender];
}
/***************************/
- (NSPageLayout *)pageLayout
{
    return pLayout;
}
/***************************/
- (IBAction)showTextLibrary:(id)sender
{
    if (!textLibraryPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"Library" owner:self topLevelObjects:nil];
//        if (libraryObjects) [libraryObjects retain];
        [textLibraryPanel setFrameAutosaveName:@"TextLibraryPanel"];
        [textLibraryPanel setFloatingPanel:YES];
        [textLibraryPanel setDelegate:self];
    }
    if ([textLibraryPanel isVisible]) {
		[textLibraryPanel orderOut:sender];
        [[tbpAll cellWithTag:TEXT_LIB_PANEL] setIntValue:0];
	}
    else {
        [textLibraryPanel orderFront:sender];
        [[tbpAll cellWithTag:TEXT_LIB_PANEL] setIntValue:1];
    }
}
/***************************/
- (IBAction)enterText:(id)sender
{
    BOOL isBelow;
    id tField = nil;
    if ([SCOREVIEW isKindOfClass:[ScoreView class]]) {
        switch([whichTextLibrary selectedTag]) {
            case 0: tField = text1Outlet; break;
            case 1:	tField = text2Outlet; break;
            case 2:	tField = text3Outlet; break;
            case 3: 	tField = text4Outlet; break;
            case 4:	tField = text5Outlet; break;
            case 5:	tField = text6Outlet; break;
            case 6: 	tField = text7Outlet; break;
            case 7:	tField = text8Outlet; break;
            case 8:	tField = text9Outlet; break;
            case 9: 	tField = text10Outlet; break;
            case 10:	tField = text11Outlet; break;
            case 11: 	tField = text12Outlet; break;
            case 12: 	tField = text13Outlet; break;
            case 13: 	tField = text14Outlet; break;
            case 14:	tField = text15Outlet; break;
            case 15:	tField = text16Outlet; break;
            case 16: 	tField = text17Outlet; break;
            case 17:	tField = text18Outlet; break;
            case 18:	tField = text19Outlet; break;
            case 19: 	tField = text20Outlet; break;
            case 20:	tField = text21Outlet; break;
            case 21: 	tField = text22Outlet; break;
            case 22: 	tField = text23Outlet; break;
            case 23: 	tField = text24Outlet; break;
            case 24:	tField = text25Outlet; break;
            case 25:	tField = text26Outlet; break;
            case 26: 	tField = text27Outlet; break;
            case 27:	tField = text28Outlet; break;
            case 28:	tField = text29Outlet; break;
            case 29: 	tField = text30Outlet; break;
            case 30:	tField = text31Outlet; break;
            case 31: 	tField = text32Outlet; break;
            case 32: 	tField = text33Outlet; break;
            case 33: 	tField = text34Outlet; break;
            case 34:	tField = text35Outlet; break;
            case 35:	tField = text36Outlet; break;
            case 36: 	tField = text37Outlet; break;
            case 37:	tField = text38Outlet; break;
            case 38:	tField = text39Outlet; break;
            case 39: 	tField = text40Outlet; break;
            case 40:	tField = text41Outlet; break;
            case 41: 	tField = text42Outlet; break;
            case 42: 	tField = text43Outlet; break;
            case 43: 	tField = text44Outlet; break;
            case 44:	tField = text45Outlet; break;
            case 45:	tField = text46Outlet; break;
            case 46: 	tField = text47Outlet; break;
            case 47:	tField = text48Outlet; break;
            case 48:	tField = text49Outlet; break;
            case 49: 	tField = text50Outlet; break;
        }
        isBelow = [(NSButton *)[aboveOrBelow cellAtRow:[whichTextLibrary selectedTag] column:0] state];
        if (tField) [chooser transferText:tField :isBelow];
    }
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [[SCOREVIEW window] makeFirstResponder:SCOREVIEW];
}
/***************************/
#define OLD_NUM_LIBRARY_ELEMENTS 20
#define NUM_LIBRARY_ELEMENTS 50
/***************************/
- (void)writeLibraryField:(NSArchiver *)ts :(NSTextView *)tv
{
    int length;
    NSData *richTextData = [tv RTFDFromRange:(NSRange){0, [[tv string] length]}];
    length = (int)[richTextData length];
    [ts encodeValuesOfObjCTypes:"i", &length];
    [ts encodeArrayOfObjCType:"c" count:length at:[richTextData bytes]];
}
/***************************/
- (void)readLibraryField:(NSUnarchiver *)ts :(NSTextView *)tv
{
    int length;
    char *unarchivedText;
    NSData *richTextData;
    [ts decodeValuesOfObjCTypes:"i", &length];
    unarchivedText = (char *)malloc(length*sizeof(char));
    [ts decodeArrayOfObjCType:"c" count:length at:unarchivedText];
    richTextData = [NSData dataWithBytesNoCopy:unarchivedText length:length];
    [tv replaceCharactersInRange:(NSRange){0, [[tv string] length]} withRTFD:richTextData];
    [tv setSelectedRange:(NSRange){0,0}];
}
/***************************/
#define LIBRARY_VERSION_2 'LIB2'
#define LIBRARY_VERSION_3 'LIB3'
- (IBAction)saveLibrary:(id)sender
{
    NSArray *libraryTypes = [[NSArray alloc] initWithObjects:@"nl", nil];
    NSArchiver *ts = NULL;
    NSString *fileName;
    NSMutableData *data = [[NSMutableData alloc] init];
    register int i;
    int iValue;
    activity = SAVING_FILE;
    NSSavePanel *saveReq = [NSSavePanel savePanel];
    [saveReq setDirectoryURL:[self currentDirectory]];
    [saveReq setTitle:@"Save Library"];
    [saveReq setAllowedFileTypes:libraryTypes];
    [saveReq setAccessoryView:nil];
    NSInteger result = [saveReq runModal];
    if (result == NSModalResponseOK) {
        fileName = [[saveReq URL] path];
        ts = [[NSArchiver alloc] initForWritingWithMutableData:data];
        if (ts) {
            iValue = LIBRARY_VERSION_3;
            [ts encodeValueOfObjCType:"i" at:&iValue];
            [self writeLibraryField:ts :text1Outlet];
            [self writeLibraryField:ts :text2Outlet];
            [self writeLibraryField:ts :text3Outlet];
            [self writeLibraryField:ts :text4Outlet];
            [self writeLibraryField:ts :text5Outlet];
            [self writeLibraryField:ts :text6Outlet];
            [self writeLibraryField:ts :text7Outlet];
            [self writeLibraryField:ts :text8Outlet];
            [self writeLibraryField:ts :text9Outlet];
            [self writeLibraryField:ts :text10Outlet];
            [self writeLibraryField:ts :text11Outlet];
            [self writeLibraryField:ts :text12Outlet];
            [self writeLibraryField:ts :text13Outlet];
            [self writeLibraryField:ts :text14Outlet];
            [self writeLibraryField:ts :text15Outlet];
            [self writeLibraryField:ts :text16Outlet];
            [self writeLibraryField:ts :text17Outlet];
            [self writeLibraryField:ts :text18Outlet];
            [self writeLibraryField:ts :text19Outlet];
            [self writeLibraryField:ts :text20Outlet];
            [self writeLibraryField:ts :text21Outlet];
            [self writeLibraryField:ts :text22Outlet];
            [self writeLibraryField:ts :text23Outlet];
            [self writeLibraryField:ts :text24Outlet];
            [self writeLibraryField:ts :text25Outlet];
            [self writeLibraryField:ts :text26Outlet];
            [self writeLibraryField:ts :text27Outlet];
            [self writeLibraryField:ts :text28Outlet];
            [self writeLibraryField:ts :text29Outlet];
            [self writeLibraryField:ts :text30Outlet];
            [self writeLibraryField:ts :text31Outlet];
            [self writeLibraryField:ts :text32Outlet];
            [self writeLibraryField:ts :text33Outlet];
            [self writeLibraryField:ts :text34Outlet];
            [self writeLibraryField:ts :text35Outlet];
            [self writeLibraryField:ts :text36Outlet];
            [self writeLibraryField:ts :text37Outlet];
            [self writeLibraryField:ts :text38Outlet];
            [self writeLibraryField:ts :text39Outlet];
            [self writeLibraryField:ts :text40Outlet];
            [self writeLibraryField:ts :text41Outlet];
            [self writeLibraryField:ts :text42Outlet];
            [self writeLibraryField:ts :text43Outlet];
            [self writeLibraryField:ts :text44Outlet];
            [self writeLibraryField:ts :text45Outlet];
            [self writeLibraryField:ts :text46Outlet];
            [self writeLibraryField:ts :text47Outlet];
            [self writeLibraryField:ts :text48Outlet];
            [self writeLibraryField:ts :text49Outlet];
            [self writeLibraryField:ts :text50Outlet];
            for (i = 0; i < NUM_LIBRARY_ELEMENTS; i++) {
                iValue = [[aboveOrBelow cellAtRow:i column:0] intValue];
                [ts encodeValueOfObjCType:"i" at:&iValue];
            }
            [data writeToFile:fileName atomically:YES];
            [textLibraryPathDisplay setStringValue:fileName];
        }
    }
    activity = NULL_ACTIVITY;
}
/***************************/
- (void)autoLoadLibrary
{
    NSString *path = [preferences libraryPath];
    BOOL result = [self readLibrary:path];
    if (!result) [self readLibrary:libraryPath];
}
/***************************/
- (IBAction)loadLibrary:(id)sender
{
    NSArray *libTypes = [[NSArray alloc] initWithObjects:@"nl", nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
    [openReq setDirectoryURL:[self currentDirectory]];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setAllowedFileTypes:libTypes];
    [openReq setDirectoryURL:[NSURL fileURLWithPath:libraryPath]];
    [openReq setNameFieldStringValue:DEF_LIBRARY];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
         [self readLibrary:[[[openReq URLs] objectAtIndex:0] path]];
     }
}
/***************************/
- (NSString *)chooseLibrary
{
    NSArray *libTypes = [[NSArray alloc] initWithObjects:@"nl", nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
    [openReq setDirectoryURL:[self currentDirectory]];
    [openReq setAllowedFileTypes:libTypes];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setDirectoryURL:[NSURL fileURLWithPath:libraryPath]];
    [openReq setNameFieldStringValue:DEF_LIBRARY];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
		return [[[openReq URLs] objectAtIndex:0] path];
    }
    return nil;
 }
 /***************************/
- (NSString *)chooseDictionary
{
    NSArray *libTypes = [[NSArray alloc] initWithObjects:@"nsd", nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
    [openReq setDirectoryURL:[self currentDirectory]];
    [openReq setDirectoryURL:[NSURL fileURLWithPath:speechPath]];
    [openReq setAllowedFileTypes:libTypes];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setNameFieldStringValue:DEF_SPEECH];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
		return [[[openReq URLs] objectAtIndex:0] path];
    }
    return nil;
 }  

/***************************/
/* shouldn't have to init the datastream here ????????*/
- (BOOL)readLibrary:(NSString *)fileName
{
    register int i;
    int iValue;
    BOOL success = NO;
    NSUnarchiver *ts = NULL;
    NSData *dataStream = [[NSData alloc] initWithContentsOfFile:fileName];
    if (dataStream && [dataStream length] > 0) {
//        ts = [[NSKeyedUnarchiver alloc] initForReadingFromData:dataStream error:nil];
        ts = [[NSUnarchiver alloc] initForReadingWithData:dataStream];
        if (ts) {
            [ts decodeValueOfObjCType:"i" at:&iValue];
            if (iValue == LIBRARY_VERSION_2) {
                [self readLibraryField:ts :text1Outlet];
                [self readLibraryField:ts :text2Outlet];
                [self readLibraryField:ts :text3Outlet];
                [self readLibraryField:ts :text4Outlet];
                [self readLibraryField:ts :text5Outlet];
                [self readLibraryField:ts :text6Outlet];
                [self readLibraryField:ts :text7Outlet];
                [self readLibraryField:ts :text8Outlet];
                [self readLibraryField:ts :text9Outlet];
                [self readLibraryField:ts :text10Outlet];
                [self readLibraryField:ts :text11Outlet];
                [self readLibraryField:ts :text12Outlet];
                [self readLibraryField:ts :text13Outlet];
                [self readLibraryField:ts :text14Outlet];
                [self readLibraryField:ts :text15Outlet];
                [self readLibraryField:ts :text16Outlet];
                [self readLibraryField:ts :text17Outlet];
                [self readLibraryField:ts :text18Outlet];
                [self readLibraryField:ts :text19Outlet];
                [self readLibraryField:ts :text20Outlet];
                for (i = 0; i < OLD_NUM_LIBRARY_ELEMENTS; i++) {
                    [ts decodeValueOfObjCType:"i" at:&iValue];
                    [[aboveOrBelow cellAtRow:i column:0] setIntValue:iValue];
                }
                success = YES;
            }
            else if (iValue == LIBRARY_VERSION_3) {
                [self readLibraryField:ts :text1Outlet];
                [self readLibraryField:ts :text2Outlet];
                [self readLibraryField:ts :text3Outlet];
                [self readLibraryField:ts :text4Outlet];
                [self readLibraryField:ts :text5Outlet];
                [self readLibraryField:ts :text6Outlet];
                [self readLibraryField:ts :text7Outlet];
                [self readLibraryField:ts :text8Outlet];
                [self readLibraryField:ts :text9Outlet];
                [self readLibraryField:ts :text10Outlet];
                [self readLibraryField:ts :text11Outlet];
                [self readLibraryField:ts :text12Outlet];
                [self readLibraryField:ts :text13Outlet];
                [self readLibraryField:ts :text14Outlet];
                [self readLibraryField:ts :text15Outlet];
                [self readLibraryField:ts :text16Outlet];
                [self readLibraryField:ts :text17Outlet];
                [self readLibraryField:ts :text18Outlet];
                [self readLibraryField:ts :text19Outlet];
                [self readLibraryField:ts :text20Outlet];
                [self readLibraryField:ts :text21Outlet];
                [self readLibraryField:ts :text22Outlet];
                [self readLibraryField:ts :text23Outlet];
                [self readLibraryField:ts :text24Outlet];
                [self readLibraryField:ts :text25Outlet];
                [self readLibraryField:ts :text26Outlet];
                [self readLibraryField:ts :text27Outlet];
                [self readLibraryField:ts :text28Outlet];
                [self readLibraryField:ts :text29Outlet];
                [self readLibraryField:ts :text30Outlet];
                [self readLibraryField:ts :text31Outlet];
                [self readLibraryField:ts :text32Outlet];
                [self readLibraryField:ts :text33Outlet];
                [self readLibraryField:ts :text34Outlet];
                [self readLibraryField:ts :text35Outlet];
                [self readLibraryField:ts :text36Outlet];
                [self readLibraryField:ts :text37Outlet];
                [self readLibraryField:ts :text38Outlet];
                [self readLibraryField:ts :text39Outlet];
                [self readLibraryField:ts :text40Outlet];
                [self readLibraryField:ts :text41Outlet];
                [self readLibraryField:ts :text42Outlet];
                [self readLibraryField:ts :text43Outlet];
                [self readLibraryField:ts :text44Outlet];
                [self readLibraryField:ts :text45Outlet];
                [self readLibraryField:ts :text46Outlet];
                [self readLibraryField:ts :text47Outlet];
                [self readLibraryField:ts :text48Outlet];
                [self readLibraryField:ts :text49Outlet];
                [self readLibraryField:ts :text50Outlet];
                for (i = 0; i < NUM_LIBRARY_ELEMENTS; i++) {
                    [ts decodeValueOfObjCType:"i" at:&iValue];
                    [[aboveOrBelow cellAtRow:i column:0] setIntValue:iValue];
                }
                success = YES;
                [textLibraryPathDisplay setStringValue:fileName];
            }
        }
    }
    if (!success) {
        return NO;
    }
    return YES;
}
/***************************/
- (BOOL)jumpToVABar
{
    return [(NSButton *)[preferences jumpToVAOutlet] state];
}
/***************************/
- (IBAction)resetPositions:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    id note;
    [SCOREVIEW undrawCursor];
    while ((note = [enum1 nextObject])) {
         if (isAnyNoteOrRest([note routineCode])) {
            [note setXOffset:0.0];
        }
    }
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/***************************/
- (IBAction)shiftTextH:(id)sender
{
    id lastText = [SCOREVIEW lastText];
    float distance;
    NSPoint point;
    NSEvent *lastEvent = [NSApp currentEvent];
    if (lastText) {
        distance = [[lastText staffAssoc] staffLine];
        if ([lastEvent modifierFlags] & NSEventModifierFlagShift) distance = distance * 2;
        point.x = [lastText x1] + (distance * [(NSButton *)sender tag]);
        point.y = [lastText y1];
        [lastText adjustToNewPoint:point];	
        [lastText calcOffsets];	
        [[SCOREVIEW findSystemFromMeasure:[lastText measureNum]] refreshSystem];
    }
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)shiftTextV:(id)sender
{
    id lastText = [SCOREVIEW lastText];
    float distance;
    NSPoint point;
    NSEvent *lastEvent = [NSApp currentEvent];
    if (lastText) {
        distance = [[lastText staffAssoc] staffLine];
        if ([lastEvent modifierFlags] & NSEventModifierFlagShift) distance = distance * 2;
        point.x = [lastText x1];
        point.y = [lastText y1] + (distance * [(NSButton *)sender tag]);
        [lastText adjustToNewPoint:point];	
        [lastText calcOffsets];	
        [[SCOREVIEW findSystemFromMeasure:[lastText measureNum]] refreshSystem];
    }
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (BOOL)lyricButtonsOn
{
    return [preferences lyricButtonOn];
}
/***************************/
- (BOOL)shouldScrollOnPlayback
{
    return [(NSButton *)[preferences scrollOnPlaybackOutlet] state];
}
/***************************/
- (void)loadMaps
{		
    [[NSBundle mainBundle] loadNibNamed:@"Maps" owner:self topLevelObjects:nil];
//    if (mapsObjects) [mapsObjects retain];
    [spacingPanel setFloatingPanel:YES];
    [meterMapPanel setFrameAutosaveName:@"MeterMapPanel"];
    [spacingPanel setFrameAutosaveName:@"SpacingPanel"];
    [meterMapPanel setDelegate:self];
    [spacingPanel setDelegate:self];
}
/***************************/
- (IBAction)showTempoPanel:(id)sender
{
	ScoreView *score = SCOREVIEW;
	if (score) [score showTempoMap:sender];
}	
	
/*******************/
- (void)addMetronomeFrom:(int)sNum :(int)eNum with:(float)delay :(perfList *)perfArray inVoice:(int)pVoice
{
	ScoreView *score = SCORE;
    int mNum;
	float startTime;
	int i = 0;
    MeasureInfo *mInfo;
	NSMutableArray *mInfoList = [score mInfoList];
	[player setupVoice:pVoice :score];
	if ([self quicktimeOn]) startTime = delay;
	else startTime = delay;
	while ((*perfArray)[i] != DONE_MEASURES && (*perfArray)[i] <= eNum) {
        mNum = (*perfArray)[i++];
		mInfo = [mInfoList objectAtIndex:mNum];	
		[player addPlaybackMetro:mNum :[mInfo numBeats] :[mInfo typeBeats]:[mInfo beatMultiplier] at:startTime inVoice:pVoice];
        startTime += [mInfo fullMeasureDur];
     }	
}
/***************************/
#define DSP_OFFSET 2.0
#define MIDI_OFFSET 0.0
- (void)addScrollPages:(int)sNum :(int)eNum with:(float)delay :(perfList *)perfArray inScore:(ScoreView *)score
{
    int mNum;
    Page *thisPage;
    float startTime, sTime; 
    register int j;
    int i = 0;
	NSString *maxText;
    MeasureInfo *mInfo;
	//    float offset = ([self dspOn] ? DSP_OFFSET : MIDI_OFFSET);
	float offset = 0.0;
	BOOL maxOn = [self shouldPlayMax] && [self shouldSendBeatData];
	NSMutableArray *mInfoList = [score mInfoList];
	Page *prevPage = [score findPageOfMeasure:sNum];
	if ([self quicktimeOn]) startTime = delay; 
	else startTime = delay;
#ifdef NA_VERSION_3
	[[score measureBeatOutlet] setPerfMap:perfArray];
	if (transportController) [[transportController measureBeatDisplay] setPerfMap:perfArray];
	if ([score lastBeatView]) [[score lastBeatView] setPerfMap:perfArray];
#endif
	while ((*perfArray)[i] != DONE_MEASURES && (*perfArray)[i] <= eNum) {
        mNum = (*perfArray)[i++];
        thisPage = [score findPageOfMeasure:mNum];	
        if (thisPage != prevPage) {
            [player addScrollTo:[thisPage pageNumber] at:startTime - offset];
        }
        mInfo = [mInfoList objectAtIndex:mNum];	
		[player addTimeSig:startTime :mNum :mInfo];
  		
		[player addMetroFlash:mNum :mInfo atTime:startTime];
      
        if ([preferences flashType] == FLASH_MEAS) {
			[player addFlash:mNum :[mInfo numBeats] :[mInfo beatMultiplier] at:startTime];
#ifdef IIMPE_VERSION_1_0
			if (maxOn) {
				maxText = [NSString stringWithFormat:@"naBeat %d %f", mNum * FLASH_MULT, (startTime-delay) * 1000.0];
				[player addNetMessage:maxText inVoice:-1 at:startTime];
			}
#endif
		}
        else if ([preferences flashType] == FLASH_BEAT) {
            for (j = 0; j < [mInfo numBeats]; j++) {
				sTime = startTime + ((float) j * [mInfo beatMultiplier]);
				[player addFlashBeat:mNum :j :[mInfo beatMultiplier] at:sTime];
#ifdef IIMPE_VERSION_1_0
				if (maxOn) {
					maxText = [NSString stringWithFormat:@"naBeat %d %f", mNum * FLASH_MULT + j, (sTime-delay) * 1000.0];
					[player addNetMessage:maxText inVoice:-1 at:sTime];
				}
#endif
			}
		}
		else if ([preferences flashType] == FLASH_SUBBEAT) {
			for (j = 0; j < [mInfo numBeats]; j++) {
				sTime = startTime + ((float) j * [mInfo beatMultiplier]);
				[player addFlashSubBeat:mNum :j :[mInfo beatMultiplier] at:sTime inScore:score];
#ifdef IIMPE_VERSION_1_0
				if (maxOn) {
					maxText = [NSString stringWithFormat:@"naBeat %d %f", mNum * FLASH_MULT + j, (sTime-delay) * 1000.0];
					[player addNetMessage:maxText inVoice:-1 at:sTime];
				}
#endif
			}
        }
		[player addPauseHooks:mNum :[mInfo numBeats] :[mInfo beatMultiplier] at:startTime];
        startTime += [mInfo fullMeasureDur];
        prevPage = thisPage;
    }
}
/***************************/
- (void)jumpPage:(int)pNum
{
    [SCOREVIEW jumpPage:pNum];
}
/***************************/
- (void)flashMeasure:(int)mNum
{
    [SCOREVIEW flashMeasure:mNum];
}
/***************************/
- (IBAction)hidePNumber:(id)sender
{
    id pageNumber = [[SCOREVIEW page] pNumber];	
    if ([pageNumber isVisible]) [self hidePageNumber:self];
    else [self showPageNumber:self];
}
/***************************/
- (IBAction)hideSystemDividers:(id)sender
{
    id thePage = [SCOREVIEW page];
    [thePage setHasSystemDividers:![thePage hasSystemDividers]];
    [SCOREVIEW clearCache];
    [SCOREVIEW flushCache];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
/*
	1) insert into mM structure
	2) change all mNum in mInfo (images, keySig, clefs)
	3) add another measure to system
	4) update all page start and ends
	5) update all measure numbers
 */
/***************************/
- (IBAction)insertBlankMeasure:(id)sender
{
    register int i;
    ScoreView *score = SCOREVIEW;
    System *system, *fSystem, *lSystem;
    int mNum = [score cMeasure];
    [score undrawCursor];
    fSystem = [score existingSystemFromMeasure:mNum];
	if (fSystem) {
		[[score mM] insertMeasureAfter:mNum inScore:score];
		[fSystem insertSpineAfter:mNum];
		lSystem = [score lastSystemInScore];
		system = [score nextSystem:fSystem];	
		[fSystem resetMeasures];
		while (system != nil && system != lSystem) {
			[system setFirstMeasure:[system firstMeasure] + 1];
			[system resetMeasures];
			system = [score nextSystem:system];
		}
		if (lSystem != fSystem) {
			[lSystem setFirstMeasure:[lSystem firstMeasure] + 1];
			[lSystem resetMeasures];
		}
		for (i = [score cPage]; i < [[score pageList] count]; i++) {
			[[[score pageList] objectAtIndex:i] resetPageMeasures];
		}
		[fSystem adjustImages];
		[score rebuildMeasureNumbersFrom:mNum + 1 to:(int)[[score mInfoList] count] - 1];
        
        [score rebuildKeySigFrom:mNum + 1 to:mNum + 2];  // KAH ADDED THIS
        
		[score incrementPedalsAfter:mNum + 1 by:1];
        
		[fSystem quickRedraw];
	}
    [score clearCache];
    [score flushCache];
    [score setCursor];
    [score drawCursor];
    [score rebuildTempoMap];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)insertBlankPage:(id)sender
{
	if (!blankPagePanel) {
		[[NSBundle mainBundle] loadNibNamed:@"BlankPage" owner:self topLevelObjects:nil];
//        if (blankPageObjects) [blankPageObjects retain];
	}
 	[blankPagePanel orderFront:self];
}
/***************************/
- (IBAction)doBlankPage:(id)sender
{
	[blankPagePanel orderOut:self];
	[self insertBlankPageWith:[blankSystemOutlet intValue] :[blankMeasuresOutlet intValue] :(int)[blankWhereOutlet selectedTag]];
}
/***************************/
- (IBAction)cancelBlankPage:(id)sender
{
	[blankPagePanel orderOut:self];
}
/***************************/
- (IBAction)blankUpdateSystems:(id)sender
{
	int value = [sender intValue];
	if ([sender isKindOfClass:[NSTextField class]]) [blankSystemSlider setIntValue:value];
	else [blankSystemOutlet setIntValue:value];
	[blankTotalOutlet setIntValue:(value * [blankMeasuresOutlet intValue])];
}
/***************************/
- (IBAction)blankUpdateMeasures:(id)sender
{
	int value = [sender intValue];
	if ([sender isKindOfClass:[NSTextField class]]) [blankMeasuresSlider setIntValue:value];
	else [blankMeasuresOutlet setIntValue:value];
	[blankTotalOutlet setIntValue:(value * [blankSystemOutlet intValue])];
}
/***************************/
- (void)buildPageArray
{
	ScoreView *score = SCOREVIEW;
	NSEnumerator *enum1;
	Page *page;
	if (score) {
		if (pageArray) {
			[pageArray removeAllObjects];
			pageArray = nil;
		}
		pageArray = [[NSMutableArray alloc] initWithCapacity:2];
		enum1 = [[score pageList] objectEnumerator];
		while ((page = [enum1 nextObject])) {
			[pageArray addObject:[NSNumber numberWithInt:(int)[[page systemList] count]]];
		}
	}
}
/***************************/
- (void)reinstatePagesFromArray:(int)firstPage :(int)newSystems
{
	ScoreView *score = SCOREVIEW;
	int numSystems;
	Page *page;
	int counter = firstPage;
	if (!pageArray) return;
	if (score) {
		page = [[score pageList] objectAtIndex:counter];
		[score addANewPageDuplicatingSystems];
		numSystems = [[pageArray objectAtIndex:counter] intValue];
		[formatter forceSystemsOnPage:page :numSystems];
		numSystems = newSystems;
		counter++;
		page = [[score pageList] objectAtIndex:counter];
		[formatter forceSystemsOnPage:page :numSystems];
		while (counter < [pageArray count]) {		
			numSystems = [[pageArray objectAtIndex:counter] intValue];
			page = [[score pageList] objectAtIndex:counter+1];
			[formatter forceSystemsOnPage:page :numSystems];
			counter++;	
		}
	}
	[formatter recalcPagesToEndFrom:[[score pageList] objectAtIndex:firstPage+1]];
	[pageArray removeAllObjects];
	pageArray = nil;
}
/***************************/
- (void)reinstateBeforePagesFromArray:(int)firstPage :(int)newSystems
{
	ScoreView *score = SCOREVIEW;
	int numSystems;
	Page *page;
	int counter = firstPage;
	if (!pageArray) return;
	if (score) {
		page = [[score pageList] objectAtIndex:counter];
		[score addANewPageDuplicatingSystems];
		numSystems = newSystems;
		[formatter forceSystemsOnPage:page :numSystems];
		numSystems = [[pageArray objectAtIndex:counter] intValue];
		counter++;
		page = [[score pageList] objectAtIndex:counter];
		[formatter forceSystemsOnPage:page :numSystems];
		while (counter < [pageArray count]) {		
			numSystems = [[pageArray objectAtIndex:counter] intValue];
			page = [[score pageList] objectAtIndex:counter+1];
			[formatter forceSystemsOnPage:page :numSystems];
			counter++;	
		}
	}
	[formatter recalcPagesToEndFrom:[[score pageList] objectAtIndex:firstPage+1]];
	[pageArray removeAllObjects];
	pageArray = nil;
}	

/***************************/
- (void)insertBlankPageWith:(int)numSystems :(int)numMeasures :(int)where
{
	ScoreView *score = SCOREVIEW;
	System *system, *fSystem, *lSystem;
	int totalMeasures, i, currentPage, mNum, mCounter;
	Page *page;
	if (score) {
		if (where == BLANK_PAGE_BEFORE) {
			currentPage = [score cPage];
			[self buildPageArray];
			totalMeasures = numSystems * numMeasures;
			page = [[score pageList] objectAtIndex:[score cPage]];
			mNum = [page firstMeasure];
			fSystem = [[page systemList] objectAtIndex:0];
			if (mNum == 0) [[score mM] insertMeasuresAtBeginning:totalMeasures inScore:score];
			else [[score mM] insertMeasuresBefore:mNum number:totalMeasures inScore:score];
			for (i = 0; i < numSystems; i++) {
				[page insertSystemAtTop:numMeasures];
			}
			fSystem = [[page systemList] objectAtIndex:0];
			[fSystem setFirstMeasure:mNum];
			[fSystem resetMeasures];
			mCounter = mNum + [fSystem mInSystem];
			for (i = 1; i < [[page systemList] count]; i++) {
				fSystem = [[page systemList] objectAtIndex:i];
				[fSystem setFirstMeasure:mCounter];
				[fSystem resetMeasures];
				mCounter += [fSystem mInSystem];
			}
			if (mNum == 0) {
				[self hideTS:totalMeasures :score];
				[score buildTimeSigOn:0];	
			}
			fSystem = [[page systemList] lastObject];
			lSystem = [score lastSystemInScore];
			if (fSystem != lSystem) {
				system = [score nextSystem:fSystem];	
				[system setFirstMeasure:[system firstMeasure] + totalMeasures];
				[system resetMeasures];
				while (system != lSystem) {
					system = [score nextSystem:system];
					[system setFirstMeasure:[system firstMeasure] + totalMeasures];
					[system resetMeasures];
				}
			}
			for (i = [score cPage]; i < [[score pageList] count]; i++) {
				[[[score pageList] objectAtIndex:i] resetPageMeasures];
			}
			[score rebuildMeasureNumbersFrom:mNum to:(int)[[score mInfoList] count] - 1];
			[self reinstateBeforePagesFromArray:[score cPage] :numSystems];
            
            [score incrementPedalsAfter:mNum by:totalMeasures];

		}
		else {
			currentPage = [score cPage] + 1;
			if (currentPage >= [[score pageList] count]) {
				[score addANewPage];
			}
			[self buildPageArray];
			totalMeasures = numSystems * numMeasures;
			page = [[score pageList] objectAtIndex:[score cPage]];
			mNum = [page lastMeasure];
			fSystem = [[page systemList] lastObject];
			[[score mM] insertMeasuresAfter:mNum number:totalMeasures inScore:score];
			for (i = 0; i < numSystems; i++) {
				[page insertSystemAfter:fSystem :numMeasures];
				fSystem = [[page systemList] lastObject];
				[fSystem resetMeasures];
			}
			
			lSystem = [score lastSystemInScore];
			system = [score nextSystem:fSystem];	
			[system setFirstMeasure:[system firstMeasure] + totalMeasures];
			[system resetMeasures];
			while (system != lSystem) {
				system = [score nextSystem:system];
				[system setFirstMeasure:[system firstMeasure] + totalMeasures];
				[system resetMeasures];
			}
			for (i = [score cPage]; i < [[score pageList] count]; i++) {
				[[[score pageList] objectAtIndex:i] resetPageMeasures];
			}
			[score rebuildMeasureNumbersFrom:mNum + 1 to:(int)[[score mInfoList] count] - 1];
			[self reinstatePagesFromArray:[score cPage] :numSystems];
			
			[score incrementPedalsAfter:mNum + 1 by:totalMeasures];
		}
		[score clearCache];
		[score flushCache];
		[score setCursor];
		[score drawCursor];
        [score rebuildTempoMap];
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
	}
}
/***************************/
- (IBAction)insertBlankSystemBefore:(id)sender
{
	register int i;
	ScoreView *score = SCOREVIEW;
	System *system, *fSystem, *lSystem;
	Page *page;
	int mNum, numMeasures;	
	if (score) {
		[score undrawCursor];
		mNum = [score cMeasure];
		page = [score findPageOfMeasure:mNum];
		numMeasures = [score measuresPerSystem];
		fSystem = [score findSystemFromMeasure:mNum];
		mNum = [fSystem firstMeasure];
		if ([[page systemList] objectAtIndex:0] == fSystem) { // first system on the page....
			if (mNum == 0) [[score mM] insertMeasuresAtBeginning:numMeasures inScore:score];
			else [[score mM] insertMeasuresBefore:mNum number:numMeasures inScore:score];	
			[page insertSystemAtTop:numMeasures];
			lSystem = [score lastSystemInScore];
			system = [score nextSystem:fSystem];
			[system setFirstMeasure:[system firstMeasure] + numMeasures];
			[system resetMeasures];
			while (system != lSystem) {
				system = [score nextSystem:system];
				[system setFirstMeasure:[system firstMeasure] + numMeasures];
				[system resetMeasures];
			}
		}
		else {
			fSystem = [score previousSystem:fSystem];
			mNum = [fSystem lastMeasure];
			[[score mM] insertMeasuresAfter:mNum number:numMeasures inScore:score];
			[page insertSystemAfter:fSystem :numMeasures];
			lSystem = [score lastSystemInScore];
			system = [score nextSystem:fSystem];
			while (system != lSystem) {
				system = [score nextSystem:system];
				[system setFirstMeasure:[system firstMeasure] + numMeasures];
				[system resetMeasures];
			}
		}
		for (i = [score cPage]; i < [[score pageList] count]; i++) {
			[[[score pageList] objectAtIndex:i] resetPageMeasures];
		}
		[score rebuildMeasureNumbersFrom:mNum to:(int)[[score mInfoList] count] - 1];
		
		[score incrementPedalsAfter:mNum by:numMeasures];
        
		[page centreSystems];
		
		if (mNum == 0) {
			[self hideTS:numMeasures :score];
			[score buildTimeSigOn:0];
			[formatter formatPage:page];
		}		
		[score clearCache];
		[score flushCache];
		[score setCursor];
		[score drawCursor];
        [score rebuildTempoMap];
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
	}
}	

/***************************/
- (IBAction)insertBlankSystemAfter:(id)sender
{
	register int i;
	ScoreView *score = SCOREVIEW;
	System *system, *fSystem, *lSystem;
	Page *page;
	int mNum, numMeasures;	
	if (score) {
		[score undrawCursor];
		mNum = [score cMeasure];
		page = [score findPageOfMeasure:mNum];
		numMeasures = [score measuresPerSystem];
		fSystem = [score findSystemFromMeasure:mNum];
		mNum = [fSystem lastMeasure];
		[[score mM] insertMeasuresAfter:mNum number:numMeasures inScore:score];
		[page insertSystemAfter:fSystem :numMeasures];
		lSystem = [score lastSystemInScore];
		system = [score nextSystem:fSystem];	
		[system resetMeasures];
		while (system != lSystem) {
			system = [score nextSystem:system];
			[system setFirstMeasure:[system firstMeasure] + numMeasures];
			[system resetMeasures];
		}
		for (i = [score cPage]; i < [[score pageList] count]; i++) {
			[[[score pageList] objectAtIndex:i] resetPageMeasures];
		}
		[score rebuildMeasureNumbersFrom:mNum + 1 to:(int)[[score mInfoList] count] - 1];
		
		[score incrementPedalsAfter:mNum + 1 by:numMeasures];
		
		[page centreSystems];
		[score clearCache];
		[score flushCache];
		[score setCursor];
		[score drawCursor];
        [score rebuildTempoMap];
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
	}
}	
/***************************/
- (IBAction)deleteThisMeasure:(id)sender
{
    register int i;
    id score = SCOREVIEW;
    id system, fSystem, lSystem;
    int mNum;
    if ([score isKindOfClass:[ScoreView class]]) {
        mNum = [score cMeasure];
        [score undrawCursor];
        fSystem = [score findSystemFromMeasure:mNum];
        if ([fSystem mInSystem] <= 1) {
            NSAlert *alert = [[NSAlert alloc] init];
           [alert setMessageText:@"Delete Measure Error"];
           [alert setInformativeText:CANT_DELETE_MEASURE_STRING];
           [alert addButtonWithTitle:OK_STRING];
            [alert setAlertStyle:NSAlertStyleWarning];
           [alert beginSheetModalForWindow:[score window] completionHandler:^(NSModalResponse returnCode) {
           }];
        }
        else {
            [[score mM] deleteMeasure:mNum inScore:score];	
            [fSystem deleteSpineAt:mNum];
            lSystem = [score lastSystemInScore];
            [fSystem resetMeasures];	
            if (fSystem != lSystem) {
				system = [score nextSystem:fSystem];	
				while (system != lSystem) {
					[system setFirstMeasure:[system firstMeasure] - 1];
					[system resetMeasures];
					system = [score nextSystem:system];
				}
				[lSystem setFirstMeasure:[lSystem firstMeasure] - 1];	
				[lSystem resetMeasures];
			}
            for (i = [score cPage]; i < [[score pageList] count]; i++) {
                [[[score pageList] objectAtIndex:i] resetPageMeasures];
            }
            [fSystem adjustImages];
			[fSystem adjustAfterDeletion];
            [score rebuildMeasureNumbersFrom:mNum to:(int)[[score mInfoList] count] - 1];
			
            [score rebuildKeySigFrom:mNum to:mNum + 1];  // KAH ADDED THIS
     
			[score decrementPedalsAfter:mNum by:1];
			[score adjustBarlinesStarting:mNum by:1];
			
			[score checkCautionaryTimeSigs];
			[score checkCautionaryKeySigs];
            [fSystem quickRedraw];	
            [score clearCache];
            [score flushCache];
        }
        [score setCursor];
        [score drawCursor];
        [score rebuildTempoMap];

        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************/
- (IBAction)showHideNotePar:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor editShowNoteBrackets];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)removeGraphicClef:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor editRemoveClef];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}	
/***************************/
- (IBAction)showHideGraphics:(id)sender
{	
    [SCOREVIEW undrawCursor];
    [editor editToggleGraphics];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (void)loadOverview
{
    [[NSBundle mainBundle] loadNibNamed:@"Overview" owner:self topLevelObjects:nil];
//    if (overviewObjects) [overviewObjects retain];
    [overviewPanel setFrameAutosaveName:@"OverviewPanel"];
    [overviewPanel setFloatingPanel:YES];
    [overView setController:self];
    [overviewPanel setDelegate:self];
}
/***************************/
- (IBAction)showOverview:(id)sender
{
    if (!overviewPanel) [self loadOverview];
	if ([overviewPanel isVisible]) {
		[overviewPanel orderOut:self];
        [[tbpAll cellWithTag:OVERVIEW_PANEL] setIntValue:0];
	}
	else {
		[overView updateView:SCOREVIEW];
		[overviewPanel orderFront:self];
        [[tbpAll cellWithTag:OVERVIEW_PANEL] setIntValue:1];
	}
}	
/***************************/
- (void)setOverviewScaleFrom:theScore
{
    if (!overviewPanel) [self loadOverview];
    [overView updateView:theScore];
}
/***************************/
- (void)doOverview
{
    if (overviewPanel) {	
        [overView updateView:SCOREVIEW];
    }
}
/***************************/
- (IBAction)straightenAllBeams:(id)sender
{
    id lastBeam = nil;
    id note;
    NSEnumerator *enum1 = [editList objectEnumerator];
    ScoreView *score = SCOREVIEW;
    if (score) {
        [score undrawCursor];
        [editor setEraseRect:editList inScore:score];
        [[score undoer] setUndoType:STRAIGHTEN_BEAM];
        [[score undoer] setNAScore:SCOREVIEW];
        [[score undoer] emptyCopyList];
        while ((note = [enum1 nextObject])) {
            if (isAnyNoteOrRest([note routineCode])) {
                if ([note isBeamed] && [note isFirstNote] && [note beam] != lastBeam) {
                    lastBeam = [note beam];
                    [lastBeam savePositions];
                    [lastBeam setSavey1:[lastBeam y1] y2:[lastBeam y2]];  // KAH ADDED THIS
                    [[score undoer] addNextImage:lastBeam];
  //                  [[score undoer] saveCopy:lastBeam];    // KAH removed this since the beam doesn't need to be copied
					[[note beam] straightenBeam];  // this is a new routine...                    
                }
            }
        }
        [[score pageView] removeEditRect];
        [editor setRedrawMeasures:editList];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************/
- (BOOL)shouldExtractMultiple
{
    return [(NSButton *)extractMultiple state];
}
/***************************/
- (BOOL)forceTie
{
    return [(NSButton *)tieAnything state];
}
/***************************/
- (BOOL)autoFormat
{
    return [(NSButton *)[[preferences autoOutlet] cellAtRow:1 column:0] state];
}
/***************************/
- (IBAction)addCautionaryTS:(id)sender
{
    id thePage = [SCOREVIEW page];
    [thePage addTimeSignatures];
    [SCOREVIEW clearCache];
    [SCOREVIEW flushCache];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)addCautionaryKSDoc:(id)sender
{
	id secSystem;
	id firstSystem = [SCOREVIEW findSystemFromMeasure:0];
	id lastSystem = [SCOREVIEW lastSystemInScore];
	while (firstSystem != lastSystem) {
		secSystem = [SCOREVIEW findSystemFromMeasure:[firstSystem lastMeasure] + 1];
		[firstSystem addCautionaryKSFrom:secSystem];
		firstSystem = secSystem;
	}
	[SCOREVIEW clearCache];
	[SCOREVIEW flushCache];
	[[NSApp mainWindow] makeKeyAndOrderFront:self];
}	
/***************************/
- (IBAction)addCautionaryTSDoc:(id)sender
{
    id secSystem;
    id firstSystem = [SCOREVIEW findSystemFromMeasure:0];
    id lastSystem = [SCOREVIEW lastSystemInScore];
    while (firstSystem != lastSystem) {
        secSystem = [SCOREVIEW findSystemFromMeasure:[firstSystem lastMeasure] + 1];
        [firstSystem addCautionaryTSFrom:secSystem];
        firstSystem = secSystem;
    }
    [SCOREVIEW clearCache];
    [SCOREVIEW flushCache];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)setDensity:(id)sender
{
    int value = ((5 - (int)[sender selectedTag]) * 5) + 10;
    [densitySlider setIntValue:value];
    [densityField setIntValue:value];
}
/***************************/
- (int)breveType
{
   return [preferences breveType];
}
/***************************/
- (float)oddMarginOffset
{
    return [[pageLayoutController oddEven0] floatValue] * measureDiv[measurementUnit];
}
/***************************/
- (float)evenMarginOffset
{
    return [[pageLayoutController oddEven1] floatValue] * measureDiv[measurementUnit];
}
/***************************/
- (IBAction)addNatDots:(id)sender
{
    if (SCOREVIEW) {
        [chooser addCommand:[NSString stringWithUTF8String:dotCom[[sender selectedTag]]]];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************/
- (IBAction)setNatNote:(id)sender
{
#ifdef NA_VERSION_2
    [noteButtons selectCellWithTag:NO_PALETTE];
#else
	if (SCOREVIEW) [[SCOREVIEW scoreNoteButtons] selectCellWithTag:NO_PALETTE];
#endif
	[self clearDots];
    [self clearNatDots];
    if ([(NSButton *)graphicNatButton state])
        [chooser setCommand:[NSString stringWithUTF8String:gNatPaletteCom[[sender selectedTag]]]];
    else
        [chooser setCommand:[NSString stringWithUTF8String:natPaletteCom[[sender selectedTag]]]];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (void)clearNatDots
{
    [natDotButtons selectCellWithTag:NO_DOT];
}
/***************************/
- (BOOL)shouldUseFicta
{
    return [(NSButton *)[preferences usesFicta] state];
}
/***************************/
- (BOOL)shouldUseMensur
{
	if ([preferences barlineType] == MENSUR_BL) return YES;
	return NO;
}
/***************************/
- (BOOL)shouldUseTickBarlines
{
	if ([preferences barlineType] == TICK_BL) return YES;
	return NO;
}
/***************************/
- (IBAction)convertToNathan:(id)sender
{
    [SCOREVIEW undrawCursor];
    [converter doConvertToNathan:editList];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/***************************/
- (IBAction)convertFromNathan:(id)sender
{
    [SCOREVIEW undrawCursor];
    [converter doConvertFromNathan:editList];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/***************************/
- (IBAction)convertToTablature:(id)sender
{
    [SCOREVIEW undrawCursor];
    [converter convertNotesToTablature:editList];
    [SCOREVIEW drawCursor];
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/***************************/
- (BOOL)shouldDrawConductor
{
    return [preferences shouldDrawConductor];
}	
/***************************/
- (IBAction)shiftCourse:(id)sender
{
    [SCOREVIEW undrawCursor];
    [converter shiftLuteNotesDown:editList];
    [SCOREVIEW drawCursor];
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/***************************/
- (IBAction)shiftCourseUp:(id)sender
{
    [SCOREVIEW undrawCursor];
    [converter shiftLuteNotesUp:editList];
    [SCOREVIEW drawCursor];
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/***************************/
- (id)useNaturalsOutlet
{
    return useNaturalsOutlet;
}
/***************************/
- (IBAction)calcTransDirection:(id)sender
{
    [[editor transposer] setDirections:mPFromOutlet :mPToOutlet : mPDirOutlet];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}		
/***************************/
- (IBAction)mapPitches:(id)sender
{
    [[editor transposer] doPitchMap:mPFromOutlet :mPToOutlet :mPDirOutlet
                                   :editList];
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (BOOL)runAsDemo
{
    return runAsDemo;
}
#define NUM_PB_TRACKS 40
#define PB_ROWS 2
#define PB_COLS 20
/***************************/
- (IBAction)tracksOn:(id)sender
{
    register int i, j;
    for (i = 0 ; i < PB_ROWS; i++) {
        for (j = 0 ; j < PB_COLS; j++) {
            [[tracksOutlet cellAtRow:i column:j] setState:YES];
        }
    }
    [tracksSubview display];
}
/***************************/
- (IBAction)tracksOff:(id)sender
{
    register int i, j;
    for (i =0 ; i < PB_ROWS; i++) {
        for (j = 0 ; j < PB_COLS; j++) {
            [[tracksOutlet cellAtRow:i column:j] setState:NO];
        }
    }
    [tracksSubview display];
}
#define NO_SOLO_STAFF -1
/***************************/
- (BOOL)shouldPlayVoice:(int)vNum
{
    int staffID = vNum / VOICES_PER_STAFF;
    int soloStaff = ([(NSButton *)soloOutlet state] ?
                     [soloFormOutlet intValue] - 1 : NO_SOLO_STAFF);
    int solo3Staff = ([self shouldPlaySolo] ?
                      [self playWhichSolo]: NO_SOLO_STAFF);
    if ([(NSButton *)soloOutlet state]) {
        if (staffID == soloStaff) return YES;
        else return NO;
    }
    else if ([self shouldPlaySolo]) {
        if (staffID == solo3Staff) return YES;
        else return NO;
    }
    return YES;
}
/***************************/
#define MAXSTAFFSPACER 79
    enum {SPACING_THIS_SYSTEM = 0, SPACING_SUBSEQUENT_SYSTEMS};
    static int halfSpaces[MAXSTAFFSPACER + 1] = {
        0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
        0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
        0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
        0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
/***************************/
- (IBAction)loadSpacing:(id)sender
{
    register int i;
    float yPos, dist;
    NWStaff *staff, *prevStaff;
    id system = [SCOREVIEW findSystemFromMeasure:[SCOREVIEW cMeasure]];
    NSMutableArray *staffList = [system staffList];
    for (i = 0; i < MAXSTAFFSPACER; i++) {
        halfSpaces[i] = 0;
        if (i < 19)
            [[spacingForm cellAtRow:i column:0] setFloatValue:0.0];
        else if (i < 39)
            [[spacingForm2 cellAtRow:i-19 column:0] setFloatValue:0.0];
        else if (i < 59)
            [[spacingForm3 cellAtRow:i-39 column:0] setFloatValue:0.0];
        else
            [[spacingForm4 cellAtRow:i-59 column:0] setFloatValue:0.0];
    }
    prevStaff = [staffList objectAtIndex:0];
    yPos = [prevStaff y1];
    for (i = 1; i < [staffList count] && i < MAXSTAFFSPACER; i++) {
        staff = [staffList objectAtIndex:i];
        dist = (yPos - ([staff y1] + [staff pointSize]));
        yPos = [staff y1];
        halfSpaces[i-1] = (int)(dist / ([prevStaff pointSize] / 8));
        prevStaff = staff;
    }
    i = 0;
    while (halfSpaces[i]) {
        if (i < 19)
            [[spacingForm cellAtRow:i column:0] setFloatValue:(halfSpaces[i] * .5)];
        else if (i < 39)
            [[spacingForm2 cellAtRow:i-19 column:0] setFloatValue:(halfSpaces[i] * .5)];
        else if (i < 59)
            [[spacingForm3 cellAtRow:i-39 column:0] setFloatValue:(halfSpaces[i] * .5)];
        else
            [[spacingForm4 cellAtRow:i-59 column:0] setFloatValue:(halfSpaces[i] * .5)];
        i++;
    }
}
/***************************/
- (IBAction)setSpacing:(id)sender
{
    register int i;
    id lSystem;
    id 	system;
    id score = SCOREVIEW;
    if (score) {
        [score undrawCursor];
        system = [score findSystemFromMeasure:[score cMeasure]];
        for (i = 0 ; i < MAXSTAFFSPACER; i++) {
            if (i < 19)
                halfSpaces[i] = (int)([[spacingForm cellAtRow:i column:0] floatValue] * 2.0);
            else if (i < 39)
                halfSpaces[i] = (int)([[spacingForm2 cellAtRow:i-19 column:0] floatValue] * 2.0);
            else if (i < 59)
                halfSpaces[i] = (int)([[spacingForm3 cellAtRow:i-39 column:0] floatValue] * 2.0);
            else
                halfSpaces[i] = (int)([[spacingForm4 cellAtRow:i-39 column:0] floatValue] * 2.0);
        }
        if ([spacingHowOutlet selectedTag] == SPACING_THIS_SYSTEM) {
            [self setSystemSpace:system];
        }
        else {
            lSystem = [score lastSystemInScore];
            while (system != lSystem) {
                [self setSystemSpace:system];
                system = [score nextSystem:system];
            }
            [self setSystemSpace:lSystem];
        }
        [score clearCache];
        [score flushCache];
        [score setCursor];
        [score drawCursor];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************/
- (void)setSystemSpace:system
{
    int spaceNum = 0;
    float dist;
    NSMutableArray *staffList = [system staffList];
    while (halfSpaces[spaceNum] > 1.0 && spaceNum < [staffList count] - 1 &&
           spaceNum < MAXSTAFFSPACER) {
        dist = (float)(halfSpaces[spaceNum] *
                       ([(NWStaff *)[staffList objectAtIndex:spaceNum] pointSize] / 8.0));
        [system setDistanceBelow:spaceNum to:dist];
        spaceNum++;
    }
    [system recalcStaffButtons];
    [system recalcBrace];
    [system recalcClefs];
    [system recalcBarlines];
    [system recalcImages];
}
/***************************/
- (IBAction)showSpacingPanel:(id)sender
{
    if (spacingPanel == nil) [self loadMaps];
	if ([spacingPanel isVisible]) {
		[spacingPanel orderOut:sender];
		[[tbpAll cellWithTag:STAFF_SPACING_PANEL] setIntValue:0];
	}
    else {
		[spacingPanel orderFront:sender];
		[[tbpAll cellWithTag:STAFF_SPACING_PANEL] setIntValue:1];
	}
}
/***************************/
/***************************/
- (BOOL)runMidiInBackground
{
//	return YES;
	return [preferences receiveMidiInBackground];
}
/***************************/
- (void)applicationDidBecomeActive:(NSNotification *)notification
{
//    NSLog(@"Become Active");
    if (playingScore == nil) {
        backgroundScore = nil;
        runningInBackground = NO;
        if (midiProc == NOT_ON) [player startKeyboardPlayer];
    }
}
/***************************/
- (void)applicationDidResignActive:(NSNotification *)notification
{
//    NSLog(@"Resign Active");
    if (playingScore == nil) {
        id document;
        NSArray *windowArray = [NSApp windows];
        NSEnumerator *enum1 = [windowArray objectEnumerator];
        ScoreWindow *window;
        while ((window = [enum1 nextObject])) {
            if ([window isKindOfClass:[ScoreWindow class]]) {
                document = [window scoreDocument];
                if (document && ([document isKindOfClass:[ScoreView class]])) {
                    if (![self runMidiInBackground]) [document stopCursor];
                    else {
                        backgroundScore = document;
                        runningInBackground = YES;
                    }
                    if (playingScore) {
                         backgroundScore = document;
                        runningInBackground = YES;
                    }
                }
            }
        }
    }
//    if (midiProc == KEYBOARD && ![self runMidiInBackground]) [player stopKeyboardPlayer];
}
/***************************/
- (ScoreView *)scoreOrBackgroundScore
{
	if (runningInBackground) return backgroundScore;
	else return [self lastScore];
}
/***************************/
- (id)getBackgroundScore
{
	return backgroundScore;
}
/***************************/
- (IBAction)makeHeader:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    NWImage *image;
    while ((image = [enum1 nextObject])) {
        if (isATextImage([image routineCode])) {
            [SCOREVIEW convertToHeader:image];
        }
    }
    [[SCOREVIEW pageView] removeEditRect];
    [SCOREVIEW clearCache];
    [SCOREVIEW flushCache];
}
/***************************/
- (IBAction)removeHeader:(id)sender
{
    [SCOREVIEW convertToText];
    [[SCOREVIEW pageView] removeEditRect];
    [SCOREVIEW clearCache];
    [SCOREVIEW flushCache];	
}
/***************************/
#define NUM_DOT_POSITIONS 5
static float dotPositionArray[NUM_DOT_POSITIONS]={0.30,0.35,0.40,0.45,0.50};
- (float)dotPosition:(float)pSize
{
    int index = [preferences dotPosition];
    return dotPositionArray[index] * pSize;
}
/*******************************/
- (NSColor *)imageColour
{	
    return [imageColourOutlet color];
}
/*******************************/
- (IBAction)setImageColour:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    NWImage *image;
    NSColor *newColor = [self imageColour];
    [SCOREVIEW undrawCursor];
    while ((image = [enum1 nextObject])) {
        [image setImageColor:newColor];
    }
    [SCOREVIEW drawCursor];
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (void)passImageColour:(NSColor *)newColor 
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    NWImage *image;
    [SCOREVIEW undrawCursor];
    while ((image = [enum1 nextObject])) {
        [image setImageColor:newColor];
    }
    [SCOREVIEW drawCursor];
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)restoreImageColour:(id)sender
{
    [imageColourOutlet setColor:[NSColor blackColor]];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)showAccidental:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor doShowAccidental];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)hideAccidental:(id)sender
{
    [SCOREVIEW undrawCursor];
    [editor doHideAccidental];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (int)midiStart
{
	return 1;
}
/*******************************/
- (GuidoConverter *)guidoConverter
{
    return guidoConverter;
}
/*******************************/
- (NoteWriterConverter *)noteWriterConverter
{
    return noteWriterConverter;
}
/*******************************/
- (XMLConverter *)xmlConverter
{
    return xmlConverter;
}
/*******************************/
- (CsoundConverter *)csoundConverter
{
    return csoundConverter;
}
/*******************************/
- (AntescofoConverter *)antescofoConverter
{
    return antescofoConverter;
}
/*******************************/
- (OMConverter *)omConverter
{
    return omConverter;
}
/*******************************/
- (NSColor *)selectionColour
{
    return [preferences selectionColour];
}
/*******************************/
- (IBAction)adjustStems:(id)sender
{
    int dir = (int)[sender selectedTag];
    [SCOREVIEW undrawCursor];
    [editor doAdjustStems:dir];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];    
}
/*******************************/
- (BOOL)shouldEditLyrics
{
    return [(NSButton *)[preferences editLyricsOutlet] state];
}
/*******************************/
- (IBAction)setBeatGrouping:(id)sender
{
    BeatArray bArray = {0,0,0,0,0,0,0,0,0,0,0,0};
    int encodeN, encodeD;
    register int i;
    MeasureInfo *mInfo;
    NSEnumerator *mEnumerator;
    if (SCOREVIEW) {
        for (i = 0; i < NUM_BEATS; i++) bArray[i] = [beatGroupView getBeatArrayAt:i];
        mInfo = [[SCOREVIEW mInfoList] objectAtIndex:[SCOREVIEW cMeasure]];
        encodeN = [mInfo encodeNum];
        encodeD = [mInfo encodeDenom];
        if ([(NSButton *)allInstancesOutlet state]) {
            mEnumerator = [[SCOREVIEW mInfoList] objectEnumerator];
            while ((mInfo = [mEnumerator nextObject])) {
                if ([mInfo encodeNum] == encodeN && [mInfo encodeDenom] == encodeD) {
                    [mInfo setBeatArrayWith:&bArray];
                }
            }
        }
        else {
            [mInfo setBeatArrayWith:&bArray];
        }
    }
}
/*******************************/
- (IBAction)hideThisStaffOnly:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter hideThisStaff];
    [SCOREVIEW resetCursor];
    [SCOREVIEW setCursor];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
- (Preferences *)getPreferences { return preferences; }
/*******************************/
- (IBAction)showToolBar:(id)sender
{
#ifdef NA_VERSION_2
    if ([toolPanel isVisible]) [toolPanel orderOut:self];
	else {
		[toolPanel orderFront:self];
		[toolPanel setFrameAutosaveName:@"ToolPanel"];
	}
#endif
}
/*******************************/
- (IBAction)toggleKeyboard:(id)sender
{
    if ([(NSButton *)[sender selectedCell] state]) {
        [self clavier:self];
    }
    else {
        [[clavier window] orderOut:self];
    }
}
/*******************************/
- (IBAction)toggleLyrics:(id)sender
{
    if ([(NSButton *)[sender selectedCell] state]) {
        [self lyricPanel:self];
    }
    else {
        [lyricPanel orderOut:self];
    }
}
/*******************************/
- (IBAction)toggleImageLibrary:(id)sender
{
	[self showImageLibrary:sender];
}
/*******************************/
- (IBAction)toggleMidi:(id)sender
{
    if ([(NSButton *)[sender selectedCell] state]) {
        [self showMidiSetupPanel:self];
    }
    else {
        [midiSetupPanel orderOut:self];
    }
}
/*******************************/
- (IBAction)togglePreferences:(id)sender
{
    if ([(NSButton *)[sender selectedCell] state]) {
        [self prefsPanel:self];
    }
    else {
        [[preferences prefsPanel] orderOut:self];
    }
}
/*******************************/
- (IBAction)toggleCommandList:(id)sender
{
    if ([(NSButton *)[sender selectedCell] state]) {
        [self showCommandList:self];
    }
    else {
        [commandList orderOut:self];
 //       [tbp05 setIntValue:0];
    }
}
/*******************************/
- (IBAction)doPageLayout:(id)sender
{
    [self pageSetup:sender];
}
/*******************************/
- (IBAction)showGuidoPanel:(id)sender
{
    if (!guidoPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"Guido" owner:self topLevelObjects:nil];
///        if (guidoObjects) [guidoObjects retain];
        [guidoPanel setFrameAutosaveName:@"GuidoPanel"];
        [guidoPanel setDelegate:self];
    }
	if ([guidoPanel isVisible]) {
		[guidoPanel orderOut:self];
		[[tbpAll cellWithTag:GUIDO_PANEL] setIntValue:0];
	}
	else {
		[guidoPanel orderFront:self];
		[[tbpAll cellWithTag:GUIDO_PANEL] setIntValue:1];
	}
}
/*******************************/
- (id)gdImportOutlet
{
    if (!gdImportOutlet) {
        [[NSBundle mainBundle] loadNibNamed:@"Guido" owner:self topLevelObjects:nil];
//        if (guidoObjects) [guidoObjects retain];
        [guidoPanel setFrameAutosaveName:@"GuidoPanel"];
    }
    return gdImportOutlet;
}
/*******************************/
- (id)gdExportOutlet
{
    if (!gdExportOutlet) {
        [[NSBundle mainBundle] loadNibNamed:@"Guido" owner:self topLevelObjects:nil];
//        if (guidoObjects) [guidoObjects retain];
        [guidoPanel setFrameAutosaveName:@"GuidoPanel"];
    }
    return gdExportOutlet;
}
/*******************************/
- (int)guidoLevel	// also called getGuidoLevel in OpenStep
{
    if (!guidoLevel) {
        [[NSBundle mainBundle] loadNibNamed:@"Guido" owner:self topLevelObjects:nil];
 //       if (guidoObjects) [guidoObjects retain];
        [guidoPanel setFrameAutosaveName:@"GuidoPanel"];
    }
    return (int)[guidoLevel selectedTag];
}
/*******************************/
- (BOOL)gdImportBeamNotes
{
    if (!guidoLevel) {
        [[NSBundle mainBundle] loadNibNamed:@"Guido" owner:self topLevelObjects:nil];
 //       if (guidoObjects) [guidoObjects retain];
        [guidoPanel setFrameAutosaveName:@"GuidoPanel"];
    }
    return [(NSButton *)[[self gdImportOutlet] cellAtRow:0 column:0] state];
}
/*******************************/
- (BOOL)isGuidoSpacingOn
{
    if (!guidoLevel) {
        [[NSBundle mainBundle] loadNibNamed:@"Guido" owner:self topLevelObjects:nil];
//        if (guidoObjects) [guidoObjects retain];
        [guidoPanel setFrameAutosaveName:@"GuidoPanel"];
    }
    if ([self guidoLevel] <= GUIDO_BASIC) return NO;
    else return [(NSButton *)[gdExportOutlet cellAtRow:GD_SPACE column:0] state];
    return NO;
}
/*******************************/
- (BOOL)shouldIncludeGraphics
{
    if (!guidoLevel) {
        [[NSBundle mainBundle] loadNibNamed:@"Guido" owner:self topLevelObjects:nil];
//        if (guidoObjects) [guidoObjects retain];
        [guidoPanel setFrameAutosaveName:@"GuidoPanel"];
    }
    if ([self guidoLevel] == GUIDO_NOTESONLY) return NO;
    return [(NSButton *)gdIncludeGraphics state];
}
/*******************************/
- (BOOL)includeGuidoSlurData
{
   if (!guidoLevel) {
       [[NSBundle mainBundle] loadNibNamed:@"Guido" owner:self topLevelObjects:nil];
//       if (guidoObjects) [guidoObjects retain];
        [guidoPanel setFrameAutosaveName:@"GuidoPanel"];
    }
    if ([self guidoLevel] < GUIDO_ADVANCED) return NO;
    return [(NSButton *)[gdExportOutlet cellAtRow:GD_SLURDATA column:0] state];
}
/*******************************/
- (BOOL)includeGuidoBeamData
{
   if (!guidoLevel) {
       [[NSBundle mainBundle] loadNibNamed:@"Guido" owner:self topLevelObjects:nil];
//       if (guidoObjects) [guidoObjects retain];
        [guidoPanel setFrameAutosaveName:@"GuidoPanel"];
    }
    if ([self guidoLevel] < GUIDO_ADVANCED) return NO;
    return [(NSButton *)[gdExportOutlet cellAtRow:GD_BEAMDATA column:0] state];
}
/*******************************/
- (BOOL)includeGuidoPageLayout
{
   if (!guidoLevel) {
       [[NSBundle mainBundle] loadNibNamed:@"Guido" owner:self topLevelObjects:nil];
//       if (guidoObjects) [guidoObjects retain];
        [guidoPanel setFrameAutosaveName:@"GuidoPanel"];
    }
    if ([self guidoLevel] < GUIDO_ADVANCED) return NO;
    return [(NSButton *)[gdExportOutlet cellAtRow:GD_PAGEFORMAT column:0] state];
}
/*******************************/
- (BOOL)includeGuidoSystemLayout
{
   if (!guidoLevel) {
       [[NSBundle mainBundle] loadNibNamed:@"Guido" owner:self topLevelObjects:nil];
//       if (guidoObjects) [guidoObjects retain];
       [guidoPanel setFrameAutosaveName:@"GuidoPanel"];
    }
    if ([self guidoLevel] < GUIDO_ADVANCED) return NO;
    return [(NSButton *)[gdExportOutlet cellAtRow:GD_SYSTEMFORMAT column:0] state];
}
/*******************************/
- (BOOL)includeGuidoStaffLayout
{
   if (!guidoLevel) {
       [[NSBundle mainBundle] loadNibNamed:@"Guido" owner:self topLevelObjects:nil];
//       if (guidoObjects) [guidoObjects retain];
        [guidoPanel setFrameAutosaveName:@"GuidoPanel"];
    }
    if ([self guidoLevel] < GUIDO_ADVANCED) return NO;
    return [(NSButton *)[gdExportOutlet cellAtRow:GD_STAFFFORMAT column:0] state];
}
/*******************************/
- (BOOL)includeGuidoFontData
{
   if (!guidoLevel) {
       [[NSBundle mainBundle] loadNibNamed:@"Guido" owner:self topLevelObjects:nil];
//       if (guidoObjects) [guidoObjects retain];
        [guidoPanel setFrameAutosaveName:@"GuidoPanel"];
    }
    if ([self guidoLevel] < GUIDO_ADVANCED) return NO;
    return [(NSButton *)[gdExportOutlet cellAtRow:GD_FONTDATA column:0] state];
}
/*******************************/
- (IBAction)toggleCopyTypes:(id)sender
{
    if ([(NSButton *)[sender selectedCell] state]) {
        [self showCopyTypesPanel:sender];
    }
    else {
        [copyTypesPanel orderOut:self];
    }
}
/****************************************/
- (IBAction)toggleTextLibrary:(id)sender
{
    if ([(NSButton *)[sender selectedCell] state]) {
        [self showTextLibrary:sender];
    }
    else {
        [textLibraryPanel orderOut:self];
    }
}
/****************************************/
- (IBAction)toggleGuido:(id)sender
{
    if ([(NSButton *)[sender selectedCell] state]) {
        [self showGuidoPanel:sender];
    }
    else {
        [guidoPanel orderOut:self];
    }
}
/****************************************/
- (IBAction)showHelp:(id)sender
{
    [NSApp showHelp:sender];
}
/****************************************/
- (IBAction)showWebHelp:(id)sender
{
    [[NSWorkspace sharedWorkspace] openURL:[NSURL fileURLWithPath:@"/Library/Documentation/Help/NoteAbilityProHelp.help/Contents/Resources/English.lproj/NoteAbilityProHelp.htm"]];
}
/****************************************/
- (IBAction)showPDFHelp:(id)sender
{
    [[NSWorkspace sharedWorkspace] openURL:[NSURL fileURLWithPath:@"/Library/Documentation/Help/NoteAbilityProHelp.pdf"]];
}
/****************************************/
- (IBAction)togglePanic:(id)sender
{
    if ([(NSButton *)[sender selectedCell] state]) {
        [self showPanicPanel:sender];
    }
    else {
        [panicPanel orderOut:self];
    }
}
/****************************************/
- (IBAction)toggleOverview:(id)sender
{
    if ([(NSButton *)[sender selectedCell] state]) {
        [self showOverview:sender];
    }
    else {
        [overviewPanel orderOut:self];
    }
}
/****************************************/
- (IBAction)toggleRecorder:(id)sender
{
    if ([(NSButton *)[sender selectedCell] state]) {
        [self recorderPanel:sender];
    }
    else {
       [[newMidiRecorder window] orderOut:self];
    }
}
/****************************************/
- (IBAction)toggleExtractPanel:(id)sender
{
    if ([(NSButton *)[sender selectedCell] state]) {
        [self extractPanel:sender];
    }
    else {
        [extractPanel orderOut:self];
    }
}
/****************************************/
- (IBAction)toggleDocSizePanel:(id)sender
{
    if ([(NSButton *)[sender selectedCell] state]) {
        [self showDocSizePanel:sender];
    }
    else {
        [docSizePanel orderOut:self];
    }
}
/****************************************/
- (IBAction)toggleSpacingPanel:(id)sender
{
    if ([(NSButton *)[sender selectedCell] state]) {
        [self showSpacingPanel:sender];
    }
    else {
        [spacingPanel orderOut:self];
    }
}
/****************************************/
#define MIDIRECORDER 55555
- (BOOL)validateMenuItem:(NSMenuItem *)item 
{
    NSInteger tag = [item tag];
    BOOL rulerOn = NO;
    BOOL buttonsOn = YES;
	BOOL multi = NO;
    ScoreView *theScore = SCOREVIEW;
    BOOL exists = (theScore && [theScore isKindOfClass:[ScoreView class]] ? YES : NO);
    if (exists && [theScore hasVerticalRuler]) rulerOn = YES;
    if (exists && ![theScore shouldDrawButtons]) buttonsOn = NO;
    if (exists && [theScore multiPageDisplay]) multi = YES;
    if (tag >= 100000 && exists) {
        return YES;        
    }
    switch (tag) {
            
        case MIDIRECORDER: return YES;
            
        case 2000:
            if (exists && [[theScore undoer] canUndo]) return YES;
            else return NO;
            break;
        case 2023:
            if (exists && [[theScore undoer] canRedo]) return YES;
            else return NO;
            break;
        case 0:
        case 1026:
		case 1022:
        case 11000:
        case 11002:
        case 11023:
        case 11024:
		case 11035:
 		case 11036:
		case 11037:
		case 11038:
		case 11039:
		case 11040:
		case 11041:
		case 11042:
		case 11043:
        case 11044:
        case 11045:
			return YES;
            break;
        case MENU_SHOWRULER:
            if (rulerOn) [[NSApp rulerMenu] setTitle:@"Hide Ruler"];
            else [[NSApp rulerMenu] setTitle:@"Show Ruler"];
			[[NSApp rulerMenu] setEnabled:exists];
            return exists;
        case MENU_HIDEBUTTONS:
            if (buttonsOn) {
                [hideButtonsMenu setTitle:@"Hide All Buttons"];
            }
            else {
                [hideButtonsMenu setTitle:@"Show All Buttons"];
            }
            return exists;
		case 3015:
			if (multi) [multiPageMenu setTitle:@"Single Page Display"];
            else [multiPageMenu setTitle:@"Multi Page Display"];
			return exists;
        case MENU_CLOSE:
        case MENU_SAVE:
        case MENU_SAVEAS:
        case MENU_SAVETO:
        case 1019:
        case 1020:
        case MENU_REVERTOSAVED:
        case MENU_PAGESETUP:
        case MENU_PRINT:
        case MENU_PRINTALL:
        case MENU_PLAYSCORE:
        case MENU_PLAYSELECTION:
		case 1023:
 		case 1024:
 		case 1027:
		case 2002:
        case 2003:
        case 2004:
        case 2006:
        case 2007:
        case 2008:
        case 2009:
        case 2010:
        case 2012:
        case 2013:
        case 2015:
        case 2016:
        case 2017:
		case 2018:
		case 2019:
        case 2020:
        case 2021:
        case 2022:
        case 2024:
        case 3002:
        case 3004:
        case 3017:
        case 3008:
        case 3009:
        case 3011:
        case 3013:
        case 3014:
        case 3016:
		case 3018:
		case 3019:
		case 3021:
		case 3022:
        case 4000:
        case 4009:
        case 4010:
        case 4011:
        case 4012:
        case 4013:        
        case 4014:        
        case 4015:        
        case 4016:        
        case 5000:
        case 5001:
        case 5002:
        case 5004:
        case 5005:
        case 5006:
        case 5007:
        case 5008:
        case 5010:
        case 5012:
        case 5013:
        case 5014:
        case 5015:
        case 5016:
        case 5017:
        case 5018:
        case 5019:
        case 5020:
        case 5021:
        case 5022:
        case 5023:
		case 5024:
		case 5025:
		case 5026:
		case 5027:
		case 5028:
		case 5029:
//        case 1:
//       case 2:
        case -1:
        case 6003:
        case 6004:
        case 6005:
        case 6007:
        case 6008:
        case 6010:
        case 6011:
        case MENU_ADDNATURAL:
        case 6013:
        case 6014:
        case 6015:
        case 6016:
        case 6017:
        case 6018:
        case 7000:
        case 7001:
        case 7002:
        case 7004:
        case 7005:
		case 7006:
		case 7007:
		case 7008:
		case 7009:
		case 7010:
        case 8000:
        case 8001:
        case 8002:
        case 8003:
        case 8004:
        case 9000:
        case 9001:
        case 9003:
        case 9004:
        case 9005:
        case 9006:
        case 9007:
        case 9008:
		case 9009:
        case 10000:
        case 10001:
        case 10002:
        case 10003:
        case 10004:
		case 10005:
		case 10006:
		case 10100:
		case 10101:
		case 10102:
		case 10103:
		case 10104:
 		case 10105:
		case 10106:
 		case 10107:
        case 10108:
        case 11007:
        case 11016:
        case 11017:
        case 11020:
        case 11021:
        case 11022:
        case 11025:
        case 11026:
        case 11027:
        case 11028:
        case -100:
        case 100:
		case 1025:
		case 40001:
		case 40002:
		case 40003:
		case TS_ENABLE_SCORE:
		case TS_DISABLE_SCORE:
		case TS_ENABLE_SYSTEM:
		case TS_DISABLE_SYSTEM:
		case KS_ENABLE_SCORE:
		case KS_DISABLE_SCORE:
		case KS_ENABLE_SYSTEM:
		case KS_DISABLE_SYSTEM:
		return exists;
    }
    return YES;
}
/****************************************/
- (BOOL)antialiasingOn
{
    return [(NSButton *)[preferences antialiasingOutlet] state];
}
/****************************************/
- (IBAction)showRuler:(id)sender
{
	
    [NSApp showRuler:sender];
}
/****************************************/
- (id)showRulerButton { return showRulerButton; }
/****************************************/
- (BOOL)isOptimized
{
    return optimized;
}
/****************************************/
- (IBAction)createPartialMeasure:(id)sender
{
    int num = [pMTSView numerator];
    int denom = [pMTSView denominator];
    BOOL shouldExclude = [(NSButton *)pMShouldExclude state];
    if (SCOREVIEW) {
        [SCOREVIEW undrawCursor];
        [formatter makePartialMeasure:[SCOREVIEW cMeasure] :num :denom :shouldExclude];
        [SCOREVIEW setCursor];
        [SCOREVIEW drawCursor];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];	
		[SCOREVIEW calcScoreDurations];
    }
}
/****************************************/
- (IBAction)transposePlayback:(id)sender
{
    [SCOREVIEW undrawCursor];    
    [editor editTransposePlayback]; 
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/****************************************/
- (IBAction)cancelTranspose:(id)sender
{
    [SCOREVIEW undrawCursor];    
    [editor editCancelTranspose]; 
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/****************************************/
- (IBAction)fillAcross:(id)sender
{
     if (SCOREVIEW) {
        [SCOREVIEW undrawCursor];
        activity = PASTING;
        [editor editorFillAcross:[fillAcrossOutlet intValue]];
        activity = NULL_ACTIVITY;
        [SCOREVIEW setCursor];
        [SCOREVIEW drawCursor];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];	
    }
}
/****************************************/
- (IBAction)fillDown:(id)sender
{
     if (SCOREVIEW) {
        [SCOREVIEW undrawCursor];
        activity = PASTING;
        [editor editorFillDown:[fillDownOutlet intValue]];
        activity = NULL_ACTIVITY;
        [SCOREVIEW setCursor];
        [SCOREVIEW drawCursor];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];	
    }
}
/****************************************/
- (BOOL)quickKeysOn
{
    return [preferences useQuickKeys];
}
/****************************************/
- (NSMatrix *) qtNameForm { return qtNameForm; }
/***************************/
- (IBAction)nextPage:(id)sender
{
    NSInteger value = ([sender isKindOfClass:[NSMatrix class]] ? [sender selectedTag] : [(NSButton *)sender tag]);
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [SCOREVIEW scoreNextPage:(int)value];
}
/***************************/
- (IBAction)doGliss:(id)sender
{
#ifdef NA_VERSION_2
	   int type = [glissTypeOutlet selectedTag];
#else
    NSInteger type = [sender selectedTag];
#endif
	NSInteger lineType = [glissLineTypeOutlet selectedTag];
    [editor editorGlissNotes:(int)type :(int)lineType];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
#ifdef NA_VERSION_3
- (void)doGlissWith:(int)type
{
	NSInteger lType = [glissLineTypeOutlet selectedTag];
    [editor editorGlissNotes:type :(int)lType];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
#endif
/***************************/
- (IBAction)changeGlissType:(id)sender
{
    NSInteger type = [glissTypeOutlet selectedTag];
    [editor editorChangeGliss:(int)type];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)removeGliss:(id)sender
{
    [editor editorRemoveGliss];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (id)playingScore
{
    return playingScore;
}
/***************************/
- (id)lastScore
{
    id document, window;
    NSArray *windowArray = [NSApp windows];
    NSEnumerator *enum1 = [windowArray objectEnumerator];
    while ((window = [enum1 nextObject])) {
#ifdef NA_VERSION_2
        document = [window contentView];
        if (document && ([document isKindOfClass:[ScoreView class]])) {
            return document;
        }
#else
		if ([window isKindOfClass:[ScoreWindow class]]) {
			document = [window scoreDocument];
			if (document && ([document isKindOfClass:[ScoreView class]])) {
				return document;
			}
		}
#endif
    }
    return nil;
}
/***************************/
- (IBAction)shiftGlissStart:(id)sender
{
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    ScoreView *score = SCOREVIEW;
    if (score) {
        [score undrawCursor];
        [[score pageView] removeEditRect];
        [editor setEraseRect:editList inScore:score];
        [[score undoer] setUndoType:SHIFT_GLISS_START];
        [[score undoer] setNAScore:score];
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode])) {
                [[score undoer] saveCopy:image];
                [image incrementGlissStart:(int)[(NSButton *)sender tag] * -1];
            }
        }
        [[score pageView] removeEditRect];
        [editor setRedrawMeasures:editList];
        [score drawCursor];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************/
static	char *const filterPitches[12] =
{"C","C#/Db","D","D#/Eb","E","F","F#/Gb", "G", "G#/Ab", "A", "A#/Bb", "B"};
#define FILTER_BASE_PITCH 24
/***************************/
- (IBAction)shiftGlissEnd:(id)sender
{
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    ScoreView *score = SCOREVIEW;
    if (score) {
        [score undrawCursor];
        [[score pageView] removeEditRect];
        [editor setEraseRect:editList inScore:score];
        [[score undoer] setUndoType:SHIFT_GLISS_END];
        [[score undoer] setNAScore:score];
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode])) {
                [[score undoer] saveCopy:image];
                [image incrementGlissEnd:(int)[(NSButton *)sender tag]];
            }
        }
        [[score pageView] removeEditRect];
        [editor setRedrawMeasures:editList];
        [score drawCursor];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************/
- (IBAction)filterImages:(id)sender
{
    int pc1, pc2, pco1, pco2;
    pc1 = [filterPC1Slider intValue];
    pc2 = [filterPC2Slider intValue];
    pco1 = [filterP1Slider intValue] + ([filterOct1Outlet intValue] * 12) + FILTER_BASE_PITCH;
    pco2 = [filterP2Slider intValue] + ([filterOct2Outlet intValue] * 12) + FILTER_BASE_PITCH;
    [editor editFilterImages:filterTypeOutlet :pc1 :pc2 :pco1 :pco2];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
/***************************/
- (IBAction)filterSetType:(id)sender
{
    NSInteger tag = [(NSButton *)[sender selectedCell] tag];
    if (tag == FILTER_NR && [(NSButton *)[sender selectedCell] state] == YES) {
        [[filterTypeOutlet cellAtRow:FILTER_NOTNR column:0] setState:NO];
        [[filterTypeOutlet cellAtRow:FILTER_PC1 column:0] setState:NO];
        [[filterTypeOutlet cellAtRow:FILTER_PC2 column:0] setState:NO];
        [[filterTypeOutlet cellAtRow:FILTER_PCO1 column:0] setState:NO];
        [[filterTypeOutlet cellAtRow:FILTER_PCO2 column:0] setState:NO];
    }
    else if (tag == FILTER_NOTNR && [(NSButton *)[sender selectedCell] state] == YES) {
        [[filterTypeOutlet cellAtRow:FILTER_NR column:0] setState:NO];
        [[filterTypeOutlet cellAtRow:FILTER_DYN column:0] setState:NO];
        [[filterTypeOutlet cellAtRow:FILTER_GRA column:0] setState:NO];
    }
    else if (tag == FILTER_PC1 && [(NSButton *)[sender selectedCell] state] == YES) {
	[[filterTypeOutlet cellAtRow:FILTER_NR column:0] setState:NO];
    }
    else if (tag == FILTER_PC2 && [(NSButton *)[sender selectedCell] state] == YES) {
	[[filterTypeOutlet cellAtRow:FILTER_NR column:0] setState:NO];
    }
    else if (tag == FILTER_PCO1 && [(NSButton *)[sender selectedCell] state] == YES) {
	[[filterTypeOutlet cellAtRow:FILTER_NR column:0] setState:NO];
    }
    else if (tag == FILTER_PCO2 && [(NSButton *)[sender selectedCell] state] == YES) {
	[[filterTypeOutlet cellAtRow:FILTER_NR column:0] setState:NO];
    }
}
/***************************/
- (IBAction)filterSetPC1:(id)sender
{
    int index = [sender intValue];
    [filterPC1Outlet setStringValue:[NSString stringWithUTF8String:filterPitches[index]]];
}
/***************************/
- (IBAction)filterSetPC2:(id)sender
{
    int index = [sender intValue];
    [filterPC2Outlet setStringValue:[NSString stringWithUTF8String:filterPitches[index]]];
}
/***************************/
- (IBAction)filterSetP1:(id)sender
{
    int index = [sender intValue];
    [filterP1Outlet setStringValue:[NSString stringWithUTF8String:filterPitches[index]]];
}
/***************************/
- (IBAction)filterSetP2:(id)sender
{
    int index = [sender intValue];
    [filterP2Outlet setStringValue:[NSString stringWithUTF8String:filterPitches[index]]];
}
/***************************/
- (IBAction)filterClearChecks:(id)sender
{
    register int i;
    for (i = 0; i < NUM_FILTER_ITEMS; i++) {
        [[filterTypeOutlet cellAtRow:i column:0] setState:NO];
    }
}
/***************************/
- (IBAction)convertNotesToRests:(id)sender
{
    [editor editConvertNotes];
}
/***************************/
- (IBAction)convertRestsToNotes:(id)sender
{
    [editor editConvertRests];
}
/***************************/
- (BOOL)isMidiInputOn
{
    return [(NSButton *)[preferences midiInputOn] state];
}
/***************************/
//- (id) scheduler { return scheduler; }
/***************************/
- (IBAction)fermAddImage:(id)sender
{
#ifdef NA_VERSION_2
	int type = [fermTypeOutlet selectedTag];
#else	
    int type = (int)[sender selectedTag];
#endif
    [self fermAddWith:type];
}
/***************************/
- (void)fermAddWith:(int)type
{
    int pos = (int)[fermAboveOutlet selectedTag];
    int dist =  [fermDistOutlet intValue];
    int horOff = [fermHorOutlet intValue];
    [editor editAddFermata:type :pos :dist :horOff :fermTextOutlet :0];  //added acc outlet
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)fermRemoveImage:(id)sender
{
    [editor editRemoveFermata];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)fermChangePos:(id)sender
{
    int pos = (int)[fermAboveOutlet selectedTag];
    int dist =  [fermDistOutlet intValue];
    int horOff = [fermHorOutlet intValue];
    [editor editChangeFermata:pos :dist :horOff];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)showMidiPortPanel:(id)sender
{

}
/***************************/
- (IBAction)setMidiPort:(id)sender
{

}
/*******************************/
- (id)controllerRedoOutlet;
{
    return controllerRedoOutlet;
}
/*******************************/
- (id)controllerUndoOutlet;
{
    return controllerUndoOutlet;
}

- (id)undoMenu
{
    return undoMenu;
}
/*******************************/
- (id)redoMenu
{
    return redoMenu;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"dealloc Controller\n");
#endif	
 }
/*******************************/
- (IBAction)makeTextLarger:(id)sender
{
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    [SCOREVIEW undrawCursor];
    while ((image = [enum1 nextObject])) {
        if (isATextImage([image routineCode])) {
            [image makeLarger];
        }
    }
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/*******************************/
- (IBAction)makeTextSmaller:(id)sender
{
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    [SCOREVIEW undrawCursor];
    while ((image = [enum1 nextObject])) {
        if (isATextImage([image routineCode])) {
            [image makeSmaller];
        }
    }
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [[SCOREVIEW pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/***************************/
- (IBAction)symbolAddImage:(id)sender
{
#ifdef NA_VERSION_2
    int type = (int)[symbolTypeOutlet selectedTag];
#else
    int type = (int)[sender selectedTag];
#endif
    [self symbolAddWith:type];
}
/***************************/
- (void)symbolAddWith:(int)type
{
    int pos = (int)[symbolAboveOutlet selectedTag];
    int dist =  [symbolDistOutlet intValue];
    int horOff = [symbolHorOutlet intValue];
    int acc = (int)[symbolAccOutlet selectedTag];
    if (type == 19)
        [editor editAddFermata:type :pos :dist :horOff :symbolTextOutlet :acc];
    else 
        [editor editAddFermata:type :pos :dist :horOff :nil :acc];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)symbolRemoveImage:(id)sender
{
    [editor editRemoveFermata];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (IBAction)symbolChangePos:(id)sender
{
    int pos = (int)[symbolAboveOutlet selectedTag];
    int dist =  [symbolDistOutlet intValue];
    int horOff = [symbolHorOutlet intValue];
    [editor editChangeFermata:pos :dist :horOff];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/***************************/
- (int)mNumEvery
{
    return [everyMOutlet intValue];
}
/***************************/
- (int)mNumCode
{
    int location = 0;
    id matrix = [preferences prefMNLocation];
    if ([(NSButton *)[matrix cellAtRow:0 column:0] state]) location += 1;
    if ([(NSButton *)[matrix cellAtRow:1 column:0] state]) location += 2;
    if ([(NSButton *)[matrix cellAtRow:2 column:0] state]) location += 4;
    if (location < 1) location = 1;
    return location;
}
/***************************/
- (void)setInspectorMeasureNum:(MNStructure)mn
{
    int location = mn.location;
    if (location < 1) location = 1;
    [mNumWhichOutlet selectCellWithTag:mn.which];
    [everyMOutlet setIntValue:mn.every];
    [mNumStyleOutlet selectCellWithTag:mn.style];
    [mNumBarlineOutlet selectCellWithTag:mn.barline];
    [distanceSlider setIntValue:mn.distance];
    [distanceOutlet setIntValue:mn.distance];
    [horizontalSlider setIntValue:mn.horOffset];
    [horizontalOutlet setIntValue:mn.horOffset];
    [measureNumberTypeOutlet selectCellWithTag:mn.type];
    if (location >= 4) {
        [[aboveSystemOutlet cellAtRow:MNUM_ALL column:0] setState:YES];
        location -= 4;
    }
    else [[aboveSystemOutlet cellAtRow:MNUM_ALL column:0] setState:NO];
    if (location >= 2) {
        [[aboveSystemOutlet cellAtRow:MNUM_BELOW column:0] setState:YES];
        location -= 2;
    }
    else [[aboveSystemOutlet cellAtRow:MNUM_BELOW column:0] setState:NO];
    if (location) [[aboveSystemOutlet cellAtRow:MNUM_ABOVE column:0] setState:YES];
    else [[aboveSystemOutlet cellAtRow:MNUM_ABOVE column:0] setState:NO];
    [mNumViewOutlet drawMNumber:self];
    [mNumView2Outlet drawMNumber:self];
}
/***************************/
- (void)setInspectorLineWidth:(float)defaultWidth
{
    [lineWidthField setFloatValue:defaultWidth];
    [lineWidthSlider setIntValue:(int)(defaultWidth * 4.0)];
}
/***************************/
- (void)updateStaffNumbers:(int)sNum
{
    [staffNumberOutlet setIntValue:sNum+1];
    [staffSliderOutlet setIntValue:sNum+1];
    [staffLabelsNumOutlet setIntValue:sNum+1]; 
    [staffLabelsSlider setIntValue:sNum+1];
    [staffSizeNumOutlet setIntValue:sNum+1]; 
    [staffSizeSlider setIntValue:sNum+1];
}
/***************************/
- (IBAction) clearStaffTypes:(id)sender
{  
    System *system;
    NWStaff *staff;
    ScoreView *score = SCOREVIEW;
    if (score) {
        system = [score findSystemFromMeasure:[score cMeasure]];
        staff = [system findStaffObjIfPresentOrHiddenWithGNum:[score gStaffNumber]];
        [staff clearSwitchList]; 
    }
    [SCOREVIEW clearCache];
    [SCOREVIEW flushCache];
}
/***************************/
- (id)staffView {return staffView;}
/***************************/
- (IBAction)showDulcimer:(id)sender
{
    if (dulcimerPanel == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"Lute" owner:self topLevelObjects:nil];
//        if (luteObjects) [luteObjects retain];
        [dulcimerPanel setFrameAutosaveName:@"DulcimerPanel"];
        [dulcimerPanel setDelegate:self];
        [dulcimerPanel setFloatingPanel:YES];
        if (SCOREVIEW) [dulcimerPanel setNextResponder:SCOREVIEW];
        [guitarPanel setFrameAutosaveName:@"GuitarPanel"];
        [guitarPanel setDelegate:self];
        [guitarPanel setFloatingPanel:YES];
        if (SCOREVIEW) [guitarPanel setNextResponder:SCOREVIEW];
   }
	if ([dulcimerPanel isVisible]) [dulcimerPanel orderOut:self];
	else [dulcimerPanel orderFront:sender];
}
/***************************/
- (IBAction)setDulcimerRhythm:(id)sender
{
    NSInteger index = [sender selectedTag];
	id dButton;
	if (SCOREVIEW) {
#ifdef NA_VERSION_2
		dButton = dotButtons;
#else
		dButton = [SCOREVIEW scoreDotButton];
#endif
		[chooser setCommand:[NSString stringWithUTF8String:dulcimerCom[index]]];
		[self passPalette:[NSString stringWithUTF8String:dulcimerCom[index]]];
#ifdef NA_VERSION_2
		if (index == 1) [dButton selectCellWithTag:ONE_DOT];
		else if (index == 3) [dButton selectCellWithTag:ONE_DOT];
		else if (index == 5) [dButton selectCellWithTag:ONE_DOT];
#else
		if (index == 1) [dButton setState:YES];
		else if (index == 3) [dButton setState:YES];
		else if (index == 5) [dButton setState:YES];
#endif
	}
}
/***************************/
#define DULCIMER_FRETS 25
static	char *const dulcimerText[DULCIMER_FRETS] =
{"0","0","1","1+","2","3","3","4","4","5","6","6+","7","7","8","8+","9","10","10","11","11","12","13","13+","14"};
#define GUITAR_FRETS 17
enum { NO_STEM, STEM_BELOW, STEM_ABOVE};
- (IBAction)dulcimerEvent:(id)sender
{
    int pitch = 0;
    int string = 0;
    int index = (int)[sender selectedTag];
    int stemOption = (int)[dulcimerStemOutlet selectedTag];
    int startPos = 0;
    int tabType = (int)[dulcimerPosOutlet selectedTag];
    float originalDur;
    float duration = 0.0;
    if (index >= 300) {
        index -= 300;
        pitch = [dString1Outlet intValue] + index;
        string = 1;
    }            
    else if (index >= 200) {
        index -= 200;
        pitch = [dString2Outlet intValue] + index;
        string = 2;
    }            
    else if (index >= 100) {
        index -= 100;
        pitch = [dString3Outlet intValue] + index;
        string = 3;
    }            
    else {
        pitch = [dString4Outlet intValue] + index;
        string = 4;
    }            
    if (pitch && string) [player playSingleNote:pitch for:0.5 inScore:[self scoreView]];	
    duration = dulcimerConvert[[dulcimerIncrement selectedTag]];
    originalDur = duration;
    if ([self tuplet])  duration = duration * [self inTimeOf] / [self tuplet];
    [chooser enterDulcimer:pitch :string : dulcimerText[index] :duration :stemOption :tabType];
    switch (stemOption) {
        case NO_STEM:
              break;
        case STEM_BELOW:
            if ([(NSButton *)extendStemsOutlet state]) startPos = ((string-1) * 4) -2;
            else startPos = -2;
           [chooser enterTabStem:stemOption :(int)[dulcimerIncrement selectedTag]  :originalDur :startPos];
           break;
        case STEM_ABOVE:
            if ([(NSButton *)extendStemsOutlet state]) startPos = ((string-1) * 4) + 2;
            else {
                if ([dulcimerStringOutlet selectedTag] == 0) startPos = 11;
                else startPos = 15;
            }
            [chooser enterTabStem:stemOption :(int)[dulcimerIncrement selectedTag]  :originalDur :startPos];
            break;
    }
    [SCOREVIEW incrementCursorBy:duration];
}
/*******************************/
- (float)dulcimerIncrement
{
    return dulcimerConvert[[dulcimerIncrement selectedTag]];
}
/*******************************/
- (IBAction)tabFormSlur:(id)sender
{
    [editor editFormTabSlur:(int)[dulcimerStemOutlet selectedTag]];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)tabFormTie:(id)sender
{
    [editor editFormTabTie:(int)[dulcimerStemOutlet selectedTag]];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (float)defaultStemLength
{
    return [preferences defaultStemLength];
}
/*******************************/
- (NSFont *)tablatureFont
{
    return [preferences tablatureFont];
}
/*******************************/
- (BOOL)autoBeam
{
    return [preferences autoBeam];
}
/*******************************/
- (IBAction)showGuitar:(id)sender
{
    if (guitarPanel == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"Lute" owner:self topLevelObjects:nil];
  //      if (luteObjects) [luteObjects retain];
        [guitarPanel setFrameAutosaveName:@"GuitarPanel"];
        [guitarPanel setDelegate:self];
        [guitarPanel setFloatingPanel:YES];
        if (SCOREVIEW) [guitarPanel setNextResponder:SCOREVIEW];
        [dulcimerPanel setFrameAutosaveName:@"DulcimerPanel"];
        [dulcimerPanel setDelegate:self];
        [dulcimerPanel setFloatingPanel:YES];
        if (SCOREVIEW) [dulcimerPanel setNextResponder:SCOREVIEW];
    }
	if ([guitarPanel isVisible]) [guitarPanel orderOut:self];
	else [guitarPanel orderFront:sender];
}
/*******************************/
#define MAX_FRET_1 25
#define MAX_FRET_2 50
#define MAX_FRET_3 75
#define MAX_FRET_4 100
#define MAX_FRET_5 125

- (IBAction)guitarEvent:(id)sender
{
    int pitch = 0;
    int string = 0;
    int index = (int)[sender selectedTag];
    int stemOption = (int)[guitarStemOutlet selectedTag];
    int startPos = 0;
    int tabType = (int)[guitarPosOutlet selectedTag];
    float originalDur;
    float duration = 0.0;
    char guitarText[4];
    if (index < MAX_FRET_1) {
        pitch = [gString1Outlet intValue] + index;
        string = 1;
    }            
    else if (index < MAX_FRET_2) {
        index -= MAX_FRET_1;
        pitch = [gString2Outlet intValue] + index;
        string = 2;
    }            
    else if (index < MAX_FRET_3) {
        index -= MAX_FRET_2;
        pitch = [gString3Outlet intValue] + index;
        string = 3;
    }            
    else if (index < MAX_FRET_4) {
        index -= MAX_FRET_3;
        pitch = [gString4Outlet intValue] + index;
        string = 4;
    }            
    else if (index < MAX_FRET_5) {
        index -= MAX_FRET_4;
        pitch = [gString5Outlet intValue] + index;
        string = 5;
    }            
    else {
        index -= MAX_FRET_5;
        pitch = [gString6Outlet intValue] + index;
        string = 6;
    }  
    sprintf((char *)guitarText, "%d", index);      
    if (pitch && string) [player playSingleNote:pitch for:0.5 inScore:[self scoreView]];	
    duration = dulcimerConvert[[guitarIncrement selectedTag]];
    originalDur = duration;
    if ([self tuplet])  duration = duration * [self inTimeOf] / [self tuplet];
    [chooser enterGuitar:pitch :string : (const char *)guitarText :duration :stemOption :tabType];
    switch (stemOption) {
        case NO_STEM:
			break;
        case STEM_BELOW:
            if ([(NSButton *)guitarExtendStemOutlet state]) startPos = ((6 - string) * 2) - 2;
            else startPos = -2;
			[chooser enterTabStem:stemOption :(int)[guitarIncrement selectedTag]  :originalDur :startPos];
			break;
        case STEM_ABOVE:
            if ([(NSButton *)guitarExtendStemOutlet state]) startPos = ((6 - string) * 2) + 3;
            else startPos = 12;
            [chooser enterTabStem:stemOption :(int)[guitarIncrement selectedTag]  :originalDur :startPos];
            break;
    }
    [SCOREVIEW incrementCursorBy:duration];
}
/*******************************/
- (float)guitarIncrement
{
    return dulcimerConvert[[dulcimerIncrement selectedTag]];
}
/*******************************/
- (IBAction)setGuitarRhythm:(id)sender
{
    NSInteger index = [sender selectedTag];
	id dButton;
	if (SCOREVIEW) {
#ifdef NA_VERSION_2
		dButton = dotButtons;
#else
		dButton = [SCOREVIEW scoreDotButton];
#endif
		[chooser setCommand:[NSString stringWithUTF8String:dulcimerCom[index]]];
		[self passPalette:[NSString stringWithUTF8String:dulcimerCom[index]]];
#ifdef NA_VERSION_2
		if (index == 1) [dButton selectCellWithTag:ONE_DOT];
		else if (index == 3) [dButton selectCellWithTag:ONE_DOT];
		else if (index == 5) [dButton selectCellWithTag:ONE_DOT];
#else
		if (index == 1) [dButton setState:YES];
		else if (index == 3) [dButton setState:YES];
		else if (index == 5) [dButton setState:YES];
#endif
	}	
}
/*******************************/
- (IBAction)guitarFormSlur:(id)sender
{
    [editor editFormTabSlur:(int)[guitarStemOutlet selectedTag]];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)guitarFormTie:(id)sender
{
    [editor editFormTabTie:(int)[guitarStemOutlet selectedTag]];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)makeTiesDashed:(id)sender
{
    [editor editMakeTiesDashed];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (IBAction)makeTiesSolid:(id)sender
{
    [editor editMakeTiesSolid];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (int)guidoDataType
{
    return (int)[guidoDataTypeOutlet selectedTag];
}
/*******************************/
- (IBAction)closeMidiSetup:(id)sender
{
    [midiSetupPanel orderOut:self];
    [[tbpAll cellWithTag:3] setIntValue:0];
}
/*******************************/
- (int)octave { return 3; }
/*******************************/
- (IBAction)displayPreview:(id)sender
{
	ScoreView *theScore = SCOREVIEW;
	NSRect frame, pBounds;
	NSEnumerator *enum1;
	PageView *page;
	NSPoint location = {0.0, 0.0};
	if (!previewView) {
        [[NSBundle mainBundle] loadNibNamed:@"Preview" owner:self topLevelObjects:nil];
//        if (previewObjects) [previewObjects retain];]
	}
	if (theScore) {
		frame = [previewView frame];
		page = [[theScore pageViewList] objectAtIndex:0];
		pBounds = [page frame];
		frame.size.width = [[theScore pageViewList] count] * pBounds.size.width;
		frame.size.height = pBounds.size.height;
		[previewView setFrame:frame];
		enum1 = [[theScore pageViewList] objectEnumerator];
		while ((page = [enum1 nextObject])) {
			[previewView addSubview:page];
			[page setFrameOrigin:location];
			pBounds = [page frame];
			location.x += pBounds.size.width;
		}
		[previewWindow orderFront:self];
	}
}
/*******************************/
- (NSPoint)docTopLeft
{
	return docTopLeft;
}
/*******************************/
- (id)inspectorPanel { 
#ifdef NA_VERSION_2
	return inspectorPanel; 
#else
	return editPanel;
#endif
}
/*******************************/
- (BOOL)multiPageDisplay { return [preferences multiPageDisplay]; }
/*******************************/
- (IBAction)toggleMultiPageDisplay:(id)sender
{
	ScoreView *score = SCOREVIEW;
    if ([score isKindOfClass:[ScoreView class]]) {
		if ([score multiPageDisplay]) [score makeSinglePageDisplay];
		else [score makeMultiPageDisplay];
	}
}
/*******************************/
- (BOOL)midiMono
{
	return [(NSButton *)[preferences midiMonoOutlet] state];
}
/*******************************/
- (IBAction)showMidiPatchDrawer:(id)sender
{
//	[patchDrawer openOnEdge:NSMaxXEdge];
}
/*******************************/
- (IBAction)sendPatch:(id)sender
{
//	[player sendMidiPatch:[patchNumber intValue] to:(int)[patchBank selectedTag] :[patchChannel intValue]];
}
/*******************************/
- (IBAction)closePatch:(id)sender
{
//	[patchDrawer close];
}
/*******************************/
#define TEXT_ADJUST 24.0
- (IBAction)centreTextOnPage:(id)sender
{
    id image;
	NSRect tRect;
	NSPoint origin;
	float pWidth;
	float tWidth;
    ScoreView *score = SCOREVIEW;
    NSEnumerator *enum1;;
    if (score) {
		pWidth = [score width];
        [score undrawCursor];
		[[score pageView] addHeaderTextToSelection];
		enum1 = [editList objectEnumerator];
        [[score pageView] removeEditRect];
        [editor setEraseRect:editList inScore:score];
        [[score undoer] setUndoType:MOVE_IMAGE];
        [[score undoer] setNAScore:score];
		while ((image = [enum1 nextObject])) {
			if (isATextImage([image routineCode]) || [image routineCode] == HTEXT) {
                [[score undoer] addNextImage:image];
				tRect = [[(NWText *)image text] frame];
				tWidth = [image textWidth];
				origin = tRect.origin;
				origin.x = (pWidth / 2) - (tWidth / 2);
				[image adjustToNewPoint:origin];
				[image calcValuesInMove];
			}
		}
        [[score pageView] removeEditRect];
        [editor setRedrawMeasures:editList];
	}	
}
/*******************************/
- (IBAction)toggleTool:(id)sender
{
	if (SCOREVIEW) {
	    if ([SCOREVIEW whatFlag] == INSERT) [SCOREVIEW changeWhatFlag:SELECT];
		else [SCOREVIEW changeWhatFlag:INSERT];
	}
}
/*******************************/
//- (id)midiToggle 
//{ 
//#ifdef NA_VERSION_2
//	return midiToggle;
//#else
//	if (SCORE) return [SCORE midiToggle];
//	else return nil;
//#endif
//}	
/*******************************/
/*******************************/
- (id)imageLibraryController
{
	if (imageLibraryController == nil) {
		imageLibraryController = [[ImageLibraryController alloc] init];
	}
	return imageLibraryController;
}
/*******************************/
- (id)imageLibPanel
{
	if (imageLibraryController == nil) {
		imageLibraryController = [[ImageLibraryController alloc] init];
	}
	if (imageLibraryController) return [imageLibraryController imageLibPanel];
	else return nil;
}
/*******************************/
- (IBAction)showImageLibrary:(id)sender
{
	if (imageLibraryController == nil) {
		imageLibraryController = [[ImageLibraryController alloc] init];
	}
	if (imageLibraryController) {
		[imageLibraryController showImageLibraryPanel];
		if ([[imageLibraryController imageLibPanel] isVisible]) [[tbpAll cellWithTag:IMAGE_LIB_PANEL] setIntValue:1];
		else [[tbpAll cellWithTag:IMAGE_LIB_PANEL] setIntValue:0];
	}
}
/*******************************/
- (int)getPitchOfLuteString:(int)str fret:(int)fret
{
	switch(str) {
		case 0: return [lCourse1Outlet intValue] + fret; break;
		case 1: return [lCourse2Outlet intValue] + fret; break;
		case 2: return [lCourse3Outlet intValue] + fret; break;
		case 3: return [lCourse4Outlet intValue] + fret; break;
		case 4: return [lCourse5Outlet intValue] + fret; break;
		case 5: return [lCourse6Outlet intValue] + fret; break;
		case 6: 
			if (fret == 0) return [lCourse7Outlet intValue]; 
			else if (fret == 1) return [lCourse8Outlet intValue]; 
			else if (fret == 2) return [lCourse9Outlet intValue]; 
			else if (fret == 3) return [lCourse10Outlet intValue];
			break;
	}
	return 0;
}
/*******************************/
- (void)setLuteString:(int *)row fret:(int *)col from:(int)keyNum
{
    if (keyNum < [lCourse6Outlet intValue]) {
		*row = LUTE_BASS;
		if (keyNum >= [lCourse7Outlet intValue]) {
			*col = 0;
		}
		else if (keyNum >= [lCourse8Outlet intValue]) {
			*col = 1;
		}
		else if (keyNum >= [lCourse9Outlet intValue]) {
			*col = 2;
		}
		else  {
			*col = 3;
		}
    }
    else {
		if (keyNum >= [lCourse1Outlet intValue]) {
			*row = 0;
			*col = keyNum - [lCourse1Outlet intValue];
		}
		else if (keyNum >= [lCourse2Outlet intValue]) {
			*row = 1;
			*col = keyNum - [lCourse2Outlet intValue];
		}
		else if (keyNum >= [lCourse3Outlet intValue]) {
			*row = 2;
			*col = keyNum - [lCourse3Outlet intValue];
		}
		else if (keyNum >= [lCourse4Outlet intValue]) {
			*row = 3;
			*col = keyNum - [lCourse4Outlet intValue];
		}
		else if (keyNum >= [lCourse5Outlet intValue]) {
			*row = 4;
			*col = keyNum - [lCourse5Outlet intValue];
		}
		else  {
			*row = 5;
			*col = keyNum - [lCourse6Outlet intValue];
		}
    }
}
/*******************************/
- (int)getLuteString:(int)openString
{
	switch(openString) {
		case 0: return [lCourse1Outlet intValue]; break;
		case 1: return [lCourse2Outlet intValue]; break;
		case 2: return [lCourse3Outlet intValue]; break;
		case 3: return [lCourse4Outlet intValue]; break;
		case 4: return [lCourse5Outlet intValue]; break;
		case 5: return [lCourse6Outlet intValue]; break;
		default: return [lCourse6Outlet intValue];
	}
	return 0;
}
/*******************************/
- (int)getTieType
{
	return [preferences tieType];
}
/*******************************/
- (int)getSlurType
{
	return [preferences slurType];
}
/*******************************/
- (float)getRelDurOfArtic:(int)rCode
{
    return [preferences relDurForArtic:rCode];
}
/*******************************/
- (int)getVelocityOfArtic:(int)rCode
{
    int currentVel = [self currentVel];
    return currentVel;  // we are no longer altering the velocities of accented notes...
}
/*******************************/
- (int)getNewVelocityFrom:(int)whichArt
{
    int add = [preferences newVelocityForArtic:whichArt];
    return add;
}
/***************************************/
#ifdef NA_VERSION_3
- (void)getFirstImage
{
    lastImage = [self nextImage:nil];
    [self loadImageData:lastImage];
}
#endif
/***************************************/
#ifdef NA_VERSION_3
- (IBAction)findNextImage:(id)sender
{
    lastImage = [self nextImage:lastImage];
    [self loadImageData:lastImage];
}
#endif
/***************************************/
#ifdef NA_VERSION_3
#define NUM_INFO_FIELDS 8
- (void)loadImageData:(id)theImage
{
    register int i;
    if (theImage) {
        [imageTypeOutlet setStringValue:[NSString stringWithUTF8String:imageType[[theImage routineCode]]]];
        [[imageForm cellAtRow:0 column:0] setIntValue:[theImage measureNum]+1];
        [[imageForm cellAtRow:1 column:0] setFloatValue:[theImage beatPos]+1.0];
        [[imageForm cellAtRow:2 column:0] setIntValue:[theImage voiceNum]+1];
        [[imageForm cellAtRow:3 column:0] setIntValue:[[theImage staffAssoc] gStaffNum]+1];
        [[imageForm cellAtRow:4 column:0] setIntValue:[theImage steps]];
        [[imageForm cellAtRow:5 column:0] setIntValue:(int)[theImage x1]];
        [[imageForm cellAtRow:6 column:0] setIntValue:(int)[theImage y1]];
        [[imageForm cellAtRow:7 column:0] setFloatValue:[(NWImage *)theImage pointSize]];
        if (isAnyNote([theImage routineCode])) {
            [[noteForm cellAtRow:0 column:0] setIntValue:[theImage keyNote]];
            [[noteForm cellAtRow:1 column:0] setIntValue:[(NWNote *)theImage velocity]];
            [[noteForm cellAtRow:2 column:0] setFloatValue:[theImage noteDuration]];
            [[noteForm cellAtRow:3 column:0] setFloatValue:[theImage relDur]];
            [[noteForm cellAtRow:4 column:0] setIntValue:[theImage dotted]];
            if ([theImage direction] == DOWN) [[noteForm cellAtRow:5 column:0] setStringValue:@"Down"];
			else [[noteForm cellAtRow:5 column:0] setStringValue:@"Up"];
            switch ([theImage accidental]) {
                case -2: [[noteForm cellAtRow:6 column:0] setStringValue:@"DFlat"]; break;
                case -1: [[noteForm cellAtRow:6 column:0] setStringValue:@"Flat"]; break;
                case 0: [[noteForm cellAtRow:6 column:0] setStringValue:@"Natural"]; break;
                case 1: [[noteForm cellAtRow:6 column:0] setStringValue:@"Sharp"]; break;
                case 2: [[noteForm cellAtRow:6 column:0] setStringValue:@"DSharp"]; break;
                case 3: [[noteForm cellAtRow:6 column:0] setStringValue:@"None"]; break;
                case 4: [[noteForm cellAtRow:6 column:0] setStringValue:@"3/4 Flat"]; break;
                case 5: [[noteForm cellAtRow:6 column:0] setStringValue:@"1/4 Flat"]; break;
                case 6: [[noteForm cellAtRow:6 column:0] setStringValue:@"1/4 Sharp"]; break;
                case 7: [[noteForm cellAtRow:6 column:0] setStringValue:@"3/4 Sharp"]; break;
            }
            [[noteForm cellAtRow:7 column:0] setFloatValue:[theImage xOffset]];
        }
        else {
            for (i = 0; i < NUM_INFO_FIELDS; i++) [[noteForm cellAtRow:i column:0] setIntValue:0];
        }
    }
}
#endif
/***************************************/
#ifdef NA_VERSION_3
- (IBAction)addCurrentArticulation:(id)sender
{
    int which = (int)[articulationOutlet selectedTag];
    int pos = (int)[articulationPos selectedTag];
    int distance = [articulationOffset intValue];
    [editor addArticulations:which :pos :distance];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
#endif
/***************************************/
#ifdef NA_VERSION_3
- (void)setArticulationTo:(int)articType
{
    int pos = (int)[articulationPos selectedTag];
    int distance = [articulationOffset intValue];
    [editor addArticulations:articType :pos :distance];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
#endif
/***************************************/
#ifdef NA_VERSION_3
- (NSMenu *)scoreMenu
{
   return scoreMenu;
}
#endif
/***************************************/
- (IBAction)changeArticHeight:(id)sender
{
    [editor shiftArticulations:(int)[(NSButtonCell*)sender tag]];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];    
}
/***************************************/
#ifdef NA_VERSION_3
- (IBAction)processControlMenu:(id)sender
{
//    int tag = [sender tag];
    NSInteger state = [(NSButton *)sender state];
    if (state == NSControlStateValueOff) [sender setState:NSControlStateValueOn];
    else if (state == NSControlStateValueOn) [sender setState:NSControlStateValueOff];
}
#endif
/***************************************/
#ifdef NA_VERSION_3
- (IBAction)clearPlaybackOptions:(id)sender
{
    [playFromOutlet setIntValue:1];
    [playThisStaffOutlet setState:NO];
    [soloOutlet setState:NO];
    [self tracksOn:self];    
}
#endif
/*******************************/
static int percDefault[PERCUSSION_DATA_SIZE] = {60,62,64,65,67,69,71,72,74,76,77,79,81};
/*******************************/
#define PERCMAP_VERSION_1 'NPM1'
/*******************************/
- (IBAction)loadPercussion:(id)sender
{
	int iValue;
	NSUnarchiver *ts = NULL;
	NSData *dataStream;
	NSArray *fNames;
	PercussionMap localMap;
	ScoreView *score = [self scoreView];
	NSArray *percTypes = [[NSArray alloc] initWithObjects:@"npm", nil];
    
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
    [openReq setDirectoryURL:[self currentDirectory]];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setAllowedFileTypes:percTypes];
    [openReq setDirectoryURL:[NSURL fileURLWithPath:libraryPath]];
    [openReq setNameFieldStringValue:@""];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
		fNames = [openReq URLs];
		dataStream = [[NSData alloc] initWithContentsOfFile:[[fNames objectAtIndex:0] path]];
		if (dataStream && [dataStream length] > 0) {
            ts = [[NSUnarchiver alloc] initForReadingWithData:dataStream];
			if (ts) {
				[ts decodeValueOfObjCType:"i" at:&iValue];
				if (iValue == PERCMAP_VERSION_1) {
					[ts decodeValueOfObjCType:"{iiiii[13i]}" at:&localMap];
				}
			}
		}
		if (score) [score setPercussionMap:&localMap];
		[self transferPercussionMapFrom:&localMap];
	}
}
/*******************************/
- (IBAction)savePercussion:(id)sender
{
	int i;
	int iValue;
	NSArchiver *ts = NULL;
	NSString *fileName;
	NSMutableData *data = [[NSMutableData alloc] init];
	NSArray *percTypes = [[NSArray alloc] initWithObjects:@"npm", nil];
	PercussionMap localMap;
	localMap.channel = [percussionChannel intValue];
	localMap.bank = (int)[percussionBank selectedTag];
	localMap.set = (int)[percussionDevice indexOfSelectedItem];
	localMap.active = YES;
	for (i = 0; i < PERCUSSION_DATA_SIZE; i++) {
		iValue = [[percussionData cellAtRow:i column:0] intValue];
		localMap.data[12-i] = iValue;
	}
	activity = SAVING_FILE;
    NSSavePanel *saveReq = [NSSavePanel savePanel];
    [saveReq setDirectoryURL:[self currentDirectory]];
	[saveReq setTitle:@"Save Percussion Map"];
    [saveReq setAllowedFileTypes:percTypes];
	[saveReq setAccessoryView:nil];
    [saveReq setNameFieldStringValue:@""];
    NSInteger result = [saveReq runModal];
    if (result == NSModalResponseOK) {
		fileName = [[saveReq URL] path];
		ts = [[NSArchiver alloc] initForWritingWithMutableData:data];
		if (ts) {
			iValue = PERCMAP_VERSION_1;
			[ts encodeValueOfObjCType:"i" at:&iValue];
			[ts encodeValueOfObjCType:"{iiiii[13i]}" at:&localMap];
			[data writeToFile:fileName atomically:YES];
		}
	}
	activity = NULL_ACTIVITY;
}
/*******************************/
- (IBAction)setPercussion:(id)sender
{
	int i;
	int value;
	ScoreView *score = [self scoreView];
	PercussionMap localMap;
	localMap.channel = [percussionChannel intValue];
	localMap.bank = (int)[percussionBank selectedTag];
	localMap.set = (int)[percussionDevice selectedTag];
	localMap.active = YES;
	for (i = 0; i < PERCUSSION_DATA_SIZE; i++) {
		value = [[percussionData cellAtRow:i column:0] intValue];
		localMap.data[12-i] = value;
	}
	if (score) [score setPercussionMap:&localMap];
}
/*******************************/
- (IBAction)clearPercussionMap:(id)sender
{
	int i;
	ScoreView *score = [self scoreView];
	PercussionMap localMap;
	[percussionChannel setIntValue:DEFAULT_PERC_CHANNEL];
	[percussionSlider setIntValue:DEFAULT_PERC_CHANNEL];
	[percussionBank selectCellWithTag:0];
	[percussionDevice selectItemAtIndex:QT_OUT];
	localMap.channel = DEFAULT_PERC_CHANNEL;
	localMap.bank = 0;
	localMap.set = QT_OUT; // really DLS1
	localMap.active = NO;
	for (i = 0; i < PERCUSSION_DATA_SIZE; i++) {
		[[percussionData cellAtRow:12-i column:0] setIntValue:percDefault[i]];
		localMap.data[i] = percDefault[i];
	}
	if (score) [score setPercussionMap:&localMap];
}
/*******************************/
- (void)transferPercussionMapFrom:(PercussionMap *)map
{
	int value, i;
	if (!midiSetupPanel) [self loadMidiSetupPanel];
	[percussionChannel setIntValue:map->channel];
	[percussionSlider setIntValue:map->channel];
	value = map->bank;
	if (value >= 0 && value <= 8) [percussionBank selectCellWithTag:value];
	value = map->set;
	if (value < 0 || value >= AUDIO_OUT) value = QT_OUT;  // really DLS1
	[percussionDevice selectItemAtIndex:value];
	for (i = 0; i < PERCUSSION_DATA_SIZE; i++) {
		value = map->data[i];
		[[percussionData cellAtRow:12-i column:0] setIntValue:value];
	}
}
/*******************************/
#ifdef NA_VERSION_3
- (IBAction)removeControlPane:(id)sender
{
    int tag = (int)[(NSButton *)sender tag];
    [controlInspectorView removePane:tag];
}
#endif
/*******************************/
#ifdef NA_VERSION_3
- (IBAction)clearTheStaffLabels:(id)sender
{    
    [SCOREVIEW undrawCursor];
    [formatter clearStaffLabels:[staffLabelsNumOutlet intValue] - 1 :(int)[staffLabelsWhereOutlet selectedTag]];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
#endif
/*******************************/
#ifdef NA_VERSION_3
- (IBAction)clearAllStaffLabels:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter removeAllStaffLabels :(int)[staffLabelsWhereOutlet selectedTag]];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
#endif
/*******************************/
#ifdef NA_VERSION_3
- (IBAction)changeStaffSize:(id)sender
{
    [SCOREVIEW undrawCursor];
    [formatter changeStaffSize:[staffSizeNumOutlet intValue] - 1
        :(float)[staffSizeSizeOutlet intValue]
        :(int)[staffSizeWhereOutlet selectedTag]
        :[(NSButton *)staffSizeChangeAllOutlet state]];
    [SCOREVIEW drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
#endif
/*******************************/
#ifdef NA_VERSION_3
- (id)staffSizeSizeOutlet { return staffSizeSizeOutlet; }
#endif
/*******************************/
- (BOOL)gdShouldUseCR { return [(NSButton *)gdShouldUseCROutlet state]; }
/*******************************/
- (id)alignmentOutlet 
{ 
#ifdef NA_VERSION_2
	return alignmentOutlet;
#else
	if (SCOREVIEW) return [SCOREVIEW alignmentOutlet];
	else return nil;
#endif
}
/*******************************/
- (int)accidentalRule
{
    return [preferences accidentalRule];
}
/*******************************/
- (void)applyAccRule:(int)whichRule
{
#ifdef DEBUG_NA
	NSLog(@"applyRule not implemented yet..\n");
#endif
}
/***************************************/
- (IBAction)removeSelectedRests:(id)sender
{
	[editor editRemoveAllRests];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];    
}
/*******************************/
- (BOOL)shouldUseShiftForButtons
{
#ifdef NA_VERSION_3	
	return [(NSButton *)[preferences useShiftForButtonsOutlet] state];
#else
	return NO;
#endif
}
/*******************************/
#ifdef NA_VERSION_3
- (IBAction)updateTuplet:(id)sender
{


}
#endif
/*******************************/
#ifdef NA_VERSION_3
static BOOL controlLock = NO;
- (void)lockControlTo:(id)score
{
	NSWindow *window = [score window];
	NSRect sFrame;
    float xPos, yPos;
    NSRect wFrame = [controlPanel frame];
	if (controlLock) {
        sFrame = [window frame];
        xPos = NSMaxX(sFrame);
        yPos = NSMaxY(sFrame);
        wFrame.origin.x = xPos - wFrame.size.width - 16.0;
        wFrame.origin.y = yPos - (wFrame.size.height + 48.0);
		[controlPanel setFrame:wFrame display:YES animate:NO];
	}
}	
#endif
/*******************************/
#ifdef NA_VERSION_3
- (void)windowDidResize:(NSNotification *)notification
{
	ScoreWindow *window = [notification object];
    [self doOverview];
	if ([window isKindOfClass:[ScoreWindow class]]) {
		if (controlLock) {
			[self lockControlTo:[window scoreDocument]];
		}
	}
}
#endif
/********************************/
#ifdef NA_VERSION_3
- (void)windowDidMove:(NSNotification *)aNotification
{
	ScoreWindow *window = [aNotification object];
	if ([window isKindOfClass:[ScoreWindow class]]) {
		if (controlLock) {
			[self lockControlTo:[window scoreDocument]];
		}
	}
}
#endif
/***************************************/
/***************************************/
/***************************************/
- (void)externalChangeTempoTo:(float)newTempo
{
    int newSlider;
	if (newTempo > 4096.0) newTempo = 4096.0;
	newSlider = tempoSliderFromValue((int)newTempo);
    [tempoOutlet setFloatValue:newTempo];
    [tempoSlider setIntValue:newSlider];
    if ([self midiProc] == PLAYBACK) {
        [player changeScoreTempo:newTempo];
    }
	if (playingScore) [playingScore updateTempo:(int)newTempo]; 
	if (transportController) [transportController passTempo:newTempo];
}
/*******************************/
- (void)externalPause:(BOOL)yesOrNo
{
	BOOL result;
    BOOL isPaused = [player isPaused];	
    if (!isPaused && yesOrNo) {
		result = [player pausePlayback];
        [pauseButtonOutlet setState:YES];
        [[playingScore toolPause] setState:YES];
		if (transportController) [[transportController pauseButton] setState:YES];
    }
    else if (isPaused && !yesOrNo) {
		result = [player pausePlayback];
        [pauseButtonOutlet setState:NO];
        [[playingScore toolPause] setState:NO];
		if (transportController) [[transportController pauseButton] setState:NO];
    }
}
/***************************************/
- (IBAction)showAudioUnits:(id)sender
{
	[dlsController showAudioUnitPanel:self];
	if ([[dlsController audioUnitPanel] isVisible]) [[tbpAll cellWithTag:AUDIO_UNIT_PANEL] setIntValue:1];
	else [[tbpAll cellWithTag:AUDIO_UNIT_PANEL] setIntValue:0];
}
/***************************************/
- (IBAction)alterNoteDuration:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    id image;
    float fullDur = [fullDurationOutlet floatValue];
    ScoreView *score = SCOREVIEW;
    if (score) {
        [[score undoer] setUndoType:UNDO_RELDUR];
        [[score undoer] setNAScore:score];
        [[score undoer] emptyCopyList];
        if ([editList count]) {
            [[score undoer] saveList:editList];
            while ((image = [enum1 nextObject]))  {
                if (isAnyNote([image routineCode])) {
                    [image setFullDuration:fullDur];
                }
            }
        }
        [[score pageView] removeEditRect];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************************/
- (int)currentMeasureNumberType
{
	return (int)[measureNumberTypeOutlet	selectedTag];
}
/***************************************/
- (int)measureNumberFormat
{
	return (int)[measureNumberTypeOutlet	selectedTag];
}
/***************************************/
- (IBAction)convertToGraphicNote:(id)sender
{
	[editor editConvertToGraphic];
}
/***************************************/
- (IBAction)convertFromGraphicNote:(id)sender
{
	[editor editConvertFromGraphic];
}
/***************************************/
- (IBAction)straightenTuplets:(id)sender
{
	[editor editStraightenTuplets];
}
/***************************************/
- (void)calcControlViews
{
#ifdef NA_VERSION_3
	int cViews, cVis, eViews, eVis;
	cViews = cVis = eViews = eVis = 0;
	[controlInspectorView calcViews:&cViews :&cVis];
	[editInspectorView calcViews:&eViews :&eVis];	
	[preferences setControlPanels:cViews :cVis :eViews :eVis];
	[self storeNetworkSettings];
    [preferences savePreferences:self];
#endif
}
/***************************************/
/***************************************/
/***************************************/
/***************************************/
- (IBAction)showMidiPorts:(id)sender
{
	if ([midiPortsPanel isVisible]) {
		[midiPortsPanel orderOut:self];
		[[tbpAll cellWithTag:MIDI_PORT_PANEL] setIntValue:0];
	}
	else {
		[midiPortsPanel orderFront:self];
		[self mapMidiPorts:self];
		[[tbpAll cellWithTag:MIDI_PORT_PANEL] setIntValue:1];
	}
}
/***************************************/
- (IBAction)reloadPorts:(id)sender
{
    int i, j, bank;
	int midiMatrixSetting = [preferences midiMatrixSetting];
	[player stopKeyboardPlayer];
	[player reloadAllPorts];  
	[[midiPortMatrix cellAtRow:0 column:0] setEnabled:YES];
	[[midiPortMatrix cellAtRow:0 column:0] setState:NO];
	for (i = 0; i < DRIVER_MAX; i++) {
        [[midiOutPorts cellAtRow:i column:0] setEnabled:NO];
        [[midiInPorts cellAtRow:i column:0] setEnabled:NO];
        [[midiPortMatrix cellAtRow:i+1 column:0] setState:NO];
        [[midiPortMatrix cellAtRow:i+1 column:0] setEnabled:NO];
		for (j = 0; j < MAX_BANKS; j++) {
			[[midiOutButtons cellAtRow:i column:j] setState:NO];
			[[midiOutButtons cellAtRow:i column:j] setEnabled:NO];
		}
		[[midiOutButtons cellAtRow:i column:0] setState:YES];
    }
	NSArray *driversOut = [[player midiController] driversOut];
	NSArray *driversIn = [[player midiController] driversIn];
    for (i = 0; i < DRIVER_MAX; i++) {
		if (i < [driversOut count]) {
			[[midiOutPorts cellAtRow:i column:0] setTitle:[NSString stringWithString:[driversOut objectAtIndex:i]]];
			[[midiOutPorts cellAtRow:i column:0] setEnabled:YES];
			for (j = 0; j < MAX_BANKS; j++) {
				[[midiOutButtons cellAtRow:i column:j] setEnabled:YES];
			}
		}

    }
	for (i = 0; i < DRIVER_MAX; i++) {
		if (i < [driversIn count]) {
			[[midiInPorts cellAtRow:i column:0] setTitle:[NSString stringWithString:[driversIn objectAtIndex:i]]];
			[[midiInPorts cellAtRow:i column:0] setEnabled:YES];
			[[midiPortMatrix cellAtRow:i+1 column:0] setEnabled:YES];
		}
	}
	for (i = 0; i < DRIVER_MAX; i++) {
		if ([[midiOutPorts cellAtRow:i column:0] isEnabled]) {
			bank = [self getBankAtIndex:i];
			if (bank != NO_BANK) [player changeMidiOutPort:i :bank];			
		}
	}
	if (midiMatrixSetting >= [driversIn count]) midiMatrixSetting = -1;
    [[midiPortMatrix cellWithTag:midiMatrixSetting] setState:YES];	
    [player setMidiPortWith:midiMatrixSetting];
	[player startKeyboardPlayer];
}
/******************************/
- (IBAction)mapMidiPorts:(id)sender
{
    register int i, j;
	int midiMatrixSetting = [preferences midiMatrixSetting];
    if (midiSetupPanel == nil) [self loadMidiSetupPanel];
	[[midiPortMatrix cellAtRow:0 column:0] setEnabled:YES];
	[[midiPortMatrix cellAtRow:0 column:0] setState:NO];
    for (i = 0; i < DRIVER_MAX; i++) {
        [[midiOutPorts cellAtRow:i column:0] setEnabled:NO];
        [[midiPortMatrix cellAtRow:i+1 column:0] setState:NO];
        [[midiPortMatrix cellAtRow:i+1 column:0] setEnabled:NO];
        [[midiInPorts cellAtRow:i column:0] setEnabled:NO];
		for (j = 0; j < MAX_BANKS; j++) {
			[[midiOutButtons cellAtRow:i column:j] setEnabled:NO];
		}
    }
	NSArray *driversOut = [[player midiController] driversOut];
	NSArray *driversIn = [[player midiController] driversIn];
    for (i = 0; i < DRIVER_MAX; i++) {
		if (i < [driversOut count]) {
			[[midiOutPorts cellAtRow:i column:0] setTitle:[NSString stringWithString:[driversOut objectAtIndex:i]]];
			[[midiOutPorts cellAtRow:i column:0] setEnabled:YES];
			for (j = 0; j < MAX_BANKS; j++) [[midiOutButtons cellAtRow:i column:j] setEnabled:YES];
		}
		else {
			[[midiOutButtons cellAtRow:i column:0] setState:YES];
			for (j = 1; j < MAX_BANKS; j++) [[midiOutButtons cellAtRow:i column:j] setState:NO];		
		}
    }
	for (i = 0; i < [driversIn count] && i < DRIVER_MAX; i++) {
		[[midiInPorts cellAtRow:i column:0] setTitle:[NSString stringWithString:[driversIn objectAtIndex:i]]];
        [[midiInPorts cellAtRow:i column:0] setEnabled:YES];
		[[midiPortMatrix cellAtRow:i+1 column:0] setEnabled:YES];
	}
	if (midiMatrixSetting >= [driversIn count]) midiMatrixSetting = -1;
	[[midiPortMatrix cellWithTag:midiMatrixSetting] setState:YES];
}
/******************************/
- (IBAction)chooseMidiMap:(id)sender
{
	int tag = (int)[sender selectedTag];
	int row = tag / MAX_BANKS;
	int col = tag % MAX_BANKS;
	int i;
	[[midiOutButtons cellAtRow:row column:col] setState:YES];
	for (i = 0; i < MAX_BANKS; i++) {
		if (i != col) {
			[[midiOutButtons cellAtRow:row column:i] setState:NO];
		}
	}
	for (i =  0; i < DRIVER_MAX; i++) {
		if (i != row  && col != 0) {
			if ([(NSButton *)[midiOutButtons cellAtRow:i column:col] state]) {
				[[midiOutButtons cellAtRow:i column:0] setState:YES];
				[[midiOutButtons cellAtRow:i column:col] setState:NO];				
			}
		}
	}
}
/******************************/
- (int)getBankAtIndex:(int)index
{
	register int i;
    if (midiSetupPanel == nil) [self loadMidiSetupPanel];
	for (i = 1; i < MAX_BANKS; i++) {
		if ([(NSButton *)[midiOutButtons cellAtRow:(index % NEW_MAX_STAVES) column:i] state]) return i-1;
	}
	return NO_BANK;
}
/******************************/
- (int)getPortsAt:(int)index
{
	register int i;
    if (midiSetupPanel == nil) [self loadMidiSetupPanel];
	for (i = 0; i < MAX_BANKS; i++) {
		if ([(NSButton *)[midiOutButtons cellAtRow:index column:i] state]) return i;
	}
	return 0;
}
/******************************/
- (int)getEnabledPortsAt:(int)index
{
	register int i;
    if (midiSetupPanel == nil) [self loadMidiSetupPanel];
	if (![[midiOutPorts cellAtRow:index column:0] isEnabled]) return 0;
	for (i = 0; i < MAX_BANKS; i++) {
		if ([(NSButton *)[midiOutButtons cellAtRow:index column:i] state]) return i;
	}
	return 0;
}
/******************************/
- (void)setPortsAt:(int)index with:(int)value
{
	register int i;
    if (midiSetupPanel == nil) [self loadMidiSetupPanel];
	for (i = 0; i < MAX_BANKS; i++) {
		[(NSButton *)[midiOutButtons cellAtRow:index column:i] setState:NO];
	}
	[(NSButton *)[midiOutButtons cellAtRow:index column:value] setState:YES];
}

/******************************/
// CHECK-- HOW DO YOU TURN A PORT OFF.... should be covered - KH
/******************************/
- (IBAction)finalizeMidiMap:(id)sender
{
	int bank, i;
	int midiMatrixSetting;
	[player stopKeyboardPlayer];
	[player clearActiveMidi]; 
	midiMatrixSetting = (int)[(NSButton *)[midiPortMatrix selectedCell] tag];
    [player setMidiPortWith:midiMatrixSetting];
	for (i = 0; i < DRIVER_MAX; i++) {
		if ([[midiOutPorts cellAtRow:i column:0] isEnabled]) {
			bank = [self getBankAtIndex:i];
			if (bank != NO_BANK) [player changeMidiOutPort:i :bank];			
		}
	}
	[player calcActiveMidiOuts];
	[preferences setMidiMatrixSetting:midiMatrixSetting];
    [midiPortsPanel orderOut:self];
    [player startKeyboardPlayer];
}
/******************************/
- (void)loadMidiMaps
{
	int bank, i;
	for (i = 0; i < DRIVER_MAX; i++) {
		if ([[midiOutPorts cellAtRow:i column:0] isEnabled]) {
			bank = [self getBankAtIndex:i];
			if (bank != NO_BANK) [player changeMidiOutPort:i :bank];			
		}
	}
}
/******************************/
- (IBAction)cancelMidiMap:(id)sender
{
    [midiPortsPanel orderOut:self];
}
/***************************************/
- (NSMatrix *)midiPortMatrix
{
    if (midiSetupPanel == nil) [self loadMidiSetupPanel];
	return midiPortMatrix;
}
/***************************************/
/***************************************/
//3.000 VERSION ADDITIONS...
/***************************************/
/***************************************/
#ifdef IIMPE_VERSION_1_0
/***************************************/
/***************************************/
/***************************************/
#endif
/***************************************/
/***************************************/
//IMPE_1.0
/***************************************/
/***************************************/
#ifdef NA_VERSION_3
/***************************************/
- (id)extendedNoteController
{	
	return extendedNoteController;
}
/***************************************/
- (IBAction)showExtendedNotePanel:(id)sender
{
	if (!extendedNoteController) {
        [[NSBundle mainBundle] loadNibNamed:@"ExtendedNote" owner:self topLevelObjects:nil];
//        if (extendedNoteObjects) [extendedNoteObjects retain];
	}
	if ([[extendedNoteController extendedNotePanel] isVisible]) {
		[(NSPanel *)[extendedNoteController extendedNotePanel] orderOut:self];
		[[tbpAll cellWithTag:EXTENDED_NOTE_PANEL] setIntValue:0];
	}
    else {
		[extendedNoteController openExtendedNotePanel];
		[[tbpAll cellWithTag:EXTENDED_NOTE_PANEL] setIntValue:1];
	}
}
/***************************************/
- (void)setupGlobalColors
{
	NSColor *c1 = [NSColor colorWithCalibratedRed:0.5 green:0.0 blue:0.0 alpha:1.0];
	NSColor *c2 = [NSColor colorWithCalibratedRed:0.5 green:0.0 blue:0.5 alpha:1.0];
	NSColor *c3 = [NSColor colorWithCalibratedRed:0.25 green:0.0 blue:0.5 alpha:1.0];
	NSColor *c4 = [NSColor colorWithCalibratedRed:0.0 green:0.0 blue:0.5 alpha:1.0];
	NSColor *c5 = [NSColor colorWithCalibratedRed:0.0 green:0.5 blue:0.5 alpha:1.0];
	NSColor *c6 = [NSColor colorWithCalibratedRed:0.0 green:0.5 blue:0.0 alpha:1.0];
	NSColor *c7 = [NSColor colorWithCalibratedRed:0.25 green:0.5 blue:0.0 alpha:1.0];
	NSColor *c8 = [NSColor colorWithCalibratedRed:0.5 green:0.25 blue:0.0 alpha:1.0];
	NSColor *c9 = [NSColor colorWithCalibratedRed:0.6 green:0.15 blue:0.0 alpha:1.0];
	gColorArray = [NSArray arrayWithObjects:c1, c2, c3, c4, c5, c6, c7, c8, c9, nil];
}
/***************************************/
- (IBAction)showTransportPanel:(id)sender
{
	if (!transportController) {
        [[NSBundle mainBundle] loadNibNamed:@"Transport" owner:self topLevelObjects:nil];
	}
	[transportController openTransportPanel];
}
/***************************************/
- (IBAction)showAntescofoTransportPanel:(id)sender
{
	if (!antescofoController) {
        [[NSBundle mainBundle] loadNibNamed:@"AntescofoTransport" owner:self topLevelObjects:nil];
	}
	[antescofoController openAntescofoPanel];
}
/***************************************/
- (id)transportCounter
{
	if (transportController) return [transportController counterDisplay];
	return nil;
}
/***************************************/
- (id)transportBeatCounter
{
	if (transportController) return [transportController measureBeatDisplay];
	return nil;
}
/*******************************/
- (void)changeTempoFromTransport:(float)newTempo
{
    int newSlider = tempoSliderFromValue((int)newTempo);
    [tempoOutlet setFloatValue:newTempo];
    [tempoSlider setIntValue:newSlider];
	if (playingScore) [playingScore updateTempo:newTempo]; 
	if ([self midiProc] == PLAYBACK) {
        [player changeScoreTempo:newTempo];
    }	
}
/***************************************/
- (BOOL)shouldTransportScroll:(float)deltaY
{
	if (!transportController) return NO;
	if (![transportController isVisible]) return NO;
	[transportController adjustTempo:deltaY];
	return YES;
}
/***************************************/
#endif
/***************************************/
#ifdef IIMPE_VERSION_1_0
/***************************************/
- (IBAction)pausePlayback:(id)sender
{
	BOOL isPaused;
	if (playingScore) {
		isPaused = [player isPaused];	
		if (isPaused) [self externalPause:NO];
		else [self externalPause:YES];
	}
}
/***************************************/
- (IBAction)resetTempo:(id)sender
{
	if (transportController) [transportController remoteCentreTempo];
	// NOT DONE YET...
}
/***************************************/
- (IBAction)tempoJumpUp:(id)sender
{
	int tempoValue;
	tempoValue = [tempoOutlet intValue];
	tempoValue += 10;
	if (tempoValue > 420) tempoValue = 420;
//	[self externalChangeTempoTo:tempoValue];
	if (transportController) [transportController remoteTempoAdjust:tempoValue];
	// NOT DONE YET...
}
/***************************************/
- (IBAction)tempoJumpDown:(id)sender
{
	int tempoValue;
	tempoValue = [tempoOutlet intValue];
	tempoValue -= 10;
	if (tempoValue < 4) tempoValue = 4;
	if (transportController) [transportController remoteTempoAdjust:tempoValue];
	// NOT DONE YET...
}
/***************************************/
#endif
/***************************************/
- (void)setReverbType:(int)rType
{
	if (!midiSetupPanel) [self loadMidiSetupPanel];
	[dlsController passReverbType:rType];
}	
/***************************************/
- (void)setReverbMix:(float)rMix
{
	if (!midiSetupPanel) [self loadMidiSetupPanel];
	[dlsController passReverbMix:rMix];
}
/***************************************/
- (int)getReverbType
{
	if (!midiSetupPanel) [self loadMidiSetupPanel];
	return [dlsController getSelectedReverbType];
}		
/***************************************/
- (int)getReverbMix
{
	if (!midiSetupPanel) [self loadMidiSetupPanel];
	return [dlsController getSelectedReverbMix];
}
/***************************************/
//- (float)getFilterCutoff
//{
//	if (!midiSetupPanel) [self loadMidiSetupPanel];
//	return [dlsController getSelectedFilterCutoff];
//}		
/***************************************/
- (int)defaultSoundType
{
	int SType = [preferences defaultSoundType];
	switch(SType) {
		case 0: return MIDI_OUTCODE; break;
		case 1: return QT_OUTCODE; break;
		case 2: return DLS1_OUTCODE; break;
		case 3: return AU_OUTCODE; break;
	}
	return DLS1_OUTCODE;
}
/***************************************/
- (IBAction)deleteThisPage:(id)sender
{
	if (SCOREVIEW) [SCOREVIEW deleteThisPage];
}
/***************************************/
- (IBAction)toggleTextAnnotation:(id)sender
{
    id image;
    ScoreView *score = SCOREVIEW;
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (score) {
      [score undrawCursor];
      [[score undoer] setUndoType:ANNOTATION_TEXT];
        while ((image = [enum1 nextObject])) {
            if (isATextImage([image routineCode])) {
                [[score undoer] addNextImage:image];
				[image convertToAnnotation:![image isAnnotation]];
             }
        }
        [[score pageView] removeEditRect];
        [editor setRedrawMeasures:editList];
        [score drawCursor];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************************/
- (IBAction)clearSmartSlurs:(id)sender
{
    id image;
    ScoreView *score = SCOREVIEW;
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (score) {
		[score undrawCursor];
		[[score undoer] setUndoType:CLEAR_SMARTSLUR];
		[[score undoer] emptyCopyList];
        while ((image = [enum1 nextObject])) {
            if ([image routineCode] == SMARTSLUR || [image routineCode] == EXTENDEDSLUR) {
				[[score undoer] saveCopy:image];
				[image resetOffsets];
 			}
        }
        [[score pageView] removeEditRect];
        [editor setRedrawMeasures:editList];
        [score drawCursor];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/***************************************/
- (IBAction)buildCresc:(id)sender
{
	[editor editBuildCresc];
}
/***************************************/
- (IBAction)buildDecresc:(id)sender
{
	[editor editBuildDecresc];
}
/***************************************/
- (BOOL)isAutoSaveEnabled
{
	return [preferences autoSaveEnabled];
}
/***************************************/
- (void)performAutoSaveWith:(ScoreView *)theScore
{
	NSString *path = @"/tmp";
	NSString *tmpPath = [[[path stringByAppendingPathComponent:[[theScore scoreName] lastPathComponent]] 
		stringByDeletingPathExtension] stringByAppendingPathExtension:@"na"];
	if ([self isAutoSaveEnabled]) {
		if (!runAsDemo) {
			if ([theScore isKindOfClass:[ScoreView class]]) {
				[theScore autoSaveOnOff:YES];
				activity = SAVING_FILE;
				[NSArchiver archiveRootObject:theScore toFile:tmpPath];	
				activity = NULL_ACTIVITY;
				[theScore setDirty:YES];
                [self generateCustomIcon:theScore :tmpPath :NA_FILE];
				[theScore autoSaveOnOff:NO];
			}
		}
	}
}
/***************************************/
- (IBAction)restoreAutoSavedFiles:(id)sender
{
	NSArray *nAFileTypes = [[NSArray alloc] initWithObjects:@"na", @"nap", nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
	[openReq setAllowsMultipleSelection:YES];
	[openReq setAllowedFileTypes:nAFileTypes];

	/// ONLY FOR 10.6 or greater.......
	if (NSAppKitVersionNumber >= NSAppKitVersionNumber10_6) {
//		[openReq setShowsHiddenFiles:YES];
		[openReq setDirectoryURL:[NSURL fileURLWithPath:@"/private/tmp"]];
		[openReq setNameFieldStringValue:@"Untitled-1"];
	}
	else [openReq setDirectoryURL:[NSURL fileURLWithPath:@"/tmp"]];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
        NSString *openPath;
        NSString *newPath;
        int index = 0;
        ScoreView *whichScore = nil;
        NSInteger numFiles;
        int success;
        NSArray *files;
        files = [openReq URLs];
        numFiles = [files count];
        while (index < numFiles) {
            openPath = [[files objectAtIndex:index] path];
            success = [self doOpenFile:openPath];
            if (SCOREVIEW) {
                whichScore = SCOREVIEW;
                newPath = [[[preferences directoryOutlet] stringValue] stringByStandardizingPath];
                newPath = [newPath stringByAppendingPathComponent:[openPath lastPathComponent]];
                [whichScore copyTitle:newPath];
                [whichScore setTitle];
                [whichScore setHasPath:NO];
            }
            index++;
        }
    }
}
/****************************************/

/***************************************/
#define MAX_MUSIC_PANES 9
#define MAX_STRUCTURE_PANES 10
- (IBAction)musicImagesPreset:(id)sender
{
	int eViews = 0;
	int eVis = 0;
	int preset = 0;
    if ( [[NSApp currentEvent] modifierFlags] & NSEventModifierFlagShift) {
		[controlInspectorView calcViews:&eViews :&eVis];	
		[preferences setMusicPreset:(int)[sender selectedTag] to:eViews];
	}
	else {
		preset = [preferences getMusicPreset:(int)[sender selectedTag]];
		[controlInspectorView configureViews:preset :MAX_MUSIC_PANES];
	}
}
/***************************************/
- (IBAction)scoreStructurePreset:(id)sender
{
	int eViews = 0;
	int eVis = 0;
	int preset = 0;
    if ( [[NSApp currentEvent] modifierFlags] & NSEventModifierFlagShift) {
		[editInspectorView calcViews:&eViews :&eVis];	
		[preferences setStructurePreset:(int)[sender selectedTag] to:eViews];
	}
	else {
		preset = [preferences getStructurePreset:(int)[sender selectedTag]];
		[editInspectorView configureViews:preset :MAX_STRUCTURE_PANES];
	}
}
/***************************************/
- (NSMatrix *)musicPresets { return musicPresets; }
/***************************************/
- (NSMatrix *)scorePresets { return scorePresets; }
/***************************************/
- (IBAction)flipSlurDirection:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    id image;
    ScoreView *score = SCOREVIEW;
    if (score) {
		[editor setEraseRect:editList inScore:score]; 
		[[score undoer] setUndoType:FLIP_SLUR];
        [[score undoer] setNAScore:score];
        if ([editList count]) {
			while ((image = [enum1 nextObject]))  {
                if ([image routineCode] == SMARTSLUR) {
					[[score undoer] addNextImage:image];
					[image resetOffsets];
                    [image flipSlurDirection];
                }
				if ([image routineCode] == EXTENDEDSLUR) {
					if (![editList containsObject:[image mainSlur]]) {
						[[score undoer] addNextImage:[image mainSlur]];
						[[image mainSlur] resetOffsets];
						[[image mainSlur] flipSlurDirection];
					}
				}
            }
        }
        [[score pageView] removeEditRect];
		[editor setRedrawMeasures:editList];
    }	
}
/***************************************/
- (IBAction)showNetworkPortPanel:(id)sender
{
	if (!networkPortPanel) {
		[[NSBundle mainBundle] loadNibNamed:@"NetworkPortPanel" owner:self topLevelObjects:nil];
//        if (networkPortsObjects) [networkPortsObjects retain];
        [networkPortPanel setFrameAutosaveName:@"NetworkPortPanel"];
		[messageProtocol selectCellWithTag:[preferences networkOutputProtocol]];
		[networkInputProtocolOutlet selectCellWithTag:[preferences networkInputProtocol]];
	}
    if ([networkPortPanel isVisible]) {
		[networkPortPanel orderOut:self];
//		[[tbpAll cellWithTag:IMAGE_LIST_PANEL] setIntValue:0];
	}
	else {
		[networkPortPanel orderFront:sender];
//		[[tbpAll cellWithTag:IMAGE_LIST_PANEL] setIntValue:1];
	}
}
/***************************************/
- (IBAction)networkPortOnOff:(id)sender
{
	int tag = (int)[sender selectedTag];
	bool state = [(NSButton *)[sender selectedCell] state];
	if ([networkInputProtocolOutlet selectedTag] == 0) [[player netConnector] setupListener:tag onOff:state];
	else [[player netConnector] setupUDPListener:tag onOff:state];
}
/***************************************/
- (NSMatrix *)networkPanelPortsOutlet
{
	if (!networkPortPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"NetworkPortPanel" owner:self topLevelObjects:nil];
        [networkPortPanel setFrameAutosaveName:@"NetworkPortPanel"];
        [networkPortPanel setFloatingPanel:YES];
		[messageProtocol selectCellWithTag:[preferences networkOutputProtocol]];
		[networkInputProtocolOutlet selectCellWithTag:[preferences networkInputProtocol]];
	}
	return networkPanelPortsOutlet;
}
/***************************************/
- (void)storeNetworkSettings
{
	int openSockets, followMethod, rType, rMix;
	BOOL nActivity, externalRev;
	if (!networkPortPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"NetworkPortPanel" owner:self topLevelObjects:nil];
        [networkPortPanel setFrameAutosaveName:@"NetworkPortPanel"];
        [networkPortPanel setFloatingPanel:YES];
		[messageProtocol selectCellWithTag:[preferences networkOutputProtocol]];
		[networkInputProtocolOutlet selectCellWithTag:[preferences networkInputProtocol]];
	} 
	externalRev = ![dlsController getReverbMode];
	rType = [self getReverbType];
	rMix = [self getReverbMix];
	openSockets = [[player netConnector] getSocketsOpen];
	nActivity = [[player netConnector] monitorOn];
	followMethod = [[player netConnector] method];
//	input = [[player netConnector] inputProtocol];
	[preferences setReverbType:rType];
	[preferences setReverbMix:rMix];
	[preferences setExternalReverb:externalRev];
	[preferences setFollowMethod:followMethod];
	[preferences setActivityMonitor:nActivity];
	[preferences setNetSocketsOpen:openSockets];  // aslo updates preferences
	
	[preferences setNetworkInputProtocol:(int)[networkInputProtocolOutlet selectedTag]];
	[preferences setNetworkOutputProtocol:(int)[messageProtocol selectedTag]];

}
/***************************************/
- (NSMatrix *)networkFlashOutlet
{
	if (!networkPortPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"NetworkPortPanel" owner:self topLevelObjects:nil];
//        if (networkPortsObjects) [networkPortsObjects retain];
        [networkPortPanel setFrameAutosaveName:@"NetworkPortPanel"];
        [networkPortPanel setFloatingPanel:YES];
		[messageProtocol selectCellWithTag:[preferences networkOutputProtocol]];
		[networkInputProtocolOutlet selectCellWithTag:[preferences networkInputProtocol]];
	}
	return networkFlashOutlet;
}
/***************************************/
- (NSButton *)monitorOutlet
{
	if (!networkPortPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"NetworkPortPanel" owner:self topLevelObjects:nil];
//        if (networkPortsObjects) [networkPortsObjects retain];
        [networkPortPanel setFrameAutosaveName:@"NetworkPortPanel"];
        [networkPortPanel setFloatingPanel:YES];
		[messageProtocol selectCellWithTag:[preferences networkOutputProtocol]];
		[networkInputProtocolOutlet selectCellWithTag:[preferences networkInputProtocol]];
	}
	return monitorOutlet;
}
/***************************************/
- (NSMatrix *)networkInputProtocolOutlet
{
	if (!networkPortPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"NetworkPortPanel" owner:self topLevelObjects:nil];
 //       if (networkPortsObjects) [networkPortsObjects retain];
        [networkPortPanel setFrameAutosaveName:@"NetworkPortPanel"];
        [networkPortPanel setFloatingPanel:YES];
		[messageProtocol selectCellWithTag:[preferences networkOutputProtocol]];
		[networkInputProtocolOutlet selectCellWithTag:[preferences networkInputProtocol]];
	}
	return networkInputProtocolOutlet;
}
/***************************************/
- (NSMatrix *)messageProtocol
{
	if (!networkPortPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"NetworkPortPanel" owner:self topLevelObjects:nil];
//        if (networkPortsObjects) [networkPortsObjects retain];
        [networkPortPanel setFrameAutosaveName:@"NetworkPortPanel"];
        [networkPortPanel setFloatingPanel:YES];
		[messageProtocol selectCellWithTag:[preferences networkOutputProtocol]];
		[networkInputProtocolOutlet selectCellWithTag:[preferences networkInputProtocol]];
	}
	return messageProtocol;
}	
	
/***************************************/
- (NSMatrix *)followMethodOutlet
{
	if (!networkPortPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"NetworkPortPanel" owner:self topLevelObjects:nil];
//        if (networkPortsObjects) [networkPortsObjects retain];
        [networkPortPanel setFrameAutosaveName:@"NetworkPortPanel"];
        [networkPortPanel setFloatingPanel:YES];
		[messageProtocol selectCellWithTag:[preferences networkOutputProtocol]];
		[networkInputProtocolOutlet selectCellWithTag:[preferences networkInputProtocol]];
	}
	return followMethodOutlet;
}
/***************************************/
- (IBAction)showNetworkActivity:(id)sender
{
	[[player netConnector] setMonitorOnOff:[(NSButton *)sender state]];
}

/***************************************/
- (IBAction)setLatency:(id)sender
{
	int latency = [sender intValue];
    if ([sender isKindOfClass:[NSSlider class]]) {
		[latencyOutlet setIntValue:latency];
	}
	else [latencySlider setIntValue:latency];
	[[player netConnector] setLatencyValue:latency];
}
/***************************************/
- (IBAction)setEventJumps:(id)sender
{
	int jumps = [sender intValue];
	[[player netConnector] setEventJumps:jumps];
}
/***************************************/
- (IBAction)setInputProtocol:(id)sender
{
	int which = (int)[sender selectedTag];
	[[player netConnector] setInputProtocol:which];
}
/***************************************/
- (IBAction)setEventErrors:(id)sender
{
	int errors = [sender intValue];
	[[player netConnector] setEventErrors:errors];
}
- (id)eventJumpsOutlet { return eventJumpsOutlet; }
- (id)eventErrorsOutlet { return eventErrorsOutlet; }

/***************************************/
- (id)latencyOutlet { return latencyOutlet; }
- (id)latencySlider { return latencySlider; }
/***************************************/
- (IBAction)setMinTrackingTime:(id)sender
{
	[player modMinTrackingTime:[sender floatValue]];
}
/***************************************/
- (id) minTrackingTimeOutlet { return minTrackingTimeOutlet; }
/***************************************/
- (IBAction)setFollowMethod:(id)sender
{
	int followMethod = (int)[sender selectedTag];
	[[player netConnector] setFollowValue:followMethod];	
}
/***************************************/
- (TempoView *)tempoView { return tempoView; }
- (BOOL)CPUOptimized { return YES; }
/***************************************/
- (IBAction)showImageInfoPanel:(id)sender
{
	if (!imageInfoPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"ImageInfo" owner:self topLevelObjects:nil];
 //       if (imageInfoObjects) [imageInfoObjects retain];
        [imageInfoPanel setFrameAutosaveName:@"ImageInfoPanel"];
	}
	if ([imageInfoPanel isVisible]) {
		[imageInfoPanel orderOut:self];
	}
	else {
		[imageInfoPanel orderFront:sender];
	}
}
/***************************************/
- (IBAction)allNotesOff:(id)sender
{
//	[[player quicktimeFilter] forceAllNotesOff];
	[player forceAllNotesOff];
}
/***************************************/
- (BOOL)shouldSendBeatData 
{ 
	if (!networkPortPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"NetworkPortPanel" owner:self topLevelObjects:nil];
 //       if (networkPortsObjects) [networkPortsObjects retain];
        [networkPortPanel setFrameAutosaveName:@"NetworkPortPanel"];
		[messageProtocol selectCellWithTag:[preferences networkOutputProtocol]];
		[networkInputProtocolOutlet selectCellWithTag:[preferences networkInputProtocol]];
	}
	return [sendBeatDataOutlet state];
}
/***************************************/
- (NSButton *)sendBeatDataOutlet 
{ 
	if (!networkPortPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"NetworkPortPanel" owner:self topLevelObjects:nil];
//        if (networkPortsObjects) [networkPortsObjects retain];
        [networkPortPanel setFrameAutosaveName:@"NetworkPortPanel"];
		[messageProtocol selectCellWithTag:[preferences networkOutputProtocol]];
		[networkInputProtocolOutlet selectCellWithTag:[preferences networkInputProtocol]];
	}
	return sendBeatDataOutlet; 
}
/***************************************/
- (IBAction)setSendBeatData:(id)sender
{
	[preferences setSendBeatData:[(NSButton *)sender state]];
}
/***************************************/
- (IBAction)setNetworkOutput:(id)sender
{
	[preferences setNetworkOutputProtocol:(int)[sender selectedTag]];
}
/***************************************/
- (IBAction)clearAllFeatheredBeams:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
    [[SCORE undoer] setUndoType:CLEAR_FEATHER];
    [[SCORE undoer] emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) {
            if ([image beam]) {
				[[image beam] clearFeatherBeams];
			}
        }
    }
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [[SCORE pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/***************************************/
- (IBAction)createFeatheredBeams:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
	int fType = (int)[featheredBeamMatrix selectedTag];
    [[SCORE undoer] setUndoType:UNDO_FEATHER];
    [[SCORE undoer] emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) {
            if ([image beam]) {
				if ([[image beam] createFeather:fType startingAt:image]) {
					break;
				}
			}
        }
    }
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [[SCORE pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/***************************************/
/***************************************/
- (IBAction)addRemoveBeginRepeat:(id)sender
{
	int mNum;
	NWSystemBarline *bl;
	MSpine *spine;
	ScoreView *theScore = SCORE;
    if (theScore) {
        mNum = [theScore cMeasure];
		spine = [theScore spineFromMeasure:mNum]; 
		bl = [spine barline];
		if ([bl hasBeginRepeat]) [spine shiftSpineStartBy:-([bl pointSize] * REPEAT_BARLINE_SHIFT)];
		else [spine shiftSpineStartBy:[bl pointSize] * REPEAT_BARLINE_SHIFT];
		[bl toggleHasBeginRepeat];
		[[theScore findSystemFromMeasure:mNum] refreshSingleSystem];		
		[theScore setCursor];
		[theScore drawCursor];
	}
}
/***************************************/
/***************************************/
//walkList has been created...
- (void)clearWalkList
{
	[walkList removeAllObjects];
	[tupletView clearTuplet:self];
	[gfwdNoteController clearData:self];
	previousSelImage = nil;
}
/***************************************/
- (IBAction)selectNextImage:(id)sender
{
	NSInteger index;
	NSEnumerator *enum1;
	id image;
	id selImage = nil;
	if (!previousSelImage && [editList count] > 1) {
		enum1 = [editList objectEnumerator];
		[walkList removeAllObjects];
		while ((image = [enum1 nextObject])) {
			[walkList addObject:image];
		}
	}	
	[[SCORE pageView] ungrayNotes];
	[[SCORE pageView] undrawEditRect];
	[editList removeAllObjects];
	if (previousSelImage) {
		index = [walkList indexOfObject:previousSelImage];
		if (index != NSNotFound && index < [walkList count] - 1) {
			selImage = [walkList objectAtIndex:index + 1];
		}
		else if ([walkList count]) selImage = [walkList objectAtIndex:0];
	}
	else if ([walkList count]) selImage = [walkList objectAtIndex:0];
	if (selImage) {
		if (previousSelImage) [SCORE updateImage:previousSelImage];
		[editList addObject:selImage];
		[selImage setIsSelected:YES];
		previousSelImage = selImage;
		[SCORE updateImage:selImage];
	}
}
/***************************************/
- (IBAction)hideShowRests:(id)sender
{
	[editor editShowRests];
}
/***************************************/
- (IBAction)showNoteWriterPanel:(id)sender
{
	if ([noteWriterPanel isVisible]) [noteWriterPanel orderOut:self];
	else [noteWriterPanel orderFront:sender];	
}
/***************************************/
- (NSPanel *)noteWriterPanel { return noteWriterPanel; }
/***************************************/
#define NO_NW_ACC 8
- (IBAction)doNWAccidental:(id)sender
{
	int tag = (int)[sender selectedTag];
    NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
//    [[SCORE undoer] setUndoType:CLEAR_FEATHER];
//    [[SCORE undoer] emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isANoteWriterNote([image routineCode])) {
			if (tag == NO_NW_ACC) {
				[image setAccOn:NO];
			}
			else {
				[image setAccidental: tag];
				[image setAccOn:YES];
			}
        }
    }
    [[SCORE pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/***************************************/
- (IBAction)doNWAccPos:(id)sender
{
	int tag = (int)[sender selectedTag];
    NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
	if ([self scoreView]) {
		//    [[SCORE undoer] setUndoType:CLEAR_FEATHER];
		//    [[SCORE undoer] emptyCopyList];
		while ((image = [enum1 nextObject])) {
			if (isANoteWriterNote([image routineCode])) {
					[image shiftAcc:tag];
			}
		}
		[[SCORE pageView] removeEditRect];
		[editor setRedrawMeasures:editList];
	}
}
/***************************************/
- (void)removeNWLedgers
{
    NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
	if ([self scoreView]) {
		while ((image = [enum1 nextObject])) {
			if (isANoteWriterNote([image routineCode])) {
				[image setLedgersOn:NO];
			}
		}
		[[SCORE pageView] removeEditRect];
		[editor setRedrawMeasures:editList];
	}
}
/***************************************/
- (void)addNWLedgers
{
    NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
	if ([self scoreView]) {
		//    [[SCORE undoer] setUndoType:CLEAR_FEATHER];
		//    [[SCORE undoer] emptyCopyList];
		while ((image = [enum1 nextObject])) {
			if (isANoteWriterNote([image routineCode])) {
				[image setLedgersOn:YES];
			}
		}
		[[SCORE pageView] removeEditRect];
		[editor setRedrawMeasures:editList];
	}
}
/***************************************/
- (void)nextNWStaff
{
    NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
	Page *page;
	if ([self scoreView]) {
		while ((image = [enum1 nextObject])) {
			if (isANoteWriterNote([image routineCode])) {
				page = [[SCORE pageList] objectAtIndex:[image measureNum]];
				[image setStaffAssoc:(NWStaff *)[page shiftToNextStaff:(NWNoteWriterStaff *)[image staffAssoc]]];
			}
		}
		[[SCORE pageView] removeEditRect];
		[editor setRedrawMeasures:editList];
	}
	
}
/***************************************/
- (void)previousNWStaff
{
    NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
	Page *page;
		if ([self scoreView]) {
			while ((image = [enum1 nextObject])) {
				if (isANoteWriterNote([image routineCode])) {
					page = [[SCORE pageList] objectAtIndex:[image measureNum]];
					[image setStaffAssoc:(NWStaff *)[page shiftToPreviousStaff:(NWNoteWriterStaff *)[image staffAssoc]]];
				}
			}
			[[SCORE pageView] removeEditRect];
			[editor setRedrawMeasures:editList];
		}
	
}
/***************************************/
- (void)findClosestNWStaff
{
    NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
	Page *page;
	if ([self scoreView]) {
		while ((image = [enum1 nextObject])) {
			if (isANoteWriterNote([image routineCode])) {
				page = [[SCORE pageList] objectAtIndex:[image measureNum]];
				[image setStaffAssoc:(NWStaff *)[page findNWStaff:[image y1]]];
			}
		}
		[[SCORE pageView] removeEditRect];
		[editor setRedrawMeasures:editList];
	}

}
/***************************************/
enum {NW_MENU_BEAM = 500000, NW_MENU_UNBEAM, NW_MENU_NEXTSTAFF, NW_MENU_PREVSTAFF, NW_MENU_REMOVELEDGER, NW_MENU_ADDLEDGER, NW_MENU_FINDSTAFF  };

- (IBAction)doNWMenu:(id)sender
{
	NSInteger tag = [(NSMenuItem *)sender tag];
	switch (tag) {
		case NW_MENU_BEAM: 
		case NW_MENU_UNBEAM: 
		case NW_MENU_ADDLEDGER: 
			[self addNWLedgers]; break;
		case NW_MENU_REMOVELEDGER: 
			[self removeNWLedgers]; break;
		case NW_MENU_NEXTSTAFF: 
			[self nextNWStaff]; break;
		case NW_MENU_PREVSTAFF: 			
			[self previousNWStaff]; break;
		case NW_MENU_FINDSTAFF: 			
			[self findClosestNWStaff]; break;
			break;
			
	}
}
/***************************************/
- (int)whichMessageProtocol 
{ 
	return (int)[[self messageProtocol] selectedTag];
}
/***************************************/
- (IBAction)showBreakPointPanel:(id)sender
{
    if ([breakPointPanel isVisible]) {
		[breakPointPanel orderOut:self];
	}
	else {
		[breakPointPanel orderFront:sender];
	}
}
/***************************************/
- (id)nextBPF:(id)oldBPF
{
    id note;
    NSEnumerator *enum1 = [editList objectEnumerator];
    BOOL passedOld = NO;
	if (SCORE) {
		if (oldBPF == nil) passedOld = YES;
		while ((note = [enum1 nextObject])) {
			if ([note routineCode] == IMPORT_BPF) {
				if (note == oldBPF) passedOld = YES;
				else if (passedOld) return note;
			}
		}
	}
    return nil;
}
/***************************************/
- (int)glissLineType
{
	return (int)[glissLineTypeOutlet selectedTag];
}
/***************************************/
- (IBAction)changeGlissLineType:(id)sender
{
//	NSLog(@"change GLISS\n");
}
/***************************************/
static id currentAnte = nil;
- (void)loadAntescofoPreferences
{
	[asVerboseOutlet selectCellWithTag:[preferences asVerbose]];
	[asIncludeHeader setState:[preferences asIncludeHeader]];
	[asExtractFromOutlet selectCellWithTag:[preferences asExtractFrom]];
	[asExtractStaffOutlet setIntValue:[preferences asWhichStaff]];
	[asExtractStavesOutlet setIntValue:[preferences asTopStaves]];
	[asUseRationalsOutlet setIntValue:[preferences asUseRationals]];
}
/***************************************/
- (int)asVerbose { return (int)[asVerboseOutlet selectedTag]; }
- (BOOL)asIncludeHeader { return [(NSButton *)asIncludeHeader state]; }
- (int)asExtractFrom { return (int)[asExtractFromOutlet selectedTag]; }
- (int)asWhichStaff { return [asExtractStaffOutlet intValue]; }
- (int)asTopStaves { return [asExtractStavesOutlet intValue]; }
- (BOOL)asUseRationals { return [(NSButton *)asUseRationalsOutlet state]; }

- (BOOL)asIncludeTempo { return [(NSButton *)asIncludeTempoOutlet state]; }
/***************************************/
- (IBAction)nextAntescofo:(id)sender
{
	id thisImage = [self getNextAnte:currentAnte];
	[[SCORE pageView] removeEditRect];
	[editor setRedrawMeasures:editList];
	if (thisImage) {
		[antescofoImageOutlet setStringValue:[NSString stringWithUTF8String:imageType[[thisImage routineCode]]]];
		[antescofoBeatOutlet setFloatValue:[thisImage beatPos] + 1.0];
		if ([thisImage hasAntescofoData] && [thisImage antescofoData]) {
			[antescofoTextOutlet setString:[thisImage antescofoData]];
		}
		[self generateAntescofoMessage:thisImage];
		currentAnte = thisImage;
	}
}
/***************************************/
- (void)generateAntescofoMessage:(id)image
{
	float fullDuration, endPitch, startPitch, glissInterval,beatsFromStart;
//	BOOL hasFerm = NO;
	int trans;
	NSMutableString *anteString = [NSMutableString stringWithString:@""];
	ScoreView *score = [self scoreView];	
	beatsFromStart = [editor calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score];
	trans = [score playbackTransAt:([image voiceNum] / [score voicesPerStaff])];
	if (image) {
		if (isAnyNote([image routineCode])) {
			fullDuration = [image fullDuration];
			if (fullDuration > 0.0 && ![image isMuted]) {
				if ([image startsGliss] && [[image glissTo] keyNote] != [image keyNote]) {
					endPitch = (float)([[image glissTo] antescofoPitch] + (trans * CENTS));
					startPitch = (float) ([image antescofoPitch] + (trans * CENTS));
					glissInterval = (endPitch - startPitch) / 2.0;
					fullDuration = [editor calcDurFrom:[image measureNum] :[image beatPos] to:[[image glissTo] measureNum] :[[image glissTo] beatPos] inScore:score];
					[anteString appendString:[NSString stringWithFormat:@"MULTI ( %d %d ) %f", (int)(startPitch), (int)(startPitch + glissInterval),fullDuration]];
				}
				else {
					[anteString appendString:[NSString stringWithFormat:@"%d %f", [image antescofoPitch] + (trans * CENTS), fullDuration]];
				}
			}
		}
		else if (isAnyRest([image routineCode])) {
			[anteString appendString:[NSString stringWithFormat:@"0 %f", [image noteDuration]]];
		}
		if ([image routineCode] == HOOK) {
			[anteString appendString:[NSString stringWithFormat:@"HOOK 0 0.01"]];
		}
		[antescofoBasicOutlet setStringValue:anteString];
	}
}
/*******************************/  /* MUST BE AFTER oldBeam */
- (id)getNextAnte:(id)oldAnte
{
    id note;
    NSEnumerator *enum1 = [editList objectEnumerator];
    BOOL passedOld = NO;
	if (SCORE) {
		if (oldAnte == nil) passedOld = YES;
		while ((note = [enum1 nextObject])) {
			if (isAnyNoteOrRest([note routineCode]) || [note routineCode] == HOOK) {
				if (note == oldAnte) passedOld = YES;
				else if (passedOld) return note;
			}
		}
	}
    return nil;
}

/***************************************/
- (IBAction)clearAntescofo:(id)sender
{
	[antescofoTextOutlet setString:@""];
	[antescofoBasicOutlet setStringValue:@""];
	[antescofoImageOutlet setStringValue:@"Nothing"];
	[antescofoBeatOutlet setFloatValue:0.0];
	currentAnte = nil;
}
/***************************************/
- (IBAction)saveAntescofo:(id)sender
{
	if (currentAnte && [[antescofoTextOutlet string] length] > 0) {
		[currentAnte setAntescofoData:[antescofoTextOutlet string]];
		[currentAnte setHasAntescofoData:YES];
		[antescofoTextOutlet setString:@""];
		[antescofoImageOutlet setStringValue:@"Nothing"];
		[antescofoBeatOutlet setFloatValue:0.0];
		[antescofoBasicOutlet setStringValue:@""];
	}
	[self nextAntescofo:self];
}
/***************************************/
- (IBAction)showAntescofoPanel:(id)sender
{
	currentAnte = nil;
    if ([antescofoPanel isVisible]) {
		[antescofoPanel orderOut:self];
	}
	else {
		[antescofoPanel orderFront:sender];
	}	
}
/***************************************/
- (IBAction)showGFWDEditor:(id)sender
{
	[gfwdController showEditor];
}
/***************************************/
- (IBAction)setEighthToneAccidental:(id)sender
{
	[editor editAddAccidental:(int)[sender selectedTag]+QUARTERTONE_START];

}
/***************************************/
- (IBAction)toggleMeasureNumber:(id)sender
{
	int cMeasure;
	MeasureNumber *mNumber;
    ScoreView *score = SCORE;
    if (score) {
		cMeasure = [score cMeasure];
		mNumber = [[[score mInfoList] objectAtIndex:cMeasure] measureNumber];
		[mNumber setIsVisible:![mNumber isVisible]];
		[score flushCache];
	}
}
/***************************************/
- (float)widthOfString:(NSFont *)font :(NSString *)string
{
       NSDictionary *fontAttr = [NSDictionary dictionaryWithObject:font forKey: NSFontAttributeName];
        if (fontAttr) {
        NSSize size = [string sizeWithAttributes:fontAttr];
        return size.width;
    }
    else return 0.0;
}
/***************************************/
- (NSSize)sizeOfString:(NSFont *)font :(NSString *)string
{
	NSDictionary *fontAttr = [NSDictionary dictionaryWithObject:font forKey: NSFontAttributeName];
	NSSize size = [string sizeWithAttributes:fontAttr];
	return size;
}
/***************************************/
- (float)defaultLineHeightForFont:(NSFont *)font
{
	float height;
	NSLayoutManager *lm = [[NSLayoutManager alloc] init]; 
 	height = [lm defaultLineHeightForFont:font]; 
	return height;
}
/***************************************/
- (AudioSystem *)audioSystem { return [dlsController audioSystem]; }
- (DLSController *)dlsController { return dlsController; }
/***************************************/
- (int)whichDLSPlayer
{ 
	return (int)[[preferences dlsPlayerOutlet] selectedTag];
}
/***************************************/
- (IBAction)halveRhythm:(id)sender
{
	[editor doHalfRhythm];
}
/***************************************/
- (IBAction)doubleRhythm:(id)sender
{
	[editor doDoubleRhythm];
}
/******************************/
- (void)buildTimeSigOn:(int)firstM
{
	MeasureInfo *mInfo1,*mInfo2; 
	NSMutableArray *mList = [SCORE mInfoList]; 
	ScoreView *theScore = SCORE;
	if (firstM == 0) [theScore buildTimeSigOn:firstM];
	else {
		mInfo1 = [mList objectAtIndex:firstM];
		mInfo2 = [mList objectAtIndex:firstM-1];
		if (([mInfo1 encodeNum] != [mInfo2 encodeNum]) ||([mInfo1 encodeDenom] != [mInfo2 encodeDenom])) 
			[theScore buildTimeSigOn:firstM];
	}
}	
/***************************************/
- (IBAction)halveAllTimeSigs:(id)sender
{
	NSEnumerator *enum1;
	MeasureInfo *mInfo;
	int num, denom, i;
	int mNum = 0;
	ScoreView *score = SCORE;
	if (score) {
		enum1 = [[score mInfoList] objectEnumerator];
		while (( mInfo = [enum1 nextObject])) {
			mNum = [mInfo measureNum];
			num = [mInfo numBeats];
			denom = [mInfo typeBeats];
			if (denom > 1) denom = denom * 2;
			[score forceRemoveTimeSigOn:mNum];
			[mInfo setTimeSig:num :denom];
			[mInfo setEncode:num :denom];
			[mInfo calcBeatArray];			
		}
		for (i = 0; i < [[score mInfoList] count]; i++) [self buildTimeSigOn:i];
			
		[formatter formatAllPagesInScore:score];
	}
}
/***************************************/
- (IBAction)doubleAllTimeSigs:(id)sender
{
	NSEnumerator *enum1;
	MeasureInfo *mInfo;
	int num, denom, i;
	int mNum = 0;
	ScoreView *score = SCORE;
	if (score) {
		enum1 = [[score mInfoList] objectEnumerator];
		while (( mInfo = [enum1 nextObject])) {
			mNum = [mInfo measureNum];
			num = [mInfo numBeats];
			denom = [mInfo typeBeats];
			if (denom < 32) denom = denom / 2;
			[score forceRemoveTimeSigOn:mNum];
			[mInfo setTimeSig:num :denom];
			[mInfo setEncode:num :denom];
			[mInfo calcBeatArray];	
		}
		for (i = 0; i < [[score mInfoList] count]; i++) [self buildTimeSigOn:i];
		[formatter formatAllPagesInScore:score];
	}
}
/***************************************/
- (IBAction)togglePlayBPF:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    id image;
	ScoreView *score = SCORE;
	if (score) {
		[score undrawCursor];
		while ((image = [enum1 nextObject])) {
			if ([image routineCode] == IMPORT_BPF) {
				[image setShouldPlayBPF:![image shouldPlayBPF]];
				[image setShouldPlayMarkers:![image shouldPlayMarkers]];
			}
		}
		[[score pageView] removeEditRect];
		[editor setRedrawMeasures:editList];
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
		[score drawCursor];
	}
}
/***************************************/
- (IBAction)showCustomKeySigPanel:(id)sender
{
    if (!keySigPanel) {
		[[NSBundle mainBundle] loadNibNamed:@"CustomKeySig" owner:self topLevelObjects:nil];
//        if (customKeySigObjects) [customKeySigObjects retain];
    }
	if ([keySigPanel isVisible]) {
		[keySigPanel orderOut:self];
	}
	else {
		[keySigPanel orderFront:sender];
	}
}
/***************************************/
- (IBAction)showCustomStaffPanel:(id)sender
{
    if (!staffPanel) {
		[[NSBundle mainBundle] loadNibNamed:@"CustomStaff" owner:self topLevelObjects:nil];
//        if (customStaffObjects) [customStaffObjects retain];
    }
	if ([staffPanel isVisible]) {
		[staffPanel orderOut:self];
	}
	else {
		[staffPanel orderFront:sender];
	}
}
/***************************************/
- (IBAction)showIrrationalPanel:(id)sender
{
    if (!irrationalTimePanel) {
        [[NSBundle mainBundle] loadNibNamed:@"IrrationalTime" owner:self topLevelObjects:nil];
//        if (irrationalTimeObjects) [irrationalTimeObjects retain];
    }
	if ([irrationalTimePanel isVisible]) {
		[irrationalTimePanel orderOut:self];
	}
	else {
		[irrationalTimePanel orderFront:sender];
	}
}	
	
/***************************************/
- (IBAction)sendBPFsToMax:(id)sender;
{
	ScoreView *score = SCORE;
	if (score) {
		[converter convertAndSendBPFs:score];
	}
}
/***************************************/
- (GFWDController *)gfwdController { return gfwdController; }
/***************************************/
- (IBAction)resetTuplet:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    id image;
	ScoreView *score = SCORE;
	if (score) {
		[score undrawCursor];
		while ((image = [enum1 nextObject])) {
			if (isAnyNoteOrRest([image routineCode])) {
				if ([image chord]) image = [image chord];
				if ([image tupletImage] && [image drawsTuplet]) {
					[[image tupletImage] setTupletValues:[self tuplet]:[self inTimeOf]];
				}
			}
		}
		[[score pageView] removeEditRect];
		[editor setRedrawMeasures:editList];
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
		[score drawCursor];
	}
}
/***************************************/
- (IBAction)resetNestedTuplet:(id)sender
{
    NSEnumerator *enum1 = [editList objectEnumerator];
    id image;
	ScoreView *score = SCORE;
	if (score) {
		[score undrawCursor];
		while ((image = [enum1 nextObject])) {
			if (isAnyNoteOrRest([image routineCode])) {
				if ([image chord]) image = [image chord];		
				if ([image tupletImage2] && [image drawsTuplet2]) {
					[[image tupletImage2] setTupletValues:[self tuplet] :[self inTimeOf]];
				}
			}
		}
		[[score pageView] removeEditRect];
		[editor setRedrawMeasures:editList];
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
		[score drawCursor];
	}
}
	
/***************************************/
- (NSView *)attachedView { return attachedView; }
/***************************************/
- (IBAction)showDurationBar:(id)sender
{
	NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
	ScoreView *score = SCORE;
	if (score) {
		[[score undoer] setUndoType:TOGGLE_DURATIONBAR];
		[[score undoer] setNAScore:score];
		[[score undoer] emptyCopyList];
		if ([editList count]) {
			[[score undoer] saveList:editList];	
			while ((image = [enum1 nextObject]))  {
				if (isAnyNote([image routineCode])) {
					[image setDrawsDuration:![image drawsDuration]];
					[image calculateDuration];
				}
			}
		}
		[[score pageView] removeEditRect];
		[editor setRedrawMeasures:editList];
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
	}	
}
/***************************************/
- (IBAction)createArtificalHarmonic:(id)sender
{
	NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
	ScoreView *score = SCORE;
	if (score) {
		[[score undoer] setUndoType:UNDO_ARTIFICIALHARMONIC];
		[[score undoer] setNAScore:score];
		[[score undoer] emptyCopyList];
		if ([editList count]) {
			[[score undoer] saveList:editList];	
			while ((image = [enum1 nextObject]))  {
				if (isAnyNote([image routineCode])) {
					if ([image chord]) {
						[[image chord] setArtificialHarmonic];
					}
				}
			}
		}
		[[score pageView] removeEditRect];
		[editor setRedrawMeasures:editList];
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
	}	
}
/***************************************/
- (IBAction)removeArtificalHarmonic:(id)sender
{
	NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
	ScoreView *score = SCORE;
	if (score) {
		[[score undoer] setUndoType:REDO_ARTIFICIALHARMONIC];
		[[score undoer] setNAScore:score];
		[[score undoer] emptyCopyList];
		if ([editList count]) {
			[[score undoer] saveList:editList];	
			while ((image = [enum1 nextObject]))  {
				if (isAnyNote([image routineCode])) {
					if ([image chord]) {
						[[image chord] removeArtificialHarmonic];
					}
				}
			}
		}
		[[score pageView] removeEditRect];
		[editor setRedrawMeasures:editList];
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
	}	
}	
/***************************************/
- (BOOL)asShouldIncludeBPF
{
	return [(NSButton *)asShouldIncludeBFPOutlet state];
}
/***************************************/
- (float)asBPFBeatResolution;
{
	return 	[asBPFBeatResolutionOutlet floatValue];
}
/***************************************/
- (IBAction)showTupletPanel:(id)sender;
{
    if ([tupletPanel isVisible]) {
		[tupletPanel orderOut:self];
	}
	else {
		[tupletPanel orderFront:sender];
	}
	
}
/***************************************/
- (GFWDNoteController *)gfwdNoteController { return gfwdNoteController; }
/***************************************/
- (IBAction)showGFWDNoteEditor:(id)sender
{

	if (!gfwdNoteController) {
        [[NSBundle mainBundle] loadNibNamed:@"GFWDNotes" owner:self topLevelObjects:nil];
//        if (gfwdNotesObjects) [gfwdNotesObjects retain];
	}
	if ([[gfwdNoteController gfwdNotePanel] isVisible]) {
		[[gfwdNoteController gfwdNotePanel] orderOut:self];
	}
    else {
		[gfwdNoteController openGFWDNotePanel:self];
	}
}
/***************************************/
- (BOOL)lockGFWDBeats { return [lockGFWDOutlet state]; }
- (BOOL)imageSizeIsLocked { return [lockImageSize state]; }

- (IBAction)createTremoloBeam:(id)sender
{
	int numBeams = (int)[tremoloBeamOutlet selectedTag] + 1;
	[editor createTremoloBeams:editList :numBeams];
}
/***************************************/
- (IBAction)clearTremoloBeam:(id)sender
{
	[editor clearTremoloBeamsFrom:editList];
}
/***************************************/
- (IBAction)switchMeasureNumberFormat:(id)sender
{
	ScoreView *score = [self scoreView];
	if (score) [score toggleMeasureNumberFormat:self];
}
/***************************************/
- (IBAction)toggleNienteCresc:(id)sender
{
    NSMutableArray *imageList = [self editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
	id image;
	ScoreView *score = SCORE;
	if (score) {
		[editor setEraseRect:imageList inScore:score]; 
		[[self undoer] setUndoType:TOGGLE_NIENTE];
		[[score undoer] setNAScore:score];
		while ((image = [enum1 nextObject])) {
			if ([image routineCode] == CRESC) {
				[[score undoer] addNextImage:image];
				[image setHasNiente:![image hasNiente]];
			}
		}
		[[score pageView] removeEditRect];
 	   [editor setRedrawMeasures:imageList];
	}
}
/***************************************/
- (IBAction)buildLine:(id)sender;
{
	NSInteger tag = [(NSMenuItem *)sender tag];
	if (tag == 10104) [editor editBuildPedalStart];
	else if (tag == 10105) [editor editBuildPedal];
	else if (tag == 10106) [editor editBuildPedalEnd];
	else if (tag == 10107) [editor editBuildPedalMidEnd];
	else [editor editBuildLine];
}
/***************************************/
- (IBAction)buildApreggio:(id)sender
{
    [editor editBuildArpeggio];
}
/***************************************/
- (IBAction)buildTrill:(id)sender
{
	[editor editBuildTrill];
}
/***************************************/
- (IBAction)buildOctava:(id)sender
{
	[editor editBuildOctava];
}
/***************************************/
- (IBAction)buildOctavaBasso:(id)sender
{
	[editor editBuildOctavaBasso];
}
/***************************************/
- (IBAction)forceTrillAccidental:(id)sender
{
    NSMutableArray *imageList = [self editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
	id image;
	ScoreView *score = SCORE;
	if (score) {
		[editor setEraseRect:imageList inScore:score]; 
		[[self undoer] setUndoType:CHANGE_TRILLACC];
		[[score undoer] setNAScore:score];
		while ((image = [enum1 nextObject])) {
			if ([image routineCode] == TRILL) {
				[[score undoer] saveCopy:image];
				[image setTrillAccidental:(int)[(NSButton *)sender tag]];
			}
		}
		[[score pageView] removeEditRect];
		[editor setRedrawMeasures:imageList];
	}
}
/***************************************/
/***************************************/
- (IBAction)buildXML:(id)sender
{
	NSFileManager *fManager;
    NSArray *nAFileTypes = [[NSArray alloc] initWithObjects:@"xml", nil];
	ScoreView *theScore = SCORE;
    NSDictionary *guidoAttributes = [[NSDictionary alloc] initWithObjectsAndKeys:
									 [NSNumber numberWithInt:0x3f3f3f3f], NSFileHFSCreatorCode,
									 [NSNumber numberWithInt:'TEXT'], NSFileHFSTypeCode, nil];
	if (!runAsDemo) {
     	if ([theScore isKindOfClass:[ScoreView class]] && theScore) {
            activity = SAVING_FILE;
            NSSavePanel *saveReq = [NSSavePanel savePanel];
            [saveReq setDirectoryURL:[self currentDirectory]];
			[saveReq setAllowedFileTypes:nAFileTypes];
           	[saveReq setAccessoryView:nil];
           	[saveReq setTitle:@"MusicXML Export"];
            [saveReq setDirectoryURL:[NSURL fileURLWithPath:[[SCORE scoreName] stringByDeletingLastPathComponent]]];
            [saveReq setNameFieldStringValue:@""];
            NSInteger result = [saveReq runModal];
            if (result == NSModalResponseOK) {
				if ([self canWriteToPath:[[saveReq URL] path]]) {
					scoreFilePath = [[saveReq URL] path];
					gString = [NSMutableString stringWithCapacity:4096];
					[xmlConverter writeXMLUsingScore:theScore into:gString];
					[gString writeToFile:scoreFilePath atomically:YES encoding:NSUTF8StringEncoding error:NULL];
					fManager = [NSFileManager defaultManager];
                    [fManager setAttributes:guidoAttributes ofItemAtPath:scoreFilePath error:NULL];
				}
				else {
                    NSAlert *alert = [[NSAlert alloc] init];
                     [alert setMessageText:@""];
                     [alert setInformativeText:NOWRITE_STRING];
                     [alert addButtonWithTitle:OK_STRING];
                     [alert setAlertStyle:NSAlertStyleWarning];
                     NSModalResponse returnCode = [alert runModal];
                     if (returnCode == NSAlertFirstButtonReturn) {}
				}
			}
			activity = NULL_ACTIVITY;
        }
    }
    else [self demoAlert];
}
/***************************************/
//- (NSString *)getFirstNetworkAddress
//{
//	return [[ipAddressOutlet cellAtRow:0 column:0] stringValue];
//}
/***************************************/
//- (int)getFirstNetworkPort
//{
//	return [[ipPortOutlet cellAtRow:0 column:0] intValue];
//}
/***************************************/
- (IBAction)showSpatialPanel:(id)sender
{	
	if (!spatialPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"SpatialScore" owner:self topLevelObjects:nil];
//        if (spatialScoreObjects) [spatialScoreObjects retain];
	}
	if ([spatialPanel isVisible]) [spatialPanel orderOut:self];
	else [spatialPanel orderFront:sender];	
}
/***************************************/
- (IBAction)spatialPasteData:(id)sender
{
	ScoreView *score = [self scoreView];
//	if (score && [score spatialScore]) {
	if (score) {
		[editor spatialPaste:score];
	}
}
/***************************************/
- (IBAction)extendBeam:(id)sender
{
	int whichDirection = ([(NSButton *)sender tag] == EXTEND_BEAM_LEFT || [(NSButton *)sender tag] == -1 ? BEAMLEFT : BEAMRIGHT);
    NSMutableArray *imageList = [self editList];
	NSMutableArray *copyList = [[NSMutableArray alloc] initWithCapacity:2];
    NSEnumerator *enum1 = [imageList objectEnumerator];
	id image;
	ScoreView *score = SCORE;
	if (score) {
		[editor setEraseRect:imageList inScore:score]; 
		[[self undoer] setUndoType:UNDO_EXTEND_BEAM];
		[[score undoer] setNAScore:score];
		while ((image = [enum1 nextObject])) {
			if(isAnyNote([image routineCode])) {
				if ([image beam] && [image isFirstNote]) {
					if ([copyList indexOfObject:[image beam]] == NSNotFound) [copyList addObject:[image beam]];
				}
			}
		}
	    enum1 = [copyList objectEnumerator];
		while ((image = [enum1 nextObject])) {
			if ([image routineCode] == BEAM) {
				[[score undoer] saveCopy:image];
				if (whichDirection == BEAMLEFT) [image setBeamExtensionLeft:[image  beamExtensionLeft] + 1];
				else [image setBeamExtensionRight:[image beamExtensionRight] + 1];
			}
		}
		[[score pageView] removeEditRect];
		[editor setRedrawMeasures:imageList];
	}
	[copyList removeAllObjects];
}
/***************************************/
- (IBAction)clearExtendBeam:(id)sender
{
    NSMutableArray *imageList = [self editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
	NSMutableArray *copyList = [[NSMutableArray alloc] initWithCapacity:2];
	id image;
	ScoreView *score = SCORE;
	if (score) {
		[[self undoer] setUndoType:UNDO_CLEAR_EXTEND_BEAM];
		[[score undoer] setNAScore:score];
		while ((image = [enum1 nextObject])) {
			if(isAnyNote([image routineCode])) {
				if ([image beam] && [image isFirstNote]) {
					if ([copyList indexOfObject:[image beam]] == NSNotFound) [copyList addObject:[image beam]];
				}
			}
		}
		enum1 = [copyList objectEnumerator];
		while ((image = [enum1 nextObject])) {
			if ([image routineCode] == BEAM) {
				[[score undoer] saveCopy:image];
				[image setBeamExtensionLeft:0];
				[image setBeamExtensionRight:0];
			}
		}
		[[score pageView] removeEditRect];
		[editor setRedrawMeasures:imageList];
	}
	[copyList removeAllObjects];
}
/***************************************/
- (void)enableTSScore:(BOOL)yesOrNo
{
	NSEnumerator *enum1, *enum2;
	ScoreView *score = SCORE;
	Page *page;
	System *system;
	if (score) {
		if (yesOrNo) {
			[score setAutoCautionaryTimeSig:yesOrNo];
			enum1 = [[score pageList] objectEnumerator];
			while ((page = [enum1 nextObject])) {
				enum2 = [[page systemList] objectEnumerator];
				while ((system = [enum2 nextObject])) {
					[system setHideCautionaryTimeSig:NO];
				}
			}
			[score checkCautionaryTimeSigs];
		}
		else {
			enum1 = [[score pageList] objectEnumerator];
			while ((page = [enum1 nextObject])) {
				enum2 = [[page systemList] objectEnumerator];
				while ((system = [enum2 nextObject])) {
					[system setHideCautionaryTimeSig:YES];
				}
			}
			[score setAutoCautionaryTimeSig:yesOrNo];
		}
	}
}	
/***************************************/
- (void)enableTSSystem:(BOOL)yesOrNo
{
	ScoreView *score = SCORE;
	System *system;
	if (score) {
		system = [score findSystemFromMeasure:[score cMeasure]];
		if (yesOrNo) {
			[system setHideCautionaryTimeSig:NO];
			[score checkCautionaryTimeSigs];
		}
		else {
			[system setHideCautionaryTimeSig:YES];
		}
	}
}	
/***************************************/
- (void)enableKSScore:(BOOL)yesOrNo
{
	NSEnumerator *enum1, *enum2;
	ScoreView *score = SCORE;
	Page *page;
	System *system;
	if (score) {
		if (yesOrNo) {
			[score setAutoCautionaryKeySig:yesOrNo];
			enum1 = [[score pageList] objectEnumerator];
			while ((page = [enum1 nextObject])) {
				enum2 = [[page systemList] objectEnumerator];
				while ((system = [enum2 nextObject])) {
					[system setHideCautionaryKeySig:NO];
				}
			}
			[score checkCautionaryKeySigs];
		}
		else {
			enum1 = [[score pageList] objectEnumerator];
			while ((page = [enum1 nextObject])) {
				enum2 = [[page systemList] objectEnumerator];
				while ((system = [enum2 nextObject])) {
					[system setHideCautionaryKeySig:YES];
				}
			}
			[score setAutoCautionaryKeySig:yesOrNo];
		}
	}
}	
/***************************************/
- (void)enableKSSystem:(BOOL)yesOrNo
{
	ScoreView *score = SCORE;
	System *system;
	if (score) {
		system = [score findSystemFromMeasure:[score cMeasure]];
		if (yesOrNo) {
			[system setHideCautionaryKeySig:NO];
			[score checkCautionaryKeySigs];
		}
		else {
			[system setHideCautionaryKeySig:YES];
		}
	}
}	
/***************************************/
- (IBAction)doCautionaryTS:(id)sender
{
	int operation = (int)[(NSButton *)sender tag];
	switch (operation) {
		case TS_ENABLE_SCORE:
			[self enableTSScore:YES];
			break;
		case TS_DISABLE_SCORE:
			[self enableTSScore:NO];
			break;
		case TS_ENABLE_SYSTEM:
			[self enableTSSystem:YES];
			break;
		case TS_DISABLE_SYSTEM:
			[self enableTSSystem:NO];
			break;
	}
}
/***************************************/
- (IBAction)doCautionaryKS:(id)sender
{
	int operation = (int)[(NSButton *)sender tag];
	switch (operation) {
		case KS_ENABLE_SCORE:
			[self enableKSScore:YES];
			break;
		case KS_DISABLE_SCORE:
			[self enableKSScore:NO];
			break;
		case KS_ENABLE_SYSTEM:
			[self enableKSSystem:YES];
			break;
		case KS_DISABLE_SYSTEM:
			[self enableKSSystem:NO];
			break;
	}
}
/***************************************/
- (IBAction)loadScoreData:(id)sender
{
	ScoreView *score = [self scoreView];
	if (score) {
		[score loadScoreData:sender];
	}
}
/***************************************/
- (IBAction)saveScoreData:(id)sender
{
	ScoreView *score = [self scoreView];
	if (score) {
		[score saveScoreData:sender];
	}
}
/***************************************/
- (IBAction)setBeamFlag:(id)sender
{
	[self setBeamFlagWith:(int)[(NSButton *)sender tag]];
}
/***************************************/
- (void)setBeamFlagWith:(int)direction
{
	NSEnumerator *enum1 = [editList objectEnumerator];
	id note;
	while ((note = [enum1 nextObject])) {
		if (isAnyNote([note routineCode])) {
			if (direction == -1) [note addBeamFlagLeft];
			else [note addBeamFlagRight];
		}
	}
	[[NSApp mainWindow] makeKeyAndOrderFront:self];
	[[SCORE pageView] removeEditRect];
	[editor setRedrawMeasures:editList];
}
/***************************************/
- (IBAction)extendBothFlags:(id)sender
{
	[self setBeamFlag:sender];
	[self extendBeam:sender];
}
/***************************************/
- (IBAction)clearBeamFlag:(id)sender
{
	NSEnumerator *enum1 = [editList objectEnumerator];
	id note;
	while ((note = [enum1 nextObject])) {
		if (isAnyNote([note routineCode])) {
			[note clearBeamFlag];
		}
	}
	[[NSApp mainWindow] makeKeyAndOrderFront:self];
	[[SCORE pageView] removeEditRect];
	[editor setRedrawMeasures:editList];
}
/***************************************/
- (IBAction)addGraphicalBarlines:(id)sender
{
	ScoreView *score = [self scoreView];
	if (score) {
		[score addGraphicalBarlines];
	}
}	
/***************************************/
/*******************************/
- (IBAction)offsetTremEndNote:(id)sender
{
	NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
	int code = (int)[(NSButton *)sender tag];
	int which = (code == 1 || code == 2 ? LEFTRIGHT : UPDOWN) ;
	int direction = (code == 1 || code == 4 ? DOWN : UP);
	NSMutableArray *imagesToAdjust = [NSMutableArray array];
	[SCORE undrawCursor];
	while ((image = [enum1 nextObject])) {
		if (isAnyNote([image routineCode])) {
			if ([image endsTremoloBeam]) {
				if ([imagesToAdjust indexOfObject:image] == NSNotFound) [imagesToAdjust addObject:image];
			}
			else if ([image chord] && [[image chord] endsTremoloBeam]) {
				if ([imagesToAdjust indexOfObject:[image chord]] == NSNotFound) [imagesToAdjust addObject:[image chord]];
			}
		}
	}
	enum1 = [imagesToAdjust objectEnumerator];
	while ((image = [enum1 nextObject])) {
		if (isAnyNote([image routineCode])) {
			
			if (which == LEFTRIGHT) [image alterTremEndX:direction];
			else [image alterTremYOffset2:direction];
		}
	}
	[imagesToAdjust removeAllObjects];
	[[SCORE pageView] removeEditRect];
	[editor setRedrawMeasures:editList];
	[[NSApp mainWindow] makeKeyAndOrderFront:self];
	[SCORE drawCursor];
}
/*******************************/;
- (IBAction)offsetTremStartNote:(id)sender
{
	NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
	int code = (int)[(NSButton *)sender tag];
	int which = (code == 1 || code == 2 ? LEFTRIGHT : UPDOWN) ;
	int direction = (code == 1 || code == 4 ? DOWN : UP);
	NSMutableArray *imagesToAdjust = [NSMutableArray array];
	[SCORE undrawCursor];
	while ((image = [enum1 nextObject])) {
		if (isAnyNote([image routineCode])) {
			if ([image tremoloBeam]) {
				if ([imagesToAdjust indexOfObject:image] == NSNotFound) [imagesToAdjust addObject:image];
			}
			else if ([image chord] && [[image chord] tremoloBeam]) {
				if ([imagesToAdjust indexOfObject:[image chord]] == NSNotFound) [imagesToAdjust addObject:[image chord]];
			}
		}
	}
	enum1 = [imagesToAdjust objectEnumerator];
	while ((image = [enum1 nextObject])) {
		if (which == LEFTRIGHT) [image alterTremStartX:direction];
		else [image alterTremYOffset:direction];
	}
	[imagesToAdjust removeAllObjects];
	[[SCORE pageView] removeEditRect];
	[editor setRedrawMeasures:editList];
	[[NSApp mainWindow] makeKeyAndOrderFront:self];
	[SCORE drawCursor];
}
/*******************************/;
- (void)reloadAllInstrumentTables
{
	id document;
    ScoreWindow *window;
    NSArray *windowArray = [NSApp windows];
    NSEnumerator *enum1 = [windowArray objectEnumerator];
    while ((window = [enum1 nextObject])) {
		if ([window isKindOfClass:[ScoreWindow class]]) {
			document = [window scoreDocument];
			if (document && ([document isKindOfClass:[ScoreView class]])) {
				[document reloadInstrumentTable];
			}
        }
	}
}
/***************************************/
- (void)updateDLSAndAUTracks  // this now adjusts all open scores.
{
	id document;
    ScoreWindow *window;
    NSArray *windowArray = [NSApp windows];
    NSEnumerator *enum1 = [windowArray objectEnumerator];
    while ((window = [enum1 nextObject])) {
		if ([window isKindOfClass:[ScoreWindow class]]) {
			document = [window scoreDocument];
			if (document && ([document isKindOfClass:[ScoreView class]])) {
				[document updateDLSAndAUTracks];
			}
        }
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
- (BOOL)dlsOn 
{ 
	return YES; 
}
/*******************************/
- (BOOL)auOn 
{ 
	return YES; 
}
/****************************************/
- (void)setAllDLSPatches:(int)slider
{
	if ([self scoreView])  [[self scoreView] setAllDLSPatches:slider];
}        
/*******************************/
- (SpatialTimeView *)spatialTimeView { return spatialTimeView; }
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/***************************/
static int controlWasAlreadyClosed = NO;
static int editWasAlreadyClosed = NO;
/***************************/
/***************************/
- (void)collapseInspectors:(BOOL)yesOrNo
{
	BOOL controlState = [controlInspectorView collapseState];	
	if (yesOrNo == YES) controlWasAlreadyClosed = !controlState;
	if (controlState != yesOrNo) {
		if (yesOrNo == NO) {
			if (controlWasAlreadyClosed == YES) [controlInspectorView remoteCollapse:yesOrNo];
		}
		else [controlInspectorView remoteCollapse:yesOrNo];
	}

	BOOL editState = [editInspectorView collapseState];
	if (yesOrNo == YES) editWasAlreadyClosed = !editState;
	if (editState != yesOrNo) {
		if (yesOrNo == NO) {
			if (editWasAlreadyClosed == YES) [editInspectorView remoteCollapse:yesOrNo];
		}
		else [editInspectorView remoteCollapse:yesOrNo];
	}
}	
/***************************/
- (BOOL)shouldPlayConTimbre
{
    return NO;
}

/*******************************/
- (NSFont *)findClosestFont:(NSString *)fontName size:(float)pSize
{
    NSRange range, subRange1, subRange2, subRange3;
    NSFont *theFont = [NSFont fontWithName:fontName size:pSize];
    if (!theFont) {
        range = [fontName rangeOfString:@"Times"];
        if (range.length != 0) {
            subRange1 = [fontName rangeOfString:@"BoldItalic"];
            subRange2 = [fontName rangeOfString:@"Italic"];
            subRange3 = [fontName rangeOfString:@"Bold"];
            if (subRange1.length != 0) {
                theFont = [NSFont fontWithName:@"Times-BoldItalic" size:pSize];
            }
            else if (subRange2.length != 0) {
                theFont = [NSFont fontWithName:@"Times-Italic" size:pSize];
               
            }
            else if (subRange3.length != 0) {
                theFont = [NSFont fontWithName:@"Times-Bold" size:pSize];
                
            }
            else theFont = [NSFont fontWithName:@"Times-Roman" size:pSize];
        }
        if (!theFont) {
            range = [fontName rangeOfString:@"Arial"];
            if (range.length != 0) {
                subRange1 = [fontName rangeOfString:@"BoldItalic"];
                subRange2 = [fontName rangeOfString:@"Italic"];
                subRange3 = [fontName rangeOfString:@"Bold"];
                if (subRange1.length != 0) {
                    theFont = [NSFont fontWithName:@"Arial-BoldItalic" size:pSize];
                }
                else if (subRange2.length != 0) {
                    theFont = [NSFont fontWithName:@"Arial-Italic" size:pSize];
                    
                }
                else if (subRange3.length != 0) {
                    theFont = [NSFont fontWithName:@"Arial-Bold" size:pSize];
                    
                }
                else theFont = [NSFont fontWithName:@"Arial" size:pSize];
            }
        }
        if (!theFont) {
            range = [fontName rangeOfString:@"Helvetica"];
            if (range.length != 0) {
                subRange1 = [fontName rangeOfString:@"BoldOblique"];
                subRange2 = [fontName rangeOfString:@"Oblique"];
                subRange3 = [fontName rangeOfString:@"Bold"];
                if (subRange1.length != 0) {
                    theFont = [NSFont fontWithName:@"Helvetica-BoldOblique" size:pSize];
                }
                else if (subRange2.length != 0) {
                    theFont = [NSFont fontWithName:@"Helvetica-Oblique" size:pSize];
                    
                }
                else if (subRange3.length != 0) {
                    theFont = [NSFont fontWithName:@"Helvetica-Bold" size:pSize];
                    
                }
                else theFont = [NSFont fontWithName:@"Helvetica" size:pSize];
            }
        }
    }
    if (!theFont) theFont = [NSFont fontWithName:@"Helvetica" size:pSize];
    return theFont;
}
/*******************************/
- (BOOL)importFromIPad { return importFromIPad; }
/*******************************/
- (IBAction)showCustomNoteheadPanel:(id)sender
{
	if (!noteHeadPanel) {
		[[NSBundle mainBundle] loadNibNamed:@"CustomNoteHead" owner:self topLevelObjects:nil];
//        if (customNoteHeadObjects) [customNoteHeadObjects retain];
		[noteHeadPanel setFloatingPanel:YES];
       	[controlPanel setFrameAutosaveName:@"CustomNoteHead"];
	}
	[noteHeadPanel orderFront:self];
	[noteHeadView updateFromScore:self];

}
    
/*******************************/
- (void)cleanUp
{
#ifdef DEBUG_NA
    NSLog(@"Controller cleanup\n");
#endif
    [player stopKeyboardPlayer];
    [dlsController aboutToQuit];
    if (restoreList) [restoreList removeAllObjects];

//        if (midiRecorder) {
//            [midiRecorder cleanUp];
//        }
}
/*******************************/
+ (void)restoreWindowWithIdentifier:(NSString *)identifier state:(NSCoder *)state completionHandler:(void (^)(NSWindow *, NSError *))completionHandler
{
    if ([identifier isEqualToString:@"ScoreWindow"]) {
        NSString *path = [state decodeObjectForKey:@"scoreName"];
        NSString *frameStr = [state decodeObjectForKey:@"frameStr"];
        NSUInteger pNum = [state decodeIntegerForKey:@"pNum"];
        NSUInteger mNum = [state decodeIntegerForKey:@"mNum"];
        NSUInteger gStaffNum = [state decodeIntegerForKey:@"gStaffNum"];
        CGFloat beatPos = [state decodeFloatForKey:@"beatPos"];
        BOOL multiPage = [state decodeBoolForKey:@"multiPage"];
        NSDictionary *restoreData = [NSDictionary dictionaryWithObjectsAndKeys:path, @"scoreName", [NSNumber numberWithInteger:pNum], @"pNum",
            frameStr , @"frameStr",
            [NSNumber numberWithInteger:mNum], @"mNum", [NSNumber numberWithInteger:gStaffNum], @"gStaffNum",
            [NSNumber numberWithFloat:beatPos], @"beatPos", [NSNumber numberWithBool:multiPage], @"multiPage", nil];
        [CONTROLLER addRestorePath:restoreData];
    }
    completionHandler(nil, nil);
}
/************************/
- (void)addRestorePath:(NSDictionary *)data
{
    if (!restoreList) restoreList = [[NSMutableArray alloc] initWithCapacity:4];
    [restoreList addObject:data];
}

/************************/
/*******************************/
- (IBAction)sendSelectedNotes:(id)sender
{
    NSMutableString *mess = [[NSMutableString alloc] initWithString:@"/noteData "];
    ScoreView *theScore = SCORE;
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (theScore && [editList count]) {
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode])) {
                [mess appendFormat:@"%d ", [image keyNote]];
            }
        }
        
        [player sendImmediateMessage:mess :theScore];
    }
}
/*******************************/
- (IBAction)transferToStaffAbove:(id)sender
{
    ScoreView *theScore = SCORE;
    id image;
    float beatPos;
    int mNum, staffNum;
    NSMutableArray *cutArray = [[NSMutableArray alloc] initWithCapacity:4];
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (theScore && [editList count]) {
        while ((image = [enum1 nextObject])) {
            if ((isAnyNoteOrRest([image routineCode]) && [[image staffAssoc] staffNum] > 0) ||
                [image routineCode] == SMARTSLUR || [image routineCode] == EXTENDEDSLUR) {
                [cutArray addObject:image];
            }
        }
        [editList removeAllObjects];
        [editList addObjectsFromArray:cutArray];
        NWNote *firstNote = [editor findFirstNote:editList];
        mNum = [firstNote measureNum];
        beatPos = [[[theScore mInfoList] objectAtIndex:mNum] realBeat:[firstNote beatPos]];
        staffNum = [[firstNote staffAssoc] staffNum];
        if (staffNum > 0) staffNum--;
        activity = COPYING;
        [editor doCut];
        activity =PASTING;
        [editor doNAPasteAt:mNum :beatPos :staffNum];
        activity = NULL_ACTIVITY;
    }
}
/*******************************/
- (IBAction)transferToStaffBelow:(id)sender
{
    ScoreView *theScore = SCORE;
    id image;
    float beatPos;
    int mNum, staffNum;
    int maxStaff = [theScore maxVoices] / 3;
    
    NSMutableArray *cutArray = [[NSMutableArray alloc] initWithCapacity:4];
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (theScore && [editList count]) {
        while ((image = [enum1 nextObject])) {
            if ((isAnyNoteOrRest([image routineCode]) && [[image staffAssoc] staffNum] < maxStaff) ||
                [image routineCode] == SMARTSLUR || [image routineCode] == EXTENDEDSLUR) {
                [cutArray addObject:image];
            }
        }
        [editList removeAllObjects];
        [editList addObjectsFromArray:cutArray];
        NWNote *firstNote = [editor findFirstNote:editList];
        mNum = [firstNote measureNum];
        beatPos = [[[theScore mInfoList] objectAtIndex:mNum] realBeat:[firstNote beatPos]];
        staffNum = [[firstNote staffAssoc] staffNum];
        if (staffNum < maxStaff) staffNum++;
        activity = COPYING;
        [editor doCut];
        activity =PASTING;
        [editor doNAPasteAt:mNum :beatPos :staffNum];
        activity = NULL_ACTIVITY;
    }
}
/*******************************/
/*******************************/
#define ZOOM_IN 3021
#define ZOOM_OUT 3022
/*******************************/
- (IBAction)doZoom:(id)sender
{
    ScoreView *theScore = SCORE;
    if (theScore) {
        if ([(NSMenuItem *)sender tag] == ZOOM_IN) [theScore zoom:UP];
        else [theScore zoom:DOWN];
    }
}
/*******************************/
/*******************************/
/*******************************/
/*******************************/
- (void)updateTempoFromScore:(float)tValue :(int)tempoTag
{
    if (tempoTag != currentNoteType) {
        currentNoteType = tempoTag;
        [tempoPopup selectItemAtIndex:tempoTag];
        switch (tempoTag) {
            case TEMPO_HNOTEDOT: tempoMultiplier =  3.0; break;
            case TEMPO_HNOTE:  tempoMultiplier = 2.0; break;
            case TEMPO_QNOTEDOT: tempoMultiplier = 1.5; break;
            case TEMPO_QNOTE: tempoMultiplier = 1.0; break;
            case TEMPO_ENOTEDOT: tempoMultiplier = .75; break;
            case TEMPO_ENOTE: tempoMultiplier = .5; break;
            case TEMPO_SNOTEDOT: tempoMultiplier = .375; break;
            case TEMPO_SNOTE: tempoMultiplier = .25; break;
        }
    }
    [tempoOutlet setFloatValue:tValue];
    [tempoSlider setFloatValue:tempoSliderFromValue((int)tValue)];
    
    [variableNoteTempo setFloatValue:tValue / tempoMultiplier];
}
/*******************************/

- (IBAction)miniNoteSelected:(id)sender
{
    int item = (int)[(NSButton *)sender tag];
    if (item != currentNoteType) {
        float cTempo = [tempoOutlet floatValue];
        currentNoteType = item;
        switch (currentNoteType) {
            case TEMPO_HNOTEDOT: tempoMultiplier =  3.0; break;
            case TEMPO_HNOTE:  tempoMultiplier = 2.0; break;
            case TEMPO_QNOTEDOT: tempoMultiplier = 1.5; break;
            case TEMPO_QNOTE: tempoMultiplier = 1.0; break;
            case TEMPO_ENOTEDOT: tempoMultiplier = .75; break;
            case TEMPO_ENOTE: tempoMultiplier = .5; break;
            case TEMPO_SNOTEDOT: tempoMultiplier = .375; break;
            case TEMPO_SNOTE: tempoMultiplier = .25; break;
        }
        if ([self scoreView]) [[self scoreView] updateTempoNoteTag:currentNoteType];
        [variableNoteTempo setFloatValue:cTempo / tempoMultiplier];
        if ([self midiProc] == PLAYBACK) {
            [player changeScoreTempo:cTempo];
        }
        if (transportController) [transportController passTempo:cTempo];
        [SCORE passScoreTempo:cTempo];
    }
    
    // need to send it to the score as well..
    
}
/*******************************/
- (void)buildTempoPopup
{
    NSMenuItem *mi;
    NSImage *n;
    NSPopUpButtonCell *theMenu = [tempoPopup cell];
    [theMenu setControlSize:NSControlSizeMini];
    [theMenu removeAllItems];
    n = [NSImage imageNamed:@"note0.tif"];
    mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(miniNoteSelected:) keyEquivalent:@""];
    [mi setImage:n];
    [mi setTarget:self];
    [mi setTag:0];
    [mi setEnabled:YES];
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
    currentNoteType = 3;
    tempoMultiplier = 1.0;
}
/*******************************/
- (IBAction)setDocTempo:(id)sender
{
    int sValue;
    float cValue;
    if ([sender isKindOfClass:[NSSlider class]]) {
        sValue = [sender intValue];
        if (sValue > TEMPO_BREAK_3)  cValue = ((sValue - TEMPO_BREAK_3) * TEMPO_MUL_3) + TEMPO_3;
        else if (sValue > TEMPO_BREAK_2) cValue = ((sValue-TEMPO_BREAK_2) * TEMPO_MUL_2) + TEMPO_2;
        else if (sValue > TEMPO_BREAK_1) cValue = ((sValue-TEMPO_BREAK_1) * TEMPO_MUL_1) + TEMPO_1;
        else cValue = (sValue * TEMPO_MUL_0) + TEMPO_0;
        [tempoOutlet setFloatValue:cValue];
    }
    else {
        cValue = [sender floatValue];
        sValue = tempoSliderFromValue((int)cValue);
        [tempoSlider setIntValue:sValue];
    }
    
    if ([self midiProc] == PLAYBACK) {
        [player changeScoreTempo:cValue];
    }
    if (transportController) [transportController passTempo:cValue];
    [SCORE passScoreTempo:cValue];
    
    /********/
    cValue = cValue / tempoMultiplier;	
    [variableNoteTempo setFloatValue:cValue];
    /*******/	
    
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}

// USE CHANGE_TEMPONOTE - to cause the note value to change -- set the tag of the image...

/*******************************/
- (void)changeTempoTo:(float)newTempo
{
    if (playingScore) {
        int noteTag = [playingScore currentTempoNoteButton];
        [self updateTempoFromScore:newTempo :noteTag];
        if (playingScore) [playingScore updateTempo:newTempo]; 
        if (transportController) [transportController passTempo:(float)newTempo];
    }
}
/*******************************/
- (void)updateTempo:(float)newTempo
{
    [tempoOutlet setFloatValue:newTempo];
    [tempoSlider setIntValue:tempoSliderFromValue((int)newTempo)];
    [variableNoteTempo setFloatValue:newTempo / tempoMultiplier];
    if (transportController) [transportController passTempo:newTempo];
}
/*******************************/
- (IBAction)showVelocityPanel:(id)sender
{
    if (!velocityPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"VelocityEditor" owner:self topLevelObjects:nil];
//        if (velocityEditorObjects) [velocityEditorObjects retain];
        
    }
    [velocityPanel orderFront:self];
    [velocityPanel setFloatingPanel:YES];
    [velocityPanel setFrameAutosaveName:@"VelocityPanel"];
}
/*******************************/
// need to set a flag
/*******************************/
static BOOL remotePlay = NO;
    
- (void)playSelectionFromVelocityEditor:(ScoreView *)score :(NSMutableArray *)playList
{
    if (score) {
        remotePlay = YES;
        playingScore = score;
        if ([playingScore toolPlay])
            [[playingScore toolPlay] setState:![[playingScore toolPlay] state]];
        [playButtonOutlet setState:![playButtonOutlet state]];
        [score playSelectedNotes:playList];
    }
}
/*******************************/
- (void)stopPlayingFromVelocityEditor
{
    if (remotePlay) {
        remotePlay = NO;
        if (velocityPanel) {
            [(VelocityView *)[velocityPanel delegate] stopPlaying];
            
        }
        
    }
}
/*******************************/
// the velocity view is set up as the panel's delegate...
/*******************************/
- (void)checkVelocityEditor:(ScoreView *)byeScore
{
    if (velocityPanel) {
        [(VelocityView *)[velocityPanel delegate] scoreLeaving:byeScore];
    }    
}
/*******************************/
- (void)clearEditRect
{
    ScoreView *theScore = SCORE;
    if (theScore) {
        [[theScore pageView] removeEditRect];
        [editor setRedrawMeasures:editList];
    }
}
/*******************************/
- (IBAction)closeFreeGraphic:(id)sender
{
    ScoreView *theScore = SCORE;
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (theScore && [editList count]) {
        while ((image = [enum1 nextObject])) {
            if ([image routineCode] == FREEGRAPHIC) {
                [image setIsClosed:![image isClosed]];
            }
        }
    }
    [[theScore pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/*******************************/
- (IBAction)toggleFreeGraphicFill:(id)sender
{
    ScoreView *theScore = SCORE;
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (theScore && [editList count]) {
        while ((image = [enum1 nextObject])) {
            if ([image routineCode] == FREEGRAPHIC) {
                if ([image fillMethod] == FRAME_ONLY) [image setFillMethod:FRAME_AND_FILL];
                else [image setFillMethod:FRAME_ONLY];
            }       
        }
    }
    [[theScore pageView] removeEditRect];
    [editor setRedrawMeasures:editList];   
}
/*******************************/
/*******************************/
- (IBAction)toggleFreeGraphicStartArrow:(id)sender
{
    ScoreView *theScore = SCORE;
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (theScore && [editList count]) {
        while ((image = [enum1 nextObject])) {
            if ([image routineCode] == FREEGRAPHIC) {
                [image toggleStartArrow];
            }
        }
    }
    [[theScore pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/*******************************/
/*******************************/
- (IBAction)toggleFreeGraphicEndArrow:(id)sender
{
    ScoreView *theScore = SCORE;
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (theScore && [editList count]) {
        while ((image = [enum1 nextObject])) {
            if ([image routineCode] == FREEGRAPHIC) {
                [image toggleEndArrow];
            }
        }
    }
    [[theScore pageView] removeEditRect];
    [editor setRedrawMeasures:editList];   
}
/*******************************/

 - (IBAction)showAntescofoMonitor:(id)sender
{
    if (!antescofoMonitor) {
        [[NSBundle mainBundle] loadNibNamed:@"AntescofoWindow" owner:self topLevelObjects:nil];
//        if (antescofoWindowObjects) [antescofoWindowObjects retain];
    }
    [antescofoMonitor orderFront:self];
    [antescofoMonitor setFloatingPanel:NO];
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
    [antescofoMonitor setRestorable:NO];
#endif
    [antescofoMonitor setFrameAutosaveName:@"AntescofoWindow"];
}
/*******************************/
- (AntescofoView *)antescofoView
{
    if (!antescofoMonitor) {
        [[NSBundle mainBundle] loadNibNamed:@"AntescofoWindow" owner:self topLevelObjects:nil];
 //       if (antescofoWindowObjects) [antescofoWindowObjects retain];
        [antescofoMonitor orderFront:self];
        [antescofoMonitor setFloatingPanel:NO];
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
        [antescofoMonitor setRestorable:NO];
#endif
       
        [antescofoMonitor setFrameAutosaveName:@"AntescofoWindow"];
    }
    return antescofoView;
}
/********************/    
- (IBAction)doConTimbreMenu:(id)sender
{
    [self addCTID:(int)[(NSMenuItem *)sender tag]];
    
}
/********************/
- (void)addCTID:(int)tag
{
    NWImage *image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    [SCORE undrawCursor];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [(NWNote *)image setConTimbreID:tag];
        }
    }
    [SCORE drawCursor];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [[SCORE pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
    
}
/********************/
/********************/
/********************/
/********************/
/********************/
- (IBAction)createPedal:(id)sender
{
    int pType = (int)[pedalTypeOutlet selectedTag];
    [editor editBuildNewPedal :pType];
}
/********************/
- (IBAction)changePedalType:(id)sender
{
    ScoreView *theScore = SCORE;
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (theScore && [editList count]) {
        [[theScore undoer] setUndoType:UNDO_PEDAL_TYPE];
        [[theScore undoer] setNAScore:theScore];
        [[theScore undoer] emptyCopyList];
        while ((image = [enum1 nextObject])) {
            if ([image routineCode] == EXTENDED_PEDAL) {
                [[theScore undoer] saveCopy:image];
                [image setPedalType:(int)[pedalTypeOutlet selectedTag]];
            }
        }
    }
    [[theScore pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/********************/
- (IBAction)removePedalMarkers:(id)sender
{
    ScoreView *theScore = SCORE;
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (theScore && [editList count]) {
        [[theScore undoer] setUndoType:UNDO_PEDAL_MARKERS];
        [[theScore undoer] setNAScore:theScore];
        [[theScore undoer] emptyCopyList];
        while ((image = [enum1 nextObject])) {
            if ([image routineCode] == EXTENDED_PEDAL) {
                [[theScore undoer] saveCopy:image];
                [image removeSelectedMarkers];
            }
        }
    }
    [[theScore pageView] removeEditRect];
    [editor setRedrawMeasures:editList];   
}

/********************/
/********************/
- (IBAction)straightenCresc:(id)sender
{
    ScoreView *theScore = SCORE;
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (theScore && [editList count]) {
        [[theScore undoer] setUndoType:UNDO_STRAIGHTEN_CRESC];
        [[theScore undoer] setNAScore:theScore];
        [[theScore undoer] emptyCopyList];
        while ((image = [enum1 nextObject])) {
            if ([image routineCode] == CRESC) {
                [[theScore undoer] saveCopy:image];
                [image straightenCresc];
            }
        }
    }
    [[theScore pageView] removeEditRect];
    [editor setRedrawMeasures:editList];   
}

/********************/    
/********************/
- (IBAction)showPedalControlPanel:(id)sender
{
    if (!pedalControlPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"PedalControl" owner:self topLevelObjects:nil];
//        if (pedalControlObjects) [pedalControlObjects retain];
    }
    [pedalControlPanel orderFront:self];
}
/********************/
- (IBAction)setPedalOffVelocities:(id)sender
{
    int vel = [pedalVelocityField intValue];
    if (vel < 0 || vel > 127) vel= 0;
    ScoreView *theScore = SCORE;
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (theScore && [editList count]) {
        while ((image = [enum1 nextObject])) {
            if ([image routineCode] == EXTENDED_PEDAL) {
                [image alterPedalVelocitiesTo:vel];
            }
        }
    }
    [[theScore pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
    
}
/********************/
- (IBAction)zeroPedalOffVelocities:(id)sender;
{
    ScoreView *theScore = SCORE;
    id image;
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (theScore && [editList count]) {
        while ((image = [enum1 nextObject])) {
            if ([image routineCode] == EXTENDED_PEDAL) {
                [image alterPedalVelocitiesTo:0];
            }
        }
    }
    [[theScore pageView] removeEditRect];
    [editor setRedrawMeasures:editList];   
    
}
/********************/    
/********************/
- (IBAction)savePerformancePreferences:(id)sender
{
    [[self getPreferences] savePreferences:self];
    [pedalControlPanel orderOut:self];
    
}
/********************/
- (IBAction)closePerformancePreferences:(id)sender
{
    [pedalControlPanel orderOut:self];
}

/********************/
/********************/
- (int)dynamicValue:(int)rCode
{
    switch (rCode) {
        case PPPP: return 20;
        case PPP: return [[volumeMatrix cellAtRow:0 column:0] intValue];
        case PP: return [[volumeMatrix cellAtRow:0 column:1] intValue];
        case PIANO: return [[volumeMatrix cellAtRow:0 column:2] intValue];
        case MP: return [[volumeMatrix cellAtRow:0 column:3] intValue];
        case MF: return [[volumeMatrix cellAtRow:0 column:4] intValue];
        case FORTE: return [[volumeMatrix cellAtRow:0 column:5] intValue];
        case FF: return [[volumeMatrix cellAtRow:0 column:6] intValue];
        case FFF:
        case FFFF: return [[volumeMatrix cellAtRow:0 column:7] intValue];
        default:
            return [[volumeMatrix cellAtRow:0 column:4] intValue];
    }
}
/********************/
- (BOOL)playsDynamics { return [[self interpretDynamicsOutlet] state]; }
- (BOOL)shouldPerformTrill { return [[self performTrillsOutlet] state]; }
- (BOOL)shouldPerformTremolo { return [[self performTremoloOutlet] state]; }
- (BOOL)shouldPerformTremoloBeam { return [[self performTremoloBeamOutlet] state]; }
- (BOOL)shouldPerformGlissando{ return [[self performGlissandoOutlet] state]; }
/********************/
- (NSButton *)interpretDynamicsOutlet
{
    if (!pedalControlPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"PedalControl" owner:self topLevelObjects:nil];
//        if (pedalControlObjects) [pedalControlObjects retain];
    }
    return interpretDynamicsOutlet;
}
/********************/
- (NSButton *)performTrillsOutlet
{
    if (!pedalControlPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"PedalControl" owner:self topLevelObjects:nil];
 //       if (pedalControlObjects) [pedalControlObjects retain];
    }
    return performTrillsOutlet;
}
/********************/
- (NSButton *)performTremoloOutlet
{
    if (!pedalControlPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"PedalControl" owner:self topLevelObjects:nil];
//        if (pedalControlObjects) [pedalControlObjects retain];
    }
    return performTremoloOutlet;
}
/********************/
- (NSButton *)performTremoloBeamOutlet
{
    if (!pedalControlPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"PedalControl" owner:self topLevelObjects:nil];
//        if (pedalControlObjects) [pedalControlObjects retain];
    }
    return performTremoloBeamOutlet;
}
/********************/
- (NSButton *)performGlissandoOutlet
{
    if (!pedalControlPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"PedalControl" owner:self topLevelObjects:nil];
 //       if (pedalControlObjects) [pedalControlObjects retain];
    }
    return performGlissandoOutlet;
}
/********************/
- (NSMatrix *)volumeMatrix
{
    if (!pedalControlPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"PedalControl" owner:self topLevelObjects:nil];
//        if (pedalControlObjects) [pedalControlObjects retain];
    }
    return volumeMatrix;
}
/********************/    
/********************/    
/********************/
- (IBAction)setDurationOfGraphicNotes1:(id)sender
{
    id image;
    ScoreView *theScore = [self scoreView];
    NSEnumerator *enum1 = [editList objectEnumerator];
    [[theScore undoer] setUndoType:CHANGE_RHYTHM];
    [[theScore undoer] emptyCopyList];
    if (theScore && [editList count]) {
        while ((image = [enum1 nextObject])) {
            if (isAnyGraceNote([image routineCode])) {
                [[theScore undoer] saveCopy:image];
                [image setNADuration:[image durationFromGraceNote]];
 				if ([image drawsDuration]) [image calculateDuration];
           }
        }
    }
    [[theScore pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/********************/
- (IBAction)setDurationOfGraphicNotes2:(id)sender
{
    id image;
    ScoreView *theScore = [self scoreView];
    [[theScore undoer] setUndoType:CHANGE_RHYTHM];
    [[theScore undoer] emptyCopyList];
    NSEnumerator *enum1 = [editList objectEnumerator];
    if (theScore && [editList count]) {
        while ((image = [enum1 nextObject])) {
            if (isAnyGraceNote([image routineCode])) {
                [[theScore undoer] saveCopy:image];
                [image setNADuration:0.0625];
				if ([image drawsDuration]) [image calculateDuration];
            }
        }
    }
    [[theScore pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/********************/
- (IBAction)setDurationOfGraphicNotes3:(id)sender
{
    id image;
    ScoreView *theScore = [self scoreView];
    NSEnumerator *enum1 = [editList objectEnumerator];
    [[theScore undoer] setUndoType:CHANGE_RHYTHM];
    [[theScore undoer] emptyCopyList];
    if (theScore && [editList count]) {
        while ((image = [enum1 nextObject])) {
            if (isAnyGraceNote([image routineCode])) {
                [[theScore undoer] saveCopy:image];
                id nextNote = [theScore findNextNoteOrRestAfter:image];
                float dur = 10.0;
                if (nextNote) {
                    dur = [editor calcDurFrom:[image measureNum] :[image beatPos] to:[nextNote measureNum] :[nextNote beatPos] inScore:theScore];
                }
                if (dur > 10.0) dur = 10.0;
                [image setNADuration:dur];
				if ([image drawsDuration]) [image calculateDuration];
            }
        }
    }
    [[theScore pageView] removeEditRect];
    [editor setRedrawMeasures:editList];
}
/********************/
- (IBAction)setDurationOfGraphicNotes4:(id)sender
{
    id image;
    ScoreView *theScore = [self scoreView];
    NSEnumerator *enum1 = [editList objectEnumerator];
    [[theScore undoer] setUndoType:CHANGE_RHYTHM];
    [[theScore undoer] emptyCopyList];
    if (theScore && [editList count]) {
        while ((image = [enum1 nextObject])) {
            if (isAnyGraceNote([image routineCode])) {
                [[theScore undoer] saveCopy:image];
                id nextNote = [self findNextNoteOrRestAfter:image with:editList];
                if (nextNote) {
                    float dur = [editor calcDurFrom:[image measureNum] :[image beatPos] to:[nextNote measureNum] :[nextNote beatPos] inScore:theScore];
                    if (dur > 20.0) dur = 8.0;
                    else if (dur <= 0.0) dur = 1.0;
                    [image setNADuration:dur];
                    if ([image drawsDuration]) [image calculateDuration];
               }
            }
        }
    }
    [[theScore pageView] removeEditRect];
    [editor setRedrawMeasures:editList];   
}
/********************/
- (id)findNextNoteOrRestAfter:image with:(NSMutableArray *)eList
{
    NSEnumerator *enum1 = [eList objectEnumerator];
    id checkImage;
    int mNum = [image measureNum];
    float bPos = [image beatPos];
    while ((checkImage = [enum1 nextObject])) {
        if (image != checkImage) {
            if ([checkImage measureNum] == mNum) {
                if ([checkImage beatPos] > bPos) return checkImage;
            }
            else if ([checkImage measureNum] > mNum) return checkImage;
        }
    }
    return nil;
}
/********************/
/********************/
/********************/
/********************/
- (IBAction)showErrorPanel:(id)sender
{
    if (!errorPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"ErrorCheck" owner:self topLevelObjects:nil];
//        if (errorCheckObjects) [errorCheckObjects retain];
    }
    
    if ([errorPanel isVisible]) {
        [errorPanel orderOut:self];
    }
    else [errorPanel orderFront:self];
}
/********************/
- (IBAction)checkErrors:(NSButton *)sender
{
    ScoreView *theScore = [self scoreView];
    if (theScore) {
        [theScore checkForErrors:errorText :errorComment :[includeEmptyMeasuresOutlet state]];
        
    }
}
/********************/
- (IBAction)saveErrorLog:(NSButton *)sender
{
    NSSavePanel *saveReq = [NSSavePanel savePanel];
    [saveReq setDirectoryURL:[NSURL fileURLWithPath:[[[preferences directoryOutlet] stringValue] stringByStandardizingPath]]];
    [saveReq setTitle:@"Save Error Log"];
    [saveReq setAllowedFileTypes:[NSArray arrayWithObjects:@"rtf", nil]];
    [saveReq setAccessoryView:nil];
    NSInteger result = [saveReq runModal];
    if (result == NSModalResponseOK) {
        if ([self canWriteToPath:[[saveReq URL] path]]) {
            [[errorText RTFFromRange: NSMakeRange(0, [[errorText string] length])] writeToURL:[saveReq URL] atomically:YES];
        }
    } 				
}	
/********************/
- (IBAction)showCypherPanel:(id)sender
{
    if (!cypherPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"CypherPanel" owner:self topLevelObjects:nil];
//        if (cypherPanelObjects) [cypherPanelObjects retain];
        [cypherPanel setFrameAutosaveName:@"CypherPanel"];
    }
    if ([cypherPanel isVisible]) [cypherPanel orderOut:self];
    else [cypherPanel makeKeyAndOrderFront:self];
    
}
/********************/
- (CypherView *)cypherView { return cypherView; }
- (NSPanel *)cypherPanel { return cypherPanel; }
/********************/
- (void)passToCypherView:(int)mNum :(float) bPos
{
    if (cypherView) {
        [cypherView passCursorPosition:mNum :bPos];
    }
}
/*******************************/
/***************************/
/***************************/
/***************************/
- (IBAction)showAncientChinesePanel:(id)sender
{
    if (!ancientChinesePanel) {
        [[NSBundle mainBundle] loadNibNamed:@"AncientChinese" owner:self topLevelObjects:nil];
//        if (ancientChineseObjects) [ancientChineseObjects retain];
        [ancientChinesePanel setFrameAutosaveName:@"AncientChinesePanel"];
    }
    if ([ancientChinesePanel isVisible]) [ancientChinesePanel orderOut:self];
    else [ancientChinesePanel makeKeyAndOrderFront:self];
    
}
/********************/
- (AncientView *)ancientView { return ancientView; }
- (NSPanel *)ancientChinesePanel { return ancientChinesePanel; }
/********************/
- (void)passToAncientView:(int)mNum :(float) bPos
{
    if (ancientView) {
        [ancientView passCursorPosition:mNum :bPos];
    }
}
/*******************************/
/***************************/
/***************************/
/***************************/
/***************************/
/***************************/
- (IBAction)newQuickDocument:(id)sender
{
    ScoreView *score = [self scoreView];
    [[[self quickScoreController] quickScorePanel] makeKeyAndOrderFront:self];
    if (score) [[self quickScoreController] loadFromScore:score];
    else [[self quickScoreController] clearData];
}
/***************************/
- (NSWindow *)quickScorePanel
{
    return 	[[self quickScoreController] quickScorePanel];
}
/***************************/
- (QuickScoreController *)quickScoreController
{
    if (quickScoreController == nil) {
        quickScoreController = [[QuickScoreController alloc] init];
    }
    return quickScoreController;
}
/***************************/
// converts from the staff type to the index in the staff line slider...

- (int)convertStaff:(int)fromStaffType
{
    switch (fromStaffType) {
        case SIX_LINE_STAFF: return 0;
        case STAFF: return 1;
        case FOUR_LINE_STAFF: return 2;
        case THREE_LINE_STAFF: return 3;
        case TWO_LINE_STAFF: return 4;
        case ONE_LINE_STAFF: return 5;
        case NO_LINE_STAFF: return 6;
        case ONE_SIX_STAFF: return 7;
        case ONE_FIVE_STAFF: return 8;
        case ONE_FOUR_STAFF: return 9;
        case TWO_FOUR_STAFF: return 10;
        case ONE_THREE_FIVE_STAFF: return 11;
        case ONE_TWO_FIVE_STAFF: return 12;
        case ONE_FOUR_FIVE_STAFF: return 13;
        case ONE_TWO_THREE_FIVE_STAFF: return 14;
        case ONE_TWO_FOUR_FIVE_STAFF: return 15;
        case ONE_THREE_FOUR_FIVE_STAFF: return 16;
        case ONE_THREE_FIVE_SEVEN_STAFF: return 17;
        case SOUND_STAFF: return 18;
        case CUSTOM_STAFF_TYPE1: return 19;
        case CUSTOM_STAFF_TYPE2: return 20;
        case CUSTOM_STAFF_TYPE3: return 21;
        case CUSTOM_STAFF_TYPE4: return 22;
        case CYPHER_STAFF: return 23;
        case ANCIENT_STAFF: return 24;
    }
    return STAFF;
}
/***************************/
- (void)createNewScoreUsing:(QuickScoreController *)qsc
{
    if ([[qsc ensemble] count]) {
        [setupControl buildSetupFrom:qsc];
        ScoreView *score = [self scoreView];
        BOOL isTransposed = [qsc isTransposed];
        [score setupTracksUsing:[qsc ensemble] :isTransposed];
        
        int key = [qsc keySig];
        BOOL shouldRecalcTS = NO;
        int sCounter = 0;
        int newKey = 0;
        InstrumentController *ic;
        NSEnumerator *enum1 = [[qsc ensemble] objectEnumerator];
        while ((ic = [enum1 nextObject])) {
            InstrumentData *instr = [ic data];
            int staffType = [instr staffType];
            if (staffType != STAFF) {
                [formatter doChangeStaff:[self convertStaff:staffType] :sCounter + 1 :ALL_STAVES :NO :NO];
                if ([instr numStaves] > 1) {
                    [formatter doChangeStaff:[self convertStaff:staffType] :sCounter + 2 :ALL_STAVES :NO :NO];
                }
                if ([instr numStaves] > 2) {
                    [formatter doChangeStaff:[self convertStaff:staffType] :sCounter + 3 :ALL_STAVES :NO :NO];
                }
            }
            if (isTransposed) {
                int cTrans = [instr transposition];
                if (cTrans != 0 && cTrans != 12 && cTrans != 24 && cTrans != -12 && cTrans != -24) {
                    shouldRecalcTS = YES;
                    int remTrans = (cTrans + 36) % 12;
                    if (remTrans == 10) newKey = key + 2;
                    else if (remTrans == 9) newKey = key - 3;
                    else if (remTrans == 7) newKey = key - 1;
                    else if (remTrans == 5) newKey = key + 1;
                    else if (remTrans == 2) newKey = key - 2;
                    else if (remTrans == 3) newKey = key + 3;
                    if (newKey > 7) newKey -=12;
                    if (newKey < -7) newKey += 12;
                    [formatter transpositionKeySig :newKey :sCounter inScore:score];
                    
                    if (instr.numStaves == 2) [formatter transpositionKeySig :newKey :sCounter+1 inScore:score];
                    
                }
            }
            sCounter += instr.numStaves;
        }
        [self hideTS:0 :score];
        [self showTS:0 :score];
        [formatter formatAllPagesInScore:score];
        NSString *title = [[qsc titleOutlet] stringValue];
        NSString *composer = [[qsc composerOutlet] stringValue];
        
        if (![title isEqualToString:@""]) {
            NSFont *titleFont = [NSFont fontWithName:@"Arial" size:24.0];
            float width = [self widthOfString:titleFont :title];
            NSRect pRect = [score docRect];
            NSPoint loc = NSMakePoint(NSMidX(pRect) - (width / 2), NSMaxY(pRect) - 24.0);
            NWText *newText = [chooser createTextWith:loc inView:[[score pageViewList] objectAtIndex:0]];
            [newText setFont:titleFont];
            [[newText text] setString:title];
            [newText setAlignment:NSTextAlignmentCenter];
            [newText sizeToFit];
            [newText adjustRect];
        }
        if (![composer isEqualToString:@""]) {
            NWStaff *staff = [score topStaffOnPage:0];
            NSFont *composerFont = [NSFont fontWithName:@"Arial" size:14.0];
            float width = [self widthOfString:composerFont :composer];
            NSPoint loc = NSMakePoint([staff x2] - width, [staff top] + 24.0);
            NWText *newText = [chooser createTextWith:loc inView:[[score pageViewList] objectAtIndex:0]];
            [newText setAlignment:NSTextAlignmentRight];
            [newText setFont:composerFont];
            [[newText text] setString:composer];
            [newText sizeToFit];
            [newText adjustRect];
            NSString *c = @"\U000000A9";
            NSCalendar *gregorian = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
            NSDateComponents *dateComponents = [gregorian components:(NSCalendarUnitYear) fromDate:[NSDate date]];
            NSString* s = [NSString stringWithFormat:@"%ld", [dateComponents year]];
            NSString *newString = [NSString stringWithFormat:@"%@ %@, %@", c, s, composer];
            NSFont *copyrightFont = [NSFont fontWithName:@"Arial" size:10.0];
            width = [self widthOfString:copyrightFont :newString];
            loc = NSMakePoint([staff x2] - width, 24.0);
            newText = [chooser createTextWith:loc inView:[[score pageViewList] objectAtIndex:0]];
            [newText setAlignment:NSTextAlignmentRight];
            [newText setFont:copyrightFont];
            [[newText text] setString:newString];
            [newText sizeToFit];
            [newText adjustRect];
        }
        [score removeTextFromView];
        QuickScoreController *newQSC = [qsc copy];
        [score copyQuickScoreData:newQSC];
        
    }
    quickScoreController = nil;
}
/**************************************/
- (ScoreView *)findScoreWithName:(NSString *)name :(int)numStaves
{
    ScoreWindow *window;
    id document;
    NSArray *windowArray = [NSApp windows];
    NSEnumerator *enum1 = [windowArray objectEnumerator];
     while ((window = [enum1 nextObject])) {
        if ([window isKindOfClass:[ScoreWindow class]]) {
            document = [window scoreDocument];
            if (document && ([document isKindOfClass:[ScoreView class]])) {
                NSString *scoreTitle = [document scoreTitle];
                if ([scoreTitle isEqualToString:name]) {
                     return document;
                }
            }
        }
    }
    // SECOND TEST is to look in the OM directory for the file...
    NSString *defaultDir = [[self getPreferences] omDirectory];
    NSString *newName = [name stringByAppendingPathExtension:@"na"];
//    NSDirectoryEnumerator* enumerator = [[NSFileManager defaultManager] enumeratorAtPath:defaultDir];
    NSArray *files = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:defaultDir error:nil];
    for (NSString *file in files) {
        // check if it's a directory
        BOOL isDirectory = NO;
        NSString* fullPath = [defaultDir stringByAppendingPathComponent:file];
        [[NSFileManager defaultManager] fileExistsAtPath:fullPath
                                             isDirectory: &isDirectory];
        if (!isDirectory)
        {
            NSString *compare = [fullPath lastPathComponent];
            if ([compare isEqualToString:newName]) {
                scoreFilePath = fullPath;
                BOOL success = [self doOpenFile:scoreFilePath];
                if (success) {
                    hasOpenedFiles = YES;
                    return SCORE;
                }
            }
        }
    }
    //3rd - create a new score with the name...
    NSString *savePath = [defaultDir stringByAppendingPathComponent:newName];
    ScoreView *theScore = [self createDocumentAndSave:savePath :numStaves];
    return theScore;
}
/**************************************/
- (IBAction)sendToOM:(id)sender
{
   ScoreView *score = SCORE;
   if (score) [self sendOMFromScore:score];
}
/**************************************/
- (void)sendOMFromScore:(ScoreView *)score
{
    activity = SAVING_FILE;
    if (SCORE) {
        gString = [NSMutableString stringWithCapacity:4096];
        NSString *title = [score scoreTitle];
        [converter convertToOM:gString withScore:score];
        [[player netConnector] sendOMScore:title :gString :score];
    }
    activity = NULL_ACTIVITY;
}
/**************************************/
- (NSString *)chooseOMDirectory:(NSString *)omPath
{
    NSString *dir;
     NSOpenPanel *openReq = [NSOpenPanel openPanel];
    [openReq setDirectoryURL:[self currentDirectory]];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setDirectoryURL:[NSURL fileURLWithPath:omPath]];
    [openReq setCanChooseDirectories:YES];
    [openReq setCanCreateDirectories:YES];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
        dir = [[[openReq URLs] objectAtIndex:0] path];
        return dir;
    }
    return nil;
}
/**************************************/
- (id) pitchBendRangeOutlet
{
    [self loadMidiSetupPanel];
    return pitchBendRangeOutlet;
}
/**************************************/
- (id) allowPitchBendOutlet {
    [self loadMidiSetupPanel];
    return allowPitchBendOutlet;
}
/**************************************/
- (IBAction)doQuarterSharpNatural:(id)sender
{
    NSInteger tag = [(NSButton *)sender tag];
    if (tag == 1) [editor editAddAccidental:NATQ_UP];
    else if (tag == -1) [editor editAddAccidental:NATQ_DOWN];
}
/**************************************/

- (BOOL)shouldAlignDynamics
    { return [[self getPreferences] shouldAlignDynamics]; }

- (int)dynamicSteps
    { return [[self getPreferences] dynamicSteps];  }

- (Drawer *) drawer { return drawer; }

/***************************/
- (IBAction)recorderPanel:(id)sender
{
    if (newMidiRecorder == nil) {        
        newMidiRecorder = [[MidiRecorderPanel alloc] init];
        [[newMidiRecorder window] setFrameAutosaveName:@"MidiRecorderPanel"];
        newMidiRecorder.controller = self;
    }
    if ([[newMidiRecorder window] isVisible]) {
        [[newMidiRecorder window] orderOut:self];
        [[tbpAll cellWithTag:RECORDER_PANEL] setIntValue:0];
    }
    else {
        [newMidiRecorder showWindow:self];
        [[tbpAll cellWithTag:RECORDER_PANEL] setIntValue:1];
    }
}
/*
        [[NSBundle mainBundle] loadNibNamed:@"MidiRecorder" owner:self topLevelObjects:nil];
        [midiRecorder initialize];
        [midiRecorder setController:self];
        [[midiRecorder window] setFrameAutosaveName:@"MidiRecorderPanel"];
        [[midiRecorder window] setDelegate:self];
    }
    if ([[midiRecorder window] isVisible]) {
        [[midiRecorder window] orderOut:self];
        [[tbpAll cellWithTag:MIDI_PANEL] setIntValue:0];
    }
    else {
        [[midiRecorder window] orderFront:self];
        [[tbpAll cellWithTag:MIDI_PANEL] setIntValue:1];
    }
 
}
*/

- (MidiRecorderPanel *)midiRecorder { return newMidiRecorder; }

- (BOOL)shouldMoveToGraphicNotes { return [preferences shouldMoveToGraphicNotes]; }


- (IBAction)doTuning:(id)sender
{
    if ([sender isKindOfClass:[NSSlider class]]) {
        [tuningTextField setIntValue:[sender intValue]];
    }
    else {
        [tuningSlider setIntValue:[sender intValue]];
    }
}

- (IBAction)setTuning:(id)sender
{
    int cents = [tuningTextField intValue];
    [editor editSetTuning:cents];

}

- (IBAction)clearTuning:(id)sender
{
    [editor editClearTuning];
}

- (IBAction)loadNextTuning:(id)sender
{
    NWNote *note;
    if (SCOREVIEW) {
        NSEnumerator *enum1 = [editList objectEnumerator];
        while ((note = [enum1 nextObject])) {
            if (isAnyNoteOrRest([note routineCode])) {
                [tuningNextNoteOutlet setIntValue:[note tuningValue]];
                break;
            }
        }
    }
}

- (IBAction)showPartCleanup:(id)sender
{
    if (!partCleanupPanel) {
        [[NSBundle mainBundle] loadNibNamed:@"PartCleanup" owner:self topLevelObjects:nil];
        [partCleanupPanel setFrameAutosaveName:@"PartCleanup"];
    }
    if ([partCleanupPanel isVisible]) [partCleanupPanel orderOut:self];
    else [partCleanupPanel makeKeyAndOrderFront:self];
}

- (IBAction)removeOtherVoices:(id)sender
{
    NSInteger whichVoice = [whichVoicePopup selectedTag];
     [editor editCleanupPart:whichVoice];
    
    
    
    
}

- (IBAction)removeVoice2:(id)sender
{
    ScoreView *score = SCORE;
    if (score) {
        [score clearEditList];
        NSMutableArray *eList = [CONTROLLER editList];
        NSMutableArray *voices = [score voices] ;
        for (NSMutableArray *voiceList in voices) {
            for (Measure *m in voiceList) {
                for (NWImage *image in [m noteList]) {
                    if (isAnyNote([image routineCode])) {
                        if ([image voiceNum] % 3 == 1) {
                            [eList addObject:image];
                        }
                     }
                }
            }
        }
        if ([eList count]) {
            [editor doCut];
        }
    }

}

- (IBAction)removeVoice3:(id)sender
{
    ScoreView *score = SCORE;
    if (score) {
        [score clearEditList];
        NSMutableArray *eList = [CONTROLLER editList];
        NSMutableArray *voices = [score voices] ;
        for (NSMutableArray *voiceList in voices) {
            for (Measure *m in voiceList) {
                for (NWImage *image in [m noteList]) {
                    if (isAnyNote([image routineCode])) {
                        if ([image voiceNum] % 3 == 2) {
                            [eList addObject:image];
                        }
                     }
                }
            }
        }
        if ([eList count]) {
            [editor doCut];
        }
    }
}

- (IBAction)convertToVoice1:(id)sender
{
    if ([SCOREVIEW isKindOfClass:[ScoreView class]]) {
        [[SCOREVIEW pageView] removeEditRect];
        [editor collectAllImagesBeginning:0 :-1.0];
        int vNum;
        int vPerStaff = [SCORE voicesPerStaff];
        NWImage *image;
        NSEnumerator *enum1 = [editList objectEnumerator];
        [editor setEraseRect:editList inScore:SCORE];
        [UNDOER setUndoType:SWITCH_VOICE];
        [UNDOER saveList:editList];
        while ((image = [enum1 nextObject])) {
            vNum = (([image voiceNum] / vPerStaff) * vPerStaff);
            if (!isTextOrLyric([image routineCode])) {
                if (vNum != [image voiceNum]) {
                    [UNDOER saveCopy:image];
                    [editor doSwitchTo:vNum :0 with:image inScore:SCORE];
                }
            }
        }
        [[SCORE pageView] removeEditRect];
        [editor setRedrawMeasures:editList];
    }
}


@end

