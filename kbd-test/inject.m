// Selects layouts and sends key events to the key window, with and without Command.
#import <Cocoa/Cocoa.h>
#import <Carbon/Carbon.h>
static void sendKey(BOOL down, unsigned short code, NSEventModifierFlags f) {
    NSWindow *w = NSApp.keyWindow ?: NSApp.windows.firstObject;
    [NSApp sendEvent:[NSEvent keyEventWithType:down ? NSEventTypeKeyDown : NSEventTypeKeyUp location:NSZeroPoint modifierFlags:f
        timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:w.windowNumber context:nil characters:@"x" charactersIgnoringModifiers:@"x" isARepeat:NO keyCode:code]];
}
void nucleus_tao_post_quit_requested(void) {}
static void after(int ms, dispatch_block_t b) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, ms * NSEC_PER_MSEC), dispatch_get_main_queue(), b);
}
static NSArray *ids;
static void run(int n) { // one step after the other: layout n / 8, Command n / 4 % 2, key n % 4
    static const unsigned short codes[] = {12, 0, 8, 9}; // positions Q A C V
    if (n == (int)ids.count * 8) { fflush(stdout); _exit(0); }
    if (n % 8 == 0) {
        NSString *full = [@"com.apple.keylayout." stringByAppendingString:ids[n / 8]];
        NSArray *l = CFBridgingRelease(TISCreateInputSourceList((__bridge CFDictionaryRef)@{(__bridge id)kTISPropertyInputSourceID: full}, true));
        TISEnableInputSource((__bridge TISInputSourceRef)l[0]);
        TISSelectInputSource((__bridge TISInputSourceRef)l[0]);
    }
    after(n % 8 ? 50 : 500, ^{
        TISInputSourceRef cur = TISCopyCurrentKeyboardLayoutInputSource();
        NSEventModifierFlags f = n / 4 % 2 ? NSEventModifierFlagCommand : 0;
        printf("KEY %s %s position=%c\n", [(__bridge NSString *)TISGetInputSourceProperty(cur, kTISPropertyInputSourceID) UTF8String], f ? "Cmd" : "plain", "QACV"[n % 4]);
        fflush(stdout);
        sendKey(YES, codes[n % 4], f);
        sendKey(NO, codes[n % 4], f);
        after(250, ^{ run(n + 1); });
    });
}
void inject_start(void) {
    ids = @[@"US", @"French", @"German", @"Dvorak", @"DVORAK-QWERTYCMD", @"Russian"];
    after(4000, ^{ run(0); });
}
