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
/*******************
    CONTENTS OF FILE:
	interface for Controller (subClass of Object)
*******************/
/*********************************************************************/
/*********************************************************************/
#import "NWAll.h"
#import "TS2View.h"
@class MNumView;
@class SetupController;
@class Editor;
@class Chooser;
@class Formatter;
@class Converter;
@class Extracter;
@class GuidoConverter;
@class CsoundConverter;
@class NoteWriterConverter;
@class AntescofoConverter;
@class OMConverter;
@class Preferences;
@class Player;   
@class TempoView;
@class BreakPointView;
@class NWImportBPF;
@class XMLConverter;
@class ScoreBuilder; 
@class AudioSystem;
@class DLSController;
@class MidiRecorder;
@class KHMeteringView;
@class GFWDController;
@class TupletView;
@class GFWDNoteController;
@class TS2View;
@class SpatialTimeView;
@class PrintCanvas;
@class CypherView;
@class CustomNoteHeadView;
@class ImageLibraryController;
@class PageLayoutController;
@class ImageView;
@class ImageView2;
@class VelocityView;
@class AntescofoView;
@class QuickScoreController;
@class MiniPageView2;
@class AncientView;
@class RollingButtonCell;
@class Drawer;
@class MidiRecorderPanel;

#if __MAC_OS_X_VERSION_MAX_ALLOWED < 1070
@interface Controller: NSObject <NSApplicationDelegate, NSWindowDelegate>
#else
@interface Controller: NSObject <NSApplicationDelegate, NSWindowDelegate, NSWindowRestoration, NSMenuItemValidation, NSFontChanging>
#endif
{ 
	NSString	*scoreFilePath;
	NSString 	*libraryPath;
	NSString 	*speechPath;
	NSString 	*ownerPath;
	NSButton 	*lastHotButton;
	NSMutableArray	*subviewList;
	int 	newFont;
	int 	docNumber;
	float	windowOffset;
	int		readVersion;
	NSPoint docTopLeft;
	BOOL 	hasOpenedFiles;
	BOOL 	runAsDemo;
	int 	registerCode;
	int 	serial;
	int 	hostID ;
	int 	subviewCode;
	Owner 	*nAOwner;
	BOOL 	optimized;
	BOOL 	networkVersion;
	ScoreView *playingScore;
	ScoreView *backgroundScore;
	NWImage	*lastImage;
	int 	exOrientation;
	int 	exPaperSelection;
	int 	exPrintReduction;
	NSSize 	exPaperSize;
	NSMutableArray *pageArray; 	

  	int 	whatFlag;
	int 	midiProc;
	int	activity;
	int 	hotButton;
	BOOL	tSShouldRecalcBeams;
	BOOL	gridOn;
	BOOL 	controlPointsOn;
	BOOL	autoPageTurns;
 	IBOutlet NSPanel *docSetup;
	IBOutlet id		voiceOutlet;
	IBOutlet id		commandOutlet;
	IBOutlet id		controllerOutlet;
	IBOutlet id		clavier;
	IBOutlet id 	noteButtons;
	IBOutlet id 	dotButtons;
	SetupController *setupControl;
	Editor	*editor;
	Chooser	*chooser;
	Formatter *formatter;
	Converter *converter;
	Extracter *extracter;
	GuidoConverter	*guidoConverter;
	CsoundConverter	*csoundConverter;
	NoteWriterConverter	*noteWriterConverter;
	AntescofoConverter *antescofoConverter;
	OMConverter *omConverter;
	XMLConverter *xmlConverter;
	Preferences	*preferences;
	Player	*player;
    Drawer    *drawer; 
	IBOutlet id 		tools;
	IBOutlet id 		midiInput;
	IBOutlet id		verseForm;
	IBOutlet id		leadingForm;
	IBOutlet id 		tripletOutlet;
	IBOutlet id 		quintOutlet;
	IBOutlet id 		tupletOutlet;
	IBOutlet id 		tuplet1Form;
	IBOutlet id 		tuplet2Form;
	IBOutlet id 		transposeDisplay;
	IBOutlet id		fromKeyDisplay;
	IBOutlet id 		toKeyDisplay;
	IBOutlet id 		mInSystemOutlet;
	IBOutlet id		mInSWhereOutlet;
	IBOutlet id 		sysOnPageOutlet;
	IBOutlet id		sInSystemOutlet;
	IBOutlet NSPanel *customPanel;
	IBOutlet id		sISStaffLabels;
	IBOutlet id		voiceIDOutlet;
    IBOutlet id		everyMOutlet;
    IBOutlet NSMatrix *aboveSystemOutlet;
    
    IBOutlet id		distanceOutlet;
	IBOutlet id		mNumViewOutlet;
  	IBOutlet id		tSViewOutlet;
	IBOutlet id		tSToMeasureOutlet;
	IBOutlet id		playFromOutlet;
	IBOutlet id		playMenu;
	IBOutlet id		kSViewOutlet;
	IBOutlet id		keySigStaffOutlet;
	IBOutlet id		keySigMeasureOutlet;
	IBOutlet id		useNaturalsOutlet;
	IBOutlet id		blWhereOutlet;
	IBOutlet id		blFormatOutlet;
	IBOutlet id 	blTypeOutlet;
	IBOutlet NSPanel *midiSetupPanel;
//	id		midiSetupForm;
	IBOutlet id		fileTypeOutlet;
	IBOutlet id		firstMeasureOutlet;
	IBOutlet id 		firstPageOutlet;

    

    __weak IBOutlet NSTextField *insetLROutlet;
    __weak IBOutlet NSTextField *insetTBOutlet;
    
	IBOutlet id		pNumCornerOutlet;
	IBOutlet id		pNumLocOutlet;
	IBOutlet id 		changeSpineOutlet;
	IBOutlet id		clefAdjustOutlet;
	IBOutlet id		clefTypeOutlet;
	ImageView2 		*imageView;
	IBOutlet id		soloFormOutlet;
	IBOutlet id		soloOutlet;
	IBOutlet id		solo2FormOutlet;
	IBOutlet id		solo2Outlet;
	IBOutlet id		tempoOutlet;
	IBOutlet id		subviewsOutlet;
	IBOutlet id		articulationOutlet;
	IBOutlet id		articulationOffset;
	IBOutlet id		articulationPos;
	IBOutlet id		braceTypeOutlet;
	IBOutlet id		braceWhereOutlet;
	IBOutlet id		braceStartOutlet;
	IBOutlet id		braceEndOutlet;
	IBOutlet id		beamView;
    __weak IBOutlet NSButton *playButtonOutlet;
    __weak IBOutlet NSButton *stopButtonOutlet;
    __weak IBOutlet NSButton *pauseButtonOutlet;
    /******************/
#ifdef NA_VERSION_2
	IBOutlet id		playbackForm1;
	IBOutlet id		playbackForm2;
	IBOutlet id		activityText;
	IBOutlet id     alignmentOutlet;
	IBOutlet id		incrementOutlet;
	IBOutlet id		midiToggle;
	IBOutlet id		howardButton;
	IBOutlet id		autoPageTurnOutlet;
#endif
/******************/
	IBOutlet id		shiftWhich;
	IBOutlet id		shiftDirection;
	IBOutlet id		shiftDistance;
	IBOutlet id		shiftClearImages;
	IBOutlet id		gridMenu;
	IBOutlet id		rhythmOutlet;
	IBOutlet id	 	noteheadOutlet;
	IBOutlet id	 	centreStavesOutlet;
	IBOutlet id		numLedgersOutlet;
	IBOutlet id		changeSpacingType;
	IBOutlet id		spacingWhereOutlet;
	IBOutlet id		staffWhereOutlet;
	IBOutlet id		staffNumberOutlet;
	IBOutlet id		lineWidthSlider;
	IBOutlet id		lineWidthField;
	IBOutlet id		lineColor;
	IBOutlet id		fillColor;
	IBOutlet id 		textFillColor;
	IBOutlet id 		rectMethodOutlet;
	IBOutlet id 		newStaffNumberOutlet;
	IBOutlet id	 	newStaffWhereOutlet;
	IBOutlet id	 	newStaffClefOutlet;
	IBOutlet id 		newStaffSizeOutlet;
	IBOutlet id	 	newStaffLabelsOutlet;
	IBOutlet id	 	newStaffLabelSizeOutlet;
	IBOutlet id		justifyOutlet;
	IBOutlet id		showFirstOutlet;
	IBOutlet id		lastPageOutlet;
	IBOutlet id		lastMeasureOutlet;
	IBOutlet id		tremTypeOutlet;
	IBOutlet id 		qlistTimeOutlet;
	IBOutlet id		qlistWhatOutlet;
	IBOutlet NSPanel *qlistPanel;
	IBOutlet id		useScoreTempo;
	IBOutlet id		deltaTimeOutlet;
	IBOutlet id		generateExplode;
	IBOutlet id		lineTypeOutlet;
	IBOutlet id		copyTypes;
	IBOutlet NSPanel *copyTypesPanel;
	IBOutlet id		tempoSlider;
    __weak IBOutlet NSTextField *exPageSizeHOutlet;
    __weak IBOutlet NSTextField *exPageSizeWOutlet;
    __weak IBOutlet NSTextField *exSPPOutlet;
    __weak IBOutlet NSTextField *exSPSOutlet;
    __weak IBOutlet NSTextField *exStaffIDOutlet;
    __weak IBOutlet NSTextField *exDistanceOutlet;
    __weak IBOutlet NSTextField *exMarginTOutlet;
    __weak IBOutlet NSTextField *exMarginBOutlet;
    __weak IBOutlet NSTextField *exMarginLOutlet;
    __weak IBOutlet NSTextField *exMarginROutlet;
    IBOutlet id		exBraceOutlet;
    __weak IBOutlet NSTextField *exImageSizeOutlet;
    IBOutlet id		exFileNameOutlet;
	IBOutlet id		exLabelOutlet;
	IBOutlet id		exCalcMeasuresOutlet;
	IBOutlet id		exCompressRestsOutlet;
	IBOutlet id		exDensityOutlet;
	IBOutlet id		exCreateOutlet;
	IBOutlet id		dottedLineOutlet;
	IBOutlet NSPanel *lutePanel;
	IBOutlet id 		luteIncrement;
	IBOutlet id		hideButtonsMenu;
	IBOutlet id		hideCPMenu;
	IBOutlet id	luteChordOutlet;
	IBOutlet id 	scaleButton;
	IBOutlet id	controlPointOutlet;
	IBOutlet id	fixedSizeOutlet;
	IBOutlet id 	playThisStaffOutlet;
	IBOutlet NSPanel *panicPanel;
	IBOutlet id	recalcHowOutlet;
	IBOutlet NSPanel *docSizePanel;


    __weak IBOutlet NSTextField *docSizeHOutlet;
    __weak IBOutlet NSTextField *docSizeWOutlet;
    IBOutlet NSSlider *newWidthSlider;
	IBOutlet NSSlider *newHeightSlider;
	IBOutlet id	accidentalOutlet;
	IBOutlet id	relDurScroller;
	IBOutlet id	relDurOutlet;
	IBOutlet id	velScroller;
	IBOutlet id	velOutlet;
    
    __weak IBOutlet NSTextField *crescSOutlet;
    
    __weak IBOutlet NSTextField *crescEOutlet;
    IBOutlet id	accentDownbeatOutlet;
	IBOutlet id	pitchBendRangeOutlet;
	IBOutlet id	allowPitchBendOutlet;
	IBOutlet id	tMarginText;
	IBOutlet id	lMarginText;
	IBOutlet id	oddText;
	IBOutlet id	evenText;
	IBOutlet id	ex1Text;
	IBOutlet id	ex2Text;
	IBOutlet id	inch7Outlet;
	IBOutlet id	inch8Outlet;
	IBOutlet id	inch9Outlet;
	IBOutlet id	inch10Outlet;
	IBOutlet id hotButton0;
	IBOutlet id hotButton1;
	IBOutlet id 	hotButton2;
	IBOutlet id 	hotButton3;
	IBOutlet id 	hotButton4;
	IBOutlet id 	hotButton5;
	IBOutlet id 	hotButton6;
	IBOutlet id 	hotButton7;
	IBOutlet id 	hotButton8;
	IBOutlet id 	hotButton9;
	IBOutlet id 	hotButton10;
	IBOutlet id 	hotButton11;
	IBOutlet id 	hotButton14;
	IBOutlet id 	hotButton15;
	IBOutlet id 	hotButton16;
	IBOutlet id     hotButton17;
	IBOutlet id 	hotButton18;
	IBOutlet id 	hotButton19;
	IBOutlet id 	hotButton20;
	IBOutlet id 	hotButton21;
	IBOutlet id 	hotButton25;
	IBOutlet id     hotButton26;
	IBOutlet id     hotButton27;
	IBOutlet id 	hotButton28;
	IBOutlet id 	hotButton29;
	IBOutlet id 	hotButton34;
	IBOutlet id     hotButton35;
	IBOutlet id 	hotButton36;
	IBOutlet id 	hotButton37;
	IBOutlet id 	hotButton38;
	IBOutlet id 	hotButton39;
	IBOutlet id 	hotButton40;
	IBOutlet id 	hotButton41;
	IBOutlet id     hotButton42;
	IBOutlet id     hotButton43;
	IBOutlet id     hotButton44;
	IBOutlet id 	hotButton45;
	IBOutlet id 	hotButton46;
	IBOutlet id 	hotButton47;
	IBOutlet id 	hotButton48;
	IBOutlet id 	hotButton49;
	IBOutlet id 	hotButton50;
	IBOutlet id 	hotButton51;
	IBOutlet id 	hotButton52;
	IBOutlet id 	hotButton53;
	IBOutlet id 	hotButton54;
	IBOutlet id 	hotButton55;
	IBOutlet id 	hotButton56;
	IBOutlet id 	hotButton57;
	IBOutlet id 	hotButton58;
	IBOutlet id 	hotButton59;
	IBOutlet id 	hotButton60;
	IBOutlet id 	hotButton61;
	IBOutlet id 	hotButton62;
	IBOutlet id 	hotButton63;
	IBOutlet id 	hotButton64;
	IBOutlet id 	hotButton65;
	IBOutlet id 	hotButton66;
	IBOutlet id 	hotButton67;
	IBOutlet id 	hotButton68;
	IBOutlet id 	hotButton69;
	IBOutlet id 	hotButton70;
	IBOutlet id 	hotButton71;
	IBOutlet id 	hotButton72;
	IBOutlet id 	hotButton73;
	IBOutlet id 	hotButton74;
	IBOutlet id 	hotButton75;
	IBOutlet id 	hotButton76;
	IBOutlet id 	hotButton77;
	IBOutlet id 	hotButton78;
	IBOutlet id 	hotButton79;
	IBOutlet id 	hotButton80;
	IBOutlet id 	hotButton81;
	IBOutlet id 	hotButton82;
	IBOutlet id 	hotButton83;
	IBOutlet id 	hotButton84;
	IBOutlet id 	hotButton85;
	IBOutlet id 	hotButton86;
	IBOutlet id 	hotButton87;
	IBOutlet id 	hotButton88;
	IBOutlet id 	hotButton89;
	IBOutlet id 	hotButton90;
	IBOutlet id 	hotButton91;
	IBOutlet id 	hotButton92;
	IBOutlet id	 	hotButton93;
	IBOutlet id 	hotButton94;
	IBOutlet id 	hotButton95;
	IBOutlet id 	hotButton96;
	IBOutlet id 	hotButton97;
	IBOutlet id 	hotButton98;
	IBOutlet id 	hotButton99;
	IBOutlet id 	hotButton100;
	IBOutlet id 	hotButton101;
	IBOutlet id 	hotButton102;
	IBOutlet id 	hotButton103;
	IBOutlet id 	hotButton104;
	IBOutlet id 	hotButton105;
	IBOutlet id	    hotButton106;
	IBOutlet id 	hotButton107;
	IBOutlet id 	hotButton108;
	IBOutlet id 	hotButton109;
	IBOutlet id 	hotButton110;
	IBOutlet id 	hotButton111;
	IBOutlet id 	hotButton112;
	IBOutlet id 	hotButton113;
	IBOutlet id 	hotButton114;
	IBOutlet id 	hotButton115;
	IBOutlet id	    hotButton116;
	IBOutlet id 	hotButton117;
	IBOutlet id	    hotButton118;
	IBOutlet id	    hotButton119;
	IBOutlet id	    hotButton120;
	IBOutlet id	hotButton121;
	IBOutlet id	hotButton122;
	IBOutlet id	hotButton123;
	IBOutlet id	hotButton124;
	IBOutlet id	hotButton125;
	IBOutlet id	hotButton126;
	IBOutlet id	hotButton127;
	IBOutlet id	hotButton128;
	IBOutlet id		hotButton129;
	IBOutlet id		hotButton130;
	IBOutlet id		hotButton131;
	IBOutlet id		hotButton132;
	IBOutlet id		hotButton133;
	IBOutlet id		hotButton134;
	IBOutlet id	hotButton239;
	IBOutlet id hotButton320;
    IBOutlet id 		hotButton321;

	id		meterMapData;
	id		meterMapHideTS;
	id		pageLayoutView;
	id		whichTextLibrary;
	id		mtsViewOutlet;
	id		mtsThisMeasure;
	id		mtsToMeasureOutlet;
	id		changeSpineMOutlet;
	id		mtsAdjustOutlet;
	id		tSAdjustOutlet;
	id		tSBeamOutlet;
	id		mtsBeamOutlet;
	id		tSThisMeasureOutlet;
    IBOutlet id		text1Outlet;
    IBOutlet id		text2Outlet;
    IBOutlet id		text3Outlet;
    IBOutlet id		text4Outlet;
    IBOutlet id		text5Outlet;
    IBOutlet id		text6Outlet;
    IBOutlet id		text7Outlet;
    IBOutlet id		text8Outlet;
    IBOutlet id		text9Outlet;
    IBOutlet id		text10Outlet;
    IBOutlet id		text11Outlet;
    IBOutlet id		text12Outlet;
    IBOutlet id		text13Outlet;
    IBOutlet id		text14Outlet;
    IBOutlet id		text15Outlet;
    IBOutlet id		text16Outlet;
    IBOutlet id		text17Outlet;
    IBOutlet id		text18Outlet;
    IBOutlet id		text19Outlet;
    IBOutlet id		text20Outlet;
    IBOutlet id	 	aboveOrBelow;
	IBOutlet id		commandList;
	IBOutlet id		lyricButtonOutlet;
	IBOutlet id		scrollOnPlaybackOutlet;
	IBOutlet id		clefBeatsOutlet;
	IBOutlet NSPanel *overviewPanel;
	IBOutlet id		overView;
	IBOutlet id		hideImageList;
	IBOutlet id		extractMultiple;
	IBOutlet id		tieAnything;
	IBOutlet id		emptyMeasuresOutlet;
	IBOutlet id		densitySlider;
	IBOutlet id		densityField;
	IBOutlet id		oddEvenForm;
	IBOutlet id		natDotButtons;
	IBOutlet id		natNoteButtons;
	IBOutlet id		graphicNatButton;
	IBOutlet id		mPFromOutlet;
	IBOutlet id		mPToOutlet;
	IBOutlet id		mPDirOutlet;
	IBOutlet NSPanel *registerPanel;
	IBOutlet id		licenseOutlet;
	IBOutlet id		userOutlet;
	IBOutlet id		ownerOutlet;
	IBOutlet id		tracksOutlet;
	IBOutlet NSMatrix *spacingForm;
	IBOutlet NSMatrix *spacingForm2;
    IBOutlet NSMatrix *spacingForm3;
	IBOutlet NSMatrix *spacingForm4;

	id		spacingHowOutlet;
	id		imageColourOutlet;
	NSPanel *inspectorPanel;
	id		scalingFactor;
	id		beatGroupView;
	id		allInstancesOutlet;
	id		changeFromCursorOutlet;
	IBOutlet NSPanel	*meterMapPanel;
	IBOutlet NSPanel	*textLibraryPanel;
	IBOutlet NSPanel	*spacingPanel;
	IBOutlet NSPanel	*infoPanel;
	IBOutlet NSPanel	*extractPanel;
	IBOutlet NSPanel	*controlPanel;
	IBOutlet NSPanel	*lyricPanel;
	IBOutlet NSView *controlSubview;
	IBOutlet NSView *saveAccessory;
	IBOutlet NSView *notesSubview;
	IBOutlet NSView *imageSizeSubview;
	IBOutlet NSView *playbackSubview;
	IBOutlet NSView *extSubview;
	IBOutlet NSView *nathanSubview;
	IBOutlet NSView *tracksSubview;
	NSCursor	*myCrossCursor;
	NSCursor	*noteCursor;
	NSCursor	*moveCursor;
	NSCursor	*pencilCursor;
	NSMutableArray	*editList;
	IBOutlet NSButton	*slurHotButton;
    
    IBOutlet RollingButtonCell *hotButton322;
    IBOutlet RollingButtonCell *hotButton323;
    
    IBOutlet MNumView *mNumView2Outlet;
    IBOutlet NSTextField *mNumAbove1Outlet;
    IBOutlet NSTextField *mNumAbove2Outlet;
    IBOutlet id	horizontalOutlet;
//VERSION 1.66
	IBOutlet NSPanel *toolPanel;
	IBOutlet NSPanel *guidoPanel;
	IBOutlet id	gdImportOutlet;
	IBOutlet id	gdExportOutlet;
	IBOutlet id	guidoLevel;
	IBOutlet id	gdIncludeGraphics;
	IBOutlet id	tbpAll;
// 1.801
#ifdef NA_VERSION_2
	IBOutlet id hotButton135;
#endif
	IBOutlet id	pMTSView;
	IBOutlet id	pMShouldExclude;
// 1.901
#ifdef NA_VERSION_2
	IBOutlet id hotButton136;
	IBOutlet id hotButton137;
#endif
//1.908
#ifdef NA_VERSION_2
	IBOutlet id hotButton138;
	IBOutlet id hotButton139;
#endif
	IBOutlet id 	fillAcrossOutlet;
	IBOutlet id	fillDownOutlet;
	IBOutlet NSMatrix	*qtNameForm;
//1.910
	IBOutlet id 	serialOutlet;
//1.911
	IBOutlet id	glissTypeOutlet;
#ifdef NA_VERSION_2
	IBOutlet id hotButton140;
	IBOutlet id hotButton141;
	IBOutlet id hotButton142;
#endif
	NSPageLayout *pLayout;
//1.921
	IBOutlet id exPaperOutlet;
	IBOutlet id exPrintDisplay;
	IBOutlet id exLandscapeButton;
	IBOutlet id exPortraitButton;
//1.923
	IBOutlet id filterPC1Outlet;
	IBOutlet id filterPC2Outlet;
	IBOutlet id filterP1Outlet;
	IBOutlet id filterP2Outlet;
	IBOutlet id filterPC1Slider;
	IBOutlet id filterPC2Slider;
	IBOutlet id filterP1Slider;
	IBOutlet id filterP2Slider;
	IBOutlet id filterTypeOutlet;
	IBOutlet id filterOct1Outlet;
	IBOutlet id filterOct2Outlet;
	IBOutlet id previewView;
	IBOutlet id previewWindow;

	IBOutlet id scheduler;
	IBOutlet id fermAboveOutlet;
	IBOutlet id fermDistOutlet;
    IBOutlet id fermHorOutlet;
    IBOutlet id fermTextOutlet;
    IBOutlet id fermTypeOutlet;
//1.937
//1.940
    IBOutlet id controllerRedoOutlet;
    IBOutlet id controllerUndoOutlet;
    IBOutlet id undoMenu;
    IBOutlet id redoMenu;
//1.941
    IBOutlet id symbolAboveOutlet;
    IBOutlet id symbolDistOutlet;
    IBOutlet id symbolHorOutlet;
    IBOutlet id symbolTextOutlet;
    IBOutlet id symbolTypeOutlet;
    IBOutlet id symbolAccOutlet;
#ifdef NA_VERSION_2
    IBOutlet id hotButton147;
    IBOutlet id hotButton148;
    IBOutlet id hotButton149;
#endif
//1.942
    IBOutlet id distanceSlider;
    IBOutlet id horizontalSlider;
    IBOutlet id mNumBarlineOutlet;
    IBOutlet id mNumStyleOutlet;
    IBOutlet id mNumWhichOutlet;
    IBOutlet id mNumTypeOutlet; // added 3.012
//1.951
#ifdef NA_VERSION_2
    IBOutlet id hotButton150;
#endif
    IBOutlet id staffSliderOutlet;
    IBOutlet id newStaffSliderOutlet;
//1.952
    IBOutlet id staffView;
    IBOutlet id newStaffView;
//1.954
    IBOutlet id dString1Outlet;
    IBOutlet id dString2Outlet;
    IBOutlet id dString3Outlet;
    IBOutlet id dString4Outlet;
        
    IBOutlet NSPanel *dulcimerPanel;
    IBOutlet id dulcimerIncrement;
    IBOutlet id dulcimerStemOutlet;
    IBOutlet id dulcimerStringOutlet;
    IBOutlet id extendStemsOutlet;
    IBOutlet id dulcimerPosOutlet;
//1.956
    IBOutlet NSPanel *guitarPanel;
    IBOutlet id guitarIncrement;
    IBOutlet id guitarStemOutlet;
    IBOutlet id guitarExtendStemOutlet;
    IBOutlet id guitarPosOutlet;
    IBOutlet id gString1Outlet;
    IBOutlet id gString2Outlet;
    IBOutlet id gString3Outlet;
    IBOutlet id gString4Outlet;
    IBOutlet id gString5Outlet;
    IBOutlet id gString6Outlet;
#ifdef NA_VERSION_2
    IBOutlet id hotButton151;
    IBOutlet id hotButton152;
    IBOutlet id hotButton161;
#endif
    IBOutlet id errorButton;
//1.957
    IBOutlet id guidoDataTypeOutlet;


    IBOutlet id multiPageMenu;
    IBOutlet id patchBank;
    IBOutlet id patchChannel;
    IBOutlet id patchNumber;
    IBOutlet id lCourse1Outlet;
    IBOutlet id lCourse2Outlet;
    IBOutlet id lCourse3Outlet;
    IBOutlet id lCourse4Outlet;
    IBOutlet id lCourse5Outlet;
    IBOutlet id lCourse6Outlet;
    IBOutlet id lCourse7Outlet;
    IBOutlet id lCourse8Outlet;
    IBOutlet id lCourse9Outlet;
    IBOutlet id lCourse10Outlet;
//1.973
    IBOutlet id		text21Outlet;
    IBOutlet id		text22Outlet;
    IBOutlet id		text23Outlet;
    IBOutlet id		text24Outlet;
    IBOutlet id		text25Outlet;
    IBOutlet id		text26Outlet;
    IBOutlet id		text27Outlet;
    IBOutlet id		text28Outlet;
    IBOutlet id		text29Outlet;
    IBOutlet id		text30Outlet;
    IBOutlet id		text31Outlet;
    IBOutlet id		text32Outlet;
    IBOutlet id		text33Outlet;
    IBOutlet id		text34Outlet;
    IBOutlet id		text35Outlet;
    IBOutlet id		text36Outlet;
    IBOutlet id		text37Outlet;
    IBOutlet id		text38Outlet;
    IBOutlet id		text39Outlet;
    IBOutlet id		text40Outlet;
    IBOutlet id		text41Outlet;
    IBOutlet id		text42Outlet;
    IBOutlet id		text43Outlet;
    IBOutlet id		text44Outlet;
    IBOutlet id		text45Outlet;
    IBOutlet id		text46Outlet;
    IBOutlet id		text47Outlet;
    IBOutlet id		text48Outlet;
    IBOutlet id		text49Outlet;
    IBOutlet id		text50Outlet;
    IBOutlet id		libraryScrollView;
    IBOutlet id		textLibraryPathDisplay;
    IBOutlet id		imageLibraryPathDisplay;
// 1.981
    IBOutlet id		qtNumberOutlet;
    IBOutlet id		percussionData;
    IBOutlet id		percussionChannel;
    IBOutlet id		percussionBank;
    IBOutlet id 		percussionSlider;
    IBOutlet id 		percussionDevice;

//1.987
    IBOutlet id		controlInspectorView;
    IBOutlet id		imageTypeOutlet;
    IBOutlet id		imageForm;
    IBOutlet id		noteForm;
    IBOutlet NSPanel *imageInfoPanel;
    
    IBOutlet NSMenu *scoreMenu;

//1.988
    IBOutlet id 	controlMenuOutlet;
//1.994
    IBOutlet id gdShouldUseCROutlet;
	ImageLibraryController *imageLibraryController;

#ifdef NA_VERSION_3
    IBOutlet id	clefKeySubview;
    IBOutlet id	accSubview;
    IBOutlet id	timeSigSubview;
    IBOutlet id	barlineSubview;
    IBOutlet id changeThisBarlineOutlet;
    IBOutlet id changeThisBraceOutlet;
    IBOutlet id	fermataSubview;
    IBOutlet id	graphicsSubview;
    IBOutlet id	numbersSubview;
    IBOutlet id	staffSubview;
    IBOutlet id centreStaves2Outlet;
    IBOutlet id hideStaffWhereOutlet;
    IBOutlet id hideStaffIDOutlet;
    IBOutlet id showStaffWhereOutlet;
    IBOutlet id showStaffIDOutlet;
    IBOutlet id	showStaffBraceOutlet;
    IBOutlet id	showStaffBarlineOutlet;
    IBOutlet id	staffAttributesSubview;
    IBOutlet id	staffLabelsWhereOutlet;
    IBOutlet id	staffLabelsNumOutlet;
    IBOutlet id	staffLabelsSlider;
    IBOutlet id	staffSizeNumOutlet;
    IBOutlet id	staffSizeSlider;
    IBOutlet id	staffSizeSizeOutlet;
    IBOutlet id	staffSizeChangeAllOutlet;
    IBOutlet id	staffSizeWhereOutlet;
    IBOutlet id	measuresSubview;
    IBOutlet id	performanceSubview;
    IBOutlet id	editSubview;
    IBOutlet id action1Subview;
    IBOutlet id action2Subview;
    IBOutlet id lyricSubview;
	IBOutlet id 	editInspectorView;
	IBOutlet NSPanel *editPanel;
	IBOutlet id 	editMenuOutlet;
	IBOutlet id 	toolbarSubview;
#endif
// 3.005
	IBOutlet id	midiOutButtons;
	IBOutlet id 	midiOutPorts;
	IBOutlet id  midiPortMatrix;
	IBOutlet NSPanel *midiPortsPanel;
//2.000
	IBOutlet id loadingOutlet;
	IBOutlet NSSlider *fullDurationSlider;
	IBOutlet NSTextField *fullDurationOutlet;
	IBOutlet NSMatrix *measureNumberTypeOutlet;
	IBOutlet id showRulerButton;
	IBOutlet id pageSetupButton;
	IBOutlet id	extendedNoteController;
	IBOutlet id	transportController;
	IBOutlet id	antescofoController;
	
	
    IBOutlet id midiInPorts;
	IBOutlet NSMatrix *musicPresets;
	IBOutlet NSMatrix *scorePresets;
    IBOutlet NSPanel *networkPortPanel;
    __weak IBOutlet NSMatrix *networkPanelPortsOutlet;
    __weak IBOutlet NSMatrix *networkPanelPortsAddressOutlet;
	IBOutlet NSMatrix *networkFlashOutlet;
	IBOutlet NSSlider *latencySlider;
	IBOutlet NSTextField *latencyOutlet;
	IBOutlet NSMatrix *followMethodOutlet;
	IBOutlet TempoView *tempoView;
	IBOutlet NSButton *monitorOutlet;
	IBOutlet NSButton *sendBeatDataOutlet;
	IBOutlet NSMatrix *featheredBeamMatrix;
	IBOutlet NSTextField *minTrackingTimeOutlet;

	NSMutableArray *walkList;
//    NSMutableArray *restoreList;

    IBOutlet id previousSelImage;
	IBOutlet NSPanel *noteWriterPanel;
    IBOutlet id nwButton1;
    IBOutlet id nwMenu1;
	IBOutlet NSMatrix *messageProtocol;
	IBOutlet NSPanel *breakPointPanel;
	IBOutlet BreakPointView *bpfView;
    IBOutlet id glissLineTypeOutlet;
    IBOutlet id antescofoTextOutlet;
    IBOutlet id antescofoImageOutlet;
    IBOutlet NSPanel *antescofoPanel;
    IBOutlet id antescofoBeatOutlet;
    IBOutlet id antescofoBasicOutlet;
	AudioSystem *audioSystem;
	IBOutlet DLSController *dlsController;
	IBOutlet NSPanel *blankPagePanel;
    IBOutlet id blankMeasuresOutlet;
    IBOutlet id blankMeasuresSlider;
    IBOutlet id blankTotalOutlet;
    IBOutlet id blankSystemOutlet;
    IBOutlet id blankSystemSlider;
    IBOutlet id blankWhereOutlet;
    IBOutlet NSPanel *keySigPanel;
    IBOutlet id audioFileMenuView;
    IBOutlet id audioFileMenu;
	IBOutlet NSMatrix  *staffLineDashOutlet;

    IBOutlet id asVerboseOutlet;
    IBOutlet id asIncludeHeader;
    IBOutlet id asExtractFromOutlet;
    IBOutlet id asExtractStaffOutlet;
    IBOutlet id asExtractStavesOutlet;
    IBOutlet id asUseRationalsOutlet;
    IBOutlet id asIncludeTempoOutlet;
	IBOutlet GFWDController *gfwdController;
	IBOutlet NSView *attachedView;
    IBOutlet id asShouldIncludeBFPOutlet;
    IBOutlet id asBPFBeatResolutionOutlet;

	IBOutlet NSPanel *tupletPanel;
	IBOutlet TupletView *tupletView;
	IBOutlet GFWDNoteController *gfwdNoteController;
	IBOutlet NSButton *lockGFWDOutlet;
	IBOutlet NSTextField *eventJumpsOutlet;
	IBOutlet NSTextField *eventErrorsOutlet;
	IBOutlet NSButton *lockImageSize;
	IBOutlet NSMatrix *tremoloBeamOutlet;
	
	IBOutlet NSPanel *staffPanel;

	IBOutlet NSPanel *irrationalTimePanel;
	IBOutlet TS2View *tS2ViewOutlet;
    IBOutlet NSTextField *tS2ToMeasureOutlet;
    IBOutlet NSMatrix *tS2AdjustOutlet;
    IBOutlet NSMatrix *tS2ThisMeasureOutlet;
    IBOutlet NSButton *tS2BeamOutlet;
    IBOutlet NSButton *changeSpine2Outlet;
	IBOutlet NSMatrix *networkInputProtocolOutlet;
	
	IBOutlet NSPanel *spatialPanel;
	IBOutlet NSTextField *spatialField1;
	IBOutlet NSButton *spatialIncludeBarlines;
	IBOutlet NSButton *spatialIncludeTimeSigs;
	IBOutlet id registerVersionOutlet;
	__weak IBOutlet NSTextField *infoVersionOutlet;
    __weak IBOutlet NSTextField *fileVersionOutlet;
    
    
	IBOutlet SpatialTimeView *spatialTimeView;
	PrintCanvas *printCanvas;
	BOOL importFromIPad;
	
	IBOutlet NSPanel *cypherPanel;
	IBOutlet CypherView *cypherView;
	
	IBOutlet NSPanel *noteHeadPanel;
	IBOutlet CustomNoteHeadView *noteHeadView;

	IBOutlet NSTextField *deleteAllPagesOutlet;
    PageLayoutController *pageLayoutController;
    
	IBOutlet NSPopUpButton *tempoPopup;
	int currentNoteType;
	float tempoMultiplier;
	IBOutlet NSTextField *variableNoteTempo;
    
    
    IBOutlet NSPanel *velocityPanel;
    IBOutlet VelocityView *velocityView;
    IBOutlet NSPanel *antescofoMonitor;
    IBOutlet AntescofoView *antescofoView;
    
    
	IBOutlet NSMatrix *pedalTypeOutlet;
	// VERSION 2.60
	IBOutlet NSPanel *pedalControlPanel;
	IBOutlet NSTextField *pedalVelocityField;
    
	IBOutlet NSMatrix *volumeMatrix;
	IBOutlet NSButton *interpretDynamicsOutlet;
	IBOutlet NSButton *performTrillsOutlet;
	IBOutlet NSButton *performTremoloOutlet;
	IBOutlet NSButton *performTremoloBeamOutlet;
	IBOutlet NSButton *performGlissandoOutlet;

    // version 2.67
	
	IBOutlet NSPanel *errorPanel;
	IBOutlet NSTextView <NSTextInputClient> *errorText;
	IBOutlet NSTextField *errorComment;
	IBOutlet NSButton *includeEmptyMeasuresOutlet;
	
	//version 2.602
    QuickScoreController *quickScoreController;

    //version 2.638
    IBOutlet NSPanel *ancientChinesePanel;
    IBOutlet AncientView *ancientView;

    IBOutlet NSTextField *bitSizeOutlet;
    //version 3.000
    IBOutlet MidiRecorderPanel *newMidiRecorder;

    // version 3.212
    
    __weak IBOutlet NSSlider *tuningSlider;
    __weak IBOutlet NSTextField *tuningTextField;
    __weak IBOutlet NSTextField *tuningNextNoteOutlet;
    
    __weak IBOutlet NSButtonCell *hotButton400;
    __weak IBOutlet NSButtonCell *hotButton401;
    __weak IBOutlet NSButtonCell *hotButton402;
    __weak IBOutlet NSButtonCell *hotButton405;
    IBOutlet NSPanel *partCleanupPanel;
    __weak IBOutlet NSPopUpButton *whichVoicePopup;
}
- (id)init;
- (IBAction)showMidiSetupPanel:(id)sender;

- (IBAction)recorderPanel:(id)sender;

- (IBAction)setWhat:(id)sender;
- (IBAction)close:(id)sender;
- (IBAction)doClose:(id)sender;
- (void)setWhatFlag:(int)mode;
- (int)whatFlag;
- (id)docSetup;
- (void)applicationDidFinishLaunching:(NSNotification *)notification;
- (id)player;
- (id)makeEnclosingWindow:(NSRect)rect;
- (IBAction)createDocument:(id)sender;
- (IBAction)newDocument:(id)sender;
- (IBAction)playScore:(id)sender;
- (IBAction)playSelection:(id)sender;
- (IBAction)prefsPanel:(id)sender;
- (IBAction)extractPanel:(id)sender;
- (IBAction)infoPanel:(id)sender;
- (IBAction)setVoice:(id)sender;
- (IBAction)stepBack:(id)sender;
- (IBAction)printDocument:(id)sender;
- (IBAction)swallowTie:(id)sender;
- (IBAction)hideTuplets:(id)sender;
- (IBAction)formTuplet:(id)sender;
- (IBAction)hideBracket:(id)sender;
- (IBAction)setTransposeDir:(id)sender;
- (IBAction)calcIntervalString:(id)sender;
- (IBAction)doTranspose:(id)sender;
- (IBAction)intervalFromKey:(id)sender;
- (IBAction)customizeScore:(id)sender;
- (IBAction)setCustomSystem:(id)sender;
- (id)setupControl;
- (IBAction)pageSetup:(id)sender;
- (IBAction)lyricPanel:(id)sender;
- (IBAction)nextVoice:(id)sender;
- (IBAction)nextSubBeat:(id)sender;
- (IBAction)setLeading:(id)sender;
- (IBAction)setVerse:(id)sender;
- (IBAction)alterImageSize:(id)sender;
- (IBAction)restoreImageSize:(id)sender;
- (IBAction)beamNotes:(id)sender;
- (IBAction)enharmonic:(id)sender;
- (IBAction)unbeamNotes:(id)sender;
- (IBAction)beamOnBeat:(id)sender;
- (IBAction)insertRests:(id)sender;
- (IBAction)addAccidental:(id)sender;
- (IBAction)setNoteKind:(id)sender;
- (IBAction)setTuplet:(id)sender;
- (IBAction)formatPage:(id)sender;
- (IBAction)formatSystem:(id)sender;
- (IBAction)showRatio:(id)sender;
- (IBAction)flipTuplet:(id)sender;
- (IBAction)addDots:(id)sender;
- (ScoreView *)scoreView;
- (id)commandOutlet;
- (void)keyboardNote:(int)key;
- (void)insertRest:(id)sender;
- (id)voiceOutlet;
- (void)setCurrentPointSize:(float)pSize;
- (void)changeMode:(int)newMode;
- (id)clavier;
- (IBAction)flipStem:(id)sender;
- (int)midiProc;
- (void)setMidiProc:(int)newProc;
- (IBAction)clearTuplets:(id)sender;
- (IBAction)copy:(id)sender;
- (IBAction)copyAll:(id)sender;
- (id)editor;
- (id)chooser;
- (id)formatter;
- (int)tuplet;
- (int)inTimeOf;
- (float)getCompressionFactor;
- (int)clickChannel;
- (int)inputChannel;
- (void)setPalette:(NSString *)theCommand;
- (void)clearPalette;
- (void)clearDots;
- (id)transposeDisplay;
- (id)toKeyDisplay;
- (id)fromKeyDisplay;
- (IBAction)wrapForward:(id)sender;
- (IBAction)wrapBackward:(id)sender;
- (id)mInSystemOutlet;
- (IBAction)doMeasuresInSystem:(id)sender;
- (IBAction)doSystemsOnPage:(id)sender;
- (IBAction)tieNotes:(id)sender;
- (IBAction)untieNotes:(id)sender;
- (IBAction)wrapSysForward:(id)sender;
- (IBAction)wrapSysBackward:(id)sender;
- (IBAction)setThisPageOnly:(id)sender;
- (id)sysOnPageOutlet;
- (id)sInSystemOutlet;
- (IBAction)sISChangeStaff:(id)sender;
- (IBAction)addStaff:(id)sender;
- (IBAction)insertStaff:(id)sender;
- (IBAction)sISShowStaff:(id)sender;
- (IBAction)sISHideStaff:(id)sender;
- (IBAction)sISSetBrace:(id)sender;
- (IBAction)sISSetBarline:(id)sender;
- (IBAction)setStaffClef:(id)sender;
- (IBAction)setThisStaffOnly:(id)sender;
- (id)sISStaffLabels;
- (void)clearStaffLabels;
- (void)clearNewStaffLabels;
- (ImageView2 *)imageView;
- (NSPanel *)customPanel;
- (id)voiceIDOutlet;
- (NSFont *)measureNumberFont;
- (NSFont *)pageNumberFont;
- (NSFont *)textFont;
- (NSFont *)lyricFont;
- (NSFont *)staffFont;
- (IBAction)doMeasureNumbers:(id)sender;
- (IBAction)setMNumLocation:(id)sender;
- (IBAction)setMNumWhich:(id)sender;
- (IBAction)setMNumStyle:(id)sender;
- (IBAction)setMNumFont:(id)sender;
- (IBAction)setMNumDistance:(id)sender;
- (IBAction)setMNumType:(id)sender; // added 3.012
- (int)mNumStyle;
- (int)mNumLocation;
- (int)mNumWhich;
- (int)mNumType; // added 3.012
- (id)distanceOutlet;
- (id)playMenu;
- (id)aboveSystemOutlet;
- (IBAction)changeMNumFont:(id)sender;
- (IBAction)doTimeSignature:(id)sender;
- (IBAction)doMTimeSignature:(id)sender;
- (IBAction)cut:(id)sender;
- (IBAction)toTop:(id)sender;
- (int)soundWhat;
- (int)docNumber;
- (int)playStart;
- (BOOL)spineOnly;
- (IBAction)changeKeySig:(id)sender;
- (IBAction)showKeySig:(id)sender;
- (IBAction)hideKeySig:(id)sender;
- (IBAction)hideKeySigOneStaff:(id)sender;
- (IBAction)showControlPanel:(id)sender;
- (IBAction)blJoinAbove:(id)sender;
- (IBAction)blBreakAbove:(id)sender;
- (IBAction)doBarline:(id)sender;
- (IBAction)openDocument:(id)sender;
- (IBAction)saveDocument:(id)sender;
- (IBAction)saveAsDocument:(id)sender;
- (IBAction)saveToDocument:(id)sender;
- (void)saveNoteAbility:(id)whichScore;
- (BOOL)saveThisDocument:(id)theScore;
- (void)saveAsMidiFile:(id)sender;
- (void)saveAsMidiFile2:(id)sender;
- (void)saveAsNoteWriterFile:(id)sender;
- (void)saveAsScoreFile:(id)sender;
- (void)saveAsMaxQListFile:(id)sender;
- (void)saveAsMaxExplodeFile:(id)sender;
- (void)revertToSaved:(id)sender;
- (void)changeFileType:(id)sender;
- (id)converter;
- (id)extracter;
- (IBAction)doPageNumbers:(id)sender;
- (IBAction)setPNumFont:(id)sender;
- (IBAction)changePNumFont:(id)sender;
- (IBAction)excludeMeasure:(id)sender;
- (IBAction)includeMeasure:(id)sender;
- (IBAction)showThisTimeSig:(id)sender;
- (IBAction)hideThisTimeSig:(id)sender;
- (id)firstMeasureOutlet;
- (id)firstPageOutlet;
- (id)pNumCornerOutlet;
- (id)pNumLocOutlet;
- (NSMutableArray *)editList;
- (void)setImageSize:(float)newSize;
- (BOOL)doOpenFile:(NSString *)path;
- (BOOL)doOpenFile:(NSString *)path withDictionary:(NSDictionary *)dict;
- (int)activity;
//- (void)setControlRect;
- (void)setActivity:(int)newActivity;
- (IBAction)removeClef:(id)sender;
- (IBAction)insertClef:(id)sender;
- (IBAction)hitPlay:(id)sender;
- (IBAction)hitPause:(id)sender;
- (IBAction)hitPlayFrom:(id)sender;
- (id)tempoOutlet;
- (IBAction)setDocTempo:(id)sender;
- (id)soloFormOutlet;
- (id)soloOutlet;
- (id)solo2FormOutlet;
- (id)solo2Outlet;
- (NSButtonCell *)playButtonOutlet;
- (NSButtonCell *)pauseButtonOutlet;
- (NSButtonCell *)stopButtonOutlet;
- (IBAction)clearArticulation:(id)sender;
- (IBAction)addArticulation:(id)sender;
- (IBAction)changeArtPosition:(id)sender;
- (IBAction)removeBrace:(id)sender;
- (IBAction)addBrace:(id)sender;
- (void)changeBrace:(int)type;
- (id)nextBeam:oldBeam;
- (void)readDefaults;
- (IBAction)changeTheStaffFont:(id)sender;
- (IBAction)changeTheLyricFont:(id)sender;
- (IBAction)changeTextFont:(id)sender;
- (void)setNewFont:(int)whichFont;
- (IBAction)changeTheLyric:(id)sender;
- (IBAction)selectLyricFont:(id)sender;
- (IBAction)setScale:(id)sender;
- (void)alterScale:(float)scaleValue;
- (IBAction)linkLyrics:(id)sender;
- (IBAction)underscoreLyrics:(id)sender;
- (void)updateControls:fromScore;
- (IBAction)forceAccidental:(id)sender;
- (IBAction)unforceAccidental:(id)sender;
- (IBAction)slurNotes:(id)sender;
- (IBAction)paste:(id)sender;
- (IBAction)pasteOver:(id)sender;
- (IBAction)pasteExact:(id)sender;
- (IBAction)delete:(id)sender;
- (IBAction)insert:(id)sender;
- (IBAction)shiftImages:(id)sender;
- (IBAction)changeVoice:(id)sender;
- (id)activityText;
- (void)clearActivityText;
- (IBAction)changeStaffAssociation:(id)sender;
- (IBAction)toggleGrid:(id)sender;
- (IBAction)buildGraceChord:(id)sender;
- (IBAction)changeRhythm:(id)sender;
- (IBAction)changeDot:(id)sender;
- (IBAction)changeNotehead:(id)sender;
- (IBAction)removeTuplet:(id)sender;
- (IBAction)shiftAccidental:(id)sender;
- (BOOL)gridOn;
- (IBAction)toggleIncrement:(id)sender;
- (IBAction)toggleAlignment:(id)sender;
- (IBAction)shiftDot:(id)sender;
- (IBAction)buildChord:(id)sender;
- (ScoreView *)score;
- (void)changeWhatFlag:(int)newFlag;
- (BOOL)controlPointsOn;
- (void)setCPState:(BOOL)newState;
- (IBAction)changeSpacing:(id)sender;
- (IBAction)setSpacingDistance:(id)sender;
- (void)setDefaultFont:(int)newFont;
- (IBAction)changeStaffType:(id)sender;
- (IBAction)addGraceSlash:(id)sender;
- (IBAction)removeGraceSlash:(id)sender;
- (IBAction)showInspectorPanel:(id)sender;
- (id)beamView;
- (IBAction)doGraphics:(id)sender;
- (IBAction)changeLineWidth:(id)sender;
- (float)lineWidth;
- (float)fillGray;
- (float)lineGray;
- (float)textGray;
- (int)fillMethod;
- (float)fillAlpha;
- (void)resetTSView;
- (void)resetMTSView;
- (void)setBeatGroupView;
- (id)staffNumberOutlet;
- (IBAction)setJustification:(id)sender;
- (id)labelJustOutlet;
- (void)updateTuplet;
- (id)showFirstOutlet;
- (id)qlistWhatOutlet;
- (id)qlistTimeOutlet;
- (IBAction)flipTie:(id)sender;
- (IBAction)deleteLastPage:(id)sender;
- (void)setDeletePage;
- (NSCursor *)crossCursor;
- (NSCursor *)noteCursor;
- (NSCursor *)moveCursor;
- (NSCursor *)pencilCursor;
- (IBAction)removeTremolo:(id)sender;
- (IBAction)addTremolo:(id)sender;
- (IBAction)adjustTremolo:(id)sender;
- (IBAction)forceTremolo:(id)sender;
- (IBAction)openTheTemplate:(id)sender;
- (IBAction)saveTheTemplate:(id)sender;
- (IBAction)bringToFront:(id)sender;
- (IBAction)sendToBack:(id)sender;
- (IBAction)showQListPanel:(id)sender;
- (BOOL)useScoreTempo;
- (BOOL)includeQListDelta;
- (BOOL)shouldGenerateExplode;
- (IBAction)changeLineType:(id)sender;
- (int)lineType;
- (IBAction)doLineWidth:(id)sender;
- (IBAction)showCopyTypesPanel:(id)sender;
- (BOOL)copyTypeAt:(int)whichType;
- (BOOL)shouldPlayMax;
- (IBAction)selectPage:(id)sender;
- (IBAction)selectDocument:(id)sender;
- (NSPanel *)controlPanel;

- (IBAction)doExtract:(id)sender;
- (IBAction)exImageSize:(id)sender;
- (IBAction)exCalcDistance:(id)sender;
- (IBAction)exStavesPer:(id)sender;
- (float)exDistanceBetween;
- (int)exBraceType;
- (int)exLabelType;
- (id)exCalcMeasuresOutlet;
- (id)exCompressRestsOutlet;
- (int)exDensity;
- (int)exCreateType;
- (float)firstBeatDistance;
- (id)createPartDocument:(float)width :(float)height;
- (int)countImagesInMeasure:(int)mNum :(int)numStaves in:(id)oldScore :(BOOL)willCompress;
- (IBAction)measureRests:(id)sender;
- (id)undoer;
- (IBAction)undo:(id)sender;
- (int)isSolidOrDashed;
- (int)readVersion;
- (void)setReadVersion:(int)thisVersion;
- (IBAction)removeDash:(id)sender;
- (IBAction)removeUnderscore:(id)sender;
- (IBAction)hidePageNumber:(id)sender;
- (IBAction)showPageNumber:(id)sender;
- (IBAction)setMeasureNumberTo:(id)sender;
- (void)incrementVoice;
- (IBAction)showLutePanel:(id)sender;
- (IBAction)luteEvent:(id)sender;
- (float)luteIncrement;
- (BOOL)luteChordOn;
- (IBAction)luteShiftLeft:(id)sender;
- (IBAction)luteShiftRight:(id)sender;
- (IBAction)luteInsertFlag:(id)sender;
- (IBAction)hideShowLedgers:(id)sender;
- (IBAction)hideShowStems:(id)sender;
- (IBAction)cReturn:(id)sender;
- (void)checkButtonsMenu:(BOOL)isOn;
- (IBAction)showHideButtons:(id)sender;
- (IBAction)showHideCP:(id)sender;
- (int)getTuplet;
- (IBAction)mergeNotes:(id)sender;
- (IBAction)makeTextGlobal:(id)sender;
- (IBAction)makeTextLarger:(id)sender;
- (IBAction)makeTextSmaller:(id)sender;
- (BOOL)shouldFormatLyrics;
- (BOOL)shouldFormatNotes;
- (BOOL)rectHasFixedSize;
- (IBAction)offsetStartNote:(id)sender;
- (IBAction)offsetEndNote:(id)sender;
- (IBAction)offsetHeight:(id)sender;
- (IBAction)tieHeight:(id)sender;
- (BOOL)shouldSendPatch;
- (IBAction)beamGroups:(id)sender;
- (IBAction)tieGroups:(id)sender;
- (BOOL)shouldPlaySolo;
- (int)playWhichSolo;
- (IBAction)alignVertical:(id)sender;
- (IBAction)alignHorizontal:(id)sender;
- (IBAction)showPanicPanel:(id)sender;
- (IBAction)rebuildSpine:(id)sender;
- (IBAction)rebuildSpineOnSystem:(id)sender;
- (BOOL)midiOn;
- (BOOL)dspOn;
- (BOOL)quicktimeOn;
- (IBAction)toggleAccBrackets:(id)sender;
- (IBAction)refreshPage:(id)sender;
- (IBAction)addThisAccidental:(id)sender;
- (IBAction)changeDocSize:(id)sender;
- (IBAction)newHeight:(id)sender;
- (IBAction)newWidth:(id)sender;
- (IBAction)showDocSizePanel:(id)sender;
- (IBAction)setVelocity:(id)sender;
- (IBAction)setRelDur:(id)sender;
- (IBAction)changeRelDur:(id)sender;
- (IBAction)setMuteNotes:(id)sender;
- (IBAction)setDynamic:(id)sender;
- (IBAction)createCresc:(id)sender;
- (int)currentVel;
- (BOOL)accentDownbeat;
- (void)hideTS:(int)mNum :(id)score;
- (void)showTS:(int)mNum :(id)score;
- (BOOL)shouldAllowPitchBend;
- (int)pitchBendRange;
- (void)setLayoutMarginsFrom:(int)oldType;
- (float)exMarginTop;
- (float)exMarginBottom;
- (float)exMarginLeft;
- (float)exMarginRight;
- (IBAction)midiReset:(id)sender;
- (IBAction)doHotButton:(id)sender;
- (IBAction)hotAction:(id)sender;
- (void)turnOnButton:(int)onButton;
- (void)turnOffButton:(int)offButton;
- (IBAction)addTextFrame:(id)sender;
- (float)pNumX;
- (float)pNumY;
- (IBAction)showMeterMap:(id)sender;
- (IBAction)createMeters:(id)sender;
- (IBAction)showPerfMapPanel:(id)sender;

- (NSPrintInfo *)printInfo;
- (void)updatePrintInfoWith:(NSPrintInfo *)pInfo;

- (IBAction)showTextLibrary:(id)sender;
- (IBAction)enterText:(id)sender;
- (BOOL)jumpToVABar;
- (void)setFileType:panel :(int)whichType;
- (NSURL *)currentDirectory;
- (id)nextImage:prevImage;
- (IBAction)hideShowBarline:(id)sender;
- (IBAction)formatMeasures:(id)sender;
- (void)setThisBarline:(int)type;
- (IBAction)resetPositions:(id)sender;
- (IBAction)changeLabels:(id)sender;
- (IBAction)deleteTimeSigs:(id)sender;
- (IBAction)printAll:(id)sender;
- (IBAction)saveLibrary:(id)sender;
- (IBAction)loadLibrary:(id)sender;
- (IBAction)autoLoadLibrary;
- (BOOL)readLibrary:(NSString *)fileName;
- (IBAction)shiftTextH:(id)sender;
- (IBAction)shiftTextV:(id)sender;
- (BOOL)receiveMidi;
- (IBAction)showCommandList:(id)sender;
- (IBAction)passCommand:(id)sender;
- (BOOL)lyricButtonsOn;
- (BOOL)shouldScrollOnPlayback;
- (void)forceAlignmentBar:(BOOL)onOrOff;
- (IBAction)showTempoPanel:(id)sender;
- (void)changeTempoTo:(float)newTempo;
- (void)addScrollPages:(int)sNum :(int)eNum with:(float)delay :(perfList *)perfArray inScore:(ScoreView *)score;
- (void)shutOff;
- (void)jumpPage:(int)pNum;
- (IBAction)hidePNumber:(id)sender;
- (IBAction)hideSystemDividers:(id)sender;
- (void)showLoading:(int)theVersion;
- (IBAction)changeClef:(id)sender;
- (IBAction)insertBlankMeasure:(id)sender;
- (IBAction)deleteThisMeasure:(id)sender;
- (IBAction)showHideNotePar:(id)sender;
- (IBAction)removeGraphicClef:(id)sender;
- (IBAction)showHideGraphics:(id)sender;
- (IBAction)showOverview:(id)sender;
- (IBAction)setOverviewScaleFrom:(id)theScore;
- (void)doOverview;
- (void)loadOverview;
- (BOOL)shouldCountGraphicNotes;
- (IBAction)straightenAllBeams:(id)sender;
- (BOOL)shouldExtractMultiple;
- (BOOL)forceTie;
- (BOOL)autoFormat;
- (IBAction)setToVoice:(id)sender;
- (IBAction)addCautionaryTS:(id)sender;
- (IBAction)addCautionaryTSDoc:(id)sender;
- (NSColor *)lineColor;
- (NSColor *)getTextColor;
- (NSColor *)fillColor;
- (IBAction)setDensity:(id)sender;
- (int)breveType;
- (IBAction)forceSharpsFlats:(id)sender;
- (float)oddMarginOffset;
- (float)evenMarginOffset;
- (IBAction)addNatDots:(id)sender;
- (IBAction)setNatNote:(id)sender;
- (void)clearNatDots;
- (void)setPalette2:(NSString *)theCommand;
- (IBAction)toggleFicta:(id)sender;
- (IBAction)toggleMensur:(id)sender;
- (IBAction)convertToNathan:(id)sender;
- (IBAction)convertFromNathan:(id)sender;
- (BOOL)shouldUseFicta;
- (BOOL)shouldUseMensur;
- (BOOL)shouldUseTickBarlines;
- (BOOL)shouldDrawConductor;
- (IBAction)convertToTablature:(id)sender;
- (IBAction)shiftCourse:(id)sender;
- (IBAction)shiftCourseUp:(id)sender;
- (id)useNaturalsOutlet;
- (IBAction)calcTransDirection:(id)sender;
- (IBAction)mapPitches:(id)sender;
- (IBAction)yesRegister:(id)sender;
- (IBAction)cancelRegister:(id)sender;
- (void)checkRegistration;
- (void)checkLicense;
- (void)writeOwner;
- (int)readOwner;
- (void)demoAlert;
- (BOOL)runAsDemo;
- (IBAction)tracksOn:(id)sender;
- (IBAction)tracksOff:(id)sender;
- (BOOL)shouldPlayVoice:(int)vNum;
- (IBAction)loadSpacing:(id)sender;
- (IBAction)setSpacing:(id)sender;
- (IBAction)showSpacingPanel:(id)sender;
- (void)setSystemSpace:system;
- (void)loadMaps;
- (IBAction)makeHeader:(id)sender;
- (IBAction)removeHeader:(id)sender;
- (float)dotPosition:(float)pSize;
- (NSColor *)imageColour;
- (IBAction)showAccidental:(id)sender;
- (IBAction)hideAccidental:(id)sender;
- (NSApplicationTerminateReply)shouldTerminate;
- (BOOL)application:(NSApplication *)sender openFile:(NSString *)path;
- (int)midiStart;
- (int)pagePosition;
- (IBAction)saveAsGuidoFile:(id)sender;
- (IBAction)selectStaffFont:(id)sender;
- (void)setMeasureUnits:(int)newType;
- (IBAction)importGuido:(id)sender;
- (BOOL)gdImportBeamNotes;
- (IBAction)saveAsCsoundFile:(id)sender;
- (GuidoConverter *)guidoConverter;
- (CsoundConverter *)csoundConverter;
- (NSColor *)selectionColour;
- (IBAction)adjustStems:(id)sender;
- (BOOL)shouldEditLyrics;
- (void)passImageColour:(NSColor *)newColor;
- (IBAction)setBeatGrouping:(id)sender;
- (IBAction)hideThisStaffOnly:(id)sender;
- (void)finalInit;

- (IBAction)setMNumAbove:(id)sender;
- (IBAction)setMNumOffset:(id)sender;
- (int)horizontalOffset;
- (IBAction)saveAsPDFFile:(id)sender;
- (IBAction)saveAsTIFFFile:(id)sender;
- (Preferences *)getPreferences;
- (void)flashMeasure:(int)mNum;
- (id)getInfoPanel;
//VERSION 1.66
- (IBAction)showToolBar:(id)sender;
- (IBAction)toggleKeyboard:(id)sender;
- (IBAction)toggleLyrics:(id)sender;
- (IBAction)toggleMidi:(id)sender;
- (IBAction)togglePreferences:(id)sender;
- (IBAction)toggleCommandList:(id)sender;
- (IBAction)doPageLayout:(id)sender;
- (IBAction)showGuidoPanel:(id)sender;
- (id)gdImportOutlet;
- (id)gdExportOutlet;
- (int)guidoLevel;
- (BOOL)isGuidoSpacingOn;
- (BOOL)shouldIncludeGraphics;

- (IBAction)toggleOverview:(id)sender;
- (IBAction)toggleTextLibrary:(id)sender;
- (IBAction)togglePanic:(id)sender;
- (IBAction)toggleGuido:(id)sender;
- (IBAction)toggleCopyTypes:(id)sender;
- (IBAction)toggleRecorder:(id)sender;
- (IBAction)toggleExtractPanel:(id)sender;
- (IBAction)toggleDocSizePanel:(id)sender;
- (IBAction)toggleSpacingPanel:(id)sender;
- (BOOL)antialiasingOn;
- (IBAction)showRuler:(id)sender;
- (BOOL)isOptimized;
- (IBAction)createPartialMeasure:(id)sender;
- (void)loadPreferences;
- (BOOL)isValidLicense;
// 1.901
- (IBAction)transposePlayback:(id)sender;
- (IBAction)cancelTranspose:(id)sender;
//1.905
- (void)loadOpenWindows;
- (void)calcOpenWindows;
- (IBAction)saveAsEPSFile:(id)sender;
//1.908
- (IBAction)fillAcross:(id)sender;
- (IBAction)fillDown:(id)sender;
- (BOOL)quickKeysOn;
- (void)didEndPageLayout:(NSPageLayout *)pageLayout returnCode:(int)result contextInfo:(void *)contextInfo ;

/********************************/
//1.911
- (IBAction)doGliss:(id)sender;
- (NSPageLayout *)pageLayout;
- (IBAction)changeGlissType:(id)sender;
- (IBAction)removeGliss:(id)sender;
- (IBAction)showWebHelp:(id)sender;
- (IBAction)showPDFHelp:(id)sender;
//1.915
- (id)playingScore;
//1.917
- (IBAction)shiftGlissStart:(id)sender;
- (IBAction)shiftGlissEnd:(id)sender;
//1.921
- (IBAction)exSetOrientation:(id)sender;
- (IBAction)exSetPrintReduction:(id)sender;
- (IBAction)exSetPaperSize:(id)sender;
- (void)exCalcPaperSize;
/********************************/
// 1.923
- (IBAction)filterImages:(id)sender;
- (IBAction)filterSetType:(id)sender;
- (IBAction)filterSetPC1:(id)sender;
- (IBAction)filterSetPC2:(id)sender;
- (IBAction)filterSetP1:(id)sender;
- (IBAction)filterSetP2:(id)sender;
- (IBAction)filterClearChecks:(id)sender;
// 1.925
- (IBAction)saveSelectionAsPDF:(id)sender;
- (IBAction)saveSelectionAsEPS:(id)sender;
- (IBAction)convertNotesToRests:(id)sender;
- (void)readLibraryField:(NSUnarchiver *)ts :(NSTextView *)tv;
- (void)writeLibraryField:(NSArchiver *)ts :(NSTextView *)tv;
- (BOOL)isMidiInputOn;
// 1.926
//- (id)scheduler;
//1.932
- (IBAction)fermAddImage:(id)sender;
- (IBAction)fermRemoveImage:(id)sender;
- (IBAction)fermChangePos:(id)sender;
- (BOOL)modalSaveThisDocument:(id)theScore;
- (IBAction)setMidiPort:(id)sender;
- (void)cleanUp;
- (IBAction)showMidiPortPanel:(id)sender;
//1.937
- (IBAction)playFrom:(id)sender;
//1.940;
- (IBAction)redo:(id)sender;
- (id)controllerRedoOutlet;
- (id)controllerUndoOutlet;
- (id)undoMenu;
- (id)redoMenu;
//1.941
- (IBAction)symbolAddImage:(id)sender;
- (IBAction)symbolRemoveImage:(id)sender;
- (IBAction)symbolChangePos:(id)sender;
//1.942
- (NSString *)chooseLibrary;
- (NSString *)chooseDictionary;
- (id)lastScore;
- (void)setInspectorMeasureNum:(MNStructure)mn;
- (int)mNumEvery;
- (int)mNumCode;
- (void)setInspectorLineWidth:(float)defaultWidth;
//1.951
- (void)updateStaffNumbers:(int)sNum;
- (IBAction) clearStaffTypes:(id)sender;
//1.952
- (id)staffView;
//1.953
- (BOOL)includeGuidoSlurData;
- (BOOL)includeGuidoBeamData;
- (BOOL)includeGuidoPageLayout;
- (BOOL)includeGuidoSystemLayout;
- (BOOL)includeGuidoStaffLayout;
- (BOOL)includeGuidoFontData;
//1.954
- (IBAction)showDulcimer:(id)sender;
- (IBAction)dulcimerEvent:(id)sender;
- (float)dulcimerIncrement;
- (IBAction)setDulcimerRhythm:(id)sender;
//1.955
- (IBAction)tabFormSlur:(id)sender;
- (IBAction)tabFormTie:(id)sender;
- (void)passPalette:(NSString *)theCommand;
- (float)defaultStemLength;
- (NSFont *)tablatureFont;
//1.956
- (BOOL)autoBeam;
- (IBAction)showGuitar:(id)sender;
- (IBAction)guitarEvent:(id)sender;
- (float)guitarIncrement;
- (IBAction)setGuitarRhythm:(id)sender;
- (IBAction)guitarFormSlur:(id)sender;
- (IBAction)guitarFormTie:(id)sender;
- (IBAction)makeTiesDashed:(id)sender;
- (IBAction)makeTiesSolid:(id)sender;
- (void)flashError;
//1.957
- (int)guidoDataType;
- (int)octave;
// 1.961
- (IBAction)displayPreview:(id)sender;
- (NSPoint)docTopLeft;
- (id)inspectorPanel;
//1.962
- (BOOL)multiPageDisplay;
- (IBAction)toggleMultiPageDisplay:(id)sender;
- (BOOL)runMidiInBackground;
- (BOOL)midiMono;
//- (IBAction)showMidiPatchDrawer:(id)sender;
//- (IBAction)sendPatch:(id)sender;
//- (IBAction)closePatch:(id)sender;
- (IBAction)centreTextOnPage:(id)sender;
- (IBAction)toggleTool:(id)sender;
//- (id)midiToggle;
- (void)readTemplatePath:(NSString *)path;
- (int)getPitchOfLuteString:(int)str fret:(int)fret;
- (void)setLuteString:(int *)row fret:(int *)col from:(int)keyNum;
- (int)getLuteString:(int)openString;
- (int)getTieType;
- (int)getSlurType;
- (id)getBackgroundScore;
- (float)getRelDurOfArtic:(int)rCode;
- (int)getVelocityOfArtic:(int)rCode;
- (IBAction)clearMeterForm:(id)sender;
- (void)doMuteNotes:(int)onOff;
- (void)fermAddWith:(int)type;
- (void)symbolAddWith:(int)type;
- (void)getFirstImage;
- (IBAction)findNextImage:(id)sender;
- (IBAction)loadImageData:(id)theImage;
- (IBAction)addCurrentArticulation:(id)sender;
- (NSMenu *)scoreMenu;
- (void)setupControlView;
- (void)setArticulationTo:(int)articType;
- (IBAction)processControlMenu:(id)sender;
- (IBAction)clearPlaybackOptions:(id)sender;
- (void)setNoteheadTo:(int)type;
- (IBAction)removeControlPane:(id)sender;
- (void)setBarlineWith:(int)type;
- (void)addBraceWith:(int)type;
- (void)doGlissWith:(int)type;
- (void)doEnharmonicWith:(int)type;
- (void)doChangeDotWith:(int)which;
- (IBAction)clearTheStaffLabels:(id)sender;
- (IBAction)clearAllStaffLabels:(id)sender;
- (IBAction)changeStaffSize:(id)sender;
- (id)staffSizeSizeOutlet;
- (void)showLoadingText:(NSString *)text;
- (void)changeNoteButtonsTo:(int)newNote;
- (void)changeTupletTo:(int)newTuplet :(BOOL)state;
- (IBAction)updateTuplet:(id)sender;
- (void)updateTempo:(float)newTempo;

- (int)accidentalRule;
- (void)applyAccRule:(int)whichRule;
- (BOOL)shouldUseShiftForButtons;
- (IBAction)changeArticHeight:(id)sender;
- (IBAction)removeSelectedRests:(id)sender;
- (IBAction)setImageColour:(id)sender;
- (IBAction)restoreImageColour:(id)sender;

- (IBAction)loadPercussion:(id)sender;
- (IBAction)savePercussion:(id)sender;
- (IBAction)setPercussion:(id)sender;
- (IBAction)clearPercussionMap:(id)sender;
- (void)transferPercussionMapFrom:(PercussionMap *)map;

- (BOOL)gdShouldUseCR;
- (IBAction)showImageLibrary:(id)sender;
- (id)imageLibPanel;
- (id)imageLibraryController;
- (void)externalChangeTempoTo:(float)newTempo;
- (void)externalPause:(BOOL)yesOrNo;
- (void)loadMidiSetupPanel;
- (id)alignmentOutlet;

- (BOOL)dlsOn;
- (BOOL)auOn;

- (IBAction)showAudioUnits:(id)sender;
- (IBAction)showMidiPorts:(id)sender;
- (IBAction)alterNoteDuration:(id)sender;
- (IBAction)toggleTick:(id)sender;
- (int)currentMeasureNumberType;
- (IBAction)convertToGraphicNote:(id)sender;
- (IBAction)convertFromGraphicNote:(id)sender;
- (IBAction)straightenTuplets:(id)sender;

- (void)enableTextDuringPlayback;
- (void)disableTextAfterPlayback;
- (IBAction)toggleImageLibrary:(id)sender;
- (IBAction)showHelp:(id)sender;
- (void)calcControlViews;

- (IBAction)reloadPorts:(id)sender;
- (IBAction)mapMidiPorts:(id)sender;
- (IBAction)chooseMidiMap:(id)sender;
- (int)getBankAtIndex:(int)index;
- (int)getPortsAt:(int)index;
- (int)getEnabledPortsAt:(int)index;
- (void)setPortsAt:(int)index with:(int)value;
- (IBAction)finalizeMidiMap:(id)sender;
- (void)loadMidiMaps;
- (IBAction)cancelMidiMap:(id)sender;

- (IBAction)showExtendedNotePanel:(id)sender;
- (id)extendedNoteController;
- (void)setupGlobalColors;
- (IBAction)showTransportPanel:(id)sender;
- (id) transportCounter;
- (id) transportBeatCounter;
- (void)changeTempoFromTransport:(float)newTempo;
- (BOOL)shouldTransportScroll:(float)deltaY;

- (IBAction)deleteThisPage:(id)sender;

- (IBAction)pausePlayback:(id)sender;
- (IBAction)resetTempo:(id)sender;
- (IBAction)tempoJumpUp:(id)sender;
- (IBAction)tempoJumpDown:(id)sender;

- (void)setReverbType:(int)rType;
- (void)setReverbMix:(float)rMix;
- (int)getReverbType;
- (int)getReverbMix;

- (IBAction)convertRestsToNotes:(id)sender;
- (int)defaultSoundType;
- (IBAction)toggleTextAnnotation:(id)sender;
- (IBAction)clearSmartSlurs:(id)sender;
- (IBAction)buildCresc:(id)sender;
- (IBAction)buildDecresc:(id)sender;
- (id)showRulerButton;
- (void)performAutoSaveWith:(ScoreView *)theScore;
- (BOOL)isAutoSaveEnabled;
- (IBAction)restoreAutoSavedFiles:(id)sender;
- (IBAction)musicImagesPreset:(id)sender;
- (IBAction)scoreStructurePreset:(id)sender;
- (NSMatrix *)musicPresets;
- (NSMatrix *)scorePresets;
- (IBAction)flipSlurDirection:(id)sender;
- (IBAction)showNetworkPortPanel:(id)sender;
- (IBAction)networkPortOnOff:(id)sender;
- (NSMatrix *)networkPanelPortsOutlet;
- (void)storeNetworkSettings;
- (NSMatrix *)networkFlashOutlet;
- (IBAction)showNetworkActivity:(id)sender;
- (IBAction)setLatency:(id)sender;
- (IBAction)setFollowMethod:(id)sender;
- (TempoView *)tempoView;
- (NSButton *)monitorOutlet;
- (NSMatrix *)followMethodOutlet;
- (BOOL)CPUOptimized;
- (NSMatrix *)midiPortMatrix;
- (IBAction)showImageInfoPanel:(id)sender;
- (IBAction)allNotesOff:(id)sender;
- (BOOL)shouldSendBeatData;
- (NSButton *)sendBeatDataOutlet;
- (IBAction)pasteAndSelect:(id)sender;
- (IBAction)clearAllFeatheredBeams:(id)sender;
- (IBAction)createFeatheredBeams:(id)sender;
- (id)latencyOutlet;
- (id)latencySlider;
- (IBAction)setMinTrackingTime:(id)sender;
- (id)minTrackingTimeOutlet;
- (IBAction)addRemoveBeginRepeat:(id)sender;
- (NSData *)pictDataForImage:(NSData *)imageData;
- (void)addOrChangeBraceWith:(int)type;
- (IBAction)selectNextImage:(id)sender;
- (void)clearWalkList;
- (IBAction)hideShowRests:(id)sender;
- (ScoreView *)scoreOrBackgroundScore;
- (void)turnPlayFromOn;
- (IBAction)importNoteWriter:(id)sender;
- (NoteWriterConverter *)noteWriterConverter;
- (IBAction)createNWDocument:(id)sender;
- (void)buildNWDocument:(float)width :(float)height :(int)numPages;
- (void)showNoteWriterPanel:(id)sender;
- (NSPanel *)noteWriterPanel;
- (IBAction)doNWAccidental:(id)sender;
- (IBAction)doNWAccPos:(id)sender;
- (IBAction)doNWMenu:(id)sender;
- (void)addNWLedgers;
- (void)removeNWLedgers;
- (void)nextNWStaff;
- (void)previousNWStaff;
- (void)findClosestNWStaff;
- (int)whichMessageProtocol;
- (AntescofoConverter *)antescofoConverter;
- (IBAction)saveAsAntescofoFile:(id)sender;
- (IBAction)generateAntescofoMessage:(id)image;
- (OMConverter *)omConverter;
- (XMLConverter *)xmlConverter;

- (IBAction)showBreakPointPanel:(id)sender;
- (id)nextBPF:(id)oldBPF;
- (IBAction)changeGlissLineType:(id)sender;
- (IBAction)nextAntescofo:(id)sender;
- (IBAction)clearAntescofo:(id)sender;
- (IBAction)saveAntescofo:(id)sender;
- (IBAction)showAntescofoPanel:(id)sender;
- (id)getNextAnte:(id)oldAnte;
- (IBAction)setEighthToneAccidental:(id)sender;
- (void)buildScoreUsing:(ScoreBuilder *)sb;
- (IBAction)showTupletPanel:(id)sender;
- (IBAction)saveAsOMFile:(id)sender;
- (IBAction)toggleMeasureNumber:(id)sender;
- (float)widthOfString:(NSFont *)font :(NSString *)string;
- (AudioSystem *)audioSystem;
- (DLSController *)dlsController;
- (BOOL)canWriteToPath:(NSString *)thePath;
- (int)whichDLSPlayer;
- (IBAction)insertBlankSystemAfter:(id)sender;
- (IBAction)insertBlankPage:(id)sender;
- (IBAction)doBlankPage:(id)sender;
- (IBAction)cancelBlankPage:(id)sender;
- (IBAction)blankUpdateSystems:(id)sender;
- (IBAction)blankUpdateMeasures:(id)sender;
- (void)buildPageArray;
- (void)reinstatePagesFromArray:(int)firstPage :(int)newSystems;
- (void)reinstateBeforePagesFromArray:(int)firstPage :(int)newSystems;
- (IBAction)insertBlankSystemBefore:(id)sender;
- (void)insertBlankPageWith:(int)numSystems :(int)numMeasures :(int)where;
- (void)addMetronomeFrom:(int)sNum :(int)eNum with:(float)delay :(perfList *)perfArray inVoice:(int)pVoice;
- (IBAction)halveRhythm:(id)sender;
- (IBAction)doubleRhythm:(id)sender;
- (IBAction)halveAllTimeSigs:(id)sender;
- (IBAction)doubleAllTimeSigs:(id)sender;
- (void)buildTimeSigOn:(int)firstM;
- (IBAction)showCustomKeySigPanel:(id)sender;
- (NSString *)recordPath;
- (IBAction)recordToDisk:(id)sender;
- (IBAction)recordToDiskFromCursor:(id)sender;
- (IBAction)changeAudioFileType:(id)sender;
- (IBAction)sendBPFsToMax:(id)sender;
- (IBAction)togglePlayBPF:(id)sender;

- (void)loadAntescofoPreferences;
- (int)asVerbose;
- (BOOL)asIncludeHeader;
- (int)asExtractFrom;
- (int)asWhichStaff;
- (int)asTopStaves;
- (BOOL)asUseRationals;
- (BOOL)asIncludeTempo;
- (BOOL)asShouldIncludeBPF;
- (float)asBPFBeatResolution;
- (IBAction)showNoteRatio:(id)sender;
- (float)getPrintScale;
- (GFWDController *)gfwdController;
- (IBAction)showGFWDEditor:(id)sender;
- (IBAction)resetTuplet:(id)sender;
- (IBAction)resetNestedTuplet:(id)sender;
- (NSView *)attachedView;
- (int)measureNumberFormat;
- (IBAction)showDurationBar:(id)sender;
- (IBAction)formNestedTuplet:(id)sender;
- (void)updateNestedTuplet;
- (GFWDNoteController *)gfwdNoteController;
- (IBAction)showGFWDNoteEditor:(id)sender;
- (BOOL)lockGFWDBeats;
- (IBAction)setEventJumps:(id)sender;
- (IBAction)setEventErrors:(id)sender;
- (id)eventJumpsOutlet;
- (id)eventErrorsOutlet;
- (IBAction)addTextOval:(id)sender;
- (BOOL)imageSizeIsLocked;
- (IBAction)createTremoloBeam:(id)sender;
- (IBAction)clearTremoloBeam:(id)sender;
- (IBAction)showCustomStaffPanel:(id)sender;
- (IBAction)createArtificalHarmonic:(id)sender;
- (IBAction)removeArtificalHarmonic:(id)sender;
- (IBAction)expandMeasureRests:(id)sender;
- (IBAction)toggleNotehead:(id)sender;
- (IBAction)switchMeasureNumberFormat:(id)sender;
- (IBAction)toggleNienteCresc:(id)sender;
- (IBAction)buildLine:(id)sender;
- (IBAction)buildTrill:(id)sender;
- (IBAction)buildOctava:(id)sender;
- (IBAction)buildOctavaBasso:(id)sender;
- (void)forcePlayButtonsOff;
- (IBAction)forceTrillAccidental:(id)sender;
- (IBAction)showIrrationalPanel:(id)sender;
- (IBAction)doIrrationalTimeSignature:(id)sender;
- (IBAction)buildXML:(id)sender;
- (IBAction)showAntescofoTransportPanel:(id)sender;
- (void)remoteAntescofoSave:(NSString *)path;
- (NSString *)getScoreFilePath;
- (void)saveAntescofoFirst;
- (void)linkAntescofo;
- (IBAction)setInputProtocol:(id)sender;
- (NSMatrix *)networkInputProtocolOutlet;
- (IBAction)showSpatialPanel:(id)sender;
- (IBAction)spatialPasteData:(id)sender;
- (IBAction)extendBeam:(id)sender;
- (IBAction)clearExtendBeam:(id)sender;
- (IBAction)addCautionaryKSDoc:(id)sender;
- (IBAction)doCautionaryTS:(id)sender;
- (IBAction)doCautionaryKS:(id)sender;
- (void)enableTSScore:(BOOL)yesOrNo;
- (void)enableTSSystem:(BOOL)yesOrNo;
- (void)enableKSScore:(BOOL)yesOrNo;
- (void)enableKSSystem:(BOOL)yesOrNo;
- (IBAction)loadScoreData:(id)sender;
- (IBAction)saveScoreData:(id)sender;
- (IBAction)setBeamFlag:(id)sender;
- (IBAction)clearBeamFlag:(id)sender;
- (void)setBeamFlagWith:(int)direction;
- (IBAction)addGraphicalBarlines:(id)sender;
- (IBAction)extendBothFlags:(id)sender;
- (IBAction)saveXMLFile:(id)sender;
- (IBAction)offsetTremEndNote:(id)sender;
- (IBAction)offsetTremStartNote:(id)sender;
- (void)reloadAllInstrumentTables;
- (void)updateDLSAndAUTracks;
- (IBAction)closeMidiSetup:(id)sender;
- (IBAction)showPercussionMapPanel:(id)sender;
- (SpatialTimeView *)spatialTimeView;
- (void)collapseInspectors:(BOOL)yesOrNo;
- (BOOL)shouldPlayConTimbre;
- (IBAction)setSendBeatData:(id)sender;
- (IBAction)setNetworkOutput:(id)sender;
- (IBAction)exportForIPad:(id)sender;
- (IBAction)importFromIPad:(id)sender;

- (void)setupPrintCanvasWith:(ScoreView *)score;
- (void)clearPrintCanvas;
- (BOOL)importFromIPad;
- (NSSize)sizeOfString:(NSFont *)font :(NSString *)string;
- (float)defaultLineHeightForFont:(NSFont *)font;

- (BOOL)readNAPFile:(NSString *)path;

- (NSFont *)findClosestFont:(NSString *)fontName size:(float)pSize;

- (IBAction)showCustomNoteheadPanel:(id)sender;


- (IBAction)deleteAllPages:(id)sender;


+ (void)restoreWindowWithIdentifier:(NSString *)identifier state:(NSCoder *)state completionHandler:(void (^)(NSWindow *, NSError *))completionHandler;

- (void)addRestorePath:(NSDictionary *)data;

- (void)generateCustomIcon:(ScoreView *)whichScore :(NSString *)path :(int)whichFile;


- (IBAction)sendSelectedNotes:(id)sender;

- (IBAction)buildApreggio:(id)sender;
- (void)saveNoteAbilityIPad:(ScoreView *)whichScore;
- (void)timedSplash;
/*******************************/
- (IBAction)transferToStaffAbove:(id)sender;
- (IBAction)transferToStaffBelow:(id)sender;
- (IBAction)doZoom:(id)sender;

- (void)updateTempoFromScore:(float)tValue :(int)tempoTag;
- (IBAction)miniNoteSelected:(id)sender;
- (void)buildTempoPopup;

- (IBAction)showVelocityPanel:(id)sender;
- (void)playSelectionFromVelocityEditor:(ScoreView *)score :(NSMutableArray *)playList;
- (void)stopPlayingFromVelocityEditor;
- (void)checkVelocityEditor:(ScoreView *)byeScore;
- (void)clearEditRect;
- (int)getNewVelocityFrom:(int)whichArt;

- (IBAction)closeFreeGraphic:(id)sender;
- (IBAction)toggleFreeGraphicFill:(id)sender;
- (IBAction)showAntescofoMonitor:(id)sender;
- (AntescofoView *)antescofoView;
- (IBAction)doConTimbreMenu:(id)sender;
- (void)addCTID:(int)tag;
/********************/
/********************/
/********************/
/********************/
- (IBAction)createPedal:(id)sender;
- (IBAction)changePedalType:(id)sender;
- (IBAction)removePedalMarkers:(id)sender;
- (IBAction)straightenCresc:(id)sender;


- (IBAction)toggleFreeGraphicStartArrow:(id)sender;
- (IBAction)toggleFreeGraphicEndArrow:(id)sender;

- (IBAction)showPedalControlPanel:(id)sender;
- (IBAction)setPedalOffVelocities:(id)sender;
- (IBAction)zeroPedalOffVelocities:(id)sender;


- (IBAction)savePerformancePreferences:(id)sender;
- (IBAction)closePerformancePreferences:(id)sender;
- (int)dynamicValue:(int)rCode;
- (BOOL)playsDynamics;
- (BOOL)shouldPerformTrill;
- (BOOL)shouldPerformTremolo;
- (BOOL)shouldPerformTremoloBeam;
- (BOOL)shouldPerformGlissando;
- (NSButton *)interpretDynamicsOutlet;
- (NSButton *)performTrillsOutlet;
- (NSButton *)performTremoloOutlet;
- (NSButton *)performTremoloBeamOutlet;
- (NSButton *)performGlissandoOutlet;
- (NSMatrix *)volumeMatrix;

- (IBAction)setDurationOfGraphicNotes1:(id)sender;
- (IBAction)setDurationOfGraphicNotes2:(id)sender;
- (IBAction)setDurationOfGraphicNotes3:(id)sender;
- (IBAction)setDurationOfGraphicNotes4:(id)sender;
- (id)findNextNoteOrRestAfter:image with:(NSMutableArray *)eList;


- (IBAction)showErrorPanel:(id)sender;
- (IBAction)checkErrors:(NSButton *)sender;
- (IBAction)saveErrorLog:(NSButton *)sender;


// CYPHER STUFF
- (IBAction)showCypherPanel:(id)sender;
- (CypherView *)cypherView;
- (NSPanel *)cypherPanel;
- (void)passToCypherView:(int)mNum :(float) bPos;

- (IBAction)newQuickDocument:(id)sender;
- (NSWindow *)quickScorePanel;
- (QuickScoreController *)quickScoreController;

- (void)createNewScoreUsing:(QuickScoreController *)qsc;
- (int)convertStaff:(int)fromStaffType;
- (PrintCanvas *)printCanvas;

- (ScoreView *)findScoreWithName:(NSString *)name :(int)numStaves;
- (IBAction)sendToOM:(id)sender;
- (void)sendOMFromScore:(ScoreView *)score;
- (NSString *)chooseOMDirectory:(NSString *)omPath;
- (ScoreView *)createDocumentAndSave:(NSString *)path :(int)numStaves;

- (IBAction)showAncientChinesePanel:(id)sender;
- (AncientView *)ancientView;
- (NSPanel *)ancientChinesePanel;
- (id) pitchBendRangeOutlet;
- (id) allowPitchBendOutlet;
- (IBAction)doQuarterSharpNatural:(id)sender;
- (void)setAllDLSPatches:(int)slider;
- (BOOL)shouldAlignDynamics;
- (int)dynamicSteps;
- (Drawer *) drawer;
- (MidiRecorderPanel *)midiRecorder;
- (BOOL)shouldMoveToGraphicNotes;
- (void)doFinalClose:(id)byeScore;

// version 3.212
- (IBAction)doTuning:(id)sender;
- (IBAction)setTuning:(id)sender;
- (IBAction)clearTuning:(id)sender;
- (IBAction)loadNextTuning:(id)sender;
- (IBAction)showPartCleanup:(id)sender;
- (IBAction)removeOtherVoices:(id)sender;
- (IBAction)removeVoice2:(id)sender;
- (IBAction)removeVoice3:(id)sender;
- (IBAction)convertToVoice1:(id)sender;

@end


