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

#ifndef __TPageLayout__
#define __TPageLayout__

#include "exports.h"

#include <string>

#include "bimap.h"
#include "TScoreVisitor.h"

namespace MusicXML 
{

/*!
*/
class EXP TPageLayout : public visitable, public smartable {
    
    public:
		enum { undefined=-1 };

        EXP friend SMARTP<TPageLayout> newPageLayout();
        

        void setHeight(long h);
        void setWidth(long w);
		void setLeftMargin(long l);
		void setRightMargin(long r);
		void setTopMargin(long t);
		void setBottomMargin(long b);
		
        long getWidth() const			{ return fWidth; }
        long getHeight() const			{ return fHeight; }
		long getLeftMargin() const		{ return fLeftMargin; }
		long getRightMargin() const		{ return fRightMargin; }
		long getTopMargin() const		{ return fTopMargin; }
		long getBottomMargin() const	{ return fBottomMargin; }
		
		virtual void accept(TScoreVisitor& visitor);
    
   
//    protected:
        TPageLayout() : fWidth(undefined), fHeight(undefined), fLeftMargin(undefined),  fRightMargin(undefined), fTopMargin(undefined), fBottomMargin(undefined) {}
        virtual ~TPageLayout() {}

    private:
        long 	fWidth;
        long 	fHeight;
        long 	fLeftMargin;
        long 	fRightMargin;
        long 	fTopMargin;
        long 	fBottomMargin;
  
};
typedef SMARTP<TPageLayout> SPageLayout;

} // namespace MusicXML


#endif
