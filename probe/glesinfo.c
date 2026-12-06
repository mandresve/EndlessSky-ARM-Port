/* glesinfo — GPU and gamepad probe for the Endless Sky port (Phase 0 of PLAN.md).
 *
 * Creates an OpenGL ES 3.0 context the way Endless Sky does (SDL2) and prints the limits the port depends on,
 * then lists the pads SDL sees and their game controller mappings. With a number of seconds as argument it also
 * prints every button/axis event for that long, to tell which physical button SDL calls A. During the test the
 * screen stays dark blue and flashes green on every button press (red on axis motion).
 *
 *   ./glesinfo            GPU + pads
 *   ./glesinfo 15         ... plus 15 s of input events
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include <SDL.h>
#include <GLES3/gl3.h>

#ifndef GL_COMPRESSED_RGBA8_ETC2_EAC
#define GL_COMPRESSED_RGBA8_ETC2_EAC 0x9278
#endif

static SDL_Window *win;
static SDL_GLContext ctx;

static void gpu_info(void) {
    SDL_GL_SetAttribute(SDL_GL_DOUBLEBUFFER, 1);
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_MAJOR_VERSION, 3);
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_MINOR_VERSION, 0);
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_PROFILE_MASK, SDL_GL_CONTEXT_PROFILE_ES);
    SDL_Window *w = win = SDL_CreateWindow("glesinfo", SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED, 1024, 768,
                                     SDL_WINDOW_OPENGL | SDL_WINDOW_FULLSCREEN_DESKTOP);
    if (!w) {
        printf("SDL_CreateWindow: %s\n", SDL_GetError());
        return;
    }
    ctx = SDL_GL_CreateContext(w);
    if (!ctx) {
        printf("SDL_GL_CreateContext (ES 3.0): %s\n", SDL_GetError());
        SDL_DestroyWindow(w);
        win = NULL;
        return;
    }
    int dw, dh;
    SDL_GL_GetDrawableSize(w, &dw, &dh);
    printf("video driver: %s, drawable %dx%d\n", SDL_GetCurrentVideoDriver(), dw, dh);
    printf("GL_VENDOR: %s\nGL_RENDERER: %s\nGL_VERSION: %s\nGL_SHADING_LANGUAGE_VERSION: %s\n",
           (const char *)glGetString(GL_VENDOR), (const char *)glGetString(GL_RENDERER),
           (const char *)glGetString(GL_VERSION), (const char *)glGetString(GL_SHADING_LANGUAGE_VERSION));

    static const struct { GLenum e; const char *n; } ints[] = {
        {GL_MAX_TEXTURE_SIZE, "GL_MAX_TEXTURE_SIZE"},
        {GL_MAX_ARRAY_TEXTURE_LAYERS, "GL_MAX_ARRAY_TEXTURE_LAYERS"},
        {GL_MAX_3D_TEXTURE_SIZE, "GL_MAX_3D_TEXTURE_SIZE"},
        {GL_MAX_RENDERBUFFER_SIZE, "GL_MAX_RENDERBUFFER_SIZE"},
        {GL_MAX_TEXTURE_IMAGE_UNITS, "GL_MAX_TEXTURE_IMAGE_UNITS"},
        {GL_MAX_VERTEX_ATTRIBS, "GL_MAX_VERTEX_ATTRIBS"},
        {GL_MAX_FRAGMENT_UNIFORM_VECTORS, "GL_MAX_FRAGMENT_UNIFORM_VECTORS"},
        {GL_MAX_VERTEX_UNIFORM_VECTORS, "GL_MAX_VERTEX_UNIFORM_VECTORS"},
        {GL_MAX_VARYING_VECTORS, "GL_MAX_VARYING_VECTORS"},
    };
    for (size_t i = 0; i < sizeof ints / sizeof ints[0]; i++) {
        GLint v = -1;
        glGetIntegerv(ints[i].e, &v);
        printf("%s: %d\n", ints[i].n, v);
    }

    GLint nfmt = 0;
    glGetIntegerv(GL_NUM_COMPRESSED_TEXTURE_FORMATS, &nfmt);
    GLint *fmts = calloc(nfmt > 0 ? (size_t)nfmt : 1, sizeof *fmts);
    glGetIntegerv(GL_COMPRESSED_TEXTURE_FORMATS, fmts);
    int etc2 = 0;
    printf("compressed formats (%d):", nfmt);
    for (int i = 0; i < nfmt; i++) {
        printf(" 0x%04x", fmts[i]);
        if (fmts[i] == GL_COMPRESSED_RGBA8_ETC2_EAC) etc2 = 1;
    }
    printf("\nETC2 RGBA8 (0x9278): %s\n", etc2 ? "yes" : "NO");
    free(fmts);

    GLint next = 0;
    glGetIntegerv(GL_NUM_EXTENSIONS, &next);
    printf("extensions (%d):", next);
    for (int i = 0; i < next; i++) printf(" %s", (const char *)glGetStringi(GL_EXTENSIONS, (GLuint)i));
    printf("\n");

    /* The tallest Endless Sky sprite is 42x8000 (images/effect/dragonflame+0.png): can it be uploaded? */
    GLuint tex;
    glGenTextures(1, &tex);
    glBindTexture(GL_TEXTURE_2D_ARRAY, tex);
    while (glGetError() != GL_NO_ERROR) {
    }
    glTexImage3D(GL_TEXTURE_2D_ARRAY, 0, GL_RGBA8, 42, 8000, 1, 0, GL_RGBA, GL_UNSIGNED_BYTE, NULL);
    GLenum err = glGetError();
    printf("2D array texture 42x8000x1 RGBA8: %s (0x%04x)\n", err == GL_NO_ERROR ? "ok" : "FAILED", err);
    glDeleteTextures(1, &tex);

    printf("swap interval -1 (adaptive vsync): %s\n", SDL_GL_SetSwapInterval(-1) == 0 ? "ok" : "no");
    glClearColor(0.0f, 0.0f, 0.3f, 1.0f);
    glClear(GL_COLOR_BUFFER_BIT);
    SDL_GL_SwapWindow(w);
}

/* Background colour: flashes on input so the tester sees the press was read. */
static void paint(float r, float g, float b) {
    if (!ctx) return;
    glClearColor(r, g, b, 1.0f);
    glClear(GL_COLOR_BUFFER_BIT);
    SDL_GL_SwapWindow(win);
}

static void pads(int seconds) {
    const char *file = getenv("SDL_GAMECONTROLLERCONFIG_FILE");
    if (file) printf("SDL_GAMECONTROLLERCONFIG_FILE=%s -> %d mappings\n", file, SDL_GameControllerAddMappingsFromFile(file));
    printf("SDL_GAMECONTROLLERCONFIG=%s\n", getenv("SDL_GAMECONTROLLERCONFIG") ? "(set)" : "(unset)");
    int n = SDL_NumJoysticks();
    printf("joysticks: %d\n", n);
    for (int i = 0; i < n; i++) {
        char guid[64];
        SDL_JoystickGetGUIDString(SDL_JoystickGetDeviceGUID(i), guid, sizeof guid);
        printf("  [%d] \"%s\" guid %s vendor %04x product %04x version %04x game controller: %s\n", i,
               SDL_JoystickNameForIndex(i), guid, SDL_JoystickGetDeviceVendor(i), SDL_JoystickGetDeviceProduct(i),
               SDL_JoystickGetDeviceProductVersion(i), SDL_IsGameController(i) ? "yes" : "no");
        if (SDL_IsGameController(i)) {
            SDL_GameController *gc = SDL_GameControllerOpen(i);
            char *m = SDL_GameControllerMapping(gc);
            printf("      mapping: %s\n", m ? m : "(none)");
            SDL_free(m);
        } else {
            SDL_Joystick *j = SDL_JoystickOpen(i);
            printf("      raw: %d buttons, %d axes, %d hats\n", SDL_JoystickNumButtons(j), SDL_JoystickNumAxes(j),
                   SDL_JoystickNumHats(j));
        }
    }
    if (seconds <= 0) return;
    printf("press buttons for %d s (A, B, X, Y, L1, R1, L2, R2, Select, Start, Menu, sticks)...\n", seconds);
    fflush(stdout);
    Uint32 end = SDL_GetTicks() + (Uint32)seconds * 1000u, flash = 0;
    int kind = 0;
    while (SDL_GetTicks() < end) {
        SDL_Event e;
        while (SDL_PollEvent(&e)) {
            if (e.type == SDL_CONTROLLERBUTTONDOWN || e.type == SDL_JOYBUTTONDOWN || e.type == SDL_JOYHATMOTION) {
                kind = 1;
                flash = SDL_GetTicks() + 150;
            } else if ((e.type == SDL_CONTROLLERAXISMOTION && (e.caxis.value > 20000 || e.caxis.value < -20000))) {
                kind = 2;
                flash = SDL_GetTicks() + 150;
            }
            switch (e.type) {
            case SDL_CONTROLLERBUTTONDOWN:
                printf("  pad button %s\n", SDL_GameControllerGetStringForButton((SDL_GameControllerButton)e.cbutton.button));
                break;
            case SDL_CONTROLLERAXISMOTION:
                if (e.caxis.value > 20000 || e.caxis.value < -20000)
                    printf("  pad axis %s %d\n", SDL_GameControllerGetStringForAxis((SDL_GameControllerAxis)e.caxis.axis), e.caxis.value);
                break;
            case SDL_JOYBUTTONDOWN: printf("  joy button %d\n", e.jbutton.button); break;
            case SDL_JOYHATMOTION: if (e.jhat.value) printf("  joy hat %d\n", e.jhat.value); break;
            case SDL_JOYAXISMOTION:
                if (e.jaxis.value > 20000 || e.jaxis.value < -20000) printf("  joy axis %d %d\n", e.jaxis.axis, e.jaxis.value);
                break;
            case SDL_KEYDOWN: printf("  key %s\n", SDL_GetKeyName(e.key.keysym.sym)); break;
            default: break;
            }
            fflush(stdout);
        }
        if (SDL_GetTicks() < flash) paint(kind == 1 ? 0.0f : 0.6f, kind == 1 ? 0.6f : 0.0f, 0.0f);
        else paint(0.0f, 0.0f, 0.3f);
        SDL_Delay(5);
    }
    printf("input test finished\n");
}

int main(int argc, char **argv) {
    int seconds = argc > 1 ? atoi(argv[1]) : 0;
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_GAMECONTROLLER) != 0) {
        printf("SDL_Init: %s\n", SDL_GetError());
        return 1;
    }
    SDL_version v;
    SDL_GetVersion(&v);
    printf("SDL %d.%d.%d\n", v.major, v.minor, v.patch);
    gpu_info();
    pads(seconds);
    if (ctx) SDL_GL_DeleteContext(ctx);
    if (win) SDL_DestroyWindow(win);
    SDL_Quit();
    return 0;
}
