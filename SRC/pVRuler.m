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

#import "NWAll.h"
/*********************************/
@implementation PageView(Ruler)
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
    vGuideImage = [[NSImage alloc] initByReferencingFile:path];
    path = [mainBundle pathForResource:@"hMarker5" ofType:@"tiff"];  // was hMarker5
    hGuideImage = [[NSImage alloc] initByReferencingFile:path];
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
        newGuide = [[GuidePoint alloc] init];
        [newGuide setGuidePosition:[aMarker markerLocation]];
        [hGuideList addObject:newGuide];
        updateRect = NSMakeRect([aMarker markerLocation]-4.0, 0.0, 8.0, MAX_LINE_LEN);
    }
    else {
        newGuide = [[GuidePoint alloc] init];
        [newGuide setGuidePosition:[aMarker markerLocation]];
        [vGuideList addObject:newGuide];
        updateRect = NSMakeRect(0.0, [aMarker markerLocation]-4.0, MAX_LINE_LEN, 8.0);
   }
    [aMarker setRemovable:YES];
    [self display];
//    [[self window] flushWindow];
    return;
}
/*****************************************/
- (void)rulerView:(NSRulerView *)aRulerView
    handleMouseDown:(NSEvent *)theEvent
{
    NSRulerMarker *newMarker;
    if ([aRulerView orientation] == NSHorizontalRuler) {
        newMarker = [[NSRulerMarker alloc] initWithRulerView:aRulerView
            markerLocation:0.0 image:vGuideImage imageOrigin:NSMakePoint(5.0, 12.0)];
    } else {
        newMarker = [[NSRulerMarker alloc] initWithRulerView:aRulerView
            markerLocation:0.0 image:hGuideImage imageOrigin:NSMakePoint(8.0, 5.0)];
    }
    [aRulerView trackMarker:newMarker withMouseEvent:theEvent];
    return;
}
/*****************************************/
- (void)rulerView:(NSRulerView *)aRulerView
    willSetClientView:(NSView *)newClient
{
    if ([aRulerView orientation] == NSHorizontalRuler) {
        [self saveHGuides:aRulerView];
    }
    else {
        [self saveVGuides:aRulerView];
    }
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
		if (lastvp != newPoint.y) {
			[vertRuler moveRulerlineFromLocation:lastvp toLocation:newPoint.y];
			[vertRuler moveRulerlineFromLocation:0.0 toLocation:0.0];
			lastvp = newPoint.y;
		}
        newPoint = [self convertPoint:thePoint toView:horizRuler];
		if (lasthp != newPoint.x) {
			[horizRuler moveRulerlineFromLocation:lasthp toLocation:newPoint.x];
			[horizRuler moveRulerlineFromLocation:0.0 toLocation:0.0];
			lasthp = newPoint.x;
		}
    }
}
/**********************************/
- (void)saveHGuides:(NSRulerView *)aRuler
{
    id newGuide;
    float pos;
    NSImage *image;
    NSSize imageSize;
    NSRulerMarker *aMarker;
    NSEnumerator *enum1 = [[aRuler markers] objectEnumerator];
	if ([[aRuler markers] count]) {
		imageSize = [[[[aRuler markers] objectAtIndex:0] image] size];
		if (imageSize.height == 20.0 && imageSize.width == 12.0) {
			[hGuideList removeAllObjects];	
			while ((aMarker = [enum1 nextObject])) {
				pos = [aMarker markerLocation];
				image = [aMarker image];
				imageSize = [image size];
				if (imageSize.height == 20.0 && imageSize.width == 12.0) {
					newGuide = [[GuidePoint alloc] init];  
					[newGuide setGuidePosition:pos];
					[hGuideList addObject:newGuide];
				}
			}
		}
    }
}
/**********************************/
- (void)saveHGuidesMulti:(NSRulerView *)aRuler
{
    id newGuide;
    float pos;
	NSRect pageBounds = [self bounds];
    NSImage *image;
    NSSize imageSize;
    NSRulerMarker *aMarker;
    NSEnumerator *enum1 = [[aRuler markers] objectEnumerator];
	if ([[aRuler markers] count]) {
		imageSize = [[[[aRuler markers] objectAtIndex:0] image] size];
		if (imageSize.height == 20.0 && imageSize.width == 12.0) {
			[hGuideList removeAllObjects];	
			while ((aMarker = [enum1 nextObject])) {
				pos = [aMarker markerLocation];
				if (pos >= multiPageStartX && pos <= pageBounds.size.width + multiPageStartX) {
					image = [aMarker image];
					imageSize = [image size];
					if (imageSize.height == 20.0 && imageSize.width == 12.0) {
						newGuide = [[GuidePoint alloc] init];  
						[newGuide setGuidePosition:pos - multiPageStartX];
						[hGuideList addObject:newGuide];
					}
				}
			}
		}
    }
}
/**********************************/
- (void)saveVGuides:(NSRulerView *)aRuler
{
    id newGuide;
    float pos;
    NSRulerMarker *aMarker;
    NSEnumerator *enum1 = [[aRuler markers] objectEnumerator];
    [vGuideList removeAllObjects];
    while ((aMarker = [enum1 nextObject])) {
        pos = [aMarker markerLocation];
        newGuide = [[GuidePoint alloc] init]; 
        [newGuide setGuidePosition:pos];
        [vGuideList addObject:newGuide];
    }
}
/**********************************/
- (void)loadHGuides
{
    id guide;
    NSEnumerator *enum1;
    NSScrollView *scrollView = [self enclosingScrollView];
    NSRulerView *horizRuler;
    NSRulerMarker *newMarker;
    if (!scrollView) return;
    horizRuler = [scrollView horizontalRulerView];
    enum1 = [hGuideList objectEnumerator];
    while ((guide = [enum1 nextObject])) {
        newMarker = [[NSRulerMarker alloc] initWithRulerView:horizRuler
            markerLocation:[guide getPosition] + multiPageStartX image:vGuideImage imageOrigin:NSMakePoint(5.0, 12.0)];
        [horizRuler addMarker:newMarker];
        [newMarker setRemovable:YES];
    }
}
/**********************************/
- (void)loadVGuides
{
    id guide;
    NSEnumerator *enum1;
    NSScrollView *scrollView = [self enclosingScrollView];
    NSRulerView *vertRuler;
    NSRulerMarker *newMarker;
    if (!scrollView) return;
    vertRuler = [scrollView verticalRulerView];
    enum1 = [vGuideList objectEnumerator];
    while ((guide = [enum1 nextObject])) {
        newMarker = [[NSRulerMarker alloc] initWithRulerView:vertRuler
            markerLocation:[guide getPosition] + multiPageStartX image:hGuideImage imageOrigin:NSMakePoint(8.0, 5.0)];
        [vertRuler addMarker:newMarker];
        [newMarker setRemovable:YES];
    }
}
/*********************************/
- (void)loadGuides
{
    id guide;
    NSEnumerator *enum1;
    NSScrollView *scrollView = [self enclosingScrollView];
    NSRulerView *horizRuler;
    NSRulerView *vertRuler;
    NSRulerMarker *newMarker;
    if (!scrollView) return;
    horizRuler = [scrollView horizontalRulerView];
    vertRuler = [scrollView verticalRulerView];
    enum1 = [hGuideList objectEnumerator];
    while ((guide = [enum1 nextObject])) {
        newMarker = [[NSRulerMarker alloc] initWithRulerView:horizRuler
            markerLocation:[guide getPosition] image:vGuideImage imageOrigin:NSMakePoint(5.0, 12.0)];
        [horizRuler addMarker:newMarker];
        [newMarker setRemovable:YES];
    }
    enum1 = [vGuideList objectEnumerator];
    while ((guide = [enum1 nextObject])) {
        newMarker = [[NSRulerMarker alloc] initWithRulerView:vertRuler
            markerLocation:[guide getPosition] image:hGuideImage imageOrigin:NSMakePoint(8.0, 5.0)];
        [vertRuler addMarker:newMarker];
        [newMarker setRemovable:YES];
    }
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
