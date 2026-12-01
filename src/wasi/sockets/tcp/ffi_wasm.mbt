// Copyright 2025 International Digital Economy Academy
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

// FFI implementation for wasm (linear memory) target

///|
fn wasmImportResourceDropTcpSocket(resource : Int32) = "wasi:sockets/tcp@0.2.9" "[resource-drop]tcp-socket"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketStartBind(
  p0 : Int32,
  p1 : Int32,
  p2 : Int32,
  p3 : Int32,
  p4 : Int32,
  p5 : Int32,
  p6 : Int32,
  p7 : Int32,
  p8 : Int32,
  p9 : Int32,
  p10 : Int32,
  p11 : Int32,
  p12 : Int32,
  p13 : Int32,
  p14 : Int32,
) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.start-bind"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketFinishBind(p0 : Int32, p1 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.finish-bind"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketStartConnect(
  p0 : Int32,
  p1 : Int32,
  p2 : Int32,
  p3 : Int32,
  p4 : Int32,
  p5 : Int32,
  p6 : Int32,
  p7 : Int32,
  p8 : Int32,
  p9 : Int32,
  p10 : Int32,
  p11 : Int32,
  p12 : Int32,
  p13 : Int32,
  p14 : Int32,
) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.start-connect"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketFinishConnect(p0 : Int32, p1 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.finish-connect"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketStartListen(p0 : Int32, p1 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.start-listen"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketFinishListen(p0 : Int32, p1 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.finish-listen"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketAccept(p0 : Int32, p1 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.accept"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketLocalAddress(p0 : Int32, p1 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.local-address"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketRemoteAddress(p0 : Int32, p1 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.remote-address"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketIsListening(p0 : Int32) -> Int32 = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.is-listening"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketAddressFamily(p0 : Int32) -> Int32 = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.address-family"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketSetListenBacklogSize(
  p0 : Int32,
  p1 : Int64,
  p2 : Int32,
) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.set-listen-backlog-size"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketKeepAliveEnabled(p0 : Int32, p1 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.keep-alive-enabled"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketSetKeepAliveEnabled(
  p0 : Int32,
  p1 : Int32,
  p2 : Int32,
) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.set-keep-alive-enabled"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketKeepAliveIdleTime(p0 : Int32, p1 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.keep-alive-idle-time"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketSetKeepAliveIdleTime(
  p0 : Int32,
  p1 : Int64,
  p2 : Int32,
) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.set-keep-alive-idle-time"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketKeepAliveInterval(p0 : Int32, p1 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.keep-alive-interval"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketSetKeepAliveInterval(
  p0 : Int32,
  p1 : Int64,
  p2 : Int32,
) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.set-keep-alive-interval"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketKeepAliveCount(p0 : Int32, p1 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.keep-alive-count"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketSetKeepAliveCount(
  p0 : Int32,
  p1 : Int32,
  p2 : Int32,
) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.set-keep-alive-count"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketHopLimit(p0 : Int32, p1 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.hop-limit"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketSetHopLimit(p0 : Int32, p1 : Int32, p2 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.set-hop-limit"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketReceiveBufferSize(p0 : Int32, p1 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.receive-buffer-size"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketSetReceiveBufferSize(
  p0 : Int32,
  p1 : Int64,
  p2 : Int32,
) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.set-receive-buffer-size"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketSendBufferSize(p0 : Int32, p1 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.send-buffer-size"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketSetSendBufferSize(
  p0 : Int32,
  p1 : Int64,
  p2 : Int32,
) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.set-send-buffer-size"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketSubscribe(p0 : Int32) -> Int32 = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.subscribe"

///|
#doc(hidden)
fn wasmImportMethodTcpSocketShutdown(p0 : Int32, p1 : Int32, p2 : Int32) = "wasi:sockets/tcp@0.2.9" "[method]tcp-socket.shutdown"

// Wasm-target FFI helpers

///|
extern "wasm" fn wasm_malloc(size : Int32) -> Int32 =
  #|(func (param i32) (result i32) local.get 0 call $moonbit.malloc)

///|
extern "wasm" fn wasm_decref(ptr : Int32) =
  #|(func (param i32) local.get 0 call $moonbit.decref)

///|
extern "wasm" fn wasm_load8_u(offset : Int32) -> Int32 =
  #|(func (param i32) (result i32) local.get 0 i32.load8_u)

///|
extern "wasm" fn wasm_load16_u(offset : Int32) -> Int32 =
  #|(func (param i32) (result i32) local.get 0 i32.load16_u)

///|
extern "wasm" fn wasm_load32(offset : Int32) -> Int32 =
  #|(func (param i32) (result i32) local.get 0 i32.load)

///|
extern "wasm" fn wasm_load64(offset : Int32) -> Int64 =
  #|(func (param i32) (result i64) local.get 0 i64.load)

///|
fn mbt_ffi_malloc(size : Int32) -> Int32 {
  wasm_malloc(size)
}

///|
fn mbt_ffi_free(ptr : Int32) -> Unit {
  wasm_decref(ptr)
}

///|
fn mbt_ffi_load8_u(offset : Int32) -> Int32 {
  wasm_load8_u(offset)
}

///|
fn mbt_ffi_load16_u(offset : Int32) -> Int32 {
  wasm_load16_u(offset)
}

///|
fn mbt_ffi_load32(offset : Int32) -> Int32 {
  wasm_load32(offset)
}

///|
fn mbt_ffi_load64(offset : Int32) -> Int64 {
  wasm_load64(offset)
}
