/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
/************
CONTENTS OF FILE:
implementation of KHTableView (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
#import "KHTableView.h"
/*********************************************************************/
// the coord is used to store the coordinate position -- it is set whenever the marker is drawn...
// there is no need to save it with the file or to copy it...
@implementation KHTableView

/*********************************************************************/
- (id)init
{
    self = [super init];
    return self;    
}
/*********************************************************************/
- (void)setController:(GFWDController *)c 
{
	controller = c;
}
/*********************************************************************/
- (BOOL)textShouldEndEditing:(NSText *)textObject
{
	BOOL result; 
//	if (controller) [controller update];
	result = [super textShouldEndEditing:textObject];
	return result;
}
/******************/

- (void)textDidEndEditing: (NSNotification *) notification
{

 /*
    NSDictionary *userInfo;
    userInfo = [notification userInfo];
	
    NSNumber *textMovement;
    textMovement = [userInfo objectForKey: @"NSTextMovement"];
	
    int movementCode;
    movementCode = [textMovement intValue];
	
    // see if this a 'pressed-return' instance
	
    if (movementCode == NSReturnTextMovement) {
        // hijack the notification and pass a different textMovement
        // value
		
        textMovement = [NSNumber numberWithInt: NSIllegalTextMovement];
		
        NSDictionary *newUserInfo;
        newUserInfo = [NSDictionary dictionaryWithObject: textMovement
												  forKey: @"NSTextMovement"];
		
        notification = [NSNotification notificationWithName:
						[notification name]
													 object: [notification object]
												   userInfo: newUserInfo];
    }

*/
   [super textDidEndEditing: notification];
 
} 


- (void)textDidChange:(NSNotification *)notification
{
	[super textDidChange:notification];
}


- (void)awakeFromNib
{
	[super awakeFromNib];
}
/*******************************/
@end
