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

/************ 
CONTENTS OF FILE:
	all articulation defines (for sizes and offsets)
*************/
/*********************************************************************/
#define ACC_XOFFSET ([(NWNote *)noteAssoc pointSize] * .2)
#define ACC_YOFFSET ([(NWNote *)noteAssoc pointSize] * .2)
#define ACC_WIDTH ([(NWNote *)noteAssoc pointSize] * .4)
#define ACC_HEIGHT ([(NWNote *)noteAssoc pointSize] * .4)

#define ACC_XOFF ([(NWNote *)noteAssoc pointSize] * -.16)
#define ACC_YOFF ([(NWNote *)noteAssoc pointSize] * -.125)

#define DOT_XOFF ([(NWNote *)noteAssoc pointSize] * -.04)
#define DOT_YOFF ([(NWNote *)noteAssoc pointSize] * 0.0)

#define TENUTO_XOFF ([(NWNote *)noteAssoc pointSize] * -.13)
#define TENUTO_YOFF ([(NWNote *)noteAssoc pointSize] * 0.01)
#define TENUTO_YOFF2 ([(NWNote *)noteAssoc pointSize] * -0.01)

#define HAT_XOFF ([(NWNote *)noteAssoc pointSize] * -.13)
#define HAT_YOFF ([(NWNote *)noteAssoc pointSize] * -.18)
#define HAT_YOFF2 ([(NWNote *)noteAssoc pointSize] * -.25)

#define DOT_BELOW ([(NWNote *)noteAssoc pointSize] * .04)
#define DOT_ABOVE ([(NWNote *)noteAssoc pointSize] * -.05)
#define TENUTOD_XOFF ([(NWNote *)noteAssoc pointSize] * -.13)
#define TENUTOD_YOFF ([(NWNote *)noteAssoc pointSize] * .07)
#define TENUTOD_YOFF2 ([(NWNote *)noteAssoc pointSize] * -.07)

#define ACCENTD_XOFF ([(NWNote *)noteAssoc pointSize] * -.16)
#define ACCENTD_YOFF ([(NWNote *)noteAssoc pointSize] * .12)
#define ACCENTD_YOFF2 ([(NWNote *)noteAssoc pointSize] * -.38)

#define TENUTO_BELOW ([(NWNote *)noteAssoc pointSize] * .07)
#define ACCENTTEN_XOFF ([(NWNote *)noteAssoc pointSize] * -.16)
#define ACCENTTEN_YOFF ([(NWNote *)noteAssoc pointSize] * .12)
#define ACCENTTEN_YOFF2 ([(NWNote *)noteAssoc pointSize] * -.38)

#define HNCLOSED_XOFF ([(NWNote *)noteAssoc pointSize] * -.13)
#define HNCLOSED_YOFF ([(NWNote *)noteAssoc pointSize] * 0.0)
#define HNCLOSED_YOFF2 ([(NWNote *)noteAssoc pointSize] * 0.0)
#define HNOPEN_XOFF ([(NWNote *)noteAssoc pointSize] * -.1)
#define HNOPEN_YOFF ([(NWNote *)noteAssoc pointSize] * .01)
