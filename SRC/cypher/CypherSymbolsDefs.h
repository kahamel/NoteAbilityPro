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



#ifndef NoteAbilityPro_CypherSymbolsDefs_h
#define NoteAbilityPro_CypherSymbolsDefs_h


#define NUM_CYPHER_SYMBOLS 107

// use the internal postscript name to access the character
static NSString *symbolNames[NUM_CYPHER_SYMBOLS] = {
    @"A", @"B", @"C", @"D", @"E", @"F", @"G",
    @"H", @"I", @"J", @"K", @"L", @"M", @"N",
    @"O", @"P", @"Q", @"R", @"S", @"T", @"U",
    @"V", @"W", @"X", @"Y", @"Z", @"bracketleft", @"backslash",
    @"bracketright", @"asciicircum", @"underscore", @"grave", @"a", @"b", @"c",
    @"d", @"e", @"f", @"g", @"h", @"i", @"j",
    @"k", @"l", @"m", @"n", @"o", @"p", @"q",
    @"r", @"s", @"t", @"u", @"v", @"w", @"x",
    @"y", @"z", @"braceleft", @"bar", @"braceright", @"asciitilde", @"exclam",
    @"quotedbl", @"numbersign", @"dollar", @"percent", @"ampersand", @"quotesingle", @"parenleft",
    @"parenright", @"asterisk", @"plus", @"comma", @"hyphen", @"period", @"slash",
    @"zero", @"one", @"two", @"three", @"four", @"five", @"six",
    @"seven", @"eight", @"nine", @"colon", @"semicolon", @"less", @"equal",
    @"greater", @"question", @"udieresis", @"dagger", @"degree", @"cent", @"sterling",
    @"section", @"bullet", @"paragraph", @"germandbls", @"registered", @"copyright", @"trademark",
    @"acute", @"dieresis"
};

// x offset for the position of the character (multiplied by pointSize)

static float symbolXOffsets[NUM_CYPHER_SYMBOLS] = {
    -0.25, -0.48, -0.48, -0.10, -0.10, -0.10, -0.10,
    -0.15, -0.15, -0.10, -0.10, -0.10, -0.10, -0.10,
    -0.25, -0.25, -0.25, -0.25, -0.25, -0.25, -0.25,
    -0.11, -0.28, -0.23, -0.25, -0.25, -0.25, -0.25,
    -0.25, -0.21, -0.25, -0.25, -0.25, -0.25, -0.25,
    -0.18, -0.25, -0.55, -0.24, -0.25, -0.25, -0.25,
    -0.30, -0.20, -0.21, -0.19, -0.21, -0.19, -0.20,
    -0.10, -0.21, -0.21, -0.21, -0.21, -0.21, -0.21,
    -0.21, -0.21, -0.14, -0.14, -0.38, -0.38, -0.18,
    -0.25, -0.48, -0.38, -0.32, -0.10, -0.10, -0.19,  //dash-dipper
    
    -0.19, -0.19, -0.19, -0.19, -0.19, -0.19, -0.19,
    -0.25, -0.25, -0.22, -0.22, -0.22, -0.20, -0.20,
    
    -0.17, -0.19, -0.15, -0.35, -0.15, -0.25, -0.40,
    -0.50, -0.60, -0.15, -0.15, -0.05, -0.05, -0.45,
    -0.25, -0.25, -0.25, -0.41, -0.20, -0.31, -0.22,
    -0.18, -0.21
};
// y offset for the position of the character (multiplied by pointSize)

static float symbolYOffsets[NUM_CYPHER_SYMBOLS] = {
    -0.40, -0.50, -0.53, -0.52, -0.50, -0.53, -0.53,
    -0.55, -0.60, -0.50, -0.48, -0.50, -0.50, -0.50,
    -0.38, -0.38, -0.40, -0.40, -0.40, -0.40, -0.50,
    -0.48, -0.47, -0.45, -0.50, -0.52, -0.52, -0.52,
    -0.56, -0.48, -0.50, -0.50, -0.50, -0.48, -0.52,
    -0.53, -0.55, -0.55, -0.53, -0.55, -0.56, -0.50,
    -0.60, -0.53, -0.52, -0.52, -0.52, -0.52, -0.55,
    -0.53, -0.60, -0.60, -0.50, -0.50, -0.41, -0.41,
    -0.58, -0.58, -0.53, -0.53, -0.55, -0.55, -0.51,
    -0.51, -0.55, -0.55, -0.55, -0.48, -0.48, -0.53,
    
    -0.53, -0.53, -0.53, -0.53, -0.53, -0.53, -0.53,
    -0.55, -0.55, -0.53, -0.53, -0.53, -0.54, -0.54,
    
    -0.54, -0.55, -0.55, -0.50, -0.52, -0.52, -0.52,
    -0.52, -0.52, -0.52, -0.52, -0.50, -0.50, -0.50,
    -0.51, -0.51, -0.52, -0.50, -0.52, -0.52, -0.50,
    -0.50, -0.47
};
// all CYPHER defines are multiplications of the pointSize

enum {CYPHER_QDOT=3, CYPHER_Q, CYPHER_EDOT, CYPHER_E, CYPHER_SDOT, CYPHER_S, CYPHER_T };

#define CYPHER_ORN_SIZE 0.667
#define CYPHER_BEAM_DIST 0.16
#define CYPHER_BEAM_THICK 0.0625
#define CYPHER_BEAM_XOFF 0.35
#define CYPHER_BEAM_XOFF2 0.38
#define CYPHER_BEAM_YOFF 0.38
#define CYPHER_BEAM_EXT_X 0.8
#define EXTENDER_XOFF 0.5
#define EXTENDER_XOFF2 0.5
#define EXTENDER_YOFF 0.02
#define EXTENDER_THICKNESS 0.08
#define X_CHAR_XOFF 0.32
#define CHAR_XOFF 0.24
#define CHAR_YOFF 0.4
#define DOT_POS_OFF 0.28
#define REGISTER_DOT_XOFF 0.17
#define REGISTER_DOT_Y_BELOW 0.5
#define REGISTER_DOT_Y_ABOVE 0.25
#define DOT_SPACING 0.2
#define DOT_SIZE 1.25
#define DOT_TALL_YOFF 0.1
#define DOT_FAT_YOFF 0.25
#define DOT_XOFFSET 0.35
#define CYPHER_ACC_XOFF 0.1
#define CYPHER_ACC_YOFF 0.12
#define CYPHER_POINTSIZE 0.8
#define HOOK_POINTSIZE 0.047
#define HOOK_XOFF 0.0625
#define HOOK_ARROW 0.333
#define HOOK_CURVE 0.3
#define CYPHER_TUPLET_SIZE 1.33
#define ACC_XPOS 0.52
#define ACC_YPOS 0.02

#define ACC_XPOS_ANCIENT 0.74
#define ACC_YPOS_ANCIENT 0.02

#define ACC_BRACK_XOFF 0.34
#define ACC_BRACK_YOFF 0.25
#define ACC_BRACK_EXTRA 0.10
#define ACC_DFL_EXTRA 0.13
#define ACC_DS_EXTRA 0.058
#define ACC_SH_EXTRA 0.024
#define ACC_NAT_EXTRA 0.024
#define ORN_YOFFSET 0.85
#define ORN_FAT_OFFSET 0.12
#define ORN_X_OFFSET 0.28
#define ORN_EXTENDER_OFF 0.42
#define ORN_DOT_YOFF 0.1875
#define ORN_ACC_BRACK 0.62
#define ORN_ACC 0.35
#define ORN_BACK_X 0.4
#define ORN_BACK3 0.3
#define ORN_BACK2 0.2
#define ORN_BACK_ALL 0.3
#define ORN_START2 0.58
#define ORN_START2_ACCBRACK 1.2
#define ORN_START2_ACC 0.9
#define ORN_START_NONE 0.65
#define HOOK_END 0.55
#define GIFT_XOFF 0.75
#define GIFT_EXTENDER_XOFF 0.36
#define GIFT_DOT_XOFF 0.35
#define GIFT_FROM_X 0.4
#define GIFT_TO_Y 0.55
#define SYMBOL_INCREMENT 0.25

#define ENTER_KEY 3
#define RETURN_KEY 13
#define MAC_ARR_LEFT 	((unsigned short)63234)
#define MAC_ARR_UP 	((unsigned short)63232)
#define MAC_ARR_RIGHT ((unsigned short)63235)
#define MAC_ARR_DOWN 	((unsigned short)63233)

#define CYPHER_LEFT_OFF 0.4
#define CYPHER_LEFTACCBR_OFF 0.45
#define CYPHER_LEFTACC_OFF 0.3
#define CYPHER_LEFT_ORN3ACC 0.5
#define CYPHER_LEFT_ORN3 0.45
#define CYPHER_LEFT_ORN2ACC 0.55
#define CYPHER_LEFT_ORN2 0.4
#define CYPHER_LEFT_ORN1ACC 0.6
#define CYPHER_LEFT_ORN1 0.45
#define CYPHER_ACC_WIDTH 0.4
#define CYPHER_RIGHT 0.75
#define CYPHER_ERASE_LEFT 3.0
#define CYPHER_ERASE_BOTTOM 1.5
#define CYPHER_ERASE_WIDTH 6.0
#define CYPHER_ERASE_HEIGHT 3.0
#define CYPHER_IMAGE_OFFX 0.5

#define CYPHER_SLUR_TOP 0.5
#define CYPHER_SLUR_BOTTOM 0.6
#define CYPHER_TIE_TOP 0.25
#define CYPHER_SLUR_DOT 0.15

#endif
