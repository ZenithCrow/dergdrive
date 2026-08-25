const std = @import("std");

const dergdrive = @import("dergdrive");
const crypt = dergdrive.crypt;
pub const content_size = crypt.auth_token_len;

const Chunk = @import("Chunk.zig");

const AuthTokenChunk = @This();

pub const header_title = "auth";
back_chunk: Chunk,
auth_token: [crypt.auth_token_len]u8,

pub fn fromChunk(chunk: Chunk) AuthTokenChunk {
    return .{
        .back_chunk = chunk,
        .auth_token = chunk.data[0..crypt.auth_token_len].*,
    };
}

pub fn write(self: AuthTokenChunk) void {
    std.mem.copyForwards(u8, self.back_chunk.data[0..crypt.auth_token_len], &self.auth_token);
}
