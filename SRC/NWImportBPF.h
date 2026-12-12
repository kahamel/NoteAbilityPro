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
#import "MiniLockButton.h"
#import "NWGraphics.h"

@class Player;
@class KHMarker;
@class NetConnector;
//@class MiniLockButton;

	
@interface NWImportBPF : NWGraphics
/*******************************/
{
	NSString	*path;
	BOOL		isHidden;
	BOOL		lost;
	float		domain;
	float		range;
	NSString	*title;
	NSMutableArray *bpfArray;
	NSMutableArray *bpf2Array;
	NSMutableArray *bpf3Array;
	NSMutableArray *bpf4Array;
	NSMutableArray *bpf5Array;
	NSMutableArray *bpf6Array;
	BOOL isLocked;
	float		rangeOffset;
	MiniLockButton *lockButton;
	NSMutableArray *markerArray;
	int bpfID;
	BOOL shouldPlayBPF;
	BOOL shouldPlayMarkers;
	float bpfHeight;
	float bpfDuration;
}
/*******************************/
+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pboard;

- (id)init;
- (id)initWithContentsOfFile:(NSString *)file;
- (id)initWithContentsOfURL:(NSURL *)file;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)drawImage;
//- (void)setCoordsFromBounds;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)adjustToNewPoint2:(NSPoint)pos;
- (void)adjustToStaff;
- (void)calcValuesInMove;
- (void)calcOffsets;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)dealloc;
- (void)setY2FromHeight;
- (void)setX2FromWidth;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (NSString *)path;
- (void)setBPFPath:(NSString *)oldPath;
- (void)setLost:(BOOL)isLost;
- (void)setDomain:(float)d;
- (void)setRange:(float)r;
- (void)displayBeatPos:(float)originX :(float)originY;
- (void)displayBPFTitle:(float)originX :(float)originY;
- (void)parseFile:(NSString *)lPath;
- (void)scheduleBPFInPlaybackinVoice:(int)vNum :(float)delay :(float)tempo :(float)startBeat withPlayer:(Player *)player;
- (NSMutableArray *)bpfArray;
- (float)range;
- (float)domain;
- (NSString *)title;
- (void)setBPFTitle:(NSString *)oldTitle;
- (void)copyBPFArrayFrom:(NSMutableArray *)oldArray;
- (void)setIsLocked:(BOOL)yesOrNo;
- (BOOL)isLocked;
- (void)setRangeOffset:(float)off;
- (float)rangeOffset;
- (MiniLockButton *)lockButton;
- (void)toggleLock:(id)sender;
- (void)attachButton;
- (void)detachButton;
- (void)initLockButton;
- (void)copyMarkerArrayFrom:(NSMutableArray *)oldArray;
- (NSMutableArray *)markerArray;
- (void)drawMarkers:(NSRect)frame :(float)ratioStart :(float)ratioEnd;
- (void)copyBPF2ArrayFrom:(NSMutableArray *)oldArray;
- (NSMutableArray *)bpf2Array;
- (void)copyBPF3ArrayFrom:(NSMutableArray *)oldArray;
- (NSMutableArray *)bpf3Array;
- (void)copyBPF4ArrayFrom:(NSMutableArray *)oldArray;
- (NSMutableArray *)bpf4Array;
- (void)copyBPF5ArrayFrom:(NSMutableArray *)oldArray;
- (NSMutableArray *)bpf5Array;
- (void)copyBPF6ArrayFrom:(NSMutableArray *)oldArray;
- (NSMutableArray *)bpf6Array;
- (BOOL)findAndAdjustMarker:(NSPoint)mLoc :(NSEvent *)cEvent onPage:(int)pNum;
- (void)adjustTheMarker:(KHMarker *)mark :(int)index :(NSPoint)mLoc :(NSEvent *)event :(float)xStart :(float)width;
- (void)adjustBeatPointsFrom:(float)prevX to:(float)currentX withMarker:(int)index;
- (void)adjustMarker:(KHMarker *)mark at:(int)index from:(float)previousX to:(float)currentX using:(float)xStart :(float)width;
- (void)passBPFArray:(NSMutableArray *)bArray :(NSString *)name :(float)startScorePos :(float)beatDif :(float)delay :(float)tempo withPlayer:(Player *)player :(int)type :(int)cNum;
- (float)calcBeatDuration;
- (void)passDataToNetwork:(NetConnector *)nc;
- (int)bpfID;
- (void)setbpfID:(int)newID;
- (int)numLayers;
- (BOOL)shouldPlayBPF;
- (BOOL)shouldPlayMarkers;
- (void)setShouldPlayBPF:(BOOL)yesOrNo;
- (void)setShouldPlayMarkers:(BOOL)yesOrNo;
- (void)autoAdjustAfterInsert;
- (float)bpfHeight;
- (void)setBPFHeight:(float)h;
- (float)bpfDuration;
- (void)setBPFDuration:(float)d;
- (void)drawBPFFragment:(NSRect)frame :(float)ratioStart :(float)ratioEnd;
- (void)drawPartialBPFFrom:(int)mNum;
- (void)drawAtBeginning:(float)xs1 :(float)ys1 :(float)xs2 :(float)ys2 :(float)ratio;
- (void)drawAtEnd:(float)xs1 :(float)ys1 :(float)xs2 :(float)ys2 :(float)ratio;
- (void)drawMiddle:(float)xs1 :(float)ys1 :(float)xs2 :(float)ys2 :(float)ratio1 :(float)ratio2;
- (void)adjustTheMarker2:(KHMarker *)mark :(int)index :(NSPoint)mLoc :(NSEvent *)event :(float)cBeat :(int)mNum;
- (BOOL)doMarkerAdjust:(KHMarker *)mark :(int)index :(float)bDiff;
- (void)adjustBPFDuration:(float)beatDuration;
- (BOOL)mark:(KHMarker *)mark isOnPage:(int)pNum;
- (void)adjustNewBPF;
- (void)attachToScore:(id)theScore;
//- (void)makeGFWD:(NSMutableArray *)bArray :(NSString *)name :(float)startScorePos :(float)beatDif :(float)resolution intoString:(NSMutableString *)data;
- (NSString *)generateGFWDAtResolution:(float)resolution inLayer:(int)whichLayer;
- (float)getYValueAtPos:(float)xPos inArray:(NSMutableArray *)bArray;
@end
