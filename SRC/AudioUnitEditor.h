#import <AppKit/AppKit.h>
#include <AudioUnit/AudioUnit.h>

// ============================================================================================
//
@interface AudioUnitEditor : NSWindowController
{
	ComponentDescription _editUnitCD;
	AudioUnit _editUnit;
	AudioUnitCarbonView _editView;
	WindowRef _carbonWindow;
	NSWindow * _cocoaWindow;
	NSSize _defaultViewSize;
	id _delegate;
}

// --------------------------------------------------------------------------------------------

+ (AudioUnitEditor*) editorForAudioUnit:(AudioUnit)unit 
							 forceGeneric:(BOOL)forceGeneric delegate:(id)delegate;

- (id) initWithAudioUnit:(AudioUnit)unit forceGeneric:(BOOL)forceGeneric delegate:(id)delegate;

- (WindowRef) carbonWindow;

- (AudioUnit) editedUnit;

@end

// ============================================================================================

@interface NSObject (AudioUnitEditorDelegate)
- (void) audioUnitEditorClosed:(AudioUnitEditor*)auEditor;


@end