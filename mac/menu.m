// Vein's own items in the menu bar. The toolkit builds the bar and offers no way to add to it.
#import <AppKit/AppKit.h>
#include <fcntl.h>
#include <stdbool.h>
#include <stdint.h>
#include <unistd.h>

// A picked item goes down a pipe: its reading end wakes the event loop, which may be asleep.
static int g_pipe[2] = { -1, -1 };

@interface VeinMenu : NSObject
@end

@implementation VeinMenu
- (void)settings:(id)sender {
    uint8_t pick = 1;
    (void)!write(g_pipe[1], &pick, 1);
}
@end

static VeinMenu *g_target = nil;
static NSMenuItem *g_settings = nil;

// Adds the items once there is a menu bar. Returns the descriptor to wait on, or -1 before that.
int32_t vein_menu_install(void) {
    if (g_settings) return g_pipe[0];
    NSMenu *app = [NSApp mainMenu].itemArray.firstObject.submenu;
    if (!app) return -1;
    if (g_pipe[0] < 0) {
        if (pipe(g_pipe) != 0) return -1;
        for (int i = 0; i < 2; i++) {
            fcntl(g_pipe[i], F_SETFL, O_NONBLOCK);
            fcntl(g_pipe[i], F_SETFD, FD_CLOEXEC);
        }
    }
    g_target = [[VeinMenu alloc] init];
    g_settings = [[NSMenuItem alloc] initWithTitle:@"Settings…" action:@selector(settings:) keyEquivalent:@","];
    g_settings.target = g_target;
    [app insertItem:g_settings atIndex:0];
    [app insertItem:[NSMenuItem separatorItem] atIndex:1];
    return g_pipe[0];
}

// Whether Settings was picked since the last call.
bool vein_menu_take(void) {
    uint8_t picks[16];
    bool any = false;
    while (g_pipe[0] >= 0 && read(g_pipe[0], picks, sizeof picks) > 0) any = true;
    return any;
}

// Picks Settings the way AppKit does, for tests. False when the item isn't there or can't be picked.
bool vein_menu_pick(void) {
    NSMenu *app = g_settings.menu;
    [app update];
    if (!app || !g_settings.isEnabled) return false;
    [app performActionForItemAtIndex:[app indexOfItem:g_settings]];
    return true;
}
