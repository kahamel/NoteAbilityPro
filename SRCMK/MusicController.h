/* MusicController */

#import <Cocoa/Cocoa.h>

@interface MusicController : NSObject
{
	id timeOutlet;
}
- (void)showTime:(id)sender;
- (void)doInitialization;
- (void)startKeyboardPlayer;
- (void)stopKeyboardPlayer;
@end
