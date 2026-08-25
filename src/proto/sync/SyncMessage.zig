const std = @import("std");

const Chunk = @import("Chunk.zig");
const header = @import("header.zig");
const RequestChunk = @import("RequestChunk.zig");

const SyncMessage = @This();

const log = std.log.scoped(.@"proto/sync/SyncMessage");

pub const header_title = "dsnc";

// the reserved buffer for this sync message, including header
msg_buf: []u8,

pub fn iterFromBuf(buffer: []u8) Chunk.ReadError!Chunk.Iterator {
    const chunk = try Chunk.readChunk(buffer);
    return .{ .buffer = chunk.data };
}

pub fn dataBuf(self: SyncMessage) []u8 {
    return self.msg_buf[header.header_size..];
}

pub fn iter(self: SyncMessage) Chunk.Iterator {
    return .{ .buffer = self.dataBuf() };
}

/// compute the total size of data in the message excluding the size header
pub fn dataSize(self: SyncMessage) Chunk.ReadError!header.DataLenT {
    var chunk_iter = try iterFromBuf(self.msg_buf);
    var total_size: header.DataLenT = 0;

    while (chunk_iter.next() catch return total_size) |chunk| {
        total_size += chunk.getWrittenSize();
    }

    return total_size;
}

/// compute the total size of the message including header and data
pub inline fn getMsgSize(self: SyncMessage) Chunk.ReadError!header.DataLenT {
    return header.header_size + try self.dataSize();
}

/// read the size of the data from the message header
pub inline fn readDataSize(self: SyncMessage) header.DataLenT {
    return std.mem.readInt(header.DataLenT, self.msg_buf[header.header_title_size..header.header_size], .little);
}

inline fn writeSize(self: SyncMessage, size: header.DataLenT) void {
    std.mem.writeInt(header.DataLenT, self.msg_buf[header.header_title_size..header.header_size], size, .little);
}

pub inline fn updateSizeHeader(self: SyncMessage) Chunk.ReadError!void {
    self.writeSize(try self.dataSize());
}

/// makes sure the iterator sees the whole message buffer when enumerating its length
pub inline fn containMsgInSizeHeader(self: SyncMessage) void {
    self.writeSize(@as(header.DataLenT, @truncate(self.msg_buf.len)) - header.header_size);
}

/// set the message chunk header title and compute the total size of the message including header and data
pub fn updateHeader(self: SyncMessage) Chunk.ReadError!void {
    std.mem.copyForwards(u8, self.msg_buf[0..header.header_title_size], header_title);
    try self.updateSizeHeader();
}

/// initializes the message and creates a request chunk, returning rest of the msg buffer
pub fn initRequest(self: SyncMessage, req_type: RequestChunk.RequestType, id: RequestChunk.IdT) Chunk.CreateError![]u8 {
    const data_buf = self.dataBuf();

    var rq_chunk = try Chunk.createChunk(RequestChunk, data_buf);
    rq_chunk.id = id;
    rq_chunk.request_type = req_type;
    rq_chunk.resp_code = .resp_no_error;
    rq_chunk.write();

    return data_buf[header.header_size + RequestChunk.content_size ..];
}
