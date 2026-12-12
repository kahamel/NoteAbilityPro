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
#import "SetupController.h"
#import "PrintView.h"
#import "QuickScoreController.h"
#import "InstrumentData.h"
#import "InstrumentController.h"
#import "MiniPageView2.h"



#define TEMPLATE_VERSION_2 'TMP2'
#define TEMPLATE_VERSION_3 'TMP3'
#define TEMPLATE_VERSION_4 'TMP4'
#define TEMPLATE_VERSION_5 'TMP5'
#define TEMPLATE_VERSION_6 'TMP6'
#define TEMPLATE_VERSION_7 'TMP7'
#define TEMPLATE_VERSION_8 'TMP8'

#define DEFAULT_PRINTSIZE 86
#define DEFAULT_PRINTSLIDER 43
#define FIRST_EXTENDED_CLEF 8
#define CUSTOMSIZE 24

extern NSData *outStream;
extern int measurementUnit;
static int barlineArray[NUM_BL_TYPES] = {SYSTEM_BARLINE,STAFF_BARLINE,
    VOCALPIANO_BARLINE,NO_BARLINE,DOTTED_BARLINE,CUSTOM_BARLINE};
static int braceArray[NUM_BRACE_TYPES] = {PIANO_BRACE,STRAIGHT_BRACE,
    VOCALPIANO_BRACE,BL_BRACE,NO_BRACE,CUSTOM_BRACE};

static int braceType[NEW_MAX_BRACES] = {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,
    1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,
    1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1};
static int barlineType[NEW_MAX_BRACES] = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
static int braceData[NEW_MAX_BRACEDATA] =
{0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
static int barlineData[NEW_MAX_BARLINEDATA] =
{0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};

extern int paperWidthArray[];
extern int paperHeightArray[];

/*************************/
/*************************/
static staffLabel *firstLabels[NEW_MAX_STAVES];
static staffLabel *secondLabels[NEW_MAX_STAVES];
static staffLabel *thirdLabels[NEW_MAX_STAVES];
static staffLabel *fourthLabels[NEW_MAX_STAVES];

/*
 static NSArray *firstStrings;
 static NSArray *secondStrings;
 static NSArray *thirdStrings;
 static NSArray *fourthStrings;
 */
static staffLabel saveLabel = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
extern int defaultPaperSize;
static NSString *paperName = @"";
/*************************/
@implementation SetupController
/*************************/
- (id)init
{
	int i;
    if (!(self = [super init])) return nil;
    entireSystem = NO;
    eachStaff = NO;
    orientation = NSPaperOrientationPortrait;
    paperSelection = defaultPaperSize;  // this is a global
    paperSize.width = (float)paperWidthArray[paperSelection];
    paperSize.height = (float)paperHeightArray[paperSelection];
	extraClef = FIRST_EXTENDED_CLEF;
	firstStrings = [[NSMutableArray allocWithZone:nil] initWithCapacity:NEW_MAX_STAVES];
	secondStrings = [[NSMutableArray allocWithZone:nil] initWithCapacity:NEW_MAX_STAVES-1];
	thirdStrings = [[NSMutableArray allocWithZone:nil] initWithCapacity:NEW_MAX_STAVES];
	fourthStrings = [[NSMutableArray allocWithZone:nil] initWithCapacity:NEW_MAX_STAVES-1];
	for (i = 0; i < NEW_MAX_STAVES; ++i) {
		[firstStrings addObject:@""];
		[thirdStrings addObject:@""];
	}
	for (i = 0; i < NEW_MAX_STAVES -1 ; ++i) {
		[secondStrings addObject:@""];
		[fourthStrings addObject:@""];
	}
    
    return self;
}
/***************************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC SetupController\n");
#endif
    [firstStrings removeAllObjects];
	[secondStrings removeAllObjects];
    [thirdStrings removeAllObjects];
	[fourthStrings removeAllObjects];
}
/***************************************/

/*************************/
- (NSString *)paperName
{
    return [self paperNameUsing:paperSelection];
}
/*************************/
- (NSString *)paperNameUsing:(int)index
{
    switch(index) {
        case US_LETTER: paperName = @"Letter"; break;
        case US_LEGAL: paperName = @"Legal"; break;
        case TABLOID_PAPER: paperName = @"Ledger"; break;
        case LEDGER_PAPER: paperName = @"Ledger"; break;
        case EXECUTIVE_PAPER: paperName = @"Executive"; break;
        case UNIVERSAL_PAPER: paperName = @"Universal"; break;
        case A3_PAPER: paperName = @"A3"; break;
        case A4_PAPER: paperName = @"A4"; break;
        case A5_PAPER: paperName = @"A5"; break;
        case A6_PAPER: paperName = @"A6"; break;
        case B3_PAPER: paperName = @"B3"; break;
        case B4_PAPER: paperName = @"B4"; break;
        case B5_PAPER: paperName = @"B5"; break;
        case B6_PAPER: paperName = @"B6"; break;
        case C3_PAPER: paperName = @"C3"; break;
        case C4_PAPER: paperName = @"C4"; break;
        case C5_PAPER: paperName = @"C5"; break;
        case CMC_MUSIC: paperName = @"Other"; break;
        case CMC_MUSIC2: paperName = @"Other"; break;
        case PAPER96X44: paperName = @"Other"; break;
        default: paperName = @"Letter"; break;
    }
    return paperName;
}
/*************************/
- (void)setScrolls
{
    NSPoint p = {0.0, 1000.0};
    [[customScroll1Outlet documentView] scrollPoint:p];
    [[customScroll2Outlet documentView] scrollPoint:p];
    [[customScroll3Outlet documentView] scrollPoint:p];
    [paperOutlet selectItemAtIndex:paperSelection];
    [self updatePageSize];
    [miniPageViewOutlet passDimensions:self];
}
/*************************/
- (void)setMeasureUnitFrom:(int)oldUnit
{
    if (measurementUnit == NSInchUnit) {
        [inch1Outlet setStringValue:@"In."];
        [inch2Outlet setStringValue:@"In."];
        [inch3Outlet setStringValue:@"In."];
        [inch4Outlet setStringValue:@"In."];
        [inch5Outlet setStringValue:@"In."];
        [inch6Outlet setStringValue:@"In."];
        [inch7Outlet setStringValue:@"In."];
    }
    else if (measurementUnit == NSCentimeterUnit) {
        [inch1Outlet setStringValue:@"cm"];
        [inch2Outlet setStringValue:@"cm"];
        [inch3Outlet setStringValue:@"cm"];
        [inch4Outlet setStringValue:@"cm"];
        [inch5Outlet setStringValue:@"cm"];
        [inch6Outlet setStringValue:@"cm"];
		[inch7Outlet setStringValue:@"cm"];
    }
    else if (measurementUnit == NSPointUnit) {
        [inch1Outlet setStringValue:@"Point"];
        [inch2Outlet setStringValue:@"Point"];
        [inch3Outlet setStringValue:@"Point"];
        [inch4Outlet setStringValue:@"Point"];
        [inch5Outlet setStringValue:@"Point"];
        [inch6Outlet setStringValue:@"Point"];
        [inch7Outlet setStringValue:@"Point"];
    }
    else if (measurementUnit == NSPicaUnit) {
        [inch1Outlet setStringValue:@"Picas"];
        [inch2Outlet setStringValue:@"Picas"];
        [inch3Outlet setStringValue:@"Picas"];
        [inch4Outlet setStringValue:@"Picas"];
        [inch5Outlet setStringValue:@"Picas"];
        [inch6Outlet setStringValue:@"Picas"];
        [inch7Outlet setStringValue:@"Picas"];
    }
    [self resetMeasureValuesFrom:oldUnit];
    [miniPageViewOutlet setMeasureUnit];
}
/*************************/
- (void)resetMeasureValuesFrom:(int)oldUnit
{
    float mOld = (POINTS_PER_INCH / measureDiv[oldUnit]);
    float mMul = (POINTS_PER_INCH / measureDiv[measurementUnit]) / mOld;
    float value;
    if (measurementUnit > 0) {
        value = [[pageDataOutlet cellAtRow:0 column:0] floatValue];
        [[pageDataOutlet cellAtRow:0 column:0] setFloatValue:quarterRound(value * mMul)];
        value = [[pageDataOutlet cellAtRow:1 column:0] floatValue];
        [[pageDataOutlet cellAtRow:1 column:0] setFloatValue:quarterRound(value * mMul)];
        value = [[pageMarginOutlet cellAtRow:0 column:0] floatValue];
        [[pageMarginOutlet cellAtRow:0 column:0] setFloatValue:quarterRound(value * mMul)];
        value = [[pageMarginOutlet cellAtRow:1 column:0] floatValue];
        [[pageMarginOutlet cellAtRow:1 column:0] setFloatValue:quarterRound(value * mMul)];
        value = [[pageMarginOutlet cellAtRow:2 column:0] floatValue];
        [[pageMarginOutlet cellAtRow:2 column:0] setFloatValue:quarterRound(value * mMul)];
        value = [[pageMarginOutlet cellAtRow:3 column:0] floatValue];
        [[pageMarginOutlet cellAtRow:3 column:0] setFloatValue:quarterRound(value * mMul)];
    }
}

/*************************/
- (void)printSample:sender
{
    
}
/*************************/
- (void)done:sender
{
    [[controllerOutlet docSetup] orderOut:self];
    [[controllerOutlet customPanel] orderOut:self];
    [self readLabels];
    [controllerOutlet createDocument:self];
}
/*************************/
- (void)createNoteWriterDocument:(id)sender
{
    [[controllerOutlet docSetup] orderOut:self];
    [[controllerOutlet customPanel] orderOut:self];
    [self readLabels];
	[controllerOutlet createNWDocument:self];
}
/*************************/
- (void)setFeaturesFromNW:(float)w :(float)h :(int)n
{
    float mDiv = measureDiv[measurementUnit];
	[numPagesOutlet setIntValue:n];
    [[pageDataOutlet cellAtRow:0 column:0] setFloatValue:quarterRound(w/mDiv)];
    [[pageDataOutlet cellAtRow:1 column:0] setFloatValue:quarterRound(h/mDiv)];
    [printSlider setIntValue:50];
    [printDisplayOutlet setIntValue:100];
    [printViewOutlet setPtSizeFloat:(float)24.0 * (DEFAULT_PRINTSIZE/100.0)];
    paperSelection = defaultPaperSize;
    [paperOutlet selectItemAtIndex:paperSelection];
    orientation = NSPaperOrientationPortrait;
    [portraitButton setState:YES];
    [landscapeButton setState:NO];
}
/*************************/
- (void)cancel:(id)sender
{
    [[controllerOutlet docSetup] orderOut:self];
    [[controllerOutlet customPanel] orderOut:self];
#ifdef NA_VERSION_2
    [controllerOutlet showControlPanel:self];
    [controllerOutlet showInspectorPanel:self];
#endif
}
/*************************/
- (void)saveTemplate:sender
{
    [controllerOutlet saveTheTemplate:self];
}
/*************************/
- (void)loadTemplate:sender;
{
    [controllerOutlet openTheTemplate:self];
    [self transferCustomData];
	[miniPageViewOutlet display];
}
/*************************/
- (void)buildSetupFrom:(QuickScoreController *)qsc
{
	[self clearStaffLabels];
    
	MiniPageView2 *miniPage = [qsc miniPageView];
    float mDiv = measureDiv[measurementUnit];
    [numPagesOutlet setIntValue:1];
	paperSelection = [qsc paperSelection];
	orientation = [qsc paperOrientation];
	int printReduction = [qsc printReduction];
	float tMargin = [miniPage tMargin];
	float bMargin = [miniPage bMargin];
	float lMargin = [miniPage lMargin];
	float rMargin = [miniPage rMargin];
	[[pageMarginOutlet cellAtRow:0 column:0] setFloatValue:tMargin/mDiv];
    [[pageMarginOutlet cellAtRow:1 column:0] setFloatValue:bMargin/mDiv];
    [[pageMarginOutlet cellAtRow:2 column:0] setFloatValue:lMargin/mDiv];
    [[pageMarginOutlet cellAtRow:3 column:0] setFloatValue:rMargin/mDiv];
	[spatialScoreOutlet setState:NO];
	[paperOutlet selectItemAtIndex:paperSelection];
    [printDisplayOutlet setIntValue:printReduction];
    [printSlider setIntValue:printReduction / 2];
    if (orientation == NSPaperOrientationPortrait) {
        [portraitButton setState:YES];
        [landscapeButton setState:NO];
    }
    else {
        [portraitButton setState:NO];
        [landscapeButton setState:YES];
    }
    [self updatePageSize];
    [printViewOutlet setPtSizeFloat:((float)printReduction) * 24.0 / 100.0];
    [printViewOutlet display];
	
	
	[self setCurrentBarline:CUSTOM_BARLINE];
	[self setCurrentBrace:CUSTOM_BRACE];
	[self setCurrentTime:[miniPage numerator] :[miniPage denominator]];
	[self setCurrentKeySignature:[miniPage keySig]];
	[keySigViewOutlet display];
	[timeSigViewOutlet display];
    
	[self setSystemsPerPage:[miniPage sPerPage]];
	[self setSystemDistance:[miniPage distSystem]];
	[self setMeasuresPerSystem:[miniPage mPerSystem]];
	[self setStaffDistance:[miniPage distStaff]];
	[self setStavesPerSystem:[miniPage sPerSystem]];
    
	int i;
	for (i = 0; i < NEW_MAX_BARLINEDATA; ++i) {
		barlineData[i] = [miniPage barlineDataAt:i];
		braceData[i] = [miniPage braceDataAt:i];
	}
	for (i = 0; i < NEW_MAX_BARLINES; ++i) {
		barlineType[i] = [miniPage barlineTypeAt:i];
		braceType[i] = [miniPage braceTypeAt:i];
	}
	InstrumentData *instr;
	InstrumentController *ic;
	BOOL isTransposed = [qsc isTransposed];
	
	NSEnumerator *enum1 = [[qsc ensemble] objectEnumerator];
	int staffCounter = 0;
	int clefType = 0;
	while ((ic = [enum1 nextObject])) {
		instr = [ic data];
		int numStaves = [instr numStaves];
		if (numStaves > 0) {
			clefType = [instr firstClef:isTransposed];
			[miniPageViewOutlet transferRealClef:clefType at:staffCounter];
			if (numStaves == 1) {
				if ([[instr label] length] > 0) {
					[self setIndentFirstSystem:YES];
					[self transferMainLabel:staffCounter :[instr label]];
				}
				if ([[instr abbreviation] length] > 0) {
					[self transferThirdLabel:staffCounter :[instr abbreviation]];
					[self setUseAbbreviatedStaffLabels:YES];
				}
			}
		}
		if (numStaves > 1) {
			clefType = [instr secondClef:isTransposed];
			[miniPageViewOutlet transferRealClef:clefType at:staffCounter + 1];
			if (numStaves == 2) {
				if ([[instr label] length] > 0) {
					[self setIndentFirstSystem:YES];
					[self transferSecondaryLabel:staffCounter :[instr label]];
				}
				if ([[instr abbreviation] length] > 0) {
					[self transferFourthLabel:staffCounter :[instr abbreviation]];
					[self setUseAbbreviatedStaffLabels:YES];
                }
			}
		}
		if (numStaves > 2) {
			clefType = [instr thirdClef:isTransposed];
			[miniPageViewOutlet transferRealClef:clefType at:staffCounter + 2];
			if (numStaves == 3) {
				if ([[instr label] length] > 0) {
					[self setIndentFirstSystem:YES];
					[self transferMainLabel:staffCounter + 1 :[instr label]];
				}
				if ([[instr abbreviation] length] > 0) {
					[self transferThirdLabel:staffCounter + 1 :[instr abbreviation]];
					[self setUseAbbreviatedStaffLabels:YES];
				}
			}
            
		}
		staffCounter += numStaves;
	}
	for (i = 0; i < NEW_MAX_STAFF_SPACING; ++i) {
		[[customStaffSpacingMatrix cellAtRow:i column:0] setFloatValue: [miniPage distStaff]];
	}
	[systemDividers setState:[qsc addSystemDivider]];
    
    [miniPageViewOutlet passDimensions:self];
	[miniPageViewOutlet drawMiniPage:self];
    
	[self readLabels];
    [controllerOutlet createDocument:self];
    
}


- (void)copySetupFrom:(id)score
{
    register int i;
    int cType;
	NSMutableArray *whichArray;
    setupBlock *sBlock;
    customBlock *cusBlock;
	customBlockExtra *cusBlockExtra;
	CustomSpacing *spacing;
    float mDiv = measureDiv[measurementUnit];
    sBlock = [score getSetupData];
    cusBlock = [score getCustomData];
    cusBlockExtra = [score getCustomExtraData];
	spacing = [score getCustomSpacing];
	
    [numPagesOutlet setIntValue:(*sBlock).pages];
    [[pageDataOutlet cellAtRow:0 column:0] setFloatValue:quarterRound((*sBlock).pageWidth/mDiv)];
    [[pageDataOutlet cellAtRow:1 column:0] setFloatValue:quarterRound((*sBlock).pageHeight/mDiv)];
    [[pageMarginOutlet cellAtRow:0 column:0] setFloatValue:quarterRound([[pageDataOutlet cellAtRow:1 column:0] floatValue] -
                                                                        (*sBlock).tMargin/mDiv)];
    [[pageMarginOutlet cellAtRow:1 column:0] setFloatValue:quarterRound((*sBlock).bMargin/mDiv)];
    [[pageMarginOutlet cellAtRow:2 column:0] setFloatValue:quarterRound((*sBlock).lMargin/mDiv)];
    [[pageMarginOutlet cellAtRow:3 column:0] setFloatValue:quarterRound([[pageDataOutlet cellAtRow:0 column:0] floatValue] -
                                                                        (*sBlock).rMargin/mDiv)];
    [printViewOutlet setPtSizeFloat:24.0];
    
	[spatialScoreOutlet setState:[score spatialScore]];
	
	
    [mPSScrollOutlet setIntValue:(*sBlock).measuresPerSystem];
    [sPSScrollOutlet setIntValue:(*sBlock).stavesPerSystem];
    [sPPScrollOutlet setIntValue:(*sBlock).systemsPerPage];
	int num = (*sBlock).numBeats;
	if (num == NEW_CUT_CODE) num = CUT_CODE;
	else if (num == NEW_COMMON_CODE) num = COMMON_CODE;
    [numeratorOutlet setIntValue:num];
    [denominatorOutlet setIntValue:[self convertBeatType:(*sBlock).typeBeats]];
    [keySigScrollOutlet setIntValue:[[(*sBlock).keySigTypes objectAtIndex:0] kType]];
    [keySigViewOutlet setKeyTo:[keySigScrollOutlet intValue]];
    [barlinesOutlet selectCellAtRow:(*sBlock).barlineType column:0];
    [bracesOutlet selectCellAtRow:(*sBlock).braceType column:0];
    for ( i = 0; i < [(*sBlock).clefTypes count]; i++) {
        cType = [[(*sBlock).clefTypes objectAtIndex:i] cType];
        [self stuffClef:cType in:i];
    }
    [self transferAllClefs];
    [eachStaffOutlet setIntValue:(*cusBlock).eachStaff];
    [entireSystemOutlet setIntValue:(*cusBlock).entireSystem];
    for (i = 0; i < NEW_MAX_BRACES; i++) {
        braceType[i] = (*cusBlock).braceType[i];
        barlineType[i] = (*cusBlock).barlineType[i];
        [self setBraceButton:braceType[i] in:i];
        [self setBarlineButton:barlineType[i] in:i];
        [[braceDataOutlet cellAtRow:i column:0] setIntValue:(*cusBlock).braceData[i * 2]];
        [[braceDataOutlet cellAtRow:i column:1] setIntValue:(*cusBlock).braceData[i * 2 + 1]];
        [[barlineDataOutlet cellAtRow:i column:0] setIntValue:(*cusBlock).barlineData[i * 2]];
        [[barlineDataOutlet cellAtRow:i column:1] setIntValue:(*cusBlock).barlineData[i * 2 + 1]];
    }
    for (i = 0; i < NEW_MAX_BRACEDATA; i++) {
        braceData[i] = (*cusBlock).braceData[i];
        barlineData[i] = (*cusBlock).barlineData[i];
    }
	whichArray = [score mainStrings];
    for (i = 0; i < NEW_MAX_STAVES; i++) {
		if ([whichArray count] > i) [[firstLabelsOutlet cellAtRow:i column:0] setStringValue:[whichArray objectAtIndex:i]];
		else [[firstLabelsOutlet cellAtRow:i column:0] setStringValue:@""];
        //        [[firstLabelsOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithCString:(char *)
        //            (*cusBlock).firstLabels[i]]];
    }
	whichArray = [score secondStrings];
    for (i = 0; i < NEW_MAX_STAVES-1; i++) {
		if ([whichArray count] > i) [[secondLabelsOutlet cellAtRow:i column:0] setStringValue:[whichArray objectAtIndex:i]];
		else [[secondLabelsOutlet cellAtRow:i column:0] setStringValue:@""];
        //        [[secondLabelsOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithCString:(char *)
        //            (*cusBlock).secondLabels[i]]];
    }
	whichArray = [score mainAbbrevStrings];
    for (i = 0; i < NEW_MAX_STAVES; i++) {
		if ([whichArray count] > i) [[thirdLabelsOutlet cellAtRow:i column:0] setStringValue:[whichArray objectAtIndex:i]];
		else [[thirdLabelsOutlet cellAtRow:i column:0] setStringValue:@""];
        //        [[thirdLabelsOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithCString:(char *)
        //            (*cusBlockExtra).thirdLabels[i]]];
    }
	whichArray = [score secondAbbrevStrings];
    for (i = 0; i < NEW_MAX_STAVES-1; i++) {
		if ([whichArray count] > i) [[fourthLabelsOutlet cellAtRow:i column:0] setStringValue:[whichArray objectAtIndex:i]];
		else [[fourthLabelsOutlet cellAtRow:i column:0] setStringValue:@""];
        //        [[fourthLabelsOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithCString:(char *)
        //           (*cusBlockExtra).fourthLabels[i]]];
    }
	[useAbbreviatedStaffLabelsOutlet setState:(*cusBlockExtra).useAbbreviatedLabels];
	[indentFirstSystemOutlet setState:(*cusBlockExtra).indentFirstSystem];
    
    [self readLabels];
    [systemDividers setState:[score hasSystemDividers]];
    [[miniPageViewOutlet sPPFormOutlet] setIntValue:[sPPScrollOutlet intValue]];
    [[miniPageViewOutlet sPSFormOutlet] setIntValue:[sPSScrollOutlet intValue]];
    [[miniPageViewOutlet mPSFormOutlet] setIntValue:[mPSScrollOutlet intValue]];
    [self setSizeAndOrientationWith:[score printInfo]];
    [timeSigViewOutlet drawTS:self];
    [keySigViewOutlet display];
    [printViewOutlet setPtSizeFloat:([printDisplayOutlet floatValue] * 24.0 / 100.0)];
    [printViewOutlet display];
    [[miniPageViewOutlet distStavesOutlet] setFloatValue:((*sBlock).staffSpacing / 6.0)];
    
    [[miniPageViewOutlet distSystemOutlet] setFloatValue:((*sBlock).systemSpacing / 6.0)];
	
	for (i = 0; i < NEW_MAX_STAFF_SPACING; ++i) {
		[[customStaffSpacingMatrix cellAtRow:i column:0] setFloatValue: ((*spacing)[i]) / 6.0];
	}
    [miniPageViewOutlet passDimensions:self];
	
    [miniPageViewOutlet drawMiniPage:self];
    
	
}
/*************************/
- (int)convertBeatType:(int)denom
{
    switch (denom) {
        case 1 : return 0;
        case 2 : return 1;
        case 4 : return 2;
        case 8 : return 3;
        case 16: return 4;
        case 32: return 5;
    }
    return 2;
}
- (void)setBarlineButton:(int)item in:(int)pos
{
    switch (pos) {
        case 0: 	[barline1Outlet selectCellAtRow:0 column:item]; break;
        case 1: 	[barline2Outlet selectCellAtRow:0 column:item]; break;
        case 2: 	[barline3Outlet selectCellAtRow:0 column:item]; break;
        case 3: 	[barline4Outlet selectCellAtRow:0 column:item]; break;
        case 4: 	[barline5Outlet selectCellAtRow:0 column:item]; break;
        case 5: 	[barline6Outlet selectCellAtRow:0 column:item]; break;
        case 6: 	[barline7Outlet selectCellAtRow:0 column:item]; break;
        case 7: 	[barline8Outlet selectCellAtRow:0 column:item]; break;
        case 8: 	[barline9Outlet selectCellAtRow:0 column:item]; break;
        case 9: 	[barline10Outlet selectCellAtRow:0 column:item]; break;
        case 10: 	[barline11Outlet selectCellAtRow:0 column:item]; break;
        case 11: 	[barline12Outlet selectCellAtRow:0 column:item]; break;
        case 12: 	[barline13Outlet selectCellAtRow:0 column:item]; break;
        case 13: 	[barline14Outlet selectCellAtRow:0 column:item]; break;
        case 14: 	[barline15Outlet selectCellAtRow:0 column:item]; break;
        case 15: 	[barline16Outlet selectCellAtRow:0 column:item]; break;
        case 16: 	[barline17Outlet selectCellAtRow:0 column:item]; break;
        case 17: 	[barline18Outlet selectCellAtRow:0 column:item]; break;
        case 18: 	[barline19Outlet selectCellAtRow:0 column:item]; break;
        case 19: 	[barline20Outlet selectCellAtRow:0 column:item]; break;
        case 20: 	[barline21Outlet selectCellAtRow:0 column:item]; break;
        case 21: 	[barline22Outlet selectCellAtRow:0 column:item]; break;
        case 22: 	[barline23Outlet selectCellAtRow:0 column:item]; break;
        case 23: 	[barline24Outlet selectCellAtRow:0 column:item]; break;
        case 24: 	[barline25Outlet selectCellAtRow:0 column:item]; break;
        case 25: 	[barline26Outlet selectCellAtRow:0 column:item]; break;
        case 26: 	[barline27Outlet selectCellAtRow:0 column:item]; break;
        case 27: 	[barline28Outlet selectCellAtRow:0 column:item]; break;
        case 28: 	[barline29Outlet selectCellAtRow:0 column:item]; break;
        case 29: 	[barline30Outlet selectCellAtRow:0 column:item]; break;
        case 30: 	[barline31Outlet selectCellAtRow:0 column:item]; break;
        case 31: 	[barline32Outlet selectCellAtRow:0 column:item]; break;
        case 32: 	[barline33Outlet selectCellAtRow:0 column:item]; break;
        case 33: 	[barline34Outlet selectCellAtRow:0 column:item]; break;
        case 34: 	[barline35Outlet selectCellAtRow:0 column:item]; break;
        case 35: 	[barline36Outlet selectCellAtRow:0 column:item]; break;
        case 36: 	[barline37Outlet selectCellAtRow:0 column:item]; break;
        case 37: 	[barline38Outlet selectCellAtRow:0 column:item]; break;
        case 38: 	[barline39Outlet selectCellAtRow:0 column:item]; break;
        case 39: 	[barline40Outlet selectCellAtRow:0 column:item]; break;
        case 40: 	[barline41Outlet selectCellAtRow:0 column:item]; break;
        case 41: 	[barline42Outlet selectCellAtRow:0 column:item]; break;
        case 42: 	[barline43Outlet selectCellAtRow:0 column:item]; break;
        case 43: 	[barline44Outlet selectCellAtRow:0 column:item]; break;
        case 44: 	[barline45Outlet selectCellAtRow:0 column:item]; break;
        case 45: 	[barline46Outlet selectCellAtRow:0 column:item]; break;
        case 46: 	[barline47Outlet selectCellAtRow:0 column:item]; break;
        case 47: 	[barline48Outlet selectCellAtRow:0 column:item]; break;
        case 48: 	[barline49Outlet selectCellAtRow:0 column:item]; break;
        case 49: 	[barline50Outlet selectCellAtRow:0 column:item]; break;
        case 50: 	[barline51Outlet selectCellAtRow:0 column:item]; break;
        case 51: 	[barline52Outlet selectCellAtRow:0 column:item]; break;
        case 52: 	[barline53Outlet selectCellAtRow:0 column:item]; break;
        case 53: 	[barline54Outlet selectCellAtRow:0 column:item]; break;
        case 54: 	[barline55Outlet selectCellAtRow:0 column:item]; break;
        case 55: 	[barline56Outlet selectCellAtRow:0 column:item]; break;
    }
}
/*************************/
- (void)setBraceButton:(int)item in:(int)pos
{
    switch (pos) {
        case 0: 	[brace1Outlet selectCellAtRow:0 column:item]; break;
        case 1: 	[brace2Outlet selectCellAtRow:0 column:item]; break;
        case 2: 	[brace3Outlet selectCellAtRow:0 column:item]; break;
        case 3: 	[brace4Outlet selectCellAtRow:0 column:item]; break;
        case 4: 	[brace5Outlet selectCellAtRow:0 column:item]; break;
        case 5: 	[brace6Outlet selectCellAtRow:0 column:item]; break;
        case 6: 	[brace7Outlet selectCellAtRow:0 column:item]; break;
        case 7: 	[brace8Outlet selectCellAtRow:0 column:item]; break;
        case 8: 	[brace9Outlet selectCellAtRow:0 column:item]; break;
        case 9: 	[brace10Outlet selectCellAtRow:0 column:item]; break;
        case 10: 	[brace11Outlet selectCellAtRow:0 column:item]; break;
        case 11: 	[brace12Outlet selectCellAtRow:0 column:item]; break;
        case 12: 	[brace13Outlet selectCellAtRow:0 column:item]; break;
        case 13: 	[brace14Outlet selectCellAtRow:0 column:item]; break;
        case 14: 	[brace15Outlet selectCellAtRow:0 column:item]; break;
        case 15: 	[brace16Outlet selectCellAtRow:0 column:item]; break;
        case 16: 	[brace17Outlet selectCellAtRow:0 column:item]; break;
        case 17: 	[brace18Outlet selectCellAtRow:0 column:item]; break;
        case 18: 	[brace19Outlet selectCellAtRow:0 column:item]; break;
        case 19: 	[brace20Outlet selectCellAtRow:0 column:item]; break;
        case 20: 	[brace21Outlet selectCellAtRow:0 column:item]; break;
        case 21: 	[brace22Outlet selectCellAtRow:0 column:item]; break;
        case 22: 	[brace23Outlet selectCellAtRow:0 column:item]; break;
        case 23: 	[brace24Outlet selectCellAtRow:0 column:item]; break;
        case 24: 	[brace25Outlet selectCellAtRow:0 column:item]; break;
        case 25: 	[brace26Outlet selectCellAtRow:0 column:item]; break;
        case 26: 	[brace27Outlet selectCellAtRow:0 column:item]; break;
        case 27: 	[brace28Outlet selectCellAtRow:0 column:item]; break;
        case 28: 	[brace29Outlet selectCellAtRow:0 column:item]; break;
        case 29: 	[brace30Outlet selectCellAtRow:0 column:item]; break;
        case 30: 	[brace31Outlet selectCellAtRow:0 column:item]; break;
        case 31: 	[brace32Outlet selectCellAtRow:0 column:item]; break;
        case 32: 	[brace33Outlet selectCellAtRow:0 column:item]; break;
        case 33: 	[brace34Outlet selectCellAtRow:0 column:item]; break;
        case 34: 	[brace35Outlet selectCellAtRow:0 column:item]; break;
        case 35: 	[brace36Outlet selectCellAtRow:0 column:item]; break;
        case 36: 	[brace37Outlet selectCellAtRow:0 column:item]; break;
        case 37: 	[brace38Outlet selectCellAtRow:0 column:item]; break;
        case 38: 	[brace39Outlet selectCellAtRow:0 column:item]; break;
        case 39: 	[brace40Outlet selectCellAtRow:0 column:item]; break;
        case 40: 	[brace41Outlet selectCellAtRow:0 column:item]; break;
        case 41: 	[brace42Outlet selectCellAtRow:0 column:item]; break;
        case 42: 	[brace43Outlet selectCellAtRow:0 column:item]; break;
        case 43: 	[brace44Outlet selectCellAtRow:0 column:item]; break;
        case 44: 	[brace45Outlet selectCellAtRow:0 column:item]; break;
        case 45: 	[brace46Outlet selectCellAtRow:0 column:item]; break;
        case 46: 	[brace47Outlet selectCellAtRow:0 column:item]; break;
        case 47: 	[brace48Outlet selectCellAtRow:0 column:item]; break;
        case 48: 	[brace49Outlet selectCellAtRow:0 column:item]; break;
        case 49: 	[brace50Outlet selectCellAtRow:0 column:item]; break;
        case 50: 	[brace51Outlet selectCellAtRow:0 column:item]; break;
        case 51: 	[brace52Outlet selectCellAtRow:0 column:item]; break;
        case 52: 	[brace53Outlet selectCellAtRow:0 column:item]; break;
        case 53: 	[brace54Outlet selectCellAtRow:0 column:item]; break;
        case 54: 	[brace55Outlet selectCellAtRow:0 column:item]; break;
        case 55: 	[brace56Outlet selectCellAtRow:0 column:item]; break;
    }
}
/*************************/
- (void)stuffClef:(int)cType in:(int)pos
{
    int whichItem = [self buttonFromClef:cType];
	if (whichItem >= FIRST_EXTENDED_CLEF) {
		[clefPopup1Outlet selectItemAtIndex:whichItem - FIRST_EXTENDED_CLEF];
		[clefPopup2Outlet selectItemAtIndex:whichItem - FIRST_EXTENDED_CLEF];
		whichItem = FIRST_EXTENDED_CLEF;
	}
	
    switch (pos) {
        case 0:	[clefs1Outlet selectCellAtRow:0 column:whichItem];
            [cClefs1Outlet selectCellAtRow:0 column:whichItem]; break;
        case 1:	[clefs2Outlet selectCellAtRow:0 column:whichItem];
            [cClefs2Outlet selectCellAtRow:0 column:whichItem]; break;
        case 2:	[clefs3Outlet selectCellAtRow:0 column:whichItem];
            [cClefs3Outlet selectCellAtRow:0 column:whichItem]; break;
        case 3:	[clefs4Outlet selectCellAtRow:0 column:whichItem];
            [cClefs4Outlet selectCellAtRow:0 column:whichItem]; break;
        case 4:
			[clefs5Outlet selectCellAtRow:0 column:whichItem];
            [cClefs5Outlet selectCellAtRow:0 column:whichItem]; break;
        case 5:
			[clefs6Outlet selectCellAtRow:0 column:whichItem];
            [cClefs6Outlet selectCellAtRow:0 column:whichItem]; break;
        case 6:		[cClefs7Outlet selectCellAtRow:0 column:whichItem]; break;
        case 7:		[cClefs8Outlet selectCellAtRow:0 column:whichItem]; break;
        case 8:		[cClefs9Outlet selectCellAtRow:0 column:whichItem]; break;
        case 9:		[cClefs10Outlet selectCellAtRow:0 column:whichItem]; break;
        case 10:	[cClefs11Outlet selectCellAtRow:0 column:whichItem]; break;
        case 11:	[cClefs12Outlet selectCellAtRow:0 column:whichItem]; break;
        case 12:	[cClefs13Outlet selectCellAtRow:0 column:whichItem]; break;
        case 13:	[cClefs14Outlet selectCellAtRow:0 column:whichItem]; break;
        case 14:	[cClefs15Outlet selectCellAtRow:0 column:whichItem]; break;
        case 15:	[cClefs16Outlet selectCellAtRow:0 column:whichItem]; break;
        case 16:	[cClefs17Outlet selectCellAtRow:0 column:whichItem]; break;
        case 17:	[cClefs18Outlet selectCellAtRow:0 column:whichItem]; break;
        case 18:	[cClefs19Outlet selectCellAtRow:0 column:whichItem]; break;
        case 19:	[cClefs20Outlet selectCellAtRow:0 column:whichItem]; break;
        case 20:	[cClefs21Outlet selectCellAtRow:0 column:whichItem]; break;
        case 21:	[cClefs22Outlet selectCellAtRow:0 column:whichItem]; break;
        case 22:	[cClefs23Outlet selectCellAtRow:0 column:whichItem]; break;
        case 23:	[cClefs24Outlet selectCellAtRow:0 column:whichItem]; break;
        case 24:	[cClefs25Outlet selectCellAtRow:0 column:whichItem]; break;
        case 25:	[cClefs26Outlet selectCellAtRow:0 column:whichItem]; break;
        case 26:	[cClefs27Outlet selectCellAtRow:0 column:whichItem]; break;
        case 27:	[cClefs28Outlet selectCellAtRow:0 column:whichItem]; break;
        case 28:	[cClefs29Outlet selectCellAtRow:0 column:whichItem]; break;
        case 29:	[cClefs30Outlet selectCellAtRow:0 column:whichItem]; break;
        case 30:	[cClefs31Outlet selectCellAtRow:0 column:whichItem]; break;
        case 31:	[cClefs32Outlet selectCellAtRow:0 column:whichItem]; break;
        case 32:	[cClefs33Outlet selectCellAtRow:0 column:whichItem]; break;
        case 33:	[cClefs34Outlet selectCellAtRow:0 column:whichItem]; break;
        case 34:	[cClefs35Outlet selectCellAtRow:0 column:whichItem]; break;
        case 35:	[cClefs36Outlet selectCellAtRow:0 column:whichItem]; break;
        case 36:	[cClefs37Outlet selectCellAtRow:0 column:whichItem]; break;
        case 37:	[cClefs38Outlet selectCellAtRow:0 column:whichItem]; break;
        case 38:	[cClefs39Outlet selectCellAtRow:0 column:whichItem]; break;
        case 39:	[cClefs40Outlet selectCellAtRow:0 column:whichItem]; break;
        case 40:	[cClefs41Outlet selectCellAtRow:0 column:whichItem]; break;
        case 41:	[cClefs42Outlet selectCellAtRow:0 column:whichItem]; break;
        case 42:	[cClefs43Outlet selectCellAtRow:0 column:whichItem]; break;
        case 43:	[cClefs44Outlet selectCellAtRow:0 column:whichItem]; break;
        case 44:	[cClefs45Outlet selectCellAtRow:0 column:whichItem]; break;
        case 45:	[cClefs46Outlet selectCellAtRow:0 column:whichItem]; break;
        case 46:	[cClefs47Outlet selectCellAtRow:0 column:whichItem]; break;
        case 47:	[cClefs48Outlet selectCellAtRow:0 column:whichItem]; break;
        case 48:	[cClefs49Outlet selectCellAtRow:0 column:whichItem]; break;
        case 49:	[cClefs50Outlet selectCellAtRow:0 column:whichItem]; break;
        case 50:	[cClefs51Outlet selectCellAtRow:0 column:whichItem]; break;
        case 51:	[cClefs52Outlet selectCellAtRow:0 column:whichItem]; break;
        case 52:	[cClefs53Outlet selectCellAtRow:0 column:whichItem]; break;
        case 53:	[cClefs54Outlet selectCellAtRow:0 column:whichItem]; break;
        case 54:	[cClefs55Outlet selectCellAtRow:0 column:whichItem]; break;
        case 55:	[cClefs56Outlet selectCellAtRow:0 column:whichItem]; break;
        case 56:	[cClefs57Outlet selectCellAtRow:0 column:whichItem]; break;
        case 57:	[cClefs58Outlet selectCellAtRow:0 column:whichItem]; break;
        case 58:	[cClefs59Outlet selectCellAtRow:0 column:whichItem]; break;
        case 59:	[cClefs50Outlet selectCellAtRow:0 column:whichItem]; break;
        case 60:	[cClefs61Outlet selectCellAtRow:0 column:whichItem]; break;
        case 61:	[cClefs62Outlet selectCellAtRow:0 column:whichItem]; break;
        case 62:	[cClefs63Outlet selectCellAtRow:0 column:whichItem]; break;
        case 63:	[cClefs64Outlet selectCellAtRow:0 column:whichItem]; break;
        case 64:	[cClefs65Outlet selectCellAtRow:0 column:whichItem]; break;
        case 65:	[cClefs66Outlet selectCellAtRow:0 column:whichItem]; break;
        case 66:	[cClefs67Outlet selectCellAtRow:0 column:whichItem]; break;
        case 67:	[cClefs68Outlet selectCellAtRow:0 column:whichItem]; break;
        case 68:	[cClefs69Outlet selectCellAtRow:0 column:whichItem]; break;
        case 69:	[cClefs70Outlet selectCellAtRow:0 column:whichItem]; break;
        case 70:	[cClefs71Outlet selectCellAtRow:0 column:whichItem]; break;
        case 71:	[cClefs72Outlet selectCellAtRow:0 column:whichItem]; break;
        case 72:	[cClefs73Outlet selectCellAtRow:0 column:whichItem]; break;
        case 73:	[cClefs74Outlet selectCellAtRow:0 column:whichItem]; break;
        case 74:	[cClefs75Outlet selectCellAtRow:0 column:whichItem]; break;
        case 75:	[cClefs76Outlet selectCellAtRow:0 column:whichItem]; break;
        case 76:	[cClefs77Outlet selectCellAtRow:0 column:whichItem]; break;
        case 77:	[cClefs78Outlet selectCellAtRow:0 column:whichItem]; break;
        case 78:	[cClefs79Outlet selectCellAtRow:0 column:whichItem]; break;
        case 79:	[cClefs80Outlet selectCellAtRow:0 column:whichItem]; break;
    }
}
/*************************/
- (int)buttonFromClef:(int)cType
{
    switch (cType) {
        case TREBLECLEF: return 0;
        case ALTOCLEF: return 1;
        case TENORCLEF: return 2;
        case BASSCLEF: return 3;
        case SOPRANOCLEF: return 4;
        case TTREBLECLEF: return 5;
        case BASSOCTCLEF: return 6;
        case PERCCLEF: return 7;
        case NULLIMAGE: return 8;
		case TREBLEDOUBLECLEF: return 9;
		case BASSDOUBLECLEF: return 10;
		case FRENCHCLEF: return 11;
		case CBARITONECLEF: return 12;
		case CALTOCLEF: return 13;
		case CSOPRANOCLEF: return 14;
		case BARITONECLEF: return 15;
		case BASSOCLEF: return 16;
		case PERC2CLEF: return 17;
		case BASSOCTUPCLEF: return 18;
 		case MEDC1CLEF: return 19;
 		case MEDC2CLEF: return 20;
 		case MEDF1CLEF: return 21;
 		case MEDF2CLEF: return 22;
       default: return 8;
    }
    return 8;
}
/*************************/
- (void)createSetupWith:(int)numStaves
{
//    if (numStaves > 6) numStaves = 6;
    
    [clefs1Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
    [cClefs1Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
    if (numStaves >= 2) {
        [clefs2Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
        [cClefs2Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
    }
    if (numStaves >= 3) {
        [clefs3Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
        [cClefs3Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
   }
    if (numStaves >= 4) {
        [clefs4Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
        [cClefs4Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
    }
    if (numStaves >= 5) {
        [clefs5Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
        [cClefs5Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
    }
    if (numStaves >= 6) {
        [clefs6Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
        [cClefs6Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
    }
    [numeratorOutlet setIntValue:DEFAULT_NUM];
    [denominatorOutlet setIntValue:DEFAULT_DENOM];
    [keySigScrollOutlet setIntValue:DEFAULT_KEY];
    [mPSScrollOutlet setIntValue:DEFAULT_MEASURES];
    [[miniPageViewOutlet mPSFormOutlet] setIntValue:DEFAULT_MEASURES];
    [sPSScrollOutlet setIntValue:numStaves];
    [[miniPageViewOutlet sPSFormOutlet] setIntValue:numStaves];
    if (numStaves == 1){
        [sPPScrollOutlet setIntValue:10];
        [[miniPageViewOutlet sPPFormOutlet] setIntValue:10];
    }
    else if (numStaves == 2) {
        [sPPScrollOutlet setIntValue:5];
        [[miniPageViewOutlet sPPFormOutlet] setIntValue:5];
    }
    else if (numStaves == 3) {
        [sPPScrollOutlet setIntValue:3];
        [[miniPageViewOutlet sPPFormOutlet] setIntValue:3];
    }
    else if (numStaves == 4 || numStaves == 5) {
        [sPPScrollOutlet setIntValue:2];
        [[miniPageViewOutlet sPPFormOutlet] setIntValue:2];
    }
    else {
        [sPPScrollOutlet setIntValue:1];
        [[miniPageViewOutlet sPPFormOutlet] setIntValue:1];
    }
    if (numStaves >= 7) [cClefs7Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
    if (numStaves >= 8) [cClefs8Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
    if (numStaves >= 9) [cClefs9Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
    if (numStaves >= 10) [cClefs10Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];

    [barlinesOutlet selectCellAtRow:1 column:0];  // each staff
    [bracesOutlet selectCellAtRow:1 column:0];  // straight brace
    [[miniPageViewOutlet distSystemOutlet] setFloatValue:DEFAULT_BETWEEN2]; //DEFAULT_BETWEEN1
    [[miniPageViewOutlet distStavesOutlet] setFloatValue:7]; //DEFAULT_BETWEEN2
    [[miniPageViewOutlet systemSlider] setIntValue:(int)(DEFAULT_BETWEEN2 * 2)]; //DEFAULT_BETWEEN1 * 2
    [[miniPageViewOutlet staffSlider] setIntValue:(int)(7 * 2)];  //DEFAULT_BETWEEN2 * 2
    
    [self transferAllClefs];
    
    
    [miniPageViewOutlet setDimensions];
    //    [miniPageViewOutlet fitOnPage:self];
    [[miniPageViewOutlet distSystemOutlet] setFloatValue:DEFAULT_BETWEEN2];
    [[miniPageViewOutlet distStavesOutlet] setFloatValue:7];
    [[miniPageViewOutlet systemSlider] setIntValue:(DEFAULT_BETWEEN2 * 2)];
    [[miniPageViewOutlet staffSlider] setIntValue:(7 * 2)];
    [miniPageViewOutlet drawMiniPage:self];
    
}

- (void)revert:sender
{
    float mMul = (POINTS_PER_INCH / measureDiv[measurementUnit]);
    [self clearBraceData];
    [self clearStaffLabels];
    [numPagesOutlet setIntValue:DEFAULT_PAGES];
    [[pageDataOutlet cellAtRow:0 column:0] setFloatValue:quarterRound(DEFAULT_WIDTH * mMul)];
    [[pageDataOutlet cellAtRow:1 column:0] setFloatValue:quarterRound(DEFAULT_HEIGHT * mMul)];
    [[pageMarginOutlet cellAtRow:0 column:0] setFloatValue:quarterRound(DEFAULT_TMARGIN * mMul)];
    [[pageMarginOutlet cellAtRow:1 column:0] setFloatValue:quarterRound(DEFAULT_BMARGIN * mMul)];
    [[pageMarginOutlet cellAtRow:2 column:0] setFloatValue:quarterRound(DEFAULT_LMARGIN * mMul)];
    [[pageMarginOutlet cellAtRow:3 column:0] setFloatValue:quarterRound(DEFAULT_RMARGIN * mMul)];
    //    [imageSizeOutlet setIntValue:DEFAULT_PTSIZE];
    
	[clefPopup1Outlet selectItemAtIndex:0];
	[clefPopup2Outlet selectItemAtIndex:0];
    
    [mPSScrollOutlet setIntValue:DEFAULT_MEASURES];
    [sPSScrollOutlet setIntValue:DEFAULT_STAVES];
    [sPPScrollOutlet setIntValue:DEFAULT_SYSTEMS];
    [numeratorOutlet setIntValue:DEFAULT_NUM];
    [denominatorOutlet setIntValue:DEFAULT_DENOM];
    [keySigScrollOutlet setIntValue:DEFAULT_KEY];
    [barlinesOutlet selectCellAtRow:DEFAULT_BARLINE column:0];
    [bracesOutlet selectCellAtRow:DEFAULT_BRACE column:0];
    [clefs1Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
    [clefs2Outlet selectCellAtRow:0 column:DEFAULT_BASS];
    [clefs3Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [clefs4Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [clefs5Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [clefs6Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs1Outlet selectCellAtRow:0 column:DEFAULT_TREBLE];
    [cClefs2Outlet selectCellAtRow:0 column:DEFAULT_BASS];
    [cClefs3Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs4Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs5Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs6Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs7Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs8Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs9Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs10Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs11Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs12Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs13Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs14Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs15Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs16Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs17Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs18Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs19Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs20Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs21Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs22Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs23Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs24Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs25Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs26Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs27Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs28Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs29Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs30Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs31Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs32Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs33Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs34Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs35Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs36Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs37Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs38Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs39Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs40Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs41Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs42Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs43Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs44Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs45Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs46Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs47Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs48Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs49Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs50Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs51Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs52Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs53Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs54Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs55Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs56Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs57Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs58Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs59Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs60Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs61Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs62Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs63Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs64Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs65Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs66Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs67Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs68Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs69Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs70Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs71Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs72Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs73Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs74Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs75Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs76Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs77Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs78Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs79Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [cClefs80Outlet selectCellAtRow:0 column:DEFAULT_NOCLEF];
    [brace1Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace2Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace3Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace4Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace5Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace6Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace7Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace8Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace9Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace10Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace11Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace12Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace13Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace14Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace15Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace16Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace17Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace18Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace19Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace20Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace21Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace22Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace23Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace24Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace25Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace26Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace27Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace28Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace29Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace30Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace31Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace32Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace33Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace34Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace35Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace36Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace37Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace38Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace39Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace40Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace41Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace42Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace43Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace44Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace45Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace46Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace47Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace48Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace49Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace50Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace51Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace52Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace53Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace54Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace55Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [brace56Outlet selectCellAtRow:0 column:DEFAULT_BRACETYPE];
    [barline1Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline2Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline3Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline4Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline5Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline6Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline7Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline8Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline9Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline10Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline11Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline12Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline13Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline14Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline15Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline16Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline17Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline18Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline19Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline20Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline21Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline22Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline23Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline24Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline25Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline26Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline27Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline28Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline29Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline30Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline31Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline32Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline33Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline34Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline35Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline36Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline37Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline38Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline39Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline40Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline41Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline42Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline43Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline44Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline45Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline46Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline47Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline48Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline49Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline50Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline51Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline52Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline53Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline54Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline55Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [barline56Outlet selectCellAtRow:0 column:DEFAULT_BARLINETYPE];
    [eachStaffOutlet setIntValue:NO];
    [entireSystemOutlet setIntValue:NO];
    [systemDividers setIntValue:NO];
	
	[useAbbreviatedStaffLabelsOutlet setIntValue:NO];
	[indentFirstSystemOutlet setIntValue:NO];
	
    [[miniPageViewOutlet sPPFormOutlet] setIntValue:DEFAULT_SYSTEMS];
    [[miniPageViewOutlet sPSFormOutlet] setIntValue:DEFAULT_STAVES];
    [[miniPageViewOutlet mPSFormOutlet] setIntValue:DEFAULT_MEASURES];
    [[miniPageViewOutlet distSystemOutlet] setFloatValue:DEFAULT_BETWEEN2]; //DEFAULT_BETWEEN1
    [[miniPageViewOutlet distStavesOutlet] setFloatValue:DEFAULT_BETWEEN1]; //DEFAULT_BETWEEN2
    [[miniPageViewOutlet systemSlider] setIntValue:(int)(DEFAULT_BETWEEN2 * 2)]; //DEFAULT_BETWEEN1 * 2
    [[miniPageViewOutlet staffSlider] setIntValue:(int)(DEFAULT_BETWEEN1 * 2)];  //DEFAULT_BETWEEN2 * 2
	
	[self resetStaffSpacing:DEFAULT_BETWEEN1];
    
    [printSlider setIntValue:DEFAULT_PRINTSLIDER];
    [printDisplayOutlet setIntValue:DEFAULT_PRINTSIZE];
    [printViewOutlet setPtSizeFloat:(float)24.0 * (DEFAULT_PRINTSIZE/100.0)];
    
    paperSelection = defaultPaperSize;  // this is a global
    [paperOutlet selectItemAtIndex:paperSelection];
    orientation = NSPaperOrientationPortrait;
    [portraitButton setState:YES];
    [landscapeButton setState:NO];
    [keySigViewOutlet setKeyTo:DEFAULT_KEY];
    [miniPageViewOutlet setDefaults];
    [self updatePageSize];
    [miniPageViewOutlet setDimensions];  // adjust the scale....
    [timeSigViewOutlet drawTS:self];
    [keySigViewOutlet display];
    [printViewOutlet display];
}
/*************************/
- (void)clearBraceData
{
    register int i;
    for (i = 0; i < NEW_MAX_BRACES; i++) {
        braceType[i] = 1;
        barlineType[i] = 0;
        [[braceDataOutlet cellAtRow:i column:0] setIntValue:0];
        [[barlineDataOutlet cellAtRow:i column:0] setIntValue:0];
        [[braceDataOutlet cellAtRow:i column:1] setIntValue:0];
        [[barlineDataOutlet cellAtRow:i column:1] setIntValue:0];
    }
    for (i = 0; i < NEW_MAX_BRACEDATA; i++) {
        braceData[i] = 0;
        barlineData[i] = 0;
    }
}
/*************************/
- (void)clearStaffLabels
{
    register int i;
    for (i = 0; i < NEW_MAX_STAVES; i++) {
        [[firstLabelsOutlet cellAtRow:i column:0] setStringValue:@""];
		[[thirdLabelsOutlet cellAtRow:i column:0] setStringValue:@""];
	}
    for (i = 0; i < NEW_MAX_STAVES-1; i++) {
        [[secondLabelsOutlet cellAtRow:i column:0] setStringValue:@""];
        [[fourthLabelsOutlet cellAtRow:i column:0] setStringValue:@""];
	}
	
}
/*************************/
- (id)pageMarginOutlet
{
    return pageMarginOutlet;
}
/*************************/
- (id)pageDataOutlet
{
    return pageDataOutlet;
}
/*************************/
//- (id)imageSizeOutlet
//{
//    return imageSizeOutlet;
//}
/*************************/
- (id)printViewOutlet
{
    return printViewOutlet;
}
/*************************/
- (id)miniPageViewOutlet
{
    return miniPageViewOutlet;
}
/*************************/
- (void)getPageRect:(NSRect *)theRect
{
    float mMul = measureDiv[measurementUnit];
    *theRect = NSMakeRect(0.0, 0.0, [[pageDataOutlet cellAtRow:0 column:0] floatValue] * mMul, [[pageDataOutlet cellAtRow:1 column:0] floatValue] * mMul);
}
/*************************/
- (int)pages
{
    return [numPagesOutlet intValue];
}
/*************************/
- (float)ptSize
{
    return 24.0;
}
/*************************/
- (int)measuresPerSystem
{
    return [mPSScrollOutlet intValue];
}
/*************************/
- (int)stavesPerSystem
{
    return [sPSScrollOutlet intValue];
}
/*************************/
- (int)systemsPerPage
{
    return [sPPScrollOutlet intValue];
}
/*************************/
- (float)staffSpacing
{
    return [[miniPageViewOutlet distStavesOutlet] floatValue] * ([self ptSize] / 4);
}
/*************************/
- (float)systemSpacing
{
    return [[miniPageViewOutlet distSystemOutlet] floatValue] * ([self ptSize] / 4);
}
/*************************/
- (float)scoreStaffSpacingBelow:(int)sNum
{
	if (sNum > NEW_MAX_STAFF_SPACING || sNum < 0) return [self staffSpacing];
	else return [[customStaffSpacingMatrix cellAtRow:sNum column:0] floatValue] * ([self ptSize] / 4.0);
}
/*************************/
- (float)distanceToStaff:(int)sNum
{
	float distance = 0.0;
	int i;
	if (sNum == 0) return 0.0;
	else if (sNum > NEW_MAX_STAFF_SPACING) return ([self staffSpacing] * sNum) + (([self ptSize] / 6.0) * sNum);
	else {
		for (i = 0; i < sNum; ++i) distance += [[customStaffSpacingMatrix cellAtRow:i column:0] floatValue];
		distance += (([self ptSize] / 6.0) * sNum);
		return distance;
	}
}
/*************************/
- (float)staffSpacingBelow:(int)sNum
{
	float space;
	if (sNum > NEW_MAX_STAFF_SPACING || sNum < 0) return [[miniPageViewOutlet distStavesOutlet] floatValue];
	else {
		space = [[customStaffSpacingMatrix cellAtRow:sNum column:0] floatValue];
		return ((float)(iRound(space * 2.0))) / 2.0;
	}
}
/*************************/
- (void)resetStaffSpacing:(float)value
{
	int i;
	for (i = 0; i < NEW_MAX_STAFF_SPACING; ++i) {
		[[customStaffSpacingMatrix cellAtRow:i column:0] setFloatValue:value];
	}
}
/*************************/
- (float) pageHeight
{
    float mMul = measureDiv[measurementUnit];
    return ([[pageDataOutlet cellAtRow:1 column:0] floatValue] * mMul);
}
/*************************/
- (float) pageWidth
{
    float mMul = measureDiv[measurementUnit];
    return ([[pageDataOutlet cellAtRow:0 column:0] floatValue] * mMul);
}
/*************************/
- (float)tMargin
{
    float mMul = measureDiv[measurementUnit];
    return ([[pageDataOutlet cellAtRow:1 column:0] floatValue] * mMul) -
    ([[pageMarginOutlet cellAtRow:0 column:0] floatValue] * mMul);
}
/*************************/
- (float)lMargin
{
    float mMul = measureDiv[measurementUnit];
    return ([[pageMarginOutlet cellAtRow:2 column:0] floatValue] * mMul);
}
/*************************/
- (float)rMargin
{
    float mMul = measureDiv[measurementUnit];
    return ([[pageDataOutlet cellAtRow:0 column:0] floatValue] * mMul) -
    ([[pageMarginOutlet cellAtRow:3 column:0] floatValue] * mMul);
}
/*************************/
- (float)bMargin
{
    float mMul = measureDiv[measurementUnit];
    return ([[pageMarginOutlet cellAtRow:1 column:0] floatValue] * mMul);
}
/*************************/
- (int)beatType
{
    if ([numeratorOutlet intValue] == CUT_CODE) return CUT_VALUE;  				//  this uses the old code
    else if ([numeratorOutlet intValue] == COMMON_CODE) return COMMON_VALUE;	//  this uses the old code
    else return (int)(pow (2.0,(double)[denominatorOutlet intValue]));
}
/*************************/
- (int)numBeats
{
    /*	if ([numeratorOutlet intValue] == CUT_CODE) return CUT_VALUE;
     else if ([numeratorOutlet intValue] == COMMON_CODE) return COMMON_VALUE;
     else */
	if ([numeratorOutlet intValue] == CUT_CODE) return NEW_CUT_CODE;
    else if ([numeratorOutlet intValue] == COMMON_CODE) return NEW_COMMON_CODE;
	return [numeratorOutlet intValue];
}
/*************************/
- (int)getClef:(int)index
{
    return [miniPageViewOutlet clefAt:index];
}
/*************************/
- (int)barlineType
{
    return barlineArray[[barlinesOutlet selectedTag]];
}
/*************************/
- (int)braceType
{
    return braceArray[[bracesOutlet selectedTag]];
}
/*************************/
- (int)keySignature
{
    return [keySigScrollOutlet intValue];
}
/*************************/
- (void)readCustomData
{
    register int i;
    [barlinesOutlet selectCellAtRow:CUSTOM_BARLINE column:0];
    [bracesOutlet selectCellAtRow:CUSTOM_BRACE column:0];
    for (i = 0; i < NEW_MAX_BRACEDATA; i++) {
        braceData[i] = [[braceDataOutlet cellWithTag:i] intValue];
    }
    for (i = 0; i < NEW_MAX_BARLINEDATA; i++) {
        barlineData[i] = [[barlineDataOutlet cellWithTag:i] intValue];
    }
}
/*************************/
- (void)transferCustomData
{
    register int i;
    for (i = 0; i < NEW_MAX_BRACEDATA; i++) {
        braceData[i] = [[braceDataOutlet cellWithTag:i] intValue];
    }
    for (i = 0; i < NEW_MAX_BARLINEDATA; i++) {
        barlineData[i] = [[barlineDataOutlet cellWithTag:i] intValue];
    }
}
/*************************/
- (void)readLabels
{
    register int i;
	[firstStrings removeAllObjects];
	[secondStrings removeAllObjects];
	[thirdStrings removeAllObjects];
	[fourthStrings removeAllObjects];
	
    for (i = 0; i < NEW_MAX_STAVES; i++) {
        //        firstLabels[i] = (staffLabel *)[[[firstLabelsOutlet cellAtRow:i column:0] stringValue] cString];
        //        thirdLabels[i] = (staffLabel *)[[[thirdLabelsOutlet cellAtRow:i column:0] stringValue] cString];
		[firstStrings addObject:[NSString stringWithString:[[firstLabelsOutlet cellAtRow:i column:0] stringValue]]];
		[thirdStrings addObject:[NSString stringWithString:[[thirdLabelsOutlet cellAtRow:i column:0] stringValue]]];
		
    }
    for (i = 0; i < NEW_MAX_STAVES-1; i++) {
        //        secondLabels[i] = (staffLabel *)[[[secondLabelsOutlet cellAtRow:i column:0] stringValue] cString];
        //        fourthLabels[i] = (staffLabel *)[[[fourthLabelsOutlet cellAtRow:i column:0] stringValue] cString];
		[secondStrings addObject:[NSString stringWithString:[[secondLabelsOutlet cellAtRow:i column:0] stringValue]]];
		[fourthStrings addObject:[NSString stringWithString:[[fourthLabelsOutlet cellAtRow:i column:0] stringValue]]];
    }
	
}
/*************************/
- (void)setCustomClef:sender
{
    switch ([(NSButton *)sender tag]) {
        case 0: [clefs1Outlet selectCellAtRow:0 column:[sender selectedTag]]; break;
        case 1: [clefs2Outlet selectCellAtRow:0 column:[sender selectedTag]]; break;
        case 2: [clefs3Outlet selectCellAtRow:0 column:[sender selectedTag]]; break;
        case 3: [clefs4Outlet selectCellAtRow:0 column:[sender selectedTag]]; break;
        case 4: [clefs5Outlet selectCellAtRow:0 column:[sender selectedTag]]; break;
        case 5: [clefs6Outlet selectCellAtRow:0 column:[sender selectedTag]]; break;
        default: break;
    }
    [miniPageViewOutlet transferClef:[(NSMatrix *)sender selectedTag] at:[(NSMatrix *)sender tag]];
    [miniPageViewOutlet display];
}
/*************************/
- (void)transferClef:sender
{
    switch ([(NSButton *)sender tag]) {
        case 0: [cClefs1Outlet selectCellAtRow:0 column:[sender selectedTag]]; break;
        case 1: [cClefs2Outlet selectCellAtRow:0 column:[sender selectedTag]]; break;
        case 2: [cClefs3Outlet selectCellAtRow:0 column:[sender selectedTag]]; break;
        case 3: [cClefs4Outlet selectCellAtRow:0 column:[sender selectedTag]]; break;
        case 4: [cClefs5Outlet selectCellAtRow:0 column:[sender selectedTag]]; break;
        case 5: [cClefs6Outlet selectCellAtRow:0 column:[sender selectedTag]]; break;
        default: break;
    }
}
/*************************/
- (void)setBarlineType:sender
{
    barlineType[[(NSMatrix *)sender tag]] = (int)[(NSMatrix *)sender selectedTag];
	[miniPageViewOutlet drawMiniPage:self];
}
/*************************/
- (void)setBraceType:sender
{
    braceType[[(NSMatrix *)sender tag]] = (int)[(NSMatrix *)sender selectedTag];
	[miniPageViewOutlet drawMiniPage:self];
}
/*************************/
- (void)setEachStaff:sender
{
    eachStaff = [sender intValue];
    if (eachStaff) {
        entireSystem = NO;
        [entireSystemOutlet setIntValue:NO];
    }
}
/*************************/
- (void)setEntireSystem:sender
{
    entireSystem = [sender intValue];
    if (entireSystem) {
        eachStaff = NO;
        [eachStaffOutlet setIntValue:NO];
    }
}
/*************************/
- (BOOL)entireSystem
{
    return entireSystem;
}
/*************************/
- (BOOL)eachStaff
{
    return eachStaff;
}
/*************************/
- (BOOL)hasSystemDividers
{
    return [(NSButton *)systemDividers state];
}
/*************************/
- (void)setHasSystemDividers:(BOOL)yesOrNo
{
    [systemDividers setState:yesOrNo];
}
/*************************/
- (int)getBraceDataAt:(int)index
{
    return braceData[index];
}
/*************************/
- (int)getBarlineDataAt:(int)index
{
    return barlineData[index];
}
/*************************/
- (int)getBraceTypeAt:(int)index
{
    return braceType[index];
}
/*************************/
- (int)getBarlineTypeAt:(int)index
{
    return barlineType[index];
}
/*************************/
- (staffLabel *)getMainLabelAt:(int)index
{
	NSLog(@"Deprecated getMainLabelAt");
    return firstLabels[index];
}
/*************************/
- (staffLabel *)getSecondLabelAt:(int)index
{
	NSLog(@"Deprecated getSecondLabelAt");
    return secondLabels[index];
}
/*************************/
- (NSString *)getMainStringAt:(int)index
{
    return [firstStrings objectAtIndex:index];
}
/*************************/
- (NSString *)getSecondStringAt:(int)index
{
    return [secondStrings objectAtIndex:index];
}
/*************************/
- (BOOL)shouldIndentFirstSystem { return [(NSButton *)indentFirstSystemOutlet state]; }
- (BOOL)shouldUseAbbreviatedStaffLabels { return [(NSButton *)useAbbreviatedStaffLabelsOutlet state]; }
/*************************/
- (staffLabel *)getAbbreviatedMainLabelAt:(int)index
{
	NSLog(@"Deprecated getAbbreviatedMainLabelAt");
	return thirdLabels[index];
}
/*************************/
- (staffLabel *)getAbbreviatedSecondLabelAt:(int)index
{
	NSLog(@"Deprecated getAbbreviatedSecondLabelAt");
    return fourthLabels[index];
}
/*************************/
- (NSString *)getAbbreviatedMainStringAt:(int)index
{
	if ([firstStrings count] > index) return [thirdStrings objectAtIndex:index];
	else return @"";
}
/*************************/
- (NSString *)getAbbreviatedSecondStringAt:(int)index
{
	if ([fourthStrings count] > index) return [fourthStrings objectAtIndex:index];
	else return @"";
}
/*************************/
- (staffLabel *)checkGetAbbreviatedMainLabelAt:(int)index
{
	NSLog(@"Deprecated checkGetAbbreviatedMainLabelAt");
	if ([(NSButton *)useAbbreviatedStaffLabelsOutlet state]) return thirdLabels[index];
	else return firstLabels[index];
}
/*************************/
- (staffLabel *)checkGetAbbreviatedSecondLabelAt:(int)index
{
	NSLog(@"Deprecated checkGetAbbreviatedSecondLabelAt");
   	if ([(NSButton *)useAbbreviatedStaffLabelsOutlet state]) return fourthLabels[index];
	else return secondLabels[index];
}
/*************************/
- (NSString *)checkGetAbbreviatedMainStringAt:(int)index
{
	if ([(NSButton *)useAbbreviatedStaffLabelsOutlet state]) return [thirdStrings objectAtIndex:index];
	else return [firstStrings objectAtIndex:index];
}
/*************************/
- (NSString *)checkGetAbbreviatedSecondStringAt:(int)index
{
   	if ([(NSButton *)useAbbreviatedStaffLabelsOutlet state]) return [fourthStrings objectAtIndex:index];
	else return [secondStrings objectAtIndex:index];
}

/*************************/
- (void)setSystemFont:sender
{
    [controllerOutlet selectStaffFont:sender];
}
/*************************/
- (void)writeTemplate:(NSArchiver *)ts
{
    register int i;
    int iValue;
    float fValue;
	CustomSpacing cSpacing;
    int printReduction = [printDisplayOutlet intValue];
	[self readLabels];
    //    staffLabel *sLabel = &saveLabel;
    iValue = TEMPLATE_VERSION_8;
	for (i = 0; i < NEW_MAX_STAFF_SPACING; ++i) cSpacing[i] = [[customStaffSpacingMatrix cellAtRow:i column:0] floatValue];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    [ts encodeValueOfObjCType:"i" at:&paperSelection];
    [ts encodeValueOfObjCType:"i" at:&printReduction];
    [ts encodeValueOfObjCType:"i" at:&orientation];
    iValue = [numPagesOutlet intValue];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    fValue = [[pageDataOutlet  cellAtRow:0 column:0] floatValue];
    [ts encodeValueOfObjCType:"f" at:&fValue];
    fValue = [[pageDataOutlet  cellAtRow:1 column:0] floatValue];
    [ts encodeValueOfObjCType:"f" at:&fValue];
    for (i = 0; i < NUM_MARGINS; i++) {
        fValue = [[pageMarginOutlet  cellAtRow:i column:0] floatValue];
        [ts encodeValueOfObjCType:"f" at:&fValue];
    }
    iValue = 24;
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = [mPSScrollOutlet intValue];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = [sPSScrollOutlet intValue];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = [sPPScrollOutlet intValue];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = [numeratorOutlet intValue];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = [denominatorOutlet intValue];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = [keySigScrollOutlet intValue];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barlinesOutlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[bracesOutlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    [self writeAllClefs:ts];
    iValue = (int)[(NSButton *)eachStaffOutlet state];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[(NSButton *)entireSystemOutlet state];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = [[miniPageViewOutlet sPPFormOutlet] intValue];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = [[miniPageViewOutlet sPSFormOutlet] intValue];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = [[miniPageViewOutlet mPSFormOutlet] intValue];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    fValue = [[miniPageViewOutlet distSystemOutlet] floatValue];
    [ts encodeValueOfObjCType:"f" at:&fValue];
    fValue = [[miniPageViewOutlet distStavesOutlet] floatValue];
    [ts encodeValueOfObjCType:"f" at:&fValue];
    for (i = 0; i < NEW_MAX_STAVES; i++) {
        //		sLabel = (staffLabel *)[[[firstLabelsOutlet cellAtRow:i column:0] stringValue] cString];  // WE NOT LONGER SAVE THIS....
		[ts encodeArrayOfObjCType:"c" count:sizeof(staffLabel) at:&saveLabel];
    }
    for (i = 0; i < NEW_MAX_STAVES-1; i++) {
        //        sLabel = (staffLabel *)[[[secondLabelsOutlet cellAtRow:i column:0] stringValue] cString];
        [ts encodeArrayOfObjCType:"c" count:sizeof(staffLabel) at:&saveLabel];
    }
    for (i = 0; i < NEW_MAX_BRACEDATA; i++) {
        iValue = [[braceDataOutlet cellWithTag:i] intValue];
        [ts encodeValueOfObjCType:"i" at:&iValue];
        iValue = [[barlineDataOutlet cellWithTag:i] intValue];
        [ts encodeValueOfObjCType:"i" at:&iValue];
    }
    iValue = (int)[(NSButton *)systemDividers state];
    [ts encodeValueOfObjCType:"i" at:&iValue];
	iValue = extraClef; // VERSION 3
	[ts encodeValueOfObjCType:"i" at:&iValue];
    // VERSION 4....
    for (i = 0; i < NEW_MAX_STAVES; i++) {
        //        sLabel = (staffLabel *)[[[thirdLabelsOutlet cellAtRow:i column:0] stringValue] cString];
        [ts encodeArrayOfObjCType:"c" count:sizeof(staffLabel) at:&saveLabel];
	}
    for (i = 0; i < NEW_MAX_STAVES-1; i++) {
        //        sLabel = (staffLabel *)[[[fourthLabelsOutlet cellAtRow:i column:0] stringValue] cString];
        [ts encodeArrayOfObjCType:"c" count:sizeof(staffLabel) at:&saveLabel];
    }
    iValue = (int)[(NSButton *)useAbbreviatedStaffLabelsOutlet state];
    [ts encodeValueOfObjCType:"i" at:&iValue];
	iValue = (int)[(NSButton *)indentFirstSystemOutlet state];
	[ts encodeValueOfObjCType:"i" at:&iValue];
    // VERSION 5....
	iValue = (int)[(NSButton *)spatialScoreOutlet state];
	[ts encodeValueOfObjCType:"i" at:&iValue];
    // VERSION 6....
	[ts encodeObject:firstStrings];
	[ts encodeObject:secondStrings];
	[ts encodeObject:thirdStrings];
	[ts encodeObject:fourthStrings];
    // VERSION 7....
	[ts encodeArrayOfObjCType:"f" count:NEW_MAX_STAFF_SPACING at:&cSpacing];
}
/***************************************/

/*
 still need to be able to set the Clefs, the barlineTptes and the brace Types
 from the data
 Also, clefs need to be copied into the MiniPageView Array !!!
 */
/*************************/
- (void)readTemplate:(NSUnarchiver *)ts
{
    register int i;
    int iValue, version;
	CustomSpacing cSpacing;
    staffLabel *sLabel = &saveLabel;
    float fValue, distStaves, distSystem;
    int printReduction = 100;
    paperSelection = 0;
    orientation = NSPaperOrientationPortrait;
    [ts decodeValueOfObjCType:"i" at:&version];
    if (version == TEMPLATE_VERSION_2 || version == TEMPLATE_VERSION_3 || version == TEMPLATE_VERSION_4 || version == TEMPLATE_VERSION_5 || version == TEMPLATE_VERSION_6 || version == TEMPLATE_VERSION_7 || version == TEMPLATE_VERSION_8) {
		[ts decodeValueOfObjCType:"i" at:&iValue];
        paperSelection = iValue; // which paper menu item..
		[ts decodeValueOfObjCType:"i" at:&iValue];
        printReduction = iValue; // print percentage..
		[ts decodeValueOfObjCType:"i" at:&iValue];
        orientation = iValue; // which paper menu item..
		[ts decodeValueOfObjCType:"i" at:&iValue];
        [[pageDataOutlet cellAtRow:0 column:0] setIntValue:iValue];
        //		[ts decodeValueOfObjCType:"i" at:&iValue];			// NOT SURE ABOUT THIS....
        //      [numPagesOutlet setIntValue:iValue];
    }
    else {
        //		[ts decodeValueOfObjCType:"i" at:&iValue];
        [numPagesOutlet setIntValue:version];
    }
	[ts decodeValueOfObjCType:"f" at:&fValue];
    [[pageDataOutlet cellAtRow:0 column:0] setFloatValue:fValue];
    [ts decodeValueOfObjCType:"f" at:&fValue];
    [[pageDataOutlet cellAtRow:1 column:0] setFloatValue:fValue];
    for (i = 0; i < NUM_MARGINS; i++) {
        [ts decodeValueOfObjCType:"f" at:&fValue];
        [[pageMarginOutlet cellAtRow:i column:0] setFloatValue:fValue];
    }
    [ts decodeValueOfObjCType:"i" at:&iValue]; // will always be 24
    
    [printViewOutlet setPtSizeFloat:(float)iValue];
    
    [ts decodeValueOfObjCType:"i" at:&iValue];
    [mPSScrollOutlet setIntValue:iValue];
    [ts decodeValueOfObjCType:"i" at:&iValue];
    [sPSScrollOutlet setIntValue:iValue];
    [ts decodeValueOfObjCType:"i" at:&iValue];
    [sPPScrollOutlet setIntValue:iValue];
    [ts decodeValueOfObjCType:"i" at:&iValue];
    [numeratorOutlet setIntValue:iValue];
    [ts decodeValueOfObjCType:"i" at:&iValue];
    [denominatorOutlet setIntValue:iValue];
    [ts decodeValueOfObjCType:"i" at:&iValue];
    [keySigScrollOutlet setIntValue:iValue];
    [keySigViewOutlet setKeyTo:iValue];
    [ts decodeValueOfObjCType:"i" at:&iValue];
    [barlinesOutlet selectCellAtRow:iValue column:0];
    [ts decodeValueOfObjCType:"i" at:&iValue];
    [bracesOutlet selectCellAtRow:iValue column:0];
	if (version == TEMPLATE_VERSION_8) [self newReadAllClefs:ts];
	else [self readAllClefs:ts];
    [ts decodeValueOfObjCType:"i" at:&iValue];
    [eachStaffOutlet setState:iValue];
    [ts decodeValueOfObjCType:"i" at:&iValue];
    [entireSystemOutlet setState:iValue];
    [ts decodeValueOfObjCType:"i" at:&iValue];
    [[miniPageViewOutlet sPPFormOutlet] setIntValue:iValue];
    [ts decodeValueOfObjCType:"i" at:&iValue];
    [[miniPageViewOutlet sPSFormOutlet] setIntValue:iValue];
    [ts decodeValueOfObjCType:"i" at:&iValue];
    [[miniPageViewOutlet mPSFormOutlet] setIntValue:iValue];
    [ts decodeValueOfObjCType:"f" at:&distSystem];
    [[miniPageViewOutlet distSystemOutlet] setFloatValue:distSystem];
    [ts decodeValueOfObjCType:"f" at:&distStaves];
    [[miniPageViewOutlet distStavesOutlet] setFloatValue:distStaves];
	if (version == TEMPLATE_VERSION_8) {
		for (i = 0; i < NEW_MAX_STAVES; i++) {
			[ts decodeArrayOfObjCType:"c" count:sizeof(staffLabel) at:sLabel];
			[[firstLabelsOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithCString:(char *)sLabel encoding:NSUTF8StringEncoding]];
		}
		for (i = 0; i < NEW_MAX_STAVES-1; i++) {
			[ts decodeArrayOfObjCType:"c" count:sizeof(staffLabel) at:sLabel];
			[[secondLabelsOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithCString:(char *)sLabel encoding:NSUTF8StringEncoding]];
		}
		for (i = 0; i < NEW_MAX_BRACEDATA; i++) {
			[ts decodeValueOfObjCType:"i" at:&iValue];
			[[braceDataOutlet cellWithTag:i] setIntValue:iValue];
			[ts decodeValueOfObjCType:"i" at:&iValue];
			[[barlineDataOutlet cellWithTag:i] setIntValue:iValue];
		}
		[ts decodeValueOfObjCType:"i" at:&iValue];
		[systemDividers setState:iValue];
		[ts decodeValueOfObjCType:"i" at:&extraClef];
		[clefPopup1Outlet selectItemAtIndex:extraClef - FIRST_EXTENDED_CLEF];
		[clefPopup2Outlet selectItemAtIndex:extraClef - FIRST_EXTENDED_CLEF];
		for (i = 0; i < NEW_MAX_STAVES; i++) {
			[ts decodeArrayOfObjCType:"c" count:sizeof(staffLabel) at:sLabel];
		}
		for (i = 0; i < NEW_MAX_STAVES-1; i++) {
			[ts decodeArrayOfObjCType:"c" count:sizeof(staffLabel) at:sLabel];
		}
		[ts decodeValueOfObjCType:"i" at:&iValue];
		[useAbbreviatedStaffLabelsOutlet setState:iValue];
		[ts decodeValueOfObjCType:"i" at:&iValue];
		[indentFirstSystemOutlet setState:iValue];
		[ts decodeValueOfObjCType:"i" at:&iValue];
		[spatialScoreOutlet setState:iValue];
		firstStrings = [ts decodeObject];
		secondStrings = [ts decodeObject];
		thirdStrings = [ts decodeObject];
		fourthStrings = [ts decodeObject];
		for (i = 0; i < NEW_MAX_STAVES; i++) {
			[[firstLabelsOutlet cellAtRow:i column:0] setStringValue:[firstStrings objectAtIndex:i]];
			[[thirdLabelsOutlet cellAtRow:i column:0] setStringValue:[thirdStrings objectAtIndex:i]];
		}
		for (i = 0; i < NEW_MAX_STAVES - 1; i++) {
			[[secondLabelsOutlet cellAtRow:i column:0] setStringValue:[secondStrings objectAtIndex:i]];
			[[fourthLabelsOutlet cellAtRow:i column:0] setStringValue:[fourthStrings objectAtIndex:i]];
		}
		[ts decodeArrayOfObjCType:"f" count:NEW_MAX_STAFF_SPACING at:&cSpacing];
		for (i = 0; i < NEW_MAX_STAFF_SPACING; ++i) [[customStaffSpacingMatrix cellAtRow:i column:0] setFloatValue:cSpacing[i]];
	}
	else {
		for (i = 0; i < MAX_STAVES; i++) {
			[ts decodeArrayOfObjCType:"c" count:sizeof(staffLabel) at:sLabel];
			if (version != TEMPLATE_VERSION_6) [[firstLabelsOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithCString:(char *)sLabel encoding:NSUTF8StringEncoding]];
		}
		for (i = 0; i < MAX_STAVES-1; i++) {
			[ts decodeArrayOfObjCType:"c" count:sizeof(staffLabel) at:sLabel];
			if (version != TEMPLATE_VERSION_6) [[secondLabelsOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithCString:(char *)sLabel encoding:NSUTF8StringEncoding]];
		}
		for (i = 0; i < MAX_BRACEDATA; i++) {
			[ts decodeValueOfObjCType:"i" at:&iValue];
			[[braceDataOutlet cellWithTag:i] setIntValue:iValue];
			[ts decodeValueOfObjCType:"i" at:&iValue];
			[[barlineDataOutlet cellWithTag:i] setIntValue:iValue];
		}
		[ts decodeValueOfObjCType:"i" at:&iValue];
		[systemDividers setState:iValue];
		
		if (version == TEMPLATE_VERSION_3 || version == TEMPLATE_VERSION_4 || version == TEMPLATE_VERSION_5 || version == TEMPLATE_VERSION_6 || version == TEMPLATE_VERSION_7) {
			[ts decodeValueOfObjCType:"i" at:&extraClef];
			[clefPopup1Outlet selectItemAtIndex:extraClef - FIRST_EXTENDED_CLEF];
			[clefPopup2Outlet selectItemAtIndex:extraClef - FIRST_EXTENDED_CLEF];
		}
		if (version == TEMPLATE_VERSION_4 || version == TEMPLATE_VERSION_5 || version == TEMPLATE_VERSION_6 || version == TEMPLATE_VERSION_7) {
			for (i = 0; i < MAX_STAVES; i++) {
				[ts decodeArrayOfObjCType:"c" count:sizeof(staffLabel) at:sLabel];
				if (version == TEMPLATE_VERSION_4 || version == TEMPLATE_VERSION_5) [[thirdLabelsOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithCString:(char *)sLabel encoding:NSUTF8StringEncoding]];
			}
			for (i = 0; i < MAX_STAVES-1; i++) {
				[ts decodeArrayOfObjCType:"c" count:sizeof(staffLabel) at:sLabel];
				if (version == TEMPLATE_VERSION_4 || version == TEMPLATE_VERSION_5) [[fourthLabelsOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithCString:(char *)sLabel encoding:NSUTF8StringEncoding]];
			}
			[ts decodeValueOfObjCType:"i" at:&iValue];
			[useAbbreviatedStaffLabelsOutlet setState:iValue];
			[ts decodeValueOfObjCType:"i" at:&iValue];
			[indentFirstSystemOutlet setState:iValue];
		}
		if (version == TEMPLATE_VERSION_5 || version == TEMPLATE_VERSION_6 || version == TEMPLATE_VERSION_7) {
			[ts decodeValueOfObjCType:"i" at:&iValue];
			[spatialScoreOutlet setState:iValue];
		}
		if (version == TEMPLATE_VERSION_6 || version == TEMPLATE_VERSION_7) {
			firstStrings = [ts decodeObject];
			secondStrings = [ts decodeObject];
			thirdStrings = [ts decodeObject];
			fourthStrings = [ts decodeObject];
			for (i = 0; i < MAX_STAVES; i++) {
				[[firstLabelsOutlet cellAtRow:i column:0] setStringValue:[firstStrings objectAtIndex:i]];
				[[thirdLabelsOutlet cellAtRow:i column:0] setStringValue:[thirdStrings objectAtIndex:i]];
			}
			for (i = 0; i < MAX_STAVES - 1; i++) {
				[[secondLabelsOutlet cellAtRow:i column:0] setStringValue:[secondStrings objectAtIndex:i]];
				[[fourthLabelsOutlet cellAtRow:i column:0] setStringValue:[fourthStrings objectAtIndex:i]];
			}
			
		}
		if (version == TEMPLATE_VERSION_7) {
			[ts decodeArrayOfObjCType:"f" count:MAX_STAFF_SPACING at:&cSpacing];
			for (i = 0; i < MAX_STAFF_SPACING; ++i) [[customStaffSpacingMatrix cellAtRow:i column:0] setFloatValue:cSpacing[i]];
		}
		else {
			for (i = 0; i < MAX_STAFF_SPACING; ++i) [[customStaffSpacingMatrix cellAtRow:i column:0] setFloatValue:distStaves];
		}
	}
	[timeSigViewOutlet drawTS:self];
    [keySigViewOutlet display];
    
    /* SET PAPER AND SIZE */
    [paperOutlet selectItemAtIndex:paperSelection];
    [printDisplayOutlet setIntValue:printReduction];
    [printSlider setIntValue:printReduction / 2];
    if (orientation == NSPaperOrientationPortrait) {
        [portraitButton setState:YES];
        [landscapeButton setState:NO];
    }
    else {
        [portraitButton setState:NO];
        [landscapeButton setState:YES];
    }
    [self updatePageSize];
    [printViewOutlet setPtSizeFloat:((float)printReduction) * 24.0 / 100.0];
    [printViewOutlet display];
    
    [self transferAllClefs];
    
    
    [miniPageViewOutlet setDimensions];
    //    [miniPageViewOutlet fitOnPage:self];
    [[miniPageViewOutlet distSystemOutlet] setFloatValue:distSystem];
    [[miniPageViewOutlet distStavesOutlet] setFloatValue:distStaves];
    [[miniPageViewOutlet staffSlider] setIntValue:(distStaves * 2)];
    [[miniPageViewOutlet systemSlider] setIntValue:(distSystem * 2)];
    [miniPageViewOutlet drawMiniPage:self];
}
/*************************/
- (void)transferAllClefs
{
    [miniPageViewOutlet transferClef:[clefs1Outlet selectedTag] at:0];
    [miniPageViewOutlet transferClef:[clefs2Outlet selectedTag] at:1];
    [miniPageViewOutlet transferClef:[clefs3Outlet selectedTag] at:2];
    [miniPageViewOutlet transferClef:[clefs4Outlet selectedTag] at:3];
    [miniPageViewOutlet transferClef:[clefs5Outlet selectedTag] at:4];
    [miniPageViewOutlet transferClef:[clefs6Outlet selectedTag] at:5];
    [miniPageViewOutlet transferClef:[cClefs7Outlet selectedTag] at:6];
    [miniPageViewOutlet transferClef:[cClefs8Outlet selectedTag] at:7];
    [miniPageViewOutlet transferClef:[cClefs9Outlet selectedTag] at:8];
    [miniPageViewOutlet transferClef:[cClefs10Outlet selectedTag] at:9];
    [miniPageViewOutlet transferClef:[cClefs11Outlet selectedTag] at:10];
    [miniPageViewOutlet transferClef:[cClefs12Outlet selectedTag] at:11];
    [miniPageViewOutlet transferClef:[cClefs13Outlet selectedTag] at:12];
    [miniPageViewOutlet transferClef:[cClefs14Outlet selectedTag] at:13];
    [miniPageViewOutlet transferClef:[cClefs15Outlet selectedTag] at:14];
    [miniPageViewOutlet transferClef:[cClefs16Outlet selectedTag] at:15];
    [miniPageViewOutlet transferClef:[cClefs17Outlet selectedTag] at:16];
    [miniPageViewOutlet transferClef:[cClefs18Outlet selectedTag] at:17];
    [miniPageViewOutlet transferClef:[cClefs19Outlet selectedTag] at:18];
    [miniPageViewOutlet transferClef:[cClefs20Outlet selectedTag] at:19];
    [miniPageViewOutlet transferClef:[cClefs21Outlet selectedTag] at:20];
    [miniPageViewOutlet transferClef:[cClefs22Outlet selectedTag] at:21];
    [miniPageViewOutlet transferClef:[cClefs23Outlet selectedTag] at:22];
    [miniPageViewOutlet transferClef:[cClefs24Outlet selectedTag] at:23];
    [miniPageViewOutlet transferClef:[cClefs25Outlet selectedTag] at:24];
    [miniPageViewOutlet transferClef:[cClefs26Outlet selectedTag] at:25];
    [miniPageViewOutlet transferClef:[cClefs27Outlet selectedTag] at:26];
    [miniPageViewOutlet transferClef:[cClefs28Outlet selectedTag] at:27];
    [miniPageViewOutlet transferClef:[cClefs29Outlet selectedTag] at:28];
    [miniPageViewOutlet transferClef:[cClefs30Outlet selectedTag] at:29];
    [miniPageViewOutlet transferClef:[cClefs31Outlet selectedTag] at:30];
    [miniPageViewOutlet transferClef:[cClefs32Outlet selectedTag] at:31];
    [miniPageViewOutlet transferClef:[cClefs33Outlet selectedTag] at:32];
    [miniPageViewOutlet transferClef:[cClefs34Outlet selectedTag] at:33];
    [miniPageViewOutlet transferClef:[cClefs35Outlet selectedTag] at:34];
    [miniPageViewOutlet transferClef:[cClefs36Outlet selectedTag] at:35];
    [miniPageViewOutlet transferClef:[cClefs37Outlet selectedTag] at:36];
    [miniPageViewOutlet transferClef:[cClefs38Outlet selectedTag] at:37];
    [miniPageViewOutlet transferClef:[cClefs39Outlet selectedTag] at:38];
    [miniPageViewOutlet transferClef:[cClefs40Outlet selectedTag] at:39];
    [miniPageViewOutlet transferClef:[cClefs41Outlet selectedTag] at:40];
    [miniPageViewOutlet transferClef:[cClefs42Outlet selectedTag] at:41];
    [miniPageViewOutlet transferClef:[cClefs43Outlet selectedTag] at:42];
    [miniPageViewOutlet transferClef:[cClefs44Outlet selectedTag] at:43];
    [miniPageViewOutlet transferClef:[cClefs45Outlet selectedTag] at:44];
    [miniPageViewOutlet transferClef:[cClefs46Outlet selectedTag] at:45];
    [miniPageViewOutlet transferClef:[cClefs47Outlet selectedTag] at:46];
    [miniPageViewOutlet transferClef:[cClefs48Outlet selectedTag] at:47];
    [miniPageViewOutlet transferClef:[cClefs49Outlet selectedTag] at:48];
    [miniPageViewOutlet transferClef:[cClefs50Outlet selectedTag] at:49];
    [miniPageViewOutlet transferClef:[cClefs51Outlet selectedTag] at:50];
    [miniPageViewOutlet transferClef:[cClefs52Outlet selectedTag] at:51];
    [miniPageViewOutlet transferClef:[cClefs53Outlet selectedTag] at:52];
    [miniPageViewOutlet transferClef:[cClefs54Outlet selectedTag] at:53];
    [miniPageViewOutlet transferClef:[cClefs55Outlet selectedTag] at:54];
    [miniPageViewOutlet transferClef:[cClefs56Outlet selectedTag] at:55];
    [miniPageViewOutlet transferClef:[cClefs57Outlet selectedTag] at:56];
    [miniPageViewOutlet transferClef:[cClefs58Outlet selectedTag] at:57];
    [miniPageViewOutlet transferClef:[cClefs59Outlet selectedTag] at:58];
    [miniPageViewOutlet transferClef:[cClefs60Outlet selectedTag] at:59];
    [miniPageViewOutlet transferClef:[cClefs61Outlet selectedTag] at:60];
    [miniPageViewOutlet transferClef:[cClefs62Outlet selectedTag] at:61];
    [miniPageViewOutlet transferClef:[cClefs63Outlet selectedTag] at:62];
    [miniPageViewOutlet transferClef:[cClefs64Outlet selectedTag] at:63];
    [miniPageViewOutlet transferClef:[cClefs65Outlet selectedTag] at:64];
    [miniPageViewOutlet transferClef:[cClefs66Outlet selectedTag] at:65];
    [miniPageViewOutlet transferClef:[cClefs67Outlet selectedTag] at:66];
    [miniPageViewOutlet transferClef:[cClefs68Outlet selectedTag] at:67];
    [miniPageViewOutlet transferClef:[cClefs69Outlet selectedTag] at:68];
    [miniPageViewOutlet transferClef:[cClefs70Outlet selectedTag] at:69];
    [miniPageViewOutlet transferClef:[cClefs71Outlet selectedTag] at:70];
    [miniPageViewOutlet transferClef:[cClefs72Outlet selectedTag] at:71];
    [miniPageViewOutlet transferClef:[cClefs73Outlet selectedTag] at:72];
    [miniPageViewOutlet transferClef:[cClefs74Outlet selectedTag] at:73];
    [miniPageViewOutlet transferClef:[cClefs75Outlet selectedTag] at:74];
    [miniPageViewOutlet transferClef:[cClefs76Outlet selectedTag] at:75];
    [miniPageViewOutlet transferClef:[cClefs77Outlet selectedTag] at:76];
    [miniPageViewOutlet transferClef:[cClefs78Outlet selectedTag] at:77];
    [miniPageViewOutlet transferClef:[cClefs79Outlet selectedTag] at:78];
    [miniPageViewOutlet transferClef:[cClefs80Outlet selectedTag] at:79];
}
/*************************/
- (void)writeAllClefs:(NSArchiver *)ts
{
    int iValue;
    iValue = (int)[clefs1Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[clefs2Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[clefs3Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[clefs4Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[clefs5Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[clefs6Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs7Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs8Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs9Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs10Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs11Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs12Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs13Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs14Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs15Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs16Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs17Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs18Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs19Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs20Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs21Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs22Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs23Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs24Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs25Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs26Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs27Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs28Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs29Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs30Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs31Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs32Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs33Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs34Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs35Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs36Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs37Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs38Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs39Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs40Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs41Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs42Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs43Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs44Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs45Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs46Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs47Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs48Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs49Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs50Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs51Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs52Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs53Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs54Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs55Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs56Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs57Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs58Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs59Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs60Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs61Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs62Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs63Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs64Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs65Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs66Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs67Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs68Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs69Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs70Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs71Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs72Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs73Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs74Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs75Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs76Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs77Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs78Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs79Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[cClefs80Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
	iValue = (int)[brace1Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace2Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace3Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace4Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace5Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace6Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace7Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace8Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace9Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace10Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace11Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace12Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace13Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace14Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace15Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace16Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace17Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace18Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace19Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace20Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace21Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace22Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace23Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace24Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace25Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace26Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace27Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace28Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
	iValue = (int)[brace29Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace30Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace31Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace32Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace33Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace34Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace35Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace36Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace37Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace38Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace39Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace40Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace41Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace42Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace43Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace44Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace45Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace46Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace47Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace48Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace49Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace50Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace51Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace52Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace53Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace54Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace55Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[brace56Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
	
	iValue = (int)[barline1Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline2Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline3Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline4Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline5Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline6Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline7Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline8Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline9Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline10Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline11Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline12Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline13Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline14Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline15Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline16Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline17Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline18Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline19Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline20Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline21Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline22Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline23Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline24Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline25Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline26Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline27Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline28Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
	iValue = (int)[barline29Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline30Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline31Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline32Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline33Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline34Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline35Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline36Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline37Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline38Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline39Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline40Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline41Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline42Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline43Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline44Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline45Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline46Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline47Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline48Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline49Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline50Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline51Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline52Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline53Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline54Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline55Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
    iValue = (int)[barline56Outlet selectedTag];
    [ts encodeValueOfObjCType:"i" at:&iValue];
}
- (void)readAllClefs:(NSUnarchiver *)ts
{
    int iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [clefs1Outlet selectCellAtRow:0 column:iValue];
    [cClefs1Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [clefs2Outlet selectCellAtRow:0 column:iValue];
    [cClefs2Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [clefs3Outlet selectCellAtRow:0 column:iValue];
    [cClefs3Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [clefs4Outlet selectCellAtRow:0 column:iValue];
    [cClefs4Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [clefs5Outlet selectCellAtRow:0 column:iValue];
    [cClefs5Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [clefs6Outlet selectCellAtRow:0 column:iValue];
    [cClefs6Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs7Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs8Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs9Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs10Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs11Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs12Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs13Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs14Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs15Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs16Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs17Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs18Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs19Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs20Outlet selectCellAtRow:0 column:iValue];
	[ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs21Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs22Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs23Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs24Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs25Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs26Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs27Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs28Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs29Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs30Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs31Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs32Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs33Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs34Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs35Outlet selectCellAtRow:0 column:iValue];
	[ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs36Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs37Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs38Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs39Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs40Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace1Outlet selectCellAtRow:0 column:iValue];
    braceType[0] = iValue;   /* CONTINUE DOWN THROUGHOUT  */
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace2Outlet selectCellAtRow:0 column:iValue];
    braceType[1] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace3Outlet selectCellAtRow:0 column:iValue];
    braceType[2] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace4Outlet selectCellAtRow:0 column:iValue];
    braceType[3] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace5Outlet selectCellAtRow:0 column:iValue];
    braceType[4] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace6Outlet selectCellAtRow:0 column:iValue];
    braceType[5] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace7Outlet selectCellAtRow:0 column:iValue];
    braceType[6] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace8Outlet selectCellAtRow:0 column:iValue];
    braceType[7] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace9Outlet selectCellAtRow:0 column:iValue];
    braceType[8] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace10Outlet selectCellAtRow:0 column:iValue];
    braceType[9] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace11Outlet selectCellAtRow:0 column:iValue];
    braceType[10] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace12Outlet selectCellAtRow:0 column:iValue];
    braceType[11] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace13Outlet selectCellAtRow:0 column:iValue];
    braceType[12] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace14Outlet selectCellAtRow:0 column:iValue];
    braceType[13] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace15Outlet selectCellAtRow:0 column:iValue];
    braceType[14] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace16Outlet selectCellAtRow:0 column:iValue];
    braceType[15] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace17Outlet selectCellAtRow:0 column:iValue];
    braceType[16] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace18Outlet selectCellAtRow:0 column:iValue];
    braceType[17] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace19Outlet selectCellAtRow:0 column:iValue];
    braceType[18] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace20Outlet selectCellAtRow:0 column:iValue];
    braceType[19] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace21Outlet selectCellAtRow:0 column:iValue];
    braceType[20] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace22Outlet selectCellAtRow:0 column:iValue];
    braceType[21] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace23Outlet selectCellAtRow:0 column:iValue];
    braceType[22] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace24Outlet selectCellAtRow:0 column:iValue];
    braceType[23] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace25Outlet selectCellAtRow:0 column:iValue];
    braceType[24] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace26Outlet selectCellAtRow:0 column:iValue];
    braceType[25] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace27Outlet selectCellAtRow:0 column:iValue];
    braceType[26] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace28Outlet selectCellAtRow:0 column:iValue];
    braceType[27] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline1Outlet selectCellAtRow:0 column:iValue];
    barlineType[0] = iValue;   /* CONTINUE DOWN THROUGHOUT  */
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline2Outlet selectCellAtRow:0 column:iValue];
    barlineType[1] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline3Outlet selectCellAtRow:0 column:iValue];
    barlineType[2] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline4Outlet selectCellAtRow:0 column:iValue];
    barlineType[3] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline5Outlet selectCellAtRow:0 column:iValue];
    barlineType[4] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline6Outlet selectCellAtRow:0 column:iValue];
    barlineType[5] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline7Outlet selectCellAtRow:0 column:iValue];
    barlineType[6] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline8Outlet selectCellAtRow:0 column:iValue];
    barlineType[7] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline9Outlet selectCellAtRow:0 column:iValue];
    barlineType[8] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline10Outlet selectCellAtRow:0 column:iValue];
    barlineType[9] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline11Outlet selectCellAtRow:0 column:iValue];
    barlineType[10] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline12Outlet selectCellAtRow:0 column:iValue];
    barlineType[11] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline13Outlet selectCellAtRow:0 column:iValue];
    barlineType[12] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline14Outlet selectCellAtRow:0 column:iValue];
    barlineType[13] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
	[barline15Outlet selectCellAtRow:0 column:iValue];
	barlineType[14] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline16Outlet selectCellAtRow:0 column:iValue];
	barlineType[15] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline17Outlet selectCellAtRow:0 column:iValue];
	barlineType[16] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline18Outlet selectCellAtRow:0 column:iValue];
	barlineType[17] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline19Outlet selectCellAtRow:0 column:iValue];
	barlineType[18] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline20Outlet selectCellAtRow:0 column:iValue];
	barlineType[19] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline21Outlet selectCellAtRow:0 column:iValue];
	barlineType[20] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline22Outlet selectCellAtRow:0 column:iValue];
	barlineType[21] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline23Outlet selectCellAtRow:0 column:iValue];
	barlineType[22] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline24Outlet selectCellAtRow:0 column:iValue];
	barlineType[23] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline25Outlet selectCellAtRow:0 column:iValue];
	barlineType[24] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline26Outlet selectCellAtRow:0 column:iValue];
	barlineType[25] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline27Outlet selectCellAtRow:0 column:iValue];
	barlineType[26] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline28Outlet selectCellAtRow:0 column:iValue];
	barlineType[27] = iValue;
}
/***********************************/

/***********************************/
- (void)setDocumentPaperSize:(id)sender
{
    paperSelection = (int)[sender selectedTag];
    [self updatePageSize];
    [miniPageViewOutlet setDimensions];  // adjust the scale....
}
/***********************************/
- (void)updatePageSize
{
    float mDiv = measureDiv[measurementUnit];
    int value;
	if (paperSelection == CUSTOMSIZE) {
		paperWidthArray[paperSelection] = (int)([self customSizeWidth] * 72.0);
		paperHeightArray[paperSelection] = (int)([self customSizeHeight] * 72.0);
	}
    value = (orientation == NSPaperOrientationPortrait ?
             paperWidthArray[paperSelection] : paperHeightArray[paperSelection]);
    float perc = [printSlider intValue] * 2.0 / 100.0;
    paperSize.width = (float)value;
    [[pageDataOutlet cellAtRow:0 column:0] setFloatValue:quarterRound(((float)value/perc) / mDiv)];
    value = (orientation == NSPaperOrientationPortrait ?
			 paperHeightArray[paperSelection] : paperWidthArray[paperSelection]);
    paperSize.height = (float)value;
    [[pageDataOutlet cellAtRow:1 column:0] setFloatValue:quarterRound(((float)value/perc) / mDiv)];
}
/***********************************/
- (void)setPrintSize:sender
{
    int value = [sender intValue] * 2;
    [printDisplayOutlet setIntValue:value];
    [self updatePageSize];
    [printViewOutlet setPtSizeFloat:((float)value) * 24.0 / 100.0];
    [miniPageViewOutlet setDimensions];
    [printViewOutlet display];
}
/***********************************/
- (void)setPaperOrientation:sender
{
    orientation = (int)[sender selectedTag];
    if (orientation == NSPaperOrientationPortrait) {
        [portraitButton setState:YES];
        [landscapeButton setState:NO];
    }
    else {
        [portraitButton setState:NO];
        [landscapeButton setState:YES];
    }
    [self updatePageSize];
    [miniPageViewOutlet changeDimensions:self];
}
/***********************************/
- (int)paperOrientation
{
    return orientation;
}
/***********************************/
- (NSSize)paperSize
{
    return paperSize;
}
/***********************************/
- (void)setSizeAndOrientationWith:(NSPrintInfo *)pInfo
{
    NSSize size;
    float fValue;
    if ([pInfo orientation] == NSPaperOrientationPortrait) {
        orientation = NSPaperOrientationPortrait;
        [portraitButton setState:YES];
        [landscapeButton setState:NO];
    }
    else {
        orientation = NSPaperOrientationLandscape;
        [landscapeButton setState:YES];
        [portraitButton setState:NO];
    }
    size = [pInfo paperSize];
    if ([pInfo orientation] == NSPaperOrientationPortrait) {
        if (size.width == 612.0 && size.height == 792.0) [paperOutlet selectItemAtIndex:US_LETTER];
        else if (size.width == 612.0 && size.height == 1008.0) [paperOutlet selectItemAtIndex:US_LEGAL];
        else if (size.width == 792.0 && size.height == 1224.0) [paperOutlet selectItemAtIndex:TABLOID_PAPER];
        else if (size.width == 1224.0 && size.height == 792.0) [paperOutlet selectItemAtIndex:LEDGER_PAPER];
        else if (size.width == 522.0 && size.height == 756.0) [paperOutlet selectItemAtIndex:EXECUTIVE_PAPER];
        else if (size.width == 842.0 && size.height == 1224.0) [paperOutlet selectItemAtIndex:UNIVERSAL_PAPER];
        else if (size.width == 842.0 && size.height == 1191.0) [paperOutlet selectItemAtIndex:A3_PAPER];
        else if (size.width == 595.0 && size.height == 842.0) [paperOutlet selectItemAtIndex:A4_PAPER];
        else if (size.width == 420.0 && size.height == 595.0) [paperOutlet selectItemAtIndex:A5_PAPER];
        else if (size.width == 298.0 && size.height == 420.0) [paperOutlet selectItemAtIndex:A6_PAPER];
    	else if (size.width == 1032.0 && size.height == 1460.0) [paperOutlet selectItemAtIndex:B3_PAPER];
        else if (size.width == 729.0 && size.height == 1032.0) [paperOutlet selectItemAtIndex:B4_PAPER];
        else if (size.width == 516.0 && size.height == 729.0) [paperOutlet selectItemAtIndex:B5_PAPER];
        else if (size.width == 516.0 && size.height == 363.0) [paperOutlet selectItemAtIndex:B6_PAPER];
        else if (size.width == 649.0 && size.height == 1008.0) [paperOutlet selectItemAtIndex:C3_PAPER];
        else if (size.width == 279.0 && size.height == 639.0) [paperOutlet selectItemAtIndex:C4_PAPER];
        else if (size.width == 459.0 && size.height == 649.0) [paperOutlet selectItemAtIndex:C5_PAPER];
        else if (size.width == 684.0 && size.height == 900.0) [paperOutlet selectItemAtIndex:CMC_MUSIC];
        else if (size.width == 792.0 && size.height == 1080.0) [paperOutlet selectItemAtIndex:CMC_MUSIC2];
        else [paperOutlet selectItemAtIndex:US_LETTER];
    }
    else {
        if (size.width == 792.0 && size.height == 612.0) [paperOutlet selectItemAtIndex:US_LETTER];
        else if (size.width == 1008.0 && size.height == 612.0) [paperOutlet selectItemAtIndex:US_LEGAL];
        else if (size.width == 1224.0 && size.height == 792.0) [paperOutlet selectItemAtIndex:TABLOID_PAPER];
        else if (size.width == 792.0 && size.height == 1224.0) [paperOutlet selectItemAtIndex:LEDGER_PAPER];
        else if (size.width == 756.0 && size.height == 522.0) [paperOutlet selectItemAtIndex:EXECUTIVE_PAPER];
        else if (size.width == 1224.0 && size.height == 842.0) [paperOutlet selectItemAtIndex:UNIVERSAL_PAPER];
        else if (size.width == 1191.0 && size.height == 842.0) [paperOutlet selectItemAtIndex:A3_PAPER];
        else if (size.width == 842.0 && size.height == 595.0) [paperOutlet selectItemAtIndex:A4_PAPER];
        else if (size.width == 595.0 && size.height == 420.0) [paperOutlet selectItemAtIndex:A5_PAPER];
        else if (size.width == 420.0 && size.height == 298.0) [paperOutlet selectItemAtIndex:A6_PAPER];
    	else if (size.width == 1460.0 && size.height == 1032.0) [paperOutlet selectItemAtIndex:B3_PAPER];
		else if (size.width == 1032.0 && size.height == 729.0) [paperOutlet selectItemAtIndex:B4_PAPER];
		else if (size.width == 729.0 && size.height == 516.0) [paperOutlet selectItemAtIndex:B5_PAPER];
		else if (size.width == 363.0 && size.height == 516.0) [paperOutlet selectItemAtIndex:B6_PAPER];
		else if (size.width == 1008.0 && size.height == 649.0) [paperOutlet selectItemAtIndex:C3_PAPER];
		else if (size.width == 639.0 && size.height == 279.0) [paperOutlet selectItemAtIndex:C4_PAPER];
		else if (size.width == 649.0 && size.height == 459.0) [paperOutlet selectItemAtIndex:C5_PAPER];
        else if (size.width == 900.0 && size.height == 684.0) [paperOutlet selectItemAtIndex:CMC_MUSIC];
        else if (size.width == 1080.0 && size.height == 792.0) [paperOutlet selectItemAtIndex:CMC_MUSIC2];
        else [paperOutlet selectItemAtIndex:US_LETTER];
    }
    fValue = [[[pInfo dictionary] objectForKey:NSPrintScalingFactor] floatValue];
    [printDisplayOutlet setIntValue:iRound(fValue * 100.0)];
    [printSlider setIntValue:iRound(fValue * 50.0)];
}
/**************************************/
- (id)printDisplayOutlet { return printDisplayOutlet; }
/**************************************/
- (void)awakeFromNib
{
	[self buildPopup:clefPopup1Outlet];
	[clefPopup1Outlet selectItemAtIndex:0];
	[self buildPopup:clefPopup2Outlet];
	[clefPopup2Outlet selectItemAtIndex:0];
	[self revert:self];
	[self loadMenuItems];
}
/**************************************/
- (void)clefMenuSelected:(id)sender
{
	extraClef = (int)[(NSButton *)sender tag];
	[clefPopup1Outlet selectItemAtIndex:extraClef - FIRST_EXTENDED_CLEF];
	[clefPopup2Outlet selectItemAtIndex:extraClef - FIRST_EXTENDED_CLEF];
	if ([clefs1Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:0];
	if ([clefs2Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:1];
	if ([clefs3Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:2];
	if ([clefs4Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:3];
	if ([clefs5Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:4];
	if ([clefs6Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:5];
	if ([cClefs7Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:6];
	if ([cClefs8Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:7];
	if ([cClefs9Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:8];
	if ([cClefs10Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:9];
	if ([cClefs11Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:10];
	if ([cClefs12Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:11];
	if ([cClefs13Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:12];
	if ([cClefs14Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:13];
	if ([cClefs15Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:14];
	if ([cClefs16Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:15];
	if ([cClefs17Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:16];
	if ([cClefs18Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:17];
	if ([cClefs19Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:18];
	if ([cClefs20Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:19];
	if ([cClefs21Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:20];
	if ([cClefs22Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:21];
	if ([cClefs23Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:22];
	if ([cClefs24Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:23];
	if ([cClefs25Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:24];
	if ([cClefs26Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:25];
	if ([cClefs27Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:26];
	if ([cClefs28Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:27];
	if ([cClefs29Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:28];
	if ([cClefs30Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:29];
	if ([cClefs31Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:30];
	if ([cClefs32Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:31];
	if ([cClefs33Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:32];
	if ([cClefs34Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:33];
	if ([cClefs35Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:34];
	if ([cClefs36Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:35];
	if ([cClefs37Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:36];
	if ([cClefs38Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:37];
	if ([cClefs39Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:38];
	if ([cClefs40Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:39];
	if ([cClefs41Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:40];
	if ([cClefs42Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:41];
	if ([cClefs43Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:42];
	if ([cClefs44Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:43];
	if ([cClefs45Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:44];
	if ([cClefs46Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:45];
	if ([cClefs47Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:46];
	if ([cClefs48Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:47];
	if ([cClefs49Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:48];
	if ([cClefs50Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:49];
	if ([cClefs51Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:50];
	if ([cClefs52Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:51];
	if ([cClefs53Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:52];
	if ([cClefs54Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:53];
	if ([cClefs55Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:54];
	if ([cClefs56Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:55];
	if ([cClefs57Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:56];
	if ([cClefs58Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:57];
	if ([cClefs59Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:58];
	if ([cClefs60Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:59];
	if ([cClefs61Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:60];
	if ([cClefs62Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:61];
	if ([cClefs63Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:62];
	if ([cClefs64Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:63];
	if ([cClefs65Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:64];
	if ([cClefs66Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:65];
	if ([cClefs67Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:66];
	if ([cClefs68Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:67];
	if ([cClefs69Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:68];
	if ([cClefs70Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:69];
	if ([cClefs71Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:70];
	if ([cClefs72Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:71];
	if ([cClefs73Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:72];
	if ([cClefs74Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:73];
	if ([cClefs75Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:74];
	if ([cClefs76Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:75];
	if ([cClefs77Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:76];
	if ([cClefs78Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:77];
	if ([cClefs79Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:78];
	if ([cClefs80Outlet selectedTag] == FIRST_EXTENDED_CLEF)
		[miniPageViewOutlet transferClef:FIRST_EXTENDED_CLEF at:79];
	[miniPageViewOutlet display];
}
/**************************************/
- (int)extraClef
{
	return extraClef;
}
/**************************************/
- (void)buildPopup:(NSPopUpButton *)theMenu
{
	NSMenuItem *mi;
	NSImage *n;
	[theMenu setFrameSize:NSMakeSize(46.0,50.0)];
	n = [NSImage imageNamed:@"clefMenu0.tif"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
	[theMenu removeAllItems];
	n = [NSImage imageNamed:@"clefMenu8.tiff"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTag:8];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
	n = [NSImage imageNamed:@"clefMenu9.tiff"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTag:9];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
	n = [NSImage imageNamed:@"clefMenu10.tiff"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTag:10];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
	n = [NSImage imageNamed:@"clefMenu11.tiff"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTag:11];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
	n = [NSImage imageNamed:@"clefMenu12.tiff"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTag:12];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
	n = [NSImage imageNamed:@"clefMenu13.tiff"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTag:13];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
	n = [NSImage imageNamed:@"clefMenu14.tiff"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTag:14];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
	n = [NSImage imageNamed:@"clefMenu15.tiff"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTag:15];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
	n = [NSImage imageNamed:@"clefMenu16.tiff"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTag:16];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
	n = [NSImage imageNamed:@"clefMenu17.tiff"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTag:17];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
	n = [NSImage imageNamed:@"clefMenu18"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTag:18];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
	n = [NSImage imageNamed:@"clefMenu19"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTag:19];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
	n = [NSImage imageNamed:@"clefMenu20"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTag:20];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
	n = [NSImage imageNamed:@"clefMenu21"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTag:21];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
	n = [NSImage imageNamed:@"clefMenu22"];
	mi = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(clefMenuSelected:) keyEquivalent:@""];
	[mi setImage:n];
	[mi setTag:22];
	[mi setTarget:self];
	[[theMenu menu] addItem:mi];
}
/**************************************/
- (void)doTemplateMenu:(id)sender
{
	if ([sender representedObject]) {
		[controllerOutlet readTemplatePath:[sender representedObject]];
		[self transferCustomData];
		[miniPageViewOutlet display];
	}
}
/**************************************/
- (NSArray *)templateFiles
{
	BOOL isDir, valid;
	NSFileManager *mgr = [NSFileManager defaultManager];
	NSMutableDictionary *pathDict = [NSMutableDictionary dictionary];
	NSString *searchPath = @"/Library/Application Support/NoteAbilityPro/NoteAbilityTemplates";
	id iterator;
	NSDirectoryEnumerator *dirEnum = [mgr enumeratorAtPath:searchPath];
	id file;
	while (file = [dirEnum nextObject])
	{
		valid = [mgr fileExistsAtPath:[searchPath stringByAppendingFormat:@"/%@", file] isDirectory:&isDir];
		if (valid && isDir) {
		}
		
		if ([[file pathExtension] isEqualToString:@"nt"])
		{
			NSString *filePath = [searchPath stringByAppendingFormat:@"/%@", file];
			[pathDict setObject:filePath forKey:file];
		}
	}
	
    // now sort the dictionary keys and build the result array
    //	NSArray *sortedFilenames = [[pathDict allKeys] sortedArrayUsingSelector:@selector(caseInsensitiveCompare:)];
	
	NSMutableArray *userPresets = [NSMutableArray array];
    //	NSEnumerator *fileEnum = [sortedFilenames objectEnumerator];
	NSEnumerator *fileEnum = [[pathDict allKeys] objectEnumerator];
	
	while (iterator = [fileEnum nextObject])
	{
		[userPresets addObject:[pathDict objectForKey:iterator]];
	}
	return userPresets;
}
/********************/
- (void)loadMenuItems
{
	[templateMenu removeAllItems];
	NSMenu *menu = [templateMenu menu];
	NSEnumerator *objEnum;
	NSMenuItem *newItem;
	NSArray *menuArray = [self templateFiles];
	newItem = [menu addItemWithTitle:@"Templates" action:NULL keyEquivalent:@""];
	[newItem setTag:0];
	objEnum = [menuArray objectEnumerator];
	id presetPath;
	while (presetPath = [objEnum nextObject])
	{
		[self buildMenu:presetPath :menu];
	}
}
#define TOTAL_TEMPLATE_PATH 7
#define MIN_TEMPLATE_PATH 5
#define LAST_TEMPLATE_PATH 2
/********************/
- (void)buildMenu:(NSString *)presetPath :(NSMenu *)menu
{
	register int i;
	SEL action = [templateMenu action];
	NSMenuItem	*newItem;
	NSMenu *newMenu;
	NSString *subName;
	NSString *filename = [[presetPath lastPathComponent] stringByDeletingPathExtension];
	NSArray *pathComponents = [presetPath pathComponents];
	NSMenu *lastMenu = menu;
	if ([pathComponents count] >= TOTAL_TEMPLATE_PATH) {
		for (i = MIN_TEMPLATE_PATH; i < [pathComponents count] - 1; i++) {
			subName = [pathComponents objectAtIndex:i];
			newItem = [menu itemWithTitle:subName];
			if (!newItem) {
				newItem = [[NSMenuItem alloc] initWithTitle:subName action:NULL keyEquivalent:@""];
				newMenu = [[NSMenu alloc] initWithTitle:subName];
				[newItem setSubmenu:newMenu];
				[lastMenu addItem:newItem];
				lastMenu = newMenu;
			}
			else {
				lastMenu = [newItem submenu];
			}
			if (i == [pathComponents count] - LAST_TEMPLATE_PATH) {
				newItem = [lastMenu addItemWithTitle:filename action:action keyEquivalent:@""];
				[newItem setRepresentedObject:presetPath];
				[newItem setTarget:self];
			}
		}
	}
	else {
		newItem = [lastMenu addItemWithTitle:filename action:action keyEquivalent:@""];
		[newItem setRepresentedObject:presetPath];
		[newItem setTarget:self];
		
	}
}
/********************/
- (void)copyLabelsRight:(id)sender
{
    register int i;
    for (i = 0; i < NEW_MAX_STAVES; i++) {
        [[firstLabelsOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithString:[[thirdLabelsOutlet cellAtRow:i column:0] stringValue]]];
	}
    for (i = 0; i < NEW_MAX_STAVES-1; i++) {
        [[secondLabelsOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithString:[[fourthLabelsOutlet cellAtRow:i column:0] stringValue]]];
	}
}
/********************/
- (void)copyLabelsLeft:(id)sender
{
    register int i;
    for (i = 0; i < NEW_MAX_STAVES; i++) {
        [[thirdLabelsOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithString:[[firstLabelsOutlet cellAtRow:i column:0] stringValue]]];
	}
    for (i = 0; i < NEW_MAX_STAVES-1; i++) {
        [[fourthLabelsOutlet cellAtRow:i column:0] setStringValue:[NSString stringWithString:[[secondLabelsOutlet cellAtRow:i column:0] stringValue]]];
	}
}
/********************/
static int rememberMeasures = 3;
static int rememberNum = 4;
static int rememberDenom = 2;
/********************/
- (void)createSpatialScore:(id)sender
{
	if ([(NSButton *)sender state]) {
		rememberMeasures = [mPSScrollOutlet intValue];
		rememberNum = [numeratorOutlet intValue];
		rememberDenom = [denominatorOutlet intValue];
		[numeratorOutlet setIntValue:1];
		[denominatorOutlet setIntValue:2];
		[mPSScrollOutlet setIntValue:10];
		[[miniPageViewOutlet mPSFormOutlet] setIntValue:10];
	}
	else {
		[numeratorOutlet setIntValue:rememberNum];
		[denominatorOutlet setIntValue:rememberDenom];
		[mPSScrollOutlet setIntValue:rememberMeasures];
		[[miniPageViewOutlet mPSFormOutlet] setIntValue:rememberMeasures];
	}
	[[miniPageViewOutlet mPSFormOutlet] setIntValue:[mPSScrollOutlet intValue]];
    [timeSigViewOutlet drawTS:self];
	[miniPageViewOutlet drawMiniPage:self];
}
/*************************/
- (BOOL)isSpatialScore { return [(NSButton *)spatialScoreOutlet state]; }
- (float)customSizeWidth { return (POINTS_PER_INCH / measureDiv[measurementUnit]) * [[customSizeMatrix cellAtRow:0 column:0] floatValue]; }
- (float)customSizeHeight { return (POINTS_PER_INCH / measureDiv[measurementUnit]) * [[customSizeMatrix cellAtRow:0 column:1] floatValue]; }
/*************************/
- (void)newReadAllClefs:(NSUnarchiver *)ts
{
    int iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [clefs1Outlet selectCellAtRow:0 column:iValue];
    [cClefs1Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [clefs2Outlet selectCellAtRow:0 column:iValue];
    [cClefs2Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [clefs3Outlet selectCellAtRow:0 column:iValue];
    [cClefs3Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [clefs4Outlet selectCellAtRow:0 column:iValue];
    [cClefs4Outlet selectCellAtRow:0 column:iValue];
	[ts decodeValueOfObjCType:"i"at:&iValue];
    [clefs5Outlet selectCellAtRow:0 column:iValue];
    [cClefs5Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [clefs6Outlet selectCellAtRow:0 column:iValue];
    [cClefs6Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs7Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs8Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs9Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs10Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs11Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs12Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs13Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs14Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs15Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs16Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs17Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs18Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs19Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs20Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs21Outlet selectCellAtRow:0 column:iValue];
	[ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs22Outlet selectCellAtRow:0 column:iValue];
	[ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs23Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs24Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs25Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs26Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs27Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs28Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs29Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs30Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs31Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs32Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs33Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs34Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs35Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs36Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs37Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs38Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs39Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs40Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs41Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs42Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs43Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs44Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs45Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs46Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs47Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs48Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs49Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs50Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs51Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs52Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs53Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs54Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs55Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs56Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs57Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs58Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs59Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs60Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs61Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs62Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs63Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs64Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs65Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs66Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs67Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs68Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs69Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs70Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs71Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs72Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs73Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs74Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs75Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs76Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs77Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs78Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs79Outlet selectCellAtRow:0 column:iValue];
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [cClefs80Outlet selectCellAtRow:0 column:iValue];
	
	
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace1Outlet selectCellAtRow:0 column:iValue];
    braceType[0] = iValue;   /* CONTINUE DOWN THROUGHOUT  */
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace2Outlet selectCellAtRow:0 column:iValue];
    braceType[1] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace3Outlet selectCellAtRow:0 column:iValue];
    braceType[2] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace4Outlet selectCellAtRow:0 column:iValue];
    braceType[3] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace5Outlet selectCellAtRow:0 column:iValue];
    braceType[4] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace6Outlet selectCellAtRow:0 column:iValue];
    braceType[5] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace7Outlet selectCellAtRow:0 column:iValue];
    braceType[6] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace8Outlet selectCellAtRow:0 column:iValue];
    braceType[7] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace9Outlet selectCellAtRow:0 column:iValue];
    braceType[8] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace10Outlet selectCellAtRow:0 column:iValue];
    braceType[9] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace11Outlet selectCellAtRow:0 column:iValue];
    braceType[10] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace12Outlet selectCellAtRow:0 column:iValue];
    braceType[11] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace13Outlet selectCellAtRow:0 column:iValue];
    braceType[12] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace14Outlet selectCellAtRow:0 column:iValue];
    braceType[13] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace15Outlet selectCellAtRow:0 column:iValue];
    braceType[14] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace16Outlet selectCellAtRow:0 column:iValue];
    braceType[15] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace17Outlet selectCellAtRow:0 column:iValue];
    braceType[16] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace18Outlet selectCellAtRow:0 column:iValue];
    braceType[17] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace19Outlet selectCellAtRow:0 column:iValue];
    braceType[18] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace20Outlet selectCellAtRow:0 column:iValue];
    braceType[19] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace21Outlet selectCellAtRow:0 column:iValue];
    braceType[20] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace22Outlet selectCellAtRow:0 column:iValue];
    braceType[21] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace23Outlet selectCellAtRow:0 column:iValue];
    braceType[22] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace24Outlet selectCellAtRow:0 column:iValue];
    braceType[23] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace25Outlet selectCellAtRow:0 column:iValue];
    braceType[24] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace26Outlet selectCellAtRow:0 column:iValue];
    braceType[25] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace27Outlet selectCellAtRow:0 column:iValue];
    braceType[26] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace28Outlet selectCellAtRow:0 column:iValue];
    braceType[27] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace29Outlet selectCellAtRow:0 column:iValue];
    braceType[28] = iValue;   /* CONTINUE DOWN THROUGHOUT  */
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace30Outlet selectCellAtRow:0 column:iValue];
    braceType[29] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace31Outlet selectCellAtRow:0 column:iValue];
    braceType[30] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace32Outlet selectCellAtRow:0 column:iValue];
    braceType[31] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace33Outlet selectCellAtRow:0 column:iValue];
    braceType[32] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace34Outlet selectCellAtRow:0 column:iValue];
    braceType[33] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace35Outlet selectCellAtRow:0 column:iValue];
    braceType[34] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace36Outlet selectCellAtRow:0 column:iValue];
    braceType[35] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace37Outlet selectCellAtRow:0 column:iValue];
    braceType[36] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace38Outlet selectCellAtRow:0 column:iValue];
    braceType[37] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace39Outlet selectCellAtRow:0 column:iValue];
    braceType[38] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace40Outlet selectCellAtRow:0 column:iValue];
    braceType[39] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace41Outlet selectCellAtRow:0 column:iValue];
    braceType[40] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace42Outlet selectCellAtRow:0 column:iValue];
    braceType[41] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace43Outlet selectCellAtRow:0 column:iValue];
    braceType[42] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace44Outlet selectCellAtRow:0 column:iValue];
    braceType[43] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace45Outlet selectCellAtRow:0 column:iValue];
    braceType[44] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace46Outlet selectCellAtRow:0 column:iValue];
    braceType[45] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace47Outlet selectCellAtRow:0 column:iValue];
    braceType[46] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace48Outlet selectCellAtRow:0 column:iValue];
    braceType[47] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace49Outlet selectCellAtRow:0 column:iValue];
    braceType[48] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace50Outlet selectCellAtRow:0 column:iValue];
    braceType[49] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace51Outlet selectCellAtRow:0 column:iValue];
    braceType[50] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace52Outlet selectCellAtRow:0 column:iValue];
    braceType[51] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace53Outlet selectCellAtRow:0 column:iValue];
    braceType[52] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace54Outlet selectCellAtRow:0 column:iValue];
    braceType[53] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace55Outlet selectCellAtRow:0 column:iValue];
    braceType[54] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [brace56Outlet selectCellAtRow:0 column:iValue];
    braceType[55] = iValue;
	
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline1Outlet selectCellAtRow:0 column:iValue];
    barlineType[0] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline2Outlet selectCellAtRow:0 column:iValue];
    barlineType[1] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline3Outlet selectCellAtRow:0 column:iValue];
    barlineType[2] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline4Outlet selectCellAtRow:0 column:iValue];
    barlineType[3] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline5Outlet selectCellAtRow:0 column:iValue];
    barlineType[4] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline6Outlet selectCellAtRow:0 column:iValue];
    barlineType[5] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline7Outlet selectCellAtRow:0 column:iValue];
    barlineType[6] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline8Outlet selectCellAtRow:0 column:iValue];
    barlineType[7] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline9Outlet selectCellAtRow:0 column:iValue];
    barlineType[8] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline10Outlet selectCellAtRow:0 column:iValue];
    barlineType[9] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline11Outlet selectCellAtRow:0 column:iValue];
    barlineType[10] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline12Outlet selectCellAtRow:0 column:iValue];
    barlineType[11] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline13Outlet selectCellAtRow:0 column:iValue];
    barlineType[12] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline14Outlet selectCellAtRow:0 column:iValue];
    barlineType[13] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
	[barline15Outlet selectCellAtRow:0 column:iValue];
	barlineType[14] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline16Outlet selectCellAtRow:0 column:iValue];
	barlineType[15] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline17Outlet selectCellAtRow:0 column:iValue];
	barlineType[16] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline18Outlet selectCellAtRow:0 column:iValue];
	barlineType[17] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline19Outlet selectCellAtRow:0 column:iValue];
	barlineType[18] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline20Outlet selectCellAtRow:0 column:iValue];
	barlineType[19] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline21Outlet selectCellAtRow:0 column:iValue];
	barlineType[20] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline22Outlet selectCellAtRow:0 column:iValue];
	barlineType[21] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline23Outlet selectCellAtRow:0 column:iValue];
	barlineType[22] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline24Outlet selectCellAtRow:0 column:iValue];
	barlineType[23] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline25Outlet selectCellAtRow:0 column:iValue];
	barlineType[24] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline26Outlet selectCellAtRow:0 column:iValue];
	barlineType[25] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline27Outlet selectCellAtRow:0 column:iValue];
	barlineType[26] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline28Outlet selectCellAtRow:0 column:iValue];
	barlineType[27] = iValue;
    
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline28Outlet selectCellAtRow:0 column:iValue];
    barlineType[28] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline30Outlet selectCellAtRow:0 column:iValue];
    barlineType[29] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline31Outlet selectCellAtRow:0 column:iValue];
    barlineType[30] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline32Outlet selectCellAtRow:0 column:iValue];
    barlineType[31] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline33Outlet selectCellAtRow:0 column:iValue];
    barlineType[32] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline34Outlet selectCellAtRow:0 column:iValue];
    barlineType[33] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline35Outlet selectCellAtRow:0 column:iValue];
    barlineType[34] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline36Outlet selectCellAtRow:0 column:iValue];
    barlineType[35] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline37Outlet selectCellAtRow:0 column:iValue];
    barlineType[36] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline38Outlet selectCellAtRow:0 column:iValue];
    barlineType[37] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline39Outlet selectCellAtRow:0 column:iValue];
    barlineType[38] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline40Outlet selectCellAtRow:0 column:iValue];
    barlineType[39] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline41Outlet selectCellAtRow:0 column:iValue];
    barlineType[40] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
    [barline42Outlet selectCellAtRow:0 column:iValue];
    barlineType[41] = iValue;
    [ts decodeValueOfObjCType:"i"at:&iValue];
	[barline43Outlet selectCellAtRow:0 column:iValue];
	barlineType[42] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline44Outlet selectCellAtRow:0 column:iValue];
	barlineType[43] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline45Outlet selectCellAtRow:0 column:iValue];
	barlineType[44] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline46Outlet selectCellAtRow:0 column:iValue];
	barlineType[45] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline47Outlet selectCellAtRow:0 column:iValue];
	barlineType[46] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline48Outlet selectCellAtRow:0 column:iValue];
	barlineType[47] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline49Outlet selectCellAtRow:0 column:iValue];
	barlineType[48] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline50Outlet selectCellAtRow:0 column:iValue];
	barlineType[49] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline51Outlet selectCellAtRow:0 column:iValue];
	barlineType[50] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline52Outlet selectCellAtRow:0 column:iValue];
	barlineType[51] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline53Outlet selectCellAtRow:0 column:iValue];
	barlineType[52] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline54Outlet selectCellAtRow:0 column:iValue];
	barlineType[53] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline55Outlet selectCellAtRow:0 column:iValue];
	barlineType[54] = iValue;
	[ts decodeValueOfObjCType:"i"at:&iValue];
	[barline56Outlet selectCellAtRow:0 column:iValue];
	barlineType[55] = iValue;
}


/*******************************/
- (void)setBraceDataNoUpdate:(int)index :(int)value
{
    if (index < MAX_BRACEDATA) braceData[index] = value;
}
/*******************************/
- (void)setBarlineDataNoUpdate:(int)index :(int)value
{
    if (index < MAX_BARLINEDATA) barlineData[index] = value;
}
/*******************************/
- (void)setBarlineTypeNoUpdate:(int)index :(int)value
{
    if (index < MAX_BARLINES) barlineType[index] = value;
}
/*******************************/
- (void)setBraceTypeNoUpdate:(int)index :(int)value
{
    if (index < MAX_BRACES) braceType[index] = value;
}
/*******************************/
- (void)setBraceData:(int)index :(int)value
{
    if (index < MAX_BRACEDATA) braceData[index] = value;
    [miniPageViewOutlet display];
}
/*******************************/
- (void)setBarlineData:(int)index :(int)value
{
    if (index < MAX_BARLINEDATA) barlineData[index] = value;
    [miniPageViewOutlet display];
}
/*******************************/
- (void)setBarlineType:(int)index :(int)value
{
    if (index < MAX_BARLINES) barlineType[index] = value;
    [miniPageViewOutlet display];
}
/*******************************/
- (void)setBraceType:(int)index :(int)value
{
    if (index < MAX_BRACES) braceType[index] = value;
    [miniPageViewOutlet display];
}
/******************************/
- (void)customBraceSelected:(NSNumber *)value
{
    int num = [value intValue];
    int whichRow = num / 1000;
    int whichBrace = num % 1000;
    braceType[whichRow] = whichBrace;
    [miniPageViewOutlet display];
}
/******************************/
- (void)customBarlineSelected:(NSNumber *)value
{
    int num = [value intValue];
    int whichRow = num / 1000;
    int whichBarline = num % 1000;
    barlineType[whichRow] = whichBarline;
    [miniPageViewOutlet display];
}

/*******************************/
- (void)setClefOnStaff:(int)index :(int)clefType
{
    [miniPageViewOutlet transferRealClef:clefType at:index];
}
/******************************/
- (void)setCurrentBarline:(int)whichItem
{
    [barlinesOutlet selectCellAtRow:whichItem column:0];
    
}
/******************************/
- (void)setCurrentBrace:(int)whichItem
{
    [bracesOutlet selectCellAtRow:whichItem column:0];
}
/******************************/
- (void)setCurrentTime:(int)n :(int)d
{
	[timeSigViewOutlet setInitialValues:n :d];
	[numeratorOutlet setIntValue:n];
	[denominatorOutlet setIntValue:[self convertBeatType:d]];
	
	
}
/******************************/
- (void)setCurrentKeySignature:(int)k
{
	[keySigViewOutlet setKeyTo:k];
	[keySigScrollOutlet setIntValue:k];
}
/******************************/
- (void)setIndentFirstSystem:(BOOL)yesOrNo
{
	[indentFirstSystemOutlet setIntValue:yesOrNo];
}
/******************************/
- (void)setUseAbbreviatedStaffLabels:(BOOL)yesOrNo
{
	[useAbbreviatedStaffLabelsOutlet setIntValue:yesOrNo];
}
/******************************/
- (void)transferMainLabel:(int)index :(NSString *)label
{
    [[firstLabelsOutlet cellAtRow:index column:0] setStringValue:label];
}
/******************************/
- (void)transferThirdLabel:(int)index :(NSString *)label
{
    [[thirdLabelsOutlet cellAtRow:index column:0] setStringValue:label];
}
/******************************/
/******************************/
- (void)transferSecondaryLabel:(int)index :(NSString *)label
{
    [[secondLabelsOutlet cellAtRow:index column:0] setStringValue:label];
}
/******************************/
- (void)transferFourthLabel:(int)index :(NSString *)label
{
    [[fourthLabelsOutlet cellAtRow:index column:0] setStringValue:label];
}
/******************************/
- (void)setPrintReduction:(float)pr
{
	int printReduction = iRound(pr);
    [printDisplayOutlet setIntValue:printReduction];
    [printSlider setIntValue:printReduction / 2];
}
/******************************/
- (void)setPageRect:(NSRect)r
{
    float mMul = measureDiv[measurementUnit];
	float w = r.size.width / mMul;
	float h = r.size.height / mMul;
	[[pageDataOutlet cellAtRow:0 column:0] setFloatValue:quarterRound(w)];
	[[pageDataOutlet cellAtRow:1 column:0] setFloatValue:quarterRound(h)];
}
/******************************/
- (void)setSystemsPerPage:(int)spp
{
	[[miniPageViewOutlet sPPOutlet] setIntValue:spp];
	[[miniPageViewOutlet sPPFormOutlet] setIntValue:spp];
	[miniPageViewOutlet drawMiniPage:self];
}
/******************************/
- (void)setStavesPerSystem:(int)sps
{
	[[miniPageViewOutlet sPSOutlet] setIntValue:sps];
	[[miniPageViewOutlet sPSFormOutlet] setIntValue:sps];
	[miniPageViewOutlet drawMiniPage:self];
}
/******************************/
- (void)setMeasuresPerSystem:(int)mps
{
	[[miniPageViewOutlet mPSOutlet] setIntValue:mps];
	[[miniPageViewOutlet mPSFormOutlet] setIntValue:mps];
	[miniPageViewOutlet drawMiniPage:self];
}

/******************************/
- (void)setSystemDistance:(int)sd
{
	[[miniPageViewOutlet distSystemOutlet] setFloatValue:sd];	
	[miniPageViewOutlet drawMiniPage:self];
}
/******************************/
/******************************/
- (void)setStaffDistance:(int)sd
{
	[[miniPageViewOutlet distStavesOutlet] setFloatValue:sd];
	[miniPageViewOutlet drawMiniPage:self];
}
/******************************/


@end
