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
#import "localStrings.h"
#import "Preferences.h"
#import "SlurView.h"
#import "Drawer.h"

/* the settings for the control and edit windows work as follows:
 int indicates which menu items are included (checked)
 int indicates whether each menu item is shown or hidden
 */
#define DEF_CONTROL_VIEWS 31
#define DEF_CONTROL_VIS 18
#define DEF_EDIT_VIEWS 11
#define DEF_EDIT_VIS 11
#define NUM_PRESETS 5

extern int defaultFont;
int measurementUnit = NSInchUnit;	// INCH CM PTS PICA
int openWindows = 262144;			// SET TO SHOW TOOLBAR
int defaultPaperSize = 0;
int flagType = 0;			// THIS IS NOW A GLOBAL VARIABLE
int midiMatrixSetting = 0;
int quicktimeBank = 0;
int controlPanelViews = DEF_CONTROL_VIEWS;
int controlPanelVisible = DEF_CONTROL_VIS;
int editPanelViews = DEF_EDIT_VIEWS;
int editPanelVisible = DEF_EDIT_VIS;

static int synthBuffer[COMPONENT_DATA_LONGS] = { 0x61756d75, 0x646c7320, 0x6170706c, 0x10000000, 0x0001003b};
static int effectsBuffer[COMPONENT_DATA_LONGS] = {0x61756678, 0x6d726576, 0x6170706c, 0x10000000, 0x0001005a};
static int effects1Buffer[COMPONENT_DATA_LONGS] = {0x61756678, 0x6d726576, 0x6170706c, 0x10000000, 0x00010047};
static int synthBuffer2[COMPONENT_DATA_LONGS] = { 0x61756d75, 0x646c7320, 0x6170706c, 0x10000000, 0x0001003b};
static int synthBuffer3[COMPONENT_DATA_LONGS] = { 0x61756d75, 0x646c7320, 0x6170706c, 0x10000000, 0x0001003b};
static int synthBuffer4[COMPONENT_DATA_LONGS] = { 0x61756d75, 0x646c7320, 0x6170706c, 0x10000000, 0x0001003b};
static int synthBuffer5[COMPONENT_DATA_LONGS] = { 0x61756d75, 0x646c7320, 0x6170706c, 0x10000000, 0x0001003b};
static int synthBuffer6[COMPONENT_DATA_LONGS] = { 0x61756d75, 0x646c7320, 0x6170706c, 0x10000000, 0x0001003b};


static int musicPresets[NUM_PRESETS] = {DEF_CONTROL_VIEWS,DEF_CONTROL_VIEWS,DEF_CONTROL_VIEWS,DEF_CONTROL_VIEWS,DEF_CONTROL_VIEWS};
static int structurePresets[NUM_PRESETS] = {DEF_EDIT_VIEWS,DEF_EDIT_VIEWS,DEF_EDIT_VIEWS,DEF_EDIT_VIEWS,DEF_EDIT_VIEWS};
static int netSocketsOpen = 0;
static BOOL activityMonitor = NO;
static int followMethod = 0;
static int externalReverb = NO;
static int networkInputProtocol = 0;
static int networkOutputProtocol = 0;
MNStructure prefMN = {1, 5, 0, 1, 0, 3, 0, 0};
static int midiRecorderTuplets = 0;
static BOOL sendBeatData = NO;

/*********************************/
/*******************************/
/*******************************/
static NSDictionary *defaultValues(void) {
    static NSDictionary *dict = nil;
    if (!dict) {
        dict = [[NSDictionary alloc] initWithObjectsAndKeys:
                @"LucidaGrande", DefaultTextFont,
                @"Helvetica", StaffFont,
                @"Helvetica", LyricFont,
                @"Helvetica-Bold", PageNumberFont,
                @"Helvetica-Oblique", MeasureNumberFont,
                [NSNumber numberWithFloat:13.0], TextFontSize,
                [NSNumber numberWithFloat:12.0], StaffFontSize,
                [NSNumber numberWithFloat:11.0], LyricFontSize,
                [NSNumber numberWithFloat:18.0], PageNumberSize,
                [NSNumber numberWithFloat:10.0], MeasureNumberSize,
                [NSNumber numberWithFloat:0.4], Compression,
                [NSNumber numberWithInteger:16], ClickChannel,
                [NSNumber numberWithInt:1], MidiInputChannel,
                [NSNumber numberWithInt:3], SoundMethod,
                [NSNumber numberWithInt:0], MidiPort,
                [NSNumber numberWithBool:YES], AutoBeam,
                [NSNumber numberWithBool:YES], AutoFormat,
                [NSNumber numberWithBool:YES], ShowButtons,
                [NSNumber numberWithInt:1], DefaultFont,
                [NSNumber numberWithInt:0], LabelJustify,
                [NSNumber numberWithFloat:0.6], FirstBeatPos,
                [NSNumber numberWithBool:YES], FormatLyrics,
                [NSNumber numberWithBool:YES], FormatNotes,
                [NSNumber numberWithInt:2], BeamThickness,
                [NSNumber numberWithInt:2], BeamSpacing,
                [NSNumber numberWithInt:2], SlurThickness,
                [NSNumber numberWithInt:0], Timbre,
                [NSNumber numberWithBool:YES], JumpToVA,
                @"~/Documents", Directory,
                [NSNumber numberWithBool:NO], LyricButtonOn,
                [NSNumber numberWithBool:YES], PlaybackScroll,
                [NSNumber numberWithBool:YES], FormatGraphicNotes,
                [NSNumber numberWithInt:1], BreveType,
                [NSNumber numberWithBool:NO], UsesFicta,
                [NSNumber numberWithBool:NO], UsesMensur,
                [NSNumber numberWithBool:NO], DrawConductor,
                [NSNumber numberWithInt:0], RegCode,
                [NSNumber numberWithInt:31], SubviewCode,
                [NSNumber numberWithInt:2], DotPosition,
                [NSNumber numberWithFloat:80.0], CustomViewSize,
                [NSNumber numberWithInt:2], CrescWidth,
                [NSNumber numberWithFloat:0.5588], SelectionRed,
                [NSNumber numberWithFloat:0.0], SelectionGreen,
                [NSNumber numberWithFloat:0.7828], SelectionBlue,
                [NSNumber numberWithInt:2], StaffThickness,
                [NSNumber numberWithBool:YES], EditLyrics,
                [NSNumber numberWithBool:NO], FullPathName,
                [NSNumber numberWithInt:NSInchUnit], MeasurementUnit,
                [NSNumber numberWithBool:NO], AntialiasingOn,
                [NSNumber numberWithFloat:1.0], BackgroundRed,
                [NSNumber numberWithFloat:1.0], BackgroundGreen,
                [NSNumber numberWithFloat:1.0], BackgroundBlue,
                [NSNumber numberWithInt:262144], OpenWindows,
                [NSNumber numberWithBool:YES], UseQuickKeys,
                [NSNumber numberWithInt:0], PaperSize,
                [NSNumber numberWithInt:0], FlagType,
                [NSNumber numberWithBool:YES], MidiInputOn,
                [NSNumber numberWithInt:0], MidiMatrixSetting,
                [NSNumber numberWithInt:1], QuicktimeDefault,
                [NSNumber numberWithInt:3], FlashType,
                @"/Applications/NoteAbilityPro.app/Contents/Resources/default.nl", LibraryPath,
                @"/Applications/NoteAbilityPro.app/Contents/Resources/default.nsd", DictionaryPath,
                [NSNumber numberWithInt:1], MNWhich,
                [NSNumber numberWithInt:5], MNEvery,
                [NSNumber numberWithInt:1], MNLocation,
                [NSNumber numberWithInt:0], MNBarline,
                [NSNumber numberWithInt:0], MNStyle,
                [NSNumber numberWithInt:3], MNDistance,
                [NSNumber numberWithInt:0], MNHorOff,
				[NSNumber numberWithInt:0], MNType,
                [NSNumber numberWithFloat:1.0], LineWidth,
                [NSNumber numberWithInt:3], StemLength,
                [NSNumber numberWithFloat:12.0], TablatureSize,
                @"Helvetica-Bold", TablatureFont,
                [NSNumber numberWithInt:0], QuicktimeBank,
                [NSNumber numberWithInt:1], MidiPort01,
                [NSNumber numberWithInt:2], MidiPort02,
                [NSNumber numberWithInt:0], MidiPort03,
                [NSNumber numberWithInt:0], MidiPort04,
                [NSNumber numberWithInt:0], MidiPort05,
                [NSNumber numberWithInt:0], MidiPort06,
                [NSNumber numberWithInt:0], MidiPort07,
                [NSNumber numberWithInt:0], MidiPort08,
                [NSNumber numberWithInt:0], MidiPort09,
                [NSNumber numberWithInt:0], MidiPort10,
                [NSNumber numberWithInt:0], MidiPort11,
                [NSNumber numberWithInt:0], MidiPort12,
                [NSNumber numberWithInt:0], MidiPort13,
                [NSNumber numberWithInt:0], MidiPort14,
                [NSNumber numberWithInt:0], MidiPort15,
                [NSNumber numberWithInt:0], MidiPort16,
                [NSNumber numberWithBool:NO], MultiPageDisplay,
                [NSNumber numberWithBool:YES], MidiInBackground,
                [NSNumber numberWithBool:NO], MidiMono,
                [NSNumber numberWithBool:NO], PrintPatch,
				[NSNumber numberWithBool:NO], PrintPedal,
                [NSNumber numberWithInt:0], TieType,
                [NSNumber numberWithInt:0], SlurType,
                [NSNumber numberWithInt:110], Artic0Vel,
                [NSNumber numberWithInt:0], Artic1Vel,
                [NSNumber numberWithInt:0], Artic2Vel,
                [NSNumber numberWithInt:120], Artic3Vel,
                [NSNumber numberWithInt:120], Artic4Vel,
                [NSNumber numberWithInt:0], Artic5Vel,
                [NSNumber numberWithInt:110], Artic6Vel,
                [NSNumber numberWithInt:0], Artic7Vel,
                [NSNumber numberWithInt:110], Artic8Vel,
                [NSNumber numberWithInt:110], Artic9Vel,
                [NSNumber numberWithInt:0], Artic10Vel,
                [NSNumber numberWithInt:0], Artic11Vel,
                [NSNumber numberWithInt:0], Artic12Vel,
                [NSNumber numberWithInt:120], Artic13Vel,
				
                [NSNumber numberWithInt:30], NewArtic0Vel,
                [NSNumber numberWithInt:0], NewArtic1Vel,
                [NSNumber numberWithInt:0], NewArtic2Vel,
                [NSNumber numberWithInt:35], NewArtic3Vel,
                [NSNumber numberWithInt:35], NewArtic4Vel,
                [NSNumber numberWithInt:0], NewArtic5Vel,
                [NSNumber numberWithInt:30], NewArtic6Vel,
                [NSNumber numberWithInt:0], NewArtic7Vel,
                [NSNumber numberWithInt:30], NewArtic8Vel,
                [NSNumber numberWithInt:30], NewArtic9Vel,
                [NSNumber numberWithInt:0], NewArtic10Vel,
                [NSNumber numberWithInt:0], NewArtic11Vel,
                [NSNumber numberWithInt:0], NewArtic12Vel,
                [NSNumber numberWithInt:35], NewArtic13Vel,
				
                [NSNumber numberWithInt:75], Artic0Dur,
                [NSNumber numberWithInt:50], Artic1Dur,
                [NSNumber numberWithInt:100], Artic2Dur,
                [NSNumber numberWithInt:75], Artic3Dur,
                [NSNumber numberWithInt:75], Artic4Dur,
                [NSNumber numberWithInt:110], Artic5Dur,
                [NSNumber numberWithInt:110], Artic6Dur,
                [NSNumber numberWithInt:75], Artic7Dur,
                [NSNumber numberWithInt:75], Artic8Dur,
                [NSNumber numberWithInt:100], Artic9Dur,
                [NSNumber numberWithInt:85], Artic10Dur,
                [NSNumber numberWithInt:85], Artic11Dur,
                [NSNumber numberWithInt:110], Artic12Dur,
                [NSNumber numberWithInt:110], Artic13Dur,
                [NSNumber numberWithInt:6], DashDash,
                [NSNumber numberWithInt:4], DashGap,
                [NSNumber numberWithInt:0], AccRule,
				[NSNumber numberWithInt:0], TieRule,
                [NSNumber numberWithInt:2], CrescLineThickness,
			    [NSNumber numberWithBool:NO], UseShiftForButtons,
				[NSNumber numberWithInt:0], BraceMethod,
				[NSNumber numberWithInt:1], SlurMethod,
				[NSNumber numberWithInt:0], TieLocation,
				[NSNumber numberWithBool:YES], ShouldPlayMax,
				[NSNumber numberWithInt:1], @"AUPresetDomain",
				[NSData dataWithBytes:synthBuffer length:COMPONENT_DATA_SIZE],  @"SynthComponent",
				[NSData dataWithBytes:effectsBuffer length:COMPONENT_DATA_SIZE],  @"EffectComponent",
				[NSData dataWithBytes:effects1Buffer length:COMPONENT_DATA_SIZE],  @"Effect1Component",
				[NSNumber numberWithInt:0], BarlineType,
				[NSNumber numberWithInt:DEF_CONTROL_VIEWS], ControlPanelViews,
			    [NSNumber numberWithInt:DEF_CONTROL_VIS], ControlPanelVisible,
				[NSNumber numberWithInt:DEF_EDIT_VIEWS], EditPanelViews,
				[NSNumber numberWithInt:DEF_EDIT_VIS], EditPanelVisible,
				[NSNumber numberWithInt:3], ReverbType,
				[NSNumber numberWithInt:50], ReverbMix,
				[NSNumber numberWithFloat:16000.0], FilterCutoff,
				[NSNumber numberWithInt:2], DefaultSoundType,
				[NSNumber numberWithFloat:0.8], SlurCurve,
				[NSNumber numberWithInt:3], AutoSaveInterval,
			    [NSNumber numberWithBool:YES], AutoSaveEnabled,
				[NSNumber numberWithInt:31], MusicPreset1,
			    [NSNumber numberWithInt:7], MusicPreset2,
				[NSNumber numberWithInt:15], MusicPreset3,
				[NSNumber numberWithInt:27], MusicPreset4,
				[NSNumber numberWithInt:504], MusicPreset5,
				[NSNumber numberWithInt:11], StructurePreset1,
				[NSNumber numberWithInt:7], StructurePreset2,
				[NSNumber numberWithInt:15], StructurePreset3,
				[NSNumber numberWithInt:27], StructurePreset4,
				[NSNumber numberWithInt:504], StructurePreset5,
				[NSNumber numberWithInt:0], NetSocket,
				[NSNumber numberWithInt:1], FollowMethod,
				[NSNumber numberWithBool:NO], ActivityMonitor,
				[NSNumber numberWithBool:NO], ExternalReverb,
				[NSNumber numberWithBool:NO], SendBeatData,
				[NSNumber numberWithInt:1], DLSPlayer,
				[NSNumber numberWithInt:0], QuarterToneType,
				[NSNumber numberWithInt:0], MidiRecorderTuplets,
				[NSNumber numberWithBool:1], @"ASHeader",
				[NSNumber numberWithInt:1], @"ASVerbose",
				[NSNumber numberWithInt:3], @"ASExtractFrom",
				[NSNumber numberWithInt:2], @"ASExtractStaff",
				[NSNumber numberWithInt:2], @"ASExtractStaves",
				[NSNumber numberWithInt:0], ToolOrder,
				[NSNumber numberWithInt:0], RestStemType,
				[NSNumber numberWithInt:1], RestStemSetting,
				[NSNumber numberWithBool:NO], ReduceTuplets,
				[NSNumber numberWithBool:NO], UniformTieHeight,
				[NSNumber numberWithFloat:3.0], DurationThickness,
				[NSNumber numberWithInt:0], SlurPosition,
				[NSNumber numberWithInt:2], EventJumps,
				[NSNumber numberWithInt:2], EventErrors,
				[NSNumber numberWithBool:NO], IncludeRestsInBeams,
				[NSData dataWithBytes:synthBuffer2 length:COMPONENT_DATA_SIZE],  @"SynthComponent2",
				[NSData dataWithBytes:synthBuffer3 length:COMPONENT_DATA_SIZE],  @"SynthComponent3",
				[NSData dataWithBytes:synthBuffer4 length:COMPONENT_DATA_SIZE],  @"SynthComponent4",
				[NSData dataWithBytes:synthBuffer5 length:COMPONENT_DATA_SIZE],  @"SynthComponent5",
				[NSData dataWithBytes:synthBuffer6 length:COMPONENT_DATA_SIZE],  @"SynthComponent6",
				[NSNumber numberWithInt:1], ScoreDurations,
				[NSNumber numberWithInt:0], @"AUConfiguration",
				[NSNumber numberWithInt:0], NetworkInput,
				[NSNumber numberWithInt:0], NetworkOutput,
				[NSNumber numberWithInt:2], UnderscorePosition,
				[NSNumber numberWithInt:2], DashLength,
				[NSNumber numberWithInt:0], DashType,
				[NSNumber numberWithBool:YES], AutoTimeSig,
				[NSNumber numberWithBool:YES], AutoKeySig,
				[NSNumber numberWithBool:YES], UseRationals,
				[NSNumber numberWithBool:NO], ExtendedVABar,
 				[NSNumber numberWithBool:YES], PlaysDynamics,
				[NSNumber numberWithBool:NO], PerformanceMode,
				[NSNumber numberWithBool:YES], ColourVoices,
				[NSNumber numberWithBool:NO], TransparentDuration,
				[NSNumber numberWithBool:NO], MetronomeFlash,
				[NSNumber numberWithBool:YES], PlaysTrill,
				[NSNumber numberWithBool:YES], PlaysTremolo,
				[NSNumber numberWithBool:YES], PlaysTremoloBeam,
				[NSNumber numberWithBool:YES], PlaysGlissando,
				[NSNumber numberWithInt:40], @"Volume0",
				[NSNumber numberWithInt:50], @"Volume1",
				[NSNumber numberWithInt:60], @"Volume2",
				[NSNumber numberWithInt:70], @"Volume3",
				[NSNumber numberWithInt:80], @"Volume4",
				[NSNumber numberWithInt:95], @"Volume5",
				[NSNumber numberWithInt:110], @"Volume6",
				[NSNumber numberWithInt:125], @"Volume7",
                @"~/Documents/", OMPath,
                [NSNumber numberWithInt:500], NewFirstBeatPos,
                [NSNumber numberWithInt:400], NewCompression,
                
                [NSNumber numberWithInt:12], PitchBendRange,
                [NSNumber numberWithBool:NO], UsePitchBend,
                [NSNumber numberWithInt:-8], DynamicSteps,
                [NSNumber numberWithBool:YES], ShouldAlignDynamics,
                [NSNumber numberWithBool:NO], @"MoveToGraphicNotes",
                [NSNumber numberWithBool:YES], ShowPopups,
                [NSNumber numberWithBool:NO], UseNeumes,
                [NSNumber numberWithBool:NO], ColourNotes,
                [NSNumber numberWithBool:YES], SmoothPlaybackCursor,
                nil];
    }
    return dict;
}

@implementation Preferences
/*********************************/
static Preferences *sharedInstance = nil;
/*********************************/
+ (id)objectForKey:(id)key {
    return [[[self sharedInstance] preferences] objectForKey:key];
}
/*********************************/
+ (void)saveDefaults {
    if (sharedInstance) {
        [Preferences savePreferencesToDefaults:[sharedInstance preferences]];
    }
}
/*********************************/
+ (Preferences *)sharedInstance {
    return sharedInstance ? sharedInstance : [[self alloc] init];
}
/*********************************/
- (NSColor *)selectionColour
{
    return [selectionColour color];
}
/*********************************/
- (id)init
{
    if (sharedInstance) {
    }
    else {
        self = [super init];
		measureNumberFont = nil;
		pageNumberFont = nil;
		lyricFont = nil;
		staffFont = nil;
		textFont = nil;
		tablatureFont = nil;
        curValues = [[[self class] preferencesFromDefaults] copy];
        [self discardDisplayedValues];
        sharedInstance = self;
        [[NSBundle mainBundle] loadNibNamed:@"Prefs" owner:self topLevelObjects:nil];
        [prefsPanel setFrameAutosaveName:@"PrefsPanel"];
    }
    return sharedInstance;
}
/*********************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC Preferences\n");
#endif
}
/*********************************/
- (NSDictionary *)preferences {
    return curValues;
}
/*********************************/
- (void)showPanel:(id)sender
{
    if (prefsPanel) {
        [prefsPanel makeKeyAndOrderFront:nil];
    }
//    [[NSBundle mainBundle] loadNibNamed:@"Prefs" owner:self topLevelObjects:nil];
//    [prefsPanel setFrameAutosaveName:@"PrefsPanel"];
}
/*********************************/
/**** Commit/revert etc ****/
/*********************************/
- (void)commitDisplayedValues {
    if (curValues != displayedValues) {
        curValues = [displayedValues copy];
    }
	[CONTROLLER loadAntescofoPreferences];
}
/*********************************/
- (void)discardDisplayedValues {
    if (curValues != displayedValues) {
        displayedValues = [curValues mutableCopy];
    }
}
/*********************************/
- (void)revert:(id)sender
{
    [self discardDisplayedValues];
    [self setPreferences];  // this should reset all the values except the fonts...
    [prefsPanel orderOut:self];
}
/*********************************/
/**** Code to deal with defaults ****/

#define getBoolDefault(name) \
{id obj = [defaults objectForKey:name]; \
[dict setObject:obj ? [NSNumber numberWithBool:[defaults boolForKey:name]] : [defaultValues() objectForKey:name] forKey:name];}

#define getIntDefault(name) \
{id obj = [defaults objectForKey:name]; \
[dict setObject:obj ? [NSNumber numberWithInteger:[defaults integerForKey:name]] : [defaultValues() objectForKey:name] forKey:name];}

#define getFloatDefault(name) \
{id obj = [defaults objectForKey:name]; \
[dict setObject:obj ? [NSNumber numberWithFloat:[defaults floatForKey:name]] : [defaultValues() objectForKey:name] forKey:name];}

#define getStringDefault(name) \
{id obj = [defaults objectForKey:name]; \
[dict setObject:obj ? [defaults stringForKey:name] : [defaultValues() objectForKey:name] forKey:name];}
/*********************************/
+ (NSDictionary *)preferencesFromDefaults {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithCapacity:234];
    getStringDefault(PageNumberFont);
    getFloatDefault(PageNumberSize);
    getStringDefault(MeasureNumberFont);
    getFloatDefault(MeasureNumberSize);
    getStringDefault(DefaultTextFont);
    getFloatDefault(TextFontSize);
    getStringDefault(LyricFont);
    getFloatDefault(LyricFontSize);
    getStringDefault(StaffFont);
    getFloatDefault(StaffFontSize);
    
	getFloatDefault(Compression);
    getIntDefault(NewCompression);
    
    getIntDefault(ClickChannel);
    getIntDefault(MidiInputChannel);
    getIntDefault(SoundMethod);
    getIntDefault(MidiPort);
    getBoolDefault(AutoBeam);
    getBoolDefault(AutoFormat);
    getBoolDefault(ShowButtons);
    getIntDefault(DefaultFont);
    getIntDefault(LabelJustify);
    
    getFloatDefault(FirstBeatPos);
    getIntDefault(NewFirstBeatPos);
    getBoolDefault(FormatLyrics);
    getBoolDefault(FormatNotes);
    getIntDefault(BeamThickness);
    getIntDefault(StaffThickness);
    getIntDefault(BeamSpacing);
    getIntDefault(SlurThickness);
    getIntDefault(Timbre);
    getBoolDefault(JumpToVA);
    getIntDefault(SubviewCode);
    
    getStringDefault(Directory);
    getBoolDefault(LyricButtonOn);
    getBoolDefault(PlaybackScroll);
    getBoolDefault(FormatGraphicNotes);
    getIntDefault(BreveType);
    getBoolDefault(UsesFicta);
    
    getBoolDefault(DrawConductor);
    getIntDefault(DotPosition);
    
    getFloatDefault(CustomViewSize);
    getIntDefault(CrescWidth);
    getFloatDefault(SelectionRed);
    getFloatDefault(SelectionGreen);
    getFloatDefault(SelectionBlue);
    getBoolDefault(EditLyrics);
    getBoolDefault(FullPathName);
    getIntDefault(MeasurementUnit);
    getBoolDefault(AntialiasingOn);
    
    getIntDefault(OpenWindows);
    getBoolDefault(UseQuickKeys);
    getIntDefault(PaperSize);
    getIntDefault(FlagType);
    getBoolDefault(MidiInputOn);
    getIntDefault(MidiMatrixSetting);
    getIntDefault(QuicktimeDefault);
    getIntDefault(FlashType);
    
    getStringDefault(LibraryPath);
    getStringDefault(DictionaryPath);
    getIntDefault(MNWhich);
    getIntDefault(MNEvery);
    getIntDefault(MNLocation);
    getIntDefault(MNBarline);
    getIntDefault(MNStyle);
    getIntDefault(MNDistance);
    getIntDefault(MNHorOff);
    getIntDefault(MNType);
    
    getFloatDefault(LineWidth);
    midiMatrixSetting = [[dict objectForKey:MidiMatrixSetting] intValue];
    defaultFont = [[dict objectForKey:DefaultFont] intValue];
    measurementUnit = [[dict objectForKey:MeasurementUnit] intValue];
    openWindows = [[dict objectForKey:OpenWindows] intValue];
    prefMN.which = [[dict objectForKey:MNWhich] intValue];
    prefMN.every = [[dict objectForKey:MNEvery] intValue];
    prefMN.style = [[dict objectForKey:MNStyle] intValue];
    prefMN.location = [[dict objectForKey:MNLocation] intValue];
    prefMN.barline = [[dict objectForKey:MNBarline] intValue];
    prefMN.distance = [[dict objectForKey:MNDistance] intValue];
    prefMN.horOffset = [[dict objectForKey:MNHorOff] intValue];
	prefMN.type = [[dict objectForKey:MNType] intValue];
    getIntDefault(StemLength);
    getStringDefault(TablatureFont);
    getFloatDefault(TablatureSize);
    getIntDefault(QuicktimeBank);
	quicktimeBank = [[dict objectForKey:QuicktimeBank] intValue];
    getIntDefault(MidiPort01);
    getIntDefault(MidiPort02);
    getIntDefault(MidiPort03);
    getIntDefault(MidiPort04);
    getIntDefault(MidiPort05);
	
    getIntDefault(MidiPort06);
    getIntDefault(MidiPort07);
    getIntDefault(MidiPort08);
    getIntDefault(MidiPort09);
    getIntDefault(MidiPort10);
    getIntDefault(MidiPort11);
    getIntDefault(MidiPort12);
    getIntDefault(MidiPort13);
    getIntDefault(MidiPort14);
    getIntDefault(MidiPort15);
	
    getIntDefault(MidiPort16);
    getBoolDefault(MultiPageDisplay);
    getBoolDefault(MidiInBackground);
    getBoolDefault(MidiMono);
    getBoolDefault(PrintPatch);
    getBoolDefault(PrintPedal);
    getIntDefault(TieType);
    getIntDefault(SlurType);
    getIntDefault(Artic0Vel);
    getIntDefault(Artic1Vel);
    getIntDefault(Artic2Vel);
    getIntDefault(Artic3Vel);
    getIntDefault(Artic4Vel);
    getIntDefault(Artic5Vel);
    getIntDefault(Artic6Vel);
    getIntDefault(Artic7Vel);
    getIntDefault(Artic8Vel);
    getIntDefault(Artic9Vel);
    getIntDefault(Artic10Vel);
    getIntDefault(Artic11Vel);
    getIntDefault(Artic12Vel);
    getIntDefault(Artic13Vel);
    getIntDefault(NewArtic0Vel);
    getIntDefault(NewArtic1Vel);
    getIntDefault(NewArtic2Vel);
    getIntDefault(NewArtic3Vel);
    getIntDefault(NewArtic4Vel);
    getIntDefault(NewArtic5Vel);
    getIntDefault(NewArtic6Vel);
    getIntDefault(NewArtic7Vel);
    getIntDefault(NewArtic8Vel);
    getIntDefault(NewArtic9Vel);
    getIntDefault(NewArtic10Vel);
    getIntDefault(NewArtic11Vel);
    getIntDefault(NewArtic12Vel);
    getIntDefault(NewArtic13Vel);
    getIntDefault(Artic0Dur);
    getIntDefault(Artic1Dur);
    getIntDefault(Artic2Dur);
    getIntDefault(Artic3Dur);
    getIntDefault(Artic4Dur);
    getIntDefault(Artic5Dur);
    getIntDefault(Artic6Dur);
    getIntDefault(Artic7Dur);
    getIntDefault(Artic8Dur);
    getIntDefault(Artic9Dur);
    getIntDefault(Artic10Dur);
    getIntDefault(Artic11Dur);
    getIntDefault(Artic12Dur);
    getIntDefault(Artic13Dur);
    getIntDefault(DashDash);
    getIntDefault(DashGap);
    getIntDefault(AccRule);
    getIntDefault(CrescLineThickness);
	getBoolDefault(UseShiftForButtons);
    
    getIntDefault(TieRule);
    getIntDefault(BraceMethod);
    getIntDefault(SlurMethod);
    getIntDefault(TieLocation);
    getBoolDefault(ShouldPlayMax);
    getBoolDefault(ExtendedVABar);
    getIntDefault(BarlineType);
    getIntDefault(ControlPanelViews);
    getIntDefault(ControlPanelVisible);
    getIntDefault(EditPanelViews);
    getIntDefault(EditPanelVisible);
	
	controlPanelViews = [[dict objectForKey:ControlPanelViews] intValue];
	controlPanelVisible = [[dict objectForKey:ControlPanelVisible] intValue];
	editPanelViews = [[dict objectForKey:EditPanelViews] intValue];
	editPanelVisible = [[dict objectForKey:EditPanelVisible] intValue];
	getIntDefault(ReverbType);
	getIntDefault(ReverbMix);
	getIntDefault(DefaultSoundType);
    getFloatDefault(SlurCurve);
	getIntDefault(AutoSaveInterval);
    getBoolDefault(AutoSaveEnabled);
	
	getIntDefault(MusicPreset1);
	getIntDefault(MusicPreset2);
	getIntDefault(MusicPreset3);
	getIntDefault(MusicPreset4);
	getIntDefault(MusicPreset5);
	getIntDefault(StructurePreset1);
	getIntDefault(StructurePreset2);
	getIntDefault(StructurePreset3);
	getIntDefault(StructurePreset4);
	getIntDefault(StructurePreset5);
	
	musicPresets[0] = [[dict objectForKey:MusicPreset1] intValue];
	musicPresets[1] = [[dict objectForKey:MusicPreset2] intValue];
	musicPresets[2] = [[dict objectForKey:MusicPreset3] intValue];
	musicPresets[3] = [[dict objectForKey:MusicPreset4] intValue];
	musicPresets[4] = [[dict objectForKey:MusicPreset5] intValue];
	structurePresets[0] = [[dict objectForKey:StructurePreset1] intValue];
	structurePresets[1] = [[dict objectForKey:StructurePreset2] intValue];
	structurePresets[2] = [[dict objectForKey:StructurePreset3] intValue];
	structurePresets[3] = [[dict objectForKey:StructurePreset4] intValue];
	structurePresets[4] = [[dict objectForKey:StructurePreset5] intValue];
	
	getIntDefault(NetSocket);
	netSocketsOpen = [[dict objectForKey:NetSocket] intValue];
	getIntDefault(FollowMethod);
	followMethod = [[dict objectForKey:FollowMethod] intValue];
	getBoolDefault(ActivityMonitor);
	activityMonitor = [[dict objectForKey:ActivityMonitor] boolValue];
	getBoolDefault(ExternalReverb);
	externalReverb = [[dict objectForKey:ExternalReverb] boolValue];
	getBoolDefault(SendBeatData);
	getIntDefault(DLSPlayer);
	getIntDefault(QuarterToneType);
	getIntDefault(MidiRecorderTuplets);
	midiRecorderTuplets = [[dict objectForKey:MidiRecorderTuplets] intValue];
    getBoolDefault(@"ASHeader");
	
	getIntDefault(@"ASVerbose");
	getIntDefault(@"ASExtractFrom");
	getIntDefault(@"ASExtractStaff");
	getIntDefault(@"ASExtractStaves");
	getIntDefault(ToolOrder);
	getIntDefault(RestStemType);
	getIntDefault(RestStemSetting);
	getBoolDefault(ReduceTuplets);
	getBoolDefault(UniformTieHeight);
	getFloatDefault(DurationThickness);
	getIntDefault(SlurPosition);
	getIntDefault(EventJumps);
	getIntDefault(EventErrors);
	getBoolDefault(IncludeRestsInBeams);
	getIntDefault(ScoreDurations);
	getIntDefault(NetworkInput);
	getIntDefault(NetworkOutput);
	getIntDefault(UnderscorePosition);
	getIntDefault(DashLength);
	getIntDefault(DashType);
	getBoolDefault(AutoTimeSig);
	getBoolDefault(AutoKeySig);
	getBoolDefault(UseRationals);
	networkInputProtocol = [[dict objectForKey:NetworkInput] intValue];
	networkOutputProtocol = [[dict objectForKey:NetworkOutput] intValue];
	getBoolDefault(PlaysDynamics);
	getBoolDefault(PerformanceMode);
	getBoolDefault(ColourVoices);
	getBoolDefault(TransparentDuration);
	getBoolDefault(MetronomeFlash);
	getBoolDefault(PlaysTrill);
	getBoolDefault(PlaysTremolo);
	getBoolDefault(PlaysTremoloBeam);
	getBoolDefault(PlaysGlissando);
	getIntDefault(@"Volume0");
	getIntDefault(@"Volume1");
	getIntDefault(@"Volume2");
	getIntDefault(@"Volume3");
	getIntDefault(@"Volume4");
	getIntDefault(@"Volume5");
	getIntDefault(@"Volume6");
    getIntDefault(@"Volume7");
	getStringDefault(@"OMPath");
    getIntDefault(PitchBendRange);
    getBoolDefault(UsePitchBend);
    getIntDefault(DynamicSteps);
    getBoolDefault(ShouldAlignDynamics);
    getBoolDefault(@"MoveToGraphicNotes");
    getBoolDefault(ShowPopups);
    getBoolDefault(UseNeumes);
    getBoolDefault(ColourNotes);
    getBoolDefault(SmoothPlaybackCursor);
   return dict;
}
/*********************************/
#define setBoolDefault(name) \
{if ([[defaultValues() objectForKey:name] isEqual:[dict objectForKey:name]]) [defaults removeObjectForKey:name]; else [defaults setBool:[[dict objectForKey:name] boolValue] forKey:name];}

#define setIntDefault(name) \
{if ([[defaultValues() objectForKey:name] isEqual:[dict objectForKey:name]]) [defaults removeObjectForKey:name]; else [defaults setInteger:[[dict objectForKey:name] intValue] forKey:name];}

#define setFloatDefault(name) \
{if ([[defaultValues() objectForKey:name] isEqual:[dict objectForKey:name]]) [defaults removeObjectForKey:name]; else [defaults setFloat:[[dict objectForKey:name] floatValue] forKey:name];}

#define setStringDefault(name) \
{if ([[defaultValues() objectForKey:name] isEqual:[dict objectForKey:name]]) [defaults removeObjectForKey:name]; else [defaults setObject:[dict objectForKey:name] forKey:name];}
/*********************************/
+ (void)savePreferencesToDefaults:(NSDictionary *)dict
{
    BOOL result;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    setStringDefault(PageNumberFont);
    setFloatDefault(PageNumberSize);
    setStringDefault(MeasureNumberFont);
    setFloatDefault(MeasureNumberSize);
    setStringDefault(DefaultTextFont);
    setFloatDefault(TextFontSize);
    setStringDefault(LyricFont);
    setFloatDefault(LyricFontSize);
    setStringDefault(StaffFont);
    setFloatDefault(StaffFontSize);
    setFloatDefault(Compression);
    setIntDefault(NewCompression);
    setIntDefault(ClickChannel);
    setIntDefault(MidiInputChannel);
    setIntDefault(SoundMethod);
    setIntDefault(MidiPort);
    setBoolDefault(AutoBeam);
    setBoolDefault(AutoFormat);
    setBoolDefault(ShowButtons);
    setIntDefault(DefaultFont);
    setIntDefault(LabelJustify);
    setFloatDefault(FirstBeatPos);
    setIntDefault(NewFirstBeatPos);
    setBoolDefault(FormatLyrics);
    setBoolDefault(FormatNotes);
    setIntDefault(BeamThickness);
    setIntDefault(StaffThickness);
    setIntDefault(BeamSpacing);
    setIntDefault(SlurThickness);
    setIntDefault(Timbre);
    setBoolDefault(JumpToVA);
    setIntDefault(SubviewCode);
    setStringDefault(Directory);
    setBoolDefault(LyricButtonOn);
    setBoolDefault(PlaybackScroll);
    setBoolDefault(FormatGraphicNotes);
    setIntDefault(BreveType);
    setBoolDefault(UsesFicta);
    
    setBoolDefault(DrawConductor);
    setIntDefault(DotPosition);
    setFloatDefault(CustomViewSize);
    setIntDefault(CrescWidth);
    setFloatDefault(SelectionRed);
    setFloatDefault(SelectionGreen);
    setFloatDefault(SelectionBlue);
    setBoolDefault(EditLyrics);
    setBoolDefault(FullPathName);
    setIntDefault(MeasurementUnit);
    setBoolDefault(AntialiasingOn);
    
    setIntDefault(OpenWindows);
    setBoolDefault(UseQuickKeys);
    setIntDefault(PaperSize);
    setIntDefault(FlagType);
    setBoolDefault(MidiInputOn);
    setIntDefault(MidiMatrixSetting);
    setIntDefault(QuicktimeDefault);
    setIntDefault(FlashType);
    setStringDefault(LibraryPath);
    setStringDefault(DictionaryPath);
    setIntDefault(MNWhich);
    setIntDefault(MNEvery);
    setIntDefault(MNLocation);
    setIntDefault(MNBarline);
    setIntDefault(MNStyle);
    setIntDefault(MNDistance);
    setIntDefault(MNHorOff);
    setIntDefault(MNType);
    setFloatDefault(LineWidth);
    setIntDefault(StemLength);
    setStringDefault(TablatureFont);
    setFloatDefault(TablatureSize);
    setIntDefault(QuicktimeBank);
    setIntDefault(MidiPort01);
    setIntDefault(MidiPort02);
    setIntDefault(MidiPort03);
    setIntDefault(MidiPort04);
    setIntDefault(MidiPort05);
    setIntDefault(MidiPort06);
    setIntDefault(MidiPort07);
    setIntDefault(MidiPort08);
    setIntDefault(MidiPort09);
    setIntDefault(MidiPort10);
    setIntDefault(MidiPort11);
    setIntDefault(MidiPort12);
    setIntDefault(MidiPort13);
    setIntDefault(MidiPort14);
    setIntDefault(MidiPort15);
    setIntDefault(MidiPort16);
    setBoolDefault(MultiPageDisplay);
    setBoolDefault(MidiInBackground);
    setBoolDefault(MidiMono);
    setBoolDefault(PrintPatch);
    setBoolDefault(PrintPedal);
    setIntDefault(TieType);
    setIntDefault(SlurType);
    setIntDefault(Artic0Vel);
    setIntDefault(Artic1Vel);
    setIntDefault(Artic2Vel);
    setIntDefault(Artic3Vel);
    setIntDefault(Artic4Vel);
    setIntDefault(Artic5Vel);
    setIntDefault(Artic6Vel);
    setIntDefault(Artic7Vel);
    setIntDefault(Artic8Vel);
    setIntDefault(Artic9Vel);
    setIntDefault(Artic10Vel);
    setIntDefault(Artic11Vel);
    setIntDefault(Artic12Vel);
    setIntDefault(Artic13Vel);
    setIntDefault(NewArtic0Vel);
    setIntDefault(NewArtic1Vel);
    setIntDefault(NewArtic2Vel);
    setIntDefault(NewArtic3Vel);
    setIntDefault(NewArtic4Vel);
    setIntDefault(NewArtic5Vel);
    setIntDefault(NewArtic6Vel);
    setIntDefault(NewArtic7Vel);
    setIntDefault(NewArtic8Vel);
    setIntDefault(NewArtic9Vel);
    setIntDefault(NewArtic10Vel);
    setIntDefault(NewArtic11Vel);
    setIntDefault(NewArtic12Vel);
    setIntDefault(NewArtic13Vel);
    setIntDefault(Artic0Dur);
    setIntDefault(Artic1Dur);
    setIntDefault(Artic2Dur);
    setIntDefault(Artic3Dur);
    setIntDefault(Artic4Dur);
    setIntDefault(Artic5Dur);
    setIntDefault(Artic6Dur);
    setIntDefault(Artic7Dur);
    setIntDefault(Artic8Dur);
    setIntDefault(Artic9Dur);
    setIntDefault(Artic10Dur);
    setIntDefault(Artic11Dur);
    setIntDefault(Artic12Dur);
    setIntDefault(Artic13Dur);
    setIntDefault(DashDash);
    setIntDefault(DashGap);
    setIntDefault(AccRule);
    setIntDefault(CrescLineThickness);
	setBoolDefault(UseShiftForButtons);
    setIntDefault(TieRule);
    setIntDefault(BraceMethod);
    setIntDefault(SlurMethod);
    setIntDefault(TieLocation);
    setBoolDefault(ShouldPlayMax);
    setBoolDefault(ExtendedVABar);
    setIntDefault(BarlineType);
    setIntDefault(ControlPanelViews);
    setIntDefault(ControlPanelVisible);
    setIntDefault(EditPanelViews);
    setIntDefault(EditPanelVisible);
	setIntDefault(ReverbType);
	setIntDefault(ReverbMix);
    //	setFloatDefault(FilterCutoff);
	setIntDefault(DefaultSoundType);
	setFloatDefault(SlurCurve);
	setIntDefault(AutoSaveInterval);
    setBoolDefault(AutoSaveEnabled);
	setIntDefault(MusicPreset1);
	setIntDefault(MusicPreset2);
	setIntDefault(MusicPreset3);
	setIntDefault(MusicPreset4);
	setIntDefault(MusicPreset5);
	setIntDefault(StructurePreset1);
	setIntDefault(StructurePreset2);
	setIntDefault(StructurePreset3);
	setIntDefault(StructurePreset4);
	setIntDefault(StructurePreset5);
    setIntDefault(NetSocket);
    setIntDefault(FollowMethod);
    setBoolDefault(ActivityMonitor);
    setBoolDefault(ExternalReverb);
    setBoolDefault(SendBeatData);
	setIntDefault(DLSPlayer);
	setIntDefault(QuarterToneType);
	setIntDefault(MidiRecorderTuplets);
	setBoolDefault(@"ASHeader");
	setIntDefault(@"ASVerbose");
	setIntDefault(@"ASExtractFrom");
	setIntDefault(@"ASExtractStaff");
	setIntDefault(@"ASExtractStaves");
	setIntDefault(ToolOrder);
	setIntDefault(RestStemType);
	setIntDefault(RestStemSetting);
	setBoolDefault(ReduceTuplets);
	setBoolDefault(UniformTieHeight);
	setFloatDefault(DurationThickness);
	setIntDefault(SlurPosition);
	setIntDefault(EventJumps);
	setIntDefault(EventErrors);
	setBoolDefault(IncludeRestsInBeams);
	setIntDefault(ScoreDurations);
	setIntDefault(NetworkInput);
	setIntDefault(NetworkOutput);
	setIntDefault(UnderscorePosition);
	setIntDefault(DashLength);
	setIntDefault(DashType);
	setBoolDefault(AutoTimeSig);
	setBoolDefault(AutoKeySig);
	setBoolDefault(UseRationals);
	setBoolDefault(PlaysDynamics);
	setBoolDefault(PerformanceMode);
	setBoolDefault(ColourVoices);
	setBoolDefault(TransparentDuration);
	setBoolDefault(MetronomeFlash);
	setBoolDefault(PlaysTrill);
	setBoolDefault(PlaysTremolo);
	setBoolDefault(PlaysTremoloBeam);
	setBoolDefault(PlaysGlissando);
	setIntDefault(@"Volume0");
	setIntDefault(@"Volume1");
	setIntDefault(@"Volume2");
	setIntDefault(@"Volume3");
	setIntDefault(@"Volume4");
	setIntDefault(@"Volume5");
	setIntDefault(@"Volume6");
	setIntDefault(@"Volume7");
 
    setStringDefault(OMPath);
    setIntDefault(PitchBendRange);
    setBoolDefault(UsePitchBend);
    setIntDefault(DynamicSteps);
    setBoolDefault(ShouldAlignDynamics);
    setBoolDefault(@"MoveToGraphicNotes");
    setBoolDefault(ShowPopups);
    setBoolDefault(UseNeumes);
    setBoolDefault(ColourNotes);
    setBoolDefault(SmoothPlaybackCursor);

	result = [defaults synchronize];
}
/*********************************/
- (void)alterAutoSettings:(id)sender
{
    switch([sender selectedTag]) {
        case 0: if (SCORE) [SCORE setAutoBeam:[sender intValue]];
            break;
        case 1: if (SCORE) [SCORE setAutoFormat:[sender intValue]];
            break;
        case 2:
            if (SCORE) {
                [SCORE setShowButtons:[sender intValue]];
                [CONTROLLER checkButtonsMenu:[sender intValue]];
            }
            break;
    }
}
/*********************************/
- (void)associateToStaff:(id)sender
{
    if (SCORE) {
        [SCORE undrawCursor];
        [EDITOR editAssociateToStaff];
        [SCORE drawCursor];
    }
}
/*******************************/
- (void)changeCrescThickness:(id)sender
{
    if (SCORE) {
        [SCORE undrawCursor];
        [EDITOR doCrescThickness:(int)[crescThicknessOutlet selectedTag]];
        [SCORE drawCursor];
    }
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/*******************************/
- (void)changeFlagType:sender
{
    flagType = (int)[sender selectedTag];
}
/*********************************/
- (void)changePreferences:(id)sender
{
    id replaceFont;
    replaceFont = [NSFont fontWithName:[textPreferences1 stringValue] size:[textSizes1 floatValue]];
    if (replaceFont) {
		textFont = replaceFont;
	}
    replaceFont = [NSFont fontWithName:[textPreferences4 stringValue] size:[textSizes4 floatValue]];
    if (replaceFont) {
		measureNumberFont = replaceFont;
	}
    replaceFont = [NSFont fontWithName:[textPreferences2 stringValue] size:[textSizes2 floatValue]];
    if (replaceFont) {
		lyricFont = replaceFont;
	}
    replaceFont = [NSFont fontWithName:[textPreferences5 stringValue] size:[textSizes5 floatValue]];
    if (replaceFont) {
		staffFont = replaceFont;
	}
    replaceFont = [NSFont fontWithName:[textPreferences3 stringValue] size:[textSizes3 floatValue]];
    if (replaceFont) {
		pageNumberFont = replaceFont;
	}
    replaceFont = [NSFont fontWithName:[textPreferences6 stringValue] size:[textSizes6 floatValue]];
    if (replaceFont) {
		tablatureFont = replaceFont;
	}
    if (SCORE) {
        [SCORE changeStaffFont:staffFont];
        [SCORE changeLyricFont:lyricFont];
        [SCORE setMeasureNumberFont:measureNumberFont];
        [SCORE setPageNumberFont:pageNumberFont];
        [SCORE clearCache];
        [SCORE flushCache];
    }
}
/*********************************/
- (void)doHotButton:(id)sender
{
    [CONTROLLER doHotButton:sender];
}
/*********************************/
- (void)loadAllSettings
{
    CGFloat r,g,b,a;
    float fValue;
    int iValue;
    BOOL bValue;
    [displayedValues setObject:[textPreferences2 stringValue] forKey:LyricFont];
    [displayedValues setObject:[textPreferences3 stringValue] forKey:PageNumberFont];
    [displayedValues setObject:[textPreferences1 stringValue] forKey:DefaultTextFont];
    [displayedValues setObject:[textPreferences4 stringValue] forKey:MeasureNumberFont];
    [displayedValues setObject:[textPreferences5 stringValue] forKey:StaffFont];
    fValue = [textSizes1 floatValue];
    [displayedValues setObject:[NSNumber numberWithFloat:fValue] forKey:TextFontSize];
    fValue = [textSizes2 floatValue];
    [displayedValues setObject:[NSNumber numberWithFloat:fValue] forKey:LyricFontSize];
    fValue = [textSizes3 floatValue];
    [displayedValues setObject:[NSNumber numberWithFloat:fValue] forKey:PageNumberSize];
    fValue = [textSizes4 floatValue];
    [displayedValues setObject:[NSNumber numberWithFloat:fValue] forKey:MeasureNumberSize];
    fValue = [textSizes5 floatValue];
    [displayedValues setObject:[NSNumber numberWithFloat:fValue] forKey:StaffFontSize];
    fValue = [compressionOutlet floatValue];
    [displayedValues setObject:[NSNumber numberWithFloat:fValue] forKey:Compression];
    iValue = (int)([compressionOutlet floatValue] * 1000.0);
    [displayedValues setObject:[NSNumber numberWithInt:iValue] forKey:NewCompression];
    iValue = [clickChannelOutlet intValue];
    [displayedValues setObject:[NSNumber numberWithInt:iValue] forKey:ClickChannel];
    iValue = [inputChannelOutlet intValue];
    [displayedValues setObject:[NSNumber numberWithInt:iValue] forKey:MidiInputChannel];
    [displayedValues setObject:[NSNumber numberWithInt:MIDI_AND_QT] forKey:SoundMethod]; // just set to QT&MIDI
    
    bValue = [(NSButton *)[autoOutlet cellAtRow:0 column:0] state];
    [displayedValues setObject:[NSNumber numberWithBool:bValue] forKey:AutoBeam];
    bValue = [(NSButton *)[autoOutlet cellAtRow:1 column:0] state];
    [displayedValues setObject:[NSNumber numberWithBool:bValue] forKey:AutoFormat];
    bValue = [(NSButton *)[autoOutlet cellAtRow:2 column:0] state];
    [displayedValues setObject:[NSNumber numberWithBool:bValue] forKey:ShowButtons];
    
    [displayedValues setObject:[NSNumber numberWithInt:(int)[fontOutlet selectedTag]] forKey:DefaultFont];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[labelJustOutlet selectedTag]] forKey:LabelJustify];

    fValue = [firstBeatPosOutlet floatValue];
    [displayedValues setObject:[NSNumber numberWithFloat:fValue] forKey:FirstBeatPos];
    iValue = (int)([firstBeatPosOutlet floatValue] * 1000.0);
    [displayedValues setObject:[NSNumber numberWithInt:iValue] forKey:NewFirstBeatPos];
    
    
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)collideLyrics state]] forKey:FormatLyrics];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)collideNotes state]] forKey:FormatNotes];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[PSBThicknessOutlet selectedTag]] forKey:BeamThickness];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[PSBSpacingOutlet selectedTag]] forKey:BeamSpacing];
	
    [displayedValues setObject:[NSNumber numberWithInt:[slurView slurThicknessIndex]] forKey:SlurThickness];
    [displayedValues setObject:[NSNumber numberWithFloat:[slurView slurCurve]] forKey:SlurCurve];
	
    [displayedValues setObject:[NSNumber numberWithInt:(int)[staffThicknessOutlet selectedTag]] forKey:StaffThickness];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)jumpToVAOutlet state]] forKey:JumpToVA];
    [displayedValues setObject:[directoryOutlet stringValue] forKey:Directory];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)lyricButtonOutlet state]] forKey:LyricButtonOn];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)scrollOnPlaybackOutlet state]] forKey:PlaybackScroll];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)collideGraphicNotes state]] forKey:FormatGraphicNotes];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[breveTypeOutlet selectedTag]] forKey:BreveType];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)usesFicta state]] forKey:UsesFicta];
    
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)conductorStaff state]] forKey:DrawConductor];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[dotPositionOutlet selectedTag]] forKey:DotPosition];
    [displayedValues setObject:[NSNumber numberWithFloat:[customViewOutlet floatValue]] forKey:CustomViewSize];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[crescThicknessOutlet selectedTag]] forKey:CrescWidth];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)editLyricsOutlet state]] forKey:EditLyrics];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)fullPathNameOutlet state]] forKey:FullPathName];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[measurementUnitOutlet selectedTag]] forKey:MeasurementUnit];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)antialiasingOutlet state]] forKey:AntialiasingOn];
    [[selectionColour color] getRed:&r green:&g blue:&b alpha:&a];
    [displayedValues setObject:[NSNumber numberWithFloat:(float)r] forKey:SelectionRed];
    [displayedValues setObject:[NSNumber numberWithFloat:(float)g] forKey:SelectionGreen];
    [displayedValues setObject:[NSNumber numberWithFloat:(float)b] forKey:SelectionBlue];
    
    [displayedValues setObject:[NSNumber numberWithInt:openWindows] forKey:OpenWindows];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)quickKeysOutlet state]] forKey:UseQuickKeys];
    [displayedValues setObject:[NSNumber numberWithInt:defaultPaperSize] forKey:PaperSize];
    [displayedValues setObject:[NSNumber numberWithInt:flagType] forKey:FlagType];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)midiInputOn state]] forKey:MidiInputOn];
    [displayedValues setObject:[NSNumber numberWithInt:midiMatrixSetting] forKey:MidiMatrixSetting];
    
    [displayedValues setObject:[NSNumber numberWithInt:(int)[flashTypeOutlet selectedTag]] forKey:FlashType];
    [displayedValues setObject:[libraryPathOutlet stringValue] forKey:LibraryPath];
    [displayedValues setObject:[dictionaryPathOutlet stringValue] forKey:DictionaryPath];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[prefMNWhich selectedTag]] forKey:MNWhich];
    [displayedValues setObject:[NSNumber numberWithInt:[prefMNEvery intValue]] forKey:MNEvery];
    [displayedValues setObject:[NSNumber numberWithInt:[prefMNDist intValue]] forKey:MNDistance];
    [displayedValues setObject:[NSNumber numberWithInt:[prefMNHorOff intValue]] forKey:MNHorOff];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[prefMNType selectedTag]] forKey:MNType];
    prefMN.location = 0;
    if ([(NSButton *)[prefMNLocation cellAtRow:0 column:0] state]) prefMN.location += 1;
    if ([(NSButton *)[prefMNLocation cellAtRow:1 column:0] state]) prefMN.location += 2;
    if ([(NSButton *)[prefMNLocation cellAtRow:2 column:0] state]) prefMN.location += 4;
    [displayedValues setObject:[NSNumber numberWithInt:prefMN.location] forKey:MNLocation];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[prefMNBarline selectedTag]] forKey:MNBarline];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[prefMNStyle selectedTag]] forKey:MNStyle];
    [displayedValues setObject:[NSNumber numberWithFloat:[lineWidthOutlet floatValue]] forKey:LineWidth];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[stemLengthOutlet selectedTag]] forKey:StemLength];
    [displayedValues setObject:[textPreferences6 stringValue] forKey:TablatureFont];
    fValue = [textSizes6 floatValue];
    [displayedValues setObject:[NSNumber numberWithFloat:fValue] forKey:TablatureSize];
    prefMN.which = (int)[prefMNWhich selectedTag];
    prefMN.every = [prefMNEvery intValue];
    prefMN.distance = [prefMNDist intValue];
    prefMN.horOffset = [prefMNHorOff intValue];
    prefMN.barline = (int)[prefMNBarline selectedTag];
    prefMN.style = (int)[prefMNStyle selectedTag];
	prefMN.type = (int)[prefMNType selectedTag];
    
    [displayedValues setObject:[NSNumber numberWithInt:quicktimeBank] forKey:QuicktimeBank];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:0]] forKey:MidiPort01];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:1]] forKey:MidiPort02];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:2]] forKey:MidiPort03];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:3]] forKey:MidiPort04];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:4]] forKey:MidiPort05];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:5]] forKey:MidiPort06];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:6]] forKey:MidiPort07];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:7]] forKey:MidiPort08];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:8]] forKey:MidiPort09];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:9]] forKey:MidiPort10];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:10]] forKey:MidiPort11];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:11]] forKey:MidiPort12];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:12]] forKey:MidiPort13];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:13]] forKey:MidiPort14];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:14]] forKey:MidiPort15];
    [displayedValues setObject:[NSNumber numberWithInt:[self getPortsAt:15]] forKey:MidiPort16];
    
    [displayedValues setObject:[NSNumber numberWithBool:[multiPageOutlet selectedTag]] forKey:MultiPageDisplay];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)backgroundMidiOutlet state]] forKey:MidiInBackground];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)midiMonoOutlet state]] forKey:MidiMono];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)printPatchOutlet state]] forKey:PrintPatch];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)printPedalOutlet state]] forKey:PrintPedal];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[tieTypeOutlet selectedTag]] forKey:TieType];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[slurTypeOutlet selectedTag]] forKey:SlurType];
    /*
     [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:0] intValue]] forKey:Artic0Vel];
     [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:1] intValue]] forKey:Artic1Vel];
     [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:2] intValue]] forKey:Artic2Vel];
     [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:3] intValue]] forKey:Artic3Vel];
     [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:4] intValue]] forKey:Artic4Vel];
     [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:5] intValue]] forKey:Artic5Vel];
     [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:6] intValue]] forKey:Artic6Vel];
     [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:7] intValue]] forKey:Artic7Vel];
     [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:8] intValue]] forKey:Artic8Vel];
     [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:9] intValue]] forKey:Artic9Vel];
     [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:10] intValue]] forKey:Artic10Vel];
     [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:11] intValue]] forKey:Artic11Vel];
     [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:12] intValue]] forKey:Artic12Vel];
     [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:13] intValue]] forKey:Artic13Vel];
     */
	
    [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:0] intValue]] forKey:NewArtic0Vel];
    [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:1] intValue]] forKey:NewArtic1Vel];
    [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:2] intValue]] forKey:NewArtic2Vel];
    [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:3] intValue]] forKey:NewArtic3Vel];
    [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:4] intValue]] forKey:NewArtic4Vel];
    [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:5] intValue]] forKey:NewArtic5Vel];
    [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:6] intValue]] forKey:NewArtic6Vel];
    [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:7] intValue]] forKey:NewArtic7Vel];
    [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:8] intValue]] forKey:NewArtic8Vel];
    [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:9] intValue]] forKey:NewArtic9Vel];
    [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:10] intValue]] forKey:NewArtic10Vel];
    [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:11] intValue]] forKey:NewArtic11Vel];
    [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:12] intValue]] forKey:NewArtic12Vel];
    [displayedValues setObject:[NSNumber numberWithInt:[[velocityOutlet cellAtRow:0 column:13] intValue]] forKey:NewArtic13Vel];
	
    [displayedValues setObject:[NSNumber numberWithInt:[[relDurOutlet cellAtRow:0 column:0] intValue]] forKey:Artic0Dur];
    [displayedValues setObject:[NSNumber numberWithInt:[[relDurOutlet cellAtRow:0 column:1] intValue]] forKey:Artic1Dur];
    [displayedValues setObject:[NSNumber numberWithInt:[[relDurOutlet cellAtRow:0 column:2] intValue]] forKey:Artic2Dur];
    [displayedValues setObject:[NSNumber numberWithInt:[[relDurOutlet cellAtRow:0 column:3] intValue]] forKey:Artic3Dur];
    [displayedValues setObject:[NSNumber numberWithInt:[[relDurOutlet cellAtRow:0 column:4] intValue]] forKey:Artic4Dur];
    [displayedValues setObject:[NSNumber numberWithInt:[[relDurOutlet cellAtRow:0 column:5] intValue]] forKey:Artic5Dur];
    [displayedValues setObject:[NSNumber numberWithInt:[[relDurOutlet cellAtRow:0 column:6] intValue]] forKey:Artic6Dur];
    [displayedValues setObject:[NSNumber numberWithInt:[[relDurOutlet cellAtRow:0 column:7] intValue]] forKey:Artic7Dur];
    [displayedValues setObject:[NSNumber numberWithInt:[[relDurOutlet cellAtRow:0 column:8] intValue]] forKey:Artic8Dur];
    [displayedValues setObject:[NSNumber numberWithInt:[[relDurOutlet cellAtRow:0 column:9] intValue]] forKey:Artic9Dur];
    [displayedValues setObject:[NSNumber numberWithInt:[[relDurOutlet cellAtRow:0 column:10] intValue]] forKey:Artic10Dur];
    [displayedValues setObject:[NSNumber numberWithInt:[[relDurOutlet cellAtRow:0 column:11] intValue]] forKey:Artic11Dur];
    [displayedValues setObject:[NSNumber numberWithInt:[[relDurOutlet cellAtRow:0 column:12] intValue]] forKey:Artic12Dur];
    [displayedValues setObject:[NSNumber numberWithInt:[[relDurOutlet cellAtRow:0 column:13] intValue]] forKey:Artic13Dur];
    [displayedValues setObject:[NSNumber numberWithInt:[dashDashOutlet intValue]] forKey:DashDash];
    [displayedValues setObject:[NSNumber numberWithInt:[dashGapOutlet intValue]] forKey:DashGap];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[accidentalRuleOutlet selectedTag]] forKey:AccRule];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[crescLineOutlet selectedTag]] forKey:CrescLineThickness];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)useShiftForButtonsOutlet state]] forKey:UseShiftForButtons];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[tieRuleOutlet selectedTag]] forKey:TieRule];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[braceMethodOutlet selectedTag]] forKey:BraceMethod];
    //    [displayedValues setObject:[NSNumber numberWithInt:[slurMethodOutlet selectedTag]] forKey:SlurMethod];
    [displayedValues setObject:[NSNumber numberWithInt:HOOS_SLUR] forKey:SlurMethod];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[tieLocationOutlet selectedTag]] forKey:TieLocation];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)playMaxOutlet state]] forKey:ShouldPlayMax];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)extendedVABarOutlet state]] forKey:ExtendedVABar];
    
    [displayedValues setObject:[NSNumber numberWithInt:(int)[barlineTypeOutlet selectedTag]] forKey:BarlineType];
    [displayedValues setObject:[NSNumber numberWithInt:controlPanelViews] forKey:ControlPanelViews];
    [displayedValues setObject:[NSNumber numberWithInt:controlPanelVisible] forKey:ControlPanelVisible];
    [displayedValues setObject:[NSNumber numberWithInt:editPanelViews] forKey:EditPanelViews];
    [displayedValues setObject:[NSNumber numberWithInt:editPanelVisible] forKey:EditPanelVisible];
	iValue = [CONTROLLER getReverbType];
	if (iValue < 0 || iValue > 7 ) iValue = 3;
    [displayedValues setObject:[NSNumber numberWithInt:iValue] forKey:ReverbType];
	iValue = [CONTROLLER getReverbMix];
	if (iValue < 0 || iValue > 100 ) iValue = 50;
    [displayedValues setObject:[NSNumber numberWithInt:iValue] forKey:ReverbMix];
    //	fValue = [CONTROLLER getFilterCutoff];
    //	if (fValue < 2000.0 || fValue > 16000.0 ) fValue = 16000.0;
    //    [displayedValues setObject:[NSNumber numberWithFloat:fValue] forKey:FilterCutoff];
    [displayedValues setObject:[NSNumber numberWithInt:(int)[soundWhatOutlet selectedTag]] forKey:DefaultSoundType];
	[displayedValues setObject:[NSNumber numberWithInt:[autoSaveOutlet intValue]] forKey:AutoSaveInterval];
	[displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)autoSaveEnabledOutlet state]] forKey:AutoSaveEnabled];
	[displayedValues setObject:[NSNumber numberWithInt:musicPresets[0]] forKey:MusicPreset1];
	[displayedValues setObject:[NSNumber numberWithInt:musicPresets[1]] forKey:MusicPreset2];
	[displayedValues setObject:[NSNumber numberWithInt:musicPresets[2]] forKey:MusicPreset3];
	[displayedValues setObject:[NSNumber numberWithInt:musicPresets[3]] forKey:MusicPreset4];
	[displayedValues setObject:[NSNumber numberWithInt:musicPresets[4]] forKey:MusicPreset5];
	[displayedValues setObject:[NSNumber numberWithInt:structurePresets[0]] forKey:StructurePreset1];
	[displayedValues setObject:[NSNumber numberWithInt:structurePresets[1]] forKey:StructurePreset2];
	[displayedValues setObject:[NSNumber numberWithInt:structurePresets[2]] forKey:StructurePreset3];
	[displayedValues setObject:[NSNumber numberWithInt:structurePresets[3]] forKey:StructurePreset4];
	[displayedValues setObject:[NSNumber numberWithInt:structurePresets[4]] forKey:StructurePreset5];
	[displayedValues setObject:[NSNumber numberWithInt:netSocketsOpen] forKey:NetSocket];
	[displayedValues setObject:[NSNumber numberWithInt:followMethod] forKey:FollowMethod];
	[displayedValues setObject:[NSNumber numberWithBool:activityMonitor] forKey:ActivityMonitor];
	[displayedValues setObject:[NSNumber numberWithBool:externalReverb] forKey:ExternalReverb];
	[displayedValues setObject:[NSNumber numberWithBool:sendBeatData] forKey:SendBeatData];
	[displayedValues setObject:[NSNumber numberWithInt:(int)[dlsPlayerOutlet selectedTag]] forKey:DLSPlayer];
 	[displayedValues setObject:[NSNumber numberWithInt:(int)[quarterToneOutlet selectedTag]] forKey:QuarterToneType];
	[displayedValues setObject:[NSNumber numberWithInt:midiRecorderTuplets] forKey:MidiRecorderTuplets];
    
	[displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)asIncludeHeader state]] forKey:@"ASHeader"];
	[displayedValues setObject:[NSNumber numberWithInt:(int)[asVerboseOutlet selectedTag]] forKey:@"ASVerbose"];
 	[displayedValues setObject:[NSNumber numberWithInt:(int)[asExtractFromOutlet selectedTag]] forKey:@"ASExtractFrom"];
 	[displayedValues setObject:[NSNumber numberWithInt:[asExtractStaffOutlet intValue]] forKey:@"ASExtractStaff"];
 	[displayedValues setObject:[NSNumber numberWithInt:[asExtractStavesOutlet intValue]] forKey:@"ASExtractStaves"];
	[displayedValues setObject:[NSNumber numberWithInt:(int)[toolOrderOutlet selectedTag]] forKey:ToolOrder];
	[displayedValues setObject:[NSNumber numberWithInt:(int)[restStemTypeOutlet selectedTag]] forKey:RestStemType];
	[displayedValues setObject:[NSNumber numberWithInt:[restStemSettingOutlet intValue]] forKey:RestStemSetting];
	[displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)reduceTupletOutlet state]] forKey:ReduceTuplets];
	[displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)uniformTieHeightOutlet state]] forKey:UniformTieHeight];
	[displayedValues setObject:[NSNumber numberWithFloat:[durationThicknessOutlet floatValue]] forKey:DurationThickness];
	[displayedValues setObject:[NSNumber numberWithInt:(int)[slurPositionOutlet selectedTag]] forKey:SlurPosition];
	[displayedValues setObject:[NSNumber numberWithInt:[[CONTROLLER eventJumpsOutlet] intValue]] forKey:EventJumps];
	[displayedValues setObject:[NSNumber numberWithInt:[[CONTROLLER eventErrorsOutlet] intValue]] forKey:EventErrors];
	[displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)includeRestsOutlet state]] forKey:IncludeRestsInBeams];
	[displayedValues setObject:[NSNumber numberWithInt:(int)[scoreDurationOutlet selectedTag]] forKey:ScoreDurations];
	[displayedValues setObject:[NSNumber numberWithInt:networkInputProtocol] forKey:NetworkInput];
	[displayedValues setObject:[NSNumber numberWithInt:networkOutputProtocol] forKey:NetworkOutput];
	[displayedValues setObject:[NSNumber numberWithInt:[underscoreSlider intValue]] forKey:UnderscorePosition];
	[displayedValues setObject:[NSNumber numberWithInt:[dashLengthSlider intValue]] forKey:DashLength];
	[displayedValues setObject:[NSNumber numberWithInt:(int)[dashTypeOutlet selectedTag]] forKey:DashType];
	[displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)autoTimeSigOutlet state]] forKey:AutoTimeSig];
	[displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)autoKeySigOutlet state]] forKey:AutoKeySig];
	[displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)asUseRationalsOutlet state]] forKey:UseRationals];
	[displayedValues setObject:[NSNumber numberWithBool:[[CONTROLLER interpretDynamicsOutlet] state]] forKey:PlaysDynamics];
	[displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)performanceModeOutlet state]] forKey:PerformanceMode];
	[displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)colourVoicesOutlet state]] forKey:ColourVoices];
	[displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)transparentDurationOutlet state]] forKey:TransparentDuration];
	[displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)metronomeFlashOutlet state]] forKey:MetronomeFlash];
	[displayedValues setObject:[NSNumber numberWithBool:[[CONTROLLER performTrillsOutlet] state]] forKey:PlaysTrill];
	[displayedValues setObject:[NSNumber numberWithBool:[[CONTROLLER performTremoloOutlet] state]] forKey:PlaysTremolo];
	[displayedValues setObject:[NSNumber numberWithBool:[[CONTROLLER performTremoloBeamOutlet] state]] forKey:PlaysTremoloBeam];
	[displayedValues setObject:[NSNumber numberWithBool:[[CONTROLLER performGlissandoOutlet] state]] forKey:PlaysGlissando];
	
	
	NSMatrix *matrix = [CONTROLLER volumeMatrix];
	[displayedValues setObject:[NSNumber numberWithInt:[[matrix cellAtRow:0 column:0] intValue]] forKey:@"Volume0"];
	[displayedValues setObject:[NSNumber numberWithInt:[[matrix cellAtRow:0 column:1] intValue]] forKey:@"Volume1"];
	[displayedValues setObject:[NSNumber numberWithInt:[[matrix cellAtRow:0 column:2] intValue]] forKey:@"Volume2"];
	[displayedValues setObject:[NSNumber numberWithInt:[[matrix cellAtRow:0 column:3] intValue]] forKey:@"Volume3"];
	[displayedValues setObject:[NSNumber numberWithInt:[[matrix cellAtRow:0 column:4] intValue]] forKey:@"Volume4"];
	[displayedValues setObject:[NSNumber numberWithInt:[[matrix cellAtRow:0 column:5] intValue]] forKey:@"Volume5"];
	[displayedValues setObject:[NSNumber numberWithInt:[[matrix cellAtRow:0 column:6] intValue]] forKey:@"Volume6"];
	[displayedValues setObject:[NSNumber numberWithInt:[[matrix cellAtRow:0 column:7] intValue]] forKey:@"Volume7"];
    [displayedValues setObject:[omPathOutlet stringValue] forKey:OMPath];
                                 
    [displayedValues setObject:[NSNumber numberWithInt:[[CONTROLLER pitchBendRangeOutlet] intValue]] forKey:PitchBendRange];
    [displayedValues setObject:[NSNumber numberWithBool:[(NSButton *)[CONTROLLER allowPitchBendOutlet] state]] forKey:UsePitchBend];
  
    [displayedValues setObject:[NSNumber numberWithInt:[dynamicStepsOutlet intValue]] forKey:DynamicSteps];
    [displayedValues setObject:[NSNumber numberWithBool:[shouldAlignDynamicsOutlet state]] forKey:ShouldAlignDynamics];
   [displayedValues setObject:[NSNumber numberWithBool:[moveToGraphicNotesOutlet state]] forKey:@"MoveToGraphicNotes"];
    [displayedValues setObject:[NSNumber numberWithBool:[showPopups state]] forKey:ShowPopups];
    [displayedValues setObject:[NSNumber numberWithBool:[neumeOutlet state]] forKey:UseNeumes];
    [displayedValues setObject:[NSNumber numberWithBool:[colourNotesOutlet state]] forKey:ColourNotes];
    [displayedValues setObject:[NSNumber numberWithBool:[smoothPlaybackOutlet state]] forKey:SmoothPlaybackCursor];

	[self commitDisplayedValues];
	
}
/*********************************/
- (void)savePreferences:(id)sender
{
    [self loadAllSettings];
    [[self class] savePreferencesToDefaults:[sharedInstance preferences]];
    [CONTROLLER setInspectorMeasureNum:prefMN]; // load the measureNumber settings...
    [CONTROLLER setInspectorLineWidth:[lineWidthOutlet floatValue]];
    [prefsPanel orderOut:self];
}
/*******************************/
- (void)setCompression:(id)sender
{
	float fValue = [sender floatValue];
    if (fValue > 1.0 || fValue < 0.0) {
        fValue = 0.4;
        [sender setFloatValue:fValue];
    }
    if ([sender isKindOfClass:[NSSlider class]]) {
        [compressionOutlet setFloatValue:fValue];
    }
    else [compressionSlider setFloatValue:fValue];
}
/*********************************/
- (void)setDefaultFont:(id)sender
{
    defaultFont = (int)[sender selectedTag];
    [DRAWER newLoadFontGlyphs:defaultFont];
	[DRAWER setMusicFont:30.0];  // this just forces a reload of the font....
    if (SCORE) {
        [SCORE undrawCursor];
        [SCORE clearCache];
        [SCORE flushCache];
        [SCORE drawCursor];
    }
}
/*******************************/
- (void)setFirstBeat:(id)sender
{
	float fValue = [sender floatValue];
    if (fValue > 1.0 || fValue < 0.0) {
       fValue = 0.6;
    [sender setFloatValue:fValue];
    }
    if ([sender isKindOfClass:[NSSlider class]]) {
        [firstBeatPosOutlet setFloatValue:fValue];
    }
    else [firstBeatSlider setFloatValue:fValue];
}
/***************************/
#define INDENT_MULT 30.0
#define INDENT_MIN 2.0
- (void)setFirstBeatInset:sender
{
    float dist = (INDENT_MULT * [CONTROLLER firstBeatDistance]) + INDENT_MIN;
    float startInset, startMeasure;
    NSEnumerator *enum1, *enum2, *enum3;
    Page *page;
    System *system;
    MSpine *mSpine;
    SpineButton *button;
    ScoreView *score = SCORE;
    if (score) {
        enum1 = [[score pageList] objectEnumerator];
        while ((page = [enum1 nextObject])) {
            enum2 = [[page systemList] objectEnumerator];
            while ((system = [enum2 nextObject])) {
                enum3 = [[system systemSpine] objectEnumerator];
                while ((mSpine = [enum3 nextObject])) {
                    startInset = [mSpine realFirstBeatPos];
                    button = [[mSpine spineButtons] objectAtIndex:0];
                    startMeasure = [mSpine startMeasure];
                    [button setXPos:startMeasure + dist];
                    [mSpine adjustFirstButton];
                }
            }
        }
        [FORMATTER formatAllPages];
    }
}
/***************************/
- (int)defaultSoundType
{
	return (int)[soundWhatOutlet selectedTag];
}
/*********************************/
- (void)toggleLyricButtons:(id)sender
{
    if (SCORE) {
        [SCORE clearCache];
        [SCORE flushCache];
    }
}
/*********************************/
- (void)setupFonts
{
}
/*********************************/
- (void)setPreferences
{
    float fSize, fValue;
    int iValue;
    BOOL bValue;
    NSString *fName;
    fSize = [[[self preferences] objectForKey:MeasureNumberSize] floatValue];
    fName = [[self preferences] objectForKey:MeasureNumberFont];
    measureNumberFont = [NSFont fontWithName:fName size:fSize];
    if (!measureNumberFont)
        measureNumberFont = [NSFont fontWithName:@"Helvetica-Oblique" size:10.0];
    fName = [[self preferences] objectForKey:PageNumberFont];
    fSize = [[[self preferences] objectForKey:PageNumberSize] floatValue];
    pageNumberFont = [NSFont fontWithName:fName size:fSize];
    if (!pageNumberFont) pageNumberFont = [NSFont fontWithName:@"Helvetica-Bold" size:18.0];
    fName = [[self preferences] objectForKey:LyricFont];
    fSize = [[[self preferences] objectForKey:LyricFontSize] floatValue];
    lyricFont = [NSFont fontWithName:fName size:fSize];
    if (!lyricFont) lyricFont = [NSFont fontWithName:@"Helvetica" size:11.0];
    fName = [[self preferences] objectForKey:StaffFont];
    fSize = [[[self preferences] objectForKey:StaffFontSize] floatValue];
    staffFont = [NSFont fontWithName:fName size:fSize];
    if (!staffFont) staffFont = [NSFont fontWithName:@"Helvetica" size:12.0];
    fName = [[self preferences] objectForKey:DefaultTextFont];
    fSize = [[[self preferences] objectForKey:TextFontSize] floatValue];
    textFont = [NSFont fontWithName:fName size:fSize];
    if (!textFont) textFont = [NSFont fontWithName:@"Helvetica" size:16.0];
    fName = [[self preferences] objectForKey:TablatureFont];
    fSize = [[[self preferences] objectForKey:TablatureSize] floatValue];
    tablatureFont = [NSFont fontWithName:fName size:fSize];
    if (!tablatureFont) tablatureFont = [NSFont fontWithName:@"Helvetica-Bold" size:12.0];
    [textPreferences3 setStringValue:[pageNumberFont fontName]];
    [textPreferences4 setStringValue:[measureNumberFont fontName]];
    [textPreferences5 setStringValue:[staffFont fontName]];
    [textPreferences2 setStringValue:[lyricFont fontName]];
    [textPreferences1 setStringValue:[textFont fontName]];
    [textPreferences6 setStringValue:[tablatureFont fontName]];
    [textSizes3 setFloatValue:[pageNumberFont pointSize]];
    [textSizes4 setFloatValue:[measureNumberFont pointSize]];
    [textSizes5 setFloatValue:[staffFont pointSize]];
    [textSizes2 setFloatValue:[lyricFont pointSize]];
    [textSizes1 setFloatValue:[textFont pointSize]];
    [textSizes6 setFloatValue:[tablatureFont pointSize]];
    
    fValue = [[[self preferences] objectForKey:Compression] floatValue];
    if (fValue < 0.0 || fValue > 1.0) fValue = 0.4;

    iValue = [[[self preferences] objectForKey:NewCompression] intValue];
    if (iValue < 0 || iValue > 1000) iValue = 400;
    [compressionSlider setFloatValue:(iValue / 1000.0)];
    [compressionOutlet setFloatValue:(iValue / 1000.0)];

    fValue = [[[self preferences] objectForKey:FirstBeatPos] floatValue];
    if (fValue < 0.0 || fValue > 1.0) fValue = 0.6;

    iValue = [[[self preferences] objectForKey:NewFirstBeatPos] intValue];
    if (iValue < 0 || iValue > 1000) iValue = 600;
    [firstBeatPosOutlet setFloatValue:(iValue / 1000.0)];
    [firstBeatSlider setFloatValue:(iValue / 1000.0)];
    
    iValue = [[[self preferences] objectForKey:ClickChannel] intValue];
    if (iValue < 0 || iValue > 16) iValue = 9;
    [clickChannelOutlet  setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:MidiInputChannel] intValue];
    if (iValue < 0 || iValue > 16) iValue = 1;
    
    [inputChannelOutlet setIntValue:iValue];
    
    iValue = [[[self preferences] objectForKey:DefaultSoundType] intValue];
    if (iValue < 0 || iValue > 3) iValue = 2;
	if (iValue == 1) {
		iValue = 2;
		NSLog(@"switched from QT to Apple DLS...");
	}
    [soundWhatOutlet selectCellWithTag:iValue];
	
	bValue = [[[self preferences] objectForKey:AutoBeam] boolValue];
    [[autoOutlet cellAtRow:0 column:0] setState:bValue];
    bValue = [[[self preferences] objectForKey:AutoFormat] boolValue];
    [[autoOutlet cellAtRow:1 column:0] setState:bValue];
    bValue = [[[self preferences] objectForKey:ShowButtons] boolValue];
    [[autoOutlet cellAtRow:2 column:0] setState:bValue];
    iValue = [[[self preferences] objectForKey:DefaultFont] intValue];
    if (iValue < 0 || iValue > BRAVURA_FONT) iValue = SCRIABIN_FONT;
    [fontOutlet selectCellWithTag:iValue];
    defaultFont = iValue;
    iValue = [[[self preferences] objectForKey:LabelJustify] intValue];
    if (iValue < 0 || iValue > 1) iValue = 0;
    [labelJustOutlet selectCellWithTag:iValue];
    bValue = [[[self preferences] objectForKey:FormatLyrics] boolValue];
    [collideLyrics setState:bValue];
    bValue = [[[self preferences] objectForKey:FormatNotes] boolValue];
    [collideNotes setState:bValue];
    iValue = [[[self preferences] objectForKey:BeamThickness] intValue];
    if (iValue < 0 || iValue > 4) iValue = 2;
    [PSBThicknessOutlet selectCellWithTag:iValue];
    iValue = [[[self preferences] objectForKey:StaffThickness] intValue];
    if (iValue < 0 || iValue > 4) iValue = 2;
    [staffThicknessOutlet selectCellWithTag:iValue];
    iValue = [[[self preferences] objectForKey:BeamSpacing] intValue];
    if (iValue < 0 || iValue > 4) iValue = 2;
    [PSBSpacingOutlet selectCellWithTag:iValue];
    iValue = [[[self preferences] objectForKey:SlurThickness] intValue];
    if (iValue < 0 || iValue > 4) iValue = 2;
	[slurView setSlurThickness:iValue];
    fValue = [[[self preferences] objectForKey:SlurCurve] floatValue];
    if (fValue < 0.5 || fValue > 1.0) iValue = 0.8;
	[slurView setSlurCurve:fValue];
    
    bValue = [[[self preferences] objectForKey:JumpToVA] boolValue];
    [jumpToVAOutlet setState:bValue];
    
    fName = [[self preferences] objectForKey:Directory];
    if (fName) [directoryOutlet setStringValue:fName];
    bValue = [[[self preferences] objectForKey:LyricButtonOn] boolValue];
    [lyricButtonOutlet setState:bValue];
    bValue = [[[self preferences] objectForKey:PlaybackScroll] boolValue];
    [scrollOnPlaybackOutlet setState:bValue];
    bValue = [[[self preferences] objectForKey:FormatGraphicNotes] boolValue];
    [collideGraphicNotes setState:bValue];
    iValue = [[[self preferences] objectForKey:BreveType] intValue];
    if (iValue < 0 || iValue > 1) iValue = 0;
    [breveTypeOutlet selectCellWithTag:iValue];
    bValue = [[[self preferences] objectForKey:UsesFicta] boolValue];
    [usesFicta setState:bValue];
    
    bValue = [[[self preferences] objectForKey:DrawConductor] boolValue];
    [conductorStaff setState:bValue];
    iValue = [[[self preferences] objectForKey:DotPosition] intValue];
    if (iValue < 0 || iValue > 4) iValue = 2;
    [dotPositionOutlet selectCellWithTag:iValue];
    fValue = [[[self preferences] objectForKey:CustomViewSize] floatValue];
    if (fValue < 0.0 || fValue > 1000.0) fValue = 80.0;
    [customViewOutlet setFloatValue:fValue];
    [customViewSlider setIntValue:(int)fValue];
    iValue = [[[self preferences] objectForKey:CrescWidth] intValue];
    if (iValue < 0 || iValue > 4) iValue = 2;
    [crescThicknessOutlet selectCellWithTag:iValue];
    bValue = [[[self preferences] objectForKey:EditLyrics] boolValue];
    [editLyricsOutlet setState:bValue];
    bValue = [[[self preferences] objectForKey:FullPathName] boolValue];
    [fullPathNameOutlet setState:bValue];
    iValue = [[[self preferences] objectForKey:MeasurementUnit] intValue];
    if (iValue < 0 || iValue > 4) iValue = 0;
    [measurementUnitOutlet selectCellWithTag:iValue];
    measurementUnit = iValue;
    bValue = [[[self preferences] objectForKey:AntialiasingOn] boolValue];
    [antialiasingOutlet setState:bValue];
    float r, g, b;
    r = [[[self preferences] objectForKey:SelectionRed] floatValue];
    g = [[[self preferences] objectForKey:SelectionGreen] floatValue];
    b = [[[self preferences] objectForKey:SelectionBlue] floatValue];
    
    [selectionColour setColor:[NSColor colorWithCalibratedRed:(CGFloat)r green:(CGFloat)g blue:(CGFloat)b alpha:1.0]];
    
    openWindows = [[[self preferences] objectForKey:OpenWindows] intValue];
    bValue = [[[self preferences] objectForKey:UseQuickKeys] boolValue];
    [quickKeysOutlet setState:bValue];
    iValue = [[[self preferences] objectForKey:PaperSize] intValue];
    [paperSizeOutlet selectItemAtIndex:iValue];
    defaultPaperSize = iValue;
    iValue = [[[self preferences] objectForKey:FlagType] intValue];
    [flagOutlet selectCellWithTag:iValue];
    flagType = iValue;
    bValue = [[[self preferences] objectForKey:MidiInputOn] boolValue];
    [midiInputOn setState:bValue];
    
    midiMatrixSetting = [[[self preferences] objectForKey:MidiMatrixSetting] intValue];
    [[CONTROLLER midiPortMatrix] selectCellWithTag:midiMatrixSetting];
	
    iValue = [[[self preferences] objectForKey:FlashType] intValue];
    [flashTypeOutlet selectCellWithTag:iValue];
    fName = [[self preferences] objectForKey:LibraryPath];
    if (fName) [libraryPathOutlet setStringValue:fName];
    fName = [[self preferences] objectForKey:DictionaryPath];
    if (fName) [dictionaryPathOutlet setStringValue:fName];
    iValue = [[[self preferences] objectForKey:MNWhich] intValue];
    [prefMNWhich selectCellWithTag:iValue];
    iValue = [[[self preferences] objectForKey:MNEvery] intValue];
    [prefMNEvery setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:MNStyle] intValue];
    [prefMNStyle selectCellWithTag:iValue];
    iValue = [[[self preferences] objectForKey:MNBarline] intValue];
    [prefMNBarline selectCellWithTag:iValue];
    iValue = [[[self preferences] objectForKey:MNDistance] intValue];
    [prefMNDist setIntValue:iValue];
    [prefMNDistSlider setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:MNHorOff] intValue];
    [prefMNHorOff setIntValue:iValue];
    [prefMNHorSlider setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:MNType] intValue];
    [prefMNType selectCellWithTag:iValue];
    iValue = [[[self preferences] objectForKey:MNLocation] intValue];
    if (iValue >= 4) {
        [[prefMNLocation cellAtRow:2 column:0] setState:YES];
        iValue -= 4;
    }
    else [[prefMNLocation cellAtRow:2 column:0] setState:NO];
    if (iValue >= 2) {
        [[prefMNLocation cellAtRow:1 column:0] setState:YES];
        iValue -= 2;
    }
    else [[prefMNLocation cellAtRow:1 column:0] setState:NO];
    if (iValue) [[prefMNLocation cellAtRow:0 column:0] setState:YES];
    else [[prefMNLocation cellAtRow:0 column:0] setState:NO];
    fValue = [[[self preferences] objectForKey:LineWidth] floatValue];
    [lineWidthOutlet setFloatValue:fValue];
    [lineWidthSlider setFloatValue:fValue];
    iValue = [[[self preferences] objectForKey:StemLength] intValue];
    if (iValue < 0 || iValue > 6) iValue = 3;
    [stemLengthOutlet selectCellWithTag:iValue];
    
    iValue = [[[self preferences] objectForKey:MidiPort01] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:0 with:iValue];
    iValue = [[[self preferences] objectForKey:MidiPort02] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:1 with:iValue];
    iValue = [[[self preferences] objectForKey:MidiPort03] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:2 with:iValue];
    iValue = [[[self preferences] objectForKey:MidiPort04] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:3 with:iValue];
    iValue = [[[self preferences] objectForKey:MidiPort05] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:4 with:iValue];
    iValue = [[[self preferences] objectForKey:MidiPort06] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:5 with:iValue];
    iValue = [[[self preferences] objectForKey:MidiPort07] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:6 with:iValue];
    iValue = [[[self preferences] objectForKey:MidiPort08] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:7 with:iValue];
    iValue = [[[self preferences] objectForKey:MidiPort09] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:8 with:iValue];
    iValue = [[[self preferences] objectForKey:MidiPort10] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:9 with:iValue];
    iValue = [[[self preferences] objectForKey:MidiPort11] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:10 with:iValue];
    iValue = [[[self preferences] objectForKey:MidiPort12] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:11 with:iValue];
    iValue = [[[self preferences] objectForKey:MidiPort13] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:12 with:iValue];
    iValue = [[[self preferences] objectForKey:MidiPort14] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:13 with:iValue];
    iValue = [[[self preferences] objectForKey:MidiPort15] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:14 with:iValue];
    iValue = [[[self preferences] objectForKey:MidiPort16] intValue];
    if (iValue < 0 || iValue > 9) iValue = 0;
	[self setPortsAt:15 with:iValue];
    bValue = [[[self preferences] objectForKey:MultiPageDisplay] boolValue];
	[multiPageOutlet selectCellWithTag:bValue];
    bValue = [[[self preferences] objectForKey:MidiInBackground] boolValue];
	[backgroundMidiOutlet setState:bValue];
    bValue = [[[self preferences] objectForKey:MidiMono] boolValue];
    [midiMonoOutlet setState:bValue];
    bValue = [[[self preferences] objectForKey:PrintPatch] boolValue];
    [printPatchOutlet setState:bValue];
    bValue = [[[self preferences] objectForKey:PrintPedal] boolValue];
    [printPedalOutlet setState:bValue];
    iValue = [[[self preferences] objectForKey:TieType] intValue];
    [tieTypeOutlet selectCellWithTag:iValue];
    iValue = [[[self preferences] objectForKey:SlurType] intValue];
    [slurTypeOutlet selectCellWithTag:iValue];
    iValue = [[[self preferences] objectForKey:NewArtic0Vel] intValue];
    [[velocityOutlet cellAtRow:0 column:0] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:NewArtic1Vel] intValue];
    [[velocityOutlet cellAtRow:0 column:1] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:NewArtic2Vel] intValue];
    [[velocityOutlet cellAtRow:0 column:2] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:NewArtic3Vel] intValue];
    [[velocityOutlet cellAtRow:0 column:3] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:NewArtic4Vel] intValue];
    [[velocityOutlet cellAtRow:0 column:4] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:NewArtic5Vel] intValue];
    [[velocityOutlet cellAtRow:0 column:5] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:NewArtic6Vel] intValue];
    [[velocityOutlet cellAtRow:0 column:6] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:NewArtic7Vel] intValue];
    [[velocityOutlet cellAtRow:0 column:7] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:NewArtic8Vel] intValue];
    [[velocityOutlet cellAtRow:0 column:8] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:NewArtic9Vel] intValue];
    [[velocityOutlet cellAtRow:0 column:9] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:NewArtic10Vel] intValue];
    [[velocityOutlet cellAtRow:0 column:10] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:NewArtic11Vel] intValue];
    [[velocityOutlet cellAtRow:0 column:11] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:NewArtic12Vel] intValue];
    [[velocityOutlet cellAtRow:0 column:12] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:NewArtic13Vel] intValue];
    [[velocityOutlet cellAtRow:0 column:13] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:Artic0Dur] intValue];
    [[relDurOutlet cellAtRow:0 column:0] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:Artic1Dur] intValue];
    [[relDurOutlet cellAtRow:0 column:1] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:Artic2Dur] intValue];
    [[relDurOutlet cellAtRow:0 column:2] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:Artic3Dur] intValue];
    [[relDurOutlet cellAtRow:0 column:3] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:Artic4Dur] intValue];
    [[relDurOutlet cellAtRow:0 column:4] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:Artic5Dur] intValue];
    [[relDurOutlet cellAtRow:0 column:5] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:Artic6Dur] intValue];
    [[relDurOutlet cellAtRow:0 column:6] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:Artic7Dur] intValue];
    [[relDurOutlet cellAtRow:0 column:7] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:Artic8Dur] intValue];
    [[relDurOutlet cellAtRow:0 column:8] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:Artic9Dur] intValue];
    [[relDurOutlet cellAtRow:0 column:9] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:Artic10Dur] intValue];
    [[relDurOutlet cellAtRow:0 column:10] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:Artic11Dur] intValue];
    [[relDurOutlet cellAtRow:0 column:11] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:Artic12Dur] intValue];
    [[relDurOutlet cellAtRow:0 column:12] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:Artic13Dur] intValue];
    [[relDurOutlet cellAtRow:0 column:13] setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:DashDash] intValue];
    if (iValue > 8) iValue = 8;
    if (iValue < 0) iValue = 0;
    [dashDashOutlet setIntValue:iValue];
    [dashDashSlider setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:DashGap] intValue];
    if (iValue > 8) iValue = 8;
    if (iValue < 0) iValue = 0;
    [dashGapOutlet setIntValue:iValue];
    [dashGapSlider setIntValue:iValue];
    iValue = [[[self preferences] objectForKey:AccRule] intValue];
    [accidentalRuleOutlet selectCellWithTag:iValue];
    iValue = [[[self preferences] objectForKey:CrescLineThickness] intValue];
    [crescLineOutlet selectCellWithTag:iValue];
    bValue = [[[self preferences] objectForKey:UseShiftForButtons] boolValue];
    [useShiftForButtonsOutlet setState:bValue];
    iValue = [[[self preferences] objectForKey:TieRule] intValue];
	[tieRuleOutlet selectCellWithTag:iValue];
    iValue = [[[self preferences] objectForKey:BraceMethod] intValue];
	[braceMethodOutlet selectCellWithTag:iValue];
    iValue = [[[self preferences] objectForKey:SlurMethod] intValue];
    //	[slurMethodOutlet selectCellWithTag:iValue];
    iValue = [[[self preferences] objectForKey:TieLocation] intValue];
	[tieLocationOutlet selectCellWithTag:iValue];
    bValue = [[[self preferences] objectForKey:ShouldPlayMax] boolValue];
	[playMaxOutlet setState:bValue];
    bValue = [[[self preferences] objectForKey:ExtendedVABar] boolValue];
	[extendedVABarOutlet setState:bValue];
    iValue = [[[self preferences] objectForKey:BarlineType] intValue];
	[barlineTypeOutlet selectCellWithTag:iValue];
    controlPanelViews = [[[self preferences] objectForKey:ControlPanelViews] intValue];
    controlPanelVisible = [[[self preferences] objectForKey:ControlPanelVisible] intValue];
    editPanelViews = [[[self preferences] objectForKey:EditPanelViews] intValue];
    editPanelVisible = [[[self preferences] objectForKey:EditPanelVisible] intValue];
	
    //    iValue = [[[self preferences] objectForKey:DefaultSoundType] intValue];
    //	[soundWhatOutlet selectCellWithTag:iValue];
    
    [prefMNView drawMNumber:self];
    iValue = [[[self preferences] objectForKey:AutoSaveInterval] intValue];
	if (iValue < 1 || iValue > 60) iValue = 3;
	[autoSaveOutlet setIntValue:iValue];
	[self fixAutoSaveSlider:iValue];
    bValue = [[[self preferences] objectForKey:AutoSaveEnabled] boolValue];
	[autoSaveEnabledOutlet setState:bValue];
	musicPresets[0] = [[[self preferences] objectForKey:MusicPreset1] intValue];
	musicPresets[1] = [[[self preferences] objectForKey:MusicPreset2] intValue];
	musicPresets[2] = [[[self preferences] objectForKey:MusicPreset3] intValue];
	musicPresets[3] = [[[self preferences] objectForKey:MusicPreset4] intValue];
	musicPresets[4] = [[[self preferences] objectForKey:MusicPreset5] intValue];
	structurePresets[0] = [[[self preferences] objectForKey:StructurePreset1] intValue];
	structurePresets[1] = [[[self preferences] objectForKey:StructurePreset2] intValue];
	structurePresets[2] = [[[self preferences] objectForKey:StructurePreset3] intValue];
	structurePresets[3] = [[[self preferences] objectForKey:StructurePreset4] intValue];
	structurePresets[4] = [[[self preferences] objectForKey:StructurePreset5] intValue];
	netSocketsOpen = [[[self preferences] objectForKey:NetSocket] intValue];
	followMethod = [[[self preferences] objectForKey:FollowMethod] intValue];
	activityMonitor = [[[self preferences] objectForKey:ActivityMonitor] boolValue];
	externalReverb = [[[self preferences] objectForKey:ExternalReverb] boolValue];
	sendBeatData = [[[self preferences] objectForKey:SendBeatData] boolValue];
	iValue = [[[self preferences] objectForKey:DLSPlayer] intValue];
	[dlsPlayerOutlet selectCellWithTag:iValue];
	iValue = [[[self preferences] objectForKey:QuarterToneType] intValue];
	[quarterToneOutlet selectCellWithTag:iValue];
	midiRecorderTuplets = [[[self preferences] objectForKey:MidiRecorderTuplets] intValue];
	bValue = [[[self preferences] objectForKey:@"ASHeader"] intValue];
	[asIncludeHeader setState:bValue];
	iValue = [[[self preferences] objectForKey:@"ASVerbose"] intValue];
	[asVerboseOutlet selectCellWithTag:iValue];
	iValue = [[[self preferences] objectForKey:@"ASExtractFrom"] intValue];
	[asExtractFromOutlet selectCellWithTag:iValue];
	iValue = [[[self preferences] objectForKey:@"ASExtractStaff"] intValue];
	[asExtractStaffOutlet setIntValue:iValue];
	iValue = [[[self preferences] objectForKey:@"ASExtractStaves"] intValue];
	[asExtractStavesOutlet setIntValue:iValue];
	iValue = [[[self preferences] objectForKey:ToolOrder] intValue];
	[toolOrderOutlet selectCellWithTag:iValue];
	iValue = [[[self preferences] objectForKey:RestStemType] intValue];
	[restStemTypeOutlet selectCellWithTag:iValue];
	iValue = [[[self preferences] objectForKey:RestStemSetting] intValue];
	[restStemSettingOutlet setIntValue:iValue];
	bValue = [[[self preferences] objectForKey:ReduceTuplets] boolValue];
	[reduceTupletOutlet setState:bValue];
	bValue = [[[self preferences] objectForKey:UniformTieHeight] boolValue];
	[uniformTieHeightOutlet setState:bValue];
	fValue = [[[self preferences] objectForKey:DurationThickness] floatValue];
	[durationThicknessOutlet setFloatValue:fValue];
	iValue = [[[self preferences] objectForKey:SlurPosition] intValue];
	[slurPositionOutlet selectCellWithTag:iValue];
	iValue = [[[self preferences] objectForKey:EventJumps] intValue];
	[[CONTROLLER eventJumpsOutlet] setIntValue:iValue];
	[[PLAYER netConnector] setEventJumps:iValue];
	iValue = [[[self preferences] objectForKey:EventErrors] intValue];
	[[CONTROLLER eventErrorsOutlet] setIntValue:iValue];
	bValue = [[[self preferences] objectForKey:IncludeRestsInBeams] boolValue];
	[includeRestsOutlet setState:bValue];
	iValue = [[[self preferences] objectForKey:ScoreDurations] intValue];
	[scoreDurationOutlet selectCellWithTag:iValue];
	networkInputProtocol = [[[self preferences] objectForKey:NetworkInput] intValue];
	networkOutputProtocol = [[[self preferences] objectForKey:NetworkOutput] intValue];
	iValue = [[[self preferences] objectForKey:UnderscorePosition] intValue];
	[underscoreSlider setIntValue:iValue];
	iValue = [[[self preferences] objectForKey:DashLength] intValue];
	[dashLengthSlider setIntValue:iValue];
	iValue = [[[self preferences] objectForKey:DashType] intValue];
	[dashTypeOutlet selectCellWithTag:iValue];
	bValue = [[[self preferences] objectForKey:AutoTimeSig] boolValue];
	[autoTimeSigOutlet setState:bValue];
	bValue = [[[self preferences] objectForKey:AutoKeySig] boolValue];
	[autoKeySigOutlet setState:bValue];
	bValue = [[[self preferences] objectForKey:UseRationals] boolValue];
	[asUseRationalsOutlet setState:bValue];
	bValue = [[[self preferences] objectForKey:PlaysDynamics] boolValue];
	[[CONTROLLER interpretDynamicsOutlet] setState:bValue];
	bValue = [[[self preferences] objectForKey:PerformanceMode] boolValue];
	[performanceModeOutlet setState:bValue];
	bValue = [[[self preferences] objectForKey:ColourVoices] boolValue];
	[colourVoicesOutlet setState:bValue];
	bValue = [[[self preferences] objectForKey:TransparentDuration] boolValue];
	[transparentDurationOutlet setState:bValue];
	bValue = [[[self preferences] objectForKey:MetronomeFlash] boolValue];
	[metronomeFlashOutlet setState:bValue];
	bValue = [[[self preferences] objectForKey:PlaysTrill] boolValue];
	[[CONTROLLER performTrillsOutlet] setState:bValue];
	bValue = [[[self preferences] objectForKey:PlaysTremolo] boolValue];
	[[CONTROLLER performTremoloOutlet] setState:bValue];
	bValue = [[[self preferences] objectForKey:PlaysTremoloBeam] boolValue];
	[[CONTROLLER performTremoloBeamOutlet] setState:bValue];
	bValue = [[[self preferences] objectForKey:PlaysGlissando] boolValue];
	[[CONTROLLER performGlissandoOutlet] setState:bValue];
	
	NSMatrix *matrix = [CONTROLLER volumeMatrix];
	iValue = [[[self preferences] objectForKey:@"Volume0"] intValue];
	[[matrix cellAtRow:0 column:0] setIntValue:iValue];
	iValue = [[[self preferences] objectForKey:@"Volume1"] intValue];
	[[matrix cellAtRow:0 column:1] setIntValue:iValue];
	iValue = [[[self preferences] objectForKey:@"Volume2"] intValue];
	[[matrix cellAtRow:0 column:2] setIntValue:iValue];
	iValue = [[[self preferences] objectForKey:@"Volume3"] intValue];
	[[matrix cellAtRow:0 column:3] setIntValue:iValue];
	iValue = [[[self preferences] objectForKey:@"Volume4"] intValue];
	[[matrix cellAtRow:0 column:4] setIntValue:iValue];
	iValue = [[[self preferences] objectForKey:@"Volume5"] intValue];
	[[matrix cellAtRow:0 column:5] setIntValue:iValue];
	iValue = [[[self preferences] objectForKey:@"Volume6"] intValue];
	[[matrix cellAtRow:0 column:6] setIntValue:iValue];
	iValue = [[[self preferences] objectForKey:@"Volume7"] intValue];
	[[matrix cellAtRow:0 column:7] setIntValue:iValue];
    
    fName = [[self preferences] objectForKey:OMPath];
    if (fName) [omPathOutlet setStringValue:fName];
    
    iValue = [[[self preferences] objectForKey:PitchBendRange] intValue];
    if (iValue > 24 || iValue < 0) iValue = 12;
    [[CONTROLLER pitchBendRangeOutlet] setIntValue:iValue];
    bValue = [[[self preferences] objectForKey:UsePitchBend] boolValue];
    [[CONTROLLER allowPitchBendOutlet] setState:bValue];
    iValue = [[[self preferences] objectForKey:DynamicSteps] intValue];
    [dynamicStepsOutlet setIntValue:iValue];
    bValue = [[[self preferences] objectForKey:ShouldAlignDynamics] boolValue];
    [shouldAlignDynamicsOutlet setState:bValue];
   bValue = [[[self preferences] objectForKey:@"MoveToGraphicNotes"] boolValue];
   [moveToGraphicNotesOutlet setState:bValue];
    bValue = [[[self preferences] objectForKey:ShowPopups] boolValue];
    [showPopups setState:bValue];
    bValue = [[[self preferences] objectForKey:UseNeumes] boolValue];
    [neumeOutlet setState:bValue];
    bValue = [[[self preferences] objectForKey:ColourNotes] boolValue];
    [colourNotesOutlet setState:bValue];
    bValue = [[[self preferences] objectForKey:SmoothPlaybackCursor] boolValue];
    [smoothPlaybackOutlet setState:bValue];
}
/*********************************/
- (void)checkFonts
{
    BOOL foundSonata = NO;
    BOOL foundScriabin = NO;
    BOOL foundPetrucci = NO;
    BOOL foundEngraver = NO;
    BOOL foundJazz = NO;
    BOOL foundMaestro = NO;
    BOOL foundMaestroWide = NO;
    BOOL foundOpus = NO;
    BOOL foundInkpen = NO;
    BOOL foundSwing = NO;
    BOOL foundSonataStd = NO;
    BOOL foundOldScriabin = NO;
    BOOL foundBroadway = NO;
	BOOL foundVienna = NO;
    BOOL foundBravura = NO;
    NSString *theFont;
    NSArray *theFonts = [[NSFontManager sharedFontManager] availableFonts];
    NSInteger numFonts = [theFonts count];
    int index = 0;
    while (index < numFonts){
        theFont = [theFonts objectAtIndex:index];
        if ([theFont isEqualToString:@"Sonata"]) foundSonata = YES;
        if ([theFont isEqualToString:@"Scriabin"]) foundScriabin = YES;
        if ([theFont isEqualToString:@"Petrucci"]) foundPetrucci = YES;
        if ([theFont isEqualToString:@"EngraverFontSet"]) foundEngraver = YES;
        if ([theFont isEqualToString:@"Jazz"]) foundJazz = YES;
        if ([theFont isEqualToString:@"Maestro"]) foundMaestro = YES;
        if ([theFont isEqualToString:@"MaestroWide"]) foundMaestroWide = YES;
        if ([theFont isEqualToString:@"Opus"]) foundOpus = YES;
        if ([theFont isEqualToString:@"Inkpen2"]) foundInkpen = YES;
        if ([theFont isEqualToString:@"Swing"]) foundSwing = YES;
        if ([theFont isEqualToString:@"SonataStd"]) foundSonataStd = YES;
        if ([theFont isEqualToString:@"Scriabin6"]) foundOldScriabin = YES;
        if ([theFont isEqualToString:@"Broadway Copyist"]) foundBroadway = YES;
        if ([theFont isEqualToString:@"Vienna"]) foundVienna = YES;
        if ([theFont isEqualToString:@"Bravura"]) foundBravura = YES;
        index++;
    }
    if (foundSonata && foundScriabin && foundPetrucci && foundEngraver && foundJazz && foundMaestro && foundMaestroWide && foundOpus && foundInkpen && foundSwing && foundSonataStd && foundOldScriabin
        && foundBroadway && foundVienna & foundBravura)  return;
    if (!foundSonata && !foundScriabin && !foundPetrucci && !foundEngraver && !foundJazz &&
        !foundMaestro && !foundMaestroWide && !foundOpus && !foundInkpen && !foundSwing && !foundSonataStd && !foundOldScriabin && !foundBroadway && !foundVienna && !foundBravura) {
            NSAlert *alert = [[NSAlert alloc] init];
            [alert setMessageText:@"Alert"];
            [alert setInformativeText:NOFONT_STRING];
            [alert addButtonWithTitle:OK_STRING];
            [alert addButtonWithTitle:QUIT];
            [alert setAlertStyle:NSAlertStyleWarning];
           NSModalResponse returnCode = [alert runModal];
           if (returnCode == NSAlertFirstButtonReturn) {
               [NSApp terminate:NSApp];
               return;
           }
    }
    if (!foundSonata) [[fontOutlet cellAtRow:SONATA_FONT column:0] setEnabled:NO];
    if (!foundScriabin) [[fontOutlet cellAtRow:SCRIABIN_FONT column:0] setEnabled:NO];
    if (!foundPetrucci) [[fontOutlet cellAtRow:PETRUCCI_FONT column:0] setEnabled:NO];
    if (!foundEngraver) [[fontOutlet cellAtRow:ENGRAVER_FONT column:0] setEnabled:NO];
    if (!foundJazz) [[fontOutlet cellAtRow:JAZZ_FONT column:0] setEnabled:NO];
    if (!foundMaestro) [[fontOutlet cellAtRow:MAESTRO_FONT column:0] setEnabled:NO];
    if (!foundMaestroWide) [[fontOutlet cellAtRow:MAESTROWIDE_FONT column:0] setEnabled:NO];
    if (!foundOpus) [[fontOutlet cellAtRow:OPUS_FONT column:0] setEnabled:NO];
    if (!foundInkpen) [[fontOutlet cellAtRow:INKPEN_FONT column:0] setEnabled:NO];
    if (!foundSwing) [[fontOutlet cellAtRow:SWING_FONT column:0] setEnabled:NO];
    if (!foundSonataStd) [[fontOutlet cellAtRow:SONATASTD_FONT column:0] setEnabled:NO];
    if (!foundOldScriabin) [[fontOutlet cellAtRow:OLDSCRIABIN_FONT column:0] setEnabled:NO];
    if (!foundBroadway) [[fontOutlet cellAtRow:BROADWAY_FONT column:0] setEnabled:NO];
    if (!foundVienna) [[fontOutlet cellAtRow:VIENNA_FONT column:0] setEnabled:NO];
    if (!foundBravura) [[fontOutlet cellAtRow:BRAVURA_FONT column:0] setEnabled:NO];
}
/***************************/
- (void)changePNumFont:sender
{
    pageNumberFont = [[NSFontManager sharedFontManager] convertFont:pageNumberFont];
    [textPreferences3 setStringValue:[pageNumberFont fontName]];
    [textSizes3 setFloatValue:[pageNumberFont pointSize]];
}
/***************************/
- (void)changeMNumFont:sender
{
    measureNumberFont = [[NSFontManager sharedFontManager] convertFont:measureNumberFont];
    [textPreferences4 setStringValue:[measureNumberFont fontName]];
    [textSizes4 setFloatValue:[measureNumberFont pointSize]];
}
/*******************************/
- (void)changeTheStaffFont:sender
{
    staffFont = [[NSFontManager sharedFontManager] convertFont:staffFont];
    [textPreferences5 setStringValue:[staffFont fontName]];
    [textSizes5 setFloatValue:[staffFont pointSize]];
}
/*******************************/
- (void)changeTheLyric:sender
{
    lyricFont = [[NSFontManager sharedFontManager] convertFont:lyricFont];
    [textPreferences2 setStringValue:[lyricFont fontName]];
    [textSizes2 setFloatValue:[lyricFont pointSize]];
}
/***************************/
- (void)changeTextFont:sender
{
    textFont = [[NSFontManager sharedFontManager] convertFont:textFont];
    [textPreferences1 setStringValue:[textFont fontName]];
    [textSizes1 setFloatValue:[textFont pointSize]];
}
/***************************/
- (void)changeTabFont:sender
{
    tablatureFont = [[NSFontManager sharedFontManager] convertFont:tablatureFont];
    [textPreferences6 setStringValue:[tablatureFont fontName]];
    [textSizes1 setFloatValue:[tablatureFont pointSize]];
}
/*********************************/
- (void)changeMeasurementUnit:sender
{
    [CONTROLLER setMeasureUnits:(int)[sender selectedTag]];
}
/*********************************/
- (void)updateMeasurementUnit
{
    [measurementUnitOutlet selectCellWithTag:measurementUnit];
}
/*********************************/
- (void)setOpenWindows:(int)newCode
{
    openWindows = newCode;
    [displayedValues setObject:[NSNumber numberWithInt:openWindows] forKey:OpenWindows];
    [self commitDisplayedValues];
}
/*********************************/
- (void)setDefaultPaperSize:sender
{
    defaultPaperSize = (int)[sender selectedTag];
}
/*********************************/
- (BOOL)shouldFormatLyrics { return [(NSButton *)collideLyrics state]; }
- (BOOL)shouldCountGraphicNotes { return [(NSButton *)collideGraphicNotes state]; }
- (BOOL)shouldFormatNotes { return [(NSButton *)collideNotes state]; }
- (int)breveType { return (int)[breveTypeOutlet selectedTag]; }
- (BOOL)shouldDrawConductor{ return [(NSButton *)conductorStaff state]; }
- (int)dotPosition { return (int)[dotPositionOutlet selectedTag]; }

//- (int)getSlurThickness { return [PSSThicknessOutlet selectedTag]; }
/*********************************/
- (int)getSlurThickness
{
	if (!slurView) return 0;
	else return [slurView slurThicknessIndex];
}
/*********************************/
- (float)getSlurCurve
{
	if (!slurView) return 0.8;
	else return [slurView slurCurve];
}
/*********************************/
- (int)getBeamThickness { return (int)[PSBThicknessOutlet selectedTag]; }
- (int)getBeamSpacing { return (int)[PSBSpacingOutlet selectedTag]; }
- (int)getStaffThickness { return (int)[staffThicknessOutlet selectedTag]; }
- (BOOL)lyricButtonOn{ return [(NSButton *)lyricButtonOutlet state]; }
- (int)flagType { return flagType; }

/*******************************/
- (NSFont *)measureNumberFont { return measureNumberFont; }
- (NSFont *)pageNumberFont { return pageNumberFont; }
- (NSFont *)staffFont  { return staffFont; }
- (NSFont *)lyricFont  { return lyricFont; }
- (NSFont *)textFont { return textFont; }
- (id)autoOutlet { return autoOutlet; }
- (id)clickChannelOutlet { return clickChannelOutlet; }
- (id)compressionOutlet { return compressionOutlet; }
- (id)customViewOutlet { return customViewOutlet; }
- (id)directoryOutlet { return directoryOutlet; }
- (id)editLyricsOutlet { return editLyricsOutlet; }
- (id)firstBeatPosOutlet { return firstBeatPosOutlet; }
- (id)hotButton129 { return hotButton129; }
- (id)hotButton132 { return hotButton132; }
- (id)inputChannelOutlet { return inputChannelOutlet; }
- (id)jumpToVAOutlet { return jumpToVAOutlet; }
- (id)scrollOnPlaybackOutlet { return scrollOnPlaybackOutlet; }
- (id)labelJustOutlet { return labelJustOutlet; }
- (id)midiMonoOutlet { return midiMonoOutlet; }

- (id)soundWhatOutlet { return soundWhatOutlet; }
- (id)usesFicta { return usesFicta; }
- (BOOL)useFullPathName { return [(NSButton *)fullPathNameOutlet state];}
- (id) prefsPanel { return prefsPanel; }
- (id)antialiasingOutlet { return antialiasingOutlet; }
- (int)openWindows { return openWindows; }
- (BOOL)useQuickKeys { return [(NSButton *)quickKeysOutlet state]; }
- (int)defaultPaperSize { return defaultPaperSize; }
- (id)midiInputOn { return midiInputOn; }
//1.932

/******************************/
- (int)midiMatrixSetting
{
    return midiMatrixSetting;
}
/******************************/
- (void)setMidiMatrixSetting:(int)value
{
    midiMatrixSetting = value;
}

/******************************/
- (int)quicktimeBank { return quicktimeBank; }
/******************************/
- (int)getPortsAt:(int)index
{
	return [CONTROLLER getPortsAt:index];
}
/******************************/
- (int)getEnabledPortsAt:(int)index
{
	return [CONTROLLER getEnabledPortsAt:index];
}
/******************************/
- (void)setPortsAt:(int)index with:(int)value
{
	[CONTROLLER setPortsAt:index with:value];
}
/******************************/
- (void)changeFont:(id)sender
{
    [CONTROLLER changeFont:sender];
}
/*********************************/
- (void)passDLSDefault:sender
{
    NSString *str;
	int number, bank;
    int newPatch = [sender intValue];
    str = [[CONTROLLER dlsController] instrumentNameAtPatch:newPatch inModule:0];
	number = [[CONTROLLER dlsController] instrumentNumberAtPatch:newPatch inModule:0];
 	bank = [[CONTROLLER dlsController] instrumentBankAtPatch:newPatch inModule:0];
    [dlsNumberOutlet setIntValue:number];
    [dlsBankOutlet setIntValue:bank];
    [dlsNameOutlet setStringValue:str];
}
/*********************************/
- (void)setDLSDefault:sender
{
    int slider = [dlsSlider intValue];
    [CONTROLLER setAllDLSPatches:slider];
}
/*********************************/
- (int)defaultDLSInstrument
{
    return [dlsNumberOutlet intValue];
}
/*********************************/
- (void)loadFontsFromScore:sender
{
    NSFont *theFont;
    ScoreView *score = SCORE;
    if (score) {
        theFont = [score pageNumberFont];
        if (theFont) {
            [textPreferences3 setStringValue:[theFont fontName]];
            [textSizes3 setFloatValue:[theFont pointSize]];
            pageNumberFont = theFont;
        }
        theFont = [score measureNumberFont];
        if (theFont) {
            [textPreferences4 setStringValue:[theFont fontName]];
            [textSizes4 setFloatValue:[theFont pointSize]];
            measureNumberFont = theFont;
        }
        theFont = [score setupFont];
        if (theFont) {
            [textPreferences5 setStringValue:[theFont fontName]];
            [textSizes5 setFloatValue:[theFont pointSize]];
            staffFont = theFont;
        }
        theFont = [score lyricFont];
        if (theFont) {
            [textPreferences2 setStringValue:[theFont fontName]];
            [textSizes2 setFloatValue:[theFont pointSize]];
            lyricFont = theFont;
        }
        theFont = [score textFont];
        if (theFont) {
            [textPreferences1 setStringValue:[theFont fontName]];
            [textSizes1 setFloatValue:[theFont pointSize]];
            textFont = theFont;
        }
        [fontView display];
        [prefMNView drawMNumber:self];
    }
}
/*********************************/
- (void)setLibraryLocation:sender // really choose library location...
{
    NSString *path = [CONTROLLER chooseLibrary];
    if (path) [libraryPathOutlet setStringValue:[path stringByStandardizingPath]];
}
/*********************************/
- (void)setDictionaryLocation:sender  // really choose library locations...
{
    NSString *path = [CONTROLLER chooseDictionary];
    if (path) [dictionaryPathOutlet setStringValue:[path stringByStandardizingPath]];
}
/*********************************/
- (NSString *)dictionaryPath
{
    return [[dictionaryPathOutlet stringValue] stringByStandardizingPath];
}
/*********************************/
- (NSString *)libraryPath
{
    return [[libraryPathOutlet stringValue] stringByStandardizingPath];
}
/*********************************/
- (int)flashType
{
    return (int)[flashTypeOutlet selectedTag];
}
/*********************************/
- (id)prefMNHorOff{ return prefMNHorOff; }
- (id)prefMNDist{ return prefMNDist; }
- (id)prefMNEvery{ return prefMNEvery; }
- (id)prefMNStyle{ return prefMNStyle; }
- (id)prefMNBarline{ return prefMNBarline; }
- (id)prefMNWhich{ return prefMNWhich; }
- (id)prefMNLocation{ return prefMNLocation; }
- (id)prefMNView{ return prefMNView; }
- (id)prefMNType{ return prefMNType; }
- (float)defaultLineWidth { return [lineWidthOutlet floatValue]; }
// 1.955
/*********************************/
- (float)defaultStemLength
{
    NSInteger stem = [stemLengthOutlet selectedTag];
    if (stem > 7 || stem < 0 ) return 7.0;
    else return (float)(stem + 4);
}
/*********************************/
- (NSFont *)tablatureFont { return tablatureFont; }
- (BOOL)autoBeam { return [(NSButton *)[autoOutlet cellAtRow:0 column:0] state]; }
- (BOOL)multiPageDisplay{ return (int)[multiPageOutlet selectedTag]; }
- (BOOL)receiveMidiInBackground { return [(NSButton *)backgroundMidiOutlet state]; }
- (BOOL)shouldPrintPatches { return [(NSButton *)printPatchOutlet state]; }
- (BOOL)shouldPrintPedals { return [(NSButton *)printPedalOutlet state]; }
- (int)tieType { return (int)[tieTypeOutlet selectedTag]; }
- (int)slurType { return (int)[slurTypeOutlet selectedTag]; }
/*********************************/
/*********************************/
- (int)velocityForArtic:(int)articType
{
    int vel;
    int index = articType - ART_ACCENT;
    if (articType > ART_SPIKE) index += 2;
    if (articType == ART_LV) index = 5;
    else if (articType == ART_ACCLV) index = 6;
    else if (articType == ART_TENLV) index = 12;
    else if (articType == ART_HATLV) index = 13;
    vel = [[velocityOutlet cellAtRow:0 column:index] intValue];
	if (vel > 127) vel = 127;
    return vel;
}
/*********************************/
- (int)newVelocityForArtic:(int)articType
{
    int add;
    int index = articType - ART_ACCENT;
    if (articType > ART_SPIKE) index += 2;
    if (articType == ART_LV) index = 5;
    else if (articType == ART_ACCLV) index = 6;
    else if (articType == ART_TENLV) index = 12;
    else if (articType == ART_HATLV) index = 13;
    add = [[velocityOutlet cellAtRow:0 column:index] intValue];
    return add;
}
/*********************************/
- (float)relDurForArtic:(int)articType
{
    int index = articType - ART_ACCENT;
    if (articType > ART_SPIKE) index += 2;
    if (articType == ART_LV) index = 5;
    else if (articType == ART_ACCLV) index = 6;
    else if (articType == ART_TENLV) index = 12;
    else if (articType == ART_HATLV) index = 13;
    return ((float)([[relDurOutlet cellAtRow:0 column:index] intValue])) * .01;
}
/*********************************/
- (int)dashDash { return [dashDashOutlet intValue]; }
- (int)dashGap { return [dashGapOutlet intValue]; }
- (int)accidentalRule { return (int)[accidentalRuleOutlet selectedTag]; }
/*********************************/
- (void)applyAccidentalRule:sender
{
    [CONTROLLER applyAccRule:(int)[accidentalRuleOutlet selectedTag]];
}
/*********************************/
// will be divided by pointsize
float crescOptions[5] = {72.0, 60.0, 48.0, 36.0, 24.0};
//float crescOptions[5] = {48.0, 42.0, 36.0, 30.0, 24.0};

- (float)crescWidth { return (float)[crescThicknessOutlet selectedTag] * 0.5 + 1.0; };
- (float)crescLineThickness { return crescOptions[[crescLineOutlet selectedTag]]; }
- (id)useShiftForButtonsOutlet { return useShiftForButtonsOutlet; }
- (int)tieRule { return (int)[tieRuleOutlet selectedTag]; }
- (int)braceMethod { return (int)[braceMethodOutlet selectedTag]; }
//- (int)slurMethod { return [slurMethodOutlet selectedTag]; }
- (int)slurMethod { return HOOS_SLUR; }
- (int)tieLocation { return (int)[tieLocationOutlet selectedTag]; }
- (id)playMaxOutlet { return playMaxOutlet; }
- (int)barlineType { return (int)[barlineTypeOutlet selectedTag]; }
- (int)controlPanelViews { return controlPanelViews; }
- (int)controlPanelVisible { return controlPanelVisible; }
- (int)editPanelViews { return editPanelViews; }
- (int)editPanelVisible { return editPanelVisible; }
/*********************************/
- (void)setControlPanelViews:(int)value
{
	controlPanelViews = value;
    [displayedValues setObject:[NSNumber numberWithInt:controlPanelViews] forKey:ControlPanelViews];
}
/*********************************/
- (void)setControlPanelVisible:(int)value
{
	controlPanelVisible = value;
    [displayedValues setObject:[NSNumber numberWithInt:controlPanelVisible] forKey:ControlPanelVisible];
}
/*********************************/
- (void)setEditPanelViews:(int)value
{
	editPanelViews = value;
    [displayedValues setObject:[NSNumber numberWithInt:editPanelViews] forKey:EditPanelViews];
}
/*********************************/
- (void)setEditPanelVisible:(int)value
{
	editPanelVisible = value;
    [displayedValues setObject:[NSNumber numberWithInt:editPanelVisible] forKey:EditPanelVisible];
}
/*********************************/
- (void)setControlPanels:(int)cCode :(int)cVCode :(int)eCode :(int)eVCode
{
    controlPanelViews = cCode;
    controlPanelVisible = cVCode;
    editPanelViews = eCode;
    editPanelVisible = eVCode;
    [displayedValues setObject:[NSNumber numberWithInt:controlPanelViews] forKey:ControlPanelViews];
    [displayedValues setObject:[NSNumber numberWithInt:controlPanelVisible] forKey:ControlPanelVisible];
    [displayedValues setObject:[NSNumber numberWithInt:editPanelViews] forKey:EditPanelViews];
    [displayedValues setObject:[NSNumber numberWithInt:editPanelVisible] forKey:EditPanelVisible];
    [self commitDisplayedValues];
}
/*********************************/
- (id)slurView { return slurView; }
/*********************************/
static int autoSaveValues[8] = {1,2,3,5,10,15,30,60};
/*********************************/
- (void)updateAutoSaveTime:(id)sender
{
	int iValue = [sender intValue];
	if (iValue > 7 || iValue < 0) iValue = 3;
	[autoSaveOutlet setIntValue:autoSaveValues[iValue]];
}
/*********************************/
- (int)autoSaveInterval { return [autoSaveOutlet intValue]; }
- (BOOL)autoSaveEnabled { return [(NSButton *)autoSaveEnabledOutlet state]; }
/*********************************/
- (void)fixAutoSaveSlider:(int)iValue
{
	switch(iValue) {
		case 1: [autoSaveSlider setIntValue:0]; break;
		case 2: [autoSaveSlider setIntValue:1]; break;
		case 3: [autoSaveSlider setIntValue:2]; break;
		case 5: [autoSaveSlider setIntValue:3]; break;
		case 10: [autoSaveSlider setIntValue:4]; break;
		case 15: [autoSaveSlider setIntValue:5]; break;
		case 30: [autoSaveSlider setIntValue:6]; break;
		case 60: [autoSaveSlider setIntValue:7]; break;
		default: [autoSaveSlider setIntValue:3]; break;
	}
}
/*********************************/
- (int)getMusicPreset:(int)index { return musicPresets[index]; }
- (int)getStructurePreset:(int)index { return structurePresets[index]; }
- (void)setMusicPreset:(int)index to:(int)value { musicPresets[index] = value; }
- (void)setStructurePreset:(int)index to:(int)value { structurePresets[index] = value; }
/*********************************/
- (int)netSocketsOpen { return netSocketsOpen; }
- (int)followMethod { return followMethod; }
- (BOOL)activityMonitor { return activityMonitor; }
/*********************************/
- (int)networkInputProtocol
{
	return networkInputProtocol;
}
/*********************************/
- (void)setNetworkInputProtocol:(int)newMethod
{
	networkInputProtocol = newMethod;
	[displayedValues setObject:[NSNumber numberWithInt:networkInputProtocol] forKey:NetworkInput];
}
/*********************************/
- (int)networkOutputProtocol
{
	return networkOutputProtocol;
}
/*********************************/
- (void)setNetworkOutputProtocol:(int)newMethod
{
	networkOutputProtocol = newMethod;
	[displayedValues setObject:[NSNumber numberWithInt:networkOutputProtocol] forKey:NetworkOutput];
}
/*********************************/
- (void)setFollowMethod:(int)method
{
	followMethod = method;
    [displayedValues setObject:[NSNumber numberWithInt:followMethod] forKey:FollowMethod];
}
/*********************************/
- (void)setActivityMonitor:(BOOL)activity
{
	activityMonitor = activity;
    [displayedValues setObject:[NSNumber numberWithBool:activityMonitor] forKey:ActivityMonitor];
}

/*********************************/
- (void)setNetSocketsOpen:(int)newCode
{
    netSocketsOpen = newCode;
    [displayedValues setObject:[NSNumber numberWithInt:netSocketsOpen] forKey:NetSocket];
    [self commitDisplayedValues];
}
/*********************************/
- (BOOL)externalReverb { return externalReverb; }
- (void)setExternalReverb:(BOOL)yesOrNo
{
	externalReverb = yesOrNo;
    [displayedValues setObject:[NSNumber numberWithBool:externalReverb] forKey:ExternalReverb];
}
/*********************************/
- (void)setReverbMix:(int)rMix
{
	[displayedValues setObject:[NSNumber numberWithInt:rMix] forKey:ReverbMix];
}
/*********************************/
- (void)setReverbType:(int)rType
{
	[displayedValues setObject:[NSNumber numberWithInt:rType] forKey:ReverbType];
}
/*********************************/
- (int)getReverbType
{
	return [[[self preferences] objectForKey:ReverbType] intValue];
}
/*********************************/
- (int)getReverbMix
{
	return [[[self preferences] objectForKey:ReverbMix] intValue];
}
/*********************************/
- (void)changeMidiInput:(id)sender
{
    [PLAYER stopKeyboardPlayer];
    [PLAYER startKeyboardPlayer];
}
/*********************************/
- (NSMatrix *)dlsPlayerOutlet
{
    return dlsPlayerOutlet;
}
/*********************************/
- (int)quarterToneType
{
	return (int)[quarterToneOutlet selectedTag];
}
/*********************************/
- (void)passMidiRecorderTuplets:(int)value
{
	midiRecorderTuplets = value;
}
/*********************************/
- (int)getMidiRecorderTuplets { return midiRecorderTuplets; }
/*********************************/
- (int)asVerbose { return (int)[(NSButton *)asVerboseOutlet selectedTag]; }
- (BOOL)asIncludeHeader { return [(NSButton *)asIncludeHeader state]; }
- (int)asExtractFrom { return (int)[(NSButton *)asExtractFromOutlet selectedTag]; }
- (int)asWhichStaff { return [asExtractStaffOutlet intValue]; }
- (int)asTopStaves { return [asExtractStavesOutlet intValue]; }
- (int)toolOrder { return (int)[toolOrderOutlet selectedTag]; }
- (int)restStemType { return (int)[restStemTypeOutlet selectedTag]; }
- (int)restStemLength { return [restStemSettingOutlet intValue]; }
- (BOOL)reduceTuplets { return [(NSButton *)reduceTupletOutlet state]; }
- (BOOL)uniformTieHeight{ return [(NSButton *)uniformTieHeightOutlet state]; }
- (float)durationThickness { return [durationThicknessOutlet floatValue]; }
- (int)slurPosition { return (int)[slurPositionOutlet selectedTag]; }
- (BOOL)includeRestsInBeams { return [(NSButton *)includeRestsOutlet state]; }
- (BOOL)asUseRationals { return [(NSButton *)asUseRationalsOutlet state]; }

//- (float)relativeNoteSize { return [relativeNoteSizeSlider floatValue]; }
//- (float)relativeNoteSizeMultiplier { return ([relativeNoteSizeSlider floatValue] / 24.0); }
/*********************************/
- (int)showScoreDuration
{
	return (int)[scoreDurationOutlet selectedTag];
}
/*********************************/
- (float)underscorePosition
{
	return (float)[underscoreSlider intValue];
}
/*********************************/
- (float)dashLength
{
	return (float)[dashLengthSlider intValue];
}
/*********************************/
- (int)dashType
{
	return (int)[dashTypeOutlet selectedTag];
}
/*********************************/
- (BOOL)autoKeySig { return [(NSButton *)autoKeySigOutlet state]; }
- (BOOL)autoTimeSig  { return [(NSButton *)autoTimeSigOutlet state]; }
- (BOOL)sendBeatData { return sendBeatData; }
- (void)setSendBeatData:(BOOL)state {sendBeatData = state; }
- (BOOL)inPerformanceMode { return [(NSButton *)performanceModeOutlet state]; }
- (BOOL)colourVoices { return [(NSButton *)colourVoicesOutlet state]; }
- (BOOL)transparentDuration { return [(NSButton *)transparentDurationOutlet state]; }
- (BOOL)metronomeShouldFlash { return [(NSButton *)metronomeFlashOutlet state]; }
/*********************************/
- (IBAction)setOMLocation:(NSButton *)sender // really choose library location...
{
    NSString *path = [CONTROLLER chooseOMDirectory:[[omPathOutlet stringValue] stringByStandardizingPath]];
    if (path) [omPathOutlet setStringValue:[path stringByStandardizingPath]];
}
/*********************************/
- (NSString *)omDirectory
{
    return [[omPathOutlet stringValue] stringByStandardizingPath];
    
}
/*********************************/
- (BOOL)shouldAlignDynamics
{
    return  [shouldAlignDynamicsOutlet state];
}
/*********************************/
- (int)dynamicSteps
{
    return [dynamicStepsOutlet intValue];
}
- (int)defaultFont { return defaultFont; }
/*********************************/
- (BOOL)shouldShowPopups { return [showPopups state]; }
- (BOOL)shouldUseNeumes { return [neumeOutlet state]; }
- (BOOL)shouldMoveToGraphicNotes { return [moveToGraphicNotesOutlet state]; }
- (BOOL)colourNotes {return [colourNotesOutlet state]; }
- (BOOL)smoothPlaybackCursor {return [smoothPlaybackOutlet state]; }

@end
