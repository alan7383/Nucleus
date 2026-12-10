// For every installed layout, the letter keys whose VK would differ between the plain and the Command layer.
#include <Carbon/Carbon.h>
#include <stdio.h>
static int get(const UCKeyboardLayout *l, int code, int mods, UniChar *out) {
    UInt32 dead = 0; UniCharCount n = 0; UniChar s[16] = {0};
    if (UCKeyTranslate(l, code, kUCKeyActionDisplay, mods, LMGetKbdType(), kUCKeyTranslateNoDeadKeysMask, &dead, 16, &n, s)) return -1;
    *out = s[0]; return (int)n;
}
static int vk(int n, UniChar c) { // like layout_letter_vk, 0 = keeps its position
    if (n != 1) return 0;
    if (c >= 'a' && c <= 'z') return c - 32;
    if (c >= 'A' && c <= 'Z') return c;
    return 0;
}
int main(void) {
    CFArrayRef a = TISCreateInputSourceList(NULL, true);
    int total = 0, differ = 0;
    for (CFIndex i = 0; i < CFArrayGetCount(a); i++) {
        TISInputSourceRef t = (TISInputSourceRef)CFArrayGetValueAtIndex(a, i);
        CFDataRef d = TISGetInputSourceProperty(t, kTISPropertyUnicodeKeyLayoutData);
        if (!d) continue;
        const UCKeyboardLayout *l = (const UCKeyboardLayout *)CFDataGetBytePtr(d);
        char id[256] = ""; CFStringGetCString(TISGetInputSourceProperty(t, kTISPropertyInputSourceID), id, 256, kCFStringEncodingUTF8);
        char diff[4096] = ""; int p = 0; total++;
        for (int c = 0; c < 48; c++) {
            UniChar b = 0, m = 0; int nb = get(l, c, 0, &b), nm = get(l, c, 1, &m), vb = vk(nb, b), vm = vk(nm, m);
            if (vb != vm) p += snprintf(diff + p, sizeof diff - p, " %d:U+%04X>U+%04X(%d)", c, b, m, nm);
        }
        if (p) { differ++; printf("SWEEP %s%s\n", id, diff); }
    }
    printf("SWEEP total=%d differ=%d\n", total, differ);
}
