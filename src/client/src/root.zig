const dergdrive = @import("dergdrive");

pub const Conf = @import("Conf.zig");

pub const cli = struct {
    pub const command_exec = @import("cli/command_exec.zig");
    pub const ctx_service = @import("cli/ctx_service.zig");

    pub const commands = struct {
        pub const @"ls-include" = @import("cli/commands/ls-include.zig");
        pub const @"test-pipe" = @import("cli/commands/test-pipe.zig");
        pub const @"test-sync" = @import("cli/commands/test-sync.zig");
        pub const @"probe-host" = @import("cli/commands/probe-host.zig");
        pub const @"add-host" = @import("cli/commands/add-host.zig");
    };

    pub const options = struct {
        pub const @"include-rules" = @import("cli/options/include-rules.zig");
        pub const @"lenient-resolve" = @import("cli/options/lenient-resolve.zig");
        pub const vol = @import("cli/options/vol.zig");
        pub const server = @import("cli/options/server.zig");
    };
};

pub const track = struct {
    pub const IncludeTree = @import("track/IncludeTree.zig");
    pub const FileRecordMap = @import("track/FileRecordMap.zig");
    pub const Manifest = @import("track/Manifest.zig");
    pub const SyncOp = @import("track/SyncOp.zig");
    pub const unit_sync = @import("track/unit_sync.zig");
};

pub const rxtx = struct {
    pub const ChunkBuffer = @import("rxtx/ChunkBuffer.zig");
    pub const connection_service = @import("rxtx/connection_service.zig");
    pub const Cryptor = @import("rxtx/Cryptor.zig");
    pub const FileReader = @import("rxtx/FileReader.zig");
    pub const RawFileChunkBuffer = @import("rxtx/RawFileChunkBuffer.zig");
    pub const RequestChunkBuffer = @import("rxtx/RequestChunkBuffer.zig");
    pub const RequestReceiver = @import("rxtx/RequestReceiver.zig");
    pub const RequestSender = @import("rxtx/RequestSender.zig");
    pub const RequestStorage = @import("rxtx/RequestStorage.zig");
    pub const pipe_adapter = @import("rxtx/pipe_adapter.zig");
    pub const PrioReqService = @import("rxtx/PrioReqService.zig");
    pub const SecureSessionReqService = @import("rxtx/SecureSessionReqService.zig");
};

test {
    dergdrive.refAllDeclsRecursive(@This());
}
