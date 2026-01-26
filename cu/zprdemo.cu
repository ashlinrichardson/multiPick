/*
 * zprdemo.cu - Simplified single-file CUDA version of ZPR (Zoom-Pan-Rotate) demo
 * 
 * Compile with: nvcc -o zprdemo zprdemo.cu -lGL -lGLU -lglut -lm
 * 
 * Original ZPR module by Nigel Stewart, RMIT University
 */

#include <cstdlib>
#include <cstdio>
#include <cstring>
#include <cmath>
#include <set>

#ifdef __APPLE__
#include <OpenGL/gl.h>
#include <OpenGL/glu.h>
#include <GLUT/glut.h>
#else
#include <GL/gl.h>
#include <GL/glu.h>
#include <GL/glut.h>
#endif

#define MAXBUFFERSIZE 1000000
#define STR_MAX 1000
#define MYFONT GLUT_BITMAP_HELVETICA_12
#define STARTX 500
#define STARTY 500

// Global state
int WINDOWX = 400;
int WINDOWY = 400;

int _mouseX = 0;
int _mouseY = 0;
int _mouseLeft = 0;
int _mouseMiddle = 0;
int _mouseRight = 0;

double _dragPosX = 0.0;
double _dragPosY = 0.0;
double _dragPosZ = 0.0;
double _left = -1.0;
double _right = 1.0;
double _top = 1.0;
double _bottom = -1.0;
double _zNear = -1.0;
double _zFar = 1.0;

std::set<GLint> myPickNames;

double _matrix[16];
double _matrixInverse[16];
GLfloat zprReferencePoint[4] = {0.0f, 0.0f, 0.0f, 0.0f};

char console_string[STR_MAX];
int console_position = 0;
int renderflag = 0;
int fullscreen = 0;
float a1 = 1.0f, a2 = 1.0f, a3 = 1.0f;

// Function pointers for callbacks
void (*selection)(void) = NULL;
void (*pick)(GLint name) = NULL;

// Lighting parameters
static GLfloat light_ambient[] = {0.0, 0.0, 0.0, 1.0};
static GLfloat light_diffuse[] = {1.0, 1.0, 1.0, 1.0};
static GLfloat light_specular[] = {1.0, 1.0, 1.0, 1.0};
static GLfloat light_position[] = {1.0, 1.0, 1.0, 0.0};

static GLfloat mat_ambient[] = {0.7, 0.7, 0.7, 1.0};
static GLfloat mat_diffuse[] = {0.8, 0.8, 0.8, 1.0};
static GLfloat mat_specular[] = {1.0, 1.0, 1.0, 1.0};
static GLfloat high_shininess[] = {100.0};

// Forward declarations
static void zprReshape(int w, int h);
static void zprMouse(int button, int state, int x, int y);
static void zprMotion(int x, int y);
static void zprPick(GLdouble x, GLdouble y, GLdouble delX, GLdouble delY);
static void getMatrix();
static void invertMatrix(const GLdouble *m, GLdouble *out);

// Utility functions
static double vlen(double x, double y, double z) {
    return sqrt(x*x + y*y + z*z);
}

static void pos(double *px, double *py, double *pz, int x, int y, const int *viewport) {
    *px = (double)(x - viewport[0]) / (double)(viewport[2]);
    *py = (double)(y - viewport[1]) / (double)(viewport[3]);
    *px = _left + (*px) * (_right - _left);
    *py = _top + (*py) * (_bottom - _top);
    *pz = _zNear;
}

static void getMatrix() {
    glGetDoublev(GL_MODELVIEW_MATRIX, _matrix);
    invertMatrix(_matrix, _matrixInverse);
}

static void invertMatrix(const GLdouble *m, GLdouble *out) {
    #define MAT(m,r,c) (m)[(c)*4+(r)]
    #define m11 MAT(m,0,0)
    #define m12 MAT(m,0,1)
    #define m13 MAT(m,0,2)
    #define m14 MAT(m,0,3)
    #define m21 MAT(m,1,0)
    #define m22 MAT(m,1,1)
    #define m23 MAT(m,1,2)
    #define m24 MAT(m,1,3)
    #define m31 MAT(m,2,0)
    #define m32 MAT(m,2,1)
    #define m33 MAT(m,2,2)
    #define m34 MAT(m,2,3)
    #define m41 MAT(m,3,0)
    #define m42 MAT(m,3,1)
    #define m43 MAT(m,3,2)
    #define m44 MAT(m,3,3)

    GLdouble det;
    GLdouble d12, d13, d23, d24, d34, d41;
    GLdouble tmp[16];

    d12 = (m31*m42 - m41*m32);
    d13 = (m31*m43 - m41*m33);
    d23 = (m32*m43 - m42*m33);
    d24 = (m32*m44 - m42*m34);
    d34 = (m33*m44 - m43*m34);
    d41 = (m34*m41 - m44*m31);

    tmp[0] =  (m22 * d34 - m23 * d24 + m24 * d23);
    tmp[1] = -(m21 * d34 + m23 * d41 + m24 * d13);
    tmp[2] =  (m21 * d24 + m22 * d41 + m24 * d12);
    tmp[3] = -(m21 * d23 - m22 * d13 + m23 * d12);

    det = m11 * tmp[0] + m12 * tmp[1] + m13 * tmp[2] + m14 * tmp[3];

    if (det != 0.0) {
        GLdouble invDet = 1.0 / det;
        tmp[0] *= invDet;
        tmp[1] *= invDet;
        tmp[2] *= invDet;
        tmp[3] *= invDet;

        tmp[4] = -(m12 * d34 - m13 * d24 + m14 * d23) * invDet;
        tmp[5] =  (m11 * d34 + m13 * d41 + m14 * d13) * invDet;
        tmp[6] = -(m11 * d24 + m12 * d41 + m14 * d12) * invDet;
        tmp[7] =  (m11 * d23 - m12 * d13 + m13 * d12) * invDet;

        d12 = m11*m22 - m21*m12;
        d13 = m11*m23 - m21*m13;
        d23 = m12*m23 - m22*m13;
        d24 = m12*m24 - m22*m14;
        d34 = m13*m24 - m23*m14;
        d41 = m14*m21 - m24*m11;

        tmp[8]  =  (m42 * d34 - m43 * d24 + m44 * d23) * invDet;
        tmp[9]  = -(m41 * d34 + m43 * d41 + m44 * d13) * invDet;
        tmp[10] =  (m41 * d24 + m42 * d41 + m44 * d12) * invDet;
        tmp[11] = -(m41 * d23 - m42 * d13 + m43 * d12) * invDet;
        tmp[12] = -(m32 * d34 - m33 * d24 + m34 * d23) * invDet;
        tmp[13] =  (m31 * d34 + m33 * d41 + m34 * d13) * invDet;
        tmp[14] = -(m31 * d24 + m32 * d41 + m34 * d12) * invDet;
        tmp[15] =  (m31 * d23 - m32 * d13 + m33 * d12) * invDet;

        memcpy(out, tmp, 16 * sizeof(GLdouble));
    }

    #undef m11
    #undef m12
    #undef m13
    #undef m14
    #undef m21
    #undef m22
    #undef m23
    #undef m24
    #undef m31
    #undef m32
    #undef m33
    #undef m34
    #undef m41
    #undef m42
    #undef m43
    #undef m44
    #undef MAT
}

// ZPR initialization
void zprInit() {
    zprReferencePoint[0] = 0.0f;
    zprReferencePoint[1] = 0.0f;
    zprReferencePoint[2] = 0.0f;
    zprReferencePoint[3] = 0.0f;
    getMatrix();

    glutReshapeFunc(zprReshape);
    glutMouseFunc(zprMouse);
    glutMotionFunc(zprMotion);
}

void zprSelectionFunc(void (*f)(void)) {
    selection = f;
}

void zprPickFunc(void (*f)(GLint name)) {
    pick = f;
}

static void zprReshape(int w, int h) {
    GLfloat ratio;
    glViewport(0, 0, w, h);
    glMatrixMode(GL_PROJECTION);
    glLoadIdentity();
    getMatrix();

    if (w <= h) {
        ratio = (GLfloat)h / (GLfloat)w;
        glOrtho(-1.0f, 1.0f, -1.0f * ratio, 1.0f * ratio, -1.0f, 1.0f);
        _bottom = -1.0 * ratio;
        _top = 1.0 * ratio;
    } else {
        ratio = (GLfloat)w / (GLfloat)h;
        glOrtho(-1.0f * ratio, 1.0f * ratio, -1.0f, 1.0f, -1.0f, 1.0f);
        _left = -1.0 * ratio;
        _right = 1.0 * ratio;
    }

    glMatrixMode(GL_MODELVIEW);
}

static void processHits(GLint hits, GLuint buffer[]) {
    myPickNames.clear();
    GLuint *ptr = buffer;
    printf("hits = %d names:{", hits);
    
    for (int i = 0; i < hits; i++) {
        GLuint names = *ptr++;
        ptr++; // mindepth
        ptr++; // maxdepth
        for (GLuint j = 0; j < names; j++) {
            GLint name = *ptr++;
            printf(",%d", name);
            if (name >= 0) {
                myPickNames.insert(name);
            }
        }
    }
    printf("}\n");
}

static void zprPick(GLdouble x, GLdouble y, GLdouble delX, GLdouble delY) {
    GLuint buffer[MAXBUFFERSIZE];
    const int bufferSize = sizeof(buffer) / sizeof(GLuint);
    GLint viewport[4];
    GLdouble projection[16];

    glSelectBuffer(bufferSize, buffer);
    glRenderMode(GL_SELECT);
    glInitNames();

    glMatrixMode(GL_PROJECTION);
    glPushMatrix();
    glGetIntegerv(GL_VIEWPORT, viewport);
    glGetDoublev(GL_PROJECTION_MATRIX, projection);
    glLoadIdentity();
    gluPickMatrix(x, y, delX, delY, viewport);
    glMultMatrixd(projection);

    glMatrixMode(GL_MODELVIEW);

    if (selection) {
        selection();
    }

    GLint hits = glRenderMode(GL_RENDER);
    processHits(hits, buffer);

    glMatrixMode(GL_PROJECTION);
    glPopMatrix();
    glMatrixMode(GL_MODELVIEW);
}

static void zprMouse(int button, int state, int x, int y) {
    GLint viewport[4];

    if (state == GLUT_DOWN && button == GLUT_LEFT_BUTTON) {
        zprPick(x, glutGet(GLUT_WINDOW_HEIGHT) - 1 - y, 3, 3);
    } else {
        if (pick) pick(-1);
    }

    _mouseX = x;
    _mouseY = y;

    if (state == GLUT_UP) {
        switch (button) {
            case GLUT_LEFT_BUTTON:   _mouseLeft = 0; myPickNames.clear(); break;
            case GLUT_MIDDLE_BUTTON: _mouseMiddle = 0; break;
            case GLUT_RIGHT_BUTTON:  _mouseRight = 0; break;
        }
    } else {
        switch (button) {
            case GLUT_LEFT_BUTTON:   _mouseLeft = 1; break;
            case GLUT_MIDDLE_BUTTON: _mouseMiddle = 1; break;
            case GLUT_RIGHT_BUTTON:  _mouseRight = 1; break;
        }
    }

    glGetIntegerv(GL_VIEWPORT, viewport);
    pos(&_dragPosX, &_dragPosY, &_dragPosZ, x, y, viewport);
    glutPostRedisplay();
}

static void zprMotion(int x, int y) {
    int changed = 0;
    const int dx = x - _mouseX;
    const int dy = y - _mouseY;

    GLint viewport[4];
    glGetIntegerv(GL_VIEWPORT, viewport);

    if (dx == 0 && dy == 0) return;

    if (_mouseMiddle || (_mouseLeft && _mouseRight)) {
        // Zoom
        double s = exp((double)dy * 0.01);
        glTranslatef(zprReferencePoint[0], zprReferencePoint[1], zprReferencePoint[2]);
        glScalef(s, s, s);
        glTranslatef(-zprReferencePoint[0], -zprReferencePoint[1], -zprReferencePoint[2]);
        changed = 1;
    } else if (_mouseLeft) {
        // Rotate
        double ax = dy, ay = dx, az = 0.0;
        double angle = vlen(ax, ay, az) / (double)(viewport[2] + 1) * 180.0;
        double bx = _matrixInverse[0]*ax + _matrixInverse[4]*ay + _matrixInverse[8]*az;
        double by = _matrixInverse[1]*ax + _matrixInverse[5]*ay + _matrixInverse[9]*az;
        double bz = _matrixInverse[2]*ax + _matrixInverse[6]*ay + _matrixInverse[10]*az;

        glTranslatef(zprReferencePoint[0], zprReferencePoint[1], zprReferencePoint[2]);
        glRotatef(angle, bx, by, bz);
        glTranslatef(-zprReferencePoint[0], -zprReferencePoint[1], -zprReferencePoint[2]);
        changed = 1;
    } else if (_mouseRight) {
        // Pan
        double px, py, pz;
        pos(&px, &py, &pz, x, y, viewport);
        glLoadIdentity();
        glTranslatef(px - _dragPosX, py - _dragPosY, pz - _dragPosZ);
        glMultMatrixd(_matrix);
        _dragPosX = px;
        _dragPosY = py;
        _dragPosZ = pz;
        changed = 1;
    }

    _mouseX = x;
    _mouseY = y;

    if (changed) {
        getMatrix();
        glutPostRedisplay();
    }
}

// Pick callback
void _pick(GLint name) {
    printf("PickSet:");
    for (std::set<GLint>::iterator it = myPickNames.begin(); it != myPickNames.end(); ++it) {
        printf("%d,", *it);
    }
    printf("\n");
    fflush(stdout);
}

// Text rendering
void renderBitmapString(float x, float y, void *font, const char *string) {
    glRasterPos2f(x, y);
    for (const char *c = string; *c != '\0'; c++) {
        glutBitmapCharacter(font, *c);
    }
}

void setOrthographicProjection() {
    glMatrixMode(GL_PROJECTION);
    glPushMatrix();
    glLoadIdentity();
    gluOrtho2D(0, WINDOWX, 0, WINDOWY);
    glScalef(1, -1, 1);
    glTranslatef(0, -WINDOWY, 0);
    glMatrixMode(GL_MODELVIEW);
}

void resetPerspectiveProjection() {
    glMatrixMode(GL_PROJECTION);
    glPopMatrix();
    glMatrixMode(GL_MODELVIEW);
}

void drawText() {
    glColor3f(0.0f, 1.0f, 0.0f);
    setOrthographicProjection();
    glPushMatrix();
    glLoadIdentity();
    int lightingState = glIsEnabled(GL_LIGHTING);
    glDisable(GL_LIGHTING);
    renderBitmapString(3, WINDOWY - 3, (void *)MYFONT, console_string);
    if (lightingState) glEnable(GL_LIGHTING);
    glPopMatrix();
    resetPerspectiveProjection();
}

// Draw the scene with pickable objects
void drawAxes() {
    // Sphere 0 - movable
    glPushMatrix();
    glPushName(0);
    glTranslatef(a1, a2, a3);
    glColor3f(1, 0, 0);
    if (myPickNames.count(0)) glColor3f(0, 1, 1);
    glutSolidSphere(0.5, 8, 8);
    glPopName();
    glPopMatrix();

    // Sphere 4 - center
    glPushMatrix();
    glPushName(4);
    glColor3f(1, 0, 0);
    if (myPickNames.count(4)) glColor3f(0, 1, 1);
    glutSolidSphere(0.7, 20, 20);
    glPopName();
    glPopMatrix();

    // Cone 1
    glPushMatrix();
    glPushName(1);
    glColor3f(0, 0, 1);
    if (myPickNames.count(1)) glColor3f(1, 1, 0);
    glRotatef(90.0f * a1, 0, 1, 0);
    glutSolidCone(0.6, 4.0, 20, 20);
    glPopName();
    glPopMatrix();

    // Cone 2
    glPushMatrix();
    glPushName(2);
    glColor3f(0, 0, 1);
    if (myPickNames.count(2)) glColor3f(1, 1, 0);
    glRotatef(-90.0f * a1, 1, 0, 0);
    glutSolidCone(0.6, 4.0, 20, 20);
    glPopName();
    glPopMatrix();

    // Cone 3
    glPushMatrix();
    glPushName(3);
    glColor3f(0, 0, 1);
    if (myPickNames.count(3)) glColor3f(1, 1, 0);
    glutSolidCone(0.6, 4.0, 20, 20);
    glPopName();
    glPopMatrix();
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    drawAxes();
    drawText();
    glutSwapBuffers();
    renderflag = 0;
}

void keyboard(unsigned char key, int x, int y) {
    switch (key) {
        case 8:   // Backspace
        case 127: // Delete (on some systems)
            if (console_position > 0) {
                console_position--;
                console_string[console_position] = '\0';
                printf("STRING: %s\n", console_string);
                display();
            }
            break;

        case 13: // Enter
            console_string[0] = '\0';
            console_position = 0;
            display();
            break;

        case 27: // Escape
            exit(0);
            break;

        default:
            console_string[console_position++] = (char)key;
            console_string[console_position] = '\0';
            printf("STRING: %s\n", console_string);
            display();
            break;
    }
}

void idle() {
    if (renderflag) {
        glFlush();
        glutPostRedisplay();
    }
}

int main(int argc, char *argv[]) {
    pick = _pick;

    printf("main()\n");
    renderflag = 0;
    a1 = a2 = a3 = 1;
    console_position = 0;
    console_string[0] = '\0';
    fullscreen = 0;

    printf("try glut init...\n");
    glutInit(&argc, argv);
    printf("glutInit()\n");

    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB | GLUT_DEPTH);
    glutInitWindowSize(STARTX, STARTY);
    glutCreateWindow("ZPR Demo (CUDA)");
    zprInit();

    printf("glutCreateWindow()\n");

    glutDisplayFunc(display);
    glutKeyboardFunc(keyboard);
    glutIdleFunc(idle);

    glScalef(0.25, 0.25, 0.25);

    zprSelectionFunc(drawAxes);
    zprPickFunc(pick);

    // Initialize lighting
    glLightfv(GL_LIGHT0, GL_AMBIENT, light_ambient);
    glLightfv(GL_LIGHT0, GL_DIFFUSE, light_diffuse);
    glLightfv(GL_LIGHT0, GL_SPECULAR, light_specular);
    glLightfv(GL_LIGHT0, GL_POSITION, light_position);

    glMaterialfv(GL_FRONT, GL_AMBIENT, mat_ambient);
    glMaterialfv(GL_FRONT, GL_DIFFUSE, mat_diffuse);
    glMaterialfv(GL_FRONT, GL_SPECULAR, mat_specular);
    glMaterialfv(GL_FRONT, GL_SHININESS, high_shininess);

    glEnable(GL_LIGHTING);
    glEnable(GL_LIGHT0);
    glDepthFunc(GL_LESS);
    glEnable(GL_DEPTH_TEST);
    glEnable(GL_NORMALIZE);
    glEnable(GL_COLOR_MATERIAL);

    glutMainLoop();
    return 0;
}

