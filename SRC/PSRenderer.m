/*********************************************************************//*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import <ApplicationServices/ApplicationServices.h>
#import "NWAll.h"
#import "noteDefs.h"
@implementation PSRenderer

#import "fontMap.h"
#import "fontDefines.h"


static NSBezierPath *path;
extern NSColor *buttonColor;
extern NSColor *barlineColor;
extern NSColor *spineColor;
extern NSColor *nathanColor;
extern NSColor *flashColor;
extern NSColor *soundColor;
extern NSColor *darkGreenColor;
static float scriabinSize = 24.0;
#define ANTIALIAS_WIDTH 0.1
#define MIN_RATIO 1.5
#define SLUR_DIV 0.8
/******************/

float calcAntialiasingWidth()
{
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
	if ([[NSScreen mainScreen] respondsToSelector:@selector(backingScaleFactor)]) {
		float res = [[NSScreen mainScreen] backingScaleFactor];
		if (res == 2.0) return 1.0;
		else return ANTIALIAS_WIDTH;
	}
	return ANTIALIAS_WIDTH;
#else 
    return ANTIALIAS_WIDTH;
#endif
}
/******************/
BOOL calcAntialiasingOn()
{
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
    if ([CONTROLLER antialiasingOn] == NO) {
        if ([[NSScreen mainScreen] respondsToSelector:@selector(backingScaleFactor)]) {
            float res = [[NSScreen mainScreen] backingScaleFactor];
            if (res == 2.0) return YES;
        }
        return NO;
    }
    return YES;
#else
    if ([CONTROLLER antialiasingOn] == NO) return NO;
    else return YES;
#endif
}
/******************/


void PSInit()
{
}
/******************/
void setScriabin(float pSize)
{
	if ([NSApp musicFont] == OLDSCRIABIN_FONT) [[NSFont fontWithName:@"Scriabin6" size:pSize] set];
	else [[NSFont fontWithName:@"Scriabin" size:pSize] set];
    scriabinSize = pSize;
}
/******************/
void rectFrame(float w, float h, float x, float y)
{
#ifdef _OSX_
    [NSBezierPath strokeRect:NSMakeRect(x,y,w,h)];
#else
    PSnewpath();
    PSmoveto(x,y);
    PSrlineto(w, 0.0);
    PSrlineto(0.0, h);
    PSrlineto(-w, 0.0);
    PSrlineto(0.0, -h);
    PSclosepath();
    PSstroke();
#endif
}
/******************/
void arrowhead(float pscale, float fromX, float fromY, float x1, float y1)
{
    float angle;
#ifdef _OSX_
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y1-fromY),(x1-fromX));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [t scaleBy:pscale];
    [path moveToPoint:NSMakePoint(0.0,0.0)];
    [path relativeLineToPoint:NSMakePoint(-1.0, 2.0)];
    [path relativeLineToPoint:NSMakePoint(7.0, -2.0)];
    [path relativeLineToPoint:NSMakePoint(-7.0, -2.0)];
    [path relativeLineToPoint:NSMakePoint(1.0, 2.0)];
    [path closePath];
    path2 = [t transformBezierPath:path];
    [path2 fill];
#else
    angle = PSatan(y1-fromY, x1-fromX);
    PSgsave();
    PSnewpath();
    PSmoveto(x1, y1);
    PSrotate(angle2 / M_PI * 180.0);
    PSscale(pscale, pscale);
    PSrlineto(-1.0, 2.0);
    PSrlineto(7.0, -2.0);
    PSrlineto(-7.0, -2.0);
    PSrlineto(1.0, 2.0);
    PSclosepath();
    PSfill();
    PSgrestore();
#endif
}
/*****************************/
/*****************************/
void FBcharAt(int aChar, float fSize, float x1, float y1, NSFont *font)
{
    char fbStr[2] = {0,0};
    fbStr[0] = aChar;
    if (aChar == 98 || aChar == 35 || aChar == 110) {
        setScriabin(fSize * 1.25);
        if (aChar == 98) 
            placeMusicCharAt(CGFlat, 1, x1 + (fSize*.15), y1 + (fSize/2.5), fSize);
        else if (aChar == 35) 
            placeMusicCharAt(CGSharp, 1, x1 + (fSize*.15), y1 + (fSize/2.5), fSize);
        else if (aChar == 110) 
            placeMusicCharAt(CGNatural, 1, x1 + (fSize*.15), y1 + (fSize/2.5), fSize);
    }
    if (aChar > 47 && aChar <= 57)
        placeCharAt((char *)fbStr, x1, y1, font);
}
/***************/
void PSSoundStaff(float x1, float y1,float x2, float pSize)
{
	NSRect sBounds;
#ifdef _OSX_
	sBounds = NSMakeRect(x1, y1, x2-x1, pSize * 1.5);		
	[soundColor set];
	NSRectFillUsingOperation(sBounds, NSCompositePlusDarker);
	[[NSColor blackColor] set];
	drawLineWithWidth(x1, y1, x2, y1, 0.5);
	drawLineWithWidth(x1, y1+(pSize * 1.5), x2, y1+(pSize * 1.5), 0.5);
#endif
}
#define DEFAULT_TIFF_LINE_WIDTH 0.75
void PSStaff(float x1, float y1,float x2, float pSize)
{
    register int i;
    float width = (pSize * [NSApp staffThickness]);
    float lHeight = pSize / 4.0;
    float liney1;
    BOOL antiOn = calcAntialiasingOn();
	BOOL clipping = ([CONTROLLER activity] == SAVING_AS_GRAPHICS ? YES : NO);
#ifdef _OSX_
	CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
	if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
		CGContextSetShouldAntialias(ctx, 0);
        path = [NSBezierPath bezierPath];
		for (i = 0; i < 5; i++) {
            liney1 = (float)(int)(y1+(i*lHeight)) + 0.5;            
            [path moveToPoint:NSMakePoint(x1, liney1)];
            [path lineToPoint:NSMakePoint(x2, liney1)];
        }
		[path setLineWidth:ANTIALIAS_WIDTH];
        [path stroke];
		CGContextSetShouldAntialias(ctx, 1);
    }
    else {
		path = [NSBezierPath bezierPath];
		for (i = 0; i < 5; i++) {            
			[path moveToPoint:NSMakePoint(x1, y1+(i*lHeight))];
			[path lineToPoint:NSMakePoint(x2, y1+(i*lHeight))];                    
		}
		if (clipping) [path setLineWidth:DEFAULT_TIFF_LINE_WIDTH];
		else [path setLineWidth:width];
		[path stroke];
    }
#else	// OSXSERVER
    PSsetlinewidth(pSize * [NSApp staffThickness]);
    for (i=0; i < 5; i++) {
        PSmoveto(x1, y1+(i*lHeight));
        PSlineto(x2, y1+(i*lHeight));
    }
    PSstroke();
#endif
}
/*******************************************/
void PSStaffAntialiased(float x1, float y1, float x2, float pSize)
{
    register int i;
    float width = (pSize * [NSApp staffThickness]);
    float lHeight = pSize / 4.0;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    for (i = 0; i < 5; i++) {        
        [path moveToPoint:NSMakePoint(x1, y1+(i*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1+(i*lHeight))];                   
    }
    [path setLineWidth:width];
    [path stroke];
#else	// OSXSERVER
    PSsetlinewidth(pSize * [NSApp staffThickness]);
    for (i=0; i < 5; i++) {
        PSmoveto(x1, y1+(i*lHeight));
        PSlineto(x2, y1+(i*lHeight));
    }
    PSstroke();
#endif
}
/*******************************************/
void PSOneStaff(float x1Pos, float y1Pos, float x2Pos, float pSize)
{
    float width = (pSize * [NSApp staffThickness]);
    float yPos = y1Pos + (pSize / 2.0);
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
//    NSRect theRect;
#ifdef _OSX_
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        path = [NSBezierPath bezierPath];
        adjustY = ((float)(int)(yPos)) + 0.5;
//        theRect = NSMakeRect(x1Pos, adjustY, x2Pos-x1Pos, );
//        NSFrameRectWithWidth(theRect, ANTIALIAS_WIDTH);
        [path moveToPoint:NSMakePoint(x1Pos, adjustY)];
        [path lineToPoint:NSMakePoint(x2Pos, adjustY)];
        [path setLineWidth:ANTIALIAS_WIDTH];
        [path stroke];
    	CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        path = [NSBezierPath bezierPath];
        [path moveToPoint:NSMakePoint(x1Pos, yPos)];
        [path lineToPoint:NSMakePoint(x2Pos, yPos)];
        [path setLineWidth:width];
        [path stroke];
    }
#else
    PSsetlinewidth(pSize * [NSApp staffThickness]);
    PSmoveto(x1Pos, yPos);
    PSlineto(x2Pos, yPos);
    PSstroke();
#endif
}
/*******************************************/
void PSTwoStaff(float x1Pos, float y1Pos, float x2Pos, float pSize)
{
    float width = (pSize * [NSApp staffThickness]);
    float lHeight = (int)(pSize / 4);
//    NSRect theRect;
    int i;
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
    CGContextRef  ctx;
    y1Pos += (pSize / 2.0);
#ifdef _OSX_
    ctx = [[NSGraphicsContext currentContext] graphicsPort];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        path = [NSBezierPath bezierPath];
        for (i = 0; i < 2; i++) {
            adjustY = (float)(int)(y1Pos+(i*lHeight)) + 0.5;
 //           theRect = NSMakeRect(x1Pos, adjustY, x2Pos-x1Pos, ANTIALIAS_WIDTH);
//            NSFrameRectWithWidth(theRect, ANTIALIAS_WIDTH);

            [path moveToPoint:NSMakePoint(x1Pos, adjustY)];
            [path lineToPoint:NSMakePoint(x2Pos, adjustY)];
        }
	[path setLineWidth:ANTIALIAS_WIDTH];
	[path stroke];
    CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        path = [NSBezierPath bezierPath];
        for (i = 0; i < 2; i++) {
            [path moveToPoint:NSMakePoint(x1Pos, y1Pos + (i*lHeight))];
            [path lineToPoint:NSMakePoint(x2Pos, y1Pos + (i*lHeight))];
        }
        [path setLineWidth:width]; 
        [path stroke];
    }
#else
    PSsetlinewidth(width);
    for (i = 0; i < 2; i++) {
        PSmoveto(x1Pos, y1Pos + (i*lHeight));
        PSlineto(x2Pos, y1Pos + (i*lHeight));
    }
    PSstroke();
#endif
}
/*******************************************/
void PSThreeStaff(float x1Pos, float y1Pos, float x2Pos, float pSize)
{
    float width = (pSize * [NSApp staffThickness]);
    float lHeight = (int)(pSize / 4);
    int i;
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
//    NSRect theRect;
    CGContextRef  ctx;
    y1Pos += lHeight;
#ifdef _OSX_
    ctx = [[NSGraphicsContext currentContext] graphicsPort];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        path = [NSBezierPath bezierPath];
         for (i = 0; i < 3; i++) {
            adjustY = (float)(int)(y1Pos+(i*lHeight)) + 0.5;
//            theRect = NSMakeRect(x1Pos, adjustY, x2Pos-x1Pos, ANTIALIAS_WIDTH);
//            NSFrameRectWithWidth(theRect, ANTIALIAS_WIDTH);
            [path moveToPoint:NSMakePoint(x1Pos, adjustY)];
            [path lineToPoint:NSMakePoint(x2Pos, adjustY)];
        }
	[path setLineWidth:ANTIALIAS_WIDTH];
	[path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        path = [NSBezierPath bezierPath];
        for (i = 0; i < 3; i++) {
            [path moveToPoint:NSMakePoint(x1Pos, y1Pos + (i*lHeight))];
            [path lineToPoint:NSMakePoint(x2Pos, y1Pos + (i*lHeight))];
        }
        [path setLineWidth:width]; 
        [path stroke];
    }
#else
    PSsetlinewidth(width);
    for (i = 0; i < 3; i++) {
        PSmoveto(x1Pos, y1Pos + (i*lHeight));
        PSlineto(x2Pos, y1Pos + (i*lHeight));
    }
    PSstroke();
#endif
}
/*******************************************/
void PSFourStaff(float x1Pos, float y1Pos, float x2Pos, float pSize)
{
    float width = (pSize * [NSApp staffThickness]);
    int lHeight = (int)(pSize / 4);
    int i;
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
//    NSRect theRect;
#ifdef _OSX_
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        path = [NSBezierPath bezierPath];
        for (i = 0; i < 4; i++) {
            adjustY = (float)(int)(y1Pos+(i*lHeight)) + 0.5;
//            theRect = NSMakeRect(x1Pos, adjustY, x2Pos-x1Pos, ANTIALIAS_WIDTH);
//            NSFrameRectWithWidth(theRect, ANTIALIAS_WIDTH);
           [path moveToPoint:NSMakePoint(x1Pos, adjustY)];
           [path lineToPoint:NSMakePoint(x2Pos, adjustY)];
        }
        [path setLineWidth:ANTIALIAS_WIDTH];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        path = [NSBezierPath bezierPath];
        for (i = 0; i < 4; i++) {
            [path moveToPoint:NSMakePoint(x1Pos, y1Pos + (i*lHeight))];
            [path lineToPoint:NSMakePoint(x2Pos, y1Pos + (i*lHeight))];
        }
        [path setLineWidth:width]; 
        [path stroke];
    }
#else
    PSsetlinewidth(pSize * [NSApp staffThickness]);
    for (i = 0; i < 4; i++) {
        PSmoveto(x1Pos, y1Pos + (i*lHeight));
        PSlineto(x2Pos, y1Pos + (i*lHeight));
    }
    PSstroke();
#endif
}
/*******************************************/
void PSSixStaff(float x1Pos, float y1Pos, float x2Pos, float pSize)
{
    float width = (pSize * [NSApp staffThickness]);
    int lHeight = (int)(pSize / 4);
    int i;
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
//    NSRect theRect;
#ifdef _OSX_
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        path = [NSBezierPath bezierPath];
         for (i = 0; i < 6; i++) {
            adjustY = (float)(int)(y1Pos+(i*lHeight)) + 0.5;
//            theRect = NSMakeRect(x1Pos, adjustY, x2Pos-x1Pos, ANTIALIAS_WIDTH);
//            NSFrameRectWithWidth(theRect, ANTIALIAS_WIDTH);
            [path moveToPoint:NSMakePoint(x1Pos, adjustY)];
            [path lineToPoint:NSMakePoint(x2Pos, adjustY)];
        }
        [path setLineWidth:ANTIALIAS_WIDTH];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        path = [NSBezierPath bezierPath];
        for (i = 0; i < 6; i++) {
            [path moveToPoint:NSMakePoint(x1Pos, y1Pos + (i*lHeight))];
            [path lineToPoint:NSMakePoint(x2Pos, y1Pos + (i*lHeight))];
        }
        [path setLineWidth:width]; 
        [path stroke];
    }
#else
    PSsetlinewidth(pSize * [NSApp staffThickness]);
    for (i = 0; i < 6; i++) {
        PSmoveto(x1Pos, y1Pos + (i*lHeight));
        PSlineto(x2Pos, y1Pos + (i*lHeight));
    }
#endif
}
enum { BRACE_NO_SCALE, BRACE_SCALE };
/*******************************************/
void PSPianoBrace(float x1, float y1, float x2, float y2, float pSize)
{
	int type = [PREFS braceMethod];
    float yDif = (y2 - y1) / 2.0;	
    float cThick, cOffset, cOffset2, cOffset3, cOffset4;
    float x3,x4,y3,y4;
    float p2x2,p2y2,p2x3,p2y3,p2x4,p2y4;
    float p3x2,p3y2,p3x3,p3y3,p3x4,p3y4;
    float p4x2,p4y2,p4x3,p4y3,p4x4,p4y4;
	if (type == BRACE_NO_SCALE || (fAbs(yDif) > pSize * 1.5)) {
		cThick = pSize / 6.0;
		cOffset = (pSize / 3.5);
		cOffset2 = (pSize / 3.0);
		cOffset3 = (pSize / 3.2);
		cOffset4 = (pSize / 32.0);
	}
	else {
		cThick = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 12.0)) + (pSize / 12.0);
		cOffset = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 7.0)) + (pSize / 7.0);
		cOffset2 = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 6.0)) + (pSize / 6.0);
		cOffset3 = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 6.4)) + (pSize / 6.4);
		cOffset4 = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 64)) + (pSize / 64);
	}
    x1 = x1 - cOffset3;
    y1 = yDif + y1;
    x2 = x1 + cThick + cOffset2;
    y2 = y1 + yDif / 6.0;
    x3 = x1 - (cThick + cOffset);
    y3 = y1 +  yDif / 2.0;
    x4 = x1 + cThick + cOffset4;
    y4 = y1 + yDif;
    p2x2 = x4 - (cThick + cOffset);
    p2y2 = y4 + (yDif / -3.0);
    p2x3 = x4 + cThick + cOffset3;
    p2y3 = y4 - (yDif - (yDif / 6.0));
    p2x4 = x4 - (cThick + cOffset4);
    p2y4 = y4 - yDif;
    p3x2 = p2x4 + cThick + cOffset2;
    p3y2 = p2y4 + (yDif / -6.0);
    p3x3 = p2x4 - (cThick + cOffset);
    p3y3 = p2y4 + (yDif / -2.0);
    p3x4 = p2x4 + cThick + cOffset4;
    p3y4 = p2y4 - yDif;
    p4x2 = p3x4 - (cThick + cOffset);
    p4y2 = p3y4 + yDif / 3.0;
    p4x3 = p3x4 + cThick + cOffset3;
    p4y3 = p3y4 + yDif - (yDif / 6.0);
    p4x4 = p3x4 - (cThick + cOffset4);
    p4y4 = p3y4 + yDif;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x1,y1)];
    [path curveToPoint:NSMakePoint(x4,y4)
         controlPoint1:NSMakePoint(x2,y2)
         controlPoint2:NSMakePoint(x3,y3)];
    [path curveToPoint:NSMakePoint(p2x4,p2y4)
         controlPoint1:NSMakePoint(p2x2,p2y2)
         controlPoint2:NSMakePoint(p2x3,p2y3)];
    [path curveToPoint:NSMakePoint(p3x4,p3y4)
         controlPoint1:NSMakePoint(p3x2,p3y2)
         controlPoint2:NSMakePoint(p3x3,p3y3)];
    [path curveToPoint:NSMakePoint(p4x4,p4y4)
         controlPoint1:NSMakePoint(p4x2,p4y2)
         controlPoint2:NSMakePoint(p4x3,p4y3)];
    [path lineToPoint:NSMakePoint(x1,y1)];
    [path closePath];
    [path fill];
#else // _OSXSERVER_
    PSsetlinewidth(0.25);
    PSmoveto(x1, y1);
    PScurveto(x2, y2, x3, y3, x4, y4);
    PScurveto(x2, y2, x3, y3, x4, y4);
    PScurveto(x2, y2, x3, y3, x4, y4);
    PScurveto(x2, y2, x3, y3, x4, y4);
    PSlineto(x1,y1);
    PSclospath();
    PSfill();
#endif
}
/*******************************************/
void PSReversePianoBrace(float x1, float y1, float x2, float y2, float pSize)
{
	int type = [PREFS braceMethod];
    float yDif = (y2 - y1) / 2.0;	
    float cThick, cOffset, cOffset2, cOffset3, cOffset4;
    float x3,x4,y3,y4;
    float p2x2,p2y2,p2x3,p2y3,p2x4,p2y4;
    float p3x2,p3y2,p3x3,p3y3,p3x4,p3y4;
    float p4x2,p4y2,p4x3,p4y3,p4x4,p4y4;
	if (type == BRACE_NO_SCALE || (fAbs(yDif) > pSize * 1.5)) {
		cThick = pSize / 6.0;
		cOffset = (pSize / 3.5);
		cOffset2 = (pSize / 3.0);
		cOffset3 = (pSize / 3.2);
		cOffset4 = (pSize / 32.0);
	}
	else {
		cThick = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 12.0)) + (pSize / 12.0);
		cOffset = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 7.0)) + (pSize / 7.0);
		cOffset2 = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 6.0)) + (pSize / 6.0);
		cOffset3 = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 6.4)) + (pSize / 6.4);
		cOffset4 = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 64)) + (pSize / 64);
	}
    x1 = x1 + (cOffset3); // (pSize / 3.2);
    y1 = yDif + y1;
    x2 = x1 - (cThick + cOffset2);
    y2 = y1 + yDif / 6.0;
    x3 = x1 + (cThick + cOffset);
    y3 = y1 +  yDif / 2.0;
    x4 = x1 - (cThick + cOffset4);
    y4 = y1 + yDif;
    p2x2 = x4 + (cThick + cOffset);
    p2y2 = y4 + (yDif / -3.0);
    p2x3 = x4 - (cThick + cOffset3);
    p2y3 = y4 - (yDif - (yDif / 6.0));
    p2x4 = x4 + (cThick + cOffset4);
    p2y4 = y4 - yDif;
    p3x2 = p2x4 - (cThick + cOffset2);
    p3y2 = p2y4 + (yDif / -6.0);
    p3x3 = p2x4 + (cThick + cOffset);
    p3y3 = p2y4 + (yDif / -2.0);
    p3x4 = p2x4 - (cThick + cOffset4);
    p3y4 = p2y4 - yDif;
    p4x2 = p3x4 + (cThick + cOffset);
    p4y2 = p3y4 + yDif / 3.0;
    p4x3 = p3x4 - (cThick + cOffset3);
    p4y3 = p3y4 + yDif - (yDif / 6.0);
    p4x4 = p3x4 + (cThick + cOffset4);
    p4y4 = p3y4 + yDif;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x1,y1)];
    [path curveToPoint:NSMakePoint(x4,y4)
         controlPoint1:NSMakePoint(x2,y2)
         controlPoint2:NSMakePoint(x3,y3)];
    [path curveToPoint:NSMakePoint(p2x4,p2y4)
         controlPoint1:NSMakePoint(p2x2,p2y2)
         controlPoint2:NSMakePoint(p2x3,p2y3)];
    [path curveToPoint:NSMakePoint(p3x4,p3y4)
         controlPoint1:NSMakePoint(p3x2,p3y2)
         controlPoint2:NSMakePoint(p3x3,p3y3)];
    [path curveToPoint:NSMakePoint(p4x4,p4y4)
         controlPoint1:NSMakePoint(p4x2,p4y2)
         controlPoint2:NSMakePoint(p4x3,p4y3)];
    [path lineToPoint:NSMakePoint(x1,y1)];
    [path closePath];
    [path fill];
#else // _OSXSERVER_
    PSsetlinewidth(0.25);
    PSmoveto(x1, y1);
    PScurveto(x2, y2, x3, y3, x4, y4);
    PScurveto(x2, y2, x3, y3, x4, y4);
    PScurveto(x2, y2, x3, y3, x4, y4);
    PScurveto(x2, y2, x3, y3, x4, y4);
    PSlineto(x1,y1);
    PSclospath();
    PSfill();
#endif
}
/*******************************************/
void PSDottedBarline(float x1, float y1, float x2, float y2, float pSize)
{
    float line = pSize / 6.0;
    float space = pSize / 12.0;
    float both = pSize / 4.0;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1,y1)];
    if (y1 < y2) {
        while (y1 < y2){
            [path relativeLineToPoint:NSMakePoint(0.0, line)];
            [path relativeMoveToPoint:NSMakePoint(0.0, space)];
            y1 += both;
        }
    }
    else {
        while (y1 > y2){
            [path relativeLineToPoint:NSMakePoint(0.0, -line)];
            [path relativeMoveToPoint:NSMakePoint(0.0, -space)];
            y1 -= both;
        }
    }
    [path setLineWidth:pSize/ 48.0];
    [path stroke];
#else
    PSmoveto(x1, y1);
    if (y1 < y2) {
        while (y1 < y2) {
            PSrlineto(0.0,line);
            PSrmoveto(0.0,space);
            y1 += both;
        }
    }
    else {
        while (y1 > y2) {
            PSrlineto(0.0,-line);
            PSrmoveto(0.0,-space);
            y1 -= both;
        }
    }
    PSsetlinewidth(pSize / 48.0);
    PSstroke();
#endif
}
/*******************************************/
void PSDrawBeam (float x1, float y1, float x2, float y2, float height)
{
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x1, y1+ height / 2.0)];
    [path relativeLineToPoint:NSMakePoint(x2-x1, y2-y1)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path relativeLineToPoint:NSMakePoint(x1-x2, y1-y2)];
    [path relativeLineToPoint:NSMakePoint(0.0, -height)];
    [path closePath];
    [path fill];
#else
    PSnewpath();
    PSsetlinewidth(.25);
    PSmoveto(x1,y1+height/2.0);
    PSrlineto(x2-x1, y2-y1);
    PSrlineto(0.0, height);
    PSrlineto(x1-x2, y1-y2);
    PSrlineto(0.0, -height);
    PSclosepath();
    PSfill();
#endif
}
/*******************************************/
#define TIE_MIN_RATIO 6
#define TIE_CURVE_RATIO 4
void PSDrawTie (float x1Pos, float y1Pos, float x3Pos, float y3Pos, float pSize, float dir, float addH, float th, BOOL fixedHeight)
{
    float x2a, x2b, y2a, h1, h2, height, mid;
	if ((x3Pos - x1Pos) < MIN_TIE) {
		mid = (x3Pos + x1Pos) / 2;
		x1Pos = mid - 2.0;
		x3Pos = mid + 2.0;
	}
	//    if ((x3Pos - x1Pos) >= MIN_TIE) {
	if (fixedHeight) height = pSize / 2.75;
	else {
		height  = (x3Pos - x1Pos) / 5;
		if (height > pSize / 2.25) height = pSize / 2.25;
		else if (height < pSize / TIE_MIN_RATIO) height = pSize / TIE_MIN_RATIO;
	}
	x2a = ((x3Pos - x1Pos) / TIE_CURVE_RATIO) + x1Pos;
	x2b = x3Pos - ((x3Pos - x1Pos) / TIE_CURVE_RATIO);
	y2a = ((height + addH) * dir) + y1Pos;
	h1 = khAbs(y2a - y1Pos);
	h2 = khAbs(y2a - y3Pos);
	if (x2a - x1Pos > h1) x2a = x1Pos + h1;
	if (x3Pos - x2b > h1) x2b = x3Pos - h1;
#ifdef _OSX_
	path = [NSBezierPath bezierPath];
	[path setLineWidth:0.25];
	[path moveToPoint:NSMakePoint(x1Pos, y1Pos)];
	[path curveToPoint:NSMakePoint(x3Pos, y3Pos)
		 controlPoint1:NSMakePoint(x2a, y2a)
		 controlPoint2:NSMakePoint(x2b, y2a)];
	y2a = (y2a < y1Pos ? y2a + th : y2a - th);
	[path curveToPoint:NSMakePoint(x1Pos, y1Pos)
		 controlPoint1:NSMakePoint(x2b, y2a)
		 controlPoint2:NSMakePoint(x2a, y2a)];
	[path closePath];
	[path fill];
#else
	PSsetlinewidth(0.25);
	PSnewpath();
	PSmoveto(x1Pos, y1Pos);
	PScurveto(x2a, y2a, x2b, y2a, x3Pos, y3Pos);
	y2a = (y2a < y1Pos ? y2a + th : y2a - th);
	PScurveto(x2b, y2a, x2a, y2a, x1Pos, y1Pos);
	PSclosepath();
	PSfill();
#endif
}
/*******************************************/
void PSDrawTieClipped (float x1Pos, float y1Pos, float x3Pos, float y3Pos, float pSize, float dir, float addH, float th, BOOL fixedHeight, NSRect clipRect)
{
    float x2a, x2b, y2a, h1, h2, height, mid;
	[NSGraphicsContext saveGraphicsState];
	float bx1 = x1Pos - 40.0;
	float by1 = y1Pos - 40.0;
	float bx2 = x3Pos + 40.0;
	float by2 = y3Pos + 40.0;
	NSRect rect1 = NSMakeRect(bx1, by1, NSMinX(clipRect) - bx1, by2 - by1);
	NSRect rect2 = NSMakeRect(NSMaxX(clipRect), by1, bx2 - NSMaxX(clipRect), by2 - by1);
	NSRect rect3 = NSMakeRect(bx1, by1, bx2 - bx1, NSMinY(clipRect) - by1);
	NSRect rect4 = NSMakeRect(bx1, NSMaxY(clipRect), bx2 - bx1, by2 - NSMaxY(clipRect));
	
	NSBezierPath *p1 = [NSBezierPath bezierPathWithRect:rect1];
	[p1 appendBezierPathWithRect:rect2];
	[p1 appendBezierPathWithRect:rect3];
	[p1 appendBezierPathWithRect:rect4];
	[p1 addClip];
    
	if ((x3Pos - x1Pos) < MIN_TIE) {
		mid = (x3Pos + x1Pos) / 2;
		x1Pos = mid - 2.0;
		x3Pos = mid + 2.0;
	}
	//    if ((x3Pos - x1Pos) >= MIN_TIE) {
	if (fixedHeight) height = pSize / 2.75;
	else {
		height  = (x3Pos - x1Pos) / 5;
		if (height > pSize / 2.25) height = pSize / 2.25;
		else if (height < pSize / TIE_MIN_RATIO) height = pSize / TIE_MIN_RATIO;
	}
	x2a = ((x3Pos - x1Pos) / TIE_CURVE_RATIO) + x1Pos;
	x2b = x3Pos - ((x3Pos - x1Pos) / TIE_CURVE_RATIO);
	y2a = ((height + addH) * dir) + y1Pos;
	h1 = khAbs(y2a - y1Pos);
	h2 = khAbs(y2a - y3Pos);
	if (x2a - x1Pos > h1) x2a = x1Pos + h1;
	if (x3Pos - x2b > h1) x2b = x3Pos - h1;
#ifdef _OSX_
	path = [NSBezierPath bezierPath];
	[path setLineWidth:0.25];
	[path moveToPoint:NSMakePoint(x1Pos, y1Pos)];
	[path curveToPoint:NSMakePoint(x3Pos, y3Pos)
		 controlPoint1:NSMakePoint(x2a, y2a)
		 controlPoint2:NSMakePoint(x2b, y2a)];
	y2a = (y2a < y1Pos ? y2a + th : y2a - th);
	[path curveToPoint:NSMakePoint(x1Pos, y1Pos)
		 controlPoint1:NSMakePoint(x2b, y2a)
		 controlPoint2:NSMakePoint(x2a, y2a)];
	[path closePath];
	[path fill];
	[NSGraphicsContext restoreGraphicsState];
    
#else
	PSsetlinewidth(0.25);
	PSnewpath();
	PSmoveto(x1Pos, y1Pos);
	PScurveto(x2a, y2a, x2b, y2a, x3Pos, y3Pos);
	y2a = (y2a < y1Pos ? y2a + th : y2a - th);
	PScurveto(x2b, y2a, x2a, y2a, x1Pos, y1Pos);
	PSclosepath();
	PSfill();
#endif
}

/*******************************************/
void PSDrawDottedTie (float x1Pos, float y1Pos, float x3Pos, float y3Pos, float pSize, float dir, float addH, float th, BOOL fixedHeight)
{
    float x2a, x2b, y2a, height, mid;
	
	if ((x3Pos - x1Pos) < MIN_TIE) {
		mid = (x3Pos + x1Pos) / 2;
		x1Pos = mid - 1.0;
		x3Pos = mid + 1.0;
	}
	if (fixedHeight) height = pSize / 2.0;
	else {
		height  = (x3Pos - x1Pos) / 5;
		if (height > pSize / 2.25) height = pSize / 2.25;
		else if (height < pSize / TIE_MIN_RATIO) height = pSize / TIE_MIN_RATIO;
	}
	x2a = ((x3Pos - x1Pos) / TIE_CURVE_RATIO) + x1Pos;
	x2b = x3Pos - ((x3Pos - x1Pos) / TIE_CURVE_RATIO);
	y2a = ((height + addH) * dir) + y1Pos;
#ifdef _OSX_
	PSSetDotted(pSize);
	path = [NSBezierPath bezierPath];
	[path setLineWidth:(pSize / 24.0)];
	[path moveToPoint:NSMakePoint(x1Pos, y1Pos)];
	[path curveToPoint:NSMakePoint(x3Pos, y3Pos)
		 controlPoint1:NSMakePoint(x2a, y2a)
		 controlPoint2:NSMakePoint(x2b, y2a)];
	[path stroke];
	PSSetSolid(pSize);
	//	CGContextRestoreGState(cg);
#else
	PSSetDotted(pSize);
	PSsetlinewidth(pSize / 24.0);
	PSmoveto(x1Pos, y1Pos);
	PScurveto(x2a, y2a, x2b, y2a, x3Pos, y3Pos);
	PSstroke();
#endif
}
/*******************************************/
void PSDrawDottedTieClipped (float x1Pos, float y1Pos, float x3Pos, float y3Pos, float pSize, float dir, float addH, float th, BOOL fixedHeight, NSRect clipRect)
{
    float x2a, x2b, y2a, height, mid;
	float bx1 = x1Pos - 40.0;
	float by1 = y1Pos - 40.0;
	float bx2 = x3Pos + 40.0;
	float by2 = y3Pos + 40.0;
	NSRect rect1 = NSMakeRect(bx1, by1, NSMinX(clipRect) - bx1, by2 - by1);
	NSRect rect2 = NSMakeRect(NSMaxX(clipRect), by1, bx2 - NSMaxX(clipRect), by2 - by1);
	NSRect rect3 = NSMakeRect(bx1, by1, bx2 - bx1, NSMinY(clipRect) - by1);
	NSRect rect4 = NSMakeRect(bx1, NSMaxY(clipRect), bx2 - bx1, by2 - NSMaxY(clipRect));
	
	[NSGraphicsContext saveGraphicsState];
	NSBezierPath *p1 = [NSBezierPath bezierPathWithRect:rect1];
	[p1 appendBezierPathWithRect:rect2];
	[p1 appendBezierPathWithRect:rect3];
	[p1 appendBezierPathWithRect:rect4];
	[p1 addClip];
	if ((x3Pos - x1Pos) < MIN_TIE) {
		mid = (x3Pos + x1Pos) / 2;
		x1Pos = mid - 1.0;
		x3Pos = mid + 1.0;
	}
	if (fixedHeight) height = pSize / 2.0;
	else {
		height  = (x3Pos - x1Pos) / 5;
		if (height > pSize / 2.25) height = pSize / 2.25;
		else if (height < pSize / TIE_MIN_RATIO) height = pSize / TIE_MIN_RATIO;
	}
	x2a = ((x3Pos - x1Pos) / TIE_CURVE_RATIO) + x1Pos;
	x2b = x3Pos - ((x3Pos - x1Pos) / TIE_CURVE_RATIO);
	y2a = ((height + addH) * dir) + y1Pos;
#ifdef _OSX_
	path = [NSBezierPath bezierPath];
	[path setLineWidth:(pSize / 24.0)];
	[path moveToPoint:NSMakePoint(x1Pos, y1Pos)];
	[path curveToPoint:NSMakePoint(x3Pos, y3Pos)
		 controlPoint1:NSMakePoint(x2a, y2a)
		 controlPoint2:NSMakePoint(x2b, y2a)];
	PSSetDotted(pSize);
	[path stroke];
	PSSetSolid(pSize);
	[NSGraphicsContext restoreGraphicsState];
    
#else
	PSSetDotted(pSize);
	PSsetlinewidth(pSize / 24.0);
	PSmoveto(x1Pos, y1Pos);
	PScurveto(x2a, y2a, x2b, y2a, x3Pos, y3Pos);
	PSstroke();
#endif
}
/*******************************************/
void PSSlur5(float x1,float y1,float x2,float y2,float x3,float y3,float x4,float y4,
			 float x5,float y5,float pointSize, float thick)
{
    float delx1, delx2, ratio, addY2, addX, addY, maxD, mid;
	if (x3 - x1 < MIN_SLUR_SIZE) {
		mid = (x3 + x1) / 2;
		x1 = mid - 1.5;
		x3 = mid + 1.5;
	}
	maxD = thick * 1.25;
	ratio = (y3 - y1) / (x3 - x1);
	addY2 = (y2 - y1) / 3;
	addX = (x3 - x1) / 5;
	addY = addX * ratio;
	delx1 = ((y3 - y1) * thick) / (x3 - x1);
	delx2 = ((y3 - y1) * thick) / (x3 - x1);
	if (delx1 > maxD) delx1 = maxD;
	if (delx2 > maxD) delx2 = maxD;
	if (delx1 < -maxD) delx1 = -maxD;
	if (delx2 < -maxD) delx2 = -maxD;
#ifdef _OSX_
	path = [NSBezierPath bezierPath];
	[path setLineWidth:0.25];
	[path moveToPoint:NSMakePoint(x1, y1)];
	[path curveToPoint:NSMakePoint(x3, y3)
		 controlPoint1:NSMakePoint(x4, y4)
		 controlPoint2:NSMakePoint(x5, y5)];
	y4 = (y4 < y1 ? y4 + thick : y4 - thick);
	y5 = (y5 < y3 ? y5 + thick : y5 - thick);
	x4 = x4 + delx1;
	x5 = x5 + delx2;
	[path curveToPoint:NSMakePoint(x1, y1)
		 controlPoint1:NSMakePoint(x5, y5)
		 controlPoint2:NSMakePoint(x4, y4)];
	[path closePath];
	[path fill];
#else // _OSXSERVER_
	PSsetlinewidth(0.25);
	PSnewpath();
	PSmoveto(x1, y1);
	PScurveto(x4, y4, x5, y5, x3, y3);
	y2a = (y4 < y1 ? y4 + thick : y4 - thick);
	y2b = (y5 < y3 ? y5 + thick : y5 - thick);
	x4 = x4 + delx1;
	x5 = x5 + delx2;
	PScurveto (x5 , y5, x4, y4, x1, y1);
	PSclosepath();
	PSfill();
#endif
}
/*********************************/
void PSSlur(float x1,float y1, float x2, float y2, float x3, float y3, float pSize, float thick)
{
    float delx1, delx2, ratio, addY2, addX, addY, x2a, y2a, x2b, y2b;
    float maxD, h1, h2, mid;
	if (x3 - x1 < MIN_SLUR_SIZE) {
		mid = (x3 + x1) / 2;
		x1 = mid - 1.5;
		x3 = mid + 1.5;
	}
	maxD = thick * 1.25;
	ratio = (y3 - y1) / (x3 - x1);
	addY2 = (y2 - y1) / 3;
	addX = (x3 - x1) / 5;
	addY = addX * ratio;
	x2a = x2 - addX;
	y2a = y2 - addY + addY2;
	x2b = x2 + addX;
	y2b = y2 - addY + addY2;
	h1 = khAbs(y2a - y1);
	h2 = khAbs(y2b - y3);
	if (x2a - x1 > h1) x2a = x1 + h1;
	if (x3 - x2b > h2) x2b = x3 - h2;
	delx1 = ((y3 - y1) * thick) / (x3 - x1);
	delx2 = ((y3 - y1) * thick) / (x3 - x1);
	if (delx1 > maxD) delx1 = maxD;
	if (delx2 > maxD) delx2 = maxD;
	if (delx1 < -maxD) delx1 = -maxD;
	if (delx2 < -maxD) delx2 = -maxD;
#ifdef _OSX_
	path = [NSBezierPath bezierPath];
	[path setLineWidth:0.25];
	[path moveToPoint:NSMakePoint(x1, y1)];
	[path curveToPoint:NSMakePoint(x3, y3)
			controlPoint1:NSMakePoint(x2a, y2a)
			controlPoint2:NSMakePoint(x2b, y2b)];
	y2a = (y2a < y1 ? y2a + thick : y2a - thick);
	y2b = (y2b < y3 ? y2b + thick : y2b - thick);
	x2a = x2a + delx1;
	x2b = x2b + delx2;
	[path curveToPoint:NSMakePoint(x1, y1)
			controlPoint1:NSMakePoint(x2b, y2b)
			controlPoint2:NSMakePoint(x2a, y2a)];
	[path closePath];
	[path fill];
#else // _OSXSERVER_
	PSsetlinewidth(0.25);
	PSnewpath();
	PSmoveto(x1, y1);
	PScurveto(x2a, y2a, x2b, y2b, x3, y3);
	y2a = (y2a < y1 ? y2a + thick : y2a - thick);
	y2b = (y2b < y3 ? y2b + thick : y2b - thick);
	x2a = x2a + delx1;
	x2b = x2b + delx2;
	PScurveto (x2b , y2b, x2a, y2a, x1, y1);
	PSclosepath();
	PSfill();
#endif
}
/*******************************************/
void PSCurve(float x1, float y1, float x2, float y2, float x3, float y3, float width)
{
    float ratio, addY2, addX, addY, x2a, y2a, x2b, y2b;
    ratio = (y3 - y1) / (x3 - x1);
    addY2 = (y2 - y1) / 3;
    addX = (x3 - x1) / 5;
    addY = addX * ratio;
    x2a = x2 - addX;
    y2a = y2 - addY + addY2;
    x2b = x2 + addX;
    y2b = y2 - addY + addY2;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path curveToPoint:NSMakePoint(x3, y3)
         controlPoint1:NSMakePoint(x2a, y2a)
         controlPoint2:NSMakePoint(x2b, y2b)];
    [path setLineWidth:width];
    [path stroke];
}
/*******************************************/
void PSCurveArrow(float x1, float y1, float x2, float y2, float x3, float y3, float width, float pSize)
{
    float ratio, addY2, addX, addY, x2a, y2a, x2b, y2b;
    ratio = (y3 - y1) / (x3 - x1);
    addY2 = (y2 - y1) / 3;
    addX = (x3 - x1) / 5;
    addY = addX * ratio;
    x2a = x2 - addX;
    y2a = y2 - addY + addY2;
    x2b = x2 + addX;
    y2b = y2 - addY + addY2;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path curveToPoint:NSMakePoint(x3, y3)
         controlPoint1:NSMakePoint(x2a, y2a)
         controlPoint2:NSMakePoint(x2b, y2b)];
    [path setLineWidth:width];
    [path stroke];
	if (x2 == x3 && y2 == y3) arrowhead(pSize/14.0, x1, y1, x2, y2);
	else arrowhead(pSize/14.0, x2b, y2b, x3, y3);
}
/*******************************************/
void PSCurve5(float x1, float y1, float x2, float y2, float x3, float y3, float x4, float y4, float x5, float y5, float width)
{
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path curveToPoint:NSMakePoint(x3, y3)
         controlPoint1:NSMakePoint(x4, y4)
         controlPoint2:NSMakePoint(x5, y5)];
    [path setLineWidth:width];
    [path stroke];
}
/*******************************************/
void PSCurve5Arrow(float x1, float y1, float x2, float y2, float x3, float y3, float x4, float y4, float x5, float y5, float width, float pSize)
{
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path curveToPoint:NSMakePoint(x3, y3)
         controlPoint1:NSMakePoint(x4, y4)
         controlPoint2:NSMakePoint(x5, y5)];
    [path setLineWidth:width];
    [path stroke];
	if (x2 == x3 && y2 == y3) arrowhead(pSize/14.0, x1, y1, x2, y2);
	else arrowhead(pSize/14.0, x5, y5, x3, y3);
}
/*******************************************/
void PSDrawNum(float x1, float y1, int num, float pSize, int font)
{
    size_t len;
    CGGlyph buffer[6] = {0,0,0,0,0,0};
    float x1Pos = x1 - (pSize *.25);
    float y1Pos = y1;
    [NSApp setMusicFont:pSize];
    if (num > 0) {
        if (num > 999) {
            len = 4; 
			buffer[0] = tSArray[(int)(num / 1000)];
			num = num - ((num / 1000) * 1000);
			buffer[1] = tSArray[(int)(num / 100)];
			num = num - ((num / 100) * 100);
            buffer[2] = tSArray[(int)(num / 10)];
            buffer[3] =  tSArray[(int)(num % 10)];
        }           
        else if (num > 99) {
            len = 3; 
			buffer[0] = tSArray[(int)(num / 100)];
			num = num - ((num / 100) * 100);
            buffer[1] = tSArray[(int)(num  / 10)];
            buffer[2] =  tSArray[(int)(num % 10)];
        }           
		
        else if (num > 9) {
            len = 2; 
            buffer[0] = tSArray[(int)(num / 10)];
            buffer[1] =  tSArray[(int)(num % 10)];
        }           
        else {
			len = 1;
			buffer[0] = tSArray[num];
			buffer[1] = 0;
        }
        placeMusicCharAt(buffer, len, x1Pos, y1Pos, pSize);
    }
	
}
	
/*******************************************/
void PSDrawTS(float x1, float y1, int num, int type, float pSize, int font)
{
    size_t len;
    CGGlyph buffer[4] = {0,0,0,0};
    float x1Pos;
    float y1Pos = y1 + (pSize / 4.0);
    float y2Pos = y1 - (pSize / 4.0);
    [NSApp setMusicFont:pSize];
    if (num > 0) {
        if (num > 9) {
            x1Pos = x1 - (pSize / 4.0); 
            len = 2; 
            buffer[0] = tSArray[(int)(num / 10)];
            buffer[1] =  tSArray[(int)(num % 10)];
        }           
        else {
                x1Pos = x1 - (pSize / 8.0);
                len = 1;
                buffer[0] = tSArray[num];
                buffer[1] = 0;
        }
        placeMusicCharAt(buffer, len, x1Pos, y1Pos, pSize);
    }
    if (type > 0) {
        if (type > 9) {
            x1Pos = x1 - (pSize / 4.0);
            len = 2; 
            buffer[0] = tSArray[(int)(type / 10)];
            buffer[1] =  tSArray[(int)(type % 10)];
        }
        else {
            x1Pos = x1 - (pSize / 8.0);
            len = 1;
            buffer[0] = tSArray[type];
            buffer[1] = 0;
        }
        placeMusicCharAt(buffer, len, x1Pos, y2Pos, pSize);
    }
}
/*******************************************/
void PSDrawTuplet(float x1, float y1, float pSize, int tValue)
{
    int wFont = [NSApp musicFont];
    if (wFont == ENGRAVER_FONT)
        [[NSFont fontWithName:@"Petrucci" size:pSize] set];
    else if (wFont == OPUS_FONT) 
        [[NSFont fontWithName:@"OpusText" size:pSize/2.2] set];
    else if (wFont == INKPEN_FONT) 
        [[NSFont fontWithName:@"Inkpen2Text" size:pSize/2.0] set];
    else [NSApp setMusicFont:pSize];
    if (tValue < 10 ) {
        PSshowTupletAt(tValue, x1 - (pSize / 8.0),y1 - (pSize / 6.0), pSize);
    }
    else {
        PSshowTupletAt(tValue, x1 - (pSize / 4.5), y1 - (pSize / 6.0), pSize);
    }
}
/*******************************************/
//static char tArray[10] = {235,161,224,163,162,91,167,182,183,227};
/*******************************************/
void PSshowTupletAt(int value, float xPos, float yPos, float pSize)
{
    CGGlyph localBuffer[3] = {0,0,0};
    size_t len = (value < 10 ? 1: 2);
    int font = [NSApp musicFont];
    if (value < 10) localBuffer[0] = tupletArray[value];
    else {
        localBuffer[0] = tupletArray[value / 10];
        localBuffer[1] = tupletArray[value % 10];
    }
    if (font == OPUS_FONT || font == INKPEN_FONT) placeOpusCharAt(localBuffer, len, xPos, yPos, pSize);
    else placeMusicCharAt(localBuffer, len, xPos, yPos, pSize);
}
/*******************************************/
void PSDrawRatio(float x1, float y1, float pSize, int tValue, int inTimeOf)
{
    float xPos;
    float yPos = y1 - (pSize / 6 );
    int wFont = [NSApp musicFont];
    if (tValue < 10) xPos = x1 - (pSize / 3);
    else xPos = x1 - (pSize / 2);
    if (wFont == ENGRAVER_FONT)
        [[NSFont fontWithName:@"Petrucci" size:pSize] set];       
    else if (wFont == OPUS_FONT) 
        [[NSFont fontWithName:@"OpusText" size:pSize/2.2] set];
    else if (wFont == INKPEN_FONT) 
        [[NSFont fontWithName:@"Inkpen2Text" size:pSize/2.0] set];
    else [NSApp setMusicFont:pSize];
    PSshowTupletAt(tValue, xPos, yPos, pSize);
    xPos = x1 - (pSize / 12.0);
    placeCharAt(":", xPos, yPos, [NSFont fontWithName:@"Times-Italic" size:pSize/2.0]);
    if (wFont == ENGRAVER_FONT)
        [[NSFont fontWithName:@"Petrucci" size:pSize] set];
    else if (wFont == OPUS_FONT) 
        [[NSFont fontWithName:@"OpusText" size:pSize/2.2] set];
    else if (wFont == INKPEN_FONT) 
        [[NSFont fontWithName:@"Inkpen2Text" size:pSize/2.0] set];
    else [NSApp setMusicFont:pSize];
    xPos = x1 + (pSize * .15);
    PSshowTupletAt(inTimeOf, xPos, yPos, pSize);
}
/*******************************************/
void PSDrawNoteTuplet(float x1, float y1, float pSize, int tValue, int inTimeOf, int note1, int note2)
{
    float xPos;
    float yPos = y1 - (pSize / 6 );
    int wFont = [NSApp musicFont];
    if (tValue < 10) xPos = x1 - (pSize *.45);
    else xPos = x1 - (pSize* .65);
    if (wFont == ENGRAVER_FONT)
        [[NSFont fontWithName:@"Petrucci" size:pSize] set];       
    else if (wFont == OPUS_FONT) 
        [[NSFont fontWithName:@"OpusText" size:pSize/2.2] set];
    else if (wFont == INKPEN_FONT) 
        [[NSFont fontWithName:@"Inkpen2Text" size:pSize/2.0] set];
    else [NSApp setMusicFont:pSize];
    PSshowTupletAt(tValue, xPos, yPos, pSize);
	xPos = x1 -  (pSize * .22);
	PSDrawSmallNote(xPos, yPos, pSize, note1);
	
    xPos = x1 - (pSize / 12.0);
    placeCharAt(":", xPos, yPos, [NSFont fontWithName:@"Times-Italic" size:pSize/2.0]);
    if (wFont == ENGRAVER_FONT)
        [[NSFont fontWithName:@"Petrucci" size:pSize] set];
    else if (wFont == OPUS_FONT) 
        [[NSFont fontWithName:@"OpusText" size:pSize/2.2] set];
    else if (wFont == INKPEN_FONT) 
        [[NSFont fontWithName:@"Inkpen2Text" size:pSize/2.0] set];
    else [NSApp setMusicFont:pSize];
    xPos = x1 + (pSize * .05);
    PSshowTupletAt(inTimeOf, xPos, yPos, pSize);
	if (inTimeOf < 10) xPos = x1 + (pSize * .3);
	else xPos = x1 = (pSize * .5);
	PSDrawSmallNote(xPos, yPos, pSize, note2);
}
/*******************************************/
void PSDrawSmallNote(float xPos, float yPos, float pSize, int noteType)
{
	CGGlyph test[2] = {84,0};
	setScriabin(pSize * .4);
	yPos += (pSize * .1);
	switch (noteType) {
		case WHOLENOTE: placeScriabinCharAt(CGWholeNote, 1, xPos, yPos, pSize); break;
		case HALFNOTE: placeScriabinCharAt(CGHalfNote, 1, xPos, yPos, pSize); break;
		case QUARTERNOTE: placeScriabinCharAt(CGQuarterNote, 1, xPos, yPos, pSize); break;
		case EIGHTHNOTE: placeScriabinCharAt(CGEighthNote, 1, xPos, yPos, pSize); break;
		case SIXTEENNOTE: placeScriabinCharAt(CGSixteenthNote, 1, xPos, yPos, pSize); break;
		case THIRTYNOTE: placeScriabinCharAt(test, 1, xPos, yPos, pSize); break;
		case SIXTYNOTE: placeScriabinCharAt(CGSixtyNote, 1, xPos, yPos, pSize); break;
		default: placeScriabinCharAt(CGEighthNote, 1, xPos, yPos, pSize); break;
	}
}
/*******************************************/
#define PSBRACK_END (pSize * .15)
#define PSTUPLET_LINE_WIDTH (pSize / 32.0)
/*******************************************/
void PSTupletBracket(float x1, float y1, float x2, float y2, float pSize, float nWidth, int dir)
{
    float centreX = x1 + ((x2 - x1) / 2);
    float centreY = y1 + ((y2 - y1) / 2);
    float ratio = (x2 - x1 != 0.0 ? (y2 - y1)/(x2 - x1) : 0.0);
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1 + (PSBRACK_END * (dir * -1)))];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(centreX-nWidth,centreY-(nWidth * ratio))];
    [path moveToPoint:NSMakePoint(centreX+nWidth,centreY+(nWidth * ratio))];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x2, y2 + (PSBRACK_END * (dir * -1)))];
	[path setLineWidth:PSTUPLET_LINE_WIDTH];
	[path stroke];    
#else
    PSmoveto(x1, y1 + (PSBRACK_END * (dir * -1)));
    PSlineto(x1, y1);
    PSlineto(centreX-nWidth,centreY-(nWidth * ratio));
    PSmoveto(centreX+nWidth,centreY+(nWidth * ratio));
    PSlineto(x2, y2);
    PSlineto(x2, y2 + (PSBRACK_END * (dir * -1)));
    PSsetlinewidth(PSTUPLET_LINE_WIDTH);
    PSstroke();
#endif
}
/*******************************************/
void drawLine(float x1, float y1, float x2, float y2)
{
#ifdef _OSX_
    [NSBezierPath strokeLineFromPoint:NSMakePoint(x1, y1) toPoint:NSMakePoint(x2,y2)];
#else
    PSmoveto(x1, y1);
    PSlineto(x2, y2);
    PSstroke();
#endif
}
/*******************************************/
void drawLineWithWidth(float x1, float y1, float x2, float y2, float width)
{
#ifdef _OSX_
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];

    if (width <= 1.0 && [NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0); 
        path = [NSBezierPath bezierPath];
        x1 = ((float)(int)x1) + 0.5;
        x2 = ((float)(int)x2) + 0.5;
        y1 = ((float)(int)y1) + 0.5;
        y2 = ((float)(int)y2) + 0.5;
        [path moveToPoint:NSMakePoint(x1, y1)];
        [path lineToPoint:NSMakePoint(x2, y2)];
        [path setLineWidth:ANTIALIAS_WIDTH];  
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);  // DISABLE FOR 10.1
    }
    else {  
        path = [NSBezierPath bezierPath];
        [path setLineWidth:width];  
        [path moveToPoint:NSMakePoint(x1, y1)];
        [path lineToPoint:NSMakePoint(x2, y2)];
        [path stroke];
    }
#else
    PSsetlinewidth(width);
    PSmoveto(x1, y1);
    PSlineto(x2, y2);
    PSstroke();
#endif
}
/*******************************************/
void drawThinLine(float x1, float y1, float x2, float y2)
{
#ifdef _OSX_
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    CGContextSetShouldAntialias(ctx, 0);  // DISABLE FOR 10.1
    y1 = ((float)(int)y1) + 0.5;
    y2 = ((float)(int)y2) + 0.5;
    x1 = ((float)(int)x1) + 0.5;
    x2 = ((float)(int)x2) + 0.5;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:ANTIALIAS_WIDTH];
    [path stroke];
    CGContextSetShouldAntialias(ctx, 1);  // DISABLE FOR 10.1
#else	// OSXSERVER
    PSsetlinewidth(0.25);
    PSmoveto(x1, y1);
    PSlineto(x2, y2);
    PSstroke();
#endif
}
/*******************************************/
void drawRLineWithWidth(float x1, float y1, float dx, float dy, float width)
{
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:width];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(dx, dy)];
    [path stroke];
#else
    PSsetlinewidth(width);
    PSmoveto(x1, y1);
    PSrlineto(dx, dy);
    PSstroke();
#endif
}
/*******************************************/
void drawDoubleRLineWithWidth(float x1, float y1, float dx, float dy, float dx1, float dy1, float width)
{
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:width];  
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(dx, dy)];
    [path relativeLineToPoint:NSMakePoint(dx1, dy1)];
    [path stroke];
#else
    PSsetlinewidth(width);
    PSmoveto(x1, y1);
    PSrlineto(dx, dy);
    PSrlineto(dx1, dy1);
    PSstroke();
#endif
}

/*******************************************/
void PSDownArrow (float midX, float midY, BOOL selected)
{
    midX += 0.5;
    midY  -= 7.0;
	if (selected) [[NSColor redColor] set];
    else [buttonColor set];
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(midX,midY)];
    [path relativeLineToPoint:NSMakePoint(-5.0, 10.0)];
    [path relativeLineToPoint:NSMakePoint(3.0, -3.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, 8.0)];
    [path relativeLineToPoint:NSMakePoint(4.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, -8.0)];
    [path relativeLineToPoint:NSMakePoint(3.0, 3.0)];
    [path relativeLineToPoint:NSMakePoint(-5.0, -10.0)];
    [path closePath];
    [path fill];
#else
    PSgsave();
    PSnewpath();
    PSmoveto(midX, midY);
    PSrlineto(-5.0, 10.0);
    PSrlineto(3.0, -3.0);
    PSrlineto(0.0, 8.0);
    PSrlineto(4.0, 0.0);
    PSrlineto(0.0, -8.0);
    PSrlineto(3.0, 3.0);
    PSrlineto(-5.0, -10.0);
    PSclosepath();
    PSfill();
    PSgrestore();
#endif
}
/************/
void PSLeftArrow (float midX, float midY, BOOL selected)
{
    midX -= 7.0;
	if (selected) [[NSColor redColor] set];
    else [buttonColor set];
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(midX,midY)];
    [path relativeLineToPoint:NSMakePoint(10.0, -5.0)];
    [path relativeLineToPoint:NSMakePoint(-3.0, 3.0)];
    [path relativeLineToPoint:NSMakePoint(8.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, 4.0)];
    [path relativeLineToPoint:NSMakePoint(-8.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(3.0, 3.0)];
    [path closePath];
    [path fill];
#else
    PSgsave();
    PSnewpath();
    PSmoveto(midX, midY);
    PSrlineto(10.0, -5.0);
    PSrlineto(-3.0, 3.0);
    PSrlineto(8.0, 0.0);
    PSrlineto(0.0, 4.0);
    PSrlineto(-8.0, 0.0);
    PSrlineto(3.0, 3.0);
    PSclosepath();
    PSfill();
    PSgrestore();
#endif
}
/************/
void PSRightArrow (float midX, float midY, BOOL selected)
{
    midX += 7.0;
	if (selected) [[NSColor redColor] set];
    else [buttonColor set];
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(midX,midY)];
    [path relativeLineToPoint:NSMakePoint(-10.0, -5.0)];
    [path relativeLineToPoint:NSMakePoint(3.0, 3.0)];
    [path relativeLineToPoint:NSMakePoint(-8.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, 4.0)];
    [path relativeLineToPoint:NSMakePoint(8.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(-3.0, 3.0)];
    [path closePath];
    [path fill];
#else
    PSgsave();
    PSnewpath();
    PSmoveto(midX, midY);
    PSrlineto(-10.0, -5.0);
    PSrlineto(3.0, 3.0);
    PSrlineto(-8.0, 0.0);
    PSrlineto(0.0, 4.0);
    PSrlineto(8.0, 0.0);
    PSrlineto(-3.0, 3.0);
    PSclosepath();
    PSfill();
    PSgrestore();
#endif
}
/************/
/************/
void PSBackArrow(float midX, float midY, float pSize)
{
    float pDiv = pSize / 20.0;
    midX -= (5.0 * pDiv);
// [[NSColor blackColor] set];
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(midX,midY)];
    [path relativeLineToPoint:NSMakePoint(10.0 * pDiv, -5.0 * pDiv)];
    [path relativeLineToPoint:NSMakePoint(-3.0 * pDiv, 3.0 * pDiv)];
    [path relativeLineToPoint:NSMakePoint(5.0 * pDiv, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, 4.0 * pDiv)];
    [path relativeLineToPoint:NSMakePoint(-5.0 * pDiv, 0.0)];
    [path relativeLineToPoint:NSMakePoint(3.0 * pDiv, 3.0 * pDiv)];
    [path closePath];
    [path stroke];
#else
    PSgsave();
    PSnewpath();
    PSmoveto(midX, midY);
    PSrlineto(10.0 * pDiv, -5.0 * pDiv);
    PSrlineto(-3.0 * pDiv, 3.0 * pDiv);
    PSrlineto(5.0 * pDiv, 0.0);
    PSrlineto(0.0, 4.0 * pDiv);
    PSrlineto(-5.0 * pDiv, 0.0);
    PSrlineto(3.0 * pDiv, 3.0 * pDiv);
    PSclosepath();
    PSfill();
    PSgrestore();
#endif
}

void PSspikeAbove (float x1, float y1, float pSize)
{
    float y = y1 - (pSize/6.5);
    float x = x1;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x,y)];
    [path lineToPoint:NSMakePoint(x + (pSize/16.0), y + (pSize/3.0))];
    [path lineToPoint:NSMakePoint(x, y + (pSize/3.0) - (pSize/16.0))];
    [path lineToPoint:NSMakePoint(x - (pSize/16.0), y + (pSize/3.0))];
    [path closePath];
    [path fill];
#else
    PSnewpath();
    PSmoveto(x, y);
    PSlineto(x + (pSize/16.0), y + (pSize/3.0));
    PSlineto(x, y + (pSize/3.0) - (pSize/16.0));
    PSlineto(x - (pSize/16.0), y + (pSize/3.0));
    PSlineto(x, y);
    PSclosepath();
    PSfill();
#endif
}
/*********************************/
void PSspikeBelow (float x1, float y1, float pSize)
{
    float y = y1+(pSize/6.5);
    float x = x1;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x,y)];
    [path lineToPoint:NSMakePoint(x + (pSize/16.0), y - (pSize/3.0))];
    [path lineToPoint:NSMakePoint(x, y - (pSize/3.0) + (pSize/16.0))];
    [path lineToPoint:NSMakePoint(x - (pSize/16), y - (pSize/3.0))];
    [path closePath];
    [path fill];
#else
    PSnewpath();
    PSmoveto(x, y);
    PSlineto(x + (pSize/16.0), y - (pSize/3.0));
    PSlineto(x, y - (pSize/3.0) + (pSize/16.0));
    PSlineto(x - (pSize/16), y - (pSize/3.0));
    PSmoveto(x, y);
    PSclosepath();
    PSfill();
#endif
}
/*********************************/
void PSFillOval(float x, float y, float w, float h)
{
    path = [NSBezierPath bezierPath];
    [path appendBezierPathWithOvalInRect:NSMakeRect(x,y,w,h)];
    [path closePath];
    [path fill];
}
/*********************************/
void PSFrameDashedRectWithWidth(NSRect theRect, float width)
{
	PSSetDotted(24.0);
	path = [NSBezierPath bezierPath];
    [path appendBezierPathWithRect:theRect];
    [path setLineWidth:width];
    [path closePath];
    [path stroke];
	PSSetSolid(24.0);	
}		
/*********************************/
void PSFrameDashedOvalWithWidth(float x, float y, float w, float h, float width)
{
	PSSetDotted(24.0);
	path = [NSBezierPath bezierPath];
    [path appendBezierPathWithOvalInRect:NSMakeRect(x,y,w,h)];
    [path setLineWidth:width];
    [path closePath];
    [path stroke];
	PSSetSolid(24.0);	
}
/*********************************/
void PSFrameOval(float x, float y, float w, float h, float width)
{
    path = [NSBezierPath bezierPath];
    [path appendBezierPathWithOvalInRect:NSMakeRect(x,y,w,h)];
    [path setLineWidth:width];
    [path closePath];
    [path stroke];
}
/*********************************/
void PSFrameRectWithWidth(NSRect rect, float width)
{
    path = [NSBezierPath bezierPath];
    [path appendBezierPathWithRect:rect];
    [path setLineWidth:width];
    [path closePath];
    [path stroke];
}
/*********************************/
void PSDrawBartokPizz(float x, float y, float pSize)
{
	float width = pSize / 3.0;
	float hWidth = width / 2.0;
	float lWidth = pSize / 24.0;
	PSFrameOval(x - hWidth, y - hWidth, width, width, lWidth);
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x, y)];
    [path lineToPoint:NSMakePoint(x, y + width)];
    [path setLineWidth:lWidth];
    [path stroke];
}
/*********************************/
void PSDrawDamp(float x, float y, float pSize)
{
	float lWidth = pSize / 24.0 * 1.5;
	float circleWidth = pSize / 2.5;
	float hWidth = circleWidth / 2.0;
	float lineOff = pSize / 3.0;
	PSFrameOval(x - hWidth, y - hWidth, circleWidth, circleWidth, lWidth);
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x, y - lineOff)];
    [path lineToPoint:NSMakePoint(x, y + lineOff)];
	[path moveToPoint:NSMakePoint(x - lineOff, y)];
    [path lineToPoint:NSMakePoint(x + lineOff, y)];
    [path setLineWidth:lWidth];
    [path stroke];
}
/*********************************/
void PSDrawDampAll(float x, float y, float pSize)
{
	float circleWidth = pSize / 1.5;
	float lWidth = pSize / 24.0 * 1.5;
	PSDrawDamp(x, y, pSize);
	PSFrameOval(x - (circleWidth * .5), y - (circleWidth * .5), circleWidth, circleWidth, lWidth);	
}
/*********************************/
void PSDrawNail(float x, float y, float pSize)
{
	float mult = pSize / 24.0;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x - (4.0 * mult), y - (2.0 * mult))];
	[path relativeCurveToPoint:NSMakePoint((8.0 * mult), 0.0)
		controlPoint1:NSMakePoint((1.0 * mult), (6.0 * mult))
		controlPoint2:NSMakePoint((7.0 * mult), (6.0 * mult))];
	 [path relativeCurveToPoint:NSMakePoint((-8.0 * mult), 0.0)
		controlPoint1:NSMakePoint((-1.0 * mult), (3.0 * mult))
		controlPoint2:NSMakePoint((-7.0 * mult), (3.0 * mult))];
	  [path closePath];
	  [path setLineWidth:mult];
	  [path stroke];
}
/*********************************/
void PSDrawNailPizz(float x, float y, float pSize)
{
	float width = pSize / 3.0;
	float hWidth = width / 2.0;
	float lWidth = pSize / 24.0;
	PSFrameOval(x - hWidth, y - hWidth, width, width, lWidth);
	PSFillOval(x - lWidth, y - lWidth, lWidth * 2.0, lWidth * 2.0);
}
/*********************************/
void PSDrawCrescNew(float x1,float y1, float x2, float y2, float midY, float pSize)
{
    float lThick = [PREFS crescLineThickness];
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x1,y1)];
    [path lineToPoint:NSMakePoint(x2, y2-((y2-midY) * 2.0))];
    [path setLineWidth:pSize / lThick];
    [path stroke];
}

/*********************************/
void PSDrawCresc(float x1,float y1,float x2,float y2, float pSize)
{
    float lThick = [PREFS crescLineThickness];
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x1,y1)];
    [path lineToPoint:NSMakePoint(x2, y1-(y2-y1))];
    [path setLineWidth:pSize / lThick];
    [path stroke];
}
/*********************************/
void PSDrawCrescNiente(float x1,float y1,float x2,float y2, float pSize)
{
    float lThick = [[CONTROLLER getPreferences] crescLineThickness];
	float ovalWidth = pSize / 6.0;
	float halfWidth = ovalWidth / 2.0;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x1,y1)];
    [path lineToPoint:NSMakePoint(x2, y1-(y2-y1))];
    [path setLineWidth:pSize / lThick];
    [path stroke];
	PSFrameOval(x1-halfWidth, y1-halfWidth, ovalWidth, ovalWidth, pSize/lThick);
}
/*********************************/
void PSDrawCrescNienteNew(float x1,float y1,float x2,float y2, float midY, float pSize)
{
    float lThick = [[CONTROLLER getPreferences] crescLineThickness];
	float ovalWidth = pSize / 6.0;
	float halfWidth = ovalWidth / 2.0;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x1,y1)];
	[path lineToPoint:NSMakePoint(x2, y2-((y2-midY) * 2.0))];
    [path setLineWidth:pSize / lThick];
    [path stroke];
	PSFrameOval(x1-halfWidth, y1-halfWidth, ovalWidth, ovalWidth, pSize/lThick);
}
/*********************************/
void PSDrawHalfCresc(float x1,float y1, float yMid, float x2, float y2, float pSize)
{
    float lThick = [[CONTROLLER getPreferences] crescLineThickness];
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path moveToPoint:NSMakePoint(x1, yMid - (y1-yMid))];
    [path lineToPoint:NSMakePoint(x2, yMid - (y2-yMid))];
    [path setLineWidth:pSize / lThick];
    [path stroke];
}
/*********************************/
void PSDrawHalfCrescNew(float x1, float y1, float y2, float x2, float y3, float y4, float pSize)
{
    float lThick = [[CONTROLLER getPreferences] crescLineThickness];
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path moveToPoint:NSMakePoint(x1, y3)];
    [path lineToPoint:NSMakePoint(x2, y4)];
    [path setLineWidth:pSize / lThick];
    [path stroke];
}
/*********************************/
static float getWidthForTrill(int whichFont, float pSize)
{
    float width = pSize*.35;
    if (whichFont == OPUS_FONT) width = pSize * .19;
	else if (whichFont == PETRUCCI_FONT || whichFont == ENGRAVER_FONT || whichFont == SONATA_FONT || whichFont == SONATASTD_FONT) width = pSize * .339;
    else if (whichFont == INKPEN_FONT) width = pSize * .39;
    else if (whichFont == MAESTRO_FONT || whichFont == MAESTROWIDE_FONT || whichFont == BROADWAY_FONT) width = pSize * .285;
    else if (whichFont == JAZZ_FONT || whichFont == SWING_FONT) width = pSize * .555;
	else if (whichFont == VIENNA_FONT) width = pSize * .21;
	return width;
}
/*********************************/
#define MAX_TRILL 1024
void PSTrill(float x1, float y1, float x2, float pSize, int font, int acc)
{
    size_t len = 0;
    CGGlyph localBuffer[MAX_TRILL+1];
    float origX1 = x1;
    [NSApp setMusicFont:pSize];
	switch (acc) {
		case TRILL_DS:
			[NSApp setMusicFont:pSize * .75];
			placeMusicCharAt(CGDSharp, 1, x1, y1 + (pSize * .35), pSize* .75); break;
		case TRILL_SH:
			[NSApp setMusicFont:pSize * .75];
			placeMusicCharAt(CGSharp, 1, x1, y1 + (pSize * .5), pSize* .75); break;
		case TRILL_NAT:
			[NSApp setMusicFont:pSize * .75];
			placeMusicCharAt(CGNatural, 1, x1, y1 + (pSize * .5), pSize* .75); break;
		case TRILL_FL:
			[NSApp setMusicFont:pSize * .75];
			placeMusicCharAt(CGFlat, 1, x1, y1 + (pSize * .35), pSize* .75); break;
		case TRILL_DFL:
			[NSApp setMusicFont:pSize * .75];
			placeMusicCharAt(CGDFlat, 1, x1, y1 + (pSize * .35), pSize* .75); break;
		default: break;	
	}
    [NSApp setMusicFont:pSize];
	float width = getWidthForTrill([NSApp musicFont], pSize);
    placeMusicCharAt(CGTrill, 1, x1 - (pSize/3.42), y1 - (pSize/6.0), pSize);
    if (x2 > x1) {
        while (x1 < x2 && len < MAX_TRILL) {
            localBuffer[len] = CGWiggle[0];
            x1 += width;
            len++;
        }
        localBuffer[len] = 0;
        placeMusicCharAt(localBuffer,len, origX1 + (pSize / 4.0), y1 - (pSize / 12.0), pSize);
    }
}
/*********************************/
void PSTrillEnd(float x1, float y1, float x2, float pSize, int font)
{
     size_t len = 0;
    CGGlyph localBuffer[MAX_TRILL+1];
    float origX1 = x1;
    [NSApp setMusicFont:pSize];
	float width = getWidthForTrill([NSApp musicFont], pSize);
    if (x2 > x1) {
        while (x1 < x2 && len < MAX_TRILL) {
            localBuffer[len] = CGWiggle[0];
            x1 += width;
            len++;
        }
        localBuffer[len] = 0;
        placeMusicCharAt(localBuffer,len, origX1, y1 - (pSize / 12.0), pSize);
    }
}
/*********************************/
void PSOctavaAbove(float x1, float y1, float x2, float pSize, int font)
{
    float min = pSize / 2;
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) {
        setScriabin(pSize);
        placeScriabinCharAt(CGOctA, 1, x1 + (pSize*-0.25), y1 + (pSize*-0.2), pSize);
       
    }
    else {
        [NSApp setMusicFont:pSize];
        placeMusicCharAt(CGOctA, 1, x1 + (pSize*-0.25), y1 + (pSize*-0.2), pSize);
    }
     if (x2 - x1 > min) {
        x1 += min;
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2 - 10.0);
        [path lineToPoint:NSMakePoint(x2, y1)];
        [path relativeLineToPoint:NSMakePoint(0, pSize/-4.0)];
        [path stroke];
    }
}
/*********************************/
void PSOctavaAboveStart(float x1, float y1, float x2, float pSize, int font)
{
    float min = pSize / 2;
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) {
		setScriabin(pSize);
        placeScriabinCharAt(CGOctA, 1, x1 + (pSize*-0.25), y1 + (pSize*-0.2), pSize);
   }
    else {
        [NSApp setMusicFont:pSize];
        placeMusicCharAt(CGOctA, 1, x1 + (pSize*-0.25), y1 + (pSize*-0.2), pSize);
    }
    if (x2 - x1 > min) {
        x1 += min;
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2);
        [path stroke];
    }
}
/*********************************/
void PSOctavaAboveEnd(float x1, float y1, float x2, float pSize)
{
    float min = pSize / 2;
    if (x2 - x1 > min) {
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2 - 10.0);
        [path lineToPoint:NSMakePoint(x2, y1)];
        [path relativeLineToPoint:NSMakePoint(0, pSize/-4.0)];
        [path stroke];
    }
}
/*********************************/
void PSOctavaMiddle(float x1, float y1, float x2, float pSize)
{
    float min = pSize / 2;
    if (x2 - x1 > min) {
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2);
        [path stroke];
    }
}

/*********************************/
void PSOctavaBelow(float x1, float y1, float x2, float pSize, int font)
{
    float min = pSize / 2;
     if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) 
		 setScriabin(pSize);
    else [NSApp setMusicFont:pSize];
    placeMusicCharAt(CGOctB, 1, x1 + (pSize*-0.25), y1 + (pSize*-0.2), pSize);
    if (x2 - x1 > min) {
        x1 += min;
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        while (x1 < x2 - 10.0) {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        }
        [path lineToPoint:NSMakePoint(x2, y1)];
        [path relativeLineToPoint:NSMakePoint(0, pSize/4.0)];
        [path stroke];
    }
}
/*********************************/
void PSOctavaBelowStart(float x1, float y1, float x2, float pSize, int font)
{
    float min = pSize / 2;
	if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) 
		setScriabin(pSize);
    else [NSApp setMusicFont:pSize];
    placeMusicCharAt(CGOctB, 1, x1 + (pSize*-0.25), y1 + (pSize*-0.2), pSize);
    if (x2 - x1 > min) {
        x1 += min;
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        while (x1 < x2) {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        }
        [path stroke];
    }
}
/*********************************/
void PSOctavaBelowEnd(float x1, float y1, float x2, float pSize)
{
    float min = pSize / 2;
    if (x2 - x1 > min) {
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        while (x1 < x2 - 10.0) {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        }
        [path lineToPoint:NSMakePoint(x2, y1)];
        [path relativeLineToPoint:NSMakePoint(0, pSize/4.0)];
        [path stroke];
    }
}
/*********************************/
void PSFifteenAbove(float x1, float y1, float x2, float pSize, int font)
{
    float min = pSize *.65;
	setScriabin(pSize);
    placeMusicCharAt(CGFifteen, 1, x1 + (pSize*-0.35), y1 + (pSize*-0.1), pSize);
    if (x2 - x1 > min) {
        x1 += min;
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2 - 10.0);
        [path lineToPoint:NSMakePoint(x2, y1)];
        [path relativeLineToPoint:NSMakePoint(0, pSize/-4.0)];
        [path stroke];
    }
}
/*********************************/
void PSFifteenAboveStart(float x1, float y1, float x2, float pSize, int font)
{
    float min = pSize *.65;
	setScriabin(pSize);
    placeMusicCharAt(CGFifteen, 1, x1 + (pSize*-0.35), y1 + (pSize*-0.1), pSize);
    if (x2 - x1 > min) {
        x1 += min;
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2);
		[path stroke];
    }
}
/*********************************/
void PSFifteenAboveEnd(float x1, float y1, float x2, float pSize)
{
    if (x2 > x1) {
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2 - 10.0);
        [path lineToPoint:NSMakePoint(x2, y1)];
        [path relativeLineToPoint:NSMakePoint(0, pSize/-4.0)];
		[path stroke];
    }
}

/*********************************/
void PSFifteenBelow(float x1, float y1, float x2, float pSize, int font)
{
    float min = pSize *.65;
	setScriabin(pSize);
    placeMusicCharAt(CGFifteen, 1, x1 + (pSize*-0.35), y1 + (pSize*-0.1), pSize);
    if (x2 - x1 > min) {
        x1 += min;
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        while (x1 < x2 - 10.0) {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        }
        [path lineToPoint:NSMakePoint(x2, y1)];
        [path relativeLineToPoint:NSMakePoint(0, pSize/4.0)];
        [path stroke];
    }
}
/*********************************/
void PSFifteenBelowStart(float x1, float y1, float x2, float pSize, int font)
{
    float min = pSize *.65;
	setScriabin(pSize);
    placeMusicCharAt(CGFifteen, 1, x1 + (pSize*-0.35), y1 + (pSize*-0.1), pSize);
    if (x2 - x1 > min) {
        x1 += min;
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2);
		[path stroke];
    }
}
/*********************************/
void PSFifteenBelowEnd(float x1, float y1, float x2, float pSize)
{
    if (x2 > x1) {
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2 - 10.0);
        [path lineToPoint:NSMakePoint(x2, y1)];
        [path relativeLineToPoint:NSMakePoint(0, pSize/4.0)];
		[path stroke];
    }
}
/*********************************/
void PSArpeggio (float x1, float y1, float y2, float pSize, int font)
{
    //    float width = pSize * -.13667;
    float height = pSize / 1.9;
    float yPos;
    int i, num;
    int wFont = [NSApp musicFont];
    if (wFont == VIENNA_FONT) height = pSize *.65;
    if (wFont == OPUS_FONT || wFont == INKPEN_FONT) {
		setScriabin(pSize);
        x1 += (pSize*-.05);
        if (y2 > y1) {
            yPos = y1 + (pSize*-.05);
            num = (int)(((y2-y1)/height) + 1);
            for (i = 0; i < num; i++) {
                placeScriabinCharAt(CGArp, 1, x1, yPos, pSize);
                yPos += height;
            }
        }
        else {
            yPos = y2 + (pSize*-.05);
            num = (int)(((y1-y2)/height) + 1);
            for (i = 0; i < num; i++) {
                placeScriabinCharAt(CGArp, 1, x1, yPos, pSize);
                yPos += height;
            }
        }
   }
    else {
        [NSApp setMusicFont:pSize];
        x1 += (pSize*-.05);
        if (y2 > y1) {
            yPos = y1 + (pSize*-.05);
            num = (int)(((y2-y1)/height) + 1);
            for (i = 0; i < num; i++) {
                placeMusicCharAt(CGArp, 1, x1, yPos, pSize);
                yPos += height;
            }
        }
        else {
            yPos = y2 + (pSize*-.05);
            num = (int)(((y1-y2)/height) + 1);
            for (i = 0; i < num; i++) {
                placeMusicCharAt(CGArp, 1, x1, yPos, pSize);
                yPos += height;
            }
        }
    }
}
/*********************************/
void PSSetDotted(float pSize)
{
    CGFloat fPat[2] = {pSize / 4.0, pSize / 6.0};
	int dash = [PREFS dashDash];
	int gap = [PREFS dashGap];
	fPat[0] = pSize * (dash / 24.0);
	fPat[1] = pSize * (gap / 24.0);
#ifdef _OSX_
    CGContextRef ctx = [[NSGraphicsContext currentContext] graphicsPort];
    CGContextSetLineDash(ctx, 1.0, fPat, 2);
#else
    int pat[2] = {pSize / 4.0, pSize / 6.0};
    PSsetdash(pat, 2, 0.0);
#endif
}
/*********************************/
void PSSetSolid(float pSize)
{
    CGFloat fPat[2] = {0.0, 0.0};
#ifdef _OSX_
    CGContextRef ctx = [[NSGraphicsContext currentContext] graphicsPort];
    CGContextSetLineDash(ctx, 1.0, fPat, 0);
#else
    PSsetdash([], 0, 0.0);
#endif
}

/*********************************/
void PSMeasureRest(float x1, float y1, float x2, float pSize, int num, int font)
{
#ifdef _OSX_
    NSBezierPath *path2;
#endif
    register int i;
    int nValue;
    float width, centreX;
    char string[4];
    CGGlyph buffer[6] = {0,0,0,0,0,0};
    sprintf((char *)string, "%d", num);
    for (i = 0; i < strlen(string); i++) {
        nValue = string[i] - '0';
        buffer[i] = (CGGlyph)(tSArray[nValue]);
   }     
    if (num >= 100) width = 1.15 * pSize;
    else if (num >= 10) width = .8 * pSize;
    else width = .55 * pSize;
    centreX = x1 + ((x2-x1)/2);
 #ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:(pSize / 24.0)];
    [path moveToPoint:NSMakePoint(x1, y1 - (pSize / 4.0))];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize / 2.0)];
    [path moveToPoint:NSMakePoint(x2, y1 - (pSize / 4.0))];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize / 2.0)];
    [path stroke];
    path2 = [NSBezierPath bezierPath];
    [path2 setLineWidth:(pSize / 4.0)];
    if (num == 0) {
        [path2 moveToPoint:NSMakePoint(x1, y1)];
        [path2 lineToPoint:NSMakePoint(x2, y1)];
        [path2 stroke];
    }
    else {
        [path2 moveToPoint:NSMakePoint(x1, y1)];
        [path2 lineToPoint:NSMakePoint(centreX - width/2.0, y1)];
        [path2 moveToPoint:NSMakePoint(centreX + width/2.0, y1)];
        [path2 lineToPoint:NSMakePoint(x2, y1)];
        [path2 stroke];
        [NSApp setMusicFont:pSize];
        placeMusicCharAt(buffer, strlen(string), centreX - (width/2.0) + (pSize/12.0), y1, pSize);
    }
#else
    PSsetlinewidth (pSize / 24.0);
    PSmoveto(x1, y1 - (pSize / 4.0));
    PSrlineto(0.0, pSize / 2.0);
    PSmoveto(x2, y1 - (pSize / 4.0));
    PSrlineto(0.0, pSize / 2.0);
    PSstroke();
    PSsetlinewidth(pSize/4.0);
    if (num == 0) {
        PSmoveto(x1, y1);
        PSlineto(x2, y1);
        PSstroke();
    }
    else {
        PSmoveto(x1,y1);
        PSlineto(centreX - width/2.0, y1);
        PSmoveto(centreX + width/2.0, y1);
        PSlineto(x2,y1);
        PSstroke();
        [NSApp setMusicFont:pSize];
        placeMusicCharAt(buffer, strlen(string), centreX - (width/2.0) + (pSize/12.0), y1);
    }
#endif
}
/*********************************/
void PSStartArrow(float left, float top, float bottom)
{
#ifdef _OSX_
    NSBezierPath *path2 = [NSBezierPath bezierPath];
    path = [NSBezierPath bezierPath];
    [path setLineWidth:2.0];
    [path moveToPoint:NSMakePoint(left, top)];
    [path lineToPoint:NSMakePoint(left, bottom)];
    [path stroke];
    [path2 setLineWidth:1.0];
    [path2 moveToPoint:NSMakePoint(left, ((top-bottom) / 2.0) + bottom + 5.0)];
    [path2 relativeLineToPoint:NSMakePoint(10.0, 0.0)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(-7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(-10.0, 0.0)];
    [path2 closePath];
    [path2 fill];
#else
    PSsetlinewidth(2.0);
    PSmoveto(left, top);
    PSlineto(left, bottom);
    PSstroke();
    PSsetlinewidth(1.0);
    PSnewpath();
    PSmoveto(left, ((top-bottom) / 2.0) + bottom + 5.0);
    PSrlineto(10.0, 0.0);
    PSrlineto(0.0, 2.5);
    PSrlineto(7.5, -7.5);
    PSrlineto(-7.5, -7.5);
    PSrlineto(0.0, 2.5);
    PSrlineto(-10.0, 0.0);
    PSclosepath();
    PSfill();
#endif
}
/*********************************/
void PSEndArrow(float right, float top, float bottom)
{
#ifdef _OSX_
    NSBezierPath *path2 = [NSBezierPath bezierPath];
    path = [NSBezierPath bezierPath];
    [path setLineWidth:2.0];
    [path moveToPoint:NSMakePoint(right, top)];
    [path lineToPoint:NSMakePoint(right, bottom)];
    [path stroke];
    [path2 setLineWidth:1.0];
    [path2 moveToPoint:NSMakePoint(right, ((top-bottom) / 2.0) + bottom + 5.0)];
    [path2 relativeLineToPoint:NSMakePoint(-10.0, 0.0)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(-7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(10.0, 0.0)];
    [path2 closePath];
    [path2 fill];
#else
    PSsetlinewidth(2.0);
    PSmoveto(right, top);
    PSlineto(right, bottom);
    PSstroke();
    PSsetlinewidth(1.0);
    PSnewpath();
    PSmoveto(right, ((top-bottom) / 2.0) + bottom + 5.0);
    PSrlineto(-10.0, 0.0);
    PSrlineto(0.0, 2.5);
    PSrlineto(-7.5, -7.5);
    PSrlineto(7.5, -7.5);
    PSrlineto(0.0, 2.5);
    PSrlineto(10.0, 0.0);
    PSclosepath();
    PSfill();
#endif
}
/*********************************/
void PSContinueArrow(float left, float top, float bottom)
{
#ifdef _OSX_
    NSBezierPath *path2 = [NSBezierPath bezierPath];
    path = [NSBezierPath bezierPath];
    [path setLineWidth:2.0];
    [path moveToPoint:NSMakePoint(left, top)];
    [path lineToPoint:NSMakePoint(left, bottom)];
    [path stroke];
    [path2 setLineWidth:1.0];
    [path2 moveToPoint:NSMakePoint(left, ((top-bottom) / 2.0) + bottom + 5.0)];
    [path2 relativeLineToPoint:NSMakePoint(10.0, 0.0)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(-7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(-10.0, 0.0)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 10.0)];
    [path2 relativeLineToPoint:NSMakePoint(-10.0, 0.0)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(-7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(10.0, 0.0)];
    [path2 closePath];
    [path2 fill];
#else
    PSsetlinewidth(2.0);
    PSmoveto(left, top);
    PSlineto(left, bottom);
    PSstroke();
    PSsetlinewidth(1.0);
    PSnewpath();
    PSmoveto(left, ((top-bottom) / 2.0) + bottom + 5.0);
    PSrlineto(10.0, 0.0);
    PSrlineto(0.0, 2.5);
    PSrlineto(7.5, -7.5);
    PSrlineto(-7.5, -7.5);
    PSrlineto(0.0, 2.5);
    PSrlineto(-10.0, 0.0);
	PSrlineto(0.0, 10.0);
	PSrlineto(-10.0, 0.0);
    PSrlineto(0.0, 2.5);
    PSrlineto(-7.5, -7.5);
    PSrlineto(7.5, -7.5);
    PSrlineto(0.0, 2.5);
    PSrlineto(10.0, 0.0);
    PSclosepath();
    PSfill();
#endif
}

/*********************************/
void drawControlPoint(float xPos, float yPos, float pSize)
{
    NSRect aRect = NSMakeRect(xPos - (pSize/12.0), yPos - (pSize/12.0), pSize / 6.0, pSize / 6.0);
    [[NSColor lightGrayColor] set];
    [NSBezierPath strokeRect:aRect];
    [nathanColor set];
    [NSBezierPath fillRect:aRect];
}
/*********************************/
void clearControlPoint(float xPos, float yPos, float pSize)
{
}
/*********************************/
void PSDrawTrem(float x1, float y1, float pSize, int num)
{
    register int i;
#ifdef _OSX_
    NSRect aRect;
    path = [NSBezierPath bezierPath];
    if (num < 5) {
        [path moveToPoint:NSMakePoint(x1 - (pSize / 6.0), y1 + (pSize / 8.0))];
        for (i = 0; i < num; i++) {
            [path relativeMoveToPoint:NSMakePoint(0.0, pSize / -6.0)];
            [path relativeLineToPoint:NSMakePoint(pSize / 3.0, pSize / 6.0)];
            [path relativeLineToPoint:NSMakePoint(0.0, pSize / -10.0)];
            [path relativeLineToPoint:NSMakePoint(pSize / -3.0, pSize / -6.0)];
            [path relativeLineToPoint:NSMakePoint(0.0, pSize / 10.0)];
        }
        [path fill];
    }
    else if (num == 5) {
         [path setLineWidth:(pSize / 24.0)];
         [path moveToPoint:NSMakePoint(x1 - (pSize / 8.0), y1 - (pSize / 8.0))];
         [path relativeLineToPoint:NSMakePoint((pSize / 4.0), pSize / 4.0)];
         [path moveToPoint:NSMakePoint(x1 - (pSize / 8.0), y1 + (pSize / 8.0))];
         [path relativeLineToPoint:NSMakePoint((pSize / 4.0), pSize / -4.0)];
         [path stroke];
    }
    else if (num == 6) {
         [path setLineWidth:(pSize / 24.0)];
        [path appendBezierPathWithOvalInRect:NSMakeRect(x1 - (pSize / 8.0),y1 - (pSize / 8.0), (pSize / 4.0) ,(pSize / 4.0))];
        [path stroke];
    }
    else if (num == 7) {
        [path setLineWidth:(pSize / 24.0)];
        aRect = NSMakeRect(x1 - (pSize / 8.0),y1 - (pSize / 8.0), (pSize / 4.0) ,(pSize / 4.0));
        [NSBezierPath strokeRect:aRect];
    }
    else if (num == 8) {
/*
	
		[path moveToPoint:NSMakePoint(x1 + (pSize / 48.0), y1 + (pSize / 24.0 * 3.5))];
        [path setLineWidth:(pSize / 48.0)];
		[path relativeMoveToPoint:NSMakePoint((pSize / 24.0 * -5.0), pSize / 24.0)];
		
		[path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * 6.0), (pSize / 24.0 * -2.5))
					 controlPoint1:NSMakePoint((pSize / 24.0 * 3.0), (pSize / 24.0 * -3.0))
					 controlPoint2:NSMakePoint((pSize / 24.0 * 5.0), (pSize / 24.0 * -3.0))];
					 
		[path relativeLineToPoint:NSMakePoint((pSize / 24.0 * -7.0), (pSize / 24.0 * -7.0))];
		
		[path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * 10.0), 0.0)
					 controlPoint1:NSMakePoint((pSize / 24.0 * 4.0), (pSize / 24.0 * 2.0))
					 controlPoint2:NSMakePoint((pSize / 24.0 * 6.0), (pSize / 24.0 * 2.0))];
		
		[path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * -6.0), (pSize / 24.0 * 2.5))
					 controlPoint1:NSMakePoint((pSize / 24.0 * -3.0), (pSize / 24.0 * 3.0))
					 controlPoint2:NSMakePoint((pSize / 24.0 * -5.0), (pSize / 24.0 * 3.0))];
		
		[path relativeLineToPoint:NSMakePoint((pSize / 24.0 * 7.0), (pSize / 24.0 * 7.0))];
		
		[path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * -10.0), 0.0)
					 controlPoint1:NSMakePoint((pSize / 24.0 * -4.0), (pSize / 24.0 * -2.0))
					 controlPoint2:NSMakePoint((pSize / 24.0 * -6.0), (pSize / 24.0 * -2.0))];
		[path closePath];
		[path fill];
*/		
/*
		[path moveToPoint:NSMakePoint(x1, y1 + (pSize / 24.0 * 3.5))];
        [path setLineWidth:(pSize / 48.0)];
		[path relativeMoveToPoint:NSMakePoint((pSize / 24.0 * -5.0), pSize / 24.0)];
		
		[path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * 7.0), (pSize / 24.0 * -3.0))
					 controlPoint1:NSMakePoint((pSize / 24.0 * 2.0), (pSize / 24.0 * -3.0))
					 controlPoint2:NSMakePoint((pSize / 24.0 * 5.0), (pSize / 24.0 * -3.5))];
		
		[path relativeLineToPoint:NSMakePoint((pSize / 24.0 * -7.0), (pSize / 24.0 * -6.0))];
		[path relativeLineToPoint:NSMakePoint((pSize / 24.0 * 1.0), (pSize / 24.0 * -1.0))];
		
		[path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * 9.0), (pSize / 24.0 * -1.0))
					 controlPoint1:NSMakePoint((pSize / 24.0 * 3.0), (pSize / 24.0 * 1.5))
					 controlPoint2:NSMakePoint((pSize / 24.0 * 7.0), (pSize / 24.0 * 1.5))];
		
		[path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * -7.0), (pSize / 24.0 * 3.0))
					 controlPoint1:NSMakePoint((pSize / 24.0 * -2.0), (pSize / 24.0 * 3.0))
					 controlPoint2:NSMakePoint((pSize / 24.0 * -5.0), (pSize / 24.0 * 3.5))];
		
		[path relativeLineToPoint:NSMakePoint((pSize / 24.0 * 7.0), (pSize / 24.0 * 6.0))];
		[path relativeLineToPoint:NSMakePoint((pSize / 24.0 * -1.0), (pSize / 24.0 * 1.0))];
		
		[path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * -9.0), (pSize / 24.0 * 1.0))
					 controlPoint1:NSMakePoint((pSize / 24.0 * -3.0), (pSize / 24.0 * -1.5))
					 controlPoint2:NSMakePoint((pSize / 24.0 * -7.0), (pSize / 24.0 * -1.5))];
		[path closePath];
		[path fill];
*/
		[path moveToPoint:NSMakePoint(x1, y1 + (pSize / 24.0 * 5.5))];
        [path setLineWidth:(pSize / 48.0)];
		[path relativeMoveToPoint:NSMakePoint((pSize / 24.0 * -4.5), (pSize / 24.0 * 0.9))];
		
		[path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * 5.85), (pSize / 24.0 * -4.95))
					 controlPoint1:NSMakePoint((pSize / 24.0 * 0.9), (pSize / 24.0 * -2.7))
					 controlPoint2:NSMakePoint((pSize / 24.0 * 5.4), (pSize / 24.0 * -4.95))];
		
		[path relativeLineToPoint:NSMakePoint((pSize / 24.0 * -7.2), (pSize / 24.0 * -5.4))];
		
		[path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * 9.9), (pSize / 24.0 * -3.6))
					 controlPoint1:NSMakePoint((pSize / 24.0 * 3.6), (pSize / 24.0 * 0.45))
					 controlPoint2:NSMakePoint((pSize / 24.0 * 7.3), (pSize / 24.0 * -0.9))];
		
		[path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * -5.85), (pSize / 24.0 * 4.95))
					 controlPoint1:NSMakePoint((pSize / 24.0 * -0.9), (pSize / 24.0 * 2.7))
					 controlPoint2:NSMakePoint((pSize / 24.0 * -5.4), (pSize / 24.0 * 4.95))];
		
		[path relativeLineToPoint:NSMakePoint((pSize / 24.0 * 7.2), (pSize / 24.0 * 5.4))];
		
		[path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * -9.9), (pSize / 24.0 * 3.6))
					 controlPoint1:NSMakePoint((pSize / 24.0 * -3.6), (pSize / 24.0 * -0.45))
					 controlPoint2:NSMakePoint((pSize / 24.0 * -7.2), (pSize / 24.0 * 0.9))];
		[path closePath];
		[path fill];
		
    }
#else
    PSmoveto(x1 - (pSize / 6.0), y1+ (pSize / 8.0));
    for (i = 0 ; i < num; i++) {
        PSrmoveto(0.0, pSize / -6.0);
        PSrlineto(pSize / 3.0, pSize /6.0);
        PSrlineto(0.0, pSize / -10.0);
        PSrlineto(pSize / -3.0, pSize / -6.0);
        PSrlineto(0.0, pSize / 10.0);
    }
    PSfill();
#endif
}
/*********************************/
void PSKillFwdBox (float x, float y, float w, float h, float pSize)
{
    float extend = (pSize / 4.8);
    path = [NSBezierPath bezierPath];
    [path setLineWidth:3.0];
    NSFrameRectWithWidth(NSMakeRect(x - extend, y, w+extend, h), pSize / 12.0);
    [path moveToPoint:NSMakePoint(x,y)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize / -2.0)];
	[path moveToPoint:NSMakePoint(x,y+h+12.0)];	
	[path relativeLineToPoint:NSMakePoint(0.0, pSize / 2)];
    [path stroke];
}
/*********************************/
void PSFwdBox (float x, float y, float w, float h, float pSize)
{
    float extend = (pSize / 4.8);
	float arrow = (pSize / 6.0);
    path = [NSBezierPath bezierPath];
    [path setLineWidth:1.0];
    NSFrameRectWithWidth(NSMakeRect(x - extend, y, w+extend, h), pSize / 12.0);
    [path moveToPoint:NSMakePoint(x,y)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize / -4.0)];
	[path relativeLineToPoint:NSMakePoint(pSize / 2.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(-arrow, arrow)];
    [path relativeLineToPoint:NSMakePoint(arrow, -arrow)];
    [path relativeLineToPoint:NSMakePoint(-arrow, -arrow)];
    [path stroke];
}
/*********************************/
void PSLFwdBeat (float x, float y, float bPos, float pSize)
{
    char bStr[12];
	float xpos = x - (pSize / 4.8);
    NSRect bRect = NSMakeRect(xpos, y, 36.0, 12.0);
	NSRect bRect2 = NSMakeRect(xpos + 36.0 , y, 36.0, 12.0);
    sprintf((char *)bStr, "%.3f", bPos);
    [[NSColor whiteColor] set];	
    NSRectFill(bRect);
    [[NSColor lightGrayColor] set];
    NSRectFill(bRect2);
    [[NSColor brownColor] set];
    NSFrameRectWithWidth(bRect, 1.0);
    [[NSColor blackColor] set];
    placeCharAt((char *)bStr, xpos + 2.0, y + 2.0, [NSFont fontWithName:@"Helvetica" size:10.0]);
}

/*********************************/
void PSGFwdBeat (float x, float y, float bPos, float pSize)
{
    char bStr[12];
	float xpos = x - (pSize / 4.8);
    NSRect bRect = NSMakeRect(xpos, y, 36.0, 12.0);
	NSRect bRect2 = NSMakeRect(xpos + 36.0 , y, 36.0, 12.0);
    sprintf((char *)bStr, "%.3f", bPos);
    [[NSColor whiteColor] set];	
    NSRectFill(bRect);
    [[NSColor lightGrayColor] set];
    NSRectFill(bRect2);
    [darkGreenColor set];
    NSFrameRectWithWidth(bRect, 1.0);
    [[NSColor blackColor] set];
    placeCharAt((char *)bStr, xpos + 2.0, y + 2.0, [NSFont fontWithName:@"Helvetica" size:10.0]);
}
/*********************************/
void PSPFwdBeat (float x, float y, float bPos, float pSize)
{
    char bStr[12];
	float xpos = x - (pSize / 4.8);
    NSRect bRect = NSMakeRect(xpos, y, 36.0, 12.0);
	NSRect bRect2 = NSMakeRect(xpos + 36.0 , y, 36.0, 12.0);
    sprintf((char *)bStr, "%.3f", bPos);
    [[NSColor whiteColor] set];
    NSRectFill(bRect);
    NSRectFill(bRect2);
    [[NSColor redColor] set];
    NSFrameRectWithWidth(bRect, 1.0);
    NSFrameRectWithWidth(bRect2, 1.0);
	placeCharAt("PFWD", xpos + 36.0 + 2.0, y + 2.0, [NSFont fontWithName:@"Helvetica-Bold" size:10.0]);
    [[NSColor blackColor] set];
    placeCharAt((char *)bStr, xpos + 2.0, y + 2.0, [NSFont fontWithName:@"Helvetica" size:10.0]);
}
/*********************************/
void PSKillFwdBeat (float x, float y, float bPos, float pSize)
{
    char bStr[12];
	float xpos = x - (pSize / 4.8);
    NSRect bRect = NSMakeRect(xpos, y, 36.0, 12.0);
	NSRect bRect2 = NSMakeRect(xpos + 36.0 , y, 36.0, 12.0);
    sprintf((char *)bStr, "%.3f", bPos);
    [[NSColor whiteColor] set];
    NSRectFill(bRect);
    NSRectFill(bRect2);
    [[NSColor redColor] set];
    NSFrameRectWithWidth(bRect, 1.0);
    NSFrameRectWithWidth(bRect2, 1.0);
	placeCharAt("KILL", xpos + 36.0 + 2.0, y + 2.0, [NSFont fontWithName:@"Helvetica-Bold" size:10.0]);
    [[NSColor blackColor] set];
    placeCharAt((char *)bStr, xpos + 2.0, y + 2.0, [NSFont fontWithName:@"Helvetica" size:10.0]);
}

/*********************************/
void PSFwdBeat (float x, float y, float bPos, float pSize)
{
    char bStr[12];
	float xpos = x - (pSize / 4.8);
    NSRect bRect = NSMakeRect(xpos, y, 36.0, 12.0);
	NSRect bRect2 = NSMakeRect(xpos + 36.0 , y, 36.0, 12.0);
    sprintf((char *)bStr, "%.3f", bPos);
    [[NSColor whiteColor] set];
    NSRectFill(bRect);
    NSRectFill(bRect2);
    [[NSColor blueColor] set];
    NSFrameRectWithWidth(bRect, 1.0);
    NSFrameRectWithWidth(bRect2, 1.0);
	placeCharAt("GFWD", xpos + 36.0 + 2.0, y + 2.0, [NSFont fontWithName:@"Helvetica-Bold" size:10.0]);
    [[NSColor blackColor] set];
    placeCharAt((char *)bStr, xpos + 2.0, y + 2.0, [NSFont fontWithName:@"Helvetica" size:10.0]);
}
/*********************************/
void PSMaxBox (float x, float y, float w, float h, float pSize)
{
    float extend = (pSize / 4.8);
    float arrow = (pSize / 6.0);
    float inletH = (pSize / 8.0);
    float inletW = (pSize / 2.4);
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 24.0];
    NSFrameRect(NSMakeRect(x - extend, y, w+extend, h));
    NSRectFill(NSMakeRect(x - extend, y, inletW, inletH));
    NSRectFill(NSMakeRect(x - extend, y+h-inletH, inletW, inletH));
    [path moveToPoint:NSMakePoint(x,y)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize / -2.0)];
    [path relativeLineToPoint:NSMakePoint(-arrow, arrow)];
    [path relativeLineToPoint:NSMakePoint(arrow, -arrow)];
    [path relativeLineToPoint:NSMakePoint(arrow, arrow)];
    [path stroke];
#else
    PSsetlinewidth(pSize / 24.0);
    NSFrameRect(NSMakeRect(x - extend, y, w+extend, h));
    NSRectFill(NSMakeRect(x - extend, y, inletW, inletH));
    NSRectFill(NSMakeRect(x - extend, y+h-inletH, inletW, inletH));
    PSmoveto(x,y);
    PSrlineto(0.0, pSize / -2.0);
    PSrlineto(-arrow, arrow);
    PSrlineto(arrow, -arrow);
    PSrlineto(arrow, arrow);
    PSstroke();
#endif
}
/*********************************/
#define TITLE_TEXT_OFF (pSize * 1.85)
#define TITLE_EXTRA 2.0
void PSDrawTitle (float x1, float y1, float x2, float pSize, NSString *text, float beatPos)
{
	char bStr[12];
	NSFont *font = [NSFont fontWithName:@"Helvetica" size:pSize/2.0];
    NSRect bRect = NSMakeRect(x1, y1, x2-x1, pSize / 2.0);
	float convBeat = roundThree(beatPos);
    sprintf((char *)bStr, "%.3f", convBeat);
    [[NSColor whiteColor] set];
    NSRectFill(bRect);
    [[NSColor blackColor] set];
    NSFrameRect(bRect);
	bRect.size.width = pSize * 1.75;
    NSFrameRect(bRect);
    placeCharAt((char *)bStr, x1 + (pSize / 12.0), y1 + (pSize / 12.0), font);
	[[NSColor blueColor] set];
	placeCharAt((char *)[text UTF8String], x1 + TITLE_TEXT_OFF, y1 + (pSize / 12.0), font);
}
/*********************************/
void PSDrawTitle2 (float x1, float y1, float pSize, NSString *text, float beatPos)
{
	char bStr[12];
	NSFont *font = [NSFont fontWithName:@"Helvetica" size:pSize/2.0];
	float width = [CONTROLLER widthOfString:font :[NSString stringWithString:text]];
	float convBeat = roundThree(beatPos);
	NSRect bRect = NSMakeRect(x1, y1, width + TITLE_TEXT_OFF + TITLE_EXTRA, pSize / 2.0);
    sprintf((char *)bStr, "%.3f", convBeat);
    [[NSColor whiteColor] set];
    NSRectFill(bRect);
    [[NSColor blackColor] set];
    NSFrameRect(bRect);
    placeCharAt((char *)bStr, x1 + (pSize / 12.0), y1 + (pSize / 12.0), font);
	[[NSColor blueColor] set];
	placeCharAt((char *)[text UTF8String], x1 + TITLE_TEXT_OFF, y1 + (pSize / 12.0), font);
}
/*********************************/
void PSDrawBeatDuration(NSPoint endPoint, float bpfDuration, float pSize)
{
	char bStr[12];
	NSFont *font = [NSFont fontWithName:@"Helvetica" size:pSize/2.0];
	NSRect bRect;
	float width, x1, y1; 
	float convBeat = roundThree(bpfDuration);
    sprintf((char *)bStr, "%.3f", convBeat);
	width = [CONTROLLER widthOfString:font :[NSString stringWithCString:(char *)bStr encoding:NSUTF8StringEncoding]];
	x1 = endPoint.x - (width * 1.33);
	y1 = endPoint.y - (pSize / 2.0);
	bRect = NSMakeRect(x1, y1, width * 1.33, pSize / 2.0);
    [[NSColor blackColor] set];
    NSFrameRect(bRect);
	placeCharAt((char *)bStr, x1 + 2.0, y1, font);
}			

/*********************************/
void PSDrawBpfID(NSRect theRect, float pSize, int bpfID)
{
	char bStr[12];
	NSFont *font = [NSFont fontWithName:@"Helvetica" size:pSize/3.0];
    sprintf((char *)bStr, "%d", bpfID);
	[[NSColor grayColor] set];
    placeCharAt((char *)bStr, theRect.origin.x + 1.0, NSMaxY(theRect)-(pSize/3.0), font);
}	
/*********************************/
void PSMaxBeat (float x, float y, float bPos, float pSize)
{
    char bStr[12];
    NSRect bRect = NSMakeRect(x,y, pSize * 1.75, pSize / 2.0);
    sprintf((char *)bStr, "%.3f", bPos);
    [[NSColor whiteColor] set];
    NSRectFill(bRect);
    [[NSColor blackColor] set];
    NSFrameRect(bRect);
    placeCharAt((char *)bStr, x + (pSize / 12.0), y + (pSize / 12.0), [NSFont fontWithName:@"Helvetica" size:pSize/2.0]);
}
/*********************************/
void PSArrowLine(float x1, float y1, float x2, float y2, float pSize, float width)
{
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1,y1)];
    [path lineToPoint:NSMakePoint(x2,y2)];
    [path setLineWidth:width];
    [path stroke];
    arrowhead(pSize/18.0, x1, y1, x2, y2);
}
/*********************************/
void PSRevArrowLine(float x1, float y1, float x2, float y2, float pSize, float width)
{
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1,y1)];
    [path lineToPoint:NSMakePoint(x2,y2)];
    [path setLineWidth:width];
    [path stroke];
    arrowhead(pSize/18.0, x2, y2, x1, y1);
}
/*********************************/
void PSDoubleArrowLine(float x1, float y1, float x2, float y2, float pSize, float width)
{
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1,y1)];
    [path lineToPoint:NSMakePoint(x2,y2)];
    [path setLineWidth:width];
    [path stroke];
#else
    PSsetlinewidth(width);
    PSmoveto(x1,y1);
    PSlineto(x2, y2);
    PSstroke();
#endif
    arrowhead(pSize/18.0, x1, y1, x2, y2);
    arrowhead(pSize/18.0, x2, y2, x1, y1);
}
/*********************************/
// includes an extra wiggle for overlap with the arrowhead
void PSGlissPlus(float x1, float y1, float x2, float y2, float pSize, int font)
{
	int i;
    float angle;
	float width = getWidthForTrill([NSApp musicFont], pSize / 2.0);
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    size_t len;
    CGGlyph localBuffer[MAX_TRILL + 1];
    NSAffineTransform *t = [NSAffineTransform transform];
    [NSApp setMusicFont:pSize/2.0];
    angle = atan2((y2-y1),(x2-x1));
    [t translateXBy:x1 yBy:y1]; 
    [t rotateByRadians:angle];
    [t concat];
    len = iRound(aLength / width);
    if (len > MAX_TRILL) len = MAX_TRILL;
    for (i = 0; i < len; i++) localBuffer[i] = CGWiggle[0];
    localBuffer[len] = CGWiggle[0];
    localBuffer[len+1] = CGWiggle[0];
    localBuffer[len+2] = 0;
    placeMusicCharAt(localBuffer, len, 0.0, 0.0, pSize/2.0);	
    [t invert];
    [t concat];
	
    NSBezierPath *path2;
    path = [NSBezierPath bezierPath];
    NSAffineTransform *t2 = [NSAffineTransform transform];
    [t2 translateXBy:x2 yBy:y2];
    [t2 rotateByRadians:angle];
    [t2 scaleBy:pSize / 18.0];
    [path moveToPoint:NSMakePoint(0.0,pSize * 0.03)];
    [path relativeLineToPoint:NSMakePoint(-1.0, 2.0)];
    [path relativeLineToPoint:NSMakePoint(7.0, -2.0)];
    [path relativeLineToPoint:NSMakePoint(-7.0, -2.0)];
    [path relativeLineToPoint:NSMakePoint(1.0, 2.0)];
    [path closePath];
    path2 = [t2 transformBezierPath:path];
    [path2 fill];
}
/*********************************/
void PSGliss(float x1, float y1, float x2, float y2, float pSize, int font)
{
    int i;
    float angle;
 	float width = getWidthForTrill([NSApp musicFont], pSize / 2.0);
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    size_t len;
    CGGlyph localBuffer[MAX_TRILL + 1];
    NSAffineTransform *t = [NSAffineTransform transform];
    [NSApp setMusicFont:pSize/2.0];
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [t concat];
    len = (int)(aLength / width);
    if (len > MAX_TRILL) len = MAX_TRILL;
    for (i = 0; i < len; i++) localBuffer[i] = CGWiggle[0];
    localBuffer[len] = 0;
    placeMusicCharAt(localBuffer, len, 0.0, 0.0, pSize/2.0);
    [t invert];
    [t concat];
}
/*********************************/
void PSGlissArrow(float x1,  float y1, float  x2, float y2, float pSize, int font)
{
    PSGlissPlus(x1, y1, x2, y2, pSize, font);
}
/*********************************/
void PSBracketSingle(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float angle;
#ifdef _OSX_
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.4)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
#else
    PSgsave();
    PSsetlinewidth(width);
    PSmoveto(x1,y1);
    PSlineto(x2,y2);
    angle = PSatan(y2-y1, x2-x1);
    PSrotate(angle);
    PSrlineto(0.0, pSize * -.4);
    PSstroke();
    PSgrestore();
#endif
}
/*********************************/
void PSBracketSingleLeft(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * .4)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.4)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*********************************/
void PSBracketSingleUp(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float angle;
#ifdef _OSX_
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .4)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
#else
    PSgsave();
    PSsetlinewidth(width);
    PSmoveto(x1,y1);
    PSlineto(x2,y2);
    angle = PSatan(y2-y1, x2-x1);
    PSrotate(angle);
    PSrlineto(0.0, pSize * .4);
    PSstroke();
    PSgrestore();
#endif
}
/*********************************/
void PSEvanAbove(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(pSize * .6, 0.0)];
    [path moveToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeMoveToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(pSize * -.6, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*********************************/
void PSEvanAboveStart(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float angle;
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(pSize * .6, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*********************************/
void PSEvanAboveEnd(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeMoveToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(pSize * -.6, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*********************************/
void PSEvanBelow(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(pSize * .6, 0.0)];
    [path moveToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeMoveToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(pSize * -.6, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*********************************/
void PSEvanBelowStart(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float angle;
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(pSize * .6, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*********************************/
void PSEvanBelowEnd(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeMoveToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(pSize * -.6, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*********************************/
void PSBracketAbove(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * -.4)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .4)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.4)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*********************************/
void PSBracketAboveStart(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * -.4)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .4)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*********************************/
void PSBracketAboveEnd(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.4)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*********************************/
void PSBracketBelow(float x1, float y1, float  x2, float y2, float pSize, float width)
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * .4)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.4)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .4)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*********************************/
void PSBracketBelowStart(float x1, float y1, float  x2, float y2, float pSize, float width)
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * .4)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.4)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*********************************/
void PSBracketBelowEnd(float x1, float y1, float  x2, float y2, float pSize, float width)
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .4)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*********************************/
void PSTupletAbove(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float ht = pSize * 0.4;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1-ht)];
    [path relativeLineToPoint:NSMakePoint(0.0, ht)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path relativeLineToPoint:NSMakePoint(0.0, -ht)];
    [path setLineWidth:width];
    [path stroke];
}
/*********************************/
void PSTupletAboveStart(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float ht = pSize * 0.4;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1-ht)];
    [path relativeLineToPoint:NSMakePoint(0.0, ht)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path stroke];
}
/*********************************/
void PSTupletAboveEnd(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float ht = pSize * 0.4;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path relativeLineToPoint:NSMakePoint(0.0, -ht)];
    [path setLineWidth:width];
    [path stroke];
}
/*********************************/
void PSTupletBelow(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float ht = pSize * 0.4;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1+ht)];
    [path relativeLineToPoint:NSMakePoint(0.0, -ht)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path relativeLineToPoint:NSMakePoint(0.0, ht)];
    [path setLineWidth:width];
    [path stroke];
}
/*********************************/
void PSTupletBelowStart(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float ht = pSize * 0.4;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1+ht)];
    [path relativeLineToPoint:NSMakePoint(0.0, -ht)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path stroke];
}
/*********************************/
void PSTupletBelowEnd(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float ht = pSize * 0.4;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path relativeLineToPoint:NSMakePoint(0.0, ht)];
    [path setLineWidth:width];
    [path stroke];
}

/*********************************/
void PSPianoDownUp(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float ht = (pSize * .5);
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1 + (ht / 2.0))];
    [path relativeLineToPoint:NSMakePoint(0, -ht)];
    [path lineToPoint:NSMakePoint(x2, y2 + (ht / 2.0))];
    [path relativeLineToPoint:NSMakePoint(0.0, -ht)];
    [path setLineWidth:width];
    [path stroke];
}
/*********************************/
void PSPianoDownUpStart(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float ht = (pSize * .5);
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1 + (ht / 2.0))];
    [path relativeLineToPoint:NSMakePoint(0, -ht)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path stroke];
}
/*********************************/
void PSPianoDownUpEnd(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float ht = (pSize * .5);
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2 + (ht / 2.0))];
    [path relativeLineToPoint:NSMakePoint(0.0, -ht)];
    [path setLineWidth:width];
    [path stroke];
}
/*********************************/
void PSPianoMidEnd(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float ht = (pSize * .5);
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, ht)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, -ht)];
    [path lineToPoint:NSMakePoint(x2, y2)];
 	[path relativeLineToPoint:NSMakePoint(0.0, pSize * .4)];
	[path setLineWidth:width];
	[path stroke];
}
/*********************************/
void PSPianoStart(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float ht = (pSize * .5);
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, ht)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, -ht)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path stroke];
#else
    PSmoveto(x1, y1);
    PSrlineto(ht / 2.0, ht);
    PSrlineto(ht / 2.0, -ht);
    PSlineto(x2, y2);
    PSsetlinewidth(width);
    PSstroke();
#endif
}
/*********************************/
void PSPianoEnd(float x1, float y1, float x2, float y2, float pSize, float width)
{

    float ht = (pSize * .5);
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2 - ht, y2)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, ht)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, -ht)];
    [path setLineWidth:width];
    [path stroke];
#else
    PSmoveto(x1, y1);
    PSlineto(x2 - ht, y2);
    PSrlineto(ht / 2.0, ht);
    PSrlineto(ht / 2.0, -ht);
    PSsetlinewidth(width);
    PSstroke();
#endif
}
/*******************************************/
void PSFirstEnding(float x1, float y1, float x2, float pSize, float width)
{
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 36.0];
    [path moveToPoint:NSMakePoint(x1, y1 - (pSize * .65))];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y1)];
    [path lineToPoint:NSMakePoint(x2, y1 - (pSize * .65))];
    [path setLineWidth:width];
    [path stroke];
    placeCharAt("1.", x1 + (pSize * .1), y1 - (pSize * .5), [NSFont fontWithName:@"Times-Roman" size:pSize/2.0]);
}
/*******************************************/
void PSFirstEndingStart(float x1, float y1, float x2, float pSize, float width)
{
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 36.0];
    [path moveToPoint:NSMakePoint(x1, y1 - (pSize * .65))];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y1)];
    [path setLineWidth:width];
    [path stroke];
    placeCharAt("1.", x1 + (pSize * .1), y1 - (pSize * .5), [NSFont fontWithName:@"Times-Roman" size:pSize/2.0]);
}
/*******************************************/
void PSFirstEndingEnd(float x1, float y1, float x2, float pSize, float width)
{
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 36.0];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y1)];
    [path lineToPoint:NSMakePoint(x2, y1 - (pSize * .65))];
    [path setLineWidth:width];
    [path stroke];
}
/*******************************************/
void PSSecondEnding(float x1, float y1, float x2, float pSize, float width)
{
//    [[NSFont fontWithName:@"Times-Roman" size:pSize/2.0] set];
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 36.0];
    [path moveToPoint:NSMakePoint(x1, y1 - (pSize * .65))];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y1)];
    [path setLineWidth:width];
    [path stroke];
    placeCharAt("2.", x1 + (pSize * .1), y1 - (pSize * .5),[NSFont fontWithName:@"Times-Roman" size:pSize/2.0]);
#else
    [[NSFont fontWithName:@"Times-Roman" size:pSize/2.0] set];
    PSsetlinewidth(pSize / 36.0);
    PSmoveto(x1, y1 - (pSize * .65));
    PSlineto(x1, y1);
    PSlineto(x2, y1);
    PSsetlinewidth(width);
    PSstroke();
    PSmoveto(x1 + (pSize * .1), y1 - (pSize * .5));
    PSshow("2.");
#endif
}
/*******************************************/
void PSNoEnding(float x1, float y1, float x2, float pSize, float width)
{
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 36.0];
    [path moveToPoint:NSMakePoint(x1, y1 - (pSize * .65))];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y1)];
    [path setLineWidth:width];
    [path stroke];
#else
    PSsetlinewidth(pSize / 36.0);
    PSmoveto(x1, y1 - (pSize * .65));
    PSlineto(x1, y1);
    PSlineto(x2, y1);
    PSsetlinewidth(width);
    PSstroke();
#endif
}
/*******************************************/
void PSOtherEnding(float x1, float y1, float x2, float pSize, float width)
{
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 36.0];
    [path moveToPoint:NSMakePoint(x1, y1 - (pSize * .65))];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y1)];
    [path lineToPoint:NSMakePoint(x2, y1 - (pSize * .65))];
    [path setLineWidth:width];
    [path stroke];
#else
    PSsetlinewidth(pSize / 36.0);
    PSmoveto(x1, y1 - (pSize * .65));
    PSlineto(x1, y1);
    PSlineto(x2, y1);
    PSlineto(x2, y1 - (pSize * .65));
    PSsetlinewidth(width);
    PSstroke();
#endif
}
/******************************/
/******************************/
/******************************/
void PSUpTriangleHead(float x1, float y1, float pSize)
{
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1 - (pSize / 7), y1 - (pSize / 6))];
    [path relativeLineToPoint:NSMakePoint(pSize / 4 , 0)];
    [path relativeLineToPoint:NSMakePoint(pSize / -8, pSize / 3)];
    [path relativeLineToPoint:NSMakePoint(pSize / -8, pSize / -3)];
    [path closePath];
    [path stroke];
#else
    PSnewpath();
    PSmoveto(x1 - (pSize / 7), y1 - (pSize / 6));
    PSrlineto(pSize / 4 , 0);
    PSrlineto(pSize / -8, pSize / 3);
    PSrlineto(pSize / -8, pSize / -3);
    PSclosepath();
    PSstroke();
#endif
}
/******************************/
void PSDownTriangleHead(float x1, float y1,float  pSize)
{
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1 - (pSize / 7), y1 + (pSize / 6))];
    [path relativeLineToPoint:NSMakePoint(pSize / 4 , 0)];
    [path relativeLineToPoint:NSMakePoint(pSize / -8, pSize / -3)];
    [path relativeLineToPoint:NSMakePoint(pSize / -8, pSize / 3)];
    [path closePath];
    [path stroke];
#else
    PSnewpath();
    PSmoveto(x1 -  (pSize / 7), y1 + (pSize / 6));
    PSrlineto(pSize / 4,0);
    PSrlineto(pSize / -8, pSize / -3);
    PSrlineto(pSize / -8, pSize / 3);
    PSclosepath();
    PSstroke();
#endif
}
/******************************/
void PSUpArrowHead(float x1, float y1, float pSize)
{
    float scale = (pSize / 16.0);
    arrowhead(scale, x1, y1 - pSize, x1, y1 - (pSize / 6.0));
}
/******************************/
void PSDownArrowHead(float x1,float y1, float pSize)
{
    float scale = (pSize / 16.0);
    arrowhead(scale, x1, y1 + pSize, x1, y1 + (pSize / 6.0));
}
/******************************/
void PSCSDiamondHead(float x1, float y1, float pSize)
{
    float len = pSize / 7.0;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1 + len)];
    [path relativeLineToPoint:NSMakePoint(len, -len)];
    [path relativeLineToPoint:NSMakePoint(-len, -len)];
    [path relativeLineToPoint:NSMakePoint(-len, len)];
    [path relativeLineToPoint:NSMakePoint(len, len)];
    [path closePath];
    [path setLineWidth:pSize / 32.0];
    [path fill];
#else
    PSnewpath();
    PSsetlinewidth(pSize / 32.0);
    PSmoveto(x1, y1 + len);
    PSrlineto(len, -len);
    PSrlineto(-len, -len);
    PSrlineto(-len, len);
    PSrlineto(len, len);
    PSclosepath();
    PSfill();
#endif
}
/******************************/
void PSCDiamondHead(float x1, float y1, float pSize)
{
    float len = pSize / 7.0;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1 + len)];
    [path relativeLineToPoint:NSMakePoint(len, -len)];
    [path relativeLineToPoint:NSMakePoint(-len, -len)];
    [path relativeLineToPoint:NSMakePoint(-len, len)];
    [path relativeLineToPoint:NSMakePoint(len,len)];
    [path setLineWidth:pSize / 32.0];
    [path closePath];
    [path stroke];
#else
    PSnewpath();
    PSmoveto(x1, y1 + len);
    PSrlineto(len, -len);
    PSrlineto(-len, -len);
    PSrlineto(-len, len);
    PSrlineto(len,len);
    PSclosepath();
    PSsetlinewidth(pSize / 32.0);
    PSstroke();
#endif
}
/******************************/
void PSXNoteHead(float x1,float y1, float pSize)
{
    float xnoteoff = pSize * .14;
    float xnotewidth = pSize * .28;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1 - xnoteoff, y1 - xnoteoff)];
    [path relativeLineToPoint:NSMakePoint(xnotewidth,xnotewidth)];
    [path moveToPoint:NSMakePoint(x1 - xnoteoff, y1 + xnoteoff)];
    [path relativeLineToPoint:NSMakePoint(xnotewidth,-xnotewidth)];
    [path setLineWidth:pSize / 32.0];
    [path stroke];
#else
    PSmoveto(x1 - xnoteoff, y1- xnoteoff);
    PSrlineto(xnotewidth,xnotewidth);
    PSmoveto(x1 - xnoteoff, y1 + xnoteoff);
    PSrlineto(xnotewidth,-xnotewidth);
    PSsetlinewidth(pSize / 32.0);
    PSstroke();
#endif
}
/******************************/
void PSInhaleHead(float x1, float y1, float pSize)
{
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1-(pSize/2.0), y1)];
    [path relativeLineToPoint:NSMakePoint(pSize/1.5,  pSize/-4.0)];
    [path relativeLineToPoint:NSMakePoint(0.0,  pSize/2.0)];
    [path closePath];
    [path setLineWidth:pSize / 32.0];
    [path stroke];
#else
    PSnewpath();
    PSmoveto(x1 - (pSize/2.0), y1);
    PSrlineto(pSize/1.5, pSize/-4.0);
    PSrlineto(0.0, pSize/2.0);
    PSclosepath();
    PSsetlinewidth(pSize/32.0);
    PSstroke();
#endif
}
/******************************/
void PSExhaleHead(float x1, float y1, float pSize)
{
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1+(pSize/2.0), y1)];
    [path relativeLineToPoint:NSMakePoint(pSize/-1.5,  pSize/-4.0)];
    [path relativeLineToPoint:NSMakePoint(0.0,  pSize/2.0)];
    [path closePath];
    [path setLineWidth:pSize / 32.0];
    [path stroke];
#else
    PSnewpath();
    PSmoveto(x1+(pSize/2.0), y1);
    PSrlineto(pSize/-1.5,  pSize/-4.0);
    PSrlineto(0.0, pSize/2.0);
    PSclosepath();
    PSsetlinewidth(pSize/32.0);
    PSstroke();
#endif
}
/******************************/
void PSMTupletAbove(float x1, float y1, float x2, float y2, float pSize)
{
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 32.0];
    [path moveToPoint:NSMakePoint(x1, y1 - (pSize * .15))];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x2, y2 - (pSize * .15))];
    [path stroke];
#else
    PSsetlinewidth(pSize / 32.0);
    PSmoveto(x1, y1 - (pSize * .15));
    PSlineto(x1, y1);
    PSlineto(x2, y2);
    PSlineto(x2, y2 - (pSize * .15));
    PSstroke();
#endif
}
/******************************/
void PSMTupletBelow(float x1, float y1, float x2, float y2, float pSize)
{
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 32.0];
    [path moveToPoint:NSMakePoint(x1, y1 + (pSize * .15))];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x2, y2 + (pSize * .15))];
    [path stroke];
#else
    PSsetlinewidth(pSize / 32.0);
    PSmoveto(x1, y1 + (pSize * .15));
    PSlineto(x1, y1);
    PSlineto(x2, y2);
    PSlineto(x2, y2 + (pSize * .15));
    PSstroke();
#endif
}
/******************************/
void PSStartDot(float x1, float y1)
{
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path appendBezierPathWithOvalInRect:NSMakeRect(x1-2.0,y1-2.0,4.0,4.0)];
    [path fill];
#else
    PSFillOval(x1 - 2.0, y1 - 2.0, 4.0, 4.0);
#endif
}
/*******************************************/
void PSPedalDown(float x1, float y1, float pSize)
{
    NSBezierPath *path2;
    float width, radius;
    width = (pSize * .25);
    radius = width * 1.1;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 18.0];	
    [path appendBezierPathWithOvalInRect:NSMakeRect(x1-radius,y1-radius,radius*2.0, radius*2.0)];
    [path closePath];
    [path stroke];
    path2 = [NSBezierPath bezierPath];
    [path2 moveToPoint:NSMakePoint(x1, y1-(pSize*.22))];
    [path2 relativeLineToPoint:NSMakePoint(pSize/-6.0, pSize/3.0)];
    [path2 relativeLineToPoint:NSMakePoint(pSize/6.0, -3.0)];
    [path2 relativeLineToPoint:NSMakePoint(pSize/6.0, 3.0)];
    [path2 relativeLineToPoint:NSMakePoint(pSize/-6.0, pSize/-3.0)];
	[path2 closePath];
	[path2 fill];
#else
#endif
}	
/*******************************************/
void PSPedalUp(float x1, float y1, float pSize)
{
    NSBezierPath *path2;
    float width, radius;
    width = (pSize * .25);
    radius = width * 1.1;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 18.0];	
    [path appendBezierPathWithOvalInRect:NSMakeRect(x1-radius,y1-radius,radius*2.0, radius*2.0)];
    [path closePath];
    [path stroke];
    path2 = [NSBezierPath bezierPath];
    [path2 moveToPoint:NSMakePoint(x1, y1+(pSize*.22))];
    [path2 relativeLineToPoint:NSMakePoint(pSize/-6.0, pSize/-3.0)];
    [path2 relativeLineToPoint:NSMakePoint(pSize/6.0, 3.0)];
    [path2 relativeLineToPoint:NSMakePoint(pSize/6.0, -3.0)];
    [path2 relativeLineToPoint:NSMakePoint(pSize/-6.0, pSize/3.0)];
	[path2 closePath];
	[path2 fill];
#else
#endif
}	
/*******************************************/
void PSPatchChange(float x1, float y1, float pSize, int num)
{
    char pStr[6];
    float width, radius;
    float startX = x1 - (pSize * .23);
    float startY = y1 - (pSize * .05);
    sprintf((char *)pStr, "%d", num);
    width = strlen((char *)pStr) * (pSize * .35);
    if (pSize * .45 > width) {
        radius = pSize * .5;
        startX += pSize * .1;
    }
    else radius = width * 1.1;
//    [[NSFont fontWithName:@"Times-Roman" size:pSize] set];
#ifdef _OSX_
    placeCharAt((char *)pStr, startX - width/2.0, startY - (pSize * .33),[NSFont fontWithName:@"Times-Roman" size:pSize]);
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 12.0];
    [path appendBezierPathWithOvalInRect:NSMakeRect(x1-radius,y1-radius,radius*2.0, radius*2.0)];
    [path closePath];
    [path stroke];
#else
    [[NSFont fontWithName:@"Times-Roman" size:pSize] set];
    PSmoveto(x1 - width/2.0, y1 - (pSize * .33));
    PSshow(pStr);
    PSsetlinewidth(pSize / 12.0);
    PSnewpath();
    PSarc(x1, y1, radius, 0.0, 360.0);
    PSclosepath();
    PSstroke();
#endif
}
/*******************************************/
void PSKeySwitch(float x1, float y1, float pSize, int num, NSColor *color)
{
    char pStr[6];
    float width, radius;
    float startX = x1 - (pSize * .23);
    float startY = y1 - (pSize * .05);

    sprintf((char *)pStr, "%d", num);
    width = strlen((char *)pStr) * (pSize * .35);
    if (pSize * .45 > width) {
        radius = pSize * .5;
        startX += pSize * .1;
    }
    else radius = width * 1.1;
    placeColourCharAt((char *)pStr, startX - width/2.0, startY - (pSize * .33),[NSFont fontWithName:@"Helvetica" size:pSize], color);


    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
		path = [NSBezierPath bezierPathWithRect:NSMakeRect(x1-radius,y1-(pSize*.5),radius*2.0, pSize)];
		[path setLineWidth:ANTIALIAS_WIDTH];
		[path stroke];
		CGContextSetShouldAntialias(ctx, 1);   // DISABLE FOR 10.1
    }
    else {
		path = [NSBezierPath bezierPathWithRect:NSMakeRect(x1-radius,y1-(pSize*.5),radius*2.0, pSize)];
        [path setLineWidth:pSize/10.0];
        [path stroke];
    }
}
/*******************************************/
void PSControllerData(float x1, float y1, float pSize, int cNum, int num, NSColor *color)
{
    char pStr[6];
	char cStr[6];
    float width1, width2, radius1, radius2;
    float startY = y1 - (pSize * .05);
	sprintf((char *)cStr, "%d", cNum);
    sprintf((char *)pStr, "%d", num);
	width1 = strlen((char *)cStr) * (pSize * .65);
    width2 = strlen((char *)pStr) * (pSize * .65);
	radius1 = width1 * 1.14;
	radius2 = width2 * 1.14;
    placeColourCharAt((char *)cStr, x1 - width1, startY - (pSize * .33),[NSFont fontWithName:@"Helvetica" size:pSize], color);
    placeColourCharAt((char *)pStr, x1+ (pSize *.1), startY - (pSize * .33),[NSFont fontWithName:@"Helvetica" size:pSize], color);
	
	
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
		path = [NSBezierPath bezierPathWithRect:NSMakeRect(x1-radius1,y1-(pSize*.5),radius1, pSize)];
		[path appendBezierPathWithRect:NSMakeRect(x1 ,y1-(pSize*.5),radius2, pSize)];
		[path setLineWidth:ANTIALIAS_WIDTH];
		[path stroke];
		CGContextSetShouldAntialias(ctx, 1);
    }
    else {
		path = [NSBezierPath bezierPathWithRect:NSMakeRect(x1-radius1,y1-(pSize*.5),radius1, pSize)];
		[path appendBezierPathWithRect:NSMakeRect(x1 + (pSize *.1),y1-(pSize*.5),radius2, pSize)];
        [path setLineWidth:pSize/10.0];
        [path stroke];
    }
}
				
/*******************************************/
void PSBankChange(float x1, float y1, float pSize, int num)
{
    char pStr[8];
    float width, radius;
    float startX = x1 - (pSize * .23);
    float startY = y1 - (pSize * .05);
    sprintf((char *)pStr, "%d", num);
    width = strlen((char *)pStr) * (pSize * .35);
    if (pSize * .45 > width) {
        radius = pSize * .5;
        startX += pSize * .1;
    }
    else radius = width * 1.1;
    placeCharAt((char *)pStr, startX - width/2.0, startY - (pSize * .33),[NSFont fontWithName:@"Times-Roman" size:pSize]);
	[NSBezierPath strokeRect:NSMakeRect(x1-radius,y1-(pSize*.5),radius*2.0, pSize)];
}

/*******************************************/
void PSThinBrace(float x1, float y1, float y2, float pointSize)
{
#ifdef _OSX_
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1-TB_OFFSET,y1)];
    [path relativeLineToPoint:NSMakePoint(-TB_DEPTH, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, y2 - y1)];
    [path relativeLineToPoint:NSMakePoint(TB_DEPTH, 0.0)];
    [path setLineWidth:THINBRACE_WIDTH];
    [path stroke];
#else
    PSsetlinewidth(THINBRACE_WIDTH);
    PSmoveto (x1-TB_OFFSET,y1);
    PSrlineto (-TB_DEPTH, 0.0);
    PSrlineto (0.0, y2 - y1);
    PSrlineto (TB_DEPTH, 0.0);
    PSstroke();
#endif
}
/*******************************************/
void PSThinBrace2(float x1, float y1, float y2, float pointSize)
{
#ifdef _OSX_
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1-TB_OFFSET,y1)];
    [path relativeLineToPoint:NSMakePoint(-TB_DEPTH, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, y2 - y1)];
    [path relativeLineToPoint:NSMakePoint(TB_DEPTH, 0.0)];
    [path setLineWidth:THINBRACE2_WIDTH];
    [path stroke];
#else
    PSsetlinewidth(THINBRACE2_WIDTH);
    PSmoveto (x1-TB_OFFSET,y1);
    PSrlineto (-TB_DEPTH, 0.0);
    PSrlineto (0.0, y2 - y1);
    PSrlineto (TB_DEPTH, 0.0);
    PSstroke();
#endif
}
/*******************************************/
void PSBrace(float x1, float y1, float y2, float pSize)
{
    float th = pSize / 8.0;
    float yDif;
    if (y1 > y2) {yDif = y2; y2 = y1; y1 = yDif;}
    yDif = (y2 - y1) + th*2;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x1 - th*2.0, y1 - th)];
    [path relativeLineToPoint:NSMakePoint(0.0, yDif)];
    [path relativeCurveToPoint:NSMakePoint(th*3.0, th*2.0)
                 controlPoint1:NSMakePoint(th, 0.0)
                 controlPoint2:NSMakePoint(th*2.0, th)];
    [path relativeLineToPoint:NSMakePoint(-th*2.0, -th*3.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, -(yDif - th*2.0))];
    [path relativeLineToPoint:NSMakePoint(th*2.0, -th*3.0)];
    [path relativeCurveToPoint:NSMakePoint(-th*3.0, th*2.0)
                 controlPoint1:NSMakePoint(-th, th)
                 controlPoint2:NSMakePoint(-th*2.0, th*2.0)];
    [path closePath];
    [path fill];
#else
    PSgsave();
    PSsetthinline();
    PSnewpath();
    PSmoveto(x1 - th*2.0, y1 - th);
    PSrlineto(0.0, yDif);
    PSrcurveto(th, 0.0, th*2.0, th, th*3.0, th*2.0);
    PSrlineto(-th*2.0, -th*3.0);
    PSrlineto(0.0, -(yDif - th*2.0));
    PSrlineto(th*2.0, -th*3.0);
    PSrcurveto(-th, th ,-th*2.0, th*2.0, -th*3.0, th*2.0);
    PSclosepath();
    PSfill();
    PSgrestore();
#endif
}
/****************************************/
void PSBraceEnd(float x1, float y1, float y2, float pSize)
{
    float th = pSize / 8.0;
    float yDif;
    if (y1 > y2) {yDif = y2; y2 = y1; y1 = yDif;}
    yDif = (y2 - y1) + th*2.0;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x1 - th*2.0, y1 - th)];
    [path relativeLineToPoint:NSMakePoint(0.0, yDif)];
    [path relativeCurveToPoint:NSMakePoint(-th*3.0, th*2.0)
                 controlPoint1:NSMakePoint(-th, 0.0)
                 controlPoint2:NSMakePoint(-th*2.0, th)];
    [path relativeLineToPoint:NSMakePoint(th*2, -th*3.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, -(yDif - th*2.0))];
    [path relativeLineToPoint:NSMakePoint(-th*2, -th*3.0)];
    [path relativeCurveToPoint:NSMakePoint(th*3.0, th*2.0)
                 controlPoint1:NSMakePoint(th, th)
                 controlPoint2:NSMakePoint(th*2.0, th*2.0)];
    [path closePath];
    [path fill];
#else
    PSgsave();
    PSsetthinline(0.25);
    PSnewpath();
    PSmoveto(x1 - th*2, y1 - th);
    PSrlineto(0.0, yDif);
    PSrcurveto(-th, 0.0, -th*2.0, th, -th*3.0, th*2.0);
    PSrlineto(th*2, -th*3.0);
    PSrlineto(0.0, -(yDif - th*2.0));
    PSrlineto(-th*2, -th*3.0);
    PSrcurveto(th, th ,th*2.0, th*2.0, th*3.0, th*2.0);
    PSclosepath();
    PSfill();
    PSgrestore();
#endif
}
/****************************************/
void PSSystemDivider(float x1, float y1, float x2, float pSize)
{
    float thick = pSize / 5.0;
    float len = x2 - x1;
    float h = (x2 - x1) / 2.0;
    float hThick = thick / 2.0;
#ifdef _OSX_
    NSBezierPath *path2;
    path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x1, y1 - (h / 2.0) - (thick * .85))];
    [path relativeLineToPoint:NSMakePoint(0.0, hThick)];
    [path relativeLineToPoint:NSMakePoint(len, h)];
    [path relativeLineToPoint:NSMakePoint(0.0, -thick)];
    [path relativeLineToPoint:NSMakePoint(-len, -h)];
    [path closePath];
    [path fill];
    path2 = [NSBezierPath bezierPath];	// should be done with reset....
    [path2 setLineWidth:0.25];
    [path2 moveToPoint:NSMakePoint(x1, y1 - (h / 2.0) + (thick * .85))];
    [path2 relativeLineToPoint:NSMakePoint(0.0, hThick)];
    [path2 relativeLineToPoint:NSMakePoint(len, h)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, -thick)];
    [path2 relativeLineToPoint:NSMakePoint(-len, -h)];
    [path2 closePath];
    [path2 fill];
#else
    PSsetlinewidth(0.25);
    PSnewpath();
    PSmoveto(x1, y1 - (h / 2.0) - (thick * .85));
    PSrlineto(0.0, hThick);
    PSrlineto(len, h);
    PSrlineto(0.0, -thick);
    PSrlineto(-len, -h);
    PSclosepath();
    PSfill();
    PSnewpath();
    PSmoveto(x1, y1 - (h / 2.0) + (thick * .85));
    PSrlineto(0.0, hThick);
    PSrlineto(len, h);
    PSrlineto(0.0, -thick);
    PSrlineto(-len, -h);
    PSclosepath();
    PSfill();
#endif
}
/****************************************/
void PSStaffButton (float x1, float y1, BOOL selected)
{
float x = khRound(x1 + 7.0);
float y = khRound(y1);
	if (selected) [[NSColor redColor] set];
    else [barlineColor set];
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x,y)];
    [path relativeLineToPoint:NSMakePoint(-4.5, -3.0)];
    [path relativeLineToPoint:NSMakePoint(-11.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0,6.0)];
    [path relativeLineToPoint:NSMakePoint(11.0,0.0)];
    [path relativeLineToPoint:NSMakePoint(4.5,-3.0)];
    [path closePath];
    [path fill];
#else
    PSgsave();
    PSnewpath();
    PSsetthinline();
    PSmoveto(x, y);
    PSrlineto(-4.5, -3.0);
    PSrlineto(-11.0, 0.0);
    PSrlineto(11.0,0.0);
    PSrlineto (4.5,-3.0);
    PSrlineto(x,y);
    PSclosepath();
    PSfill();
    PSgrestore();
#endif
}
/****************************************/
void PSBarlineButton (float x1, float y1, BOOL selected)
{
float x = khRound(x1);
float y = khRound(y1-9.0);
	if (selected) [[NSColor redColor] set];
    else [barlineColor set];
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x,y)];
    [path relativeLineToPoint:NSMakePoint(3.0,4.5)];
    [path relativeLineToPoint:NSMakePoint(0.0,15.0)];
    [path relativeLineToPoint:NSMakePoint(-6.0,0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0,-15.0)];
    [path relativeLineToPoint:NSMakePoint(3.0,-4.5)];
    [path closePath];
    [path fill];
#else
    PSgsave();
    PSnewpath();
    PSsetthinline();
    PSmoveto(x, y);
    PSrlineto(3.0,4.5);
    PSrlineto(0.0,11.0);
    PSrlineto(-6.0,0.0);
    PSrlineto(0.0,-11.0);
    PSrlineto(3.0,-4.5);
    PSclosepath();
    PSfill();
    PSgrestore();
#endif
}
/****************************************/
void PSSpineButton (float x1, float y1, BOOL selected)
{
float x = khRound(x1);
float y = khRound(y1-9.0);
	if (selected) [[NSColor redColor] set];
    else [spineColor set];
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x,y)];
    [path relativeLineToPoint:NSMakePoint(3.0,4.5)];
    [path relativeLineToPoint:NSMakePoint(0.0,11.0)];
    [path relativeLineToPoint:NSMakePoint(-6.0,0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0,-11.0)];
    [path relativeLineToPoint:NSMakePoint(3.0,-4.5)];
    [path closePath];
    [path fill];
#else
    PSgsave();
    PSnewpath();
    PSsetthinline();
    PSmoveto(x, y);
    PSrlineto(3.0,4.5);
    PSrlineto(0.0,11.0);
    PSrlineto(-6.0,0.0);
    PSrlineto(0.0,-11.0);
    PSrlineto(3.0,-4.5);
    PSclosepath();
    PSfill();
    PSgrestore();
#endif
}
/****************************************/
void PSsetthinline()
{
#ifdef _OSX_
#else
    PSsetlinewidth(0.25);
#endif
}
/****************************************/
void PSDrawBreve(float x1, float y1, float pSize)
{
    float w = pSize /  24.0 * 11.0;
    float h = pSize / 24.0 * 9.0;
    float mid = h / 2.0;
    float x = x1 - (w / 2.0);
    float y = y1 - (h / 2.0);
#ifdef _OSX_
    NSBezierPath *path2;
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 48.0];
    [path moveToPoint:NSMakePoint(x,y)];
    [path relativeLineToPoint:NSMakePoint(0.0, h)];
    [path relativeMoveToPoint:NSMakePoint(w, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, -h)];
    [path stroke];
    //    [path reset];	// not working yet JULY 6 /99
    path2 = [NSBezierPath bezierPath];
    [path2 setLineWidth:pSize / 12.0];
    [path2 moveToPoint:NSMakePoint(x, y1 - (mid/2.0))];
    [path2 relativeLineToPoint:NSMakePoint(w, 0.0)];
    [path2 relativeMoveToPoint:NSMakePoint(0.0, mid)];
    [path2 relativeLineToPoint:NSMakePoint(-w, 0.0)];
    [path2 stroke];
#else
    PSgsave();
    PSsetlinewidth(pSize / 48.0);
    PSmoveto(x, y);
    PSrlineto(0.0, h);
    PSrmoveto(w, 0.0);
    PSrlineto(0.0, -h);
    PSstroke();
    PSsetlinewidth(pSize / 12.0);
    PSmoveto(x1 - (w/2.0), y1 - (mid/2.0));
    PSrlineto(w, 0.0);
    PSrmoveto(0.0, mid);
    PSrlineto(-w, 0.0);
    PSstroke();
    PSgrestore();
#endif
}
/****************************************/
void PSConductor(float x1, float tStaff, float x2)
{
    float height = 90.0;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, tStaff)];
    [path relativeLineToPoint:NSMakePoint(0.0, height + 12.0)];
    [path relativeMoveToPoint:NSMakePoint(0.0, -12.0)];
    [path relativeLineToPoint:NSMakePoint(x2-x1, 0.0)];
    [path setLineWidth:0.5];
    [path stroke];
#else
    PSgsave();
    PSsetlinewidth(0.5);
    PSmoveto(x1, tStaff);
    PSrlineto(0.0, height + 12.0);
    PSrmoveto(0.0, -12.0);
    PSrlineto(x2-x1, 0.0);
    PSstroke();
    PSgrestore();
#endif
}
/****************************************/
void PSDrawHGuide(float pos, float height)
{
#ifdef _OSX_
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    CGContextSetShouldAntialias(ctx, 0);   // DISABLE FOR 10.1
    pos = ((float)(int)pos) + 0.5;
    path = [NSBezierPath bezierPath];
    [path setLineWidth:ANTIALIAS_WIDTH];
    [path moveToPoint:NSMakePoint(pos, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path stroke];
    CGContextSetShouldAntialias(ctx, 1);   // DISABLE FOR 10.1
#else
    PSsetlinewidth(0.25);
    PSmoveto(pos, 0.0);
    PSrlineto(0.0, height);
    PSstroke();
#endif
}
/****************************************/
void PSSimpleLine(float x1, float y1, float x2, float y2)
{
#ifdef _OSX_
    [NSBezierPath strokeLineFromPoint:NSMakePoint(x1, y1) toPoint:NSMakePoint(x2,y2)];
#else
    PSmoveto(x1, y1);
    PSlineto(x2, y2);
    PSstroke();
#endif
}
/****************************************/
void PSDrawVGuide(float pos, float width)
{
#ifdef _OSX_
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    CGContextSetShouldAntialias(ctx, 0);  // DISABLE FOR 10.1
    pos = ((float)(int)pos) + 0.5;
    path = [NSBezierPath bezierPath];
    [path setLineWidth:ANTIALIAS_WIDTH];
    [path moveToPoint:NSMakePoint(0.0, pos)];
    [path relativeLineToPoint:NSMakePoint(width, 0.0)];
    [path stroke];
    CGContextSetShouldAntialias(ctx, 1);  // DISABLE FOR 10.1
#else
    PSsetlinewidth(0.25);
    PSmoveto(0.0, pos);
    PSrlineto(width,0.0);
    PSstroke();
#endif
}

/****************************************/
/****************************************/
/******* NEED TO BE MODIFIED ************/
/****************************************/
// this were changed so that the brackets are in the sam location
#define BACK1 (pSize * .06)
#define BACK2 (pSize * .10)
/****************************************/
void PSBrackDSharp(float x1, float y1, float pSize)
{
    [NSApp setMusicFont:pSize * .8];
    placeMusicCharAt(CGDSharp, 1, x1 - BACK2, y1, pSize * .8);
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) {
        setScriabin(pSize*.8);
        placeScriabinCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
    else placeMusicCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
}

/******************************/
void PSBrackSharp(float x1, float y1, float pSize)
{
    [NSApp setMusicFont:pSize * .8];
    placeMusicCharAt(CGSharp, 1, x1 - BACK2, y1, pSize * .8);
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) {
		setScriabin(pSize*.8);  
        placeScriabinCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
    else placeMusicCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
}
/******************************/
void PSBrackNat(float x1, float y1, float pSize)
{
    [NSApp setMusicFont:pSize * .8];
    placeMusicCharAt(CGNatural, 1, x1 - BACK1, y1, pSize * .8);
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) {
		setScriabin(pSize*.8);
        placeScriabinCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
    else placeMusicCharAt(CGAccBracket, 5,x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
}
/******************************/
void PSBrackFlat(float x1, float y1, float pSize)
{
    [NSApp setMusicFont:pSize * .8];
    placeMusicCharAt(CGFlat, 1, x1 - BACK1, y1, pSize * .8);
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) {
		setScriabin(pSize*.8); 
        placeScriabinCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
    else placeMusicCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
}
/******************************/
void PSBrackDFlat(float x1, float y1, float pSize)
{
    [NSApp setMusicFont:pSize * .8];
    x1 -= (pSize * .1);	// move the entire image back
    placeMusicCharAt(CGDFlat, 1, x1 - BACK1, y1, pSize * .8);
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) {
		 setScriabin(pSize*.8);
        placeScriabinCharAt(CGAccBracketWide, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
    else placeMusicCharAt(CGAccBracketWide, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
 }
/******************************/
/******************************/
/******************************/
/******************************/
void PSBrackTQSharp(float x1, float y1, float pSize)
{
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) {
		setScriabin(pSize*.8);
        placeScriabinCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
    else {
        [NSApp setMusicFont:pSize * .8];
        placeMusicCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
	PSThreeQuarterSharp(x1 - BACK2, y1, pSize * .8);
}
/******************************/
void PSBrackQSharp(float x1, float y1, float pSize)
{
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) {
        setScriabin(pSize*.8);
        placeMusicCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
    else {
        [NSApp setMusicFont:pSize * .8];
        placeMusicCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
	PSQuarterSharp(x1 - BACK1, y1, pSize * .8);
}
/******************************/
void PSBrackQFlat(float x1, float y1, float pSize)
{
	[NSApp setMusicFont:pSize * .8];
    placeMusicCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
	PSQuarterFlat(x1 - BACK2, y1, pSize * .8);
}
/******************************/
void PSBrackTQFlat(float x1, float y1, float pSize)
{
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) {
		 setScriabin(pSize*.8);
         placeScriabinCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
    else {
        
        [NSApp setMusicFont:pSize * .8];
        placeMusicCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
	PSThreeQuarterFlat(x1, y1, pSize * .8);
}
/******************************/
void PSBrackQNatUp(float x1, float y1, float pSize)
{
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) {
        setScriabin(pSize*.8);
        placeScriabinCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
    else {
        [NSApp setMusicFont:pSize * .8];
        placeMusicCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
    PSQuarterNaturalUp(x1 - BACK1, y1, pSize * .8);
}
/******************************/
void PSBrackQNatDown(float x1, float y1, float pSize)
{
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT){
        setScriabin(pSize*.8);
        placeScriabinCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize);
    }
    else {
        [NSApp setMusicFont:pSize * .8];
        placeMusicCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize);
    }
    PSQuarterNaturalDown(x1 - BACK1, y1, pSize * .8);
}

/******************************/
/******************************/
void PSBrackSharpNat(float x1, float y1, float pSize)
{
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) {
		setScriabin(pSize*.8);   
        placeScriabinCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
    else {
        [NSApp setMusicFont:pSize * .8];
        placeMusicCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
    setScriabin(pSize*.8);
    placeScriabinCharAt(CGNatSharp, 1, x1 - BACK2, y1, pSize * .8);
}
/******************************/
void PSBrackNatNat(float x1, float y1, float pSize)
{
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) {
		setScriabin(pSize*.8);
        placeScriabinCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize *.8);
    }
    else {
        
        [NSApp setMusicFont:pSize * .8];
        placeMusicCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize);
    }
    setScriabin(pSize*.8);
    placeScriabinCharAt(CGNatSharp, 1, x1 - BACK2, y1, pSize);
 }
/******************************/
void PSBrackFlatNat(float x1, float y1, float pSize)
{
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) {
		setScriabin(pSize*.8);
        placeScriabinCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize *.8);
    }
    else {
        [NSApp setMusicFont:pSize * .8];
        placeMusicCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize *.8);
    }
    setScriabin(pSize*.8);
    placeScriabinCharAt(CGNatFlat, 1,  x1 - BACK1, y1, pSize);
}
/******************************/
void PSBrackDFlatNat(float x1, float y1, float pSize)
{
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) {
		 setScriabin(pSize*.8);  
        placeScriabinCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
    else {
        [NSApp setMusicFont:pSize * .8];
        placeMusicCharAt(CGAccBracket, 5, x1 - ACC_BRACK_OFFSETX, y1 - ACC_BRACK_OFFSETY, pSize * .8);
    }
    setScriabin(pSize*.8);
    x1 -= (pSize * .1);	
    placeScriabinCharAt(CGNatDFlat, 2,  x1 - BACK1, y1, pSize);
}
/******************************/
/******************************/
/******************************/
/******************************/
/******************************/
enum { QF1, QF3, QS1, QS3 };

void PSForceQuarterAcc(int whichOne, float x1, float y1, float pSize)
{
	setScriabin(pSize);
	switch (whichOne) {
		case QF1: 
			placeScriabinCharAt(CGQFlat, 1, x1, y1, pSize); break;
		case QF3: 
			placeScriabinCharAt(CGTQFlat, 1, x1, y1, pSize); break;
		case QS1: 
			placeScriabinCharAt(CGQSharp, 1, x1, y1, pSize); break;
		case QS3: 
			placeScriabinCharAt(CGTQSharp, 1, x1, y1, pSize); break;
	}
}
/******************************/
void PSQuarterNaturalUp(float x1, float y1, float pSize)
{
    setScriabin(pSize);
    placeScriabinCharAt(CGMartinQNatU, 1, x1 - (pSize * 0.01), y1, pSize);
}
/******************************/
void PSQuarterNaturalDown(float x1, float y1, float pSize)
{
    setScriabin(pSize);
    placeScriabinCharAt(CGMartinQNatD, 1, x1 - (pSize * 0.01), y1, pSize);
}

/******************************/
void PSQuarterFlat(float x1, float y1, float pSize)
{
	int type = [PREFS quarterToneType];
	setScriabin(pSize);
	if (type == 0) placeScriabinCharAt(CGQFlat, 1, x1, y1, pSize);
	else placeScriabinCharAt(CGMartinQFlatU, 1, x1 + (pSize * 0.02), y1, pSize);
}
/******************************/
void PSThreeQuarterFlat(float x1, float y1, float pSize)
{
	int type = [PREFS quarterToneType];
	setScriabin(pSize);
	if (type == 0) placeScriabinCharAt(CGTQFlat, 1, x1, y1, pSize);
    else placeScriabinCharAt(CGMartinQFlatD, 1, x1 - (pSize * 0.01), y1, pSize);
}
/******************************/
void PSQuarterSharp(float x1, float y1, float pSize)
{
	int type = [PREFS quarterToneType];
 	setScriabin(pSize);
	if (type == 0) placeScriabinCharAt(CGQSharp, 1, x1, y1, pSize);
    else placeScriabinCharAt(CGMartinQSharpD, 1, x1 - (pSize * 0.05), y1, pSize);
}
/******************************/
void PSThreeQuarterSharp(float x1, float y1, float pSize)
{
	int type = [PREFS quarterToneType];
	setScriabin(pSize);
	if (type == 0) placeScriabinCharAt(CGTQSharp, 1, x1, y1, pSize);
    else placeScriabinCharAt(CGMartinQSharpU, 1, x1 + (pSize * 0.05), y1, pSize);
}
/*******************************/
void PSAccArrowDown(float x1, float y1, float pSize)
{
	float lWidth = (pSize / 36.0);
	float pixel = (pSize / 24.0);
	NSBezierPath *path2;
	path = [NSBezierPath bezierPath];
	[path moveToPoint:NSMakePoint(x1,y1)];
	[path relativeMoveToPoint:NSMakePoint(0.0, 6.0 * pixel)];
	[path relativeLineToPoint:NSMakePoint(0.0, -8.0 * pixel)];
	[path setLineWidth:lWidth];
	[path stroke];
	path2 = [NSBezierPath bezierPath];	
	[path2 moveToPoint:NSMakePoint(x1, y1 - 2.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(-1.5 * pixel, 1.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(1.5 * pixel, -5.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(1.5 * pixel, 5.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(-1.5 * pixel, -1.0 * pixel)];
	[path2 closePath];
	[path2 setLineWidth:lWidth];
	[path2 fill];
}
/*******************************/
void PSAccArrowUp(float x1, float y1, float pSize)
{
	float lWidth = (pSize / 36.0);
	float pixel = (pSize / 24.0);
	NSBezierPath *path2;
	path = [NSBezierPath bezierPath];
	[path moveToPoint:NSMakePoint(x1,y1)];
	[path relativeMoveToPoint:NSMakePoint(0.0, -4.0 * pixel)];
	[path relativeLineToPoint:NSMakePoint(0.0, 8.0 * pixel)];
	[path setLineWidth:lWidth];
	[path stroke];
	path2 = [NSBezierPath bezierPath];	
	[path2 moveToPoint:NSMakePoint(x1, y1+4.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(-1.5 * pixel, -1.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(1.5 * pixel, 5.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(1.5 * pixel, -5.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(-1.5 * pixel, 1.0 * pixel)];
	[path2 closePath];
	[path2 setLineWidth:lWidth];
	[path2 fill];
}
/*******************************/
#define SM_EIGHT_ARROW_IN (pointSize * -0.01)
#define FLAT_EIGHT_ARROW_IN (pointSize * -0.03)
#define EIGHTH_ARROW_IN (pointSize * -.06)
#define TQS_EIGHTH_ARROW_IN (pointSize * -.12)
#define TQF_EIGHTH_ARROW_IN (pointSize * -.21)
#define NAT_EIGHTH_ARROW_IN (pointSize * .07)
/*******************************/
void PSEighthAcc(float xPos, float yPos, int accidental, float pointSize)
{
	switch (accidental) {
		case QSHARPU:		
			PSForceQuarterAcc(QS1, xPos + QSHARP_IN, yPos,  pointSize);
			PSAccArrowUp(xPos + SM_EIGHT_ARROW_IN, yPos, pointSize);
			break;
		case QSHARPD:
			PSForceQuarterAcc(QS1, xPos + QSHARP_IN, yPos,  pointSize);
			PSAccArrowDown(xPos + SM_EIGHT_ARROW_IN, yPos, pointSize);
			break;
		case SHARPU:
			placeMusicCharAt(CGSharp, 1, xPos + SHARP_IN, yPos, pointSize); 
			PSAccArrowUp(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case SHARPD:
			placeMusicCharAt(CGSharp, 1, xPos + SHARP_IN, yPos, pointSize); 
			PSAccArrowDown(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case TQSHARPU:			
			PSForceQuarterAcc(QS3, xPos + TQSHARP_IN, yPos,  pointSize);
			PSAccArrowUp(xPos + TQS_EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case TQSHARPD:
			PSForceQuarterAcc(QS3, xPos + TQSHARP_IN, yPos,  pointSize);
			PSAccArrowDown(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case NATU:
			placeMusicCharAt(CGNatural, 1, xPos + NAT_FLAT_IN, yPos, pointSize);
			PSAccArrowUp(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case NATD:
			placeMusicCharAt(CGNatural, 1, xPos + NAT_FLAT_IN, yPos, pointSize);
			PSAccArrowDown(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case QFLATU:			
			PSForceQuarterAcc(QF1, xPos + QFLAT_IN, yPos,  pointSize);
			PSAccArrowUp(xPos + FLAT_EIGHT_ARROW_IN, yPos, pointSize);
			break;
		case QFLATD:
			PSForceQuarterAcc(QF1, xPos + QFLAT_IN, yPos,  pointSize);
			PSAccArrowDown(xPos + FLAT_EIGHT_ARROW_IN, yPos, pointSize);
			break;
		case FLATU:
			placeMusicCharAt(CGFlat, 1, xPos + NAT_FLAT_IN, yPos, pointSize);
			PSAccArrowUp(xPos + FLAT_EIGHT_ARROW_IN, yPos, pointSize);
			break;
		case FLATD:
			placeMusicCharAt(CGFlat, 1, xPos + NAT_FLAT_IN, yPos, pointSize);
			PSAccArrowDown(xPos + FLAT_EIGHT_ARROW_IN, yPos, pointSize);
			break;
		case TQFLATU:			
			PSForceQuarterAcc(QF3, xPos + TQFLAT_IN, yPos,  pointSize);
			PSAccArrowUp(xPos + TQF_EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case TQFLATD:
			PSForceQuarterAcc(QF3, xPos + TQFLAT_IN, yPos,  pointSize);
			PSAccArrowDown(xPos + TQF_EIGHTH_ARROW_IN, yPos, pointSize);
			break;
        case NATARROWU:
            PSAccArrowUp(xPos + NAT_EIGHTH_ARROW_IN, yPos, pointSize);
            break;
        case NATARROWD:
            PSAccArrowDown(xPos + NAT_EIGHTH_ARROW_IN, yPos, pointSize);
            break;
	}
}
#define ACC_BRACK_X (pointSize * .3)
#define ACC_BRACK_XL (pointSize * .4)
#define ACC_BRACK_Y (pointSize / 4.5)
#define ACC_BRACK_X2 (pointSize * .25)
#define ACC_BRACK_ADJUST (pointSize * 0.05)
#define ACC_BRACK_RED 0.8
void PSBrackEighthAcc(float xPos, float yPos, int accidental, float pointSize)
{
	pointSize *= ACC_BRACK_RED;
	xPos -= ACC_BRACK_ADJUST;
	[NSApp setMusicFont:pointSize];
	if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT)
		setScriabin(pSize); 
	if (accidental == TQFLATU || accidental == TQFLATD) placeMusicCharAt(CGBrackStart, 1, xPos - ACC_BRACK_XL, yPos - ACC_BRACK_Y, pointSize);
	else placeMusicCharAt(CGBrackStart, 1, xPos - ACC_BRACK_X, yPos - ACC_BRACK_Y, pointSize);
	placeMusicCharAt(CGBrackEnd, 1, xPos + ACC_BRACK_X2, yPos - ACC_BRACK_Y, pointSize);
	switch (accidental) {
		case QSHARPU:			
			PSForceQuarterAcc(QS1, xPos + QSHARP_IN, yPos,  pointSize);
			PSAccArrowUp(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case QSHARPD:
			PSForceQuarterAcc(QS1, xPos + QSHARP_IN, yPos,  pointSize);
			PSAccArrowDown(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case SHARPU:
			placeMusicCharAt(CGSharp, 1, xPos + SHARP_IN, yPos, pointSize); 
			PSAccArrowUp(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case SHARPD:
			placeMusicCharAt(CGSharp, 1, xPos + SHARP_IN, yPos, pointSize); 
			PSAccArrowDown(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case TQSHARPU:			
			PSForceQuarterAcc(QS3, xPos + TQSHARP_IN, yPos,  pointSize);
			PSAccArrowUp(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case TQSHARPD:
			PSForceQuarterAcc(QS3, xPos + TQSHARP_IN, yPos,  pointSize);
			PSAccArrowDown(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case NATU:
			placeMusicCharAt(CGNatural, 1, xPos + NAT_FLAT_IN, yPos, pointSize);
			PSAccArrowUp(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case NATD:
			placeMusicCharAt(CGNatural, 1, xPos + NAT_FLAT_IN, yPos, pointSize);
			PSAccArrowDown(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case QFLATU:			
			PSForceQuarterAcc(QF1, xPos + QFLAT_IN, yPos,  pointSize);
			PSAccArrowUp(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case QFLATD:
			PSForceQuarterAcc(QF1, xPos + QFLAT_IN, yPos,  pointSize);
			PSAccArrowDown(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case FLATU:
			placeMusicCharAt(CGFlat, 1, xPos + NAT_FLAT_IN, yPos, pointSize);
			PSAccArrowUp(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case FLATD:
			placeMusicCharAt(CGFlat, 1, xPos + NAT_FLAT_IN, yPos, pointSize);
			PSAccArrowDown(xPos + EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case TQFLATU:			
			PSForceQuarterAcc(QF3, xPos + QFLAT_IN, yPos,  pointSize);
			PSAccArrowUp(xPos + TQF_EIGHTH_ARROW_IN, yPos, pointSize);
			break;
		case TQFLATD:
			PSForceQuarterAcc(QF3, xPos + QFLAT_IN, yPos,  pointSize);
			PSAccArrowDown(xPos + TQF_EIGHTH_ARROW_IN, yPos, pointSize);
			break;
        case NATARROWU:
            PSAccArrowUp(xPos + NAT_EIGHTH_ARROW_IN, yPos, pointSize);
            break;
        case NATARROWD:
            PSAccArrowDown(xPos + NAT_EIGHTH_ARROW_IN, yPos, pointSize);
            break;
	}
}
/*******************************/
#define LEDGER_WIDTH .5
#define LEDGER_WIDTH_2 .55
//#define LEDGER_LINE_WIDTH .03125
#define LEDGER_LINE_WIDTH .025

void PSDrawLedgersDown(float xPos, float yPos, float lineHeight, float yMax, float pSize, float sSize, int font)
{
    float ledgerWidth;
	if (font == ENGRAVER_FONT || font == OPUS_FONT || font == INKPEN_FONT || font == VIENNA_FONT || font == BROADWAY_FONT)
		ledgerWidth = pSize * LEDGER_WIDTH_2;
	else ledgerWidth = pSize * LEDGER_WIDTH;
    float liney1;
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    xPos -= (pSize *.1);
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        while (yMax <= yPos) {
            liney1 = (float)(int)(yPos) + 0.5;
            [path moveToPoint:NSMakePoint(xPos, liney1)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos -= lineHeight;
        }
		[path setLineWidth: .10];
		[path stroke];
        CGContextSetShouldAntialias(ctx, 1);  //Disable for
    }
    else {
        while (yMax <= yPos) {
            [path moveToPoint:NSMakePoint(xPos, yPos)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos -= lineHeight;
        }
        [path setLineWidth:sSize * LEDGER_LINE_WIDTH];  
        [path stroke];
    }
#else
    PSsetlinewidth(sSize * LEDGER_LINE_WIDTH);
    while (yMax <= yPos) {
        PSmoveto(xPos, yPos);
        PSrlineto(ledgerWidth, 0.0);
        yPos -= lineHeight;
    }
    PSstroke();
#endif
}
/*******************************/
void PSDrawLedgersUp(float xPos, float yPos, float lineHeight, float yMax, float pSize, float sSize, int font)
{
    float ledgerWidth;
	if (font == ENGRAVER_FONT || font == OPUS_FONT || font == INKPEN_FONT || font == VIENNA_FONT || font == BROADWAY_FONT)
		ledgerWidth = pSize * LEDGER_WIDTH_2;
	else ledgerWidth = pSize * LEDGER_WIDTH;
    float liney1;
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    xPos -= (pSize *.1);
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        while (yMax >= yPos) {
            liney1 = (float)(int)(yPos) + 0.5;
            [path moveToPoint:NSMakePoint(xPos, liney1)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos += lineHeight;
        }
		[path setLineWidth: .10];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        while (yMax >= yPos) {
            [path moveToPoint:NSMakePoint(xPos, yPos)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos += lineHeight;
        }
        [path setLineWidth:sSize * LEDGER_LINE_WIDTH];  
        [path stroke];
    }
#else
    PSsetlinewidth(sSize * LEDGER_LINE_WIDTH);
    while (yMax >= yPos) {
        PSmoveto(x1, y1);
        PSrlineto(ledgerWidth, 0.0);
        yPos += lineHeight;
    }
    PSstroke();
#endif
}
#define WIDE_LEDGER_WIDTH .7
void PSDrawWideLedgersDown(float xPos, float yPos, float lineHeight, float yMax, float pSize, float sSize)
{
    float ledgerWidth = pSize * WIDE_LEDGER_WIDTH;
    float liney1;
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    xPos -= (pSize *.1);
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        while (yMax <= yPos) {
            liney1 = (float)(int)(yPos) + 0.5;
            [path moveToPoint:NSMakePoint(xPos, liney1)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos -= lineHeight;
        }
		[path setLineWidth: .10];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);  //Disable for
   }
    else {
        while (yMax <= yPos) {
            [path moveToPoint:NSMakePoint(xPos, yPos)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos -= lineHeight;
        }
        [path setLineWidth:sSize * LEDGER_LINE_WIDTH];  
        [path stroke];
    }
#else
    PSsetlinewidth(sSize * LEDGER_LINE_WIDTH);
    while (yMax <= yPos) {
        PSmoveto(xPos, yPos);
        PSrlineto(ledgerWidth, 0.0);
        yPos -= lineHeight;
    }
    PSstroke();
#endif
}
/*******************************/
void PSDrawWideLedgersUp(float xPos, float yPos, float lineHeight, float yMax, float pSize, float sSize)
{
    float ledgerWidth = pSize * WIDE_LEDGER_WIDTH;
    float liney1;
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    xPos -= (pSize *.1);
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        while (yMax >= yPos) {
            liney1 = (float)(int)(yPos) + 0.5;
            [path moveToPoint:NSMakePoint(xPos, liney1)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos += lineHeight;
        }
		[path setLineWidth: .10];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
		
        while (yMax >= yPos) {
            [path moveToPoint:NSMakePoint(xPos, yPos)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos += lineHeight;
        }
        [path setLineWidth:sSize * LEDGER_LINE_WIDTH];  
        [path stroke];
    }
#else
    PSsetlinewidth(sSize * LEDGER_LINE_WIDTH);
    while (yMax >= yPos) {
        PSmoveto(x1, y1);
        PSrlineto(ledgerWidth, 0.0);
        yPos += lineHeight;
    }
    PSstroke();
#endif
}
/*******************************************/
#define MED_LEDGER_WIDTH_1 .55
#define MED_LEDGER_WIDTH_2 .59
#define MED_LEDGER_WIDTH_3 .65

void PSDrawMedLedgersDown(float xPos, float yPos, float lineHeight, float yMax, float pSize, float sSize, int font)
{
    float ledgerWidth;
	if (font == VIENNA_FONT) ledgerWidth = pSize * MED_LEDGER_WIDTH_1;
    else if (font == SCRIABIN_FONT || font == OLDSCRIABIN_FONT || font == SWING_FONT || font == SONATA_FONT || font == SONATASTD_FONT
             || font == PETRUCCI_FONT) ledgerWidth = pSize * MED_LEDGER_WIDTH_2;
    else ledgerWidth = pSize * MED_LEDGER_WIDTH_3;
    float liney1;
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    xPos -= (pSize *.1);
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        while (yMax <= yPos) {
            liney1 = (float)(int)(yPos) + 0.5;
            [path moveToPoint:NSMakePoint(xPos, liney1)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos -= lineHeight;
        }
		[path setLineWidth: .10];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);  //Disable for
    }
    else {
        while (yMax <= yPos) {
            [path moveToPoint:NSMakePoint(xPos, yPos)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos -= lineHeight;
        }
        [path setLineWidth:sSize * LEDGER_LINE_WIDTH];  
        [path stroke];
    }
#else
    PSsetlinewidth(sSize * LEDGER_LINE_WIDTH);
    while (yMax <= yPos) {
        PSmoveto(xPos, yPos);
        PSrlineto(ledgerWidth, 0.0);
        yPos -= lineHeight;
    }
    PSstroke();
#endif
}
/*******************************/
void PSDrawMedLedgersUp(float xPos, float yPos, float lineHeight, float yMax, float pSize, float sSize, int font)
{
    float ledgerWidth;
	if (font == VIENNA_FONT) ledgerWidth = pSize * MED_LEDGER_WIDTH_1;
    else if (font == SCRIABIN_FONT || font == OLDSCRIABIN_FONT || font == SWING_FONT || font == SONATA_FONT || font == SONATASTD_FONT
             || font == PETRUCCI_FONT) ledgerWidth = pSize * MED_LEDGER_WIDTH_2;
    else ledgerWidth = pSize * MED_LEDGER_WIDTH_3;
    float liney1;
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    xPos -= (pSize *.1);
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        while (yMax >= yPos) {
            liney1 = (float)(int)(yPos) + 0.5;
            [path moveToPoint:NSMakePoint(xPos, liney1)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos += lineHeight;
        }
		[path setLineWidth: .10];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
		
        while (yMax >= yPos) {
            [path moveToPoint:NSMakePoint(xPos, yPos)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos += lineHeight;
        }
        [path setLineWidth:sSize * LEDGER_LINE_WIDTH];  
        [path stroke];
    }
#else
    PSsetlinewidth(sSize * LEDGER_LINE_WIDTH);
    while (yMax >= yPos) {
        PSmoveto(x1, y1);
        PSrlineto(ledgerWidth, 0.0);
        yPos += lineHeight;
    }
    PSstroke();
#endif
}

/*******************************************/
void placeMusicCharInContext(CGContextRef cgContext, CGGlyph buffer[], size_t len, float xPos, float yPos, float pSize)
{
/*    float offX = 0.0;
    float offY = 0.0;
    int wFont = [NSApp musicFont];
	if (wFont == SCRIABIN_FONT || wFont == OLDSCRIABIN_FONT || wFont == SONATA_FONT || wFont == SONATASTD_FONT) {}
    else  {
		offY = masterYOffset[buffer[0]];
        if (offY != 0.0) offY = offY * pSize / 24.0;
        offX = masterXOffset[buffer[0]];
        if (offX != 0.0) offX = offX * pSize / 24.0;
    }
    CGContextShowGlyphsAtPoint(cgContext, xPos+offX, yPos+offY, buffer, len);  
 */
}
/*******************************************/
void drawMusicInContext(CGContextRef cgContext, const CGGlyph buffer[], size_t len, float xPos, float yPos, float pSize)
{
//   CGContextShowGlyphsAtPoint(cgContext, xPos, yPos, buffer, len);
}
/*******************************************/
void placeMusicCharAt(CGGlyph buffer[], size_t len, float xPos, float yPos, float pSize)
{
    float offX = 0.0;
    float offY = 0.0;
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] graphicsPort];
    int wFont = [NSApp musicFont];
    if (wFont == SCRIABIN_FONT) {
        if (buffer[0] == SCR_eFlagDown || buffer[0] == SCR_sFlagDown) offY = pSize *-.2;
    }
    else if (wFont == OLDSCRIABIN_FONT) {
        if (buffer[0] == OLDSCR_eFlagDown || buffer[0] == OLDSCR_sFlagDown) offY = pSize *-.2;
    }
	else if (wFont == SONATA_FONT || wFont == SONATASTD_FONT) {}
    else  {
        offY = masterYOffset[buffer[0]];
        if (offY != 0.0) offY = offY * pSize / 24.0;
        offX = masterXOffset[buffer[0]];
        if (offX != 0.0) offX = offX * pSize / 24.0;
    }
    xPos += offX;
    yPos += offY;
    CGPoint positions[len];
    CGSize advances[len];
    
    NSFont *font = [NSApp passMusicFont];
    CGFontRef cFont = CTFontCopyGraphicsFont((CTFontRef)font, nil);
    
    CTFontGetAdvancesForGlyphs((CTFontRef)font, kCTFontDefaultOrientation, buffer, advances, len);
    for (NSInteger i = 0; i < len; ++i) {
        positions[i] = CGPointMake(xPos, yPos);
        CGSize advance = advances[i];
        xPos += advance.width;
        yPos += advance.height;
    }
    CGContextSaveGState(cgContext);
    CGContextSetFont(cgContext, cFont);
    CGContextSetFontSize(cgContext, [font pointSize]);
    CGContextSetTextMatrix( cgContext, CGAffineTransformIdentity);
    CGContextShowGlyphsAtPositions(cgContext, buffer, positions, len);
    CGContextRestoreGState(cgContext);
}
/*******************************************/
void placeOpusCharAt(CGGlyph buffer[], size_t len, float xPos, float yPos, float pSize)
{
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] graphicsPort];
    NSFont *font;
    
    CGPoint positions[len];
    CGSize advances[len];
    int wFont = [NSApp musicFont];
    if (wFont == OPUS_FONT)
         font = [NSFont fontWithName:@"OpusText" size:pSize/1.8];
    else if (wFont == INKPEN_FONT)
        font = [NSFont fontWithName:@"Inkpen2Text" size:pSize/1.8];
    else return;
    CGFontRef cFont = CTFontCopyGraphicsFont((CTFontRef)font, nil);
    
    CTFontGetAdvancesForGlyphs((CTFontRef)font, kCTFontDefaultOrientation, buffer, advances, len);
    for (NSInteger i = 0; i < len; ++i) {
        positions[i] = CGPointMake(xPos, yPos);
        CGSize advance = advances[i];
        xPos += advance.width;
        yPos += advance.height;
    }
  
    CGContextSaveGState(cgContext);
    CGContextSetFont(cgContext, cFont);
    CGContextSetFontSize(cgContext, [font pointSize]);
    CGContextSetTextMatrix( cgContext, CGAffineTransformIdentity);
    CGContextShowGlyphsAtPositions(cgContext, buffer, positions, len);
    CGContextRestoreGState(cgContext);
}
void placeScriabinCharAt(CGGlyph buffer[], size_t len, float xPos, float yPos, float pSize)
{
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] graphicsPort];
    NSFont *font = [NSFont fontWithName:@"Scriabin" size:pSize];

    CGPoint positions[len];
    CGSize advances[len];
    CGFontRef cFont = CTFontCopyGraphicsFont((CTFontRef)font, nil);
    
    CTFontGetAdvancesForGlyphs((CTFontRef)font, kCTFontDefaultOrientation, buffer, advances, len);
    for (NSInteger i = 0; i < len; ++i) {
        positions[i] = CGPointMake(xPos, yPos);
        CGSize advance = advances[i];
        xPos += advance.width;
        yPos += advance.height;
    }
    
    CGContextSaveGState(cgContext);
    CGContextSetFont(cgContext, cFont);
    CGContextSetFontSize(cgContext, [font pointSize]);
    CGContextSetTextMatrix( cgContext, CGAffineTransformIdentity);
    CGContextShowGlyphsAtPositions(cgContext, buffer, positions, len);
    CGContextRestoreGState(cgContext);
 }
/*******************************************/
void placeCharAt(char *str, float xPos, float yPos, NSFont *font)
{
#ifdef NA_VERSION_3  // try this....
    yPos -= [font pointSize] * .15;
 	xPos += 0.0;
#elif NA_VERSION_2  // thy this....
	yPos += [font pointSize] * .1;
	xPos += 0.0;
#else 
	yPos -= [font pointSize] * .25;
	xPos += [font pointSize] * .1;
#endif
#ifdef _OSX_
	CGContextRef  cgContext = [[NSGraphicsContext currentContext] graphicsPort];
	CGContextSaveGState(cgContext);
	CGContextSetTextMatrix( cgContext, CGAffineTransformIdentity);
	CGContextSetTextDrawingMode (cgContext, kCGTextFill);
    NSString *drawString = [NSString stringWithCString:str encoding:NSASCIIStringEncoding];
    NSPoint pos = NSMakePoint(xPos, yPos);
    [drawString drawAtPoint:pos withAttributes:@{NSFontAttributeName:font}];
 	CGContextRestoreGState(cgContext);
#else
    PSmoveto(xPos, yPos);
    PSshow(string);
#endif
}
/*******************************************/
/*******************************************/
void placeColourCharAt(char *str, float xPos, float yPos, NSFont *font, NSColor *color)
{
#ifdef NA_VERSION_3  // try this....
    yPos -= [font pointSize] * .15;
    xPos += 0.0;
#elif NA_VERSION_2  // thy this....
    yPos += [font pointSize] * .1;
    xPos += 0.0;
#else
    yPos -= [font pointSize] * .25;
    xPos += [font pointSize] * .1;
#endif
#ifdef _OSX_
    
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] graphicsPort];
    CGContextSaveGState(cgContext);
    CGContextSetTextMatrix( cgContext, CGAffineTransformIdentity);
    CGContextSetTextDrawingMode (cgContext, kCGTextFill);
    NSString *drawString = [NSString stringWithCString:str encoding:NSASCIIStringEncoding];
    NSPoint pos = NSMakePoint(xPos, yPos);
    [drawString drawAtPoint:pos withAttributes:@{NSFontAttributeName:font,NSForegroundColorAttributeName:color}];
    
    
    //    NSDictionary *attributes = [NSDictionary dictionaryWithObject:color forKey:NSForegroundColorAttributeName];
    CGContextRestoreGState(cgContext);
#else
    PSmoveto(xPos, yPos);
    PSshow(string);
#endif
}
/*******************************************/

/***********************************/
/***********************************/
/***********************************/
//#include "GlyphDrawing.h"


void placeColouredStringAt(NSString *str, float xPos, float yPos, NSFont *font, NSColor *colour)
{
    
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    NSDictionary* fontAttrs = [NSDictionary dictionaryWithObjectsAndKeys:
                               colour, NSForegroundColorAttributeName,
                               font, NSFontAttributeName,
                               nil];
    CGContextSaveGState(ctx);
    [str drawAtPoint:NSMakePoint(xPos, yPos) withAttributes:fontAttrs];
    CGContextRestoreGState(ctx);
    CGContextSetTextMatrix(ctx, CGAffineTransformIdentity);
}
    
    
/*
 CGContextRef  cgContext = [[NSGraphicsContext currentContext] graphicsPort];
	CGContextSaveGState(cgContext);
	CGContextSetTextMatrix( cgContext, CGAffineTransformIdentity);
	CGContextSelectFont(cgContext, [[font fontName] UTF8String], [font pointSize], NSASCIIStringEncoding);
	CGContextSetTextDrawingMode (cgContext, kCGTextFill);

	
    CGContextShowGlyphsAtPoint(cgContext, xPos, yPos, glyphs, [str length]);
   
    
    CGContextShowTextAtPoint(cgContext, xPos, yPos, str, strlen(str));
	CGContextRestoreGState(cgContext);
    
    

	int i;
	CGFontRef fontref = 0;
	CGGlyph glyphs[1024];
	yPos += [font pointSize] * .1;
	xPos += 0.0;
	[colour set];
#ifdef _OSX_
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] graphicsPort];
	CGContextSaveGState(cgContext);
	CGContextSetTextMatrix(cgContext, CGAffineTransformIdentity);
    fontref = CGFontCreateWithFontName((CFStringRef)[font fontName]);
	if (fontref) {
		CGContextSetFont(cgContext, fontref);
		CGContextSetFontSize(cgContext,[font pointSize]);
	}	
	
	CGContextSetTextDrawingMode (cgContext, kCGTextFill); 

    NSTextView *textView;
    NSLayoutManager *layoutManager;
	textView = [[NSTextView alloc] initWithFrame:NSMakeRect(0.0f,0.0f,128.0f,128.0f)];
    layoutManager = [textView layoutManager];
   	
 //   [textView setFont:font];
	if (str) {
	
		[textView setString:str];
		[font set];
		for(i = 0; i < [str length]; i++) {
			glyphs[i] = [layoutManager glyphAtIndex:i];
		}
		CGContextShowGlyphsAtPoint(cgContext, xPos, yPos, glyphs, [str length]);
	}
	[textView release];
	
	//	CGContextShowTextAtPoint(cgContext, xPos, yPos, str, strlen(str));
	CGContextRestoreGState(cgContext);

#else
    [color set];
    PSmoveto(xPos, yPos);
    PSshow(string);
#endif 
}
*/

/***********************************/
void placeColouredCharAt(char *str, float xPos, float yPos, NSFont *font, NSColor *colour)
{
#ifdef NA_VERSION_3  // thy this....
	yPos += [font pointSize] * .1;
	xPos += 0.0;
#elif NA_VERSION_2  // thy this....
	yPos += [font pointSize] * .1;
	xPos += 0.0;
#else 
	yPos -= [font pointSize] * .25;
	xPos += [font pointSize] * .1;
#endif
 	[colour set];
#ifdef _OSX_
    
    CGContextRef  ctx = [[NSGraphicsContext currentContext] graphicsPort];
    NSDictionary* fontAttrs = [NSDictionary dictionaryWithObjectsAndKeys:
                               colour, NSForegroundColorAttributeName,
                               font, NSFontAttributeName,
                               nil];
    NSString *string = [NSString stringWithCString:str encoding:NSASCIIStringEncoding];
    CGContextSaveGState(ctx);
    [string drawAtPoint:NSMakePoint(xPos, yPos) withAttributes:fontAttrs];
    CGContextRestoreGState(ctx);
    CGContextSetTextMatrix(ctx, CGAffineTransformIdentity);
/*
	CGContextRef  cgContext = [[NSGraphicsContext currentContext] graphicsPort];
	CGContextSaveGState(cgContext);
	CGContextSetTextMatrix(cgContext, CGAffineTransformIdentity);
	CGContextSetRGBFillColor (cgContext, [colour redComponent], [colour greenComponent], [colour blueComponent], [colour alphaComponent]);
    
    CGContextSetTextDrawingMode (cgContext, kCGTextFill);
    NSString *drawString = [NSString stringWithCString:str encoding:NSASCIIStringEncoding];
    NSPoint pos = NSMakePoint(xPos, yPos);
    [drawString drawAtPoint:pos withAttributes:@{NSFontAttributeName:font}];
 */
    
//    CGFontRef cFont = CTFontCopyGraphicsFont((CTFontRef)font, nil);
//    CGContextSetFont(cgContext, cFont);
//    CGContextSetFontSize(cgContext, [font pointSize]);
//    CGContextSetTextDrawingMode (cgContext, kCGTextFill);
//	  CGContextShowTextAtPoint(cgContext, xPos, yPos, str, strlen(str));
//	CGContextRestoreGState(cgContext);
#else
    [color set];
    PSmoveto(xPos, yPos);
    PSshow(str);
#endif  
}
/*
 
 CFStringRef family = CFStringCreateWithCString(kCFAllocatorDefault,
												[[font fontName] cString],
												kCFStringEncodingMacRoman);
 ATSFontRef atsfont = ATSFontFindFromPostScriptName(family, kATSOptionFlagsDefault);
 CFRelease(family);
 if (atsfont)
 fontref = CGFontCreateWithPlatformFont((void*)&atsfont);
 else
 fontref = 0;
 lastFontName = [font fontName];
 lastFontSize = [font pointSize];
    }
 if (fontref) {
	 CGContextSetFont(gcontext, fontref);
	 CGContextSetFontSize(gcontext,[font pointSize]);
 } else {
	 CGContextSelectFont (gcontext, "Monaco",[font pointSize],NSASCIIStringEncoding);      
 }
 
 CGAffineTransform tf = CGAffineTransformMakeScale(1.0,-1.0);
 CGContextSetTextMatrix(gcontext,tf);
 
#ifdef MAC_OS_X_VERSION_10_3
 CGGlyph *cglyph = glyphStorage->cglyphs;
 int len = glyphStorage->maxGlyph;
 for (i=0; i<len; i++, cglyph++, px+=w)
 CGContextShowGlyphsAtPoint(gcontext, px,py, cglyph, 1);
*/ 
/*******************************************/
#define THIN_GLISS_WIDTH (pSize / 48)
#define MEDIUM_GLISS_WIDTH (pSize / 24)
#define THICK_GLISS_WIDTH (pSize / 12)
/*******************************************/
void PSGlissNote(int type, float xStart, float yStart, float xEnd, float yEnd, float pSize, int glissLineType)
{
    int font = [NSApp musicFont];
    switch (type) {
        case NO_GLISS_TYPE: break;
        case THIN_GLISS:
            PSDrawLinePath(xStart, yStart, xEnd, yEnd, THIN_GLISS_WIDTH, glissLineType); break;
        case MEDIUM_GLISS:
            PSDrawLinePath(xStart, yStart, xEnd, yEnd, MEDIUM_GLISS_WIDTH, glissLineType); break;
        case THICK_GLISS:
            PSDrawLinePath(xStart, yStart, xEnd, yEnd, THICK_GLISS_WIDTH, glissLineType); break;
        case THIN_WIGGLE_GLISS:
            PSGliss(xStart, yStart, xEnd, yEnd, pSize*.75, font); break;
        case THICK_WIGGLE_GLISS:
            PSGliss(xStart, yStart, xEnd, yEnd, pSize*1.5, font); break;
        case THIN_DOTTED_GLISS:
            PSSetDotted(pSize);
            PSDrawLinePath(xStart, yStart, xEnd, yEnd, THIN_GLISS_WIDTH, glissLineType);
            PSSetSolid(pSize);
            break;
       case THICK_DOTTED_GLISS:
            PSSetDotted(pSize*1.5);
            PSDrawLinePath(xStart, yStart, xEnd, yEnd, MEDIUM_GLISS_WIDTH, glissLineType);
            PSSetSolid(pSize);
            break;
        case DOTTED_GLISS:
            PSSetDotted(pSize * 0.5);
            PSDrawLinePath(xStart, yStart, xEnd, yEnd, THIN_GLISS_WIDTH, glissLineType);
            PSSetSolid(pSize);
            break;
    }
}
/*******************************************/
void PSDrawLinePath(float xStart, float yStart, float xEnd,float yEnd, float lWidth, int glissLineType)
{
    path = [NSBezierPath bezierPath];
	
	switch(glissLineType) {
		case 0:
			[path setLineWidth:lWidth];
			[path moveToPoint:NSMakePoint(xStart, yStart)];
			[path lineToPoint:NSMakePoint(xEnd, yEnd)];
			[path stroke];
			break;
		case 1:
			[path setLineWidth:lWidth];
			[path moveToPoint:NSMakePoint(xStart, yStart)];
			[path curveToPoint:NSMakePoint(xEnd, yEnd)
				controlPoint1:NSMakePoint((xStart+xEnd) / 2.0, yStart)
				controlPoint2:NSMakePoint(xEnd, (yStart+yEnd) / 2.0)];				
			[path stroke];
			break;
		case 2:
			[path setLineWidth:lWidth];
			[path moveToPoint:NSMakePoint(xStart, yStart)];
			[path curveToPoint:NSMakePoint(xEnd, yEnd)
				 controlPoint1:NSMakePoint(((xEnd-xStart) * .75) + xStart, yStart)
				 controlPoint2:NSMakePoint(xEnd, ((yEnd-yStart) * .25) + yStart)];				
			[path stroke];
			break;
		case 3:
			[path setLineWidth:lWidth];
			[path moveToPoint:NSMakePoint(xStart, yStart)];
			[path curveToPoint:NSMakePoint(xEnd, yEnd)
				 controlPoint1:NSMakePoint(xEnd, yStart)
				 controlPoint2:NSMakePoint(xEnd, yStart)];				
			[path stroke];
			break;
		default:
			drawLineWithWidth(xStart, yStart, xEnd, yEnd, lWidth); break;
	}
}
/*******************************************/
void PSBerioFlagBelow(float x1, float y1, float pSize, int numBeams)
{
    register int i;
    float height = [NSApp beamThickness] * pSize;
    float bDistance = [NSApp beamSpacing] * pSize;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    for (i = 0; i < numBeams; i++) {
        [path moveToPoint:NSMakePoint(x1, y1)];
        [path relativeLineToPoint:NSMakePoint(pSize*.275, pSize*.2)];
        [path relativeLineToPoint:NSMakePoint(0.0, height)];
        [path relativeLineToPoint:NSMakePoint(pSize*-.275, pSize*-.2)];
        [path relativeLineToPoint:NSMakePoint(0.0, -height)];
        y1 += bDistance;
    }
    [path closePath];
    [path fill];
#else
    PSnewpath();
    PSsetlinewidth(.25);
    for (i = 0; i < numBeams; i++) {
        PSmoveto(x1,y1);
        PSrlineto(pSize*.275, pSize*.2);
        PSrlineto(0.0, height);
        PSrlineto(pSize*-.275, pSize*-.2);
        PSrlineto(0.0, -height);
        y1 += bDistance;
    }
    PSclosepath();
    PSfill();
#endif
}
/*******************************************/
void PSBerioFlagAbove(float x1, float y1, float pSize, int numBeams)
{
    register int i;
    float height = [NSApp beamThickness] * pSize;
    float bDistance = [NSApp beamSpacing] * pSize;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    for (i = 0; i < numBeams ; i++) {
        [path moveToPoint:NSMakePoint(x1, y1)];
        [path relativeLineToPoint:NSMakePoint(pSize*.275, pSize*-.2)];
        [path relativeLineToPoint:NSMakePoint(0.0, -height)];
        [path relativeLineToPoint:NSMakePoint(pSize*-.275, pSize*.2)];
        [path relativeLineToPoint:NSMakePoint(0.0, height)];
        y1 -= bDistance;
    }
    [path closePath];
    [path fill];
#else
    PSnewpath();
    PSsetlinewidth(.25);
    for (i = 0; i < numBeams; i++) {
        PSmoveto(x1,y1);
        PSrlineto(pSize*.275, pSize*-.2);
        PSrlineto(0.0, -height);
        PSrlineto(pSize*-.275, pSize*.2);
        y1 -= bDistance;
    }
    PSrlineto(0.0, height);
    PSclosepath();
    PSfill();
#endif
}
/****************************************/
void PSDrawFermataSmall(float x1, float y1, float pSize, int type)
{
    float hWidth = pSize * 7.0 / 24.0;
    float height = pSize * 6.0 / 24.0;
    float dotRadius = pSize * 1.3 / 24.0;
    float dotWidth = dotRadius*2.0;
    if (type == FERMATA_ABOVE) {
        y1 +=(pSize/12.0);
        path = [NSBezierPath bezierPath];
        [path appendBezierPathWithOvalInRect:NSMakeRect(x1-dotRadius,y1-dotRadius,dotWidth, dotWidth)];
        [path closePath];
        [path fill];
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 8.0];
        [path moveToPoint:NSMakePoint(x1-hWidth,y1+height)];
        [path relativeLineToPoint:NSMakePoint(hWidth*2.0, 0.0)];
        [path stroke];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1-hWidth,y1+height+(pSize / 16.0))];
        [path relativeLineToPoint:NSMakePoint(0.0, -(height+(pSize / 12.0)))];
        [path moveToPoint:NSMakePoint(x1+hWidth,y1+height+(pSize / 16.0))];
        [path relativeLineToPoint:NSMakePoint(0.0, -(height+(pSize / 12.0)))];
        [path stroke];
    }
    else {
         y1 -=(pSize/12.0);
        path = [NSBezierPath bezierPath];
        [path appendBezierPathWithOvalInRect:NSMakeRect(x1-dotRadius,y1-dotRadius,dotWidth, dotWidth)];
        [path closePath];
        [path fill];
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 8.0];
        [path moveToPoint:NSMakePoint(x1-hWidth,y1-height)];
        [path relativeLineToPoint:NSMakePoint(hWidth*2.0, 0.0)];
        [path stroke];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1-hWidth,y1-height-(pSize / 16.0))];
        [path relativeLineToPoint:NSMakePoint(0.0, height+(pSize / 12.0))];
        [path moveToPoint:NSMakePoint(x1+hWidth,y1-height-(pSize / 16.0))];
        [path relativeLineToPoint:NSMakePoint(0.0, height+(pSize / 12.0))];
        [path stroke];
    }  
}
/****************************************/
void PSDrawFermataLarge(float x1, float y1, float pSize, int type)
{
    float hWidth = pSize * 9.0 / 24.0;
    float height = pSize * 6.0 / 24.0;
    float dotRadius = pSize * 1.5 / 24.0;
    float dotWidth = dotRadius*2.0;
    if (type == FERMATA_ABOVE) {
        y1 +=(pSize/12.0);
        path = [NSBezierPath bezierPath];
        [path appendBezierPathWithOvalInRect:NSMakeRect(x1-dotRadius,y1-dotRadius,dotWidth, dotWidth)];
        [path closePath];
        [path fill];
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 6.0];
        [path moveToPoint:NSMakePoint(x1-hWidth,y1+height)];
        [path relativeLineToPoint:NSMakePoint(hWidth*2.0, 0.0)];
        [path stroke];
        [path setLineWidth:pSize / 24.0];
        [path moveToPoint:NSMakePoint(x1-hWidth,y1+height+(pSize / 12.0))];
        [path relativeLineToPoint:NSMakePoint(0.0, -(height+(pSize / 8.0)))];
        [path moveToPoint:NSMakePoint(x1+hWidth,y1+height+(pSize / 12.0))];
        [path relativeLineToPoint:NSMakePoint(0.0, -(height+(pSize / 8.0)))];
        [path stroke];
    }
    else {
         y1 -=(pSize/12.0);
        path = [NSBezierPath bezierPath];
        [path appendBezierPathWithOvalInRect:NSMakeRect(x1-dotRadius,y1-dotRadius,dotWidth, dotWidth)];
        [path closePath];
        [path fill];
        path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 6.0];
        [path moveToPoint:NSMakePoint(x1-hWidth,y1-height)];
        [path relativeLineToPoint:NSMakePoint(hWidth*2.0, 0.0)];
        [path stroke];
        [path setLineWidth:pSize / 24.0];
        [path moveToPoint:NSMakePoint(x1-hWidth,y1-height-(pSize / 12.0))];
        [path relativeLineToPoint:NSMakePoint(0.0, height+(pSize / 8.0))];
        [path moveToPoint:NSMakePoint(x1+hWidth,y1-height-(pSize / 12.0))];
        [path relativeLineToPoint:NSMakePoint(0.0, height+(pSize / 8.0))];
        [path stroke];
    }   
}
/****************************************/
void PSFermSlash(float x1, float y1, float pSize)
{
    x1 -= (pSize / 8.0);
    y1 -= (pSize / 8.0);
    path = [NSBezierPath bezierPath];
    [path setLineWidth:(pSize / 18.0)];
    [path moveToPoint:NSMakePoint(x1,y1)];
    [path relativeLineToPoint:NSMakePoint(pSize/4.0, pSize/ 2.0)];
    [path relativeMoveToPoint:NSMakePoint(pSize/-12.0, pSize/-2.0)];
    [path relativeLineToPoint:NSMakePoint(pSize/4.0, pSize/ 2.0)];
    [path stroke];
}
/****************************************/
void PSShiftLeft (float midX, float midY)
{
    NSBezierPath *path2;
    midX -= 9.0;
    [[NSColor redColor] set];
    path = [NSBezierPath bezierPath];
    [path setLineWidth:1.0];
    [path moveToPoint:NSMakePoint(midX,midY)];
    [path relativeLineToPoint:NSMakePoint(3.0, 3.0)];
    [path relativeLineToPoint:NSMakePoint(14.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, -6.0)];
    [path relativeLineToPoint:NSMakePoint(-14.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(-3.0, 3.0)];
    [path closePath];
    [path stroke];
    [[NSColor blackColor] set];
    path2 = [NSBezierPath bezierPath];
    [path2 setLineWidth:1.0];
    [path2 moveToPoint:NSMakePoint(midX+7,midY)];
    [path2 relativeLineToPoint:NSMakePoint(4.0, 0.0)];
    [path2 moveToPoint:NSMakePoint(midX+9,midY-2)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 4.0)];
    [path2 stroke];
}
/************/
void PSShiftRight (float midX, float midY)
{
    NSBezierPath *path2;
    midX += 9.0;
    [[NSColor redColor] set];
    path = [NSBezierPath bezierPath];
    [path setLineWidth:1.0];
    [path moveToPoint:NSMakePoint(midX,midY)];
    [path relativeLineToPoint:NSMakePoint(-3.0, 3.0)];
    [path relativeLineToPoint:NSMakePoint(-14.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, -6.0)];
    [path relativeLineToPoint:NSMakePoint(14.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(3.0, 3.0)];
    [path closePath];
    [path stroke];
    [[NSColor blackColor] set];
    path2 = [NSBezierPath bezierPath];
    [path2 setLineWidth:1.0];
    [path2 moveToPoint:NSMakePoint(midX-11,midY)];
    [path2 relativeLineToPoint:NSMakePoint(4.0, 0.0)];
    [path2 stroke];
}
/************/
/******************************/
void PSStrum(float x1,float y1, float pSize)
{
    float width = pSize /2.4;
    float height = pSize * 7.0 / 24.0;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 32.0];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(width, width)];
    [path relativeLineToPoint:NSMakePoint(0.0, -height)];
    [path relativeLineToPoint:NSMakePoint(-width, -width)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path closePath];
    [path fill];
#else
    PSnewpath();
    PSmoveto(x1, y1);
    PSrlineto(width, width);
    PSrlineto(0.0, -height);
    PSrlineto(-width,-width);
    PSrlineto(0.0, -height);
    PSsetlinewidth(pSize / 32.0);
    PSclosepath();
    PSfill();
#endif
}
/******************************/
void PSStrumD(float x1,float y1, float pSize)
{
    float width = pSize /2.4;
    float height = pSize * 7.0 / 24.0;
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 32.0];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(-width, -width)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path relativeLineToPoint:NSMakePoint(width, width)];
    [path relativeLineToPoint:NSMakePoint(0.0, -height)];
    [path closePath];
    [path fill];
#else
    PSnewpath();
    PSmoveto(x1, y1);
    PSrlineto(-width, -width);
    PSrlineto(0.0, height);
    PSrlineto(width,width);
    PSrlineto(0.0, height);
    PSsetlinewidth(pSize / 32.0);
    PSclosepath();
    PSfill();
#endif
}
/******************************/
void PSStrumOpen(float x1,float y1, float pSize)
{
    float width = pSize /2.4;
    float height = pSize * 7.0 / 24.0;
    x1 += (pSize / 32.0);

#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 32.0];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(width, width)];
    [path relativeLineToPoint:NSMakePoint(0.0, -height)];
    [path relativeLineToPoint:NSMakePoint(-width, -width)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path closePath];
    [path stroke];
#else
    PSnewpath();
    PSmoveto(x1, y1);
    PSrlineto(width,width);
    PSrlineto(0.0, -height);
    PSrlineto(-width, -width);
    PSrlineto(0.0, -height);
    PSsetlinewidth(pSize / 32.0);
    PSclosepath();
    PSstroke();
#endif
}
/******************************/
void PSStrumOpenD(float x1,float y1, float pSize)
{
    float width = pSize /2.4;
    float height = pSize * 7.0 / 24.0;
    x1 -= (pSize / 32.0);

#ifdef _OSX_
    path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 32.0];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(-width, -width)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path relativeLineToPoint:NSMakePoint(width, width)];
    [path relativeLineToPoint:NSMakePoint(0.0, -height)];
    [path closePath];
    [path stroke];
#else
    PSnewpath();
    PSmoveto(x1, y1);
    PSrlineto(-width,-width);
    PSrlineto(0.0, height);
    PSrlineto(width, width);
    PSrlineto(0.0, height);
    PSsetlinewidth(pSize / 32.0);
    PSclosepath();
    PSstroke();
#endif
}
/******************************/
/******************************/
void PSFlashArrow(NSRect rect)
{
    NSBezierPath *path2;
#ifdef _OSX_
    [[NSColor blackColor] set];
    path = [NSBezierPath bezierPath];
    [path setLineWidth:1.0];
    [path moveToPoint:NSMakePoint(NSMinX(rect)+1.0, NSMaxY(rect)-1.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, -18)];
    [path relativeLineToPoint:NSMakePoint(9.0, -9.0)];
    [path relativeLineToPoint:NSMakePoint(9.0, 9.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, 18.0)];
    [path closePath];
    [path stroke];
    [nathanColor set];
    path2 = [NSBezierPath bezierPath];
    [path2 moveToPoint:NSMakePoint(NSMinX(rect)+1.0, NSMaxY(rect)-1.0)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, -18)];
    [path2 relativeLineToPoint:NSMakePoint(9.0, -9.0)];
    [path2 relativeLineToPoint:NSMakePoint(9.0, 9.0)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 18.0)];
    [path2 closePath];
    [path2 fill];
    [[NSColor blackColor] set];
#else
#endif
}	
/****************************************/
void PS4Staff(float x1, float y1,float x2, float pSize, int s1, int s2, int s3, int s4)
{
    float width = (pSize * [NSApp staffThickness]);
    float lHeight = (int)(pSize / 4);
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
    CGContextRef  ctx;
#ifdef _OSX_
    ctx = [[NSGraphicsContext currentContext] graphicsPort];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        path = [NSBezierPath bezierPath];
        adjustY = (float)(int)(y1 + ((s1 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
        adjustY = (float)(int)(y1 + ((s2 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
        adjustY = (float)(int)(y1 + ((s3 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
        adjustY = (float)(int)(y1 + ((s4 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
		[path setLineWidth:ANTIALIAS_WIDTH];
		[path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        path = [NSBezierPath bezierPath];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s1-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s1-1)*lHeight))];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s2-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s2-1)*lHeight))];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s3-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s3-1)*lHeight))];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s4-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s4-1)*lHeight))];
        [path setLineWidth:width]; 
        [path stroke];
    }
#else
#endif
}
/****************************************/
void PS3Staff(float x1, float y1,float x2, float pSize, int s1, int s2, int s3)
{
    float width = (pSize * [NSApp staffThickness]);
    float lHeight = (int)(pSize / 4);
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
    CGContextRef  ctx;
#ifdef _OSX_
    ctx = [[NSGraphicsContext currentContext] graphicsPort];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        path = [NSBezierPath bezierPath];
        adjustY = (float)(int)(y1 + ((s1 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
        adjustY = (float)(int)(y1 + ((s2 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
        adjustY = (float)(int)(y1 + ((s3 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
	[path setLineWidth:ANTIALIAS_WIDTH];
	[path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        path = [NSBezierPath bezierPath];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s1-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s1-1)*lHeight))];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s2-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s2-1)*lHeight))];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s3-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s3-1)*lHeight))];
        [path setLineWidth:width]; 
        [path stroke];
    }
#else
#endif

}
/****************************************/
void PS2Staff(float x1, float y1,float x2, float pSize, int s1, int s2)
{
    float width = (pSize * [NSApp staffThickness]);
    float lHeight = (int)(pSize / 4);
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
    CGContextRef  ctx;
#ifdef _OSX_
    ctx = [[NSGraphicsContext currentContext] graphicsPort];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        path = [NSBezierPath bezierPath];
        adjustY = (float)(int)(y1 + ((s1 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
        adjustY = (float)(int)(y1 + ((s2 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
	[path setLineWidth:ANTIALIAS_WIDTH];
	[path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        path = [NSBezierPath bezierPath];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s1-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s1-1)*lHeight))];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s2-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s2-1)*lHeight))];
        [path setLineWidth:width]; 
        [path stroke];
    }
#else
#endif

}
/****************************************/
void PSStaffArray(float x1, float y1,float x2, float pSize, CustomLines *lineArray, NSColor *lColor, NSColor *bColor)
{
	int i;
	float top = -1.0;
	float bottom = -1.0;
    float width = (pSize * [NSApp staffThickness]);
	float hHeight = pSize / 8;
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
    CGContextRef  ctx;
    ctx = [[NSGraphicsContext currentContext] graphicsPort];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        path = [NSBezierPath bezierPath];
		for (i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) {
			if ((*lineArray)[i]) {
				if (bottom == -1) bottom = (i - 5)*hHeight;
				else top = (i - 5)*hHeight;
			}
		}
		if (top > bottom) {
			[bColor set];
			NSRectFillUsingOperation(NSMakeRect(x1, y1 + bottom, x2 - x1, top - bottom), NSCompositeSourceOver);
		}
		[lColor set];
		for (i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) {
			if ((*lineArray)[i]) {
				[path moveToPoint:NSMakePoint(x1, y1 + ((i - 5)*hHeight))];
				[path lineToPoint:NSMakePoint(x2, y1 + ((i - 5)*hHeight))];
				[path setLineWidth:ANTIALIAS_WIDTH];
			}
		}
		[path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
	else {
        path = [NSBezierPath bezierPath];
		for (i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) {
			if ((*lineArray)[i]) {
				if (bottom == -1) bottom = (i - 5)*hHeight;
				else top = (i - 5)*hHeight;
			}
		}
		if (top > bottom) {
			[bColor set];
			NSRectFillUsingOperation(NSMakeRect(x1, y1 + bottom, x2 - x1, top - bottom), NSCompositeSourceOver);
		}
		[lColor set];
		for (i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) {
			if ((*lineArray)[i]) {
				adjustY = (float)(int)(y1 + ((i - 5)*hHeight));
				[path moveToPoint:NSMakePoint(x1, adjustY)];
				[path lineToPoint:NSMakePoint(x2, adjustY)];
				[path setLineWidth:ANTIALIAS_WIDTH];
			}
		}
        [path setLineWidth:width]; 
        [path stroke];
    }
	
	
}

/**************************************/
void PSNewSlur(float x0, float y0, float xmax, float ymax, float x3, float y3, float pSize, float thick)
{
	float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
	float phi, thickness, angle, yrmax, xrmax, dxy, mid;
	NSBezierPath *path2;
	NSAffineTransform *t = [NSAffineTransform transform];
	
	xr0 = yr0 = yr3 = 0.0;
	if (x3 - x0 < MIN_SLUR_SIZE) {
		mid = (x3 + x0) / 2;
		x0 = mid - 1.5;
		x3 = mid + 1.5;
	}
	thickness = thick;
	angle = atan2((y3-y0),(x3-x0));
	path = [NSBezierPath bezierPath];
	[t translateXBy:x0 yBy:y0];
	[t rotateByRadians:angle];
	xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2)); 
	phi = atan2((ymax - y0),(xmax - x0)) - angle;
	dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
	yrmax = sin(phi) * dxy;
	xrmax = cos(phi) * dxy;
	yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
	yr2 = yr1;
	xr1 = xrmax - ((xrmax - xr0) * SLUR_DIV);
	xr2 = xrmax + ((xr3 - xrmax) * SLUR_DIV);
	[path setLineWidth:0.25];
	[path moveToPoint:NSMakePoint(xr0, yr0)];
	[path curveToPoint:NSMakePoint(xr3, yr3)
		 controlPoint1:NSMakePoint(xr1, yr1)
		 controlPoint2:NSMakePoint(xr2, yr2)];
	if (yr1 < yr0) yr1 += thickness;
	else yr1 -= thickness;
	if (yr2 < yr3) yr2 += thickness;
	else yr2 -= thickness;
	
	[path curveToPoint:NSMakePoint(xr0, yr0)
		 controlPoint1:NSMakePoint(xr2, yr2)
		 controlPoint2:NSMakePoint(xr1, yr1)];
	[path closePath];
    path2 = [t transformBezierPath:path];
	[path2 fill];
}

/**************************************/
void PSNewCurve5(float x0, float y0, float xmax, float ymax, float x3, float y3, float xmin, float ymin, float x5, float y5, float width, float curve)
{
	float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
	float phi, angle, yrmax, xrmax, dxy, mid;
	NSBezierPath *path2;
	NSAffineTransform *t = [NSAffineTransform transform];
	xr0 = yr0 = yr3 = 0.0;
	if (x3 - x0 < MIN_SLUR_SIZE) {
		mid = (x3 + x0) / 2;
		x0 = mid - 1.5;
		x3 = mid + 1.5;
	}
	angle = atan2((y3-y0),(x3-x0));
	path = [NSBezierPath bezierPath];
	[t translateXBy:x0 yBy:y0];
	[t rotateByRadians:angle];
	xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2));
	phi = atan2((ymax - y0),(xmax - x0)) - angle;
	dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
	yrmax = sin(phi) * dxy;
	xrmax = cos(phi) * dxy;
	yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
	yr2 = yr1;
	xr1 = xrmax - ((xrmax - xr0) * curve);
	xr2 = xrmax + ((xr3 - xrmax) * curve);
    path = [NSBezierPath bezierPath];
	[path moveToPoint:NSMakePoint(xr0, yr0)];
	[path curveToPoint:NSMakePoint(xr3, yr3)
		 controlPoint1:NSMakePoint(xr1, yr1)
		 controlPoint2:NSMakePoint(xr2, yr2)];
    [path setLineWidth:width];
    path2 = [t transformBezierPath:path];
	[path2 stroke];
	
	NSAffineTransform *t2 = [NSAffineTransform transform];
	xr0 = yr0 = yr3 = 0.0;
	if (x5 - x3 < MIN_SLUR_SIZE) {
		mid = (x5 + x3) / 2;
		x3 = mid - 1.5;
		x5 = mid + 1.5;
	}
	angle = atan2((y5-y3),(x5-x3));
	[t2 translateXBy:x3 yBy:y3];
	[t2 rotateByRadians:angle];
	xr3 = sqrt(pow((y5 - y3), 2) + pow((x5 - x3), 2));
	phi = atan2((ymin - y3),(xmin - x3)) - angle;
	dxy = sqrt(pow((ymin - y3), 2) + pow((xmin - x3), 2));
	yrmax = sin(phi) * dxy;
	xrmax = cos(phi) * dxy;
	yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
	yr2 = yr1;
	xr1 = xrmax - ((xrmax - xr0) * curve);
	xr2 = xrmax + ((xr3 - xrmax) * curve);
    path = [NSBezierPath bezierPath];
	[path moveToPoint:NSMakePoint(xr0, yr0)];
    [path curveToPoint:NSMakePoint(xr3, yr3)
         controlPoint1:NSMakePoint(xr1, yr1)
         controlPoint2:NSMakePoint(xr2, yr2)];
    [path setLineWidth:width];
	path2 = [t2 transformBezierPath:path];
	[path2 stroke];
}
/**************************************/
void PSNewSlur5(float x0, float y0, float xmax, float ymax, float x3, float y3, float xmin, float ymin, float x5, float y5, float pSize, float thick)
{
	float xr0, yr0, xr1, yr1, xr2, yr2, xr3, xr3A, xr3B, yr3;
	float x3A, x3B;
	float phi, thickness, angle, yrmax, xrmax, dxy, mid;
	NSBezierPath *path2;
	NSAffineTransform *t = [NSAffineTransform transform];
	xr0 = yr0 = yr3 = 0.0;
	if (x3 - x0 < MIN_SLUR_SIZE) {
		mid = (x3 + x0) / 2;
		x0 = mid - 1.5;
		x3 = mid + 1.5;
	}
	thickness = thick;
	x3A = x3 += thick * 0.75;
	x3B = x3 -= thick * 0.75;
	angle = atan2((y3-y0),(x3-x0));
	path = [NSBezierPath bezierPath];
	[t translateXBy:x0 yBy:y0];
	[t rotateByRadians:angle];
	xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2));
	xr3A = sqrt(pow((y3 - y0), 2) + pow((x3A - x0), 2));
	xr3B = sqrt(pow((y3 - y0), 2) + pow((x3B - x0), 2));
	
	phi = atan2((ymax - y0),(xmax - x0)) - angle;
	dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
	yrmax = sin(phi) * dxy;
	xrmax = cos(phi) * dxy;
	yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
	yr2 = yr1;
	xr1 = xrmax - ((xrmax - xr0) * SLUR_DIV);
	xr2 = xrmax + ((xr3 - xrmax) * SLUR_DIV);
	[path setLineWidth:0.25];
	if (yr1 < yr0) {
		[path moveToPoint:NSMakePoint(xr0, yr0)];
		[path curveToPoint:NSMakePoint(xr3A, yr3)
			 controlPoint1:NSMakePoint(xr1, yr1)
			 controlPoint2:NSMakePoint(xr2, yr2)];
		[path lineToPoint:NSMakePoint(xr3B, yr3)];
		yr1 += thickness;
		yr2 += thickness;
		[path curveToPoint:NSMakePoint(xr0, yr0)
			 controlPoint1:NSMakePoint(xr2, yr2)
			 controlPoint2:NSMakePoint(xr1, yr1)];
		[path closePath];
	}
	else {
		[path moveToPoint:NSMakePoint(xr0, yr0)];
		[path curveToPoint:NSMakePoint(xr3B, yr3)
			 controlPoint1:NSMakePoint(xr1, yr1)
			 controlPoint2:NSMakePoint(xr2, yr2)];
		[path lineToPoint:NSMakePoint(xr3A, yr3)];
		yr1 += thickness;
		yr2 += thickness;
		[path curveToPoint:NSMakePoint(xr0, yr0)
			 controlPoint1:NSMakePoint(xr2, yr2)
			 controlPoint2:NSMakePoint(xr1, yr1)];
		[path closePath];
	}
	path2 = [t transformBezierPath:path];
	[path2 fill];
    
    
	NSAffineTransform *t2 = [NSAffineTransform transform];
	xr0 = yr0 = yr3 = 0.0;
	if (x5 - x3 < MIN_SLUR_SIZE) {
		mid = (x5 + x3) / 2;
		x3 = mid - 1.5;
		x5 = mid + 1.5;
	}
	angle = atan2((y5-y3),(x5-x3));
	path = [NSBezierPath bezierPath];
	[t2 translateXBy:x3 yBy:y3];
	[t2 rotateByRadians:angle];
	xr3 = sqrt(pow((y5 - y3), 2) + pow((x5 - x3), 2));
    
	float xr0A = xr0 += thick * .75;
	float xr0B = xr0 -= thick * .75;
	
	phi = atan2((ymin - y3),(xmin - x3)) - angle;
	dxy = sqrt(pow((ymin - y3), 2) + pow((xmin - x3), 2));
	yrmax = sin(phi) * dxy;
	xrmax = cos(phi) * dxy;
	yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
	yr2 = yr1;
	xr1 = xrmax - ((xrmax - xr0) * SLUR_DIV);
	xr2 = xrmax + ((xr3 - xrmax) * SLUR_DIV);
	[path setLineWidth:0.25];
	if (yr1 < yr0) {
		[path moveToPoint:NSMakePoint(xr0B, yr0)];
		[path curveToPoint:NSMakePoint(xr3, yr3)
			 controlPoint1:NSMakePoint(xr1, yr1)
			 controlPoint2:NSMakePoint(xr2, yr2)];
		yr1 += thickness;
		yr2 += thickness;
		[path curveToPoint:NSMakePoint(xr0A, yr0)
			 controlPoint1:NSMakePoint(xr2, yr2)
			 controlPoint2:NSMakePoint(xr1, yr1)];
		[path closePath];
	}
	else {
		[path moveToPoint:NSMakePoint(xr0A, yr0)];
		[path curveToPoint:NSMakePoint(xr3, yr3)
			 controlPoint1:NSMakePoint(xr1, yr1)
			 controlPoint2:NSMakePoint(xr2, yr2)];
		yr1 += thickness;
		yr2 += thickness;
		[path curveToPoint:NSMakePoint(xr0B, yr0)
			 controlPoint1:NSMakePoint(xr2, yr2)
			 controlPoint2:NSMakePoint(xr1, yr1)];
		[path closePath];
        
	}
	path2 = [t2 transformBezierPath:path];
	[path2 fill];
	
}

/**************************************/
void PSNewSlurCurve(float x0, float y0, float xmax, float ymax, float x3, float y3, float pSize, float thick, float curve)
{
	float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
	float phi, thickness, angle, yrmax, xrmax, dxy, mid;
	NSBezierPath *path2;
	NSAffineTransform *t = [NSAffineTransform transform];
	
	xr0 = yr0 = yr3 = 0.0;
	if (x3 - x0 < MIN_SLUR_SIZE) {
		mid = (x3 + x0) / 2;
		x0 = mid - 1.5;
		x3 = mid + 1.5;
	}
	thickness = thick;
	angle = atan2((y3-y0),(x3-x0));
	path = [NSBezierPath bezierPath];
	[t translateXBy:x0 yBy:y0];
	[t rotateByRadians:angle];
	xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2)); 
	phi = atan2((ymax - y0),(xmax - x0)) - angle;
	dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
	yrmax = sin(phi) * dxy;
	xrmax = cos(phi) * dxy;
	yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
	yr2 = yr1;
	xr1 = xrmax - ((xrmax - xr0) * curve);
	xr2 = xrmax + ((xr3 - xrmax) * curve);
	//	offset = (xrmax - xr0) - ((xr3 - xr0) / 2);
	//	xr1 = xrmax - ((xrmax - xr0) * .6) + offset + ((yr1 - yr0) * .1);
	//	xr2 = (((xrmax / 0.125) - (xr0 + xr3)) / 3) - xr1;
	[path setLineWidth:0.25];
	[path moveToPoint:NSMakePoint(xr0, yr0)];
	[path curveToPoint:NSMakePoint(xr3, yr3)
		 controlPoint1:NSMakePoint(xr1, yr1)
		 controlPoint2:NSMakePoint(xr2, yr2)];
	if (yr1 < yr0) yr1 += thickness;
	else yr1 -= thickness;
	if (yr2 < yr3) yr2 += thickness;
	else yr2 -= thickness;
	
	[path curveToPoint:NSMakePoint(xr0, yr0)
		 controlPoint1:NSMakePoint(xr2, yr2)
		 controlPoint2:NSMakePoint(xr1, yr1)];
	[path closePath];
    path2 = [t transformBezierPath:path];
	[path2 fill];
}
/**************************************/
void PSNewCurve(float x0, float y0, float xmax, float ymax, float x3, float y3, float width, float curve)
{
	float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
	float phi, angle, yrmax, xrmax, dxy, mid;
	NSBezierPath *path2;
	NSAffineTransform *t = [NSAffineTransform transform];	
	xr0 = yr0 = yr3 = 0.0;
	if (x3 - x0 < MIN_SLUR_SIZE) {
		mid = (x3 + x0) / 2;
		x0 = mid - 1.5;
		x3 = mid + 1.5;
	}
	angle = atan2((y3-y0),(x3-x0));
	path = [NSBezierPath bezierPath];
	[t translateXBy:x0 yBy:y0];
	[t rotateByRadians:angle];
	xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2)); 
	phi = atan2((ymax - y0),(xmax - x0)) - angle;
	dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
	yrmax = sin(phi) * dxy;
	xrmax = cos(phi) * dxy;
	yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
	yr2 = yr1;
	xr1 = xrmax - ((xrmax - xr0) * curve);
	xr2 = xrmax + ((xr3 - xrmax) * curve);
#ifdef _OSX_
    path = [NSBezierPath bezierPath];
	[path moveToPoint:NSMakePoint(xr0, yr0)];
	[path curveToPoint:NSMakePoint(xr3, yr3)
		 controlPoint1:NSMakePoint(xr1, yr1)
		 controlPoint2:NSMakePoint(xr2, yr2)];
    [path setLineWidth:width];
    path2 = [t transformBezierPath:path];
	[path2 stroke];

#else
#endif
}
/**************************************/
NSPoint calculateMidPoint(NSPoint p1, NSPoint p2, int direction)
{
	float x1, y1, midX, midY, x2, y2, angle, xlength, mid;
	NSPoint transPoint;
	NSAffineTransform *t = [NSAffineTransform transform];
	x1 = p1.x;
	y1 = p1.y;
	x2 = p2.x;
	y2 = p2.y;
	if (x2 - x1 < MIN_SLUR_SIZE) {
		mid = (x2 + x1) / 2;
		x1 = mid - 1.5;
		x2 = mid + 1.5;
	}
	angle = atan2((y2-y1),(x2-x1));
	[t translateXBy:x1 yBy:y1];
	[t rotateByRadians:angle];
	xlength = sqrt(pow((y2 - y1), 2) + pow((x2 - x1), 2)); 
	midX = xlength / 2.0;
	if (direction == UP)
		midY = xlength / 5.0;
	else midY = xlength / -5.0;
	transPoint = [t transformPoint:NSMakePoint(midX, midY)];
	return transPoint;	
}

/**************************************/
BOOL isAboveIntersect(NSPoint p1, NSPoint p2, NSPoint checkPoint)
{
	float x1,x2,y1,y2, angle1, angle2;
	x1 = p1.x;
	y1 = p1.y;
	x2 = p2.x;
	y2 = p2.y;
	if (checkPoint.x <= x1 || checkPoint.x >= x2) return NO;
	angle1 = atan2((y2-y1),(x2-x1));
	angle2 = atan2((checkPoint.y-y1),(checkPoint.x-x1));
	if (angle2 > angle1) {
		return YES;
	}
	else {
		return NO;
	}
}
/**************************************/
BOOL isBelowIntersect(NSPoint p1, NSPoint p2, NSPoint checkPoint)
{
	float x1,x2,y1,y2, angle1, angle2;
	x1 = p1.x;
	y1 = p1.y;
	x2 = p2.x;
	y2 = p2.y;
	if (checkPoint.x <= x1 || checkPoint.x >= x2) return NO;
	angle1 = atan2((y2-y1),(x2-x1));
	angle2 = atan2((checkPoint.y-y1),(checkPoint.x-x1));
	if (angle2 < angle1) {
		return YES;
	}
	else {
		return NO;
	}
}
/**************************************/
void checkDeltaRatio(float x1, float x2 , float x3, float *y1, float y2, float *y3)
{
    float ratio;
    if (y2 > *y1) {
        ratio = (y2-*y1)/(x2-x1);
        if (ratio > MIN_RATIO) *y1 = y2 - ((x2-x1) * MIN_RATIO);
    }
    else {
        ratio = (*y1-y2)/(x2-x1);
        if (ratio > MIN_RATIO) *y1 = y2 + ((x2-x1) * MIN_RATIO);
    }
    if (y2 > *y3) {
        ratio = (y2-*y3)/(x3-x2);
        if (ratio > MIN_RATIO) *y3 = y2 - ((x3-x2) * MIN_RATIO);
    }
    else {
        ratio = (*y3-y2)/(x3-x2);
        if (ratio > MIN_RATIO) *y3 = y2 + ((x3-x2) * MIN_RATIO);
    }
}
/**************************************/
NSPoint calculateMidPointCheck(NSPoint *p1, NSPoint *p2, int direction, NSPoint checkPoint)
{
	float x1, y1, midX, midY, x2, y2, angle, xlength, mid;
	NSPoint transPoint;
	BOOL hasShifted = NO;
	int safeCounter = 0;
	NSAffineTransform *t = [NSAffineTransform transform];
	x1 = (*p1).x;
	y1 = (*p1).y;
	x2 = (*p2).x;
	y2 = (*p2).y;
	if (x2 - x1 < MIN_SLUR_SIZE) {
		mid = (x2 + x1) / 2;
		x1 = mid - 1.5;
		x2 = mid + 1.5;
	}
	if (!NSEqualPoints(checkPoint, NSZeroPoint)) {
		checkDeltaRatio(x1, checkPoint.x ,x2 , &y1, checkPoint.y ,&y2);
		(*p1).y = y1;
		(*p2).y = y2;
	}
	angle = atan2((y2-y1),(x2-x1));
	[t translateXBy:x1 yBy:y1];
	[t rotateByRadians:angle];
	xlength = sqrt(pow((y2 - y1), 2) + pow((x2 - x1), 2)); 
	midX = xlength / 2.0;
	if (direction == UP) {
		midY = xlength / 8.0; // was 5.0
		if (midY > 14.0) midY = 14.0;
		else if (midY < 1.5) midY = 1.5;
	}
	else {
		midY = xlength / -8.0; // was -5.0
		if (midY < -14.0) midY = -14.0;
		else if (midY > -1.5) midY = -1.5;
	}
	transPoint = [t transformPoint:NSMakePoint(midX, midY)];	
	if (! NSEqualPoints(checkPoint, NSZeroPoint)) {
		if (direction == DOWN) {
			if (isBelowIntersect(*p1, *p2, checkPoint)) {
				while (!checkContainsPoint(NSMakePoint(x1,y1), transPoint, NSMakePoint(x2, y2), checkPoint) && safeCounter < 50) {
					if (!hasShifted) {
						midX -= (transPoint.x - checkPoint.x) / 2.0;
						hasShifted = YES;
					}
					midY -= 6.0;
					transPoint = [t transformPoint:NSMakePoint(midX, midY)];
					safeCounter++;
					if (safeCounter == 5 ) hasShifted = NO;
					if (safeCounter > 10 ) transPoint.x = checkPoint.x;
				}
			}
		}
		else {
			if (isAboveIntersect(*p1, *p2, checkPoint)) {
				while (!checkContainsPoint(NSMakePoint(x1,y1), transPoint ,NSMakePoint(x2, y2) ,checkPoint) && safeCounter < 50) {
					midY += 6.0;
					if (!hasShifted) {
						midX -= (transPoint.x - checkPoint.x) / 2.0;
						hasShifted = YES;
					}
					transPoint = [t transformPoint:NSMakePoint(midX, midY)];
					safeCounter++;
					if (safeCounter == 5 ) hasShifted = NO;
					if (safeCounter > 10 ) transPoint.x = checkPoint.x;
				}
			}
		}
	}
	if (direction == UP) transPoint.y += 4.0;
	else transPoint.y -= 4.0;
	return transPoint;	
}
/***************************/
NSPoint calculateMidPointCheckCurve(NSPoint *p1, NSPoint *p2, int direction, NSPoint checkPoint, float curve)
{
	float x1, y1, midX, midY, x2, y2, angle, xlength, mid;
	NSPoint transPoint;
	BOOL hasShifted = NO;
	int safeCounter = 0;
	NSAffineTransform *t = [NSAffineTransform transform];
	x1 = (*p1).x;
	y1 = (*p1).y;
	x2 = (*p2).x;
	y2 = (*p2).y;
	if (x2 - x1 < MIN_SLUR_SIZE) {
		mid = (x2 + x1) / 2;
		x1 = mid - 1.5;
		x2 = mid + 1.5;
	}
	if (!NSEqualPoints(checkPoint, NSZeroPoint)) {
		checkDeltaRatio(x1, checkPoint.x ,x2 , &y1, checkPoint.y ,&y2);
		(*p1).y = y1;
		(*p2).y = y2;
	}
	angle = atan2((y2-y1),(x2-x1));
	[t translateXBy:x1 yBy:y1];
	[t rotateByRadians:angle];
	xlength = sqrt(pow((y2 - y1), 2) + pow((x2 - x1), 2)); 
	midX = xlength / 2.0;
	if (direction == UP) {
		midY = xlength / 8.0; // was divided by 5.0
		if (midY > 14.0) midY = 14.0;
		else if (midY < 1.5) midY = 1.5;
	}
	else {
		midY = xlength / -8.0; // was divided by -5.0
		if (midY < -14.0) midY = -14.0;
		else if (midY > -1.5) midY = -1.5;
	}
	transPoint = [t transformPoint:NSMakePoint(midX, midY)];	
	if (! NSEqualPoints(checkPoint, NSZeroPoint)) {
		if (direction == DOWN) {
			if (isBelowIntersect(*p1, *p2, checkPoint)) {
				while (!checkContainsPointCurve(NSMakePoint(x1,y1), transPoint, NSMakePoint(x2, y2), checkPoint, curve) && safeCounter < 50) {
					if (!hasShifted) {
						midX -= (transPoint.x - checkPoint.x) / 2.0;
						hasShifted = YES;
					}
					midY -= 6.0;
					transPoint = [t transformPoint:NSMakePoint(midX, midY)];
					safeCounter++;
					if (safeCounter == 5 ) hasShifted = NO;
					if (safeCounter > 10 ) transPoint.x = checkPoint.x;
				}
			}
		}
		else {
			if (isAboveIntersect(*p1, *p2, checkPoint)) {
				while (!checkContainsPointCurve(NSMakePoint(x1,y1), transPoint ,NSMakePoint(x2, y2) ,checkPoint, curve) && safeCounter < 50) {
					midY += 6.0;
					if (!hasShifted) {
						midX -= (transPoint.x - checkPoint.x) / 2.0;
						hasShifted = YES;
					}
					transPoint = [t transformPoint:NSMakePoint(midX, midY)];
					//					PSFillOval(transPoint.x, transPoint.y, 2, 2);
					safeCounter++;
					if (safeCounter == 5 ) hasShifted = NO;
					if (safeCounter > 10 ) transPoint.x = checkPoint.x;
				}
			}
		}
	}
	if (direction == UP) transPoint.y += 4.0;
	else transPoint.y -= 4.0;
	return transPoint;	
}
/***********************************/
BOOL checkContainsPoint(NSPoint p1, NSPoint p2, NSPoint p3, NSPoint check)
{
	float x0, y0, xmax, ymax, x3, y3;
	float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
	float phi, thickness, angle, yrmax, xrmax, dxy, mid;
	NSBezierPath *path2;
	NSAffineTransform *t = [NSAffineTransform transform];
	x0 = p1.x;
	y0 = p1.y;
	x3 = p3.x;
	y3 = p3.y;
	xmax = p2.x;
	ymax = p2.y;
	
	xr0 = yr0 = yr3 = 0.0;
	if (x3 - x0 < MIN_SLUR_SIZE) {
		mid = (x3 + x0) / 2;
		x0 = mid - 1.5;
		x3 = mid + 1.5;
	}
	thickness = 3.0;
	angle = atan2((y3-y0),(x3-x0));
	path = [NSBezierPath bezierPath];
	[t translateXBy:x0 yBy:y0];
	[t rotateByRadians:angle];
	xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2)); 
	phi = atan2((ymax - y0),(xmax - x0)) - angle;
	dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
	yrmax = sin(phi) * dxy;
	xrmax = cos(phi) * dxy;
	yr1 = (yrmax / .75) - (yr0 * 2)  / 6.0;
	yr2 = yr1;
	xr1 = xrmax - ((xrmax - xr0) * SLUR_DIV);
	xr2 = xrmax + ((xr3 - xrmax) * SLUR_DIV);
	[path setLineWidth:0.25];
	[path moveToPoint:NSMakePoint(xr0, yr0)];
	[path curveToPoint:NSMakePoint(xr3, yr3)
		 controlPoint1:NSMakePoint(xr1, yr1)
		 controlPoint2:NSMakePoint(xr2, yr2)];
	[path lineToPoint:NSMakePoint(xr0, yr0)];
	[path closePath];
	path2 = [t transformBezierPath:path];
	if ([path2 containsPoint:check]) return YES;
	else return NO;
}
/***********************************/
BOOL checkContainsPointCurve(NSPoint p1, NSPoint p2, NSPoint p3, NSPoint check, float curve)
{
	float x0, y0, xmax, ymax, x3, y3;
	float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
	float phi, thickness, angle, yrmax, xrmax, dxy, mid;
	NSBezierPath *path2;
	NSAffineTransform *t = [NSAffineTransform transform];
	x0 = p1.x;
	y0 = p1.y;
	x3 = p3.x;
	y3 = p3.y;
	xmax = p2.x;
	ymax = p2.y;
	
	xr0 = yr0 = yr3 = 0.0;
	if (x3 - x0 < MIN_SLUR_SIZE) {
		mid = (x3 + x0) / 2;
		x0 = mid - 1.5;
		x3 = mid + 1.5;
	}
	thickness = 3.0;
	angle = atan2((y3-y0),(x3-x0));
	path = [NSBezierPath bezierPath];
	[t translateXBy:x0 yBy:y0];
	[t rotateByRadians:angle];
	xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2)); 
	phi = atan2((ymax - y0),(xmax - x0)) - angle;
	dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
	yrmax = sin(phi) * dxy;
	xrmax = cos(phi) * dxy;
	yr1 = (yrmax / .75) - (yr0 * 2)  / 6.0;
	yr2 = yr1;
	xr1 = xrmax - ((xrmax - xr0) * curve);
	xr2 = xrmax + ((xr3 - xrmax) * curve);
	[path setLineWidth:0.25];
	[path moveToPoint:NSMakePoint(xr0, yr0)];
	[path curveToPoint:NSMakePoint(xr3, yr3)
		 controlPoint1:NSMakePoint(xr1, yr1)
		 controlPoint2:NSMakePoint(xr2, yr2)];
	[path lineToPoint:NSMakePoint(xr0, yr0)];
	[path closePath];
	path2 = [t transformBezierPath:path];
	if ([path2 containsPoint:check]) return YES;
	else return NO;
}
/********************************/
#define STEP (pSize / 8.0)
#define SHARP_UP STEP*4
#define SHARP_DOWN STEP*-3
#define FLAT_UP STEP*3
#define FLAT_DOWN STEP*-4
#define ASHARP 3
#define CLEF_OFFSET (pSize * 1.75)
#define SHARP_WIDTH (pSize * .3)
#define FLAT_WIDTH (pSize * .3)
#define MAX_ACC 7
static int sharpTreble[MAX_ACC] = {4,-3,4,-3,-3,4,-3};
static int sharpAlto[MAX_ACC] = {3,-3,4,-3,-3,4,-3};
static int sharpTenor[MAX_ACC] = {-2,4,-3,4,-3,4,-3};
static int sharpBass[MAX_ACC] = {2,-3,4,-3,-3,4,-3};
static int flatTreble[MAX_ACC] = {0,3,-4,3,-4,3,-4};
static int flatAlto[MAX_ACC] = {-1,3,-4,3,-4,3,-4};
static int flatTenor[MAX_ACC] = {1,3,-4,3,-4,3,-4};
static int flatBass[MAX_ACC] = {-2,3,-4,3,-4,3,-4};

/*****************************/
static int offsetForClef(int clefType)
{
	switch (clefType) {
		case TREBLECLEF: return 0;
		case ALTOCLEF: return -1;
		case TENORCLEF: return 1;
		case BASSCLEF: return -2;
		case SOPRANOCLEF: return 0;
		case TTREBLECLEF: return 0;
		case BASSOCTCLEF: return -2;
		case TREBLEDOUBLECLEF: return 0;
		case BASSDOUBLECLEF: return -2;
		case FRENCHCLEF: return -2;
		case CBARITONECLEF: return 3;
		case CALTOCLEF: return -3;
		case CSOPRANOCLEF: return -5;
		case BARITONECLEF: return -4;
		case BASSOCLEF: return 0;
		case BASSOCTUPCLEF: return -2;
		default: return 0;
	}
	return 0;
}
/*****************************/
void PSDrawCustomKeySigNaturals(float xPos, float bottomPos, int clef, float pSize, CustomAccArray *accArray)
{
	int i, type, pitch;
	float accYPos;
	bottomPos += (STEP * offsetForClef(clef));
	for (i = 0; i <  NUM_CUSTOM_ACCS; ++i) {
		type = (*accArray)[i].accType;
		pitch = (*accArray)[i].accPitch;
		if (type != NO_CUSTOM_ACC && pitch != NO_CUSTOM_PITCH) {
			accYPos = bottomPos + (pitch * STEP);
			placeMusicCharAt(CGNatural, 1,  xPos, accYPos, pSize);
		}		
		xPos += FLAT_WIDTH;
	}
}

/*****************************/
void PSDrawCustomKeySig(float xPos, float bottomPos, int clef, float pSize, CustomAccArray *accArray)
{
	int i, type, pitch;
	float accYPos;
	bottomPos += (STEP * offsetForClef(clef));
	for (i = 0; i <  NUM_CUSTOM_ACCS; ++i) {
		type = (*accArray)[i].accType;
		pitch = (*accArray)[i].accPitch;
		if (type != NO_CUSTOM_ACC && pitch != NO_CUSTOM_PITCH) {
			accYPos = bottomPos + (pitch * STEP);
			switch (type) {
				case CUSTOM_DFL:
					placeMusicCharAt(CGDFlat, 1,  xPos, accYPos, pSize); break;
				case CUSTOM_FL:
					placeMusicCharAt(CGFlat, 1,  xPos, accYPos, pSize); break;
				case CUSTOM_NAT:
					placeMusicCharAt(CGNatural, 1,  xPos, accYPos, pSize); break;
				case CUSTOM_SH:
					placeMusicCharAt(CGSharp, 1,  xPos, accYPos, pSize); break;
				case CUSTOM_DSH:
					placeMusicCharAt(CGDSharp, 1,  xPos, accYPos, pSize); break;
				case CUSTOM_TQFL:
					placeMusicCharAt(CGTQFlat, 1,  xPos, accYPos, pSize); break;
				case CUSTOM_QFL:
					placeMusicCharAt(CGQFlat, 1,  xPos, accYPos, pSize); break;
				case CUSTOM_QSH:
					placeMusicCharAt(CGQSharp, 1,  xPos, accYPos, pSize); break;
				case CUSTOM_TQSH:
					placeMusicCharAt(CGTQSharp, 1,  xPos, accYPos, pSize); break;
				default: break;
			}
		}		
		xPos += FLAT_WIDTH;
	}
}
/*****************************/
void PSDrawKeySig(int keySig, float xPos, float midY,  int clef, float pSize)
{
	if (keySig > 0) PSDrawSharps(keySig, xPos, midY, clef, pSize);
	else if (keySig < 0) PSDrawFlats(keySig, xPos, midY, clef, pSize);
}
/*****************************/
void PSDrawSharps(int numSharps, float xPos, float topLine,  int clef, float pSize)
{
    int i;
    int (*arrayPtr)[];
	float yPos = topLine;
	switch (clef) {
		case TREBLECLEF: arrayPtr = &sharpTreble; break;
		case BASSCLEF: arrayPtr = &sharpBass; break;
		case ALTOCLEF: arrayPtr = &sharpAlto; break;
		case TENORCLEF: arrayPtr = &sharpTenor; break;
		default: arrayPtr = &sharpTreble; break;
	}
	for (i = 0 ; i < numSharps; i++) {
		yPos += (*arrayPtr)[i] * STEP;
		placeMusicCharAt(CGSharp, 1,  xPos, yPos, pSize);  
		xPos += SHARP_WIDTH;
	}
}
/********************************/
void PSDrawFlats(int numFlats, float xPos, float midLine, int clef, float pSize)
{
    int i;
    float yPos = midLine;
    int (*arrayPtr)[];
	switch (clef) {
		case TREBLECLEF: arrayPtr = &flatTreble; break;
		case BASSCLEF: arrayPtr = &flatBass; break;
		case ALTOCLEF: arrayPtr = &flatAlto; break;
		case TENORCLEF: arrayPtr = &flatTenor; break;
		default: arrayPtr = &flatTreble; break;
	}
	for (i = 0 ; i > numFlats; i--) {
		yPos += (*arrayPtr)[-i]*STEP;
		placeMusicCharAt(CGFlat, 1,  xPos, yPos, pSize);
		xPos += FLAT_WIDTH;
	}
}
/********************************/
#define ERASE_WIDTH 6.0
void PSErase(float x1, float y1, float x2, float y2)
{
	[[NSColor whiteColor] set];
	path = [NSBezierPath bezierPath];
	[path moveToPoint:NSMakePoint(x1, y1)];
	[path lineToPoint:NSMakePoint(x2, y2)];                    
	[path setLineWidth:ERASE_WIDTH];
	[path stroke];	
}
/********************************/
void PSGuitarChar(float x1, float y1, float pSize)
{
	int i;
	float fretWidth = (pSize * .25);
	float stringWidth = (pSize * .2);
	x1 += (pSize * .1);
	path = [NSBezierPath bezierPath];
	for (i = -3; i < 3; i++){
		[path moveToPoint:NSMakePoint(x1 + (stringWidth * i), y1 + (fretWidth * -3))];
		[path relativeLineToPoint:NSMakePoint(0.0, fretWidth*5.0)];
	}
	for (i = -2; i < 3; i++){
		[path moveToPoint:NSMakePoint(x1 + (stringWidth * -3), y1 + (fretWidth * i))];
		[path relativeLineToPoint:NSMakePoint(stringWidth*5.0, 0.0)];
	}
	[path setLineWidth:1.0];
	[path stroke];	
}
/********************************/
void PSDrawHook(float x1, float y1, float pSize)
{
	float lWidth = pSize / 48.0;
	path = [NSBezierPath bezierPath];
	[path setLineWidth:lWidth];
	[path moveToPoint:NSMakePoint(x1 - (pSize / 6.0), y1 + (pSize / 2.0))];
	[path relativeCurveToPoint:NSMakePoint(pSize / 3.0, (pSize / 24.0 * -14.0))
							 controlPoint1:NSMakePoint(0.0, (pSize / 24.0 * -26.0))
							 controlPoint2:NSMakePoint((pSize / 4.0) , (pSize / 24.0 * -26.0))];
	[path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * -7.0), (pSize / 24.0 * 14.0))
				 controlPoint1:NSMakePoint((pSize / -12.0), (pSize / 24.0 * -9.0))
				 controlPoint2:NSMakePoint((pSize / 24.0 * -7.0), (pSize / 24.0 * -9.0))];
	[path closePath];
	[path fill];
}
/********************************/
void PSAngledFermata (float x1, float y1, float pSize)
{
	float lWidth = pSize / 48.0;
	float hWidth = (pSize * 8.0 / 24.0);
	float hHeight = (pSize * 9.0 / 24.0);
	float mHeight = (pSize * 5.5 / 24.0);
	float dotWidth = pSize / 8.5;
	path = [NSBezierPath bezierPath];
	[path setLineWidth:lWidth];
	[path moveToPoint:NSMakePoint(x1 - hWidth, y1)];
	[path relativeLineToPoint:NSMakePoint(hWidth, hHeight)];
	[path relativeLineToPoint:NSMakePoint(hWidth, -hHeight)];
	[path relativeLineToPoint:NSMakePoint(-hWidth, mHeight)];
	[path relativeLineToPoint:NSMakePoint(-hWidth, -mHeight)];
	[path closePath];
	[path fill];
	PSFillOval(x1 - (dotWidth / 2.0), y1 , dotWidth,  dotWidth);
}
/********************************/
void PSAngledFermataBelow (float x1, float y1, float pSize)
{
	float lWidth = pSize / 48.0;
	float hWidth = (pSize * 8.0 / 24.0);
	float hHeight = (pSize * 9.0 / 24.0);
	float mHeight = (pSize * 5.5 / 24.0);
	float dotWidth = pSize / 8.5;
	path = [NSBezierPath bezierPath];
	[path setLineWidth:lWidth];
	[path moveToPoint:NSMakePoint(x1 - hWidth, y1 )];
	[path relativeLineToPoint:NSMakePoint(hWidth, -hHeight)];
	[path relativeLineToPoint:NSMakePoint(hWidth, hHeight)];
	[path relativeLineToPoint:NSMakePoint(-hWidth, -mHeight)];
	[path relativeLineToPoint:NSMakePoint(-hWidth, mHeight)];
	[path closePath];
	[path fill];
	PSFillOval(x1 - (dotWidth / 2.0), y1-(pSize /12), dotWidth,  dotWidth);
}
/********************************/
/********************************/
void NSLogRect(NSString *name, CGRect rect)
{
    NSLog(@"%@ dimensions %f %f %f %f", name, CGRectGetMinX(rect),CGRectGetMinY(rect), CGRectGetMaxX(rect),CGRectGetMaxY(rect));
}
/********************************/
void PSDragArrow(NSPoint midArrow, float pSize)
{
    float nextX = midArrow.x;
    float nextY = midArrow.y;
    float length = pSize * .3;
    float arrow = length * .3;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.5];
    [path moveToPoint:NSMakePoint(nextX, nextY)];
    nextX -= length;
    [path lineToPoint:NSMakePoint(nextX , nextY)];
    [path lineToPoint:NSMakePoint(nextX+arrow, nextY-arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    [path lineToPoint:NSMakePoint(nextX+arrow, nextY+arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    nextX += (length * 2.0);
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    [path lineToPoint:NSMakePoint(nextX-arrow, nextY-arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    [path lineToPoint:NSMakePoint(nextX-arrow, nextY+arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    nextX -= length;
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    nextY -= length;
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    [path lineToPoint:NSMakePoint(nextX-arrow, nextY+arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    [path lineToPoint:NSMakePoint(nextX+arrow, nextY+arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    nextY += (length * 2.0);
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    [path lineToPoint:NSMakePoint(nextX-arrow, nextY-arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    [path lineToPoint:NSMakePoint(nextX+arrow, nextY-arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    
    [path closePath];
    [path stroke];
}
/******************************/
#define ARROW_SHIFT 0.25
#define ACC_OFFSET 0.10
#define PLUS_OFFSET 0.20
#define PLUS_WIDTH 0.125
#define HPLUS_WIDTH (PLUS_WIDTH * .5)
/******************************/
void PSPlus(float x1, float y1, float pSize)
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 12.0];
    [path moveToPoint:NSMakePoint(x1 - PLUS_WIDTH * pSize, y1)];
    [path lineToPoint:NSMakePoint(x1 + PLUS_WIDTH * pSize, y1)];
    [path moveToPoint:NSMakePoint(x1 , y1 - PLUS_WIDTH * pSize)];
    [path lineToPoint:NSMakePoint(x1, y1 + PLUS_WIDTH * pSize)];
    [path closePath];
    [path stroke];   
}
/******************************/
void PSSharpButton(NSPoint midPoint, float pSize)
{
    [NSApp setMusicFont:pSize];
    midPoint.x -= pSize * 0.1;
    placeMusicCharAt(CGSharp, 1, midPoint.x - pSize * ACC_OFFSET, midPoint.y, pSize);
    PSAccArrowUp(midPoint.x + pSize * ARROW_SHIFT, midPoint.y, pSize * 1.5);

}
/******************************/
void PSFlatButton(NSPoint midPoint, float pSize)
{
    midPoint.x -= pSize * 0.1;
    [NSApp setMusicFont:pSize];
    placeMusicCharAt(CGFlat, 1, midPoint.x - pSize * ACC_OFFSET, midPoint.y, pSize);
    PSAccArrowDown(midPoint.x + pSize * ARROW_SHIFT, midPoint.y, pSize * 1.5);
    
}
/******************************/
void PSRestButton(NSPoint midPoint, float pSize)
{
    [NSApp setMusicFont:pSize];
    placeMusicCharAt(CGQuarterRest, 1, midPoint.x, midPoint.y, pSize * .8);
    PSPlus(midPoint.x - pSize * PLUS_OFFSET, midPoint.y + (pSize * 0.1), pSize);
}
/******************************/
void PSUndoButton(NSPoint midPoint, float pSize)
{
    midPoint.x += pSize * .1;
    float x1 = midPoint.x + pSize * .3;
    float x2 = midPoint.x;
    float x3 = midPoint.x - pSize * .3;
    float y1 = midPoint.y - (pSize * .1);
    float y2 = midPoint.y + pSize * .22;
    float y3 = midPoint.y;
    PSCurveArrow( x1,  y1,  x2,  y2,  x3,  y3, pSize / 12.0, pSize*.75);
}
/******************************/
void PSFillRect(NSRect aRect)
{
    NSBezierPath *path = [NSBezierPath bezierPathWithRect:aRect];
    [path closePath];
    [path fill];
}
/*********************************/
/*********************************/
void PSSlurOutlet(NSPoint p1, NSPoint p2, NSPoint p3, NSPoint p4, NSPoint p5, float pSize)
{
	[[NSColor colorWithCalibratedRed:0.4 green:0.4 blue:0.8 alpha:1.0] set];
	NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 48.0];
    [path moveToPoint:p1];
    [path lineToPoint:p4];
    [path lineToPoint:p5];
    [path lineToPoint:p3];
//    [path lineToPoint:p1];
//    [path closePath];
    [path stroke];
}
/*********************************/
void PSNewSlur5Point(float x0, float y0, float xmax, float ymax, float x3, float y3, NSPoint p4, NSPoint p5, float pSize, float thick)
{
	float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
	float phi, thickness, angle, yrmax, xrmax, dxy, mid, dxy1, dxy2;
	NSBezierPath *path2;
	NSAffineTransform *t = [NSAffineTransform transform];
	
	xr0 = yr0 = yr3 = 0.0;
	if (x3 - x0 < MIN_SLUR_SIZE) {
		mid = (x3 + x0) / 2;
		x0 = mid - 1.5;
		x3 = mid + 1.5;
	}
	thickness = thick;
	angle = atan2((y3-y0),(x3-x0));
	path = [NSBezierPath bezierPath];
	[t translateXBy:x0 yBy:y0];
	[t rotateByRadians:angle];
	xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2));
	phi = atan2((ymax - y0),(xmax - x0)) - angle;
	dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
	yrmax = sin(phi) * dxy;
	xrmax = cos(phi) * dxy;
    
	phi = atan2((p4.y - y0),(p4.x - x0)) - angle;
	dxy1 = sqrt(pow((p4.y - y0), 2) + pow((p4.x - x0), 2));
	yr1 = sin(phi) * dxy1;
	xr1 = cos(phi) * dxy1;
	
	phi = atan2((p5.y - y0),(p5.x - x0)) - angle;
	dxy2 = sqrt(pow((p5.y - y0), 2) + pow((p5.x - x0), 2));
	yr2 = sin(phi) * dxy2;
	xr2 = cos(phi) * dxy2;
	
    //	yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
    //	yr2 = yr1;
    //	xr1 = xrmax - ((xrmax - xr0) * SLUR_DIV);
    //	xr2 = xrmax + ((xr3 - xrmax) * SLUR_DIV);
    
	[path setLineWidth:0.25];
	[path moveToPoint:NSMakePoint(xr0, yr0)];
	[path curveToPoint:NSMakePoint(xr3, yr3)
		 controlPoint1:NSMakePoint(xr1, yr1)
		 controlPoint2:NSMakePoint(xr2, yr2)];
	if (yr1 < yr0) yr1 += thickness;
	else yr1 -= thickness;
	if (yr2 < yr3) yr2 += thickness;
	else yr2 -= thickness;
	
	[path curveToPoint:NSMakePoint(xr0, yr0)
		 controlPoint1:NSMakePoint(xr2, yr2)
		 controlPoint2:NSMakePoint(xr1, yr1)];
	[path closePath];
    path2 = [t transformBezierPath:path];
	[path2 fill];
}
/*********************************/
void PSNewCurve5Point(float x0, float y0, float xmax, float ymax, float x3, float y3, NSPoint p4, NSPoint p5, float width, float curve)
{
	float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
	float phi, angle, yrmax, xrmax, dxy, mid, dxy1, dxy2;
	NSBezierPath *path2;
	NSAffineTransform *t = [NSAffineTransform transform];
	xr0 = yr0 = yr3 = 0.0;
	if (x3 - x0 < MIN_SLUR_SIZE) {
		mid = (x3 + x0) / 2;
		x0 = mid - 1.5;
		x3 = mid + 1.5;
	}
	angle = atan2((y3-y0),(x3-x0));
	[t translateXBy:x0 yBy:y0];
	[t rotateByRadians:angle];
	xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2));
	phi = atan2((ymax - y0),(xmax - x0)) - angle;
	dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
	yrmax = sin(phi) * dxy;
	xrmax = cos(phi) * dxy;
	
	phi = atan2((p4.y - y0),(p4.x - x0)) - angle;
	dxy1 = sqrt(pow((p4.y - y0), 2) + pow((p4.x - x0), 2));
	yr1 = sin(phi) * dxy1;
	xr1 = cos(phi) * dxy1;
	
	phi = atan2((p5.y - y0),(p5.x - x0)) - angle;
	dxy2 = sqrt(pow((p5.y - y0), 2) + pow((p5.x - x0), 2));
	yr2 = sin(phi) * dxy2;
	xr2 = cos(phi) * dxy2;
	
	
    //	yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
    //	yr2 = yr1;
    //	xr1 = xrmax - ((xrmax - xr0) * curve);
    //	xr2 = xrmax + ((xr3 - xrmax) * curve);
    path = [NSBezierPath bezierPath];
	[path moveToPoint:NSMakePoint(xr0, yr0)];
	[path curveToPoint:NSMakePoint(xr3, yr3)
		 controlPoint1:NSMakePoint(xr1, yr1)
		 controlPoint2:NSMakePoint(xr2, yr2)];
    [path setLineWidth:width];
    path2 = [t transformBezierPath:path];
	[path2 stroke];
}
/*********************************/
void PSSquiggle(float x1, float y1, float x2, float y2, float pSize, float lWidth, int rCode)
{
	int i;
    float angle, squiggleHeight,squiggleWidth;
    int numSquiggles;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    [NSApp setMusicFont:pSize/2.0];
    angle = atan2((y2-y1),(x2-x1));
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [t concat];
    path = [NSBezierPath bezierPath];
    
    if (rCode == SQUIGGLE1) {
        squiggleHeight = pSize * .2;
        squiggleWidth = pSize * .2;
        numSquiggles = iRound(aLength / (squiggleWidth * 4));

        [path moveToPoint:NSMakePoint(0.0, 0.0)];
        for (i = 0; i < numSquiggles; ++i) {
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, squiggleHeight)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, squiggleHeight)];
        }
    }
    if (rCode == SQUIGGLE2) {
        squiggleHeight = pSize * .2;
        squiggleWidth = pSize * .1;
        numSquiggles = iRound(aLength / (squiggleWidth * 4));
        [path moveToPoint:NSMakePoint(0.0, 0.0)];
        for (i = 0; i < numSquiggles; ++i) {
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, squiggleHeight)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, squiggleHeight)];
        }
    }
    else if (rCode == SQUIGGLE3) {
        squiggleHeight = pSize * .075;
        squiggleWidth = pSize * .15;
        numSquiggles = iRound(aLength / (squiggleWidth * 4));
        [path moveToPoint:NSMakePoint(0.0, 0.0)];
        for (i = 0; i < numSquiggles; ++i) {
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, squiggleHeight)
                         controlPoint1:NSMakePoint(0.0, squiggleHeight * .33)
                         controlPoint2:NSMakePoint(squiggleWidth * .67, squiggleHeight)];
            
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)
                         controlPoint1:NSMakePoint(squiggleWidth * .33, 0.0)
                         controlPoint2:NSMakePoint(squiggleWidth, -squiggleHeight * .67)];
            
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)
                         controlPoint1:NSMakePoint(0.0, -squiggleHeight * .33)
                         controlPoint2:NSMakePoint(squiggleWidth * .67, -squiggleHeight )];
            
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, squiggleHeight)
                         controlPoint1:NSMakePoint(squiggleWidth * .33, 0.0)
                         controlPoint2:NSMakePoint(squiggleWidth, squiggleHeight * .67)];            
        }
    }
    else if (rCode == SQUIGGLE4) {
        squiggleHeight = pSize * .15;
        squiggleWidth = pSize * .15;
        numSquiggles = iRound(aLength / (squiggleWidth * 4));
        [path moveToPoint:NSMakePoint(0.0, 0.0)];
        for (i = 0; i < numSquiggles; ++i) {
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, squiggleHeight)
                         controlPoint1:NSMakePoint(0.0, squiggleHeight * .5)
                         controlPoint2:NSMakePoint(squiggleWidth * .5, squiggleHeight)];
            
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)
                        controlPoint1:NSMakePoint(squiggleWidth * .5, 0.0)
                        controlPoint2:NSMakePoint(squiggleWidth, -squiggleHeight * .5)];
            
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)
                         controlPoint1:NSMakePoint(0.0, -squiggleHeight *.5)
                         controlPoint2:NSMakePoint(squiggleWidth * .5, -squiggleHeight )];
            
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, squiggleHeight)
                         controlPoint1:NSMakePoint(squiggleWidth * .5, 0.0)
                         controlPoint2:NSMakePoint(squiggleWidth, squiggleHeight * .5)];

        }
    }
    else if (rCode == SQUIGGLE5) {
        squiggleHeight = pSize * .2;
        squiggleWidth = pSize * .2;
        numSquiggles = iRound(aLength / (squiggleWidth * 2));
        [path moveToPoint:NSMakePoint(0.0, 0.0)];
        for (i = 0; i < numSquiggles; ++i) {
            [path relativeLineToPoint:NSMakePoint(0.0, squiggleHeight)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, 0.0)];
            [path relativeLineToPoint:NSMakePoint(0.0, -squiggleHeight * 2.0)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, 0.0)];
            [path relativeLineToPoint:NSMakePoint(0.0, squiggleHeight)];
        }
    }
    else if (rCode == SQUIGGLE6) {
        float dia = pSize * .35;
        float leadX = dia * 1.25;
        float leadY = dia * .5;
        float cp = dia * .7;
        float totalLead = leadX * 1.5;
        
        numSquiggles = iRound((aLength - totalLead) / dia * 1.43);
        [path moveToPoint:NSMakePoint(0.0, 0.0)];
        [path relativeCurveToPoint:NSMakePoint(leadX, leadY)
                     controlPoint1:NSMakePoint(leadX * .33, leadY)
                     controlPoint2:NSMakePoint(leadX * .67, leadY)];
       
        for (i = 0; i < numSquiggles; ++i) {
            [path relativeCurveToPoint:NSMakePoint(0, -dia)
                         controlPoint1:NSMakePoint(cp, 0)
                         controlPoint2:NSMakePoint(cp, -dia)];
            
            [path relativeCurveToPoint:NSMakePoint(0, dia)
                         controlPoint1:NSMakePoint(-cp, 0)
                         controlPoint2:NSMakePoint(-cp, dia)];
            if (i < numSquiggles - 1)
                [path relativeLineToPoint:NSMakePoint(cp, 0)];
        }
        [path relativeCurveToPoint:NSMakePoint(leadX, -leadY)
                     controlPoint1:NSMakePoint(leadX * .33, 0)
                     controlPoint2:NSMakePoint(leadX * .67, 0)];
        
    }

    [path setLineWidth:lWidth];
    [path stroke];
    [t invert];
    [t concat];
}
/************************************/
void PSSquiggle6Start(float x1, float y1, float x2, float y2, float pSize, float lWidth, int rCode)
{
	int i;
    float angle;
    int numSquiggles;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    [NSApp setMusicFont:pSize/2.0];
    angle = atan2((y2-y1),(x2-x1));
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [t concat];
    path = [NSBezierPath bezierPath];
    
    float dia = pSize * .35;
    float leadX = dia * 1.25;
    float leadY = dia * .5;
    float cp = dia * .7;
    float totalLead = leadX * .75;
    
    numSquiggles = iRound((aLength - totalLead) / dia * 1.43);
    [path moveToPoint:NSMakePoint(0.0, 0.0)];
    [path relativeCurveToPoint:NSMakePoint(leadX, leadY)
                 controlPoint1:NSMakePoint(leadX * .33, leadY)
                 controlPoint2:NSMakePoint(leadX * .67, leadY)];
    
    for (i = 0; i < numSquiggles; ++i) {
        [path relativeCurveToPoint:NSMakePoint(0, -dia)
                     controlPoint1:NSMakePoint(cp, 0)
                     controlPoint2:NSMakePoint(cp, -dia)];
        
        [path relativeCurveToPoint:NSMakePoint(0, dia)
                     controlPoint1:NSMakePoint(-cp, 0)
                     controlPoint2:NSMakePoint(-cp, dia)];
        if (i < numSquiggles - 1)
            [path relativeLineToPoint:NSMakePoint(cp, 0)];
    }
    [path setLineWidth:lWidth];
    [path stroke];
    [t invert];
    [t concat];
}
/************************************/
void PSSquiggle6Middle(float x1, float y1, float x2, float y2, float pSize, float lWidth, int rCode)
{
	int i;
    float angle;
    int numSquiggles;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    [NSApp setMusicFont:pSize/2.0];
    angle = atan2((y2-y1),(x2-x1));
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [t concat];
    path = [NSBezierPath bezierPath];
    
    float dia = pSize * .35;
    float leadY = dia * .5;
    float cp = dia * .7;
    float totalLead = 0.0;
    
    numSquiggles = iRound((aLength - totalLead) / dia * 1.43);
    [path moveToPoint:NSMakePoint(0.0, leadY)];
    
    for (i = 0; i < numSquiggles; ++i) {
        [path relativeCurveToPoint:NSMakePoint(0, -dia)
                     controlPoint1:NSMakePoint(cp, 0)
                     controlPoint2:NSMakePoint(cp, -dia)];
        
        [path relativeCurveToPoint:NSMakePoint(0, dia)
                     controlPoint1:NSMakePoint(-cp, 0)
                     controlPoint2:NSMakePoint(-cp, dia)];
        if (i < numSquiggles - 1)
            [path relativeLineToPoint:NSMakePoint(cp, 0)];
    }
    [path setLineWidth:lWidth];
    [path stroke];
    [t invert];
    [t concat];
}
/************************************/
void PSSquiggle6End(float x1, float y1, float x2, float y2, float pSize, float lWidth, int rCode)
{
	int i;
    float angle;
    int numSquiggles;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    angle = atan2((y2-y1),(x2-x1));
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [t concat];
    path = [NSBezierPath bezierPath];
    float dia = pSize * .35;
    float leadX = dia * 1.25;
    float leadY = dia * .5;
    float cp = dia * .7;
    float totalLead = leadX * .75;
    
    numSquiggles = iRound((aLength - totalLead) / dia * 1.43);
    [path moveToPoint:NSMakePoint(0.0, leadY)];
    
    for (i = 0; i < numSquiggles; ++i) {
        [path relativeCurveToPoint:NSMakePoint(0, -dia)
                     controlPoint1:NSMakePoint(cp, 0)
                     controlPoint2:NSMakePoint(cp, -dia)];
        
        [path relativeCurveToPoint:NSMakePoint(0, dia)
                     controlPoint1:NSMakePoint(-cp, 0)
                     controlPoint2:NSMakePoint(-cp, dia)];
        if (i < numSquiggles - 1)
            [path relativeLineToPoint:NSMakePoint(cp, 0)];
    }
           [path relativeCurveToPoint:NSMakePoint(leadX, -leadY)
                        controlPoint1:NSMakePoint(leadX * .33, 0)
                        controlPoint2:NSMakePoint(leadX * .67, 0)];
    
    [path setLineWidth:lWidth];
    [path stroke];
    [t invert];
    [t concat];
}
/*******************************/
void PSDrawFreehand(float x1, float y1, float x2, float y2, NSMutableArray *pointList, float lineWidth, BOOL isClosed, int fillMethod, NSColor *lineColor, NSColor *fillColor, BOOL arrowStart, BOOL arrowEnd, float pSize)
{
    NSEnumerator *enum1 = [pointList objectEnumerator];
    PointData *data;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
                       
    while ((data = [enum1 nextObject])) {
        [path lineToPoint:NSMakePoint(data.xPos, data.yPos)];
        
    }
    [path setLineWidth:lineWidth];
    if (isClosed) [path closePath];
    if (fillMethod == FRAME_ONLY) {
        [lineColor set];
        [path stroke];
    }
    else if (fillMethod == FILL_ONLY) {
        [fillColor set];
        [path fill];
    }
    else {
        [fillColor set];
        [path fill];
        [lineColor set];
        [path stroke];
    }
    if (arrowEnd && !isClosed) {
		float ax1, ax2, ay1, ay2;
		if ([pointList count] == 0) {
			ax1 = x1;
			ay1 = y1;
			ax2 = x2;
			ay2 = y2;
		}
		else if ([pointList count] == 1) {
			ax1 = x2;
			ay1 = y2;
			ax2 = [[pointList lastObject] xPos];
			ay2 = [[pointList lastObject] yPos];
		}
		else {
			ax1 = [[pointList objectAtIndex:[pointList count] - 2] xPos];
			ay1 = [[pointList objectAtIndex:[pointList count] - 2] yPos];
			ax2 = [[pointList lastObject] xPos];
			ay2 = [[pointList lastObject] yPos];
		}
		arrowhead(pSize/18.0, ax1, ay1, ax2, ay2);
	}
	if (arrowStart && !isClosed) {
		arrowhead(pSize/18.0, x2, y2, x1, y1);
	}

}
/*******************************/
void PSDrawFreehandExtra(float x1, float y1, float x2, float y2, NSMutableArray *pointList, float lineWidth, NSPoint extra)
{
    NSEnumerator *enum1 = [pointList objectEnumerator];
    PointData *data;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    
    while ((data = [enum1 nextObject])) {
        [path lineToPoint:NSMakePoint(data.xPos, data.yPos)];
        
    }
    if (extra.x != 0.0 && extra.y != 0.0) [path lineToPoint:extra];

    [path setLineWidth:lineWidth];
    [path stroke];
}
/*******************************/
/******************************/
void calcExtraPoint(float x0p, float y0p, float xmax, float ymax, float x3p, float y3p, float *newX4, float *newY4, float *newX5, float *newY5)
{
	float xr0, yr0, xr3, yr3;
	float phi, angle, yrmax, xrmax, dxy;
	NSAffineTransform *t = [NSAffineTransform transform];
	xr0 = yr0 = yr3 = 0.0;
	angle = atan2((y3p-y0p),(x3p-x0p));
	[t translateXBy:x0p yBy:y0p];
	[t rotateByRadians:angle];
	[t concat];
	xr3 = sqrt(pow((y3p - y0p), 2) + pow((x3p - x0p), 2));
	phi = atan2((ymax - y0p),(xmax - x0p)) - angle;
	dxy = sqrt(pow((ymax - y0p), 2) + pow((xmax - x0p), 2));
	yrmax = sin(phi) * dxy;
	xrmax = cos(phi) * dxy;
    float cp1x = 0.0 + (.667 * (xrmax - 0.0));
    float cp1y = 0.0 + (.667 * (yrmax - 0.0));
    float cp2x = xr3 + (.667 * (xrmax - xr3));
    float cp2y = 0.0 + (.667 * (yrmax - 0.0));
    NSPoint newPoint1 = [t transformPoint:NSMakePoint(cp1x, cp1y)];
    NSPoint newPoint2 = [t transformPoint:NSMakePoint(cp2x, cp2y)];
	*newX4 = newPoint1.x;
	*newY4 = newPoint1.y;
	*newX5 = newPoint2.x;
	*newY5 = newPoint2.y;
	[t invert];
	[t concat];
}
/*******************************/
void addCurveSegment (NSBezierPath *path, NSPoint p1, NSPoint p2, NSPoint p3)
{
    float x4, y4, x5, y5;
    calcExtraPoint(p1.x, p1.y,p2.x, p2.y, p3.x, p3.y, &x4, &y4, &x5, &y5);
    [path curveToPoint:p3
         controlPoint1:NSMakePoint(x4, y4)
         controlPoint2:NSMakePoint(x5, y5)];
}
/*******************************/
void PSDrawFreehandCurve(float x1, float y1, float x2, float y2, NSMutableArray *pointList, float lineWidth, BOOL isClosed, int fillMethod, NSColor *lineColor, NSColor *fillColor, BOOL arrowStart, BOOL arrowEnd, float pSize)
{
    PointData *data;
    path = [NSBezierPath bezierPath];
    float nextX, nextY;
    float prevX = x1;
    float prevY = y1;
    float midX = x2;
    float midY = y2;
    
    if ((!isClosed  && fillMethod == FRAME_ONLY) || [pointList count] == 0 ) {
        [path moveToPoint:NSMakePoint(x1, y1)];
        prevX = x1;
        prevY = y1;
        midX = x2;
        midY = y2;
        [path lineToPoint:NSMakePoint(prevX + ((midX-prevX) * .667), prevY + ((midY-prevY) * .667))];
    }
    else {
        prevX = [[pointList lastObject] xPos];
        prevY = [[pointList lastObject] yPos];
        midX = x1;
        midY = y1;
        nextX = x2;
        nextY = y2;
        [path moveToPoint:NSMakePoint(prevX + ((midX - prevX) * .333), prevY + ((midY - prevY) * .333))];
        [path lineToPoint:NSMakePoint(prevX + ((midX-prevX) * .667), prevY + ((midY-prevY) * .667))];
        addCurveSegment(path, NSMakePoint(prevX + ((midX-prevX) * .667), prevY + ((midY-prevY) * .667)),
                        NSMakePoint (midX, midY),
                        NSMakePoint(midX + ((nextX-midX) * .333), midY + ((nextY-midY) * .333)));
        [path lineToPoint:NSMakePoint(midX + ((nextX-midX) * .667), midY + ((nextY-midY) * .667))];
        prevX = midX;
        prevY = midY;
        midX = nextX;
        midY = nextY;
    }
    if ([pointList count] == 0) {
        [path lineToPoint:NSMakePoint(x2, y2)];
    }
    else {
        int i;
        for (i = 0; i < [pointList count]; ++i) {
            data = [pointList objectAtIndex:i];
            nextX = data.xPos;
            nextY = data.yPos;
            addCurveSegment(path, NSMakePoint(prevX + ((midX-prevX) * .667), prevY + ((midY-prevY) * .667)),
                            NSMakePoint (midX, midY),
                            NSMakePoint(midX + ((nextX-midX) * .333), midY + ((nextY-midY) * .333)));
            [path lineToPoint:NSMakePoint(midX + ((nextX-midX) * .667), midY + ((nextY-midY) * .667))];
            prevX = midX;
            prevY = midY;
            midX = nextX;
            midY = nextY;
        }
        if ((!isClosed  && fillMethod == FRAME_ONLY) || [pointList count] == 0) [path lineToPoint:NSMakePoint(nextX, nextY)];
        else 
            addCurveSegment(path, NSMakePoint(prevX + ((midX-prevX) * .667), prevY + ((midY-prevY) * .667)),
                            NSMakePoint (midX, midY),
                            NSMakePoint(midX + ((x1-midX) * .333), midY + ((y1-midY) * .333)));
    }
    [path setLineWidth:lineWidth];
    if (isClosed) [path closePath];
    if (fillMethod == FRAME_ONLY) {
        [lineColor set];
        [path stroke];
    }
    else if (fillMethod == FILL_ONLY) {
        [fillColor set];
        [path fill];
    }    
    else {
        [fillColor set];
        [path fill];
        [lineColor set];
        [path stroke];      
    }
    if (arrowEnd && !isClosed) {
		float ax1, ax2, ay1, ay2;
		if ([pointList count] == 0) {
			ax1 = x1;
			ay1 = y1;
			ax2 = x2;
			ay2 = y2;
		}
		else if ([pointList count] == 1) {
			ax1 = x2;
			ay1 = y2;
			ax2 = [[pointList lastObject] xPos];
			ay2 = [[pointList lastObject] yPos];
		}
		else {
			ax1 = [[pointList objectAtIndex:[pointList count] - 2] xPos];
			ay1 = [[pointList objectAtIndex:[pointList count] - 2] yPos];
			ax2 = [[pointList lastObject] xPos];
			ay2 = [[pointList lastObject] yPos];
		}
		arrowhead(pSize/18.0, ax1, ay1, ax2, ay2);
	}
	if (arrowStart && !isClosed) {
		arrowhead(pSize/18.0, x2, y2, x1, y1);
	}

}
/*******************************/
void PSPianoMidArrow(float x1, float y1, float x2, float y2, float pSize, float width)
{
    float ht = (pSize * .5);
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, ht)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, -ht)];
    [path lineToPoint:NSMakePoint(x2, y2)];
	[path setLineWidth:width];
	[path stroke];
    arrowhead(pSize/18.0, x1, y1, x2, y2);

}
/*********************************/
/*********************************/
void PSPianoHump(float x1, float y1, float x2, float y2, float midX, float pSize, float width, int withBarArrow)
{
    float ht = (pSize * .5);
    path = [NSBezierPath bezierPath];
	if (withBarArrow == START_BAR || withBarArrow == END_BAR ) {
	    [path moveToPoint:NSMakePoint(x1, y1 + pSize * .4)];
		[path lineToPoint:NSMakePoint(x1, y1)];
	}
	else {
	    [path moveToPoint:NSMakePoint(x1, y1)];
	}
    [path lineToPoint:NSMakePoint(midX - (ht / 2.0), y1)];
    [path lineToPoint:NSMakePoint(midX, y1 + ht)];
    [path lineToPoint:NSMakePoint(midX + (ht / 2.0), y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
	if (withBarArrow == END_BAR) [path lineToPoint:NSMakePoint(x2, y2 + pSize * .4)];
    [path setLineWidth:width];
    [path stroke];
	if (withBarArrow == END_ARROW) {
		arrowhead(pSize/18.0, x1, y1, x2, y1);
	}
}
/*********************************/
void PSPianoHumpStart(float x1, float y1, float x2, float y2, float pSize, float width, int withBarArrow, NSMutableArray *pointList)
{
    float ht = (pSize * .5);
	float midX;
	float startX = 10000.0;
	if ([pointList count]) startX = [[pointList objectAtIndex:0] xPos];
    path = [NSBezierPath bezierPath];
	if (startX > x1) {
		if (withBarArrow == START_BAR || withBarArrow == END_BAR || withBarArrow == END_ARROW) {
			[path moveToPoint:NSMakePoint(x1, y1 + pSize * .4)];
			[path lineToPoint:NSMakePoint(x1, y1)];
		}
		else {
			[path moveToPoint:NSMakePoint(x1, y1)];
		}
	}
	else [path moveToPoint:NSMakePoint(startX - ht / 2.0, y1)];
	
	NSEnumerator *enum1 = [pointList objectEnumerator];
	PointData *data;
	while ((data = [enum1 nextObject])) {
		midX = [data xPos];
		[path lineToPoint:NSMakePoint(midX - ht / 2.0, y1)];
		[path lineToPoint:NSMakePoint(midX, y1 + ht)];
		[path lineToPoint:NSMakePoint(midX + ht / 2.0, y1)];
	}
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path stroke];
}
/*********************************/
void PSPianoHumpMiddle(float x1, float y1, float x2, float y2, float pSize, float width, int withBarArrow, NSMutableArray *pointList)
{
    float ht = (pSize * .5);
	float midX;
	float startX = 100000.0;
	float endX = 0.0;
	if ([pointList count]) {
		startX = [[pointList objectAtIndex:0] xPos];
		endX = [[pointList lastObject] xPos];
	}
    path = [NSBezierPath bezierPath];
	if (startX > x1)
		[path moveToPoint:NSMakePoint(x1, y1)];
	else [path moveToPoint:NSMakePoint(startX - ht / 2.0, y1)];
	NSEnumerator *enum1 = [pointList objectEnumerator];
	PointData *data;
	while ((data = [enum1 nextObject])) {
		midX = [data xPos];
		[path lineToPoint:NSMakePoint(midX - ht / 2.0, y1)];
		[path lineToPoint:NSMakePoint(midX, y1 + ht)];
		[path lineToPoint:NSMakePoint(midX + ht / 2.0, y1)];
	}
	if (endX < x2) [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path stroke];
}

/*********************************/
void PSPianoHumpEnd(float x1, float y1, float x2, float y2, float pSize, float width, int withBarArrow, NSMutableArray *pointList)
{
    float ht = (pSize * .5);
	float midX;
	float endX = 0.0;
	if ([pointList count]) endX = [[pointList lastObject] xPos];
    path = [NSBezierPath bezierPath];
	[path moveToPoint:NSMakePoint(x1, y1)];
	NSEnumerator *enum1 = [pointList objectEnumerator];
	PointData *data;
	while ((data = [enum1 nextObject])) {
		midX = [data xPos];
		[path lineToPoint:NSMakePoint(midX - ht / 2.0, y1)];
		[path lineToPoint:NSMakePoint(midX, y1 + ht)];
		[path lineToPoint:NSMakePoint(midX + ht / 2.0, y1)];
	}
	if (endX < x2) {
		[path lineToPoint:NSMakePoint(x2, y2)];
		if (withBarArrow == END_BAR || withBarArrow == END_BAR_ONLY) {
			[path lineToPoint:NSMakePoint(x2, y2 + pSize * .4)];
		}
	}
    [path setLineWidth:width];
    [path stroke];
	if (withBarArrow == END_ARROW && endX < x2) arrowhead(pSize/18.0, x1, y1, x2, y1);
}
/*********************************/
void PSPianoHumpComplete(float x1, float y1, float x2, float y2, float pSize, float width, int withBarArrow, NSMutableArray *pointList)
{
    float ht = (pSize * .5);
	float midX;
	float startX = 100000.0;
	float endX = 0.0;
	if ([pointList count]) {
		startX = [[pointList objectAtIndex:0] xPos];
		endX = [[pointList lastObject] xPos];
	}
    path = [NSBezierPath bezierPath];
	if (startX > x1) {
		if (withBarArrow == START_BAR || withBarArrow == END_BAR || withBarArrow == END_ARROW) {
			[path moveToPoint:NSMakePoint(x1, y1 + pSize * .4)];
			[path lineToPoint:NSMakePoint(x1, y1)];
		}
		else {
			[path moveToPoint:NSMakePoint(x1, y1)];
		}
	}
	else [path moveToPoint:NSMakePoint(startX - ht / 2.0, y1)];
	NSEnumerator *enum1 = [pointList objectEnumerator];
	PointData *data;
	while ((data = [enum1 nextObject])) {
		midX = [data xPos];
		[path lineToPoint:NSMakePoint(midX - ht / 2.0, y1)];
		[path lineToPoint:NSMakePoint(midX, y1 + ht)];
		[path lineToPoint:NSMakePoint(midX + ht / 2.0, y1)];
	}
	if (endX < x2) {
		[path lineToPoint:NSMakePoint(x2, y2)];
		if (withBarArrow == END_BAR || withBarArrow == END_BAR_ONLY) {
			[path lineToPoint:NSMakePoint(x2, y2 + pSize * .4)];
		}
	}
    [path setLineWidth:width];
    [path stroke];
	if (withBarArrow == END_ARROW && endX < x2) arrowhead(pSize/18.0, x1, y1, x2, y1);
}
/*********************************/
/********************************/
void placeCypherCharAt(CGGlyph buffer[], size_t len, float xPos, float yPos, NSFont *font)
{
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] graphicsPort];
	CGContextSaveGState(cgContext);
    
    
    CGPoint positions[len];
    CGSize advances[len];
    CGFontRef cFont = CTFontCopyGraphicsFont((CTFontRef)font, nil);
    
    CTFontGetAdvancesForGlyphs((CTFontRef)font, kCTFontDefaultOrientation, buffer, advances, len);
    for (NSInteger i = 0; i < len; ++i) {
        positions[i] = CGPointMake(xPos, yPos);
        CGSize advance = advances[i];
        xPos += advance.width;
        yPos += advance.height;
    }
    CGContextSaveGState(cgContext);
    CGContextSetFont(cgContext, cFont);
    CGContextSetFontSize(cgContext, [font pointSize]);
    CGContextSetTextMatrix( cgContext, CGAffineTransformIdentity);
    CGContextShowGlyphsAtPositions(cgContext, buffer, positions, len);
    CGContextRestoreGState(cgContext);
    
}
/*******************************************/
void drawSquareHook(float x1, float y1, float x2, float y2, float width)
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x1, y2)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path setLineCapStyle:NSButtLineCapStyle];
    [path stroke];
}
/*******************************************/
void drawSquareGiftHook(float x1, float y1, float x2, float y2, float width)
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path setLineCapStyle:NSButtLineCapStyle];
    [path stroke];
}

/*******************************************/
void drawSquareHookArrow(float x1, float y1, float x2, float y2, float width, float pSize)
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x1, y2)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path setLineCapStyle:NSButtLineCapStyle];
    [path stroke];
    arrowhead(pSize/14.0, x1, y2, x2, y2);
    
}
/*******************************************/
void drawAngleArrow(float x1, float y1, float x2, float y2, float width, float pSize)
{
    float offX = pSize * .4;
    float offY = pSize * .4;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1-offX, y1- offY)];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path setLineCapStyle:NSButtLineCapStyle];
    [path stroke];
    arrowhead(pSize/14.0, x1, y1, x2, y2);
}
/*******************************************/
#define PSCYPHER_END (pSize * .25)

/*******************************************/
void PSTupletBracketCypher(float x1, float y1, float x2, float y2, float pSize, float nWidth, int dir)
{
    float centreX = x1 + ((x2 - x1) / 2);
    float centreY = y1 + ((y2 - y1) / 2);
    float ratio = (x2 - x1 != 0.0 ? (y2 - y1)/(x2 - x1) : 0.0);
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1 + (PSCYPHER_END * (dir * -1)))];
    [path curveToPoint:NSMakePoint(centreX-nWidth,centreY-(nWidth * ratio))
         controlPoint1:NSMakePoint(x1, y1) controlPoint2:NSMakePoint((x1 + centreX-nWidth) / 2.0, y1)];
    
    
    [path moveToPoint:NSMakePoint(centreX+nWidth,centreY-(nWidth * ratio))];
    [path curveToPoint:NSMakePoint(x2, y2 + (PSCYPHER_END * (dir * -1)))
         controlPoint1:NSMakePoint(((centreX+nWidth) + x2) / 2.0, y2) controlPoint2:NSMakePoint(x2, y2)];
	[path setLineWidth:PSTUPLET_LINE_WIDTH];
	[path stroke];
}
/*******************************************/
void placeFatCharAt(char *str, float xPos, float yPos, NSFont *font)
{
#ifdef NA_VERSION_3  // thy this....
	yPos += [font pointSize] * .1;
	xPos += 0.0;
#elif NA_VERSION_2  // thy this....
	yPos += [font pointSize] * .1;
	xPos += 0.0;
#else
	yPos -= [font pointSize] * .25;
	xPos += [font pointSize] * .1;
#endif
#ifdef _OSX_
	CGContextRef  cgContext = [[NSGraphicsContext currentContext] graphicsPort];
	CGContextSaveGState(cgContext);
    CGAffineTransform t = CGAffineTransformMakeScale(1.0,0.667);
	CGContextSetTextMatrix( cgContext, t);
    
    CGContextSetTextDrawingMode (cgContext, kCGTextFill);
    NSString *drawString = [NSString stringWithCString:str encoding:NSASCIIStringEncoding];
    NSPoint pos = NSMakePoint(xPos, yPos);
    [drawString drawAtPoint:pos withAttributes:@{NSFontAttributeName:font}];
  
    
//    CGFontRef cFont = CTFontCopyGraphicsFont((CTFontRef)font, nil);
//    CGContextSetFont(cgContext, cFont);
//    CGContextSetFontSize(cgContext, [font pointSize]);
//	  CGContextSetTextDrawingMode (cgContext, kCGTextFill);
//	  CGContextShowTextAtPoint(cgContext, xPos, yPos, str, strlen(str));
    
	CGContextRestoreGState(cgContext);
#else
    PSmoveto(xPos, yPos);
    PSshow(string);
#endif
}
/*******************************************/
void PSMedCClef(float x1, float y1, float pSize)
{
    float inc = pSize / 26.0;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1 + 3.0 * inc, y1 + 6.0 * inc)];
    [path curveToPoint:NSMakePoint(x1 + -2.0 * inc, y1 + 1.0 * inc)
         controlPoint1:NSMakePoint(x1 + -2.0 * inc, y1 + 6.0 * inc) controlPoint2:NSMakePoint(x1 + -2.0 * inc, y1 + 6.0 * inc)];
    [path lineToPoint:NSMakePoint(x1 + -2.0 * inc, y1 + -1.0 * inc)];
    
    [path curveToPoint:NSMakePoint(x1 + 3.0 * inc, y1 + -6.0 * inc)
         controlPoint1:NSMakePoint(x1 + -2.0 * inc, y1 + -6.0 * inc) controlPoint2:NSMakePoint(x1 + -2.0 * inc, y1 + -6.0 * inc)];
    
    [path lineToPoint:NSMakePoint(x1 + 3.0 * inc, y1 + -1.5 * inc)];
    
    [path curveToPoint:NSMakePoint(x1 + -1.5 * inc, y1 )
         controlPoint1:NSMakePoint(x1 + -1.5 * inc, y1 + -1.5 * inc) controlPoint2:NSMakePoint(x1 + -1.5 * inc, y1 + -1.0 * inc)];
    [path curveToPoint:NSMakePoint(x1 + 3.0 * inc, y1 + 1.5 * inc)
         controlPoint1:NSMakePoint(x1 + -1.5 * inc, y1 + 1.0 * inc) controlPoint2:NSMakePoint(x1 + -1.5 * inc, y1 + 1.5 * inc)];
    [path lineToPoint:NSMakePoint(x1 + 3.0 * inc, y1 + 6.0 * inc)];
    [path closePath];
    [path fill];
}
/*******************************************/
void PSMedFClef(float x1, float y1, float pSize)
{

    float inc = pSize / 26.0;
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1 + 5.0 * inc, y1 + 6.0 * inc)];
    [path curveToPoint:NSMakePoint(x1 + 0.0 * inc, y1 + 1.0 * inc)
         controlPoint1:NSMakePoint(x1 + 0.0 * inc, y1 + 6.0 * inc) controlPoint2:NSMakePoint(x1 + 0.0 * inc, y1 + 6.0 * inc)];
    [path lineToPoint:NSMakePoint(x1 + 0.0 * inc, y1 + -1.0 * inc)];
    
    [path curveToPoint:NSMakePoint(x1 + 5.0 * inc, y1 + -6.0 * inc)
         controlPoint1:NSMakePoint(x1 + 0.0 * inc, y1 + -6.0 * inc) controlPoint2:NSMakePoint(x1 + 0.0 * inc, y1 + -6.0 * inc)];
    
    [path lineToPoint:NSMakePoint(x1 + 5.0 * inc, y1 + -1.5 * inc)];
    
    [path curveToPoint:NSMakePoint(x1 + 0.5 * inc, y1 )
         controlPoint1:NSMakePoint(x1 + 0.5 * inc, y1 + -1.5 * inc) controlPoint2:NSMakePoint(x1 + 0.5 * inc, y1 + -1.0 * inc)];
    [path curveToPoint:NSMakePoint(x1 + 5.0 * inc, y1 + 1.5 * inc)
         controlPoint1:NSMakePoint(x1 + 0.5 * inc, y1 + 1.0 * inc) controlPoint2:NSMakePoint(x1 + 0.5 * inc, y1 + 1.5 * inc)];
    [path lineToPoint:NSMakePoint(x1 + 5.0 * inc, y1 + 6.0 * inc)];
    [path closePath];
    [path fill];
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1 + -5.0 * inc, y1 + -2.5 * inc)];
    [path lineToPoint:NSMakePoint(x1 + -5.0 * inc, y1 + 3.0 * inc)];
    [path curveToPoint:NSMakePoint(x1 + -0.5 * inc, y1 + 0.0 * inc)
         controlPoint1:NSMakePoint(x1 + -0.5 * inc, y1 + 3.0 * inc)
         controlPoint2:NSMakePoint(x1 + -0.5 * inc, y1 + 3.0 * inc)];
    [path lineToPoint:NSMakePoint(x1 + -0.5 * inc, y1 + -9.0 * inc)];
    [path lineToPoint:NSMakePoint(x1 + -1.0 * inc, y1 + -9.0 * inc)];
    [path lineToPoint:NSMakePoint(x1 + -1.0 * inc, y1 + -5.0 * inc)];

    [path curveToPoint:NSMakePoint(x1 + -2.5 * inc, y1 + -2.5 * inc)
         controlPoint1:NSMakePoint(x1 + -1.0 * inc, y1 + -3.0 * inc)
         controlPoint2:NSMakePoint(x1 + -1.5 * inc, y1 + -2.5 * inc)];
    [path lineToPoint:NSMakePoint(x1 + -5.0 * inc, y1 + -2.5 * inc)];
    [path closePath];
    [path fill];
}
void PSLachenClef(float x1, float y1, float pSize)
{
    float mult = 24.0 / pSize;
    float xOrigin = x1 + (1.0 * mult);
    float yOrigin = y1 - (16.0 * mult);
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(xOrigin + (5.0 * mult), yOrigin)];
    for (NSInteger i = 0; i < 4; i++) {
        [path relativeLineToPoint:NSMakePoint(0.0, (47.0 * mult))];
        [path relativeMoveToPoint:NSMakePoint(2.0 * mult, -47.0 * mult)];
    }
    [path setLineWidth:0.5 * mult];
    [path stroke];
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(xOrigin + (3.0 * mult), yOrigin + (52.0 * mult))];
    [path relativeLineToPoint:NSMakePoint(-1.0 * mult, -8.0 * mult)];
    [path relativeLineToPoint:NSMakePoint(12.0 * mult, 0.0)];
    [path relativeLineToPoint:NSMakePoint(-1.0 * mult, 8.0 * mult)];
    [path moveToPoint:NSMakePoint(xOrigin + (1.0 * mult), yOrigin + (33.0 * mult))];
    [path relativeLineToPoint:NSMakePoint(2.0 * mult, 2.0 * mult)];
    [path relativeLineToPoint:NSMakePoint(10.0 * mult, 0.0)];
    [path relativeLineToPoint:NSMakePoint(2.0 * mult, -2.0 * mult)];
    
    [path moveToPoint:NSMakePoint(xOrigin + (3.0 * mult), yOrigin)];
    [path relativeLineToPoint:NSMakePoint(-1.0 * mult,  25.0 * mult)];
    [path relativeLineToPoint:NSMakePoint(12.0 * mult, 0.0)];
    [path relativeLineToPoint:NSMakePoint(-1.0 * mult, -25.0 * mult)];
    [path setLineWidth:1.5 * mult];
    [path stroke];
}

void PSStringClef(float x1, float y1, float pSize) {
    float yPos = y1 - (pSize / 8.0);
    float xMid = x1 + (pSize / 6.0);
    NSRect aRect = NSMakeRect(xMid - pSize * .125, yPos - pSize * .1, pSize * .5, pSize * 1.2);
    
    [[NSColor whiteColor] set];
    NSBezierPath *path = [NSBezierPath bezierPathWithRect:aRect];
    [path closePath];
    [path fill];
    [[NSColor blackColor] set];
    path = [NSBezierPath bezierPathWithRect:aRect];
    [path closePath];
    [path stroke];

    
    NSFont *font = [NSFont fontWithName:@"Helvetica-Bold" size:pSize / 3.0];
    placeCharAt((char *)"IV", xMid, yPos, font);
    yPos += pSize / 4.0;
    placeCharAt((char *)"III", xMid, yPos, font);
    yPos += pSize / 4.0;
    placeCharAt((char *)"II", xMid + (pSize * .05), yPos, font);
    yPos += pSize / 4.0;
    placeCharAt((char *)"I", xMid + (pSize * .12), yPos, font);
}

@end
