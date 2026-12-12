/*

  MusicXML Library
  Copyright (C) 2003  Grame

  This library is free software; you can redistribute it and/or
  modify it under the terms of the GNU Lesser General Public
  License as published by the Free Software Foundation; either
  version 2.1 of the License, or (at your option) any later version.

  This library is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
  Lesser General Public License for more details.

  You should have received a copy of the GNU Lesser General Public
  License along with this library; if not, write to the Free Software
  Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA

  Grame Research Laboratory, 9 rue du Garet, 69001 Lyon - France
  grame@grame.fr

*/

#include "TSystemLayout.h"

using namespace MusicXML;

namespace MusicXML 
{

//______________________________________________________________________________

//______________________________________________________________________________
// the new function
//______________________________________________________________________________
SSystemLayout newSystemLayout() { TSystemLayout * o = new TSystemLayout(); assert(o!=0); return o; }
	
SStaffLayout newStaffLayout() { TStaffLayout * o = new TStaffLayout(); assert(o!=0); return o; }

//______________________________________________________________________________
void TSystemLayout::setLeftMargin(long l)		{ fLeftMargin = l; }
void TSystemLayout::setRightMargin(long r)		{ fRightMargin = r; }
void TSystemLayout::setSystemDistance(long sd)	{ fSystemDistance = sd; }
void TSystemLayout::setTopSystemDistance(long tsd){ fTopSystemDistance = tsd; }
	
	
//______________________________________________________________________________
void TSystemLayout::accept(TScoreVisitor& visitor)
{
	SSystemLayout sptr(this);
	visitor.visite(sptr);
}
//______________________________________________________________________________
//______________________________________________________________________________

void TStaffLayout::setStaffDistance(long std)		{ fStaffDistance = std; }
void TStaffLayout::setStaffNum(int num)	{ fStaffNum = num; }
	
//______________________________________________________________________________
void TStaffLayout::accept(TScoreVisitor& visitor)
{
	SStaffLayout sptr(this);
	visitor.visite(sptr);
}
	
	
}
