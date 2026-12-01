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
fn wasmImportResourceDropUdpSocket(resource : Int32) = "wasi:sockets/udp@0.2.9" "[resource-drop]udp-socket"

///|
fn wasmImportResourceDropIncomingDatagramStream(resource : Int32) = "wasi:sockets/udp@0.2.9" "[resource-drop]incoming-datagram-stream"

///|
fn wasmImportResourceDropOutgoingDatagramStream(resource : Int32) = "wasi:sockets/udp@0.2.9" "[resource-drop]outgoing-datagram-stream"

///|
#doc(hidden)
fn wasmImportMethodUdpSocketStartBind(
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
) = "wasi:sockets/udp@0.2.9" "[method]udp-socket.start-bind"

///|
#doc(hidden)
fn wasmImportMethodUdpSocketFinishBind(p0 : Int32, p1 : Int32) = "wasi:sockets/udp@0.2.9" "[method]udp-socket.finish-bind"

///|
#doc(hidden)
fn wasmImportMethodUdpSocketStream(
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
) = "wasi:sockets/udp@0.2.9" "[method]udp-socket.stream"

///|
#doc(hidden)
fn wasmImportMethodUdpSocketLocalAddress(p0 : Int32, p1 : Int32) = "wasi:sockets/udp@0.2.9" "[method]udp-socket.local-address"

///|
#doc(hidden)
fn wasmImportMethodUdpSocketRemoteAddress(p0 : Int32, p1 : Int32) = "wasi:sockets/udp@0.2.9" "[method]udp-socket.remote-address"

///|
#doc(hidden)
fn wasmImportMethodUdpSocketAddressFamily(p0 : Int32) -> Int32 = "wasi:sockets/udp@0.2.9" "[method]udp-socket.address-family"

///|
#doc(hidden)
fn wasmImportMethodUdpSocketUnicastHopLimit(p0 : Int32, p1 : Int32) = "wasi:sockets/udp@0.2.9" "[method]udp-socket.unicast-hop-limit"

///|
#doc(hidden)
fn wasmImportMethodUdpSocketSetUnicastHopLimit(
  p0 : Int32,
  p1 : Int32,
  p2 : Int32,
) = "wasi:sockets/udp@0.2.9" "[method]udp-socket.set-unicast-hop-limit"

///|
#doc(hidden)
fn wasmImportMethodUdpSocketReceiveBufferSize(p0 : Int32, p1 : Int32) = "wasi:sockets/udp@0.2.9" "[method]udp-socket.receive-buffer-size"

///|
#doc(hidden)
fn wasmImportMethodUdpSocketSetReceiveBufferSize(
  p0 : Int32,
  p1 : Int64,
  p2 : Int32,
) = "wasi:sockets/udp@0.2.9" "[method]udp-socket.set-receive-buffer-size"

///|
#doc(hidden)
fn wasmImportMethodUdpSocketSendBufferSize(p0 : Int32, p1 : Int32) = "wasi:sockets/udp@0.2.9" "[method]udp-socket.send-buffer-size"

///|
#doc(hidden)
fn wasmImportMethodUdpSocketSetSendBufferSize(
  p0 : Int32,
  p1 : Int64,
  p2 : Int32,
) = "wasi:sockets/udp@0.2.9" "[method]udp-socket.set-send-buffer-size"

///|
#doc(hidden)
fn wasmImportMethodUdpSocketSubscribe(p0 : Int32) -> Int32 = "wasi:sockets/udp@0.2.9" "[method]udp-socket.subscribe"

///|
#doc(hidden)
fn wasmImportMethodIncomingDatagramStreamReceive(
  p0 : Int32,
  p1 : Int64,
  p2 : Int32,
) = "wasi:sockets/udp@0.2.9" "[method]incoming-datagram-stream.receive"

///|
#doc(hidden)
fn wasmImportMethodIncomingDatagramStreamSubscribe(p0 : Int32) -> Int32 = "wasi:sockets/udp@0.2.9" "[method]incoming-datagram-stream.subscribe"

///|
#doc(hidden)
fn wasmImportMethodOutgoingDatagramStreamCheckSend(p0 : Int32, p1 : Int32) = "wasi:sockets/udp@0.2.9" "[method]outgoing-datagram-stream.check-send"

///|
#doc(hidden)
fn wasmImportMethodOutgoingDatagramStreamSend(
  p0 : Int32,
  p1 : Int32,
  p2 : Int32,
  p3 : Int32,
) = "wasi:sockets/udp@0.2.9" "[method]outgoing-datagram-stream.send"

///|
#doc(hidden)
fn wasmImportMethodOutgoingDatagramStreamSubscribe(p0 : Int32) -> Int32 = "wasi:sockets/udp@0.2.9" "[method]outgoing-datagram-stream.subscribe"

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
extern "wasm" fn wasm_store8(offset : Int32, value : Int32) =
  #|(func (param i32) (param i32) local.get 0 local.get 1 i32.store8)

///|
extern "wasm" fn wasm_store16(offset : Int32, value : Int32) =
  #|(func (param i32) (param i32) local.get 0 local.get 1 i32.store16)

///|
extern "wasm" fn wasm_store32(offset : Int32, value : Int32) =
  #|(func (param i32) (param i32) local.get 0 local.get 1 i32.store)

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

///|
fn mbt_ffi_store8(offset : Int32, value : Int32) -> Unit {
  wasm_store8(offset, value)
}

///|
fn mbt_ffi_store16(offset : Int32, value : Int32) -> Unit {
  wasm_store16(offset, value)
}

///|
fn mbt_ffi_store32(offset : Int32, value : Int32) -> Unit {
  wasm_store32(offset, value)
}

///|
fn mbt_ffi_ptr2bytes(ptr : Int32, len : Int32) -> FixedArray[Byte] {
  let arr : FixedArray[Byte] = FixedArray::make(len, b'\x00')
  for i in 0..<len {
    arr[i] = wasm_load8_u(ptr + i).to_byte()
  }
  arr
}

///|
fn mbt_ffi_bytes2ptr(bytes : FixedArray[Byte]) -> Int32 {
  let len = bytes.length()
  let ptr = wasm_malloc(len)
  for i in 0..<len {
    wasm_store8(ptr + i, bytes[i].to_int())
  }
  ptr
}
