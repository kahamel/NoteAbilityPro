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

//#include "guidoNew.h"

typedef struct{
  char* table[200];
  int length;
} strlist;


void strlist_init(strlist *s);
void strlist_free(strlist *s);
void strlist_addStr(strlist *s, const char *str);
int strlist_findStr(strlist *s, const char *str);
void strlist_clear(strlist *s);

extern strlist tags11;
extern strlist tags13;
extern strlist tags2;

void initStrLists(void);
void freeStrLists(void);

