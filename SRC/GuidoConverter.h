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
CONTENTS OF FILE:
	interface for GuidoConverter (subClass of Object)
*************/
/*********************************************************************/

#import "NWAll.h"
#import "NWTypes.h"
@class Controller;
@class ScoreBuilder;
@class Measure;

#define MAX_GUIDO_SLURS 20

@interface GuidoConverter:NSObject

{
	Controller *controller;
	NSMutableArray  *guidoList;
	NSMutableArray  *tagList;
	NSMutableArray  *slurList;
	NSMutableArray  *slurDataList;
	NSMutableArray  *beamList;
	NSMutableArray	*masterTieList;
//	NSMutableArray  *slurTagList;
	NSMutableArray  *tupletList;
	NSMutableArray  *tupletDataList;
	NSMutableArray  *graceList;
	NSMutableArray  *pageTextList;
	NSMutableArray  *gliss1List;
	NSMutableArray  *gliss2List;
	NSMutableArray  *gliss3List;
	NSMutableArray  *gliss4List;
	NSMutableArray 	*tremoloList;
	NSMutableArray  *tremoloNumberList;
	NSMutableArray 	*nestedTupletList;
	NSMutableArray 	*nestedTupletDataList;
	GuidoTag *crescTag;
	GuidoTag *dimTag;
	GuidoTag *trillTag;
	GuidoTag *fermataTag;
	GuidoTag *harmonicsTag;
	GuidoTag *octaveShiftTag;
	GuidoTag *breathMarkTag;
	
	int gatherNotesForSlur;
	int gatherNotesForBeam;
	int gatherNotesForTie;
	int gatherNotesForTuplet;
	int gatherNotesForGliss;
	int gatherNotesForTrem;
	int gatherNotesForNestedTuplet;
	ScoreBuilder *scoreBuilder;
	float documentScaling;
	float masterBeatAdjuster;
}

- init;
- (void)initGuidoFromPasteboard:(NSPasteboard *)pboard;
- (void)readGuidoFile:(const char *)path;
- (void)setController:(Controller *)theController;
- (NSMutableArray *)guidoList;
- (NSMutableArray *)tagList;
- (NSMutableArray *)graceList;
- (id)buildNote:(noteData *)theData :(int)pc :(int)oct :(int)acc :(int)dots :(float)bPos;
- (id)buildRest:(noteData *)theData :(int)dots :(float)bPos;
- (void)pasteGuido;
- (void)startTag:(const char *)s :(int)tagID :(int)durPosN :(int)durPosD :(int)instance;
- (void)endTag:(int)tagID :(int)durPosN :(int)durPosD;
- (void)addDynamicUsing:(GuidoTag *)tag;
- (void)addSlurUsing:(GuidoTag *)tag;
- (void)addBeamUsing:(GuidoTag *)tag;
- (void)addCrescUsing:(GuidoTag *)tag;
- (void)addTempoUsing:(GuidoTag *)tag;
- (void)addTitleUsing:(GuidoTag *)tag;
- (void)addStaffUsing:(GuidoTag *)tag;
- (void)addTieUsing:(GuidoTag *)tag;
- (void)addLyricUsing:(GuidoTag *)tag;
- (void)loadMeter:(GuidoTag *)tag;
- (void)loadClef:(GuidoTag *)tag;
- (void)loadBarline:(GuidoTag *)tag;
- (void)loadDBarline:(GuidoTag *)tag;
- (void)addFigureBassUsing:(GuidoTag *)tag;
- (void)startCresc:(GuidoTag *)tag;
- (void)endCresc:(GuidoTag *)tag;
- (void)startDim:(GuidoTag *)tag;
- (void)endDim:(GuidoTag *)tag;
- (int)findEmbeddedDynamic:(char *)arg;
- (void)addDynamic:(int)rCode at:(float)durPos :(int)steps :(float)xOffset;
- (void)addComposerUsing:(GuidoTag *)tag;
- (void)loadRBBarline:(GuidoTag *)tag;
- (void)loadREBarline:(GuidoTag *)tag;
- (void)loadKeySig:(GuidoTag *)tag;
- (void)loadPageFormat:(GuidoTag *)tag;
- (void)loadNewPage:(GuidoTag *)tag;
- (void)loadSysFormat:(GuidoTag *)tag;
- (void)loadNewSystem:(GuidoTag *)tag;
- (void)loadStaffFormat:(GuidoTag *)tag;
- (void)addTextUsing:(GuidoTag *)tag;
- (void)addMeter:(int)time :(int)denom :(int)time2 :(int)denom2 :(int)time3 :(int)denom3 :(int)time4 :(int)denom4 :(int)time5 :(int)denom5 :(int)time6 :(int)denom6 at:(float)durPos;
- (void)scanTS:(NSString *)completeString :(int *)num :(int *)denom;
- (void)initializeMeasureStructure;
- (void)calcTremolo:(GuidoTag *)tag;
- (void)setAlterInterval:(GuidoTag *)tag;
- (void)addPageTextUsing:(GuidoTag *)tag;
- (NSFont *)createFont:(GuidoTag *)tag;
- (float)extractPosFrom:(GuidoTag *)tag :(int)index;
- (void)loadFinalData;
- (void)getOffsets:(GuidoTag *)tag :(int *)dx :(int *)dy;
- (void)getWidth:(GuidoTag *)tag :(int *)width;
- (void)getHeight:(GuidoTag *)tag :(int *)height;
- (void)parseTempo:(char *)str :(char *)mStr :(char *)nStr;
- (void)loadRBothBarline:(GuidoTag *)tag;
- (void)loadDottedBarline:(GuidoTag *)tag;
- (void)loadThinDoubleBarline:(GuidoTag *)tag;
- (int)getBarlineNumber:(GuidoTag *)tag;
- (void)loadVolta:(GuidoTag *)tag;
- (void)createVolta:(GuidoTag *)endTag :(int)number;
- (void)checkVoicesInScore;
- (void)checkSingleVoice:(Measure *)vm;
- (BOOL)isAnyNote:(int)rCode;
- (void)loadSystemMargins:(GuidoTag *)tag;
- (void)loadDefaultSystemMargins:(GuidoTag *)tag;
- (void)loadDefaultStaffLayout:(GuidoTag *)tag;
- (void)loadStaffLayout:(GuidoTag *)tag;
- (void)addTupletUsing:(GuidoTag *)tag;
- (BOOL)isADynamic:(int)rCode;
- (void)adjustBoundsWith:(NSString *)string :(NSFont *)font :(int)justify :(NSRect *)bounds;
- (NSMutableString *)removeHTMLJunk:(NSMutableString *)inString;
- (NSFont *)findClosestFontMatchTo:(NSString *)fontName :(float)fSize;
- (NSMutableString *)removeSpaces:(NSString *)inString;
- (NSMutableString *)removeString:(NSString *)face fromString:(NSString *)inString;
- (void)startTrill:(GuidoTag *)tag;
- (void)endTrill:(GuidoTag *)tag;
- (void)addTrillUsing:(GuidoTag *)tag;
- (void)loadNoteFormat:(GuidoTag *)tag;
- (void)startGrace:(GuidoTag *)tag;
- (void)getGraceDur:(GuidoTag *)tag;
- (void)endGrace:(GuidoTag *)tag;
- (void)checkSlur:(NWNote *)oldNote :(NWGraceNote *)newNote;
- (void)loadCrossStaff:(GuidoTag *)tag;
- (void)loadLabel:(GuidoTag *)tag;
- (void)startFermata:(GuidoTag *)tag :(int)fType;
- (void)endFermata:(GuidoTag *)tag;
- (void)startHarmonics:(GuidoTag *)tag;
- (void)endHarmonics:(GuidoTag *)tag;
- (void)getFermataPos:(GuidoTag*)tag;
- (void)loadArticulation:(GuidoTag *)tag;
- (void)pastePageText;
- (void)setStemPos:(GuidoTag *)tag;
- (void)startHLine:(GuidoTag *)tag;
- (void)endHLine:(GuidoTag *)tag;
- (int)getLineTypeFrom:(int)type :(int)start :(int)end;
- (void)addLineUsingData:(GDLine)data;
- (NSUInteger)couldBeTempo:(NSString *)uString;
- (void)startOctava:(GuidoTag *)tag;
- (void)endOctava:(GuidoTag *)tag;
- (void)loadBraceFormat:(GuidoTag *)tag;
- (void)addRestPosUsing:(GuidoTag *)tag;
- (void)addArpeggioUsing:(GuidoTag *)tag;
- (void)calcArpeggio;
- (void)addRehearsalUsing:(GuidoTag *)tag;
- (void)parseTempoStruct;
- (BOOL)isASmallNumber:(NSString *)testString;
- (void)loadMeasureFormat:(GuidoTag *)tag;
- (void)formatSystemsUsingWidths;
- (void)addRehearsal:(GuidoTag *)tag;
- (void)loadTickBarline:(GuidoTag *)tag;
- (void)loadShortBarline:(GuidoTag *)tag;
- (void)loadNoBarline:(GuidoTag *)tag;
- (void)glissBegin:(GuidoTag *)tag;
- (void)glissEnd:(GuidoTag *)tag;
- (void)addBreathMark:(GuidoTag *)tag;
- (BOOL)isAnyRest:(int)rCode;
- (void)loadAbbrev:(GuidoTag *)tag;
- (void)tupletBegin:(GuidoTag *)tag;
- (void)tupletEnd:(GuidoTag *)tag;
- (float)getBeatOffset:(GuidoTag *)tag;
- (void)loadSymbol:(GuidoTag *)tag;
- (void)startSymbol:(GuidoTag *)tag :(int)which;
- (int)getTrillAcc:(GuidoTag *)tag;
- (int)getSymbolTrillAcc:(GuidoTag *)tag;
- (void)startTie:(GuidoTag *)tag;
- (void)endTie:(GuidoTag *)tag;
- (void)addToTie:(NWNote *)note :(int)instance;
- (void)addToNewTie:(NWNote *)note :(int)instance;
- (void)massageTime:(int)mFactor :(int *)tt1 :(int *)de1 :(int *)tt2 :(int *)de2 :(int *)tt3 :(int *)de3 :(int *)tt4 :(int *)de4 :(int *)tt5 :(int *)de5 :(int *)tt6 :(int *)de6;
- (BOOL)mergeDynamic:(id)lastDyn :(int)rCode;
- (void)staffOnOff:(GuidoTag *)tag :(BOOL)onOff;
- (void)initVars;
- (void)buildTempoStruct:(NSString *)s1 :(float)durPos;
- (int)parseTempoInText:(NSString *)uString :(float)durPos;
- (void)getArticulationPos:(GuidoTag*)tag;
- (void)loadDocScale:(GuidoTag *)tag;
- (void)checkBeatAdjustment:(GuidoTag *)tag;
- (void)calcFingeredTrem:(GuidoTag *)tag;
- (BOOL)checkSibeliusDynamic:(NSFont *)font :(GuidoTag *)tag :(NSString *)uString;

@end
