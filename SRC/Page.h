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

@class ScoreView;
@class NWNoteWriterStaff;

@interface Page : NSObject
/*********************************************************************/
{
	ScoreView *score;
	PageNumber *pNumber;
	int firstMeasure;
	int lastMeasure;
	NSMutableArray *systemList;
	PageButtonV *pageButtonT;
	PageButtonH *pageButtonL;
	PageButtonV *pageButtonB;
	PageButtonH *pageButtonR;
	int pageNumber;
	float pageHeight;
	float pageWidth;
	float topMargin;
	float bottomMargin;
	float leftMargin;
	float rightMargin;
	BOOL hasSystemDividers;
	short nwPageStaffPos[StdArraySize+1];
	NSMutableArray *nwStaffList;
	NWNoteWriterStaff *currentNWStaff;
	float cursorPos;
//	BOOL fastAccess;
}
/*********************************************************************/
- (id)init;
- (void)createPageButtons:(id)theView;
- (void)setMargins:(float)tM :(float)bM :(float)lM :(float)rM;
- (void)setSize:(float)width :(float)height;
- (NWStaff *)staffFromMeasure:(int)measure num:(int)sNum;
- (System *)systemFromMeasure:(int)measure;
- (NWStaff *)bottomStaffFromMeasure:(int)measure;
- (int)numStavesFromMeasure:(int)measure;
- (void)setBottomMargin;
- (void)addSystem;
- (void)addStaffToSystem:(NWStaff *)theStaff;
- (void)addClefToSystem:(NWClef *)theClef;
- (void)createPageNumber;
- (PageNumber *)pNumber;
- (void)setFirstMeasure:(int)measure;
- (void)setLastMeasure:(int)measure;
- (int)firstMeasure;
- (int)lastMeasure;
- (void)setStartMeasure:(int)measure;
- (void)setMeasuresPer:(int)measures;
- (NSMutableArray *)systemList;
- (MSpine *)getMSpine:(int)measure;
- (void)resetMeasureRects;
- (void)drawBraces;
- (void)drawStaves;
- (void)drawClefs;
- (void)drawSpine;
- (void)drawBarlines;
- (void)drawButtons;
- (void)drawImages;
- (void)drawKeySignature;
- (void)drawPageButtons;
- (System *)nextSystem:(System *)prevSystem;
- (System *)prevSystem:(System *)nextSystem;
- (int)pageNumber;
- (void)setPageNumber:(int)pNum;
- (void)setNAScore:(ScoreView *)theScore;
- (System *)findSystemFromY:(float)yPos;
- (BOOL)firstInSystem:(int)mNum;
- (BOOL)lastInSystem:(int)mNum;
- (float)lyricPositionOnStaff:(NWStaff *)theStaff;
- (System *)systemFromStaff:(NWStaff *)theStaff;
- (NWStaff *)gStaffFromMeasure:(int)measure num:(int)gNum;
- (void)resetPageMeasures;
- (System *)removeFirstSystem:(BOOL)centre;
- (void)insertLastSystem:(System *)lastSystem :(BOOL)centre;
- (System *)removeLastSystem:(BOOL)centre;
- (void)insertFirstSystem:(System *)firstSystem :(BOOL)centre;
- (void)deleteSystems:(int)delSystems :(BOOL)centre;
- (void)insertSystems:(int)addSystems :(BOOL)centre;
- (void)centreSystems;
- (void)repositionSystems;
- (int)countStaves;
- (ScoreView *)score;
- (void)refreshPage;
- (void)resetBottomMargin;
- (void)adjustMarginV:(SystemButton *)button;
- (void)adjustMarginH:(SystemButton *)button;
- (void)adjustTopMargin;
- (void)adjustBottomMargin;
- (void)adjustLeftMargin;
- (void)adjustRightMargin;
- (void)doTopMargin:(float)newTop;
- (void)doBottomMargin:(float)newBottom;
- (void)doRightMargin:(float)newRight;
- (void)doLeftMargin:(float)newLeft;
- (float)pageHeight;
- (float)pageWidth;
- (float)leftMargin;
- (float)rightMargin;
- (float)topMargin;
- (float)bottomMargin;
- (void)drawPageNumber;
- (void)removePageButtons;
- (void)addPageButtonsToView:(id)pView;
- (int)countStavesTo:(NWStaff *)theStaff;
- (void)setSpaceAfterSystem:(int)sysNum :(float)distance;
- (void)setSpaceNoDraw:(int)sysNum :(float)distance;
- (void)linkObjects:(ScoreView *)theScore;
- (void)drawBackGroundGraphics;
- (void)newSize:(float)width :(float)height;
- (BOOL)hasStaff:(NWStaff *)theStaff;
- (void)drawSystemDividers;
- (BOOL)hasSystemDividers;
- (void)setHasSystemDividers:(BOOL)yesOrNo;
- (void)addTimeSignatures;
- (void)addTSTo:(System *)theSystem with:(MeasureInfo *)mInfo at:(float)xPos;
- (void)setSpaceNoDrawWith:(id)system :(float)distance;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)drawBackgroundNumber:(int)num in:(NSRect)bounds;
- (BOOL)isRightMargin:(id)button;
- (BOOL)isTopMargin:(id)button;
- (float)undoPageLButton:(float)bLoc;
- (float)undoPageRButton:(float)bLoc;
- (float)undoPageTButton:(float)bLoc;
- (float)undoPageBButton:(float)bLoc;
- (void)drawSymbolText:(id)pView;
- (void)updateAfterDelete:(int)delMeasures;
- (void)doBottomMarginNoRedraw:(float)newBottom;
- (void)doTopMarginNoRedraw:(float)newTop;
- (void)doRightMarginNoRedraw:(float)newRight;
- (void)doLeftMarginNoRedraw:(float)newLeft;
- (void)loadNWStaffData:(PageFileData *) nwData;
- (void)addNWStaff:(NWNoteWriterStaff *)staff;
- (void)removeNWStaff:(NWNoteWriterStaff *)staff;
- (NWNoteWriterStaff *)findNWStaff:(int)yPos;
- (NWNoteWriterStaff *)findNWStaffFrom:(int)sNum;
- (NWNoteWriterStaff *)findNWStaffWithNum:(int)sNum;
- (NWNoteWriterStaff *)currentNWStaff;
- (NWNoteWriterStaff *)findNextNWStaff;
- (NWNoteWriterStaff *)findPreviousNWStaff;
- (float)cursorPos;
- (void)setCursorPos:(float)cPos;
- (NWNoteWriterStaff *)shiftToNextStaff:(NWNoteWriterStaff *)cStaff;
- (NWNoteWriterStaff *)shiftToPreviousStaff:(NWNoteWriterStaff *)cStaff;
- (NWNoteWriterStaff *)findNWStaffOnLoad:(int)staffNum;
- (void)insertSystemAfter:(System *)whichSystem :(int)numMeasures;
- (void)insertSystemAtTop:(int)numMeasures;
- (int)totalMeasures;
- (void)checkMeasures;
- (void)drawCrescAndTrillsCrossing:(int)mNum;
- (void)adjustCrescAndTrillsCrossing:(int)mNum;
- (void)drawScoreDurations;
- (System *)findSystemAboveFromY:(float)yPos;
- (void)clearFastAccess;
- (void)buildFastAccess;
- (void)drawCautionaries;
- (void)drawSystemStructure;
- (void)oldLoadNWStaffDataFromScore;
@end
