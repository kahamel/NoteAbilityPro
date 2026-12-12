/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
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
	NSRect		bounds;
	BOOL		isHidden;
	BOOL		lost;
	float		domain;
	float		range;
	NSString	*title;
	NSMutableArray *bpfArray;
	NSMutableArray *bpf2Array;
	NSMutableArray *bpf3Array;
	NSMutableArray *bpf4Array;
	BOOL isLocked;
	float		rangeOffset;
	MiniLockButton *lockButton;
	NSMutableArray *markerArray;
	int bpfID;
	BOOL shouldPlayBPF;
	BOOL shouldPlayMarkers;
	BPFGap bpfGapList[10];
	int numGaps;
	BOOL bpfIsSplit;
	float bpfHeight;
	float bpfDuration;
}
/*******************************/
+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pboard;

- (id)init;
- (id)initWithContentsOfFile:(NSString *)file;
- (id)initWithPasteboard:(NSPasteboard *)pboard;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)drawImage;
- (void)setCoordsFromBounds;
- (NSRect)bounds;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)adjustToNewPoint2:(NSPoint)pos;
- (void)adjustToStaff;
- (void)calcValuesInMove;
- (void)calcOffsets;
- (void)writeNWImage;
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
- (void)setBounds:(NSRect)aRect;
- (void)displayBeatPos:(float)originX :(float)originY;
- (void)displayBPFTitle:(float)originX :(float)originY;
- (BOOL)findMissingFile:(NSString *)pathName;
- (void)parseFile:(NSString *)lPath;
- (void)drawBPFInFrame:(NSRect)frame;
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
- (void)drawMarkers:(NSRect)frame;
- (void)copyBPF2ArrayFrom:(NSMutableArray *)oldArray;
- (NSMutableArray *)bpf2Array;
- (void)copyBPF3ArrayFrom:(NSMutableArray *)oldArray;
- (NSMutableArray *)bpf3Array;
- (void)copyBPF4ArrayFrom:(NSMutableArray *)oldArray;
- (NSMutableArray *)bpf4Array;
- (BOOL)findAndAdjustMarker:(NSPoint)mLoc :(NSEvent *)cEvent;
- (void)adjustTheMarker:(KHMarker *)mark :(int)index :(NSPoint)mLoc :(NSEvent *)event :(float)xStart :(float)width;
- (void)adjustBeatPointsFrom:(float)prevX to:(float)currentX withMarker:(int)index;
- (void)adjustMarker:(KHMarker *)mark at:(int)index from:(float)previousX to:(float)currentX using:(float)xStart :(float)width;
- (void)passBPFArray:(NSMutableArray *)bArray :(NSString *)name :(float)startScorePos :(float)beatDif :(float)delay :(float)tempo withPlayer:(Player *)player;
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
- (void)calcBeatInsets;
- (BOOL)bpfIsSplit;
- (void)setBPFIsSplit:(BOOL)yesOrNo;
- (float)bpfHeight;
- (void)setBPFHeight:(float)h;
- (float)bpfDuration;
- (void)setBPFDuration:(float)d;

@end