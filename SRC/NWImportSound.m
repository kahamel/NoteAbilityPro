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
#import "RenderingView.h"
#import "NWImportSound.h"
#import "FilePlayer.h"

extern char guidoString[];
extern NSColor *nathanColor;

#define SOUND_MIN 24.0
#define SOUND_BOX_WIDTH 116.0
#define SOUND_BOX_HEIGHT 36.0
#define HEIGHT_DIF 24.0
#define HEIGHT_SUB 12.0
#define WIDTH_ADD 24.0
#define LABEL_START 30.0
#define VOLUME_START 16.0
#define IMAGE_START 15.0
#define DURATION_START 60.0
#define MAX_BOX_HEIGHT 64.0
#define HALF_WIDTH_ADD 30.0
#define SOUND_FONT_SIZE 10.0
#define SLIDER_OFFSET 4.0
#define SLIDER_WIDTH 12.0
#define DEFAULT_SF_VOLUME 80.0
#define MAX_SF_VOLUME 100.0
#define MIN_SF_VOLUME 0.0
#define SLIDER_TICKS 11
#define SLIDER_HEIGHT 36.0
#define BEAT_TEXT_SIZE_2 0.75
/*******************************/
/*******************************/
@implementation NWImportSound : NWImage

/*******************************/
+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pboard
{
    return [NSSound canInitWithPasteboard:pboard];
}
/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        path = nil;
        bounds.size = NSMakeSize(SOUND_BOX_WIDTH, SOUND_BOX_HEIGHT);
        lost = NO;
        audioImage = [NSImage imageNamed:@"audioFile2.tiff"];
    }
    return self;
}
/*******************************/
- (float)soundfileVolume
{
	return soundfileVolume;
}
/*******************************/
- (void)setSoundfileVolume:(float)sfV
{
	soundfileVolume = sfV;
}
/*******************************/
- (float)soundfileDuration
{
	return soundfileDuration;
}
/*******************************/
- (void)setSoundfileDuration:(float)sfD
{
	soundfileDuration = sfD;
}
/*******************************/
- (id)initWithPasteboard:(NSPasteboard *)pboard
{
    self = [super init];
    return self;
}
/*******************************/
- (id)initWithContentsOfFile:(NSString *)file
{
	float sWidth;
    self = [super init];
    if (self) {
        path = [NSString stringWithString:file];
        bounds.size = NSMakeSize(SOUND_BOX_WIDTH, SOUND_BOX_HEIGHT);
        lost = NO;
        sWidth = [CONTROLLER widthOfString:[NSFont fontWithName:@"Helvetica" size:SOUND_FONT_SIZE] :[path lastPathComponent]];
        sWidth += HALF_WIDTH_ADD;
        if (sWidth < SOUND_BOX_WIDTH) bounds.size.width = SOUND_BOX_WIDTH;
        else bounds.size.width = sWidth;
        soundfileVolume = DEFAULT_SF_VOLUME;
        soundfileDuration = 0.0;
        audioImage = [NSImage imageNamed:@"audioFile2.tiff"];
    }
	return self;
}
/*******************************/
- (id)initWithContentsOfURL:(NSURL *)file
{
    float sWidth;
    self = [super init];
    if (self) {
        path = [file absoluteString];
        bounds.size = NSMakeSize(SOUND_BOX_WIDTH, SOUND_BOX_HEIGHT);
        lost = NO;
        sWidth = [CONTROLLER widthOfString:[NSFont fontWithName:@"Helvetica" size:SOUND_FONT_SIZE] :[path lastPathComponent]];
        sWidth += HALF_WIDTH_ADD;
        if (sWidth < SOUND_BOX_WIDTH) bounds.size.width = SOUND_BOX_WIDTH;
        else bounds.size.width = sWidth;
        soundfileVolume = DEFAULT_SF_VOLUME;
        soundfileDuration = 0.0;
        audioImage = [NSImage imageNamed:@"audioFile2.tiff"];
    }
    return self;
}
/*******************************/
- (void)initSliderWithValue:(int)volume
{
	NSRect frameRect = NSMakeRect(bounds.origin.x + SLIDER_OFFSET, NSMaxY(bounds) - SOUND_BOX_HEIGHT, SLIDER_WIDTH, SLIDER_HEIGHT);
	volumeSlider = [[NSSlider alloc] initWithFrame:frameRect];
    [volumeSlider setMinValue:MIN_SF_VOLUME];
    [volumeSlider setMaxValue:MAX_SF_VOLUME];
    [volumeSlider setIntValue:volume];
	[volumeSlider setContinuous:YES];
	[volumeSlider setTarget:self];
    [[volumeSlider cell] setControlSize:NSControlSizeMini];
	[volumeSlider setNumberOfTickMarks:SLIDER_TICKS];
    [volumeSlider setTickMarkPosition:NSTickMarkPositionTrailing];
	[volumeSlider setAction:@selector(updateVolume:)];
}
/*******************************/
- (void)attachSlider
{
	if (score && !lost) [[score findPageViewOfMeasure:measureNum] addSubview:volumeSlider];
}
/*******************************/
- (void)detachSlider
{
	if (volumeSlider && [volumeSlider superview]) [volumeSlider removeFromSuperview];
}
/*******************************/
- (id)volumeSlider
{
	return volumeSlider;
}
/*******************************/
- (void)drawVolume
{
	char temp[24];
	sprintf((char *)temp, "%d", (int)soundfileVolume);

    [DRAWER placeColouredCharAt:(char *)temp :bounds.origin.x + VOLUME_START :CGRectGetMaxY(bounds) - HEIGHT_SUB :[NSFont systemFontOfSize:SOUND_FONT_SIZE] :nathanColor];
}
/*******************************/
- (void)drawDuration
{
	char temp[24];
	sprintf((char *)temp, "%.3f", soundfileDuration);
    [DRAWER placeColouredCharAt:(char *)temp :bounds.origin.x + DURATION_START :CGRectGetMaxY(bounds) - HEIGHT_SUB :[NSFont systemFontOfSize:SOUND_FONT_SIZE] :nathanColor];
}
/*******************************/
- (void)setAudioImage:(NSImage *)image
{
	NSSize currentSize, scaleSize;
	float sWidth, sHeight;
	float scale;
	sWidth = [CONTROLLER widthOfString:[NSFont fontWithName:@"Helvetica" size:SOUND_FONT_SIZE] :[path lastPathComponent]] + HALF_WIDTH_ADD;
	if (sWidth < SOUND_BOX_WIDTH) sWidth = SOUND_BOX_WIDTH;
	audioImage = image;
	currentSize = [audioImage size];
	if (currentSize.height > MAX_BOX_HEIGHT) {
		scale = MAX_BOX_HEIGHT / currentSize.height;
		scaleSize = NSMakeSize(currentSize.width * scale, currentSize.height * scale);
//		[audioImage setScalesWhenResized:YES];
		[audioImage setSize:scaleSize];
		currentSize = [audioImage size];
	}
	sHeight = bounds.size.height;
	if (currentSize.height + HEIGHT_SUB < SOUND_BOX_HEIGHT) bounds.size.height = SOUND_BOX_HEIGHT;
	else bounds.size.height = currentSize.height + HEIGHT_SUB;
	if (currentSize.width + VOLUME_START > sWidth) bounds.size.width = currentSize.width + VOLUME_START;
	else bounds.size.width = sWidth;
	[self calcOffsets];	
	[self getExtendedEraseRect];
}
/*******************************/
- (void)importAudioImage:(NSImage *)image
{
	[self setAudioImage:image];
	[score doCache:[self imageBounds]];	
}
/*******************************/
- (void)drawAudioImage
{
	NSRect drawingRect;
	NSSize currentSize;
	if (audioImage) {
		currentSize = [audioImage size];
		drawingRect = NSMakeRect(bounds.origin.x + IMAGE_START, bounds.origin.y, currentSize.width, currentSize.height);
		[audioImage drawInRect:drawingRect];

	}
}
/*******************************/
- (void)updateVolume:(id)sender
{
	soundfileVolume = [sender floatValue];
	[score doCache:[self imageBounds]];
}
/*******************************/
- (void)setNAScore:(ScoreView *)theScore
{
	score = theScore;
}	
/*******************************/
- (void)drawImage
{
	NSRect frame;
	if (NSIntersectsRect(imageBounds,updateRect)) {
		if (!lost) {
			if (![volumeSlider superview]) [self attachSlider];
			frame = bounds;
			frame.origin.y -= 1.0;
			frame.size.height += 1.0;
			frame.size.width += 1.0;
			NSFrameRect(frame);
			[self displayBeatPos:bounds.origin.x :NSMaxY(bounds)];
			[self displaySoundName:bounds.origin.x + HALF_WIDTH_ADD :NSMaxY(bounds)];
			[self drawVolume];
			[self drawDuration];
			[self drawAudioImage];
			[[NSColor blackColor] set];
			[self drawCP];
		}
	}
}
/*******************************/
- (void)calcDuration
{
	FilePlayer *theFilePlayer;
	if (path) {
		theFilePlayer = [[FilePlayer alloc] init];
		if ([theFilePlayer loadAudioFileFromPath:path]) {
			soundfileDuration = [theFilePlayer duration];
		}
	}
}
/*******************************/
- (void)displayBeatPos:(float)originX :(float)originY
{
    float convBeat = roundThree(beatPos);
    [DRAWER PSMaxBeat:originX :originY :convBeat :pointSize * BEAT_TEXT_SIZE_2];
}
/*******************************/
- (void)displaySoundName:(float)originX :(float)originY
{
	if (path) {
        [DRAWER placeColouredStringAt:[path lastPathComponent] :originX :originY :[NSFont fontWithName:@"Helvetica" size:SOUND_FONT_SIZE] :[NSColor redColor]];
	}
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    [self setx1:pos.x];
    [self sety1:pos.y];
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    [self setx2:pos.x];
    [self sety2:pos.y];
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];
}
/*******************************/
- (void)calcOffsets
{
    [self setCoordsFromBounds];
    [score checkInSameMeasure:self];	
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
    [self countSteps];
}
/*******************************/
- (NSRect)bounds
{
    return bounds;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y1Pos;
    bounds.origin.y = y1Pos;
	[volumeSlider setFrameOrigin:NSMakePoint(bounds.origin.x + SLIDER_OFFSET, NSMaxY(bounds) - SOUND_BOX_HEIGHT )];
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    x1 = x1Pos;
    bounds.origin.x = x1Pos;
	[volumeSlider setFrameOrigin:NSMakePoint(bounds.origin.x + SLIDER_OFFSET,  NSMaxY(bounds) - SOUND_BOX_HEIGHT)];
}
/*******************************/
- (void)sety2:(float)y2Pos
{
    float height = y2Pos - y1;
    if (height < SOUND_MIN){
        height = SOUND_MIN;
        y2 = y1 + SOUND_MIN;
    }
    y2 = y2Pos;
    bounds.size.height = height;
}
/*******************************/
- (void)setx2:(float)x2Pos
{
    float width = x2Pos - x1;
    if (width < SOUND_MIN){
        width = SOUND_MIN;
        x2 = x1 + SOUND_MIN;
    }
    else x2 = x2Pos;
    bounds.size.width = width; // change original size now????
}
/*******************************/
- (void)setCoordsFromBounds
{
    x1 = bounds.origin.x;
    y1 = bounds.origin.y;
    x2 = NSMaxX(bounds);
    y2 = NSMaxY(bounds);
	[volumeSlider setFrameOrigin:NSMakePoint(bounds.origin.x + SLIDER_OFFSET, NSMaxY(bounds) - SOUND_BOX_HEIGHT)];
}
/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
    [self setY2FromHeight];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)adjustToSpine
{
    id spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    [self setX2FromWidth];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)setY2FromHeight
{
    y2 = y1 + bounds.size.height;
}
/*******************************/
- (void)setX2FromWidth
{
    x2 = x1 + bounds.size.width;
}
/*******************************/
- (void)toggleIsHidden
{
    isHidden = (isHidden == YES ? NO : YES);
}
/*******************************/
- (BOOL)isHidden
{
    return isHidden;
}
/*******************************/
- (NSString *)path
{
	return path;
}
/*******************************/
- (void)setSoundPath:(NSString *)oldPath
{
	path = [NSString stringWithString:oldPath];
}
/*******************************/
- (void)setBounds:(NSRect)aRect
{
    bounds = aRect;
    x1 = bounds.origin.x;
    y1 = bounds.origin.y;
    x2 = NSMaxX(bounds);
    y2 = NSMaxY(bounds);
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(bounds.origin.x, bounds.origin.y, bounds.size.width, bounds.size.height);
	theRect.size.height += (pointSize / 2.0);
    return NSInsetRect(theRect, -4.0, -4.0);
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
	return NO;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	[super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeObject:path forKey:@"path"];
		[aCoder encodeFloat:bounds.origin.x forKey:@"bounds.x"];
		[aCoder encodeFloat:bounds.origin.y forKey:@"bounds.y"];
		[aCoder encodeFloat:bounds.size.width forKey:@"bounds.w"];
		[aCoder encodeFloat:bounds.size.height forKey:@"bounds.h"];
		[aCoder encodeBool:isHidden forKey:@"isHidden"];
		[aCoder encodeFloat:soundfileVolume forKey:@"soundfileVolume"];
		[aCoder encodeFloat:soundfileDuration forKey:@"soundfileDuration"];
		[aCoder encodeBool:lost forKey:@"lost"];
//		[aCoder encodeObject:audioImage forKey:@"audioImage"];
	}
	else {
		[aCoder encodeObject:path];
		[aCoder encodeRect:bounds];
		[aCoder encodeValueOfObjCType:"c" at:&isHidden];
		[aCoder encodeValuesOfObjCTypes:"ff", &soundfileVolume, &soundfileDuration];
		[aCoder encodeValueOfObjCType:"c" at:&lost];
		[aCoder encodeObject:audioImage];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
		path = [aDecoder decodeObjectForKey:@"path"] ;
		bounds.origin.x = [aDecoder decodeFloatForKey:@"bounds.x"];
		bounds.origin.y = [aDecoder decodeFloatForKey:@"bounds.y"];
		bounds.size.width = [aDecoder decodeFloatForKey:@"bounds.w"];
		bounds.size.height = [aDecoder decodeFloatForKey:@"bounds.h"];
		isHidden = [aDecoder decodeBoolForKey:@"isHidden"];
		if (activity == OPENING_FILE && rVersion < 212) {
			soundfileVolume = DEFAULT_SF_VOLUME;
			soundfileDuration = 0.0;
		}
		else {
			soundfileVolume = [aDecoder decodeFloatForKey:@"soundfileVolume"];
			soundfileDuration = [aDecoder decodeFloatForKey:@"soundfileDuration"];
		}
		if (activity == OPENING_FILE && rVersion < 213) lost = NO;
		else lost = [aDecoder decodeBoolForKey:@"lost"];
		if (activity == OPENING_FILE && lost) {}
		else {
			if (![[NSFileManager defaultManager] isReadableFileAtPath:path]) {
				if (![self findMissingFile:path]) {
					lost = YES;
				}
				else lost = NO;
			} 
		}
	}
	else {

		path = [aDecoder decodeObject];
		bounds = [aDecoder decodeRect];
		[aDecoder decodeValueOfObjCType:"c" at:&isHidden];
		if (activity == OPENING_FILE && rVersion < 212) {
			soundfileVolume = DEFAULT_SF_VOLUME;
			soundfileDuration = 0.0;
		}
		else {
			[aDecoder decodeValuesOfObjCTypes:"ff", &soundfileVolume, &soundfileDuration];
		}
		if (activity == OPENING_FILE && rVersion < 213) lost = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&lost];
		if (activity == OPENING_FILE && lost) {}
		else {
			if (![[NSFileManager defaultManager] isReadableFileAtPath:path]) {
				if (![self findMissingFile:path]) {
					lost = YES;
				}
				else lost = NO;
			} 
		}
	}
	if (!lost) [self initSliderWithValue:soundfileVolume]; // no score yet...
	if (activity == OPENING_FILE && rVersion < 243) audioImage = [NSImage imageNamed:@"audioFile2.tiff"];
	else audioImage = [aDecoder decodeObject];
	if (!audioImage) audioImage = [NSImage imageNamed:@"audioFile2.tiff"];
    return self;
}
/*******************************/
- (BOOL)findMissingFile:(NSString *)pathName
{
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
    [openReq setDirectoryURL:[NSURL fileURLWithPath:pathName]];
    [openReq setTitle:[NSString stringWithFormat:@"Locate soundfile: %@", [pathName lastPathComponent]]];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setAllowedFileTypes:[NSSound soundUnfilteredTypes]];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
        path = [[[openReq URLs] objectAtIndex:0] path];
 		return YES;
    }
	return NO;
}
/*******************************/
- (void)setLost:(BOOL)isLost { lost = isLost; }
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    if (isHidden) [newObj toggleIsHidden];
    [newObj setBounds:bounds];
	[newObj setSoundPath:path];
	[newObj setSoundfileVolume:soundfileVolume];
	[newObj setSoundfileDuration:soundfileDuration];
	[newObj initSliderWithValue:(int)soundfileVolume];
	[newObj setLost:lost];
	[newObj setAudioImage:audioImage];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWImportSound *newObj = [[NWImportSound allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
	score = theScore;
	[self attachSlider];
	[self calcDuration];
}
/************ SPECIAL CASE *************/
- (BOOL)gotSecondCP
{
    if (selectedCP & SELECT_SECOND) {
		if (!(selectedCP & SELECT_FIRST)) return YES;
    }
    return NO;
}
/*******************************/
- (NSRect)getControlRect1;
{
    return bounds;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWImportSound\n");
#endif
}
/*******************************/
@end
