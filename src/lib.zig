const std = @import("std");
const sdl3 = @import("sdl3");
const vk = @import("vulkan/context.zig");
const build_options = @import("build_options");

const c = @cImport({
    @cInclude("volk.h");
});

const GraphicsContext = enum {
    sdl,
    vulkan,
};

const Renderer = union(GraphicsContext) {
    sdl: sdl3.render.Renderer,
    vulkan: vk.VulkanCtx,
};

pub const AppState = struct {
    window: sdl3.video.Window,
    width: usize,
    height: usize,
    initFlags: sdl3.InitFlags,
    keyState: []const bool,
    paused: bool,
    quit: bool,
    allocator: std.mem.Allocator,
    relMouseMode: bool = true,

    renderer: Renderer,

    const Self = @This();

    pub fn init(allocator: std.mem.Allocator, initFlags: sdl3.InitFlags, width: usize, height: usize) !Self {
        try sdl3.init(initFlags);
        const window = try sdl3.video.Window.init("3D Renderer", width, height, .{
            .always_on_top = true,
            .mouse_focus = true,
            .input_focus = true,
            // .resizable = true,
            .vulkan = build_options.use_vulkan,
        });

        var renderer: Renderer = undefined;
        if (build_options.use_vulkan) {
            renderer = Renderer{ .vulkan = try vk.VulkanCtx.init(allocator, window, c.VK_API_VERSION_1_4) };
        } else {
            renderer = Renderer{ .sdl = try sdl3.render.Renderer.init(window, null) };
        }

        var state = AppState{
            .window = window,
            .width = width,
            .height = height,
            .initFlags = initFlags,
            .keyState = sdl3.keyboard.getState(),
            .paused = false,
            .quit = false,
            .allocator = allocator,
            .renderer = renderer,
        };

        state.window.raise() catch unreachable;
        try state.window.setPosition(.{ .absolute = 0 }, .{ .absolute = 0 });
        try sdl3.mouse.setWindowRelativeMode(state.window, true);

        return state;
    }

    pub fn deinit(self: *Self) void {
        switch (self.renderer) {
            .sdl => |*renderer| {
                renderer.deinit();
            },
            .vulkan => |*ctx| {
                ctx.deinit();
            },
        }

        self.window.deinit();
        sdl3.quit(self.initFlags);
        sdl3.shutdown();
    }

    pub fn resize(self: *Self, height: i32, width: i32) void {
        self.height = @intCast(height);
        self.width = @intCast(width);
    }

    pub inline fn getAspectRatio(self: *const Self) f32 {
        return @as(f32, @floatFromInt(self.height)) / @as(f32, @floatFromInt(self.width));
    }
};
