/*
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
 */


#import "AUEditController.h"
#import "Controller.h"
#import "DLSController.h"
#include <AudioToolbox/AudioToolbox.h>
#include <AudioUnit/AUCocoaUIView.h>

pascal OSStatus CarbonWindowCloseHandler(EventHandlerCallRef nextHandler, EventRef theEvent, void *userData);
/****************************************/

/****************************************/
/****************************************/
/****************************************/
@implementation AUEditController
/************************************/
/************************************/
+ editorForAudioUnit:(AudioUnit)unit forceGeneric:(BOOL)forceGeneric
{
	return [[[self class] alloc] initWithAudioUnit:unit forceGeneric:forceGeneric];
}

/************************************/
+ (BOOL)plugInClassIsValid:(Class) pluginClass {
	if ([pluginClass conformsToProtocol:@protocol(AUCocoaUIBase)]) {
		if ([pluginClass instancesRespondToSelector:@selector(interfaceVersion)] &&
			[pluginClass instancesRespondToSelector:@selector(uiViewForAudioUnit:withSize:)]) {
			return YES;
		}
	}
	
    return NO;
}

/************************************/
+ editorForAudioUnit:(AudioUnit)unit
{
	return [[[self class] alloc] initWithAudioUnit:unit];
}
/************************************/
/************************************/
- init
{
	self = [super initWithWindow:nil];
	return self;
}
/************************************/
- initWithAudioUnit:(AudioUnit)unit
{
	self = [self initWithAudioUnit:unit forceGeneric:NO];
    
	return self;
}
/************************************/
- initWithAudioUnit:(AudioUnit)unit forceGeneric:(BOOL)forceGeneric
{
	self = [self init];
	if (self)
	{
		[self setAudioUnit:unit forceGeneric:forceGeneric];
 	}
	return self;
}
/************************************/
- (void)createWindow
{
    [[NSBundle mainBundle] loadNibNamed:@"AudioUnitWindow" owner:self topLevelObjects:nil];
    NSRect frameRect = [[uiAUViewContainer contentView] frame];
    mScrollView = [[NSScrollView alloc] initWithFrame:frameRect];
    [mScrollView setDrawsBackground:NO];
    [mScrollView setHasHorizontalScroller:YES];
    [mScrollView setHasVerticalScroller:YES];
    [uiAUViewContainer setContentView:mScrollView];

}
/************************************/
- (void)dealloc
{
	[self dissociateAudioUnit];
}
/************************************/
- (void)dissociateAudioUnit
{
	[self setWindow:nil];
    mScrollView = nil;
}
/************************************/
- (void)setAudioUnit:(AudioUnit)unit
{
	[self setAudioUnit:unit forceGeneric:NO];
}
/************************************/
- (void)setAudioUnit:(AudioUnit)unit forceGeneric:(BOOL)forceGeneric
{
	// only one audio unit at a time!
    
    
 	editUnit = unit;
    NSURL 	 *	CocoaViewBundlePath = nil;
    NSString *	factoryClassName = nil;
    UInt32 						dataSize;
    Boolean 					isWritable;
    AudioUnitCocoaViewInfo *	cocoaViewInfo = NULL;
    UInt32						numberOfClasses;
    
    OSStatus result = AudioUnitGetPropertyInfo(	editUnit,
											   kAudioUnitProperty_CocoaUI,
											   kAudioUnitScope_Global,
											   0, &dataSize, &isWritable );
    
    numberOfClasses = (dataSize - sizeof(CFURLRef)) / sizeof(CFStringRef);
    
	// Does view have custom Cocoa UI?
    if ((result == noErr) && (numberOfClasses > 0) ) {
        cocoaViewInfo = (AudioUnitCocoaViewInfo *)malloc(dataSize);
        if(AudioUnitGetProperty(		editUnit,
								kAudioUnitProperty_CocoaUI,
								kAudioUnitScope_Global,
								0,
								cocoaViewInfo,
								&dataSize) == noErr) {
            CocoaViewBundlePath	= (__bridge NSURL *)cocoaViewInfo->mCocoaAUViewBundleLocation;
			
			// we only take the first view in this example.
            factoryClassName	= (__bridge NSString *)cocoaViewInfo->mCocoaAUViewClass[0];
            NSLog(@"factoryClass %@", factoryClassName);
 
        } else {
            if (cocoaViewInfo != NULL) {
				free (cocoaViewInfo);
				cocoaViewInfo = NULL;
			}
        }
    }
    NSView *AUView = nil;
	BOOL wasAbleToLoadCustomView = NO;
	
	// [A] Show custom UI if view has it
	if (CocoaViewBundlePath && factoryClassName) {
		NSBundle *viewBundle  	= [NSBundle bundleWithPath:[CocoaViewBundlePath path]];
		if (viewBundle == nil) {
			NSLog (@"Error loading AU view's bundle");
		} else {
			Class factoryClass = [viewBundle classNamed:factoryClassName];
			NSAssert (factoryClass != nil, @"Error getting AU view's factory class from bundle");
			
			// make sure 'factoryClass' implements the AUCocoaUIBase protocol
			NSAssert(	[AUEditController plugInClassIsValid:factoryClass],
					 @"AU view's factory class does not properly implement the AUCocoaUIBase protocol");
			
			// make a factory
			id factoryInstance = [[factoryClass alloc] init];
			NSAssert (factoryInstance != nil, @"Could not create an instance of the AU view factory");
			// make a view
 //           NSSize defaultSize = NSMakeSize (400.0, 200.0);
			AUView = [factoryInstance	uiViewForAudioUnit:editUnit withSize:[[mScrollView contentView] bounds].size];
//			AUView = [factoryInstance	uiViewForAudioUnit:editUnit withSize:defaultSize];
			
			// cleanup
			if (cocoaViewInfo) {
				UInt32 i;
				for (i = 0; i < numberOfClasses; i++)
					CFRelease(cocoaViewInfo->mCocoaAUViewClass[i]);
				
				free (cocoaViewInfo);
			}
			wasAbleToLoadCustomView = YES;
		}
	}
	
	if (!wasAbleToLoadCustomView) {
		// [B] Otherwise show generic Cocoa view
		AUView = [[AUGenericView alloc] initWithAudioUnit:editUnit];
		[(AUGenericView *)AUView setShowsExpertParameters:YES];
//		[AUView autorelease];
    }
    
    if (![self window]) [self createWindow];
	
    NSRect viewFrame = [AUView frame];
//    NSSize frameSize = [NSScrollView	frameSizeForContentSize:viewFrame.size
//                                       hasHorizontalScroller:[mScrollView hasHorizontalScroller]
//                                         hasVerticalScroller:[mScrollView hasVerticalScroller]
//                                                  borderType:[mScrollView borderType]];

    NSSize frameSize = [NSScrollView  frameSizeForContentSize:viewFrame.size
                                      horizontalScrollerClass:[NSScroller class] verticalScrollerClass:[NSScroller class] borderType:[mScrollView borderType] controlSize:NSControlSizeRegular scrollerStyle:NSScrollerStyleLegacy];
    NSRect newFrame;
    newFrame.origin = [mScrollView frame].origin;
    newFrame.size = frameSize;
    
    NSRect currentFrame = [mScrollView frame];
    [mScrollView setFrame:newFrame];
    [mScrollView setDocumentView:AUView];
    
    NSSize oldContentSize = [[[self window] contentView] frame].size;
    NSSize newContentSize = oldContentSize;
    newContentSize.width += (newFrame.size.width - currentFrame.size.width);
    newContentSize.height += (newFrame.size.height - currentFrame.size.height);
    
    [[self window] setContentSize:newContentSize];
}


/************************************/
// just dissociate the audio unit
- (void)windowWillClose:(NSNotification *)notification
{
	[self dissociateAudioUnit];
	
}
/************************************/
- (BOOL)hasAudioUnit
{
	return editUnit != NULL;
}
/************************************/
- (AudioUnit)audioUnit
{
	return editUnit;
}
/************************************/
//- (AudioUnitCarbonView)editorView
//{
//	return editView;
//}
/************************************/
- (void)reloadEditorView
{
	if (![self hasAudioUnit])
		return;
	[self setAudioUnit:editUnit forceGeneric:NO];
}
/************************************/

- (void)setTitle:(NSString *) title;
{
    [[self window] setTitle:title];
}
/************************************/


@end

