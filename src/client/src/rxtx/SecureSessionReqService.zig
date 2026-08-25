const std = @import("std");

const dergdrive = @import("dergdrive");
const crypt = dergdrive.crypt;
const MsgChunkSnake = dergdrive.proto.sync.MsgChunkSnake;
const sync = dergdrive.proto.sync;

const PrioReqService = @import("PrioReqService.zig");

const SecureSessionReqService = @This();

const log = std.log.scoped(.@"client/rxtx/SecureSessionReqService");

prio_req_service: PrioReqService,
session_key: [dergdrive.crypt.AesAlgo.key_length]u8,

pub fn sendAuthToken(self: *SecureSessionReqService, auth_token: [crypt.auth_token_len]u8, io: std.Io) std.Io.Cancelable!void {
    log.debug("sendAuthToken waiting for empty buffer", .{});
    var chunk_buf: [sync.header.header_size + sync.AuthTokenChunk.content_size]u8 = undefined;
    var chunk = sync.Chunk.createChunk(sync.AuthTokenChunk, &chunk_buf) catch unreachable;
    chunk.auth_token = auth_token;
    chunk.write();

    var msg_snake: MsgChunkSnake = .fromBuf(try self.prio_req_service.req_sender.prio_request.waitForEmptyBuf(io));
    const msg = msg_snake.encryptedPayload(&chunk_buf, self.session_key, io).finalize() catch unreachable;

    self.prio_req_service.req_sender.prio_request.sendMsg(msg, io) catch |err| switch (err) {
        std.Io.Cancelable.Canceled => |e| return e,
        else => unreachable,
    };
}
