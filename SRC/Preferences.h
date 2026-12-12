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

#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>

/* Keys in the dictionary... */
#define DefaultTextFont @"TextFont"
#define StaffFont @"StaffFont"
#define LyricFont @"LyricFont"
#define PageNumberFont @"PageNumberFont"
#define MeasureNumberFont @"MeasureNumberFont"
#define TextFontSize @"TextFontSize"
#define StaffFontSize @"StaffFontSize"
#define LyricFontSize @"LyricFontSize"
#define PageNumberSize @"PageNumberSize"
#define MeasureNumberSize @"MeasureNumberSize"
#define Compression @"Compression"
#define ClickChannel @"ClickChannel"
#define MidiInputChannel @"MidiInputChannel"
#define SoundMethod @"SoundMethod"
#define MidiPort @"MidiPort"
#define AutoBeam @"AutoBeam"
#define AutoFormat @"AutoFormat"
#define ShowButtons @"ShowButtons"
#define DefaultFont @"DefaultFont"
#define LabelJustify @"LabelJustify"
#define FirstBeatPos @"FirstBeatPos"
#define FormatLyrics @"FormatLyrics"
#define FormatNotes @"FormatNotes"
#define BeamThickness @"BeamThickness"
#define BeamSpacing @"BeamSpacing"
#define SlurThickness @"SlurThickness"
#define Timbre @"Timbre"
#define JumpToVA @"JumpToVA"
#define Directory @"Directory"
#define LyricButtonOn @"LyricButtonOn"
#define PlaybackScroll @"PlaybackScroll"
#define FormatGraphicNotes @"FormatGraphicNotes"
#define BreveType @"BreveType"
#define UsesFicta @"UsesFicta"
#define UsesMensur @"UsesMensur"
#define DrawConductor @"DrawConductor"
#define RegCode @"RegCode"
#define SubviewCode @"SubviewCode"
#define DotPosition @"DotPosition"
#define MidiStartChannel @"MidiStartChannel"
#define CustomViewSize @"CustomViewSize"
#define CrescWidth @"CrescWidth"
#define SelectionRed @"SelectionRed"
#define SelectionGreen @"SelectionGreen"
#define SelectionBlue @"SelectionBlue"
#define StaffThickness @"StaffThickness"
#define EditLyrics @"EditLyrics"
#define FullPathName @"FullPathName"
#define MeasurementUnit @"MeasurementUnit"
#define AntialiasingOn @"AntialiasingOn"
#define BackgroundRed @"BackgroundRed"
#define BackgroundGreen @"BackgroundGreen"
#define BackgroundBlue @"BackgroundBlue"
#define OpenWindows @"OpenWindows"
#define UseQuickKeys @"UseQuickKeys"
#define PaperSize @"PaperSize"
#define FlagType @"FlagType"
#define MidiInputOn @"MidiInputOn"
#define MidiMatrixSetting @"MidiMatrixSetting"
#define QuicktimeDefault @"QuicktimeDefault"
#define FlashType @"FlashType"
#define LibraryPath @"LibraryPath"
#define DictionaryPath @"DictionaryPath"
#define MNWhich @"MNWhich"
#define MNEvery @"MNEvery"
#define MNLocation @"MNLocation"
#define MNBarline @"MNBarline"
#define MNStyle @"MNStyle"
#define MNDistance @"MNDistance"
#define MNHorOff @"MNHorOff"
#define LineWidth @"LineWidth"
#define StemLength @"StemLength"
#define TablatureFont @"TablatureFont"
#define TablatureSize @"TablatureSize"
#define QuicktimeBank @"QuicktimeBank"
#define MidiPort01 @"MidiPort01"
#define MidiPort02 @"MidiPort02"
#define MidiPort03 @"MidiPort03"
#define MidiPort04 @"MidiPort04"
#define MidiPort05 @"MidiPort05"
#define MidiPort06 @"MidiPort06"
#define MidiPort07 @"MidiPort07"
#define MidiPort08 @"MidiPort08"
#define MidiPort09 @"MidiPort09"
#define MidiPort10 @"MidiPort10"
#define MidiPort11 @"MidiPort11"
#define MidiPort12 @"MidiPort12"
#define MidiPort13 @"MidiPort13"
#define MidiPort14 @"MidiPort14"
#define MidiPort15 @"MidiPort15"
#define MidiPort16 @"MidiPort16"
#define MultiPageDisplay @"MultiPageDisplay"
#define MidiInBackground @"MidiInBackground"
#define MidiMono @"MidiMono"
#define PrintPatch @"PrintPatch"
#define PrintPedal @"PrintPedal"
#define TieType @"TieType"
#define SlurType @"SlurType"
#define Artic0Vel @"Artic0Vel"
#define Artic1Vel @"Artic1Vel"
#define Artic2Vel @"Artic2Vel"
#define Artic3Vel @"Artic3Vel"
#define Artic4Vel @"Artic4Vel"
#define Artic5Vel @"Artic5Vel"
#define Artic6Vel @"Artic6Vel"
#define Artic7Vel @"Artic7Vel"
#define Artic8Vel @"Artic8Vel"
#define Artic9Vel @"Artic9Vel"
#define Artic10Vel @"Artic10Vel"
#define Artic11Vel @"Artic11Vel"
#define Artic12Vel @"Artic12Vel"
#define Artic13Vel @"Artic13Vel"

#define NewArtic0Vel @"NewArtic0Vel"
#define NewArtic1Vel @"NewArtic1Vel"
#define NewArtic2Vel @"NewArtic2Vel"
#define NewArtic3Vel @"NewArtic3Vel"
#define NewArtic4Vel @"NewArtic4Vel"
#define NewArtic5Vel @"NewArtic5Vel"
#define NewArtic6Vel @"NewArtic6Vel"
#define NewArtic7Vel @"NewArtic7Vel"
#define NewArtic8Vel @"NewArtic8Vel"
#define NewArtic9Vel @"NewArtic9Vel"
#define NewArtic10Vel @"NewArtic10Vel"
#define NewArtic11Vel @"NewArtic11Vel"
#define NewArtic12Vel @"NewArtic12Vel"
#define NewArtic13Vel @"NewArtic13Vel"

#define Artic0Dur @"Artic0Dur"
#define Artic1Dur @"Artic1Dur"
#define Artic2Dur @"Artic2Dur"
#define Artic3Dur @"Artic3Dur"
#define Artic4Dur @"Artic4Dur"
#define Artic5Dur @"Artic5Dur"
#define Artic6Dur @"Artic6Dur"
#define Artic7Dur @"Artic7Dur"
#define Artic8Dur @"Artic8Dur"
#define Artic9Dur @"Artic9Dur"
#define Artic10Dur @"Artic10Dur"
#define Artic11Dur @"Artic11Dur"
#define Artic12Dur @"Artic12Dur"
#define Artic13Dur @"Artic13Dur"
#define DashDash @"DashDash"
#define DashGap @"DashGap"
#define AccRule @"AccRule"
#define CrescLineThickness @"CrescLineThickness"
#define UseShiftForButtons @"UseShiftForButtons"
#define TieRule @"TieRule"
#define BraceMethod @"BraceMethod"
#define SlurMethod @"SlurMethod"
#define TieLocation @"TieLocation"
#define ShouldPlayMax @"ShouldPlayMax"
#define ShouldPlayConTimbre @"ShouldPlayConTimbre"
#define AUPresetDomain @"AUPresetDomain"
#define SynthComponent @"SynthComponent"
#define EffectComponent @"EffectComponent"
#define Effect1Component @"Effect1Component"
#define BarlineType @"BarlineType"
#define MNType @"MNType"
#define ControlPanelViews @"ControlPanelViews"
#define ControlPanelVisible @"ControlPanelVisible"
#define EditPanelViews @"EditPanelViews"
#define EditPanelVisible @"EditPanelVisible"
#define ReverbMix @"ReverbMix"
#define ReverbType @"ReverbType"
#define FilterCutoff @"FilterCutoff"
#define DefaultSoundType @"DefaultSoundType"
#define SlurCurve @"SlurCurve"
#define AutoSaveInterval @"AutoSaveInterval"
#define AutoSaveEnabled @"AutoSaveEnabled"
#define MusicPreset1 @"MusicPreset1"
#define MusicPreset2 @"MusicPreset2"
#define MusicPreset3 @"MusicPreset3"
#define MusicPreset4 @"MusicPreset4"
#define MusicPreset5 @"MusicPreset5"
#define StructurePreset1 @"StructurePreset1"
#define StructurePreset2 @"StructurePreset2"
#define StructurePreset3 @"StructurePreset3"
#define StructurePreset4 @"StructurePreset4"
#define StructurePreset5 @"StructurePreset5"
#define NetSocket @"NetSocket"
#define ActivityMonitor @"ActivityMonitor"
#define FollowMethod @"FollowMethod"
#define ExternalReverb @"ExternalReverb"
#define SendBeatData @"SendBeatData"
#define DLSPlayer @"DLSPlayer"
#define QuarterToneType @"QuarterToneType"
#define MidiRecorderTuplets @"MidiRecorderTuplets"
#define ToolOrder @"ToolOrder"
#define RestStemType @"RestStemType"
#define RestStemSetting @"RestStemSetting"
#define ReduceTuplets @"ReduceTuplets"
#define UniformTieHeight @"UniformTieHeight"
#define DurationThickness @"DurationThickness"
#define SlurPosition @"SlurPosition"
#define EventJumps @"EventJumps"
#define EventErrors @"EventErrors"
#define IncludeRestsInBeams @"IncludeRestsInBeams"
#define ScoreDurations @"ScoreDurations"
#define NetworkInput @"NetworkInput"
#define NetworkOutput @"NetworkOutlet"
#define UnderscorePosition @"UnderscorePosition"
#define DashLength @"DashLength"
#define DashType @"DashType"
#define AutoTimeSig @"AutoTimeSig"
#define AutoKeySig @"AutoKeySig"
#define UseRationals @"UseRationals"
#define ExtendedVABar @"ExtendedVABar"
#define PlaysDynamics @"PlaysDynamics"
#define PerformanceMode @"PerformanceMode"
#define ColourVoices @"ColourVoices"
#define TransparentDuration @"TransparentDuration"
#define MetronomeFlash @"MetronomeFlash"
#define PlaysTrill @"PlaysTrill"
#define PlaysTremolo @"PlaysTremolo"
#define PlaysTremoloBeam @"PlaysTremoloBeam"
#define PlaysGlissando @"PlaysGlissando"
#define OMPath @"OMPath"
#define NewFirstBeatPos @"NewFirstBeatPos"
#define NewCompression @"NewCompression"
#define QuarterToneType @"QuarterToneType"
#define PitchBendRange @"PitchBendRange"
#define UsePitchBend @"UsePitchBend"
#define ShouldAlignDynamics @"ShouldAlignDynamics"
#define DynamicSteps @"DynamicSteps"
#define ShowPopups @"ShowPopups"
#define UseNeumes @"UseNeumes"
#define ColourNotes @"ColourNotes"
#define SmoothPlaybackCursor @"SmoothPlaybackCursor"
#define AutoDynamics @"AutoDynamics"

@interface Preferences : NSObject {
    id autoOutlet;
    id breveTypeOutlet;
    IBOutlet NSTextField *clickChannelOutlet;
    id collideGraphicNotes;
    id collideLyrics;
    id collideNotes;
    id compressionOutlet;
    id conductorStaff;
    id crescThicknessOutlet;
    id customViewOutlet;
    id directoryOutlet;
    id dotPositionOutlet;
    id editLyricsOutlet;
    IBOutlet NSTextField *firstBeatPosOutlet;
    id fontOutlet;
    id hotButton129;
    id hotButton132;
    IBOutlet NSTextField *inputChannelOutlet;
    id jumpToVAOutlet;
    id labelJustOutlet;
    id lyricButtonOutlet;
    id midiMonoOutlet;
    id prefsPanel;
    id PSBSpacingOutlet;
    id PSBThicknessOutlet;
	id scrollOnPlaybackOutlet;
    IBOutlet NSColorWell	*selectionColour;
    id soundWhatOutlet;
    id staffThicknessOutlet;
    __weak IBOutlet NSTextField *textPreferences2;
    __weak IBOutlet NSTextField *textPreferences1;
    __weak IBOutlet NSTextField *textPreferences3;
    __weak IBOutlet NSTextField *textPreferences4;
    __weak IBOutlet NSTextField *textPreferences5;
    __weak IBOutlet NSTextField *textPreferences6;
    __weak IBOutlet NSTextField *textSizes1;
    __weak IBOutlet NSTextField *textSizes2;
    __weak IBOutlet NSTextField *textSizes3;
    __weak IBOutlet NSTextField *textSizes4;
    __weak IBOutlet NSTextField *textSizes5;
    __weak IBOutlet NSTextField *textSizes6;
    __weak IBOutlet NSButton *showPopups;
    id usesFicta;
    //    id usesMensur;
	id fullPathNameOutlet;
    id measurementUnitOutlet;
    id antialiasingOutlet;
    id quickKeysOutlet;
    id paperSizeOutlet;
    id flagOutlet;
    id midiInputOn;
    
    id libraryPathOutlet;
    id dictionaryPathOutlet;
    id flashTypeOutlet;
    id tabView;
    id prefMNBarline;
    id prefMNDist;
    id prefMNDistSlider;
    id prefMNEvery;
    id prefMNHorOff;
    id prefMNHorSlider;
    id prefMNLocation;
    id prefMNStyle;
    id prefMNView;
    id prefMNWhich;
    id fontView;
    id compressionSlider;
    id firstBeatSlider;
    id customViewSlider;
    id lineWidthSlider;
    id lineWidthOutlet;
    NSDictionary *curValues;
    NSMutableDictionary *displayedValues;
    id stemLengthOutlet;
	//1.956
    
	id  multiPageOutlet;
	//1.962
	id backgroundMidiOutlet;
	id printPatchOutlet;
	id printPedalOutlet;
	id tieTypeOutlet;
	id slurTypeOutlet;
	//    int openWindows;
    //1.971
	IBOutlet NSMatrix *velocityOutlet;
    IBOutlet NSMatrix *relDurOutlet;
    //1.976
	id dashDashOutlet;
	id dashGapOutlet;
	id dashDashSlider;
	id dashGapSlider;
    //1.999
	id accidentalRuleOutlet;
	id crescLineOutlet;
	id useShiftForButtonsOutlet;
	id tieRuleOutlet;
	id braceMethodOutlet;
	id slurMethodOutlet;
	id playMaxOutlet;
    //	id playConTimbreOutlet;
	id tieLocationOutlet;
    //2.004
	id barlineTypeOutlet;
	id prefMNType;
    //3.005
	id dlsNameOutlet;
	id dlsNumberOutlet;
	id dlsBankOutlet;
	id dlsSlider;
    //3.100
	id slurView;
	id autoSaveOutlet;
	id autoSaveSlider;
	id autoSaveEnabledOutlet;
	IBOutlet NSMatrix *dlsPlayerOutlet;
	id quarterToneOutlet;
    // antescofo settings
	id asIncludeHeader;
	id asVerboseOutlet;
	id asExtractFromOutlet;
	id asExtractStaffOutlet;
	id asExtractStavesOutlet;
	id asUseRationalsOutlet;
	id toolOrderOutlet;
	id restStemTypeOutlet;
	id restStemSettingOutlet;
	id reduceTupletOutlet;
	id uniformTieHeightOutlet;
	id durationThicknessOutlet;
	id slurPositionOutlet;
	id includeRestsOutlet;
	id scoreDurationOutlet;
	id underscoreSlider;
	id dashLengthSlider;
	id dashTypeOutlet;
	id autoTimeSigOutlet;
	id autoKeySigOutlet;
	NSFont *measureNumberFont;
	NSFont *pageNumberFont;
	NSFont *lyricFont;
	NSFont *staffFont;
	NSFont *textFont;
	NSFont *tablatureFont;
	id extendedVABarOutlet;
	
	IBOutlet id performanceModeOutlet;
    IBOutlet id colourVoicesOutlet;
	IBOutlet id transparentDurationOutlet;
	IBOutlet id metronomeFlashOutlet;
    IBOutlet id omPathOutlet;

    __weak IBOutlet NSButton *neumeOutlet;
    NSArray *topLevel;
    IBOutlet NSButton *shouldAlignDynamicsOutlet;
    IBOutlet NSTextField *dynamicStepsOutlet;
    IBOutlet NSButton *moveToGraphicNotesOutlet;
   
    __weak IBOutlet NSButton *colourNotesOutlet;
    
    __weak IBOutlet NSButton *smoothPlaybackOutlet;
}

+ (id)objectForKey:(id)key;	/* Convenience for getting global preferences */
+ (void)saveDefaults;		/* Convenience for saving global preferences */
+ (Preferences *)sharedInstance;
- (NSDictionary *)preferences;	/* The current preferences; contains values for the documented keys */
- (void)showPanel:(id)sender;	/* Shows the panel */

- (void)commitDisplayedValues;	/* The displayed values are made current */
- (void)discardDisplayedValues;	/* The displayed values are replaced with current prefs and updateUI is called */

- (void)revert:(id)sender;	/* Reverts the displayed values to the current preferences */

+ (NSDictionary *)preferencesFromDefaults;
+ (void)savePreferencesToDefaults:(NSDictionary *)dict;

- (void)alterAutoSettings:(id)sender;
- (void)associateToStaff:(id)sender;
- (void)changeCrescThickness:(id)sender;
- (void)changePreferences:(id)sender;
- (void)doHotButton:(id)sender;
- (void)savePreferences:(id)sender;
- (IBAction)setCompression:(id)sender;
- (void)setDefaultFont:(id)sender;
- (IBAction)setFirstBeat:(id)sender;
- (IBAction)setFirstBeatInset:(id)sender;

- (void)toggleLyricButtons:(id)sender;

- (void)checkFonts;
- (void)setupFonts;
- (void)changePNumFont:sender;
- (void)changeMNumFont:sender;
- (void)changeTheStaffFont:sender;
- (void)changeTheLyric:sender;
- (void)changeTextFont:sender;
- (BOOL)shouldFormatLyrics;
- (BOOL)shouldCountGraphicNotes;
- (BOOL)shouldFormatNotes;
- (int)breveType;
- (BOOL)shouldDrawConductor;
- (int)dotPosition;
- (int)getSlurThickness;
- (int)getBeamThickness;
- (int)getBeamSpacing;
- (int)getStaffThickness;
- (BOOL)lyricButtonOn;
- (NSFont *)measureNumberFont;
- (NSFont *)pageNumberFont;
- (NSFont *)staffFont;
- (NSFont *)lyricFont;
- (NSFont *)textFont;
- (id)autoOutlet;
- (id)clickChannelOutlet;
- (id)compressionOutlet;
- (id)customViewOutlet;
- (id)directoryOutlet;
- (id)editLyricsOutlet;
- (id)firstBeatPosOutlet;
- (id)hotButton129;
- (id)hotButton132;
- (id)inputChannelOutlet;
- (id)scrollOnPlaybackOutlet;
- (id)jumpToVAOutlet;
- (id)labelJustOutlet;
- (id)midiMonoOutlet;
- (id)soundWhatOutlet;
- (id)usesFicta;
- (void)loadAllSettings;
- (NSColor *)selectionColour;
- (void)setPreferences;
- (BOOL)useFullPathName;
- (void)changeMeasurementUnit:sender;
- (void)updateMeasurementUnit;
- (id)prefsPanel;
- (id)antialiasingOutlet;
- (int)openWindows;
- (void)setOpenWindows:(int)newCode;
- (BOOL)useQuickKeys;
- (void)setDefaultPaperSize:sender;
- (int)defaultPaperSize;
- (int)flagType;
- (void)changeFlagType:sender;
- (id)midiInputOn;
- (int)midiMatrixSetting;
//1.942

- (void)loadFontsFromScore:sender;
- (void)setLibraryLocation:sender;
- (void)setDictionaryLocation:sender;
- (NSString *)dictionaryPath;
- (NSString *)libraryPath;
- (int)flashType;
- (id)prefMNHorOff;
- (id)prefMNDist;
- (id)prefMNEvery;
- (id)prefMNStyle;
- (id)prefMNBarline;
- (id)prefMNWhich;
- (id)prefMNLocation;
- (id)prefMNView;
- (id)prefMNType;
- (float)defaultLineWidth;
//1.955
- (float)defaultStemLength;
- (NSFont *)tablatureFont;
- (void)changeTabFont:sender;
- (BOOL)autoBeam;
//1.960


- (int)quicktimeBank;
- (int)getPortsAt:(int)index;
- (void)setPortsAt:(int)index with:(int)value;
- (int)getEnabledPortsAt:(int)index;
//1.962
- (BOOL)multiPageDisplay;
- (BOOL)receiveMidiInBackground;
- (BOOL)shouldPrintPatches;
- (BOOL)shouldPrintPedals;
- (int)tieType;
- (int)slurType;
//- (void)showVelocityDrawer:sender;
//- (void)closeVelocityDrawer:sender;
- (int)velocityForArtic:(int)articType;
- (float)relDurForArtic:(int)articType;
- (int)dashDash;
- (int)dashGap;
//2.001
- (int)accidentalRule;
- (void)applyAccidentalRule:sender;
- (float)crescLineThickness;
- (id)useShiftForButtonsOutlet;
- (int)tieRule;
- (int)braceMethod;
- (int)slurMethod;
- (int)tieLocation;
- (id)playMaxOutlet;
//- (id)playConTimbreOutlet;
//2.003
- (int)barlineType;
//3.005
- (void)setMidiMatrixSetting:(int)value;
- (int)controlPanelViews;
- (int)controlPanelVisible;
- (int)editPanelViews;
- (int)editPanelVisible;
- (void)setControlPanelViews:(int)value;
- (void)setControlPanelVisible:(int)value;
- (void)setEditPanelViews:(int)value;
- (void)setEditPanelVisible:(int)value;
- (void)setControlPanels:(int)cCode :(int)cVCode :(int)eCode :(int)eVCode;
- (void)passDLSDefault:sender;
- (void)setDLSDefault:sender;
- (int)defaultDLSInstrument;
- (int)defaultSoundType;
- (float)crescWidth;
- (id)slurView;
- (float)getSlurCurve;
- (void)updateAutoSaveTime:(id)sender;
- (int)autoSaveInterval;
- (void)fixAutoSaveSlider:(int)iValue;
- (BOOL)autoSaveEnabled;
- (int)getMusicPreset:(int)index;
- (int)getStructurePreset:(int)index;
- (void)setMusicPreset:(int)index to:(int)value;
- (void)setStructurePreset:(int)index to:(int)value;
- (int)netSocketsOpen;
- (int)followMethod;
- (BOOL)activityMonitor;
- (void)setFollowMethod:(int)method;
- (void)setActivityMonitor:(BOOL)activity;
- (void)setNetSocketsOpen:(int)newCode;
- (BOOL)externalReverb;
- (void)setExternalReverb:(BOOL)yesOrNo;
- (void)setReverbMix:(int)rMix;
- (void)setReverbType:(int)rType;
- (int)getReverbType;
- (int)getReverbMix;
- (void)changeMidiInput:(id)sender;
- (NSMatrix *)dlsPlayerOutlet;
- (int)quarterToneType;
- (void)passMidiRecorderTuplets:(int)value;
- (int)getMidiRecorderTuplets;
- (int)asVerbose;
- (BOOL)asIncludeHeader;
- (int)asExtractFrom;
- (int)asWhichStaff;
- (int)asTopStaves;
- (int)toolOrder;
- (int)restStemType;
- (int)restStemLength;
- (BOOL)reduceTuplets;
- (BOOL)uniformTieHeight;
- (float)durationThickness;
- (int)slurPosition;
- (BOOL)includeRestsInBeams;
- (int)showScoreDuration;
- (int)networkInputProtocol;
- (void)setNetworkInputProtocol:(int)newMethod;
- (int)networkOutputProtocol;
- (void)setNetworkOutputProtocol:(int)newMethod;
- (float)underscorePosition;
- (float)dashLength;
- (int)dashType;
- (BOOL)autoKeySig;
- (BOOL)autoTimeSig;
- (BOOL)asUseRationals;
- (BOOL)sendBeatData;
- (void)setSendBeatData:(BOOL)state;
- (int)newVelocityForArtic:(int)articType;
//- (float)relativeNoteSize;
//- (float)relativeNoteSizeMultiplier;
//- (BOOL)playsDynamics;
- (BOOL)inPerformanceMode;
- (BOOL)colourVoices;
- (BOOL)transparentDuration;
- (BOOL)metronomeShouldFlash;
- (NSString *)omDirectory;
- (BOOL)shouldAlignDynamics;
- (int)dynamicSteps;
- (int)defaultFont;
- (BOOL)shouldShowPopups;
- (BOOL)shouldMoveToGraphicNotes;
- (BOOL)shouldUseNeumes;
- (BOOL)colourNotes;
- (BOOL)smoothPlaybackCursor;
- (void)changeFont:(id)sender;
@end
