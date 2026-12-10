// Selects layouts and sends key events to the key window, with and without Command.
#import <Cocoa/Cocoa.h>
#import <Carbon/Carbon.h>
static void sendKey(BOOL down, unsigned short code, NSEventModifierFlags f) {
    NSWindow *w = NSApp.keyWindow ?: NSApp.windows.firstObject;
    [NSApp sendEvent:[NSEvent keyEventWithType:down ? NSEventTypeKeyDown : NSEventTypeKeyUp location:NSZeroPoint modifierFlags:f
        timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:w.windowNumber context:nil characters:@"x" charactersIgnoringModifiers:@"x" isARepeat:NO keyCode:code]];
}
void nucleus_tao_post_quit_requested(void) {}
void inject_start(void) {
    NSArray *ids = @[@"US", @"French", @"German", @"Dvorak", @"DVORAK-QWERTYCMD", @"Russian"];
    unsigned short codes[] = {12, 0, 8, 9}; // positions Q A C V
    dispatch_time_t t = dispatch_time(DISPATCH_TIME_NOW, 4 * NSEC_PER_SEC);
    __block int step = 0;
    for (NSString *i in ids) for (int cmd = 0; cmd < 2; cmd++) for (int k = 0; k < 4; k++) {
        unsigned short code = codes[k];
        dispatch_after(dispatch_time(t, (step++) * 300 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
            NSString *full = [@"com.apple.keylayout." stringByAppendingString:i];
            if (!cmd && !k) {
                NSArray *l = CFBridgingRelease(TISCreateInputSourceList((__bridge CFDictionaryRef)@{(__bridge id)kTISPropertyInputSourceID: full}, true));
                OSStatus e = -1, s = -1;
                if (l.count) { e = TISEnableInputSource((__bridge TISInputSourceRef)l[0]); s = TISSelectInputSource((__bridge TISInputSourceRef)l[0]); }
                printf("SELECT %s found=%lu enable=%d select=%d\n", i.UTF8String, (unsigned long)l.count, (int)e, (int)s);
            }
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 150 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
                TISInputSourceRef cur = TISCopyCurrentKeyboardLayoutInputSource();
                printf("KEY %s cmd=%d position=%c\n", [(__bridge NSString *)TISGetInputSourceProperty(cur, kTISPropertyInputSourceID) UTF8String], cmd, "QACV"[k]);
                fflush(stdout);
                sendKey(YES, code, cmd ? NSEventModifierFlagCommand : 0);
                sendKey(NO, code, cmd ? NSEventModifierFlagCommand : 0);
            });
        });
    }
    dispatch_after(dispatch_time(t, (step + 4) * 300 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ fflush(stdout); _exit(0); });
}
