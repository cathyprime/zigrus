const std = @import("std");

pub fn build(b: *std.Build) void
{
    const optimize = b.standardOptimizeOption(.{});
    const target = b.standardTargetOptions(.{});

    const sdl_path = "SDL/";
    const sdl_out = "out/";
    const sdl_step = build_sdl(b, sdl_path, sdl_out);

    const exe = b.addExecutable(.{
        .name = "main",
        .root_module = b.createModule(.{
            .root_source_file = b.path("main.zig"),
            .target = target,
            .optimize = optimize
        })
    });

    exe.step.dependOn(sdl_step);

    exe.addIncludePath(b.path(sdl_path ++ "include"));
    exe.addLibraryPath(b.path(sdl_out));
    exe.linkSystemLibrary("SDL3");
    exe.linkSystemLibrary("c");
    exe.linkSystemLibrary("pthread");
    exe.linkSystemLibrary("dl");
    exe.linkSystemLibrary("m");

    b.installArtifact(exe);
}

fn build_sdl(b: *std.Build, comptime sdl_path: []const u8, comptime sdl_out: []const u8) *std.Build.Step
{
    const lib_path = b.pathJoin(&.{ sdl_out, "libSDL3.so" });

    const configure = b.addSystemCommand(&.{
        "cmake", "-S", sdl_path, "-B", sdl_out,
        "-DCMAKE_BUILD_TYPE=Release",
    });

    const cmake = b.addSystemCommand(&.{
        "cmake", "--build", sdl_out, "--parallel",
    });
    cmake.setEnvironmentVariable("CC", "zig cc");
    cmake.setEnvironmentVariable("CXX", "zig c++");
    cmake.step.dependOn(&configure.step);

    const output = b.addCheckFile(b.path(lib_path), .{});
    output.step.dependOn(&cmake.step);

    return &output.step;
}
