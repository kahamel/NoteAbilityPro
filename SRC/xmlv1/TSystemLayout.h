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

#ifndef __TSystemLayout__
#define __TSystemLayout__

#include "exports.h"

#include <string>

#include "bimap.h"
#include "TScoreVisitor.h"

namespace MusicXML 
{
	
	class EXP TSystemLayout : public visitable, public smartable {
    
    public:
		enum {undefined=-1};

        EXP friend SMARTP<TSystemLayout> newSystemLayout();
        
        void setLeftMargin(long l);
        void setRightMargin(long r);
        void setSystemDistance(long sd);
        void setTopSystemDistance(long tsd);

        long getLeftMargin() const			{ return fLeftMargin; }
        long getRightMargin() const			{ return fRightMargin; }
        long getSystemDistance() const		{ return fSystemDistance; }
        long getTopSystemDistance() const	{ return fTopSystemDistance; }

		virtual void accept(TScoreVisitor& visitor);
 
//    protected:
        TSystemLayout() : fLeftMargin(undefined), fRightMargin(undefined), fSystemDistance(undefined), fTopSystemDistance(undefined) {}
        virtual ~TSystemLayout() {}

    private:
        long 	fLeftMargin;
        long 	fRightMargin;
        long 	fSystemDistance;
        long 	fTopSystemDistance;
};
typedef SMARTP<TSystemLayout> SSystemLayout;

/******************************************/
	
class EXP TStaffLayout : public visitable, public smartable {
	
public:
	enum {undefined=-1};
	
	EXP friend SMARTP<TStaffLayout> newStaffLayout();
		
	void 	setStaffNum(int num);
	void	setStaffDistance(long std);

	int 	getStaffNum()					{ return fStaffNum; }
	long	getStaffDistance() const		{ return fStaffDistance; }
	
	virtual void accept(TScoreVisitor& visitor);
	
//protected:
	TStaffLayout() : fStaffDistance(undefined), fStaffNum(undefined) {}
	virtual ~TStaffLayout() {}
	
private:
	long 	fStaffDistance; 
	int		fStaffNum;
};
typedef SMARTP<TStaffLayout> SStaffLayout;
	
	
	
} // namespace MusicXML


#endif
