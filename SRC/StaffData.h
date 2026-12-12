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

@interface StaffData:NSObject
/*********************************************************************/
{
	NWStaff *sTemplate;
	int 	globalNum;
	int 	midiChannel;
	int 	visible;
}
/*********************************************************************/
- (void)setGlobalNum:(int)gNum;
- (void)setMidiChannel:(int)mChan;
- (void)setVisible:(BOOL)yesOrNo;
- (int)globalNum;
- (int)midiChannel;
- (BOOL)visible;
- (void)setStaffTemplate:(NWStaff *)theStaff;
- (NWStaff *)sTemplate;
- (void)linkObjects:(ScoreView *)theScore;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
@end
