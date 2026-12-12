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



#import <Cocoa/Cocoa.h>
@class TSView;
@class KeySigView;
@class EnsembleView;
@class PrintView;
@class MiniPageView2;
@class InstrumentData;
@class ScoreView;

@interface QuickScoreController : NSObject
{

	IBOutlet NSWindow *quickScorePanel;
	IBOutlet NSTextField *titleOutlet;
	IBOutlet NSTextField *composerOutlet;
	IBOutlet EnsembleView *ensembleView;
	IBOutlet NSTableView *instrumentTable;
	IBOutlet NSTextField *totalStavesOutlet;
	IBOutlet NSMatrix *transposeMatrix;
	IBOutlet NSMatrix *categoryMatrix;
	IBOutlet NSScrollView *scrollView;
	
	IBOutlet PrintView *printViewOutlet;
	IBOutlet NSMatrix *pageDataOutlet;
	IBOutlet NSButtonCell *portraitButton;
	IBOutlet NSButtonCell *landscapeButton;
    IBOutlet NSTextField *printDisplayOutlet;
    IBOutlet NSSlider *printSlider;
    IBOutlet NSTextField *inch1Outlet;
    IBOutlet NSTextField *inch2Outlet;
	IBOutlet NSTextField *inch3Outlet;
    IBOutlet NSTextField *inch4Outlet;
    IBOutlet NSTextField *inch5Outlet;
	IBOutlet NSTextField *inch6Outlet;
	IBOutlet NSTextField *inch7Outlet;
    IBOutlet NSPanel *pageMarginPanel;
    
	IBOutlet NSMatrix *customSizeMatrix;
	IBOutlet MiniPageView2 *miniPageViewOutlet;
	IBOutlet TSView *timeView;
	IBOutlet KeySigView *keyView;
	IBOutlet NSMatrix *pageMarginOutlet;
	IBOutlet NSButton *systemDividerCheckBox;
	IBOutlet NSSlider *keySigSlider;
	IBOutlet NSSlider *numeratorSlider;
	IBOutlet NSSlider *denominatorSlider;
	IBOutlet NSSlider *distStaffSlider;
	IBOutlet NSTextField *distStaffOutlet;
    
	
	NSArray *categoryArray;
	NSArray *manuscript;
	NSArray *woodwinds;
	NSArray *brass;
	NSArray *keyboards;
	NSArray *percussion;
	NSArray *strings;
	NSArray *voices;
	NSArray *chinese;
	NSArray *other;
	NSMutableArray *ensembleArray;  // use this one now...
	NSArray *keyData;
	int whichCategory;
	int		orientation;
	int		paperSelection;
	NSSize	paperSize;
	int printReduction;
	int key;
	int timeN;
	int timeD;
	BOOL transposed;
	float marginTop;
	float marginBottom;
	float marginLeft;
	float marginRight;
	float distStaff;
    NSArray *topLevel;

}

- (NSWindow *)quickScorePanel;
- (void)selectDefaultInstrument;
- (IBAction)changeCategory:(id)sender;
- (IBAction)addInstrument:(id)sender;
- (void)countAllStaves;
- (EnsembleView *)ensembleView;
- (IBAction)createScore:(id)sender;
- (IBAction)cancelScore:(id)sender;
- (IBAction)update:(id)sender;
- (IBAction)openDrawer:(id)sender;
- (IBAction)closeDrawer:(id)sender;
- (IBAction)clearAll:(id)sender;



- (IBAction)setDocumentPaperSize:(id)sender;
- (IBAction)setPrintSize:(id)sender;
- (IBAction)setPaperOrientation:(id)sender;
- (void)updatePageSize;
- (int)paperOrientation;
- (NSSize)paperSize;
- (float)customSizeWidth;
- (float)customSizeHeight;

- (IBAction)setKeySig:(id)sender;
- (IBAction)setNumerator:(id)sender;
- (IBAction)setDenominator:(id)sender;
- (void)updateMiniPage;
- (MiniPageView2 *)miniPageView;
- (int)printReduction;
- (int)paperSelection;
- (BOOL)isTransposed;
- (NSMutableArray *)ensemble;
- (int)keySig;
- (void)updateLabels;
- (NSTextField *)titleOutlet;
- (NSTextField *)composerOutlet;
- (void)setPrintSizeTo:(float)newSize;
- (void)setMeasureUnitFrom:(int)oldUnit;
- (void)resetMeasureValuesFrom:(int)oldUnit;
- (void)setMargins:(float)pageMarginT :(float)pageMarginB :(float)pageMarginL :(float)pageMarginR;
- (float)pageMarginT;
- (float)pageMarginB;
- (float)pageMarginL;
- (float)pageMarginR;
- (IBAction)changeMargins:(id)sender;
- (BOOL)addSystemDivider;
- (void)setOrientation:(int)o;
- (void)setPrintReduction:(int)p;
- (void)setNum:(int)n;
- (void)setDenom:(int)d;
- (void)setTransposed:(BOOL)yesOrNo;
- (BOOL)transposed;
- (int)countStaves;
- (void)resetInstruments;
- (void)addInstrumentToEnsemble:(int)cat :(int)item;
- (void)doEnsembleShift:(int)index :(int)direction;
- (void)deleteInstrument:(int)n;
- (NSMutableArray *)ensembleArray;
- (void)addInstrumentToEnsembleUsingData:(InstrumentData *)data;
- (void)setKey:(int)k;
- (int)key;
- (int)reduction;
- (void)setPaperSelection:(int)s;
- (void)loadFromScore:(ScoreView *)score;
- (void)clearData;
- (int)timeN;
- (int)timeD;
- (void)setMarginTop:(float)m;
- (void)setMarginBottom:(float)m;
- (void)setMarginLeft:(float)m;
- (void)setMarginRight:(float)m;
- (float)marginTop;
- (float)marginBottom;
- (float)marginLeft;
- (float)marginRight;
- (float)distStaff;
- (void)setDistStaff:(float)d;

@end
