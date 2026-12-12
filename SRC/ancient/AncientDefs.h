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



#ifndef AncientDefs_h
#define AncientDefs_h


#define NUM_ANCIENT_CHAR 22
static NSString *ancientNames[NUM_ANCIENT_CHAR] = {
    @"uni007F", @"uni0080", @"uni0081", @"uni0082", @"uni0083", @"uni0084", @"uni0085", @"uni0086", @"uni0087",
    @"uni0088", @"uni0089", @"uni008A", @"uni008B", @"uni008C", @"uni008D", @"uni008E", @"uni008F", @"uni0090", @"uni0091", @"uni0092", @"uni0093", @"uni0094"
};

#define NUM_ANCIENT_PITCHES 16
static int ancientPitches[NUM_ANCIENT_PITCHES] = {59, 60, 62, 64, 65, 66, 67, 69, 71, 72, 74, 76, 77, 78, 80, 82};

static float ancientXOffsets[NUM_ANCIENT_CHAR] = {
    -0.15, -0.15,
    -0.31, -0.30, -0.34, -0.20, -0.24,
    -0.18, -0.23, -0.14, -0.30, -0.18,
    -0.17, -0.22, -0.22, -0.20, -0.20, -0.20,
    -0.30, -0.25, -0.25, -0.25
};

static float ancientYOffsets[NUM_ANCIENT_CHAR] = {
    -0.10, -0.10,
    -0.63, -0.67, -0.67, -0.67, -0.67,
    -0.67, -0.67, -0.67, -0.72, -0.68,
    -0.67, -0.67, -0.67, -0.67, -0.67,  -0.67,
    -0.40, -0.40, -0.40, -0.40
};

#define CIRCLE_ABOVE 0.40
#define ANCIENT_EXTENDER 1
#define ANCIENT_REST -1

enum {CIRCLE_OPEN = 0, CIRCLE_FILLED, NO_CIRCLE};
enum {NO_ADDITION, ADDITION_7, ADDITION_CHAR};

#endif /* AncientDefs_h */
