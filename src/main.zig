const sdl3 = @import("sdl3");
const std = @import("std");

const ScreenWidth = 1383;
const ScreenHeight = 1377;

const AppState = struct {
	window: sdl3.video.Window,
	renderer: sdl3.render.Renderer,
	width: usize,
	height: usize,
	initFlags: sdl3.InitFlags,

	const Self = @This();

	pub fn init(initFlags: sdl3.InitFlags, width: usize, height: usize) !Self {
		try sdl3.init(initFlags);
		const window = try sdl3.video.Window.init("Procedural generation", width, height, .{
			.always_on_top = true,
			.mouse_focus = true,
			.input_focus = true,
			.resizable = true,
		});
	window.raise() catch unreachable;
	try window.setPosition(.{ .absolute = 0 }, .{ .absolute = 0 });

	const renderer = try sdl3.render.Renderer.init(window, null);

	const state = AppState{
		.window = window,
		.renderer = renderer,
		.width = width,
		.height = height,
		.initFlags = initFlags,
	};

return state;
}

pub fn deinit(self: *Self) void {
	defer sdl3.shutdown();
	defer sdl3.quit(self.initFlags);
}
};

pub fn main() !void {
	var state = try AppState.init(.{ .video = true }, ScreenWidth, ScreenHeight);
	defer state.deinit();

	const gridSide = 10;

	var zoom: f32 = 1.0;

	var quit = false;
	while (!quit) {
		while (sdl3.events.poll()) |event| {
			switch (event) {
				.quit => quit = true,
				.terminating => quit = true,
				.key_down => {
					switch (event.key_down.key.?) {
						.q => {
							quit = true;
						},
				else => {},
				}
		},
	.window_resized => {
		state.height = @intCast(event.window_resized.height);
		state.width = @intCast(event.window_resized.width);
		std.debug.print("{} {} \n", .{ state.height, state.width });
	},
.mouse_wheel => {
	if (event.mouse_wheel.scroll_y > 0) {
		zoom += 0.1;
	} else if (event.mouse_wheel.scroll_y < 0) {
		zoom -= 0.1;
	}

// Safety clamp
zoom = std.math.clamp(zoom, 0.5, 5.0);
},
else => {},
}
}

try state.renderer.setDrawColor(.{ .r = 0, .g = 0, .b = 0, .a = 255 });
try state.renderer.clear();
try state.renderer.setDrawColor(.{ .r = 100, .g = 0, .b = 0, .a = 255 });
for (0..@divTrunc(state.width, gridSide)) |x| {
	for (0..@divTrunc(state.height, gridSide)) |y| {
		const rect = sdl3.rect.FRect{
			.x = @floatFromInt(x * gridSide),
			.y = @floatFromInt(y * gridSide),
			.w = gridSide - 1,
			.h = gridSide - 1,
		};
	try state.renderer.renderFillRect(rect);
}
}

try state.renderer.present();
}
}
