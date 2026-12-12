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

/*******************************/
#import "NWAll.h"
@class ScoreView;
/*******************************/
@interface PageView : NSView
/*******************************/
{
	int		pageNumber;
	int 	cStaff;
	float 	cBeatPos;
	int 	cMeasure;
	ScoreView *score;
	float 	scale;
	NSMutableArray *hGuideList;
	NSMutableArray *vGuideList;
	float	lastvp, lasthp;
	float 	multiPageStartX;
	BOOL	gShift;
	NSRect  cursorRect;
    
    CALayer *playbackCursor;
    CALayer *playbackBeatCursor;
    CGRect offScreenRect;
    CGRect oldPlaybackRect;

}
/*******************************/

- (void)drawFlashOnly:(NSRect)where :(float)tempo :(float)bMult;
- (void)resetCursorRect;
- (void)drawLastLocation;
- (id)initWithFrame:(NSRect)frameRect;
- (void)drawRect:(NSRect)rects;
- (void)drawEditRect:(NSEvent *)nextEvent;
- (void)createScoreArrow:(NSEvent *)theEvent :(int)checkMask;
- (void)drawScoreArrow:(NSEvent *)nextEvent;
- (void)drawStartScoreArrow;
- (void)drawAllScoreArrows;
- (void)createEditRect:(int)checkMask;
- (NWStaff *)getPosition:(int *)theMeasure from:(NSPoint)thePoint;
- (void)removeEditRect;
- (void)removeEditRectAndReset;
- (void)dragVABar;
- (BOOL)checkVerticalPos:(NSPoint)cPos;
- (void)setPageValues:(int)staff :(int)measure :(float)bPos;
- (void)mouseDown:(NSEvent *)theEvent;
- (void)mouseUp:(NSEvent *)theEvent;
- (void)setNAScore:(ScoreView *)theScore;
- (void)setPageNumber:(int)pNum;
- (int)cStaff;
- (int)cMeasure;
- (float)cBeatPos;
- (void)adjustToGrid:(CGFloat *)pos :(CGFloat)gSize;
- (void)adjustToImageGrid:(id)theImage :(NSPoint *)thePoint;
- (void)adjustToImageGridY:(id)theImage :(NSPoint *)thePoint;
- (void)adjustToImageGridX:(id)theImage :(NSPoint *)thePoint;
- (NSArray *)hideButtons;
- (void)restoreButtons:(NSArray *)viewList;
- (void)setPageScale:(float)newScale;
- (float)scale;
- (void)insertProc:(NSEvent *)theEvent :(int)theMask;
- (void)selectProc:(NSEvent *)theEvent :(int)theMask;
- (void)selectScoreProc:(NSEvent *)theEvent :(int)theMask;
- (void)placeCursorProc:(NSEvent *)theEvent :(int)theMask withOffset:(float)dist;
- (void)insertTextProc:(NSEvent *)theEvent :(int)theMask;
- (void)quickScrawlProc:(NSEvent *)theEvent :(int)theMask;
- (void)positionCursor:(NSPoint)currentPos;
- (void)undrawEditRect;
- (void)moveAndPlay:(id)theImage :(NSPoint)thePos;
- (NSRect)editRect;
- (void)removeInstance;
- (void)insertDimProc:(NSEvent *)theEvent :(int)theMask;
- (void)insertMaxProc:(NSEvent *)theEvent :(int)theMask;
- (void)insertFWDProc:(NSEvent *)theEvent :(int)theMask;
- (void)insertPFWDProc:(NSEvent *)theEvent :(int)theMask;
- (void)insertGFWDProc:(NSEvent *)theEvent :(int)theMask;
- (void)insertLFWDProc:(NSEvent *)theEvent :(int)theMask;
- (void)insertKillFWDProc:(NSEvent *)theEvent :(int)theMask;
- (void)drawSlurProc:(NSEvent *)theEvent :(int)theMask;
- (void)drawCrescProc:(NSEvent *)theEvent :(int)theMask;
- (void)drawLineProc:(NSEvent *)theEvent :(int)theMask;
- (void)drawRectProc:(NSEvent *)theEvent :(int)theMask;
- (void)drawCircleProc:(NSEvent *)theEvent :(int)theMask;
- (void)drawMRestProc:(NSEvent *)theEvent :(int)theMask;
- (void)drawTrillProc:(NSEvent *)theEvent :(int)theMask;
- (void)drawOctProc:(NSEvent *)theEvent :(int)theMask;
- (void)drawArpProc:(NSEvent *)theEvent :(int)theMask;
- (void)drawBeamProc:(NSEvent *)theEvent :(int)theMask;
- (void)drawTupletProc:(NSEvent *)theEvent :(int)theMask;		
- (void)drawCurveProc:(NSEvent *)theEvent :(int)theMask;		
- (int)startStaffNum;
- (int)endStaffNum;
- (int)startMNum;
- (int)endMNum;
- (int)pageNumber;
- (void)moveSelectedImages:(NSPoint)mPos :(NSEvent *)theEvent :(int)theMask;
- (void)moveSelectedImage:(id)theImage :(NSPoint)offPos;
- (void)moveImage:(id)theImage :(NSEvent *)theEvent :(NSPoint *)cPos :(int)theMask;
- (void)moveOneImage:(id)theImage :(NSPoint)newPos;
- (void)adjustOneImage:(id)theImage :(NSPoint)newPos;
- (void)stretchOneImage:(id)theImage :(NSPoint)newPos;
- (void)selectEntirePage;
- (void)linkObjects:(ScoreView *)theScore;
- (NSRect)editRectAt:(int)index;
- (int)numRects;
- (BOOL)scrollPointToVisible:(NSPoint)point;
- (void)checkScroll:(NSPoint)cPoint;
- (void)graySelectedNotes;
- (void)grayNotes;
- (void)drawGuides;
- (NSMutableArray *)vGuideList;
- (NSMutableArray *)hGuideList;
- (void)reselect;
- (NSData *)dataWithPDFInsideRect:(NSRect)rect;
- (void)writePDFInsideRect:(NSRect)aRect toPasteboard:(NSPasteboard *)pboard;
- (const NSRect *)rectList;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)drawRulerPos:(NSPoint)location;
- (void)drawAllEditRects;
- (void)clearScoreArrows;
- (void)ungrayNotes;
- (void)regrayNotes;
- (NSRect)calcEditRects;
- (void)displayAllEditRects;
- (float)multiPageStartX;
- (void)setMultiPageStartX:(float)pos;
- (const int *)pageNumList;
- (int)printingPage;
- (void)moveAndPlayAndAdjust:(id)theImage :(NSPoint)thePos;
- (void)checkRulerGuides;
- (float)startX;
- (float)endX;
- (void)setPrintingPage;
- (void)addHeaderTextToSelection;
- (BOOL)gShift;
- (void)showSelectedNotes;
- (void)unShowSelectedNotes;
- (void)setScaleDown:(float)sd;
- (void)setFlashType:(int)sType;
#ifdef NA_VERSION_3
- (void)adjustSlurExtra:(id)theImage :(NSEvent *)theEvent :(NSPoint *)cPos :(int)theMask :(int)slurControl;
#endif

- (void)beginDocument;
- (void)endDocument;
- (void)beginPageInRect:(NSRect)r atPlacement:(NSPoint)loc;
- (void)endPage;
- (BOOL)knowsPagesFirst:(int *)firstPageNum last:(int *)lastPageNum;
- (NSRect)rectForPage:(int)page;
- (void)drawSlur5Proc:(NSEvent *)theEvent :(int)theMask;
- (void)clearRects;
- (void)drawFreehandProc:(NSEvent *)theEvent :(int)theMask :(int)whichType;
- (void)setPlayBackCursor:(CGRect)rect :(float)tempo :(float)bMult;
- (void)initVars;
@end

@interface PageView(Ruler)

- (void)setRulerOffsets;
- (void)removeRulers;
- (void)createRulers;
- (void)updateRuler;
- (void)updateRulers:(NSPoint)thePoint;
- (void)loadGuides;
- (void)saveGuides;
- (void)saveVGuides:(NSRulerView *)aRuler;
- (void)saveHGuides:(NSRulerView *)aRuler;
- (void)saveHGuidesMulti:(NSRulerView *)aRuler;
- (void)loadHGuides;
- (void)loadVGuides;

- (BOOL)rulerView:(NSRulerView *)aRulerView
    shouldMoveMarker:(NSRulerMarker *)aMarker;
- (float)rulerView:(NSRulerView *)aRulerView
    willMoveMarker:(NSRulerMarker *)aMarker
    toLocation:(float)location;
- (void)rulerView:(NSRulerView *)aRulerView
    didMoveMarker:(NSRulerMarker *)aMarker;
- (BOOL)rulerView:(NSRulerView *)aRulerView
    shouldRemoveMarker:(NSRulerMarker *)aMarker;
- (void)rulerView:(NSRulerView *)aRulerView
    didRemoveMarker:(NSRulerMarker *)aMarker;
- (BOOL)rulerView:(NSRulerView *)aRulerView
    shouldAddMarker:(NSRulerMarker *)aMarker;
- (float)rulerView:(NSRulerView *)aRulerView
    willAddMarker:(NSRulerMarker *)aMarker
    atLocation:(float)location;
- (void)rulerView:(NSRulerView *)aRulerView
    didAddMarker:(NSRulerMarker *)aMarker;
- (void)rulerView:(NSRulerView *)aRulerView
    handleMouseDown:(NSEvent *)theEvent;
- (void)rulerView:(NSRulerView *)aRulerView
    willSetClientView:(NSView *)newClient;

@end
