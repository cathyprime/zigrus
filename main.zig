const std = @import("std");
const sdl = @cImport({
    @cInclude("SDL3/SDL.h");
});

pub fn main() !void {
    if (!sdl.SDL_Init(sdl.SDL_INIT_VIDEO)) {
        std.debug.print("SDL Error: {s}\n", .{ sdl.SDL_GetError() });
        return;
    }
    defer sdl.SDL_Quit();

    var window: ?*sdl.SDL_Window = null;
    var renderer: ?*sdl.SDL_Renderer = null;

    if (!sdl.SDL_CreateWindowAndRenderer("hello zig", 800, 600, sdl.SDL_WINDOW_RESIZABLE, &window, &renderer)) {
        std.debug.print("SDL Error: {s}\n", .{ sdl.SDL_GetError() });
        return;
    }

    defer sdl.SDL_DestroyRenderer(renderer.?);
    defer sdl.SDL_DestroyWindow(window.?);

    _ = sdl.SDL_SetRenderDrawColor(renderer.?, 255, 0, 0, 255);

    var running = true;
    var event: sdl.SDL_Event = undefined;

    while (running) {
        while (sdl.SDL_PollEvent(&event)) {
            if (event.type == sdl.SDL_EVENT_QUIT) {
                running = false;
            }
        }

        _ = sdl.SDL_RenderClear(renderer.?);
        _ = sdl.SDL_RenderPresent(renderer.?);
    }
}
