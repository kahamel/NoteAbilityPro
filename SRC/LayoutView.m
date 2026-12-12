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
#import "PageLayoutController.h"

@implementation LayoutView

@synthesize controllerOutlet;
/*********************************************************************/
extern int measurementUnit;
extern float measureDiv[];
#define DEFAULTWIDTH 68
#define DEFAULTHEIGHT 88
#define VIEWWIDTH 168
#define VIEWHEIGHT 168
#define MIDWIDTH 84
#define MIDHEIGHT 84
#define SIZEDIV 9
#define DSIZEDIV 18
#define LAYOUTWIDTH 1.0
/*********************************************************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) {
        paperRect = NSMakeRect(MIDWIDTH - DEFAULTWIDTH/2, MIDHEIGHT - DEFAULTHEIGHT/2, DEFAULTWIDTH, DEFAULTHEIGHT);
        pageRect = NSMakeRect(0.0, 0.0, 0.0, 0.0);
    }
    return self;
}
/*********************************************************************/
- (IBAction)updateView:(id)sender
{
    NSPrintInfo *pInfo;
    pInfo = [[CONTROLLER pageLayout] printInfo];
    [[pInfo dictionary] setObject:[NSNumber numberWithFloat:[CONTROLLER getPrintScale]] forKey:NSPrintScalingFactor];
    [self display];
}
/*********************************************************************/
- (void)updateWith:pLayout
{
    NSSize pSize;
    NSPrintInfo *pInfo = [[CONTROLLER pageLayout] printInfo];
    [[pInfo dictionary] setObject:[NSNumber numberWithFloat:[CONTROLLER  getPrintScale]] forKey:NSPrintScalingFactor];
    pSize = [pInfo paperSize];	// reset this....
    paperRect = NSMakeRect(MIDWIDTH - (pSize.width / DSIZEDIV), MIDHEIGHT - (pSize.height / DSIZEDIV), (pSize.width / SIZEDIV), (pSize.height / SIZEDIV));

    [self display];
}
/*********************************************************************/
- (void)setPaperRectFromScore
{
    NSPrintInfo *pInfo = [[CONTROLLER pageLayout] printInfo];
    NSSize pSize;
    pSize = [pInfo paperSize];
    paperRect = NSMakeRect(MIDWIDTH - (pSize.width / DSIZEDIV), MIDHEIGHT - (pSize.height / DSIZEDIV), (pSize.width / SIZEDIV), (pSize.height / SIZEDIV));
}

/*********************************************************************/
- (void)setPageRectFromScore
{
    NSRect dRect;
    float top,left,right,bottom;
    NSPrintInfo *pInfo = [[CONTROLLER pageLayout] printInfo];
    float red = [[[pInfo dictionary] objectForKey:NSPrintScalingFactor] floatValue];
    id score = SCORE;
    if ([score isKindOfClass:[ScoreView class]]) {
        dRect = [score docRect];
        pageRect = NSMakeRect(MIDWIDTH - ((dRect.size.width / DSIZEDIV) * red), MIDHEIGHT - ((dRect.size.height / DSIZEDIV) * red), ((dRect.size.width / SIZEDIV) * red), ((dRect.size.height / SIZEDIV) * red));
        left = [pInfo leftMargin];
        right = [pInfo rightMargin];
        top = [pInfo topMargin];
        bottom = [pInfo bottomMargin];
        if (![pInfo isVerticallyCentered]) {
            pageRect.origin.x = paperRect.origin.x + (left / SIZEDIV);
            pageRect.origin.y = (NSMaxY(paperRect)-(top / SIZEDIV)) -
                pageRect.size.height;
        }
    }
    else pageRect = NSMakeRect(0.0, 0.0, 0.0, 0.0);
}
/*********************************************************************/
- (void)drawStaves
{
    NSPrintInfo *pInfo = [[CONTROLLER pageLayout] printInfo];
    float top,bottom,left,right;
    float red = [[[pInfo dictionary] objectForKey:NSPrintScalingFactor] floatValue] / SIZEDIV;
    float originX = pageRect.origin.x;
    float originY = pageRect.origin.y;
    float xPos1, yPos1, xPos2, yPos2;
    NSEnumerator *enum1, *enum2;
    NWSystemBrace *brace;
    id system, staff;
    ScoreView *score = SCORE;
    left = [pInfo leftMargin];
    right = [pInfo rightMargin];
    top = [pInfo topMargin];
    bottom = [pInfo bottomMargin];
    if (![pInfo isVerticallyCentered]) {
        originX = paperRect.origin.x + (left / SIZEDIV);
        originY = (NSMaxY(paperRect)-(top / SIZEDIV)) - pageRect.size.height;
    }
    if (pageRect.size.width > 0.0) {
        if ([score isKindOfClass:[ScoreView class]]) {
            enum1 = [[[[score pageList] objectAtIndex:0] systemList] objectEnumerator];
             while ((system = [enum1 nextObject])) {
                enum2 = [[system staffList] objectEnumerator];
                while ((staff = [enum2 nextObject])) {
                    xPos1 = originX + ([staff x1] * red);
                    xPos2 = originX + ([staff x2] * red);
                    yPos1 = originY + ([staff y1] * red);
                    [DRAWER drawLineWithWidth:xPos1 : yPos1 : xPos2 : yPos1 : 3.0];
                }
                brace = [system brace];
                xPos1 = originX + ([brace x1] * red);
                yPos1 = originY + ([brace top] * red);
                yPos2 = originY + ([brace bottom] * red);
                [DRAWER drawLineWithWidth:xPos1 : yPos1 : xPos1 : yPos2 : 1.0];
            }
        }
    }
}
/*********************************************************************/
- (void)drawRect:(NSRect)rects
{
    NSPrintInfo *pInfo = [[CONTROLLER pageLayout] printInfo];
    [CONTROLLER updatePrintInfoWith:pInfo];
    [self setPaperRectFromScore];
    [self setPageRectFromScore];
    [[NSColor lightGrayColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRect([self bounds]);
    [[NSColor whiteColor] set];
    NSRectFill(paperRect);
    [[NSColor blackColor] set];
    NSFrameRect(paperRect);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:LAYOUTWIDTH];
    [path moveToPoint:NSMakePoint(paperRect.origin.x + LAYOUTWIDTH, paperRect.origin.y - LAYOUTWIDTH)];
    [path relativeLineToPoint:NSMakePoint(paperRect.size.width, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0,paperRect.size.height)];
    [path stroke];
    [[NSColor blueColor] set];
    NSFrameRect(pageRect);
    [[NSColor darkGrayColor] set];
    [self drawStaves];
    [[NSColor blackColor] set];
    [self setLayoutText:pInfo]; // added in 10.2 - extra in 10.1
}
/*********************************************************************/
- (void)changeScale:sender
{
    NSPrintInfo *pInfo = [[CONTROLLER pageLayout] printInfo];
    float scale = [sender intValue] / 100.0;
    [scaleOutlet setIntValue:[sender intValue]];
    [[pInfo dictionary] setObject:[NSNumber numberWithFloat:scale]
        forKey:NSPrintScalingFactor];    
    [self display];
}
/*********************************************************************/
- (void)setLayoutPaperSize:sender
{
    NSPrintInfo *pInfo = [[CONTROLLER pageLayout] printInfo];
    [self setPaperSizeIn:pInfo];
    [self setLayoutText:pInfo];
    [self display];
}
/*********************************************************************/
- (void)setPaperSizeIn:(NSPrintInfo *)pInfo
{
    if (floor(NSAppKitVersionNumber) <= NSAppKitVersionNumber10_1) { // 10.1 or less 
        if ([pInfo orientation] == NSPaperOrientationPortrait) {
            switch ([paperOutlet selectedTag]) {
                case US_LETTER:
                    [pInfo setPaperSize:NSMakeSize(612.0, 792.0)]; break;
                case US_LEGAL:  
                    [pInfo setPaperSize:NSMakeSize(612.0, 1008.0)]; break;
                case TABLOID_PAPER:
                    [pInfo setPaperSize:NSMakeSize(792.0, 1224.0)]; 
                    break;
                case LEDGER_PAPER:
                    [pInfo setPaperSize:NSMakeSize(1224.0, 792.0)]; 
                    break;
                case EXECUTIVE_PAPER:
                    [pInfo setPaperSize:NSMakeSize(522.0, 756.0)]; break;
                case UNIVERSAL_PAPER:
                    [pInfo setPaperSize:NSMakeSize(842.0, 1224.0)]; break;
                case A3_PAPER: 
                    [pInfo setPaperSize:NSMakeSize(842.0, 1191.0)];break;
                case A4_PAPER: 
                    [pInfo setPaperSize:NSMakeSize(595.0, 842.0)]; break;
                case A5_PAPER: 
                    [pInfo setPaperSize:NSMakeSize(420.0, 595.0)]; break;
                case A6_PAPER: 
                    [pInfo setPaperSize:NSMakeSize(298.0, 420.0)]; break;
                case B3_PAPER:
                    [pInfo setPaperSize:NSMakeSize(1032.0, 1460.0)]; break;
                case B4_PAPER:
                    [pInfo setPaperSize:NSMakeSize(729.0, 1032.0)]; break;
                case B5_PAPER:
                    [pInfo setPaperSize:NSMakeSize(516.0, 729.0)]; break;
                case B6_PAPER:
                    [pInfo setPaperSize:NSMakeSize(363.0, 516.0)];  break;
                case C3_PAPER:
                    [pInfo setPaperSize:NSMakeSize(649.0, 1008.0)]; break;
                case C4_PAPER:
                    [pInfo setPaperSize:NSMakeSize(279.0, 639.0)]; break;
                case C5_PAPER:
                    [pInfo setPaperSize:NSMakeSize(459.0, 649.0)]; break;
                case CMC_MUSIC:
                    [pInfo setPaperSize:NSMakeSize(684.0, 900.0)];
                    break;
                case CMC_MUSIC2:
                    [pInfo setPaperSize:NSMakeSize(792.0, 1080.0)];
                    break;
                default:
                    [pInfo setPaperSize:NSMakeSize(612.0, 792.0)]; break;
            }
        }
        else {
        switch ([paperOutlet selectedTag]) {
                case US_LETTER: 
                    [pInfo setPaperSize:NSMakeSize(792.0, 612.0)]; break;
                case US_LEGAL:  
                    [pInfo setPaperSize:NSMakeSize(1008.0, 612.0)]; break;
                case TABLOID_PAPER:
                    [pInfo setPaperSize:NSMakeSize(1224.0, 792.0)]; break;
                case LEDGER_PAPER:
                    [pInfo setPaperSize:NSMakeSize(792.0, 1224.0)]; break;
                case EXECUTIVE_PAPER:
                    [pInfo setPaperSize:NSMakeSize(756.0, 522.0)]; break;
                case UNIVERSAL_PAPER:
                    [pInfo setPaperSize:NSMakeSize(1224.0, 842.0)]; break;
                case A3_PAPER: 
                    [pInfo setPaperSize:NSMakeSize(1191.0, 842.0)]; break;
                case A4_PAPER: 
                    [pInfo setPaperSize:NSMakeSize(842.0, 595.0)]; break;
                case A5_PAPER: 
                    [pInfo setPaperSize:NSMakeSize(595.0, 420.0)]; break;
                case A6_PAPER: 
                    [pInfo setPaperSize:NSMakeSize(420.0, 298.0)]; break;
                case B3_PAPER:
                    [pInfo setPaperSize:NSMakeSize(1460.0, 1032.0)]; break;
                case B4_PAPER:
                    [pInfo setPaperSize:NSMakeSize(1032.0, 729.0)]; break;
                case B5_PAPER:
                    [pInfo setPaperSize:NSMakeSize(729.0, 516.0)]; break;
                case B6_PAPER:
                    [pInfo setPaperSize:NSMakeSize(516.0, 363.0)]; break;
                case C3_PAPER:
                    [pInfo setPaperSize:NSMakeSize(1008.0, 649.0)]; break;
                case C4_PAPER:
                    [pInfo setPaperSize:NSMakeSize(639.0, 279.0)]; break;
                case C5_PAPER:
                    [pInfo setPaperSize:NSMakeSize(649.0,459.0)]; break;
                case CMC_MUSIC:
                    [pInfo setPaperSize:NSMakeSize(900.0, 684.0)];break;
                case CMC_MUSIC2:
                    [pInfo setPaperSize:NSMakeSize(1080.0, 792.0)]; break;
                default:
                    [pInfo setPaperSize:NSMakeSize(792.0, 612.0)]; break;
            }    
        }
    }
}
/*********************************************************************/
- (void)setPaperOrientation:sender
{
    NSPrintInfo *pInfo = [[CONTROLLER pageLayout] printInfo];
    NSInteger tag = [(NSButton *)sender tag];
    [pInfo setOrientation:tag];
     if (tag == 0) {
       [portraitOutlet setState:YES];
       [landscapeOutlet setState:NO];
    }
    else {
        [portraitOutlet setState:NO];
        [landscapeOutlet setState:YES];
    }
    [self setPaperRectFromScore];
    [self setLayoutText:pInfo];
    [self display];
}
/*********************************************************************/
- (void)setSizeAndOrientationWith:(NSPrintInfo *)pInfo
{
    NSSize size;
    float fValue;
    if (floor(NSAppKitVersionNumber) <= NSAppKitVersionNumber10_1) { // 10.1 or less 
        if ([pInfo orientation] == NSPaperOrientationPortrait) {
            [portraitOutlet setState:YES];
            [landscapeOutlet setState:NO];
        }
        else {
            [portraitOutlet setState:NO];
            [landscapeOutlet setState:YES];
        }
        size = [pInfo paperSize];
        NSLog(@"paperSize is %f %f", size.width, size.height);
        if ([pInfo orientation] == NSPaperOrientationPortrait) {
            if (size.width == 612.0 && size.height == 792.0) [paperOutlet selectItemAtIndex:US_LETTER];
            else if (size.width == 612.0 && size.height == 1008.0) [paperOutlet selectItemAtIndex:US_LEGAL];
            else if (size.width == 792.0 && size.height == 1224.0) [paperOutlet selectItemAtIndex:TABLOID_PAPER];
            else if (size.width == 1224.0 && size.height == 792.0) [paperOutlet selectItemAtIndex:LEDGER_PAPER];
            else if (size.width == 522.0 && size.height == 756.0) [paperOutlet selectItemAtIndex:EXECUTIVE_PAPER];
            else if (size.width == 842.0 && size.height == 1224.0) [paperOutlet selectItemAtIndex:UNIVERSAL_PAPER];
            else if (size.width == 842.0 && size.height == 1191.0) [paperOutlet selectItemAtIndex:A3_PAPER];
            else if (size.width == 595.0 && size.height == 842.0) [paperOutlet selectItemAtIndex:A4_PAPER];
            else if (size.width == 420.0 && size.height == 595.0) [paperOutlet selectItemAtIndex:A5_PAPER];
            else if (size.width == 298.0 && size.height == 420.0) [paperOutlet selectItemAtIndex:A6_PAPER];
            else if (size.width == 1032.0 && size.height == 1460.0) [paperOutlet selectItemAtIndex:B3_PAPER];
            else if (size.width == 729.0 && size.height == 1032.0) [paperOutlet selectItemAtIndex:B4_PAPER];
            else if (size.width == 516.0 && size.height == 729.0) [paperOutlet selectItemAtIndex:B5_PAPER];
            else if (size.width == 516.0 && size.height == 363.0) [paperOutlet selectItemAtIndex:B6_PAPER];
            else if (size.width == 649.0 && size.height == 1008.0) [paperOutlet selectItemAtIndex:C3_PAPER];
            else if (size.width == 279.0 && size.height == 639.0) [paperOutlet selectItemAtIndex:C4_PAPER];
            else if (size.width == 459.0 && size.height == 649.0) [paperOutlet selectItemAtIndex:C5_PAPER];
            else if (size.width == 684.0 && size.height == 900.0) [paperOutlet selectItemAtIndex:CMC_MUSIC];
            else if (size.width == 792.0 && size.height == 1080.0) [paperOutlet selectItemAtIndex:CMC_MUSIC2];
            else [paperOutlet selectItemAtIndex:US_LETTER];
        }
        else {
            if (size.width == 792.0 && size.height == 612.0) [paperOutlet selectItemAtIndex:US_LETTER];
            else if (size.width == 1008.0 && size.height == 612.0) [paperOutlet selectItemAtIndex:US_LEGAL];
            else if (size.width == 1224.0 && size.height == 792.0) [paperOutlet selectItemAtIndex:TABLOID_PAPER];
            else if (size.width == 792.0 && size.height == 1224.0) [paperOutlet selectItemAtIndex:LEDGER_PAPER];
            else if (size.width == 756.0 && size.height == 522.0) [paperOutlet selectItemAtIndex:EXECUTIVE_PAPER];
            else if (size.width == 1224.0 && size.height == 842.0) [paperOutlet selectItemAtIndex:UNIVERSAL_PAPER];
            else if (size.width == 1191.0 && size.height == 842.0) [paperOutlet selectItemAtIndex:A3_PAPER];
            else if (size.width == 842.0 && size.height == 595.0) [paperOutlet selectItemAtIndex:A4_PAPER];
            else if (size.width == 595.0 && size.height == 420.0) [paperOutlet selectItemAtIndex:A5_PAPER];
            else if (size.width == 420.0 && size.height == 298.0) [paperOutlet selectItemAtIndex:A6_PAPER];
            else if (size.width == 1460.0 && size.height == 1032.0) [paperOutlet selectItemAtIndex:B3_PAPER];
            else if (size.width == 1032.0 && size.height == 729.0) [paperOutlet selectItemAtIndex:B4_PAPER];
            else if (size.width == 729.0 && size.height == 516.0) [paperOutlet selectItemAtIndex:B5_PAPER];
            else if (size.width == 363.0 && size.height == 516.0) [paperOutlet selectItemAtIndex:B6_PAPER];
            else if (size.width == 1008.0 && size.height == 649.0) [paperOutlet selectItemAtIndex:C3_PAPER];
            else if (size.width == 639.0 && size.height == 279.0) [paperOutlet selectItemAtIndex:C4_PAPER];
            else if (size.width == 649.0 && size.height == 459.0) [paperOutlet selectItemAtIndex:C5_PAPER];
            else if (size.width == 900.0 && size.height == 684.0) [paperOutlet selectItemAtIndex:CMC_MUSIC];
            else if (size.width == 1080.0 && size.height == 792.0) [paperOutlet selectItemAtIndex:CMC_MUSIC2];
            else [paperOutlet selectItemAtIndex:US_LETTER];   
        }
    }
    fValue = [[[pInfo dictionary] objectForKey:NSPrintScalingFactor] floatValue];
    [scaleOutlet setIntValue:iRound(fValue * 100.0)];
    [scaleSlider setIntValue:iRound(fValue * 100.0)];
    [self setLayoutText:pInfo];
    [self display];
}
/*********************************************************************/
- (NSPaperOrientation)orientation
{
    if ([(NSButton *)portraitOutlet state]) return NSPaperOrientationPortrait;
    else return NSPaperOrientationLandscape;
}
/*********************************************************************/
- (int)paperType
{
    return (int)[[paperOutlet selectedItem] tag];
}
/*********************************************************************/
- (void)setLayoutText:(NSPrintInfo *)pInfo
{
    char textString[64];
    NSSize pSize = [pInfo paperSize];
    float width = pSize.width / measureDiv[measurementUnit];
    float height = pSize.height / measureDiv[measurementUnit];
    width = ((iRound)(width * 4)) / 4.0;
    height = ((iRound)(height * 4)) / 4.0;
    switch (measurementUnit) {
        case NSInchUnit: sprintf(textString, "%.2f X %.2f inches", width, height); break;
    	case NSCentimeterUnit: sprintf(textString, "%.2f X %.2f cm", width, height); break;
        case NSPointUnit: sprintf(textString, "%.2f X %.2f pt.", width, height); break;
        case NSPicaUnit: sprintf(textString, "%.2f X %.2f picas", width, height); break;
    }
    [textOutlet setStringValue:[NSString stringWithCString:textString encoding:NSUTF8StringEncoding]];
}
/*********************************************************************/
- (IBAction)doOddPages:(NSSlider *)sender {
    [oddPagesOutlet setFloatValue:(float)((int)([sender floatValue] * 4.0) / 4.0)];
    [self updateView:self];
}

- (IBAction)doEvenPages:(NSSlider *)sender {
    [evenPagesOutlet setFloatValue:(float)((int)([sender floatValue] * 4.0) / 4.0)];
    [self updateView:self];

}

- (IBAction)doLeftMargin:(NSSlider *)sender {
    [lMarginOutlet setFloatValue:(float)((int)([sender floatValue] * 4.0) / 4.0)];
    [self updateView:self];

}

- (IBAction)doTopMargin:(NSSlider *)sender {
    [tMarginOutlet setFloatValue:(float)((int)([sender floatValue] * 4.0) / 4.0)];
    [self updateView:self];
}





@end
