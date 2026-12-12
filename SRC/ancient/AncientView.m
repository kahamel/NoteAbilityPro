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
#import "AncientView.h"
#import "NWAncient.h"
#import "SymbolView.h"
#include "fontEnums.h"
#import "CypherSymbolsDefs.h"
#include "AncientDefs.h"


static NWAncient *savedImage = nil;


@implementation AncientView

/*********************************************************************/


static float noteDurationArray[CC_NUM_DUR_VALS] = {4.0, 3.0, 2.0, 1.5, 1.0, 0.75, 0.5, 0.375, 0.25, 0.125};
//static NSString *keyArray[NUM_KEYS] = { @"Cb", @"Gb", @"Db", @"Ab", @"Eb", @"Bb", @"F", @"C", @"G", @"D", @"A", @"E", @"B", @"F#", @"C#" };
//static int keyStartArray[NUM_KEYS] = { 59, 66, 61, 68, 63, 70, 65, 60, 67, 62, 69, 64, 59, 66, 61};


/*********************************************************************/
#define SYMBOL_GRID 8.0
#define MID_X 80.0
#define MID_Y 80.0
#define GRID_MAX 200.0
#define GRID_LINE 0.5
#define GRID_THICK_LINE 1.5
#define NUM_VERT 10
#define NUM_HOR 8
#define LINE_SPACING (SYMBOL_GRID * 2.0)

/*********************************************************************/
- (id)initWithFrame:(NSRect)frameRect
{
	
	self = [super initWithFrame:frameRect];
    if (self) {
        mainAncient = [[AncientStruct alloc] init];
        pointSize = CC_VIEW_PT_SIZE;
        
        [mainAncient setScaleDegree:1];
        [mainAncient setPitch:ancientPitches[1]];
    }
    return self;
}
/*********************************************************************/
- (IBAction)sendPitchNumber:(id)sender;
{
    int tag = (int)[sender selectedTag];
    [mainAncient setScaleDegree:tag];
    [mainAncient setPitch:ancientPitches[tag]];
    [self display];
}
/*********************************************************************/
- (IBAction)sendDurationTagValue:(id)sender; //gets duration of note
{
	int tag = (int)[sender selectedTag];
	[mainAncient setNoteType:tag];
	[self setNeedsDisplay:YES];
}
/*********************************************************************/
/*********************************************************************/
- (IBAction)sendCircle:(id)sender; //gets the register number
{
	int tag = (int)[sender selectedTag];
    [mainAncient setCircleType:tag];
    [self setNeedsDisplay:YES];
}
/*********************************************************************/
- (IBAction)sendAddition:(id)sender; //gets the register number
{
    int tag = (int)[sender selectedTag];
    [mainAncient setAddition:tag];
    [self setNeedsDisplay:YES];
}
/*********************************************************************/
- (IBAction)sendAccidentalTagValue:(id)sender;
{
    [mainAncient setAncientAccidental:(int)[sender selectedTag]];
    [self setNeedsDisplay:YES];
}
/*********************************************************************/
- (void)drawMainAncient:(AncientStruct *)ancientStruct :(float)xPos :(float)yPos
{
    CGGlyph lString[2] = {0,0};
    int scaleDegree = [ancientStruct scaleDegree];
    NSPoint drawPoint = { xPos, yPos };
    
    if (scaleDegree != ANCIENT_REST) {
        float offX = pointSize * ancientXOffsets[scaleDegree + 2];
        float offY = pointSize * ancientYOffsets[scaleDegree + 2];
        
        NSFont *erhuFont = [NSFont fontWithName:@"Cypher" size:pointSize * CYPHER_SYMBOL_MULT];
        lString[0] = [erhuFont glyphWithName:ancientNames[scaleDegree + 2]];
        [DRAWER placeCypherCharAt:lString :1 :drawPoint.x + offX :drawPoint.y + offY :erhuFont];
        
        if ([mainAncient ancientAccidental] != NOACC) {
            [self drawAncientAcc:xPos :yPos :[mainAncient ancientAccidental] :pointSize];
        }

        drawPoint.x += (pointSize * 0.9);
        drawPoint.y -= (pointSize * .5);
        switch ([mainAncient addition]) {
            case 1:
                offX = pointSize * ancientXOffsets[18];
                offY = pointSize * ancientYOffsets[18];
                lString[0] = [erhuFont glyphWithName:ancientNames[18]];
                [DRAWER placeCypherCharAt:lString:1 :drawPoint.x + offX :drawPoint.y + offY :erhuFont];
                break;
            case 2:
                offX = pointSize * ancientXOffsets[20];
                offY = pointSize * ancientYOffsets[20];
                lString[0] = [erhuFont glyphWithName:ancientNames[20]];
                [DRAWER placeCypherCharAt:lString : 1 : drawPoint.x + offX : drawPoint.y + offY : erhuFont];
                break;
           case 3:
                offX = pointSize * ancientXOffsets[21];
                offY = pointSize * ancientYOffsets[21];
                lString[0] = [erhuFont glyphWithName:ancientNames[21]];
                [DRAWER placeCypherCharAt:lString : 1 : drawPoint.x + offX : drawPoint.y + offY : erhuFont];
                break;
        }
        drawPoint.x -= (pointSize * 0.9);
        drawPoint.y += (pointSize * .5);
        drawPoint.y += pointSize * CIRCLE_ABOVE;
        switch ([mainAncient circleType]) {
            case 0:
                offX = pointSize * ancientXOffsets[0];
                offY = pointSize * ancientYOffsets[0];
                lString[0] = [erhuFont glyphWithName:ancientNames[0]];
                [DRAWER placeCypherCharAt:lString : 1 : drawPoint.x + offX : drawPoint.y + offY : erhuFont];
                break;
            case 1:
                offX = pointSize * ancientXOffsets[1];
                offY = pointSize * ancientYOffsets[1];
                lString[0] = [erhuFont glyphWithName:ancientNames[1]];
                [DRAWER placeCypherCharAt:lString : 1 : drawPoint.x + offX : drawPoint.y + offY : erhuFont];
                break;
            case 2:
                break;
        }
    }
}
- (void)drawAncientAcc:(float) xPosition :(float)yPosition :(int)accType  :(float)pSize
{
    xPosition -= (pSize * ACC_XPOS_ANCIENT);
    yPosition += (pSize * ACC_YPOS_ANCIENT);
    float actualFontSize = pSize;
    float doubleFlatExtra = pSize * ACC_DFL_EXTRA;
    
    float dsExtra = pSize * ACC_DS_EXTRA;
    float shExtra = pSize * ACC_SH_EXTRA;
    float natExtra = pSize * ACC_NAT_EXTRA;
    [DRAWER setMusicFont:actualFontSize];
    
    switch (accType) {
        case DBLSHARP:
            [DRAWER placeMusicCharCodeAt:CG_DSHARP : 1 : xPosition-dsExtra : yPosition : actualFontSize];
            break;
        case SHARP:
            [DRAWER placeMusicCharCodeAt:CG_SHARP : 1 : xPosition-shExtra : yPosition : actualFontSize];
            break;
        case NATURAL:
            [DRAWER placeMusicCharCodeAt:CG_NATURAL : 1 :xPosition-natExtra : yPosition : actualFontSize];
            break;
        case FLAT:
            [DRAWER placeMusicCharCodeAt:CG_FLAT :  1 : xPosition : yPosition : actualFontSize];
            break;
        case DBLFLAT:
            [DRAWER placeMusicCharCodeAt:CG_DFLAT : 1 : xPosition-doubleFlatExtra : yPosition : actualFontSize];
            break;
        default: break;
    }
}

/*********************************************************************/
// the cypher accidental should be pinned to the number xa nd y location and offset by the pointSize of the number
// this should work properly both for full sized accidentals and ornament accidentals


- (void)drawRect:(NSRect)rects
{
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    float xPos = MID_X - 24.0;
    float yPos = MID_Y - 24.0;
    [[NSColor colorWithCalibratedRed:0.8 green:0.0 blue:0.0 alpha:1.0] set];
    [DRAWER drawLineWithWidth:0 : yPos : GRID_MAX : yPos : GRID_THICK_LINE];
    [DRAWER drawLineWithWidth:xPos : 0 : xPos : GRID_MAX : GRID_THICK_LINE];
    [[NSColor darkGrayColor] set];
    [[NSColor blackColor] set];
    NSFrameRectWithWidth([self bounds], 1.0);
	if (mainAncient) {
		[self drawMainAncient:mainAncient :xPos :yPos];
        if ([mainAncient hasTie]) {
            [self drawTie:xPos :yPos];
        }
    }
}
/*********************************************************************/
- (void)drawTie:(float)xPos :(float)yPos
{
    float xOff = pointSize * 1.25;
    float yOff = pointSize * -.9;
    CGGlyph lString[2] = {0,0};
    NSFont *erhuFont = [NSFont fontWithName:@"Cypher" size:pointSize * CYPHER_SYMBOL_MULT];
    lString[0] = [erhuFont glyphWithName:ancientNames[19]];
    [DRAWER placeCypherCharAt:lString :1 :xPos + xOff :yPos + yOff :erhuFont];
}
/*********************************************************************/
- (void)passKeyStroke:(unichar)c
{
    if (c == RETURN_KEY || c == ENTER_KEY) [self enterCypher:self];
    else if (c >= '0' && c <= '9') {
        [self processNumber:c - '0'];
    }
}
/*********************************************************************/
- (void)passMessage:(char *)string
{
    if (!strcmp(string, "q.") || !strcmp(string, "qe")) {
        [durationMatrix selectCellWithTag:3];
        [mainAncient setNoteType:3];
    }
    else if (!strcmp(string, "q")) {
        [durationMatrix selectCellWithTag:4];
        [mainAncient setNoteType:4];
        
    }
    else if (!strcmp(string, "e.") ||  !strcmp(string, "es")) {
        [durationMatrix selectCellWithTag:5];
        [mainAncient setNoteType:5];
        
    }
    else if (!strcmp(string, "e")) {
        [durationMatrix selectCellWithTag:6];
        [mainAncient setNoteType:6];
        
    }
    else if (!strcmp(string, "s.") || !strcmp(string, "st")) {
        [durationMatrix selectCellWithTag:7];
        [mainAncient setNoteType:7];
    }
    else if (!strcmp(string, "s")) {
        [durationMatrix selectCellWithTag:8];
        [mainAncient setNoteType:8];
        
    }
    else return;
    [self setNeedsDisplay:YES];
}
/*********************************************************************/
- (void)processNumber:(int)number
{
    [mainAncient setScaleDegree:number];

}
/*********************************************************************/
- (void)resetInterface
{
    [self setNeedsDisplay:YES];
}
/*********************************************************************/
- (IBAction)enterRest:(id)sender
{
    ScoreView *score = SCORE;
    if (score) {
        AncientStruct *newStruct = [mainAncient copy];
        float duration = 1.0;
        [newStruct setAddition:0];
        [newStruct setHasTie:NO];
        [newStruct setPitch:0];
        [newStruct setScaleDegree:ANCIENT_REST];
        [[CONTROLLER chooser] enterAncient:newStruct :duration :1 :1];
        int scaleDegree = [mainAncient scaleDegree];
        int pitch = [mainAncient pitch];
        mainAncient = [[AncientStruct alloc] init];
        [mainAncient setNoteType:(int)[durationMatrix selectedTag]];
        [mainAncient setScaleDegree:scaleDegree];
        [mainAncient setPitch:pitch];
        
        [self resetInterface];
        savedImage = nil;
    }
   
}
/*********************************************************************/
- (IBAction)enterCypher:(id)sender
{
    ScoreView *score = SCORE;
    if (score) {
        AncientStruct *newStruct = [mainAncient copy];
        float duration = noteDurationArray[[newStruct noteType]];
        if ([newStruct addition] == ANCIENT_EXTENDER) duration += 1.0;
        int tuplet = 1;
        int inTimeOf = 1;
        if ([tripletButton state]) {
            tuplet = 3;
            inTimeOf = 2;
        }
        else if ([quintupletButton state]) {
            tuplet = 5;
            inTimeOf = 4;
        }
        [[CONTROLLER chooser] enterAncient:newStruct :duration :tuplet :inTimeOf];
        int scaleDegree = [mainAncient scaleDegree];
        int pitch = [mainAncient pitch];
        mainAncient = [[AncientStruct alloc] init];
        [mainAncient setNoteType:(int)[durationMatrix selectedTag]];
        [mainAncient setScaleDegree:scaleDegree];
        [mainAncient setPitch:pitch];

        [self resetInterface];
        savedImage = nil;
    }
}
/**********************************************/
- (void)passCursorPosition:(int)mNum :(float)bPos
{
    [measureOutlet setIntValue:mNum + 1];
    [beatOutlet setFloatValue:bPos + 1.0];
}
/**********************************************/
- (IBAction)setMeasure:(id)sender
{
    ScoreView *score = SCORE;
    if (score) [score setScoreMeasure:[sender intValue]];
}
/**********************************************/
- (IBAction)setBeat:(id)sender
{
    ScoreView *score = SCORE;
    if (score) [score setScoreBeat:[sender floatValue]];

}
/**********************************************/
- (IBAction)incementCursor:(id)sender
{
    ScoreView *score = SCORE;
    if (score) {
        [score scoreNextSubBeat:(int)[(NSButton *)sender tag]];
    }
}
/**********************************************/
- (IBAction)doTriplet:(id)sender
{
    [quintupletButton setState:NO];
}
/**********************************************/
- (IBAction)doQuintuplet:(id)sender
{
    [tripletButton setState:NO];
}
/**********************************************/
- (IBAction)doUndo:(id)sender;
{
    NSLog(@"doUndo");
    ScoreView *score = SCORE;
    if (score) [[score undoer] undoLast];
    
}
/**********************************************/
- (IBAction)doRedo:(id)sender
{
    NSLog(@"doRedo");
    ScoreView *score = SCORE;
    if (score) [[score undoer] redoLast];

}
/**********************************************/
/**********************************************/
- (IBAction)loadFromScore:(id)sender
{
    NSLog(@"loadFromScore");
    NWAncient *image;
    NSInteger index = 0;
    NSInteger i;
    ScoreView *score = SCORE;
    if (score) {
        NSMutableArray *eList = [CONTROLLER editList];
        [[score pageView] removeEditRect];
        [[[score controller] editor] makeSelected:eList :NO];
        [[[score controller] editor] setRedrawMeasures:eList];

        if ([eList count]) {
            if (savedImage) {
                index = [eList indexOfObject:savedImage];
                if (index == NSNotFound) index = 0;
                else index++;
            }
            savedImage = nil;
            for (i = index; i < [eList count]; ++i) {
                image = [eList objectAtIndex:i];
                if ([image routineCode] == ANCIENT) {
                    savedImage = image;
                    [self loadSavedImage];
                    return;
                }
            }
        }
    }
}
/**********************************************/
- (void)loadSavedImage
{
/*    if (savedImage) {
        [savedImage setSelectedCP:SELECT_FIRST];
        [savedImage setIsSelected:YES];
        [[savedImage score] doCache:[savedImage imageBounds]];
        int steps = [savedImage steps];
        int whichLayer = ((steps * -1) + 4) / 6;
        [verticalPositionMatrix selectCellWithTag:whichLayer];
        [mainCypher release];
        mainCypher = [[savedImage cypher] copy];
        if ([savedImage tupletValue] == 3) {
            [tripletButton setState:YES];
        }
        else if ([savedImage tupletValue] == 5) {
            [quintupletButton setState:YES];
        }
        [durationMatrix selectCellWithTag:[[savedImage cypher] noteType]];
        [keyView setKeyTo:[mainCypher key]];
        [keySlider setIntValue:[mainCypher key]];
        [keyView display];
        [keyOutlet setStringValue:keyArray[[mainCypher key] + KEYS_OFFSET]];
        [imageSizeOutlet selectCellWithTag:[mainCypher noteSize]];
        [includeDurationOutlet setState:[mainCypher durationBar]];
        
        [self display];
    }
*/
}
/**********************************************/
#define MID_STAFF_STEPS 4
#define VERTICAL_STEPS 6
- (IBAction)returnToScore:(id)sender
{
    NSLog(@"returnToScore");
/*    ScoreView *score = SCORE;
    if (score) {
        if (savedImage) {
            CypherStruct *old = [savedImage cypher];
            int oct = [mainCypher octave];
            CypherStruct *newStruct = [mainCypher copy];
            float duration = noteDurationArray[[newStruct noteType]];
            int tuplet = 1;
            int inTimeOf = 1;
            if ([tripletButton state]) {
                tuplet = 3;
                inTimeOf = 2;
            }
            else if ([quintupletButton state]) {
                tuplet = 5;
                inTimeOf = 4;
            }
            int index = [keyView keySig] + KEYS_OFFSET;
  //          keyStart = keyStartArray[index];
            [newStruct setKey:[keyView keySig]];
            [self calcPitches:newStruct];
            [savedImage setPitch:[newStruct pitch]];
            [savedImage setNADuration:duration * (float)inTimeOf / (float)tuplet];
            [savedImage setSteps:MID_STAFF_STEPS - ([verticalPositionMatrix selectedTag] * VERTICAL_STEPS)];
            [savedImage setCypher:newStruct];
            [[savedImage cypher] setDurationBar:[includeDurationOutlet state]];
            [[savedImage cypher] setNoteSize:[imageSizeOutlet selectedTag]];
            [savedImage adjustToStaff];
            [old release];
            [savedImage setIsSelected:NO];
            [[score pageView] removeEditRect];
            [[CONTROLLER editor] setRedrawMeasures:[NSMutableArray arrayWithObject:savedImage]];
//            savedImage = nil;
            [mainCypher release];
            mainCypher = [[CypherStruct alloc] init];
            [mainCypher setNoteType:[durationMatrix selectedTag]];
            [mainCypher setScaleDegree:[newStruct scaleDegree]];
            [mainCypher setOctave:oct];
            [self resetInterface];
            [savedImage setSelectedCP:SELECT_NONE];
            [savedImage setIsSelected:NO];
        }
    }
*/
}
/**********************************************/
- (IBAction)convertToCypher:(id)sender
{
    NSLog(@"convertToCypher");
    [[CONTROLLER editor] convertToCyperFromAncient:[CONTROLLER editList]];
}
/**********************************************/
- (IBAction)convertToWestern:(id)sender
{
    NSLog(@"convertToWestern");
    [[CONTROLLER editor] convertToWesternFromAncient:[CONTROLLER editList]];
}
/**********************************************/
- (IBAction)convertToAncient:(id)sender
{
    NSLog(@"convertToAncient");
    [[CONTROLLER editor] convertToAncient:[CONTROLLER editList]];
}

/**********************************************/
- (IBAction)tieCypherNotes:(id)sender
{
    NSLog(@"tieCypherNotes");
//    ScoreView *score = SCORE;
//    if (score) {
//       [[CONTROLLER editor] tieCypherNotes:[CONTROLLER editList]];
//    }
    NSInteger tag = [(NSButton *)sender selectedTag];
    if (tag == 0) {
       [mainAncient setHasTie:NO];
    }
    else if (tag == 1) [mainAncient setHasTie:YES];
    [self setNeedsDisplay:YES];
}
/*********************************************************************/
- (void)keyDown:(NSEvent *)event
{
    ScoreView *score = SCORE;
    if (score) {
        [score keyDown:event];
    }
    else {
        if ([[event characters] length]) {
            [self passKeyStroke:[[event characters] characterAtIndex:0]];
        }
    }
}
/**********************************/
- (void)adjustToGrid:(NSPoint *)pt
{
    float gridSize = pointSize / 8.0;
    pt->x = (round(pt->x * gridSize)) / gridSize;
    pt->y = (round(pt->y * gridSize)) / gridSize;
}
/**********************************/
- (void)mouseDown:(NSEvent *)event
{
/*    BOOL waiting = YES;
    NSPoint lastLoc;
    NSPoint store = NSMakePoint(0,0);
    NSPoint mLoc = [event locationInWindow];
    int checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
    mLoc = [self convertPoint:mLoc fromView:nil];
    lastLoc = mLoc;
    NSRect viewBounds = [self bounds];
    CypherSymbol *sym = [[CypherSymbol alloc] init];
    [mainCypher addSymbol:sym];
    
    [sym setType:[symbolView getSymbolType]];
    [sym setRelativeSize:[symbolView getRelativeSize]];
    
    [self adjustToGrid:&mLoc];
    store.x = (int)((mLoc.x - MID_X) / (pointSize / SYMBOL_GRID));
    store.y = (int)((mLoc.y - MID_Y) / (pointSize / SYMBOL_GRID));
    [sym setLocation:store];
    [self display];
    while (waiting) {
        event = [[self window] nextEventMatchingMask:checkMask];
        mLoc = [event locationInWindow];
        mLoc = [self convertPoint:mLoc fromView:nil];
        if (mLoc.y < 0.0) mLoc.y = 0.0;
        if (mLoc.y > NSMaxY(viewBounds)) mLoc.y = NSMaxY(viewBounds);
        if (mLoc.x < 0.0) mLoc.x = 0.0;
        if (mLoc.x > NSMaxX(viewBounds)) mLoc.x = NSMaxX(viewBounds);
        
        [self adjustToGrid:&mLoc];
        if (mLoc.x != lastLoc.x || mLoc.y != lastLoc.y) {
            store.x = (int)((mLoc.x - MID_X) / SYMBOL_GRID);
            store.y = (int)((mLoc.y - MID_Y) / SYMBOL_GRID);
            [sym setLocation:store];
            [self display];
            lastLoc = mLoc;
        }
        waiting = ([event type] != NSEventTypeLeftMouseUp);
    }
    [sym setLocation:store];
*/
}
/*********************************************************************/
- (BOOL)acceptsFirstMouse:(NSEvent *)theEvent
{
    return YES;
}
/*********************************************************************/
- (BOOL)acceptsFirstResponder
{
    return YES;
}
/**********************************************/
- (void) dealloc
{
}
/**********************************************/

@end
