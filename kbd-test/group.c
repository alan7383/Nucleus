// group: prints the active XKB group. group N: locks it.
#include <X11/XKBlib.h>
#include <stdio.h>
#include <stdlib.h>
int main(int c, char **v) {
    Display *d = XOpenDisplay(0);
    if (c > 1) { XkbLockGroup(d, XkbUseCoreKbd, atoi(v[1])); XSync(d, 0); }
    XkbStateRec s; XkbGetState(d, XkbUseCoreKbd, &s);
    printf("%d\n", s.group);
    return 0;
}
