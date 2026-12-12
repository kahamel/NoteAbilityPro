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

@class ScoreView;
#import <Cocoa/Cocoa.h>

#if __MAC_OS_X_VERSION_MAX_ALLOWED < 1070
@interface ScoreWindow : NSWindow
#else
@interface ScoreWindow : NSWindow<NSUserInterfaceItemIdentification>
#endif
{
	ScoreView *scoreDocument;
}
- (ScoreView *)scoreDocument;
- (void)setScoreDocument:(ScoreView *)doc;

#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070

- (BOOL)isRestorable;
- (void)restoreStateWithCoder:(NSCoder *)coder;
- (void)encodeRestorableStateWithCoder:(NSCoder *)coder;
- (void)tryInvalidateRestorableState;

#endif


@end
