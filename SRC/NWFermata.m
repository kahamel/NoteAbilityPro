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

// the NW FERMATA is used for fermatas as well as for symbols - symbols have an additional acc value

#import <stdio.h>
#import "NWAll.h"
#import "ornamentDefs.h"
extern char guidoString[];

//static NSFont *font = nil;
static	NSSize maxTextSize = {10000.0,10000.0};
static 	NSSize minTextSize = {16.0, 12.0};

@implementation NWFermata


/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        numCP = 1;
        horOffset = 0;
        xOffset = 0.0;
        nextSymbol = nil;
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    [DRAWER setMusicFont:[(NWNote *)noteAssoc pointSize]];
    switch (routineCode) {
		case FERMSLASH:
            [self drawSlash]; break;
		case FERMANGLED:
			[self drawFermAngled]; break;		
		case FERMNORM:
            [self drawFerm]; break;
		case FERMNORMTEXT:
            [self drawFermText]; break;
		case FERMSMALL:
           [self drawSmall]; break;
		case FERMSMALLTEXT:
           [self drawSmallText]; break;
		case FERMLARGE:
           [self drawLarge]; break;
		case FERMLARGETEXT:
           [self drawLargeText]; break;
		case FERMEXTRA:
        case SYMBOLEXTRA:
            [self drawExtra]; break;
		case FERMHARM:
            [self drawFermHarm]; break;
		case FERMPLUS:
            [self drawFermPlus]; break;
		case SYMBOLTURN:
            [self drawTurn]; return;
		case SYMBOLMORD:
            [self drawMordent]; break;
        case SYMBOLMORDR:
            [self drawReverseMordent]; break;
        case SYMBOLCOMMA:
           [self drawComma]; break;
        case SYMBOLDB:
            [self drawDownbow]; break;
        case SYMBOLUB:
            [self drawUpbow]; break;
        case SYMBOLTRILL:
            [self drawTrillSimple]; break;
        case SYMBOLCODA:
            [self drawCoda]; break;
        case SYMBOLSIGNA:
            [self drawSigna]; break;
		case SYMBOLBARTOK:
            [self drawBartokPizz]; break;
		case SYMBOLDAMP:
            [self drawDamp]; break;
		case SYMBOLDAMPALL:
            [self drawDampAll]; break;
		case SYMBOLNAIL:
            [self drawNail]; break;
		case SYMBOLNAILPIZZ:
            [self drawNailPizz]; break;

    }
    [self drawCP];
	if (nextSymbol) [nextSymbol drawImage];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBartokPizz
{
    [DRAWER setMusicFont:[(NWNote *)noteAssoc pointSize] / .75];
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER PSDrawBartokPizz:x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDamp
{
    [DRAWER setMusicFont:[(NWNote *)noteAssoc pointSize] / .75];
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER PSDrawDamp:x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDampAll
{
    [DRAWER setMusicFont:[(NWNote *)noteAssoc pointSize] / .75];
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER PSDrawDampAll:x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawNail
{
     [DRAWER setMusicFont:[(NWNote *)noteAssoc pointSize] / .75];
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER PSDrawNail:x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawNailPizz
{
     [DRAWER setMusicFont:[(NWNote *)noteAssoc pointSize] / .75];
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER PSDrawNailPizz:x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFermHarm
{
    [DRAWER setMusicFont:[(NWNote *)noteAssoc pointSize] / .75];
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER placeMusicCharCodeAt:CG_HARMONIC :1 :x1 + HARM_XOFF :y1 + xOffset :([(NWNote *)noteAssoc pointSize] / .75)];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFermPlus
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER placeMusicCharCodeAt:CG_PLUS :1 :x1 + PLUS_XOFF :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSigna
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER placeMusicCharCodeAt:CG_SIGNA :1 :x1 + SIGNA_XOFF :y1 + xOffset :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawComma
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER placeMusicCharCodeAt:CG_COMMA :1 :x1 + COMMA_XOFF :y1 + COMMA_YOFF + xOffset :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTurn
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER placeMusicCharCodeAt:CG_TURN :1 :x1 + TURN_XOFF :y1 + xOffset :pointSize];
    if (accidental) [self drawAccidental:x1 :y1+xOffset];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawMordent
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER placeMusicCharCodeAt:CG_MORDENT :1 :x1 + MORDENT_XOFF :y1 + MORDENT_YOFF + xOffset :pointSize];
    if (accidental) [self drawAccidental:x1 :y1+xOffset];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawReverseMordent
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER placeMusicCharCodeAt:CG_REVERSEMORDENT :1 :x1 + MORDENT_XOFF :y1 + MORDENT_YOFF + xOffset :pointSize];
    if (accidental) [self drawAccidental:x1 :y1+xOffset];

}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawCoda
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER placeMusicCharCodeAt:CG_CODA :1 :x1 + CODA_XOFF :y1 + xOffset :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawUpbow
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER placeMusicCharCodeAt:CG_UPBOW :1 :x1 + UPBOW_XOFF :y1 + UPBOW_YOFF + xOffset :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDownbow
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER placeMusicCharCodeAt:CG_DOWNBOW :1 :x1 + DOWNBOW_XOFF :y1 + DOWNBOW_YOFF + xOffset :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTrillSimple
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER placeMusicCharCodeAt:CG_TRILL :1 :x1 - (pointSize/3.42) :y1 - (pointSize/6.0) + xOffset :pointSize];
    if (accidental) [self drawAccidental:x1 :y1+xOffset];
    [self drawTrillLine];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawAccidental:(float)xPos :(float)yPos
{
    float pSize = [(NWNote *)noteAssoc pointSize] * .67;
    [DRAWER setMusicFont:pSize];
    yPos += pointSize *.4;
    xPos -= pointSize * .05;
    switch (accidental) {
            case 1:
                [DRAWER placeMusicCharCodeAt:CG_DSHARP :1 :xPos :yPos :pSize]; break;
            case 2:
                [DRAWER placeMusicCharCodeAt:CG_SHARP :1 :xPos :yPos :pSize]; break;
            case 3:
                [DRAWER placeMusicCharCodeAt:CG_NATURAL :1 :xPos :yPos :pSize]; break;
            case 4:
                [DRAWER placeMusicCharCodeAt:CG_FLAT :1 :xPos :yPos :pSize]; break;
            case 5:
                [DRAWER placeMusicCharCodeAt:CG_DFLAT :1 :xPos :yPos :pSize]; break;
            default: break;
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)trillInterval
{
	switch (accidental) {
		case 1:
			return 2;
		case 2:
			return 1;
		case 3:
			return 0;
		case 4:
			return -1;
		case 5:
			return -2;
		default: 
			return 0;			
	}
}
/*---------------------------------------*/
/*---------------------------------------*/
#define FERM_XOFF (pointSize * -.3)
#define FERM_YOFF (pointSize * 0.0)
#define FERMB_YOFF (pointSize * -.1)
#define TEXT_ADJUST (pointSize * .1)
#define TEXT_OFFSET_ABOVE (pointSize * .4)
#define TEXT_OFFSET_BELOW (pointSize * .4)
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSlash
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    [DRAWER PSFermSlash:x1 :y1 + xOffset :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFermAngled
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    if (relativePos == FERMATA_ABOVE) [DRAWER PSAngledFermata:x1 :y1 + xOffset :pointSize];
    else [DRAWER PSAngledFermataBelow:x1 :y1 + xOffset :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFerm
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    if (relativePos == FERMATA_ABOVE)
        [DRAWER placeMusicCharCodeAt:CG_FERMATAA :1 :x1 + FERM_XOFF :y1 + FERM_YOFF + xOffset :[(NWNote *)noteAssoc pointSize]];
    else
        [DRAWER placeMusicCharCodeAt:CG_FERMATAB :1 :x1 + FERM_XOFF :y1 + FERMB_YOFF + xOffset :[(NWNote *)noteAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFermText
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    if (relativePos == FERMATA_ABOVE) {
    [DRAWER placeMusicCharCodeAt:CG_FERMATAA :1 :x1 + FERM_XOFF :y1 + FERM_YOFF + xOffset :[(NWNote *)noteAssoc pointSize]];
    }
    else {
        [DRAWER placeMusicCharCodeAt:CG_FERMATAB :1 :x1 + FERM_XOFF :y1 + FERMB_YOFF + xOffset :[(NWNote *)noteAssoc pointSize]];
    }
    if (fermText) [self drawFermataText:x1 :y1 + xOffset];

}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSmall
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    if (relativePos == FERMATA_ABOVE) {
        [DRAWER PSDrawFermataSmall:x1 :y1 + xOffset :pointSize :FERMATA_ABOVE];
    }
    else {
        [DRAWER PSDrawFermataSmall:x1 :y1 + xOffset :pointSize :FERMATA_BELOW];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSmallText
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    if (relativePos == FERMATA_ABOVE) {
        [DRAWER PSDrawFermataSmall:x1 :y1 + xOffset :pointSize :FERMATA_ABOVE];
    }
    else {
        [DRAWER PSDrawFermataSmall:x1 :y1 + xOffset :pointSize :FERMATA_BELOW];
    }
    if (fermText) [self drawFermataText:x1 :y1+xOffset];

}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawLarge
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    if (relativePos == FERMATA_ABOVE) {
        [DRAWER PSDrawFermataLarge:x1 :y1 + xOffset :pointSize :FERMATA_ABOVE];
    }
    else {
        [DRAWER PSDrawFermataLarge:x1 :y1 + xOffset :pointSize :FERMATA_BELOW];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawLargeText
{
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    if (relativePos == FERMATA_ABOVE) {
        [DRAWER PSDrawFermataLarge:x1 :y1 + xOffset :pointSize :FERMATA_ABOVE];
    }
    else {
        [DRAWER PSDrawFermataLarge:x1 :y1 + xOffset :pointSize :FERMATA_BELOW];
    }
    if (fermText) [self drawFermataText:x1 :y1+xOffset];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawExtra
{
    float yPos;
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
    y1 = [self calcY1];
    yPos = y1;
    if (relativePos == FERMATA_ABOVE) {
        yPos = y1 - TEXT_OFFSET_ABOVE;
    }
    else {
        yPos = y1 + TEXT_OFFSET_BELOW;
    }
    [self drawFermataText:x1 :yPos+xOffset];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFermataText:(float)xPos :(float)yPos
{
    NSView *view;
    NSRect theFrame = [fermText frame];
    if (relativePos == FERMATA_ABOVE) {
        yPos += TEXT_OFFSET_ABOVE;
    }
    else {
    	yPos -= (TEXT_OFFSET_BELOW + theFrame.size.height);
    }
    
    [fermText setFrameOrigin:NSMakePoint(xPos-(theFrame.size.width/2),yPos)];
    if ([NSGraphicsContext currentContextDrawingToScreen]) {
		view = [score findPageViewOfMeasure:[noteAssoc measureNum]];
		if ([fermText superview] == view) {
			if (NSAppKitVersionNumber < NSAppKitVersionNumber10_7) {
                //				[fermText display];  // not needed in 10.7
			}
		}
		else {
			if ([fermText superview]) [fermText removeFromSuperviewWithoutNeedingDisplay];
			[view addSubview:fermText];
			if (NSAppKitVersionNumber < NSAppKitVersionNumber10_7) {
                //				[fermText display];  // not needed in 10.7
			}
		}
	}
	else {
        
	}
}
/*******************************/
- (void)printFermataText:(id)printView
{
    NSRect theFrame;
    float yPos;
    x1 = [noteAssoc x1] + ((float)horOffset * pointSize / 8.0);
	y1 = [self calcY1];
    yPos = y1 + xOffset;
	if (nextSymbol) [nextSymbol printFermataText:printView];
    if (fermText) {
        theFrame = [fermText frame];
        if (routineCode != SYMBOLEXTRA && routineCode != FERMEXTRA) {
            if (relativePos == FERMATA_ABOVE) yPos += TEXT_OFFSET_ABOVE;
            else  yPos -= (TEXT_OFFSET_BELOW + theFrame.size.height);
        }	
        else {
            if (relativePos == FERMATA_BELOW) yPos -= theFrame.size.height;
        } 
        [fermText setFrameOrigin:NSMakePoint(x1-(theFrame.size.width/2),yPos)];
		if (NSAppKitVersionNumber < NSAppKitVersionNumber10_7) {				
			[fermText removeFromSuperviewWithoutNeedingDisplay];
			[printView addSubview:fermText];
			[fermText display];	
		}
		else {
			[printView addSubview:fermText];
			[fermText display];	
		}
    }
}	
/***********************************/
- (int)numLines
{
	NSString *string = [fermText string];
	NSInteger numberOfLines = 0;
	NSInteger index = 0;
	NSInteger stringLength = [string length];
	for (index = 0, numberOfLines = 0; index < stringLength; numberOfLines++) {
    	index = NSMaxRange([string lineRangeForRange:NSMakeRange(index, 0)]);
	}
	return (int)numberOfLines;
}

/*******************************/
- (void)setFermataType:(int)whichFerm
{
    routineCode = whichFerm + FERMSLASH;
}
/*******************************/
- (float)calcY1
{
    float space = [[noteAssoc staffAssoc] staffSpace];
    float offset = (stepsFrom * space);
    float adjust = 0.0;
    if (isAnyRest([noteAssoc routineCode])) {
 	if ([noteAssoc routineCode] == WHOLEREST || 
        [noteAssoc routineCode] == FOURBEATREST) adjust = (space * 2.0);
        switch (relativePos) {
            case FERMATA_ABOVE:
                return [noteAssoc y1] + offset + adjust; 
                break;
            case FERMATA_BELOW:
                return [noteAssoc y1] - offset + adjust; 
                break;
        }
    }
    else {
        switch (relativePos) {
            case FERMATA_ABOVE:
                if ([noteAssoc direction] == UP && 
                [noteAssoc routineCode] != WHOLENOTE && 
                [noteAssoc routineCode] != DOUBLEWHOLENOTE)
                    return [noteAssoc y2] + offset;
                else return [noteAssoc y1] + offset;
                break;
            case FERMATA_BELOW:
                if ([noteAssoc direction] == DOWN &&
                [noteAssoc routineCode] != WHOLENOTE && 
                [noteAssoc routineCode] != DOUBLEWHOLENOTE)                   
                    return [noteAssoc y2] - offset;
                else return [noteAssoc y1] - offset;
                break;
        }
    }
    return [noteAssoc y1] + offset;
}
/*******************************/
- (void)setHorOffset:(int)hPos
{
    horOffset = hPos;
}
/*******************************/
- (int)horOffset
{
    return horOffset;
}
/*******************************/
- (void)setAccidental:(int)acc
{
    accidental = acc;
}
/*******************************/
- (int)accidental
{
    return accidental;
}
/*******************************/
- (void)setRelativePos:(int)rPos
{
    relativePos = rPos;
}
/*******************************/
- (void)setStepsFrom:(int)newSteps
{
    stepsFrom = newSteps;
}
/*******************************/
- (void)setNAScore:(ScoreView *)theScore
{
	if (nextSymbol) [nextSymbol setNAScore:theScore];
	score = theScore;
}
/*******************************/
- (void)setNoteAssoc:(id)theNote
{
	if (nextSymbol) [nextSymbol setNoteAssoc:theNote];
    noteAssoc = theNote;
}
/*******************************/
- (int)stepsFrom
{
    return stepsFrom;
}
/*******************************/
- (int)relativePos
{
    return relativePos;
}
/*******************************/
- (NWStaff *)staffAssoc
{
    return [noteAssoc staffAssoc];
}
/*******************************/
- (float)pointSize
{
    if (noteAssoc) return [(NWNote *)noteAssoc pointSize];
    else return pointSize;
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];
}
/*******************************/
- (void)calcOffsets
{
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
	horOffset = (int)khRound((pos.x - [noteAssoc x1]) / [[noteAssoc staffAssoc] staffSpace]);
	x1 = x2 = pos.x;
    y1 = y2 = pos.y;
    xOffset = y1 - [self calcY1];
	[self getEraseRect];
}
/*******************************/
- (float)y1
{
    return ([self calcY1] + xOffset);
}
/*******************************/
- (float)x1
{
    return [noteAssoc x1] + (horOffset * [[noteAssoc staffAssoc] staffSpace]);
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    x1 = x2 = x1Pos;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y2 = y1Pos;
}
/*******************************/
- (void)adjustToStaff
{
}
/*******************************/
- (void)setHasText:(BOOL)yesOrNo
{
    hasText = yesOrNo;
}
/*******************************/
- (int)measureNum
{
    return [noteAssoc measureNum];
}
/*******************************/
- (int)voiceNum
{
    return [noteAssoc voiceNum];
}
/*******************************/
- (id)noteAssoc
{
    return noteAssoc;
}
/*******************************/
- (float)beatPos
{
    return [noteAssoc beatPos];
}
/*******************************/
- (NSRect)getControlRect1
{
	float xPos = [self x1];
	float yPos = [self y1];
    NSRect theRect = NSMakeRect(xPos-CP_WIDTH, yPos-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
    return theRect;
}
/*******************************/
- (void)preRelease
{
//    fprintf(stderr, "preRelease fermata\n");
}
/*******************************/
- (void)setFermText:(NSTextView *)newText
{
//	NSRect frame = [newText frame];
    if (newText) {
        [self initializeTextUsing:newText];
        hasText = YES;
    }
    else {
        fermText = nil;
        hasText = NO;
    }
}
/*******************************/
- (void)initializeTextUsing:(NSTextView *)newText
{
    [self initializeText:[newText frame]];
    [fermText replaceCharactersInRange:(NSRange){0, 0} withRTFD:[newText RTFDFromRange:(NSRange){0, [[newText string] length]}]];
	NSColor *lColor = [newText textColor];
//	NSFont *lFont = [newText font];
	if (lColor) [fermText setTextColor:lColor];
	
}
/*******************************/
- (void)initializeText:(NSRect)withFrame
{
    NSSize cSize = withFrame.size;
    cSize.height = 10000.0;
    fermText = [[KHTextView alloc] initWithFrame:withFrame];
    [fermText setAlignment:NSTextAlignmentCenter];        
    [fermText setDrawsBackground:NO];
    [[fermText textContainer] setWidthTracksTextView:NO];
    [[fermText textContainer] setHeightTracksTextView:NO];
    [[fermText textContainer] setContainerSize:cSize];
    [fermText setRichText:YES];
    [fermText setImportsGraphics:YES];
    [fermText setVerticallyResizable:NO];
    [fermText setHorizontallyResizable:NO];
    [fermText setDelegate:self];
    [fermText setMaxSize:maxTextSize];
    [fermText setMinSize:minTextSize];
    
	
	[fermText setEditable:NO];
	[fermText setSelectable:NO];

}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setRelativePos:relativePos];
    [newObj setStepsFrom:stepsFrom];
    [newObj setHorOffset:horOffset];
    [newObj setNoteAssoc:noteAssoc];
    [newObj setAccidental:accidental];
    if (hasText) {
        [newObj setHasText:YES];
        [newObj setFermText:fermText];
    }
    else [newObj setHasText:NO];
	if (nextSymbol) {
		[newObj setNextSymbol:[nextSymbol copy]];
		[[newObj nextSymbol] setNoteAssoc:noteAssoc];
	}
	else [newObj setNextSymbol:nil];
}
/*******************************/
- (NWFermata *)nextSymbol { return nextSymbol; }
/*******************************/
- (void)addNextSymbol:(NWFermata *)sym :(NWNote *)note
{
	if (nextSymbol) {
		[nextSymbol addNextSymbol:sym :note];
	}
	else {
		nextSymbol = sym;
		noteAssoc = note;
	}
}
/*******************************/
- (void)setNextSymbol:(NWFermata *)ns { nextSymbol = ns; }
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWFermata *newObj = [[NWFermata allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    NSData *richTextData;
	NSRect frame;
    int length;
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeInt:stepsFrom forKey:@"stepsFrom"];
		[aCoder encodeInt:relativePos forKey:@"relativePos"];
		[aCoder encodeInt:horOffset forKey:@"horOffset"];
		[aCoder encodeBool:hasText forKey:@"hasText"];
		if (hasText) {
			frame = [fermText frame];
			frame.size.width = ceil(frame.size.width);
			
			frame.origin.x += 5.0;  /// add this and then subtract it when it is saved...
			frame.size.width -= 10.0;  /// add this and then subtract it when it is saved...
			
			
			[aCoder encodeFloat:frame.origin.x forKey:@"fermTextFrame.x"];
			[aCoder encodeFloat:frame.origin.y forKey:@"fermTextFrame.y"];
			[aCoder encodeFloat:frame.size.width forKey:@"fermTextFrame.w"];
			[aCoder encodeFloat:frame.size.height forKey:@"fermTextFrame.h"];
			
			length = (int)[[fermText string] length];
			[aCoder encodeInt:length forKey:@"length"];
			NSString *content = [fermText string];
			[aCoder encodeObject:content forKey:@"fermText"];
        	NSFont *font = [fermText font];   
        	float pSize = [font pointSize];
        	NSString *name = [font fontName];
        	[aCoder encodeFloat:pSize forKey:@"fermFontSize"];
        	[aCoder encodeObject:name forKey:@"fermFontName"];
			NSColor *tColor = [fermText textColor];  
			
			CGFloat r, g, b, a;
            [[tColor colorUsingColorSpace:[NSColorSpace sRGBColorSpace]] getRed:&r green:&g blue:&b alpha:&a];
			[aCoder encodeFloat:(float)r forKey:@"fermText.r"];
			[aCoder encodeFloat:(float)g forKey:@"fermText.g"];
			[aCoder encodeFloat:(float)b forKey:@"fermText.b"];
			[aCoder encodeFloat:(float)a forKey:@"fermText.a"];
		}
		[aCoder encodeInt:accidental forKey:@"accidental"];
        
		[aCoder encodeObject:nextSymbol forKey:@"nextSymbol"];   
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"iiic", &stepsFrom, &relativePos, &horOffset, &hasText];
		if (hasText) {
			frame = [fermText frame];
			frame.size.width = ceil(frame.size.width);
			[aCoder encodeRect:frame];
			richTextData = [fermText RTFDFromRange:(NSRange){0, [[fermText string] length]}];
			length = (int)[richTextData length];
			[aCoder encodeValuesOfObjCTypes:"i", &length];
			[aCoder encodeArrayOfObjCType:"c" count:length at:[richTextData bytes]];
			[aCoder encodeObject:[fermText textColor]];
		}
		[aCoder encodeValuesOfObjCTypes:"i", &accidental];
		[aCoder encodeObject:nextSymbol];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    char *unarchivedText;
    NSData *richTextData;
    NSRect theFrame;
    int length;
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		stepsFrom = [aDecoder decodeIntForKey:@"stepsFrom"];
		relativePos = [aDecoder decodeIntForKey:@"relativePos"];
		horOffset = [aDecoder decodeIntForKey:@"horOffset"];
		hasText = [aDecoder decodeBoolForKey:@"hasText"];
		if (hasText) {
			theFrame.origin.x = [aDecoder decodeFloatForKey:@"fermTextFrame.x"];
			theFrame.origin.y = [aDecoder decodeFloatForKey:@"fermTextFrame.y"];
			theFrame.size.width = [aDecoder decodeFloatForKey:@"fermTextFrame.w"];
			theFrame.size.height = [aDecoder decodeFloatForKey:@"fermTextFrame.h"];
			
			theFrame.origin.x -= 5.0;  /// add this and then subtract it when it is saved...
			theFrame.size.width += 10.0;  /// add this and then subtract it when it is saved...
			
			[self initializeText:theFrame];
			[fermText setFrame:theFrame];
			NSString *content = [aDecoder decodeObjectForKey:@"fermText"];
			[fermText setString:content];
			float pSize = [aDecoder decodeFloatForKey:@"fermFontSize"];  // WAS IOS_MULT
			NSString *fName = [aDecoder decodeObjectForKey:@"fermFontName"];
			
			NSFont *font = [CONTROLLER findClosestFont:fName size:pSize];
			
			[fermText setFont:font];
			float r, g, b, a;
			r = [aDecoder decodeFloatForKey:@"fermText.r"];
			g = [aDecoder decodeFloatForKey:@"fermText.g"];
			b = [aDecoder decodeFloatForKey:@"fermText.b"];
			a = [aDecoder decodeFloatForKey:@"fermText.a"];
			[fermText setTextColor:[NSColor colorWithCalibratedRed:r green:g blue:b alpha:a]];				
		}
		if (activity == OPENING_FILE && rVersion < 196) accidental = 0;
		else accidental = [aDecoder decodeIntForKey:@"accidental"];
        
		if (activity == OPENING_FILE && rVersion < 280) nextSymbol = nil;
		else nextSymbol = [aDecoder decodeObjectForKey:@"nextSymbol"];
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"iiic", &stepsFrom, &relativePos, &horOffset, &hasText];
		if (hasText) {
			theFrame = [aDecoder decodeRect];
			[self initializeText:theFrame];
			[fermText setFrame:theFrame];
			[aDecoder decodeValuesOfObjCTypes:"i", &length];
			unarchivedText = (char *)malloc(length*sizeof(char));
			[aDecoder decodeArrayOfObjCType:"c" count:length at:unarchivedText];
			richTextData = [NSData dataWithBytesNoCopy:unarchivedText length:length];
			[fermText replaceCharactersInRange:(NSRange){0, 0} withRTFD:richTextData];
			[fermText setSelectedRange:(NSRange){0,0}];
			if (activity == OPENING_FILE && rVersion < 305) {
			}
			else {
				NSColor *lColor = [aDecoder decodeObject];
				if (lColor) [fermText setTextColor:lColor];
			}
		}
		else fermText = nil;
		if (activity == OPENING_FILE && rVersion < 196) accidental = 0;
		else [aDecoder decodeValuesOfObjCTypes:"i", &accidental];
		if (activity == OPENING_FILE && rVersion < 280) nextSymbol = nil;
		else nextSymbol = [aDecoder decodeObject];
	}
    return self;
}
/*******************************/
- (void)drawTrillLine
{
    int rVersion = [CONTROLLER readVersion];
    if (rVersion == 0 || rVersion > 330) {
        float yPos;
        float verticalPos = y1 + xOffset - [[noteAssoc staffAssoc] y1];
        float x1Pos = x1 + pointSize * .25;
        int measureNum2 = [self measureNum];
        float trillDistance = (isAChord ([noteAssoc routineCode]) ? [[noteAssoc mainNote] midiDuration]  : [noteAssoc midiDuration]);
        float x2Pos = [[score editor] calcXPositionStartingAt:&measureNum2 :[self beatPos] with:trillDistance inScore:score];
        x2Pos += [[noteAssoc staffAssoc] x1];
        x2Pos -= pointSize * .5;
        System * system1 = [score findSystemFromMeasure:[self measureNum]];
        System * system2 = [score findSystemFromMeasure:measureNum2];
        if (system1 == system2) {
            [DRAWER PSTrillEnd:x1Pos :y1 + xOffset :x2Pos :pointSize :[DRAWER musicFont]];
        }
        else {
            Page *thisPage = [score findPageOfSystem:system1];
            do {
                [DRAWER PSTrillEnd:x1Pos :y1 + xOffset :[system1 rightEdge] :pointSize :[DRAWER musicFont]];
                system1 = [score nextSystem:system1];
                if ([score findPageOfSystem:system1] == thisPage) {
                    yPos = [[system1 findGlobalStaff:[[noteAssoc staffAssoc] gStaffNum]] y1] + verticalPos;
                    if (system1 != system2) {
                        [DRAWER PSTrillEnd:[system1 leftEdgeAfterClef] :yPos :[system1 rightEdge] :pointSize  :[DRAWER musicFont]];
                    }
                    else {
                        [DRAWER PSTrillEnd:[system1 leftEdgeAfterClef] :yPos :x2Pos :pointSize :[DRAWER musicFont]];
                    }
               }
            }
            while (system1 != system2);
        }
    }
}
/*************************************/
- (void)drawPartialTrillLine:(int)mNum // this is the last measure of the previous system
{
    int rVersion = [CONTROLLER readVersion];
    if (rVersion == 0 || rVersion > 330) {
        float verticalPos = y1 + xOffset - [[noteAssoc staffAssoc] y1];
        int measureNum2 = [self measureNum];
        float trillDistance = (isAChord ([noteAssoc routineCode]) ? [[noteAssoc mainNote] midiDuration]  : [noteAssoc midiDuration]);
        float x2Pos = [[score editor] calcXPositionStartingAt:&measureNum2 :[self beatPos] with:trillDistance inScore:score];
        x2Pos += [[noteAssoc staffAssoc] x1];
        x2Pos -= pointSize * .5;
        System *system1 = [score findSystemFromMeasure:mNum];
        System *system2 = [score findSystemFromMeasure:measureNum2];
        Page *thisPage = [score findPageOfSystem:system1];
        float yPos = [[system1 findGlobalStaff:[[noteAssoc staffAssoc] gStaffNum]] y1] + verticalPos;
        if (system1 == system2 && [score findPageOfSystem:system1] == thisPage) {
             [DRAWER PSTrillEnd:[system1 leftEdgeAfterClef] :yPos :x2Pos :pointSize :[DRAWER musicFont]];
         }
         else {
             [DRAWER PSTrillEnd:[system1 leftEdgeAfterClef] :yPos :[system1 rightEdge] :pointSize :[DRAWER musicFont]];
             do {
                 system1 = [score nextSystem:system1];
                 yPos = [[system1 findGlobalStaff:[[noteAssoc staffAssoc] gStaffNum]] y1] + verticalPos;
                 if (system1 != system2) {
                     [DRAWER PSTrillEnd:[system1 leftEdgeAfterClef] : yPos : [system1 rightEdge] : pointSize :[DRAWER musicFont]];
                 }
             }
             while (system1 != system2 && [score findPageOfSystem:system1] == thisPage);
             if ([score findPageOfSystem:system2] == thisPage) {
                 yPos = [[system2 findGlobalStaff:[[noteAssoc staffAssoc] gStaffNum]] y1] + verticalPos;
                         [DRAWER PSTrillEnd:[system2 leftEdgeAfterClef] : yPos : x2Pos : pointSize :[DRAWER musicFont]];
             }
         }
    }
}
/*******************************/
- (BOOL)crossesMeasure:(int)lastMeasure
{
    if (routineCode == SYMBOLTRILL) {
        int measureNum2 = [self measureNum];
        float trillDistance = (isAChord ([noteAssoc routineCode]) ? [[noteAssoc mainNote] midiDuration]  : [noteAssoc midiDuration]);
        [[score editor] calcXPositionStartingAt:&measureNum2 :[self beatPos] with:trillDistance inScore:score];
        if ([self measureNum] < lastMeasure && measureNum2 >= lastMeasure) return YES;
    }
    return NO;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect([self x1] - (pointSize * .5), y1 + xOffset - (pointSize * .5), pointSize, pointSize);
    if (hasText && fermText) {
        theRect = NSUnionRect(theRect, [fermText frame]);
    }
    if (routineCode == SYMBOLTRILL) {
        theRect = NSUnionRect(theRect, [self getTrillEraseRect]);
    }
    return theRect;
}

/*******************************/
#define EXTRA_SPACE_AT_TOP (pointSize * 2.0)
- (NSRect)getTrillEraseRect
{
	NSRect theRect = NSMakeRect([self x1] - (pointSize * .5), y1 + xOffset - (pointSize * .5), pointSize, pointSize);
	float leftEdge, rightEdge, topEdge, bottomEdge;
    float yPos;
    int rVersion = [CONTROLLER readVersion];
    if (rVersion == 0 || rVersion > 330) {
        float verticalPos = y1 + xOffset - [[noteAssoc staffAssoc] y1];
        int measureNum2 = [self measureNum];
        float trillDistance = (isAChord ([noteAssoc routineCode]) ? [[noteAssoc mainNote] midiDuration]  : [noteAssoc midiDuration]);
        float x2Pos = [[score editor] calcXPositionStartingAt:&measureNum2 :[self beatPos] with:trillDistance inScore:score];
        x2Pos += [[noteAssoc staffAssoc] x1];
        System *system1 = [score findSystemFromMeasure:[self measureNum]];
        System *system2 = [score findSystemFromMeasure:measureNum2];
		if (system1 == system2) {
            if (x2Pos - theRect.origin.x > pointSize) theRect.size.width = x2Pos - theRect.origin.x;
		}
		else if ([score findPageOfSystem:system1] == [score findPageOfSystem:system2]) {
			leftEdge = [system2 leftEdgeAfterClef];
			rightEdge = [system1 rightEdge];
			topEdge = NSMaxY(theRect) + (pointSize * .5);
            yPos = [[system2 findGlobalStaff:[[noteAssoc staffAssoc] gStaffNum]] y1] + verticalPos;
           
			bottomEdge = yPos - (pointSize * .5);
			theRect = NSMakeRect(leftEdge, bottomEdge, rightEdge - leftEdge, topEdge - bottomEdge);
		}
		else {
			leftEdge = [system2 leftEdgeAfterClef];
			rightEdge = [system1 rightEdge];
			topEdge =  [[score topStaffOnThisPage] y1] + EXTRA_SPACE_AT_TOP;
			bottomEdge = 0.0;
			theRect = NSMakeRect(leftEdge, bottomEdge, rightEdge - leftEdge, topEdge - bottomEdge);
		}
	}
	return theRect;
}
/*******************************/
- (void)removeTextFromView
{
	if (nextSymbol) {
		[nextSymbol removeTextFromView];
	}
	if (fermText) [fermText removeFromSuperview];
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWFermata\n");
#endif	

}
/*******************************/

@end
