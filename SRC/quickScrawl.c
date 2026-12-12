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
#include <stdio.h>
#include <math.h>


#include "templates.h"

typedef struct {
    float x;
    float y;
}point;

static point mouseList[VECTORSIZE + 1];
static int vectorList[VECTORSIZE];
static int prevVector;
static int vectorCount;
int dragVector;	
point mouseStart, mouseEnd, lastMouse;

/*****************************************************/
/*****************************************************/
/*****************************************************/
/*****************************************************/
int LoadVector(void)
{
	if (vectorCount < VECTORSIZE) {
		vectorList[vectorCount] = dragVector;
		mouseList[vectorCount+1].x = lastMouse.x;
		mouseList[vectorCount+1].y = lastMouse.y;
		mouseStart = mouseEnd;
		vectorCount++;
		prevVector = dragVector;
	}
	return 1;
}
/*****************************************************/
int checkDirection(void)
{
	short diff = dragVector - prevVector;
	if (!(diff == 0 || diff == 1 || diff == -1 || diff == 7 || diff == -7)) {
		LoadVector();
	}
	return 1;
}
/*****************************************************/
int clearVectors(void)
{
	register int i;
	for (i = 0; i < VECTORSIZE; i++) vectorList[i] = 0;
	for (i = 0; i <= VECTORSIZE; i++) {
		mouseList[i].x = 0;
		mouseList[i].y = 0;
	}
	vectorCount = 0;
	mouseList[vectorCount].x = mouseStart.x;
	mouseList[vectorCount].y = mouseStart.y;
	prevVector = PREVVECTORVALUE;
	return 1;
}
/*****************************************************/
int checkAgainst(vTemplate template)
{
	register int i;
	int cVect;
	for (i = 0 ; i < VECTORSIZE; i++) {
		if (vectorList[i] == 0 && template[i] == 0) return 1;
		else { 
			cVect = (int)(pow(2.0,(double)(vectorList[i] - 1)));	
			if (!(cVect & template[i])) return 0;
		}
	}
	return 1;
}
/*****************************************************/
int compareVector(void)
{
	register int i;
	int found;
	for (i = 0; i < NUMVECTORS; i++) {
		found = checkAgainst(pencilTemplate[i]);
		if (found) return i + 1;
	}
	return 0;
}
/*****************************************************/
int quadrantA(float dx, float dy)
{
	if (dx <= dy) {
		if (dx * 2 < dy) return VectorN;
		else return VectorNE;
	}
	else {
		if (dx < dy * 2) return VectorNE;
		else return VectorE;
	}
}	
/*****************************************************/
int quadrantB(float dx, float dy)
{
	if (dx > dy) {
		if (dx > dy * 2) return VectorE;
		else return VectorSE;
	}
	else {
		if (dx * 2 > dy) return VectorSE;
		else return VectorS;
	}
}	
/*****************************************************/
int quadrantC(float dx, float dy)
{
	if (dx < dy) {
		if (dx * 2 < dy) return VectorS;
		else return VectorSW;
	}
	else {
		if (dx < dy * 2) return VectorSW;
		else return VectorW;
	}
}	
/*****************************************************/
int quadrantD(float dx, float dy)
{
	if (dx > dy) {
		if (dx > dy * 2) return VectorW;
		else return VectorNW;
	}
	else {
		if (dx * 2 > dy) return VectorNW;
		else return VectorN;
	}
}	
/*****************************************************/
int findVectorDirection(point startLoc, point endLoc)
{
	float deltaX = endLoc.x - startLoc.x;
	float deltaY = endLoc.y - startLoc.y;
	if (deltaY <= 0.0) {
		if (deltaX <= 0.0) return quadrantC(-deltaX, -deltaY);
		else return quadrantB(deltaX, -deltaY);
	}
	else {
		if (deltaX <= 0.0) return quadrantD(-deltaX, deltaY);
		else return quadrantA(deltaX, deltaY);
	}
	return 0;
}
/*****************************************************/
