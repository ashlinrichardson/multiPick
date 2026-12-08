# Linux (as before) and macOS (Apple Silicon or Intel): just type   make
OBJS = newzpr.o zprdemo.o sbs.o sbs_display.o
CC = g++  
DEBUG = #-g
UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
# macOS: Apple's built-in OpenGL/GLUT; ApplicationServices (CoreGraphics) finds the XR glasses display
CFLAGS =  -c -w $(DEBUG) -O3 -DGL_SILENCE_DEPRECATION
LFLAGS =  $(DEBUG) -lm -framework GLUT -framework OpenGL -framework ApplicationServices
else
CFLAGS =  -c -w $(DEBUG) -O5 
LFLAGS =  $(DEBUG) -lm -lGL -lGLU -lglut
endif
zpr: $(OBJS)
	$(CC)   $(OBJS) -o  zpr.exe  $(LFLAGS)
newzpr.o: newzpr.cpp  newzpr.h
	$(CC) $(CFLAGS) newzpr.cpp
zprdemo.o:	zprdemo.cpp	newzpr.h  newzpr.cpp sbs.h
	$(CC)	    $(CFLAGS)	    zprdemo.cpp
sbs.o: sbs.cpp sbs.h sbs_display.h newzpr.h
	$(CC) $(CFLAGS) sbs.cpp
sbs_display.o: sbs_display.cpp sbs_display.h
	$(CC) $(CFLAGS) sbs_display.cpp
clean:
	rm -f *.o zpr.exe
