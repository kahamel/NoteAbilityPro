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


#import "QuickScoreController.h"
#import "EnsembleView.h"
#import "PrintView.h"
#import "NWAll.h"
#import "MiniPageView2.h"
#import "KeySigView.h"

#define STRIP_WIDTH 600
#define STRIP_HEIGHT 60


@implementation QuickScoreController

#
enum { MANUSCRIPT, WOODWINDS, BRASS, KEYBOARDS, PERCUSSION, STRINGS, VOICES, CHINESE, OTHER };
#define DEFAULT_PRINTSIZE 86
#define DEFAULT_PRINTSLIDER 43
#define CUSTOMSIZE 24

extern int defaultPaperSize;
extern int paperWidthArray[];
extern int paperHeightArray[];
extern int measurementUnit;

/***************************************/


- (id)init
{
	self = [super init];
	if (self) {
        [[NSBundle mainBundle] loadNibNamed:@"QuickScore" owner:self topLevelObjects:nil];
		whichCategory = MANUSCRIPT;
    	categoryArray = [[NSArray alloc] initWithObjects: @"manuscript", @"woodwinds", @"brass", @"keyboard", @"percussion", @"strings", @"voices", @"chinese", @"other", nil];
    
    	manuscript = [[NSArray alloc] initWithObjects:  @"1 Staff-Treble", @"1 Staff-Bass", @"1 Staff-Alto", @"1 Staff-Tenor", @"Piano", @"2 Staves-Treble", @"2 Staves-Bass", @"Treble & Piano", @"Bass & Piano", @"Cypher", @"Perc (4 lines)", @"Perc (3 lines)", 
		@"Perc (2 lines)", @"Perc (1 line)", @"No Staff Lines", @"Guitar Tab",  nil];
    
    	woodwinds = [[NSArray alloc] initWithObjects:  @"Piccolo", @"Flute", @"Alto Flute", @"Bass Flute", @"Oboe", @"English horn", @"Cor anglais", @"Eb Clarinet", @"Clarinet Bb", @"Clarinet A", @"Alto Clarinet", @"Bass clarinet", @"Contrabass Clarinet", @"Bassoon", @"Contrabassoon", @"Soprano saxophone", @"Alto saxophone", @"Tenor saxophone", @"Baritone saxophone", @"Recorder", nil];
    
    	brass = [[NSArray alloc] initWithObjects: @"F Horn", @"F Horns (4)",@"Piccolo Trumpet (Bb)", @"Soprano Trumpet (D)", @"Trumpet Bb", @"Trumpet C", @"Flugelhorn", @"Cornet", @"Trombone", 
		@"Bass Trombone", @"Euphonium", @"Tuba",  nil];

    	keyboards = [[NSArray alloc] initWithObjects: @"Piano", @"Electric Piano", @"Harp", @"Accordion", @"Synthesizer", @"Organ", @"Organ (3 staves)", nil];
    
        percussion = [[NSArray alloc] initWithObjects: @"Glockenspiel", @"Crotales", @"Xylophone", @"Marimba", @"Vibraphone", @"Celesta", @"Timpani", @"Tubular Bells", @"Drumset",
                       @"Bass Drum", @"Cymbal", @"Percussion 1", @"Percussion 2", @"Percussion 3", @"Percussion 4", @"Percussion (1 line)", @"Percussion (2 lines)",
                       @"Percussion (3 lines)", @"Percussion (4 lines)", @"Snare Drum", @"Tam-Tam", @"Tambourine", @"Brass Chimes", @"Vibraslap", @"Bell Tree",
                       @"Shaker", @"Finger Cymbals", nil];
    	strings = [[NSArray alloc] initWithObjects: @"Violin", @"Violin 1", @"Violin 2", @"Viola", @"Cello", @"Double bass", @"Acoustic Guitar", @"Electric Guitar", @"Mandolin", @"Banjo", @"Ukulele", @"Electric bass", nil];
    	voices = [[NSArray alloc] initWithObjects: @"Voice", @"Soprano", @"Alto", @"Tenor (Treble Clef)", @"Tenor (Bass Clef)", @"Bass", @"Female Voices", @"Male Voices", nil];

    	chinese = [[NSArray alloc] initWithObjects: @"Erhu", @"Pipa", @"Ruan", @"Yueqin", @"Guqin", @"Zheng", @"Yangqin", @"Jianpu", @"Script", nil];
    	other = [[NSArray alloc] initWithObjects: @"Pad", @"SoundFX", @"MaxMSP", @"Electronics", @"Audio", nil];
    	ensembleArray = [[NSMutableArray alloc] initWithCapacity:4];
    
    	keyData = [[NSArray alloc] initWithObjects:@"Cb / Abm", @"Gb / Ebm", @"Db / Bbm", @"Ab / Fm", @"Eb / Cm", @" Bb / Gm", @"F / Dm",
                @"C / Am", @"G / Em", @"D / Bm", @"A / F#m", @"E / C#m", @"B / G#m", @"F# / D#m", @"C# / A#m", nil];

    	[keyView setKeyTo:C_MAJOR];
    	[keyView display];
 		[timeView setInitialValues:4 :4];
		[categoryMatrix selectCellWithTag:MANUSCRIPT];
		[instrumentTable reloadData];
		[self selectDefaultInstrument];
		[timeView display];

    	paperSelection = defaultPaperSize;  
    	paperSize.width = (float)paperWidthArray[paperSelection];
    	paperSize.height = (float)paperHeightArray[paperSelection];
	}
	return self;
}
/***************************************/
- (void)awakeFromNib
{
    [super awakeFromNib];
}
/***************************************/
- (NSWindow *)quickScorePanel { return quickScorePanel; }
/***************************************/
enum { CATEGORY_TABLE, INSTRUMENT_TABLE, ENSEMBLE_TABLE };
#define TV_ROW_HEIGHT 16.0

/***************************************/
- (CGFloat)tableView:(NSTableView *)tableView heightOfRow:(NSInteger)row;
{
	return TV_ROW_HEIGHT;
}
/***************************************/
- (NSInteger)numberOfRowsInTableView:(NSTableView*)tableView
{
	switch (whichCategory) {
		case MANUSCRIPT: return [manuscript count];
		case WOODWINDS: return [woodwinds count];
		case BRASS: return [brass count];
		case KEYBOARDS: return [keyboards count];
		case PERCUSSION: return [percussion count];
		case STRINGS: return [strings count];
		case VOICES: return [voices count];
		case CHINESE: return [chinese count];
		case OTHER: return [other count];
		default: return 0;
	}
	return 0;
}
				  
/***************************************/
- (id)tableView:(NSTableView*)tableView objectValueForTableColumn:(NSTableColumn*)column row:(NSInteger)rowIndex
{
	switch (whichCategory) {
		case MANUSCRIPT: if (rowIndex < [manuscript count]) return [manuscript objectAtIndex:rowIndex]; break;
		case WOODWINDS:  if (rowIndex < [woodwinds count]) return [woodwinds objectAtIndex:rowIndex]; break;
		case BRASS: if (rowIndex < [brass count]) return [brass objectAtIndex:rowIndex]; break;
		case KEYBOARDS: if (rowIndex < [keyboards count]) return [keyboards objectAtIndex:rowIndex]; break;
		case PERCUSSION: if (rowIndex < [percussion count]) return [percussion objectAtIndex:rowIndex]; break;
		case STRINGS: if (rowIndex < [strings count]) return [strings objectAtIndex:rowIndex]; break;
		case VOICES: if (rowIndex < [voices count]) return [voices objectAtIndex:rowIndex]; break;
		case CHINESE: if (rowIndex < [chinese count]) return [chinese objectAtIndex:rowIndex]; break;
		case OTHER: if (rowIndex < [other count]) return [other objectAtIndex:rowIndex]; break;
		default: return @"";
	}
	return @"";
}
/***************************************/
- (BOOL)tableView:(NSTableView *)tableView shouldSelectRow:(int)rowIndex
{
	return YES;
}

/***************************************/
- (void)selectDefaultInstrument
{
	NSInteger whichRow = 0;
	switch (whichCategory) {
		case MANUSCRIPT: whichRow = 4; break;
		case WOODWINDS: whichRow = 1; break;
		case BRASS: whichRow = 4; break;
		case KEYBOARDS: whichRow = 0; break;
		case PERCUSSION: whichRow = 4; break;
		case STRINGS: whichRow = 1; break;
		case VOICES: whichRow = 0; break;
		case CHINESE: whichRow = 0; break;
        case OTHER: whichRow = 2; break;
	}
	NSIndexSet *indexSet = [NSIndexSet indexSetWithIndex:whichRow];
	[instrumentTable selectRowIndexes:indexSet byExtendingSelection:NO];
	[quickScorePanel makeFirstResponder:instrumentTable];
}
/***************************************/
- (void)resetInstruments
{
	float startY = 0;
	NSRect frame;
	int i;
	for (i = 0; i < [ensembleArray count]; ++i) {
		frame = NSMakeRect(0, startY, STRIP_WIDTH, STRIP_HEIGHT);
		[[[ensembleArray objectAtIndex:i] view] setFrame:frame];
		[[ensembleArray objectAtIndex:i] setStaffNumTo:i + 1];
		startY += STRIP_HEIGHT;
	}
	[ensembleView setFrame:NSMakeRect(0, 0, STRIP_WIDTH, [ensembleArray count] * STRIP_HEIGHT)];
}
/***************************************/
- (IBAction)addInstrument:(id)sender
{
	int cat = (int)[categoryMatrix selectedTag];
	int item = (int)[instrumentTable selectedRow];
	
	[self addInstrumentToEnsemble:cat :item];
	
	int nStaves = [self countStaves];
	[totalStavesOutlet setIntValue:nStaves];
	[miniPageViewOutlet updateDisplayWith:ensembleArray];
}
/************/
- (void)addInstrumentToEnsemble:(int)cat :(int)item
{
	NSRect frame;
	float startY = [ensembleArray count] * STRIP_HEIGHT;
	NSInteger sNum = [ensembleArray count] + 1;
	[ensembleView setFrame:NSMakeRect(0, 0, STRIP_WIDTH, sNum * STRIP_HEIGHT)];
	InstrumentController *ic = [[InstrumentController alloc] init];
	[ic setAttributesFor:(int)sNum :cat :item];
	frame = NSMakeRect(0, startY, STRIP_WIDTH, startY + STRIP_HEIGHT);
	[[ic view] setFrame:frame];
	[ensembleView addSubview:[ic view]];
	[ensembleArray addObject:ic];
	[ensembleView scrollRectToVisible:frame];
}
/***************************************/
- (void)deleteInstrument:(int)n
{
	int s = n - 1;
	InstrumentController *ic = [ensembleArray objectAtIndex:s];
	[[ic view] removeFromSuperview]; 
	[ensembleArray removeObject:ic];
	[self resetInstruments];
	[ensembleView setFrame:NSMakeRect(0, 0, STRIP_WIDTH, [ensembleArray count] * STRIP_HEIGHT)];
	[[CONTROLLER quickScoreController] countAllStaves];
	[[CONTROLLER quickScoreController] updateMiniPage];
}
/***************************************/
- (void)doEnsembleShift:(int)index :(int)direction
{
	if (direction == -1) {
		if (index > 0) {
			[ensembleArray exchangeObjectAtIndex:index withObjectAtIndex:index - 1];
		}
	}
	else if (direction == 1) {
		if (index < [ensembleArray count] - 1) {
			[ensembleArray exchangeObjectAtIndex:index withObjectAtIndex:index +1];
		
		}
	}
	[self resetInstruments];
	[self updateMiniPage];
}
/***************************************/
- (IBAction)update:(id)sender
{
	[miniPageViewOutlet updateDisplayWith:ensembleArray];
}
- (void)updateMiniPage
{
	[miniPageViewOutlet updateDisplayWith:ensembleArray];
}
/***************************************/
- (int)countStaves
{
	int nStaves = 0;
	int i;
	for (i = 0; i < [ensembleArray count]; ++i) {
		nStaves += [[ensembleArray objectAtIndex:i] numStaves];
	}
	return nStaves;
}
/***************************************/
- (void)countAllStaves
{
	int nStaves = [self countStaves];
	[totalStavesOutlet setIntValue:nStaves];
}
/***************************************/
- (IBAction)changeCategory:(id)sender
{
	whichCategory = (int)[sender selectedTag];
	[instrumentTable reloadData];
	[self selectDefaultInstrument];
}
- (EnsembleView *)ensembleView { return ensembleView; }

/***********************************/
- (IBAction)createScore:(id)sender
{
	[self updateLabels];
	[CONTROLLER createNewScoreUsing:self];
	
	[quickScorePanel orderOut:sender];
    [pageMarginPanel orderOut:sender];

}
/**************************************/
- (void)updateLabels
{
	NSEnumerator *enum1 = [[self ensemble] objectEnumerator];
	InstrumentData *instr;
	InstrumentController *ic;
	while ((ic = [enum1 nextObject])) {
		instr = [ic data];
		[instr setLabel:[[ic labelOutlet] stringValue]];
		[instr setAbbrev:[[ic abbrevOutlet] stringValue]];
	}
}

/**************************************/
- (IBAction)cancelScore:(id)sender
{
    [quickScorePanel orderOut:sender];

}
- (void)setPrintSizeTo:(float)newSize  // this is called from the fitToPage routine...
{
	[printSlider setIntValue:(newSize/ 2.0)];
	[printDisplayOutlet setIntValue:(int)newSize];
	[self updatePageSize];
	[miniPageViewOutlet setDimensions];
	[printViewOutlet setPtSizeFloat:((float)newSize) * 24.0 / 100.0];
	[printViewOutlet display];

}	
/**************************************/
- (IBAction)clearAll:(id)sender
{
	[self clearData];
	[miniPageViewOutlet updateDisplayWith:ensembleArray];
	[keyView setKeyTo:0];
	[keySigSlider setIntValue:0];
	[keyView display];
	[miniPageViewOutlet setKeySig:0];
	[timeView setNumerator:4];
	[timeView setDenominator:4];
	[timeView display];
	[miniPageViewOutlet setNumerator:4];
	[miniPageViewOutlet setDenominator:4];
	[miniPageViewOutlet drawMiniPage:self];
}

/***********************************/
#define DEFAULT_PAGE_REDUCTION 86
- (IBAction)setDocumentPaperSize:(id)sender
{
    paperSelection = (int)[sender selectedTag];
	[self setPrintSizeTo:DEFAULT_PAGE_REDUCTION]; 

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
- (float)customSizeWidth { return (POINTS_PER_INCH / measureDiv[measurementUnit]) * [[customSizeMatrix cellAtRow:0 column:0] floatValue]; }
- (float)customSizeHeight { return (POINTS_PER_INCH / measureDiv[measurementUnit]) * [[customSizeMatrix cellAtRow:0 column:1] floatValue]; }

/***********************************/
- (IBAction)setPrintSize:(id)sender
{
    int value = [sender intValue] * 2;
    [printDisplayOutlet setIntValue:value];
    [self updatePageSize];
    [printViewOutlet setPtSizeFloat:((float)value) * 24.0 / 100.0];
    [miniPageViewOutlet setDimensions];
    [printViewOutlet display];
}
/***********************************/
- (IBAction)setPaperOrientation:(id)sender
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
- (IBAction)setKeySig:(id)sender
{
	int keySig = [sender intValue];
	[keyView setKeyTo:keySig];
	[keyView display];
	[miniPageViewOutlet setKeySig:keySig];
	[miniPageViewOutlet drawMiniPage:self];
}
/***********************************/
- (IBAction)setNumerator:(id)sender
{
	int numerator = [sender intValue];
	[timeView setNumerator:numerator];
	[timeView display];
	[miniPageViewOutlet setNumerator:numerator];
	[miniPageViewOutlet drawMiniPage:self];
}

/***********************************/
- (IBAction)setDenominator:(id)sender
{
	int denom = (int)(pow (2.0,(double)[sender intValue]));
	[timeView setDenominator:denom];
	[timeView display];
	[miniPageViewOutlet setDenominator:denom];
	[miniPageViewOutlet drawMiniPage:self];
}

/***************************************/
 - (void)clearData
 {
 	[ensembleArray removeAllObjects];
	NSArray *sv = [ensembleView subviews];
	NSView *view;
	NSEnumerator *enum1 = [sv objectEnumerator];
	while ((view = [enum1 nextObject])) {
		[view removeFromSuperview];
	}
	
}
/*************************************/
- (void)dealloc
{
}
/*************************************
- (id)outlineView:(NSOutlineView *)outlineView child:(int)index ofItem:(id)item
{
	if (!item)  return [categoryArray objectAtIndex:index];
	if ([(NSString *)item isEqualToString:@"manuscript"]) return [manuscript objectAtIndex:index];
	else if ([(NSString *)item isEqualToString:@"woodwinds"]) return [woodwinds objectAtIndex:index];
	else if ([(NSString *)item isEqualToString:@"brass"]) return [brass objectAtIndex:index];
	else if ([(NSString *)item isEqualToString:@"keyboards"]) return [keyboards objectAtIndex:index];
	else if ([(NSString *)item isEqualToString:@"percussion"]) return [percussion objectAtIndex:index];
	else if ([(NSString *)item isEqualToString:@"strings"]) return [strings objectAtIndex:index];
	else if ([(NSString *)item isEqualToString:@"voices"]) return [voices objectAtIndex:index];
	else if ([(NSString *)item isEqualToString:@"chinese"]) return [chinese objectAtIndex:index];
	else if ([(NSString *)item isEqualToString:@"other"]) return [other objectAtIndex:index];
	return nil;
}
- (BOOL)outlineView:(NSOutlineView *)outlineView isItemExpandable:(id)item
{
	if ([item isEqualToString:@"manuscript"]) return YES;
	else if ([item isEqualToString:@"woodwinds"]) return YES;
	else if ([item isEqualToString:@"brass"]) return YES;
	else if ([item isEqualToString:@"keyboard"]) return YES;
	else if ([item isEqualToString:@"percussion"]) return YES;
	else if ([item isEqualToString:@"strings"]) return YES;
	else if ([item isEqualToString:@"voices"]) return YES;
	else if ([item isEqualToString:@"chinese"]) return YES;
	else if ([item isEqualToString:@"other"]) return YES;
	else return NO;
	
}
- (int)outlineView:(NSOutlineView *)outlineView numberOfChildrenOfItem:(id)item
{
	if (!item) return [categoryArray count];
	else if ([(NSString *)item isEqualToString:@"manuscript"]) return [manuscript count];
	else if ([(NSString *)item isEqualToString:@"woodwinds"]) return [woodwinds count];
	else if ([(NSString *)item isEqualToString:@"brass"]) return [brass count];
	else if ([(NSString *)item isEqualToString:@"keyboard"]) return [keyboards count];
	else if ([(NSString *)item isEqualToString:@"percussion"]) return [percussion count];
	else if ([(NSString *)item isEqualToString:@"strings"]) return [strings count];
	else if ([(NSString *)item isEqualToString:@"voices"]) return [voices count];
	else if ([(NSString *)item isEqualToString:@"chinese"]) return [chinese count];
	else if ([(NSString *)item isEqualToString:@"other"]) return [other count];
	return 0;

}
- (id)outlineView:(NSOutlineView *)outlineView objectValueForTableColumn:(NSTableColumn *)tableColumn byItem:(id)item
{
	return item;
}

************************************/

/************************************/
#define DRAWER_WIDTH 198.0
#define DRAWER_HEIGHT 600.0
/************************************/

- (IBAction)openDrawer:(id)sender
{
    NSRect bounds = [quickScorePanel frame];
    
    [pageMarginPanel setFrameOrigin: NSMakePoint(NSMaxX(bounds), NSMaxY(bounds) - 320.0) ];
    [pageMarginPanel makeKeyAndOrderFront:sender];
}
/************************************/
- (IBAction)closeDrawer:(id)sender
{
    [pageMarginPanel orderOut:sender];
}
/************************************/

- (MiniPageView2 *)miniPageView { return miniPageViewOutlet; }
- (int)paperSelection { return paperSelection; }
- (int)printReduction { return [printDisplayOutlet intValue]; }
- (BOOL)isTransposed { return ([transposeMatrix selectedTag] == 0 ? YES : NO); }
- (NSMutableArray *)ensemble { return ensembleArray; }
- (int)keySig { return [keyView keySig]; }
- (NSTextField *)titleOutlet { return titleOutlet; }
- (NSTextField *)composerOutlet { return composerOutlet; }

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
- (BOOL)addSystemDivider { return [systemDividerCheckBox state]; }
/***************************/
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
/***************************/
- (void)setMargins:(float)pageMarginT :(float)pageMarginB :(float)pageMarginL :(float)pageMarginR
{
	float printScale = (float)[printDisplayOutlet intValue];
	float value = round(pageMarginT * printScale / 100.0) / measureDiv[measurementUnit];
	[[pageMarginOutlet cellAtRow:0 column:0] setFloatValue:quarterRound(value)];
	value = round(pageMarginB * printScale / 100.0) / measureDiv[measurementUnit];
	[[pageMarginOutlet cellAtRow:0 column:1] setFloatValue:quarterRound(value)];
	value = round(pageMarginL * printScale / 100.0) / measureDiv[measurementUnit];
	[[pageMarginOutlet cellAtRow:0 column:2] setFloatValue:quarterRound(value)];
	value = round(pageMarginR * printScale / 100.0) / measureDiv[measurementUnit];
	[[pageMarginOutlet cellAtRow:0 column:3] setFloatValue:quarterRound(value)];
}
/***************************/
- (IBAction)changeMargins:(id)sender
{
	[miniPageViewOutlet setFrame];
	[miniPageViewOutlet fitOnPage:self];
}
/***************************/
// these are in global units not local scaled units...

- (float)pageMarginT { return [[pageMarginOutlet cellAtRow:0 column:0] floatValue] * measureDiv[measurementUnit]; }
- (float)pageMarginB { return [[pageMarginOutlet cellAtRow:0 column:1] floatValue] * measureDiv[measurementUnit]; }
- (float)pageMarginL { return [[pageMarginOutlet cellAtRow:0 column:2] floatValue] * measureDiv[measurementUnit]; }
- (float)pageMarginR { return [[pageMarginOutlet cellAtRow:0 column:3] floatValue] * measureDiv[measurementUnit]; }
/***************************/
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
	printReduction =  [printDisplayOutlet intValue];
	key = [keyView keySig];
	timeN = [timeView numerator];
	timeD = [timeView denominator];
	transposed = [self isTransposed];
	marginTop = [self pageMarginT];
	marginBottom = [self pageMarginB];
	marginLeft = [self pageMarginL];
	marginRight = [self pageMarginR];
	distStaff = [distStaffOutlet floatValue];
    QuickScoreController *newObj = [[QuickScoreController allocWithZone:zone] init];
    [newObj setOrientation:orientation];
	[newObj setPrintReduction:printReduction];
	[newObj setPaperSelection:paperSelection];
	[newObj setNum:timeN];
	[newObj setDenom:timeD];
	[newObj setTransposed:transposed];
	[newObj setKey:key];
	[newObj setMarginTop:marginTop];
	[newObj setMarginBottom:marginBottom];
	[newObj setMarginLeft:marginLeft];
	[newObj setMarginRight:marginRight];
	[newObj setDistStaff:distStaff];
	int i;
	for (i = 0; i < [ensembleArray count]; ++i) {
		[[newObj ensemble] addObject:[[ensembleArray objectAtIndex:i] copy]];
	}
    return newObj;
}
- (void)setOrientation:(int)o { orientation = o; }
- (void)setPrintReduction:(int)p { printReduction = p; }
- (void)setNum:(int)n { timeN = n; }
- (void)setDenom:(int)d { timeD = d ; }
- (NSMutableArray *)ensembleArray { return ensembleArray; }
- (void)setKey:(int)k { key = k; }
- (int)key { return key; }
- (int)reduction { return printReduction; }
- (void)setPaperSelection:(int)s { paperSelection = s; }
- (int)timeN { return timeN; }
- (int)timeD { return timeD; }
- (void)setTransposed:(BOOL)yesOrNo { transposed = yesOrNo; }
- (BOOL)transposed { return transposed; }
- (void)setMarginTop:(float)m {  marginTop = m; }
- (void)setMarginBottom:(float)m {  marginBottom = m; }
- (void)setMarginLeft:(float)m {  marginLeft = m; }
- (void)setMarginRight:(float)m {  marginRight = m; }
- (float)marginTop { return marginTop; }
- (float)marginBottom { return marginBottom; }
- (float)marginLeft { return marginLeft; }
- (float)marginRight { return marginRight; }
- (float)distStaff { return distStaff; }
- (void)setDistStaff:(float)d { distStaff = d; }
/*******************************/
/* 
NB  because the data has been copied to the scoreView - the instance variables will 
all have been set and they don't need to be reset - just archive them....
*/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
/*	printReduction =  [printDisplayOutlet intValue];
	key = [keyView keySig];
	timeN = [timeView numerator];
	timeD = [timeView denominator];
	transposed = [self isTransposed];
	marginTop = [self pageMarginT];
	marginBottom = [self pageMarginB];
	marginLeft = [self pageMarginL];
	marginRight = [self pageMarginR];
	distStaff = [distStaffOutlet floatValue];
*/
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
	    [aCoder encodeInt:orientation forKey:@"orientation"];
	    [aCoder encodeInt:paperSelection forKey:@"paperSelection"];
	    [aCoder encodeInt:printReduction forKey:@"printReduction"];
	    [aCoder encodeInt:key forKey:@"key"];
	    [aCoder encodeInt:timeN forKey:@"timeN"];
	    [aCoder encodeInt:timeD forKey:@"timeD"];
		[aCoder encodeBool:transposed forKey:@"transposed"];
		[aCoder encodeObject:ensembleArray forKey:@"ensembleArray"];
		[aCoder encodeFloat:marginTop forKey:@"marginTop"];
		[aCoder encodeFloat:marginBottom forKey:@"marginBottom"];
		[aCoder encodeFloat:marginLeft forKey:@"marginLeft"];
		[aCoder encodeFloat:marginRight forKey:@"marginRight"];
		[aCoder encodeFloat:distStaff forKey:@"distStaff"];
		
	}
	else {
        [aCoder encodeValuesOfObjCTypes:"iiiiiic",&orientation, &paperSelection, &printReduction, &key, &timeN, &timeD, &transposed];
        [aCoder encodeValuesOfObjCTypes:"fffff",&marginTop, &marginBottom, &marginLeft, &marginRight, &distStaff];
		[aCoder encodeObject:ensembleArray];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {
     	orientation = [aDecoder decodeIntForKey:@"orientation"];
      	paperSelection = [aDecoder decodeIntForKey:@"paperSelection"];
     	printReduction = [aDecoder decodeIntForKey:@"printReduction"];
     	key = [aDecoder decodeIntForKey:@"key"];
		timeN = [aDecoder decodeIntForKey:@"timeN"];
		timeD = [aDecoder decodeIntForKey:@"timeD"];
		transposed = [aDecoder decodeBoolForKey:@"transposed"];
		ensembleArray = [aDecoder decodeObjectForKey:@"ensembleArray"];
		marginTop = [aDecoder decodeFloatForKey:@"marginTop"];
		marginBottom = [aDecoder decodeFloatForKey:@"marginBottom"];
		marginLeft = [aDecoder decodeFloatForKey:@"marginLeft"];
		marginRight = [aDecoder decodeFloatForKey:@"marginRight"];
		distStaff = [aDecoder decodeFloatForKey:@"distStaff"];
	}
	else {
        [aDecoder decodeValuesOfObjCTypes:"iiiiiic",&orientation, &paperSelection, &printReduction, &key, &timeN, &timeD, &transposed];
        [aDecoder decodeValuesOfObjCTypes:"fffff",&marginTop, &marginBottom, &marginLeft, &marginRight, &distStaff];
		ensembleArray = [aDecoder decodeObject];
	}
	return self;
}
/*******************************/
/*
we take a copy of the ensembleArray from the score...
for each element in the ensembleArray we need to create a new InstrumentController (with the nib)
and pass the correct data into it.
The InstrumentData structure contains all the settings (labels etc)
and the QuickScoreController contains all the global info (pageReduction, orientation, etc)
 
 
*/
- (void)loadFromScore:(ScoreView *)score
{
	if ([score quickScoreData]) {
        if (ensembleArray) {
            [ensembleArray removeAllObjects];
        }
        NSMutableArray *array = [[score quickScoreData] ensembleArray];
        InstrumentData *data;
        int i; 
        for (i = 0; i < [array count]; ++i) {
            data = [(InstrumentController *)[array objectAtIndex:i] data];
            [self addInstrumentToEnsembleUsingData:data];
        }
        int nStaves = [self countStaves];
        [totalStavesOutlet setIntValue:nStaves];
        
        printReduction = [[score quickScoreData] reduction];
        paperSelection = [[score quickScoreData] paperSelection];
        
        transposed = [[score quickScoreData] transposed];
        
        if (transposed) [transposeMatrix selectCellWithTag:0];
        else [transposeMatrix selectCellWithTag:1];

        key = [[score quickScoreData] key];
        orientation = [[score quickScoreData] paperOrientation];
        timeN = [[score quickScoreData] timeN];
        timeD = [[score quickScoreData] timeD];
        [timeView setNumerator:timeN];
        [timeView setDenominator:timeD];
        [timeView display];
        
        [miniPageViewOutlet setNumerator:timeN];
        [miniPageViewOutlet setDenominator:timeD];
        
        [numeratorSlider setIntValue:timeN];
        [denominatorSlider setIntValue:(int)log2(timeD)];
        
        [self setPrintSizeTo:printReduction];

        [keyView setKeyTo:key];
        [keySigSlider setIntValue:key];
        
        [keyView display];
        [miniPageViewOutlet setKeySig:key];

        
        paperSize.width = (float)paperWidthArray[paperSelection];
        paperSize.height = (float)paperHeightArray[paperSelection];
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
        [miniPageViewOutlet updateDisplayWith:ensembleArray];
        [ensembleView display];
        
        distStaff = [[score quickScoreData] distStaff];
        [distStaffOutlet setFloatValue:distStaff];
        [distStaffSlider setIntValue:(distStaff*2.0)];
        
        marginTop = [[score quickScoreData] marginTop];
        marginBottom = [[score quickScoreData] marginBottom];
        marginLeft = [[score quickScoreData] marginLeft];
        marginRight = [[score quickScoreData] marginRight];
        [[pageMarginOutlet cellAtRow:0 column:0] setFloatValue:quarterRound(marginTop / measureDiv[measurementUnit])];
        [[pageMarginOutlet cellAtRow:1 column:0] setFloatValue:quarterRound(marginBottom / measureDiv[measurementUnit])];
        [[pageMarginOutlet cellAtRow:2 column:0] setFloatValue:quarterRound(marginLeft / measureDiv[measurementUnit])];
        [[pageMarginOutlet cellAtRow:3 column:0] setFloatValue:quarterRound(marginRight / measureDiv[measurementUnit])];
        
        [miniPageViewOutlet setFrame];
        
        
        [miniPageViewOutlet fitOnPage:self];
    }
}
/*******************************/
/************/
- (void)addInstrumentToEnsembleUsingData:(InstrumentData *)data
{
	NSRect frame;
	float startY = [ensembleArray count] * STRIP_HEIGHT;
	int sNum = (int)[ensembleArray count] + 1;
	[ensembleView setFrame:NSMakeRect(0, 0, STRIP_WIDTH, sNum * STRIP_HEIGHT)];
	InstrumentController *ic = [[InstrumentController alloc] init];
	[ic setAttributesUsing:data :(int)sNum];
	frame = NSMakeRect(0, startY, STRIP_WIDTH, startY + STRIP_HEIGHT);
	[[ic view] setFrame:frame];
	[ensembleView addSubview:[ic view]];
	[ensembleArray addObject:ic];
	[ensembleView scrollRectToVisible:frame];
}

@end
