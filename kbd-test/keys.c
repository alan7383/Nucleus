// keys +37 +24 -24 -37 g1 ...: presses / releases evdev keycodes through XTEST, gN locks an XKB group.
// Unlike xdotool, which locks a group of its own around every key.
#include <X11/XKBlib.h>
#include <X11/extensions/XTest.h>
#include <stdlib.h>
#include <unistd.h>
int main(int c, char **v) {
    Display *d = XOpenDisplay(0);
    for (int i = 1; i < c; i++) {
        int n = atoi(v[i] + 1);
        if (v[i][0] == 'g') XkbLockGroup(d, XkbUseCoreKbd, n);
        else XTestFakeKeyEvent(d, n, v[i][0] == '+', 0);
        XSync(d, 0);
        usleep(100000);
    }
    return 0;
}
