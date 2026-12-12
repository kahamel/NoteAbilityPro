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

/**************************/
#define NUM_COMMANDS 96
static char *const commandText[NUM_COMMANDS] = {
	"d", "w", "h", "q", "e", "s", "t", "x", "h.", "q.", "e.", "s.",
	"rd", "rw", "rh", "rq", "re", "rs", "rt", "rx", "rh.", "rq.", "re.", "rv",
	"&d", "&w", "&h", "&q", "&e", "&s", "&t", "&x", "&h.", "&q.", "&e.", "&s.",
	"gd", "gw", "gh", "gq", "ge", "gs", "gt", "gx", "$", "coda", "fer", "feru",
	"ffff", "fff", "ff", "f", "mf", "mp", "p", "pp", "ppp", "pppp", "fp", "sfp",
	"sf", "fz", "sfz", "sffz", ",", "%", "ped", "*", "db", "ub", "mo", "mor", 
	"lv", "lvv", ">", ".", "_", "^", "^^", "_.", "._", ">.", ".>", ">_",
	"_>", "'", "''", "+", "o", "bl", "dbl", "||", "bl-", ".|", "|.", ".|."
};
/**************************/
