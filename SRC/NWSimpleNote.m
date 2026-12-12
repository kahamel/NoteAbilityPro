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
#import "NWSimpleNote.h"
#import "AnteScrollingView.h"
/*******************************/

@implementation NWSimpleNote : NWImage

extern NSColor *nathanColor;
/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        routineCode = SIMPLENOTE;
        pointSize = 24.0;
        missedEvent = 0;
        isLabel = NO;
        isGFWD = NO;
        duration = 0.0;
    }
    return self;
}
/*******************************/
#define LABEL_XOFFSET (pointSize * .35)
#define LABEL_TEXT_OFFSET (pointSize * .2)

- (void)drawImage:(float)scale :(float)origin :(float)roof :(float)floor with:(NSMutableArray *)staffList inKey:(int)key
{
    float xPos = origin + (xAbsolute * scale);
    
    if (isLabel) {
        [nathanColor set];
        [DRAWER drawLineWithWidth:xPos - LABEL_XOFFSET :floor + 2.0 :xPos - LABEL_XOFFSET :roof - 6.0 :1.0];
        [DRAWER placeColouredStringAt:label :xPos - LABEL_TEXT_OFFSET :roof - 12.0 :[NSFont fontWithName:@"Helvetica" size:10.0] :nathanColor];
        
    }
    else {
        if (missedEvent) [[NSColor redColor] set];
        else [self setColor];
        [DRAWER setMusicFont:pointSize];
        [self drawNoteAt:xPos :scale :floor using:staffList inKey:key];
    }
}
/*******************************/
- (void)drawGFWD:(float)scale :(float)origin :(float)topStaff :(float)staffSpacing
{
    if (isGFWD) {
        [self setColorForStaff];
        float xPos = origin + (xAbsolute * scale);
         float yPos = topStaff - ((staffNum) * staffSpacing) + (staffSpacing / 2.0);
        
        
        [DRAWER PSFillOval:xPos - 4.0 :yPos -4.0 :8.0 :8.0];
        [[NSColor blackColor] set];
        [DRAWER PSFrameOval:xPos - 4.0 :yPos -4.0 :8.0 :8.0 :0.5];
    }
}
/*******************************/
- (void)drawNoteAt:(float)xPos :(float)scale :(float)bottom using:(NSMutableArray *)staffList inKey:(int)key
{
    NWStaff *staff;
    
    if ([staffList count] < 2 || pitch >= 60) {
        staff = [staffList objectAtIndex:0];
        int localSteps = [self countSteps:pitch :TREBLECLEF :key];
        float yPos = [staff y1] + (localSteps * [staff staffSpace]);
        [self drawLedgersAt:xPos :yPos on:staff];
        [self drawHead:xPos :yPos];
        [self addAccidental:xPos :yPos];
        if (missedEvent) [self drawMissedEvent:xPos :yPos :bottom];
        else [self drawDurationBar:xPos :yPos :scale];
   }
    else {
        staff = [staffList objectAtIndex:1];
        int localSteps = [self countSteps:pitch :BASSCLEF :key];
        float yPos = [staff y1] + (localSteps * [staff staffSpace]);
        [self drawLedgersAt:xPos :yPos on:staff];
        [self drawHead:xPos :yPos];
        [self addAccidental:xPos :yPos];
        if (missedEvent) [self drawMissedEvent:xPos :yPos :bottom];
        else [self drawDurationBar:xPos :yPos :scale];
    }
}
#define DURATION_BAR_START (pointSize * .2)
#define DURATION_BAR_MIN 4.0
#define DURATION_BAR_WIDTH (pointSize / 8.0)

/*******************************/
- (void)drawDurationBar:(float)xPos :(float)yPos :(float)scale
{
    NSRect drawRect;
    float xPos2;
	[[NSColor colorWithCalibratedRed:0 green:0 blue:0 alpha:0.35] set];
    if (duration == 0.0) xPos2 = xPos + scale * 4.0;
    else xPos2 = xPos + (duration * scale) - DURATION_BAR_START;
    if (xPos2 - xPos > DURATION_BAR_MIN) {
        drawRect = NSMakeRect(xPos, yPos - (DURATION_BAR_WIDTH * .5), xPos2 - xPos, DURATION_BAR_WIDTH);
        NSRectFillUsingOperation(drawRect, NSCompositingOperationSourceOver);
    }
}
/*******************************/
- (void)drawMissedEvent:(float)xPos :(float)yPos :(float)bottom
{
    char string[5] = {0,0,0,0,0};
    [DRAWER drawLineWithWidth:xPos :yPos :xPos :bottom + 4.0 :0.5];
    if (missedEvent != -1) {
        sprintf((char *)string, "%d", missedEvent);
        [DRAWER placeCharAt:(char *)string :xPos :bottom + 4.0 :[NSFont fontWithName:@"Helvetica" size:10.0]];
    }
}
/*******************************/
- (void)addAccidental:(float)x :(float)y
{
    float xPos = x - NOTEHALFWIDTH - ((2 * ACC_MULT) + NACC_OFF);
    float yPos = y;
    [DRAWER setMusicFont:pointSize];
    switch (accidental) {
        case DBLSHARP:
            [DRAWER placeMusicCharCodeAt:CG_DSHARP : 1 :xPos + DSHARP_IN : yPos : pointSize]; break;
        case SHARP:
            [DRAWER placeMusicCharCodeAt:CG_SHARP : 1 : xPos + SHARP_IN : yPos : pointSize]; break;
        case NATURAL:
            [DRAWER placeMusicCharCodeAt:CG_NATURAL : 1 : xPos + NAT_FLAT_IN : yPos : pointSize]; break;
        case FLAT:
            [DRAWER placeMusicCharCodeAt:CG_FLAT : 1 : xPos + NAT_FLAT_IN : yPos : pointSize]; break;
        case DBLFLAT:
            [DRAWER placeMusicCharCodeAt:CG_DFLAT : 1 : xPos + DFLAT_OFFSET : yPos : pointSize]; break;
        case THREEQ_SHARP:
             [DRAWER PSThreeQuarterSharp:xPos + TQSHARP_IN : yPos : pointSize]; break;
        case ONEQ_SHARP:
             [DRAWER PSQuarterSharp:xPos + QSHARP_IN : yPos : pointSize]; break;
        case ONEQ_FLAT:
             [DRAWER PSQuarterFlat:xPos + QFLAT_IN : yPos : pointSize]; break;
        case THREEQ_FLAT:
             [DRAWER PSThreeQuarterFlat:xPos + TQFLAT_IN : yPos : pointSize]; break;
        case QFLATD:
        case QFLATU:
        case FLATD:
        case FLATU:
        case TQFLATD:
        case TQFLATU:
        case NATD:
        case NATU:
        case QSHARPD:
        case QSHARPU:
        case SHARPD:
        case SHARPU:
        case TQSHARPD:
        case TQSHARPU:
        case NATARROWD:
        case NATARROWU:
             [DRAWER PSEighthAcc:xPos : yPos : accidental : pointSize];
        default: ;
    }
}
/*********************************************/
- (void)drawHead:(float)xPos :(float)yPos
{
    [DRAWER placeMusicCharCodeAt:CG_QUARTERHEAD : 1 : xPos - NOTEHALFWIDTH : yPos : pointSize];
}
/*******************************/
- (void)drawLedgersAt:(float)x :(float)y on:(NWStaff *)staff
{
    float baseLine = [staff y1];
    float lineHeight = [staff pointSize] / 4;
    float yBot = baseLine - lineHeight;
    float yTop = [staff topLine] + lineHeight;
    float xPos = x - NOTEHALFWIDTH;
    if (y <= yBot) {
        [DRAWER PSDrawLedgersDown:xPos : yBot : lineHeight : y : pointSize : [staff pointSize] : [DRAWER musicFont]];
    }
    else if (y >= yTop) {
        [DRAWER PSDrawLedgersUp:xPos : yTop : lineHeight : y : pointSize : [staff pointSize] : [DRAWER musicFont]];
    }
}
/*******************************/
- (int)countSteps:(int)keyNum :(int)clefType :(int)kSig
{
    int octave, semitones, localSteps, baseIndex;
	if (clefType == 0) clefType = TREBLECLEF;
    baseIndex = (kSig + FLAT_KEYS) * SEMITONES_PER_OCTAVE;
    octave = keyNum / SEMITONES_PER_OCTAVE;
    semitones = keyNum % SEMITONES_PER_OCTAVE;	
	localSteps = (octave * STEPS_PER_OCTAVE) + (stepTable[baseIndex + semitones]);
	accidental = accTable[baseIndex + semitones];
    return localSteps - getBaseValue(clefType);
}
/*******************************/
- (void)setMissedEvent:(int)event
{
    missedEvent = event;
}
/*******************************/
- (void)setLabel:(NSString *)s :(float)time
{
    label = [NSString stringWithString:s];
    isLabel = YES;
    xAbsolute = time;
}
- (NSString *)label
{
    if (label) return label;
    else return @"";

}
/*******************************/
- (void)setGFWD:(NSString *)s :(float)time
{
    label = [NSString stringWithString:s];
    isGFWD = YES;
    xAbsolute = time;
}

/*******************************/
- (void)setPitch:(int)p andVel:(int)vel inKey:(int)key :(float)timeDiff
{
    pitch = p;
    velocity = vel;
    xAbsolute = timeDiff;
    steps = [self countSteps:pitch :TREBLECLEF :key];
}
/*******************************/
- (void)setPitch:(int)p andVel:(int)vel inKey:(int)key atTime:(float)time
{
    pitch = p;
    velocity = vel;
    xAbsolute = time;
    steps = [self countSteps:pitch :TREBLECLEF :key];
}
- (void)setDuration:(float)dur { duration = dur; }

/*******************************/
- (void)doNoteOff:(float)time
{
    duration = time - xAbsolute;
}
/*******************************/
- (int)pitch { return pitch; }
- (int)velocity { return velocity; }
- (float)duration { return duration; }
- (NSTimeInterval) xAbsolute { return xAbsolute; }
- (BOOL)regularNote
{
    if (isLabel || missedEvent) return NO;
    else return YES;
}
- (void)setStaffNum:(int)sNum { staffNum = sNum; }
- (int)staffNum { return staffNum; }
- (void)setColorForStaff
{
    if (staffNum < 10) {
        [[NSColor colorWithCalibratedRed:(staffNum * .1) green:0.0 blue:1.0 - (staffNum * .1) alpha:1.0] set];
    }
    else if (staffNum < 20) {
        [[NSColor colorWithCalibratedRed:1.0 green:((staffNum - 10) * .1) blue:((staffNum - 10) * .1)  alpha:1.0] set];
    }
    else if (staffNum < 30) {
        [[NSColor colorWithCalibratedRed:1.0 - ((staffNum - 20) * .1) green:1.0 - ((staffNum - 20) * .1) blue:1.0  alpha:1.0] set];
    }
    else if (staffNum < 40) {
        [[NSColor colorWithCalibratedRed:((staffNum - 30) * .1) green:0.0 blue:1.0 - ((staffNum - 30) * .1) alpha:1.0] set];
    }
    else if (staffNum < 50) {
        [[NSColor colorWithCalibratedRed:1.0 green:((staffNum - 40) * .1) blue:((staffNum - 40) * .1)  alpha:1.0] set];
    }
    else if (staffNum < 60) {
        [[NSColor colorWithCalibratedRed:1.0 - ((staffNum - 50) * .1) green:1.0 - ((staffNum - 50) * .1) blue:1.0  alpha:1.0] set];
    }
    else [[NSColor grayColor] set];
}

- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
    [aCoder encodeValuesOfObjCTypes:"iiiiifccd", &staffNum, &pitch, &velocity, &accidental, &missedEvent, &duration, &isLabel, &isGFWD, &xAbsolute];
    [aCoder encodeObject:label];
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    [aDecoder decodeValuesOfObjCTypes:"iiiiifccd", &staffNum, &pitch, &velocity, &accidental, &missedEvent, &duration, &isLabel, &isGFWD, &xAbsolute];
    label = [aDecoder decodeObject];
    return self;
}
/*******************************/
- (NSString *)printData:(AnteScrollingView *)view
{
//    NSString *s;
    if (isLabel){
        return [NSString stringWithFormat:@"%.3f\tLABEL\t%@\n", xAbsolute, label];
    }
    else if (missedEvent) {
        return [NSString stringWithFormat:@"%.3f\tMISSED\t%d\n", xAbsolute, missedEvent];

    }
    else if (isGFWD) {
        return [NSString stringWithFormat:@"%.3f\tGROUP\t%@\t%@\n", xAbsolute, label, [view fatherNameAt:staffNum]];
    }
    else {
        return [NSString stringWithFormat:@"%.3f\tNOTE\t%d\t%d\t%f\n", xAbsolute, pitch, velocity, duration];
        
    }
}
/*******************************/
- (void)dealloc
{
}
/*******************************/
@end
