
APPL = xml
OUT  = xmlparse.cpp xmllex.cpp xmlparse.h
OBJ  = xmlparse.o xmllex.o 
CXXFLAGS = -I../core -DMAIN
LEX  := flex
YACC := bison
PREFIX := libmxml

code : $(OUT)
	cp $(OUT) ../core

$(APPL) : $(OBJ)
	gcc $(DEBUG) $(OBJ) -lstdc++ -o $(APPL)

xmlparse.cpp : xml.y
	rm -f xmlparse.h
	$(YACC) -d -o xmlparse.cpp  -p $(PREFIX) xml.y

xmlparse.h :
	-[ -f xmlparse.hpp ] && mv xmlparse.hpp xmlparse.h
	-[ -f xmlparse.cpp.h ] && mv xmlparse.cpp.h xmlparse.h

xmllex.cpp : xml.l xmlparse.h
	$(LEX) -I -P$(PREFIX) -t xml.l | grep -v unistd > xmllex.cpp

clean:
	rm -f $(APPL) $(OUT) $(OBJ)
