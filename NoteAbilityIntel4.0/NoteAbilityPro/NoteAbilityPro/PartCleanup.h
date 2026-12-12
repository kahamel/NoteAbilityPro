//
//  PartCleanup.h
//  NoteAbilityPro
//
//  Created by Keith Hamel on 10/6/20.
//  Copyright © 2020 Keith Hamel. All rights reserved.
//

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface PartCleanup : NSViewController


@property (weak) IBOutlet NSPopUpButton *whichVoicePopup;
- (IBAction)removeOtherVoices:(id)sender;

@end

NS_ASSUME_NONNULL_END
