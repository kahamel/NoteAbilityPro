//
//  EditMenuController.h
//  NoteAbilityPro
//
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

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN
@class ScoreView;
@class EditButton;

@protocol EditControllerDelegate
- (void)doEditOperation:(NSButton *)sender;
@end

@interface EditMenuController : NSViewController


@property (nonatomic, weak) id<EditControllerDelegate> delegate;
@property (nonatomic) NSInteger arrowDirection;
@property (strong, nonatomic) IBOutlet NSButton *linkButton;
@property (nonatomic) CGRect lastRect;

- (IBAction)doAction:(NSButton *)sender;

- (void)adjustFrame:(NSRect)location in:(ScoreView *)score;
- (void)scaleLocation:(ScoreView *)score;


@end

NS_ASSUME_NONNULL_END
