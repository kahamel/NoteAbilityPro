/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import "NWAll.h"
#import "PreviewView.h"

/*********************************/
@implementation PreviewView(Ruler)
/*********************************/
static NSImage *vGuideImage;
static NSImage *hGuideImage;
extern int measurementUnit;
/*****************************************/
- (void)createRulers
{
    NSScrollView *scrollView = [self enclosingScrollView];
    if (!scrollView) return;
    [scrollView setHasHorizontalRuler:YES];
    [scrollView setHasVerticalRuler:YES];
    [scrollView setRulersVisible:YES];
    [[scrollView horizontalRulerView] setClientView:self];
    [[scrollView verticalRulerView] setClientView:self];
    [[scrollView horizontalRulerView] setReservedThicknessForMarkers:12.0];
    [[scrollView verticalRulerView] setReservedThicknessForMarkers:12.0];
    [[scrollView verticalRulerView] setRuleThickness:20.0];
    if (measurementUnit == NSInchUnit) {
        [[scrollView horizontalRulerView] setMeasurementUnits:@"Inches"];
        [[scrollView verticalRulerView] setMeasurementUnits:@"Inches"];
    }
    else if (measurementUnit == NSCentimeterUnit) {
        [[scrollView horizontalRulerView] setMeasurementUnits:@"Centimeters"];
        [[scrollView verticalRulerView] setMeasurementUnits:@"Centimeters"];
    }
    else if (measurementUnit == NSPointUnit) {
        [[scrollView horizontalRulerView] setMeasurementUnits:@"Points"];
        [[scrollView verticalRulerView] setMeasurementUnits:@"Points"];
    }
    else if (measurementUnit == NSPicaUnit) {
        [[scrollView horizontalRulerView] setMeasurementUnits:@"Picas"];
        [[scrollView verticalRulerView] setMeasurementUnits:@"Picas"];
    }
    [self setRulerOffsets];
    [self loadGuides];
	[[self window] setAcceptsMouseMovedEvents:YES];
    return;
}
/*****************************************/
- (void)removeRulers
{
    NSScrollView *scrollView = [self enclosingScrollView];
    NSRulerView *horizRuler;
    NSRulerView *vertRuler;
    if (!scrollView) return;
    horizRuler = [scrollView horizontalRulerView];
    vertRuler = [scrollView verticalRulerView];
    if (horizRuler) {
        [self saveHGuides:horizRuler];
        [self saveVGuides:vertRuler];
    }
    [scrollView setHasHorizontalRuler:NO];
    [scrollView setHasVerticalRuler:NO];
    [scrollView setRulersVisible:NO];
// KH APRIL 9
    [scrollView setVerticalRulerView:NULL];
    [scrollView setHorizontalRulerView:NULL];
///////
	[[self window] setAcceptsMouseMovedEvents:NO];
    return;
}
/*****************************************/
/*****************************************/
- (void)setRulerOffsets
{
    NSScrollView *scrollView = [self enclosingScrollView];
    NSRulerView *horizRuler;
    NSRulerView *vertRuler;
    NSView *docView;
    NSView *clientView;
    NSPoint zero;
    docView = [scrollView documentView];
    clientView = self;
    if (!scrollView) return;
    horizRuler = [scrollView horizontalRulerView];
    vertRuler = [scrollView verticalRulerView];
    zero = [docView convertPoint:[clientView bounds].origin fromView:clientView];
    [horizRuler setOriginOffset:zero.x - [docView bounds].origin.x];
    [vertRuler setOriginOffset:zero.y - [docView bounds].origin.y];
    return;
}
/*****************************************/
/*
        this is called when a new page is loaded
        The ruler should set its clientView to self (since this is now the
        documentView) and the VGuideList and HGuideList should be set as the
        markers for the ruler
*/
/*****************************************/
- (void)updateRuler
{
    NSScrollView *scrollView;
    NSRulerView *vertRuler, *horizRuler;
    scrollView = [self enclosingScrollView];
    if (!scrollView) return;
    vertRuler = [scrollView verticalRulerView];
    if (!vertRuler) return;
     horizRuler = [scrollView horizontalRulerView];
    if (!horizRuler) return;
    [vertRuler setClientView:self];
    [horizRuler setClientView:self];
    [self loadGuides];
}
/*****************************************/
- (BOOL)isFlipped
{
        return NO;
}
/*****************************************/
+ (void)initialize
{
    static BOOL beenHere = NO;
    NSBundle *mainBundle;
    NSString *path;
    if (beenHere) return;
    beenHere = YES;
    mainBundle = [NSBundle mainBundle];
    path = [mainBundle pathForResource:@"vMarker5" ofType:@"tiff"]; // was vMarker5
    vGuideImage = [[NSImage allocWithZone:[self zone]] initByReferencingFile:path];
    path = [mainBundle pathForResource:@"hMarker5" ofType:@"tiff"];  // was hMarker5
    hGuideImage = [[NSImage allocWithZone:[self zone]] initByReferencingFile:path];
    return;
}

/*****************************************/
/*****************************************/
/*****************************************/
static float saveLocation;

- (BOOL)rulerView:(NSRulerView *)aRulerView
    shouldMoveMarker:(NSRulerMarker *)aMarker
{
    saveLocation = [aMarker markerLocation];
    return YES;
}
/*****************************************/
- (float)rulerView:(NSRulerView *)aRulerView
    willMoveMarker:(NSRulerMarker *)aMarker
    toLocation:(float)location
{
    return location;
}
/*****************************************/
- (void)rulerView:(NSRulerView *)aRulerView
    didMoveMarker:(NSRulerMarker *)aMarker
{
    NSRect updateRect, oldRect;
    if ([aRulerView orientation] == NSHorizontalRuler){
                updateRect = NSMakeRect([aMarker markerLocation]-1.0, 0.0, 3.0, MAX_LINE_LEN);
                oldRect = NSMakeRect(saveLocation-1.0, 0.0, 3.0, MAX_LINE_LEN);
    }
    else {
        updateRect = NSMakeRect(0.0, [aMarker markerLocation]-1.0, MAX_LINE_LEN, 3.0);
        oldRect = NSMakeRect(0.0, saveLocation-1.0, MAX_LINE_LEN, 3.0);
    }
    [self setNeedsDisplayInRect:NSUnionRect(updateRect, oldRect)];
    return;
}
/*****************************************/
- (BOOL)rulerView:(NSRulerView *)aRulerView
    shouldRemoveMarker:(NSRulerMarker *)aMarker
{
    return YES;
}
/*****************************************/
- (void)rulerView:(NSRulerView *)aRulerView
    didRemoveMarker:(NSRulerMarker *)aMarker
{
    NSRect updateRect;
    if ([aRulerView orientation] == NSHorizontalRuler){
        updateRect = NSMakeRect([aMarker markerLocation]-4.0, 0.0, 8.0, MAX_LINE_LEN);
     }
    else {
        updateRect = NSMakeRect(0.0, [aMarker markerLocation]-4.0, MAX_LINE_LEN, 8.0);
     }
    [self setNeedsDisplayInRect:updateRect];
   return;
}
/*****************************************/
- (BOOL)rulerView:(NSRulerView *)aRulerView
    shouldAddMarker:(NSRulerMarker *)aMarker
{
   return YES;
}
/*****************************************/
- (float)rulerView:(NSRulerView *)aRulerView
    willAddMarker:(NSRulerMarker *)aMarker
    atLocation:(float)location
{
        return location;
}
/********************************/
- (void)rulerView:(NSRulerView *)aRulerView
    didAddMarker:(NSRulerMarker *)aMarker
{
    NSRect updateRect;
    id	newGuide;
    if ([aRulerView orientation] == NSHorizontalRuler) {
        newGuide = [[GuidePoint allocWithZone:[self zone]] init];
        [newGuide setGuidePosition:[aMarker markerLocation]];
        [hGuideList addObject:newGuide];
        updateRect = NSMakeRect([aMarker markerLocation]-4.0, 0.0, 8.0, MAX_LINE_LEN);
    }
    else {
        newGuide = [[GuidePoint allocWithZone:[self zone]] init];
        [newGuide setGuidePosition:[aMarker markerLocation]];
        [vGuideList addObject:newGuide];
        updateRect = NSMakeRect(0.0, [aMarker markerLocation]-4.0, MAX_LINE_LEN, 8.0);
   }
    [aMarker setRemovable:YES];
    [self display];
    [[self window] flushWindow];
    return;
}
/*****************************************/
- (void)rulerView:(NSRulerView *)aRulerView
    handleMouseDown:(NSEvent *)theEvent
{
    NSRulerMarker *newMarker;
    if ([aRulerView orientation] == NSHorizontalRuler) {
        newMarker = [[NSRulerMarker allocWithZone:[self zone]] initWithRulerView:aRulerView
            markerLocation:0.0 image:vGuideImage imageOrigin:NSMakePoint(5.0, 12.0)];
    } else {
        newMarker = [[NSRulerMarker allocWithZone:[self zone]] initWithRulerView:aRulerView
            markerLocation:0.0 image:hGuideImage imageOrigin:NSMakePoint(8.0, 5.0)];
    }
    [aRulerView trackMarker:newMarker withMouseEvent:theEvent];
    [newMarker release];
    return;
}
/*****************************************/
- (void)rulerView:(NSRulerView *)aRulerView
    willSetClientView:(NSView *)newClient
{
//    if ([aRulerView orientation] == NSHorizontalRuler) {
//        [self saveHGuides:aRulerView];
//    }
//    else {
//        [self saveVGuides:aRulerView];
//    }
    return;
}
/*****************************************/
/**********************************/
/**********************************/
- (void)updateRulers:(NSPoint)thePoint
{
    NSScrollView *scrollView = [self enclosingScrollView];
    NSRulerView *horizRuler;
    NSRulerView *vertRuler;
    NSPoint newPoint;
    if (!scrollView) return;
    horizRuler = [scrollView horizontalRulerView];
    vertRuler = [scrollView verticalRulerView];
    if (NSEqualPoints(thePoint, NSZeroPoint)) {
        [vertRuler moveRulerlineFromLocation:lastvp toLocation:-1.0];
        [horizRuler moveRulerlineFromLocation:lasthp toLocation:-1.0];
        lastvp = -1.0;
        lasthp = -1.0;
    }
    else {
        newPoint = [self convertPoint:thePoint toView:vertRuler];
		if (newPoint.y != lastvp) {
			[vertRuler moveRulerlineFromLocation:lastvp toLocation:newPoint.y];
			[vertRuler moveRulerlineFromLocation:0.0 toLocation:0.0];
			lastvp = newPoint.y;
		}
        newPoint = [self convertPoint:thePoint toView:horizRuler];
		if (newPoint.x != lasthp) {
			[horizRuler moveRulerlineFromLocation:lasthp toLocation:newPoint.x];
			[horizRuler moveRulerlineFromLocation:0.0 toLocation:0.0];
			lasthp = newPoint.x;
		}
    }
}
/**********************************/
- (void)saveHGuides:(NSRulerView *)aRuler
{
    id scrollView = [self enclosingScrollView];
	id page;
	NSEnumerator *enum1;
	enum1 = [[scrollView pageViewList] objectEnumerator];
	while ((page = [enum1 nextObject])) [page saveHGuidesMulti:aRuler];
}
/**********************************/
- (void)saveVGuides:(NSRulerView *)aRuler
{
//	id page;
//    NSEnumerator *enum1;
    id scrollView = [self enclosingScrollView];
	[[[scrollView pageViewList] objectAtIndex:0] saveVGuides:aRuler]; // save them on the first 
}
/**********************************/
- (void)loadGuides
{
    id page;
    NSEnumerator *enum1;
    id scrollView = [self enclosingScrollView];
    if (!scrollView) return;
	[[[scrollView pageViewList] objectAtIndex:0] loadVGuides]; // save them on the first page...
	enum1 = [[scrollView pageViewList] objectEnumerator];
	while ((page = [enum1 nextObject])) [page loadHGuides];
}
/**********************************/
- (void)saveGuides
{
    NSScrollView *scrollView = [self enclosingScrollView];
    NSRulerView *horizRuler;
    NSRulerView *vertRuler;
    if (!scrollView) return;
    horizRuler = [scrollView horizontalRulerView];
    vertRuler = [scrollView verticalRulerView];
    if (horizRuler) {
        [self saveHGuides:horizRuler];
        [self saveVGuides:vertRuler];
    }
}
/**********************************/
@end
