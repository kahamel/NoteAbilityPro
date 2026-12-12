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
#import "PDFImageView.h"
@class PDFImageView;
@interface ImageLibraryController : NSObject<NSWindowDelegate>
{
    IBOutlet PDFImageView *imageLib0;
    IBOutlet PDFImageView *imageLib1;
    IBOutlet PDFImageView *imageLib10;
    IBOutlet PDFImageView *imageLib11;
    IBOutlet PDFImageView *imageLib12;
    IBOutlet PDFImageView *imageLib13;
    IBOutlet PDFImageView *imageLib14;
    IBOutlet PDFImageView *imageLib15;
    IBOutlet PDFImageView *imageLib16;
    IBOutlet PDFImageView *imageLib17;
    IBOutlet PDFImageView *imageLib18;
    IBOutlet PDFImageView *imageLib19;
    IBOutlet PDFImageView *imageLib2;
    IBOutlet PDFImageView *imageLib3;
    IBOutlet PDFImageView *imageLib4;
    IBOutlet PDFImageView *imageLib5;
    IBOutlet PDFImageView *imageLib6;
    IBOutlet PDFImageView *imageLib7;
    IBOutlet PDFImageView *imageLib8;
    IBOutlet PDFImageView *imageLib9;
    IBOutlet NSPanel *imageLibPanel;
    IBOutlet id imageLibraryPathDisplay;
    IBOutlet id imagePosOutlet;
    IBOutlet id imageScrollView;
	int  selectedImage;
	NSMutableArray *imageArray;
    NSArray *topLevel;
}
- (IBAction)increaseImageLibrary:(id)sender;
- (IBAction)saveImageLibrary:(id)sender;
- (IBAction)loadImageLibrary:(id)sender;
- (IBAction)clearImage:(id)sender;
- (IBAction)insertImage:(id)sender;
- (IBAction)shiftImageVert:(id)sender;
- (IBAction)shiftImageHor:(id)sender;
- (int)selectedImage;
- (void)showImageLibraryPanel;
- (void)readImageLibraryField:(NSUnarchiver *)ts :(PDFImageView *)iv;
- (void)readImageLibrary:(NSString *)fileName;
- (id)imageLibPanel;
- (void)changeSelectionTo:(id)sender;
- (void)addImageToAudio:(id)sender;
@end
