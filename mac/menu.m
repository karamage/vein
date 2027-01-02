// Vein's own items in the menu bar and native folder picker. The toolkit builds the bar and offers no way to add to it.
#import <AppKit/AppKit.h>
#include <fcntl.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>
#include <unistd.h>

// Events go down a pipe: its reading end wakes the event loop, which may be asleep.
static int g_pipe[2] = { -1, -1 };
static bool g_settings_picked = false;
static bool g_folder_closed = false;
static NSString *g_picked_folder = nil;
static NSOpenPanel *g_panel = nil;

static bool ensure_pipe(void) {
    if (g_pipe[0] >= 0) return true;
    if (pipe(g_pipe) != 0) return false;
    for (int i = 0; i < 2; i++) {
        fcntl(g_pipe[i], F_SETFL, O_NONBLOCK);
        fcntl(g_pipe[i], F_SETFD, FD_CLOEXEC);
    }
    return true;
}

static void drain_pipe(void) {
    uint8_t picks[16];
    ssize_t n;
    while (g_pipe[0] >= 0 && (n = read(g_pipe[0], picks, sizeof picks)) > 0) {
        for (ssize_t i = 0; i < n; i++) {
            if (picks[i] == 1) g_settings_picked = true;
            if (picks[i] == 3) g_folder_closed = true;
        }
    }
}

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
    if (!ensure_pipe()) return -1;
    g_target = [[VeinMenu alloc] init];
    g_settings = [[NSMenuItem alloc] initWithTitle:@"Settings…" action:@selector(settings:) keyEquivalent:@","];
    g_settings.target = g_target;
    [app insertItem:g_settings atIndex:0];
    [app insertItem:[NSMenuItem separatorItem] atIndex:1];
    return g_pipe[0];
}

// Whether Settings was picked since the last call.
bool vein_menu_take(void) {
    drain_pipe();
    bool any = g_settings_picked;
    g_settings_picked = false;
    return any;
}

// Opens a native non-blocking folder picker; the chosen path is collected via vein_menu_take_folder.
void vein_menu_choose_folder(void) {
    if (!ensure_pipe()) return;
    if (g_panel) {
        [g_panel makeKeyAndOrderFront:nil];
        return;
    }
    NSWindow *win = [NSApp keyWindow] ?: [NSApp mainWindow];
    __weak NSWindow *weak_win = win;
    __weak NSResponder *weak_prev = win ? win.firstResponder : nil;
    NSOpenPanel *panel = [NSOpenPanel openPanel];
    panel.canChooseDirectories = YES;
    panel.canChooseFiles = NO;
    panel.allowsMultipleSelection = NO;
    panel.canCreateDirectories = YES;
    panel.prompt = @"Open";
    panel.message = @"Open a project";
    g_panel = panel;
    void (^done)(NSModalResponse) = ^(NSModalResponse res) {
        g_panel = nil;
        bool picked = (res == NSModalResponseOK && panel.URL != nil);
        NSString *chosen = picked ? [panel.URL.path copy] : nil;
        // Wait until AppKit finishes dismissing the sheet before waking the loop
        // to close/replace the window or restore focus on cancel.
        dispatch_async(dispatch_get_main_queue(), ^{
            if (picked) {
                g_picked_folder = chosen;
                uint8_t msg = 2;
                (void)!write(g_pipe[1], &msg, 1);
            } else {
                uint8_t msg = 3;
                (void)!write(g_pipe[1], &msg, 1);
                NSWindow *w = weak_win ?: [NSApp mainWindow];
                if (!w) return;
                [w makeKeyAndOrderFront:nil];
                NSResponder *prev = weak_prev;
                NSResponder *target = (prev && prev != w) ? prev : w.contentView;
                if (target) [w makeFirstResponder:target];
            }
        });
    };
    if (win) {
        [panel beginSheetModalForWindow:win completionHandler:done];
    } else {
        [panel beginWithCompletionHandler:done];
    }
}

// Writes the picked folder's UTF-8 path into `out`. Returns byte length, 0 if none,
// -1 if too large, or -2 when the panel was closed without choosing a folder.
int64_t vein_menu_take_folder(uint8_t *out, size_t cap) {
    drain_pipe();
    if (g_picked_folder) {
        g_folder_closed = false;
        NSString *picked = g_picked_folder;
        g_picked_folder = nil;
        NSData *utf8 = [picked dataUsingEncoding:NSUTF8StringEncoding];
        if (!utf8 || utf8.length == 0) return 0;
        if (!out || utf8.length > cap) return -1;
        memcpy(out, utf8.bytes, utf8.length);
        return (int64_t)utf8.length;
    }
    if (g_folder_closed) {
        g_folder_closed = false;
        return -2;
    }
    return 0;
}

// Picks Settings the way AppKit does, for tests. False when the item isn't there or can't be picked.
bool vein_menu_pick(void) {
    NSMenu *app = g_settings.menu;
    [app update];
    if (!app || !g_settings.isEnabled) return false;
    [app performActionForItemAtIndex:[app indexOfItem:g_settings]];
    return true;
}
