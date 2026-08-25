const std = @import("std");
pub const AesAlgo = std.crypto.aead.aes_gcm.Aes256Gcm;
pub const SignAlgo = std.crypto.sign.Ed25519;
pub const KeyxchAlgo = std.crypto.dh.X25519;

pub const salt_lenght = 8;
pub const key_length = 32;
pub const nonce_auth_len = AesAlgo.nonce_length + AesAlgo.tag_length;

pub const key_path: []const u8 = "scrtkey";

pub const NameHashAlgo = struct {
    // truncating
    pub const digest_length = 8;
    pub const Algo = std.crypto.hash.blake2.Blake2b128;
};

pub const auth_token_len = 16;
