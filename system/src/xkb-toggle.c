#include <stdio.h>
#include <X11/Xlib.h>
#include <X11/XKBlib.h>

int main(void) {
    int ev, err, major = XkbMajorVersion, minor = XkbMinorVersion, reason;
    Display *dpy = XkbOpenDisplay(NULL, &ev, &err, &major, &minor, &reason);
    if (!dpy) {
        fprintf(stderr, "xkb-toggle: cannot open display (reason %d)\n", reason);
        return 1;
    }
    XkbStateRec state;
    if (XkbGetState(dpy, XkbUseCoreKbd, &state) != Success) {
        XCloseDisplay(dpy);
        return 1;
    }
    unsigned int next = (state.locked_group == 0) ? 1 : 0;
    int ok = XkbLockGroup(dpy, XkbUseCoreKbd, next);
    XFlush(dpy);
    XCloseDisplay(dpy);
    return ok ? 0 : 1;
}
