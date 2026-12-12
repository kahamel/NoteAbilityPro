/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2004  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import "NWAll.h"
#import "NWExtendedNote.h"
/*******************************/
#define CONVERTER [[score controller] converter]
/*******************************/
#define SINGLE_SPACE (pointSize / 8)
#define STEM_ADD (pointSize / 8)
#define DIA_HEIGHT (pointSize * .125)
#define LONG_OFFSET (pointSize * .2396)
/*******************************/
//static char dSharp[2] = {180, 0};
//static char natNat[2] = {169,0};
/*******************************/
@implementation NWExtendedNote
/*******************************/
- (id)init
{
    [super init];
    return self;
}
/*********************************************/
- (void)drawImage
{
	NSLog(@"draw extendedNote\n");
	[super drawImage];
}
/*********************************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
}
/*********************************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    [super initWithCoder:aDecoder];
    return self;
}
/*********************************************/
- (id)copyFromNote:(NWNote *)oldNote
{
    NWExtendedNote *newObj = [[NWExtendedNote allocWithZone:[self zone]] init];
    [oldNote copyDataTo:newObj];
    return newObj;	
}
/*********************************************/
- (void)copyDataTo:newObj
{
    [super copyDataTo:newObj];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWExtendedNote *newObj = [[NWExtendedNote allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWExtendedNote\n");
#endif	
    { [super dealloc]; return; };
}
/*******************************/
@end
