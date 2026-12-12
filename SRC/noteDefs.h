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
#define DOT_VERT_MULT ([staffAssoc staffSpace])
#define DOT_HOR_MULT (.14 * pointSize)
#define OFFLINE (pointSize * .125)
//#define DOT_CENTRE (pointSize / 36)
#define DOT_CENTRE (0.0)

#define DOT_OFFSET (pointSize / 2.75)
#define DOT_ADD_X (pointSize / 7)
/*******************************/
#define NOTEWIDTH (.3 * pointSize)
#define NOTEHALFWIDTH (.15 * pointSize)
#define WHOLENOTEWIDTH (pointSize * .4)
#define DOUBLEWHOLENOTEWIDTH (pointSize * .6)
#define WHOLENOTEHALFWIDTH (pointSize * .2)
#define DOUBLEWHOLENOTEHALFWIDTH (pointSize * .3)
#define XOFFSET (.01 * pointSize)
#define STEMWIDTH (.02  * pointSize)
#define NOTEHEAD_HEIGHT (.25 * pointSize)
#define DEFAULT_STEM ([staffAssoc staffSpace] * STEPS_PER_OCTAVE)
#define ACC_MULT (pointSize / 8)
#define NACC_OFF (pointSize / 16)
#define NACC_WIDTH (pointSize / 4)
#define NACC_HEIGHT (pointSize / 4)
#define ACC_ERASE ((accPos*ACC_MULT) + NACC_OFF)
#define EFLAG_OFFSET (pointSize / 1.25)
#define UP_EXT_FLAG (pointSize / 2.2)
#define DOWN_EXT_FLAG (pointSize / 2.2)
#define UP_EXT_FLAG2 (pointSize / 1.5)
#define DOWN_EXT_FLAG2 (pointSize / 1.5)
#define UP_EXT_FLAG3 (pointSize / .8)
#define DOWN_EXT_FLAG3 (pointSize / .8)
#define PET_OFFSET (pointSize * .80)
#define UP_EXT_FLAG33 (pointSize * 0.85)
#define DOWN_EXT_FLAG33 (pointSize * 0.85)
#define DOWN_EXT_FLAG11 (pointSize * 0.48)
#define BEAM_ADJUST 1.0
#define NORMAL_OFF (pointSize * .15)
#define DIA_OFF (pointSize * .16)
#define DIA_YOFF (pointSize / 24)
#define XNOTE_LINE (pointSize / 32)
#define XNOTE_OFF (pointSize * .14)
#define INHALE_OFF (pointSize * .18)
#define DIAMOND_OFF (pointSize / 7)
#define XNOTE_WIDTH (pointSize * .28)
#define CIRCLE_LINE (pointSize / 32)
#define OVAL_OFF (pointSize * .13)
#define BR_OFFH (pointSize / 4.5)
#define BR_OFFV (pointSize / 4)
#define NAT_FLAT_IN (pointSize * .075)
#define SHARP_IN (pointSize * .05)
#define DSHARP_IN (pointSize * -.05)
//#define QFLAT_IN (pointSize * .175)
//#define TQFLAT_IN (pointSize * -.02)
//#define TQSHARP_IN (pointSize * -.1)
//#define QFLAT_IN (pointSize * -.05)
#define QFLAT_IN (pointSize * .05)
#define TQFLAT_IN (pointSize * .08)

//#define QSHARP_IN (pointSize * .05)
#define QSHARP_IN (pointSize * .1)

//#define TQSHARP_IN (pointSize * -.05)
#define TQSHARP_IN (pointSize * 0.0)
#define DFLAT_OFFSET (pointSize * -.1)
/*******************************/
#define SLASH_X (pointSize * .25)
#define SLASH_Y (pointSize * .5)
#define SLASH_LEN (pointSize * .5)
#define SLASH_BEAM_LEN (pointSize * .75)
#define SLASH_LINE_WIDTH (pointSize / 32)
#define TREM_STEP (pointSize / 6)
/*******************************/
