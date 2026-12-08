# Linux (as before) and macOS: just type   make
OBJS = zpr.o zprdemo.o
CC = gcc
DEBUG = #-g
UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
CFLAGS =  -c -w $(DEBUG) -O3 -DGL_SILENCE_DEPRECATION
LFLAGS =  $(DEBUG) -lm -framework GLUT -framework OpenGL
else
CFLAGS =  -c -w $(DEBUG) -O3 
LFLAGS =  $(DEBUG) -lm -lGL -lGLU -lglut
endif
zpr: $(OBJS)
	$(CC)	$(OBJS)	-o	zpr	$(LFLAGS)
zpr.o: zpr.c  zpr.h
	$(CC)	$(CFLAGS)	zpr.c
zprdemo.o:	zprdemo.c	zpr.h	zpr.c
	$(CC)	$(CFLAGS)	zprdemo.c
