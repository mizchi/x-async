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
fn wasmImportResourceDropInputStream(resource : Int32) = "wasi:io/streams@0.2.9" "[resource-drop]input-stream"

///|
fn wasmImportResourceDropOutputStream(resource : Int32) = "wasi:io/streams@0.2.9" "[resource-drop]output-stream"

///|
#doc(hidden)
fn wasmImportMethodInputStreamRead(p0 : Int32, p1 : Int64, p2 : Int32) = "wasi:io/streams@0.2.9" "[method]input-stream.read"

///|
#doc(hidden)
fn wasmImportMethodInputStreamBlockingRead(p0 : Int32, p1 : Int64, p2 : Int32) = "wasi:io/streams@0.2.9" "[method]input-stream.blocking-read"

///|
#doc(hidden)
fn wasmImportMethodInputStreamSkip(p0 : Int32, p1 : Int64, p2 : Int32) = "wasi:io/streams@0.2.9" "[method]input-stream.skip"

///|
#doc(hidden)
fn wasmImportMethodInputStreamBlockingSkip(p0 : Int32, p1 : Int64, p2 : Int32) = "wasi:io/streams@0.2.9" "[method]input-stream.blocking-skip"

///|
#doc(hidden)
fn wasmImportMethodInputStreamSubscribe(p0 : Int32) -> Int32 = "wasi:io/streams@0.2.9" "[method]input-stream.subscribe"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamCheckWrite(p0 : Int32, p1 : Int32) = "wasi:io/streams@0.2.9" "[method]output-stream.check-write"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamWrite(
  p0 : Int32,
  p1 : Int32,
  p2 : Int32,
  p3 : Int32,
) = "wasi:io/streams@0.2.9" "[method]output-stream.write"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamBlockingWriteAndFlush(
  p0 : Int32,
  p1 : Int32,
  p2 : Int32,
  p3 : Int32,
) = "wasi:io/streams@0.2.9" "[method]output-stream.blocking-write-and-flush"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamFlush(p0 : Int32, p1 : Int32) = "wasi:io/streams@0.2.9" "[method]output-stream.flush"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamBlockingFlush(p0 : Int32, p1 : Int32) = "wasi:io/streams@0.2.9" "[method]output-stream.blocking-flush"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamSubscribe(p0 : Int32) -> Int32 = "wasi:io/streams@0.2.9" "[method]output-stream.subscribe"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamWriteZeroes(p0 : Int32, p1 : Int64, p2 : Int32) = "wasi:io/streams@0.2.9" "[method]output-stream.write-zeroes"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamBlockingWriteZeroesAndFlush(
  p0 : Int32,
  p1 : Int64,
  p2 : Int32,
) = "wasi:io/streams@0.2.9" "[method]output-stream.blocking-write-zeroes-and-flush"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamSplice(
  p0 : Int32,
  p1 : Int32,
  p2 : Int64,
  p3 : Int32,
) = "wasi:io/streams@0.2.9" "[method]output-stream.splice"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamBlockingSplice(
  p0 : Int32,
  p1 : Int32,
  p2 : Int64,
  p3 : Int32,
) = "wasi:io/streams@0.2.9" "[method]output-stream.blocking-splice"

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
extern "wasm" fn wasm_load32(offset : Int32) -> Int32 =
  #|(func (param i32) (result i32) local.get 0 i32.load)

///|
extern "wasm" fn wasm_load64(offset : Int32) -> Int64 =
  #|(func (param i32) (result i64) local.get 0 i64.load)

///|
extern "wasm" fn wasm_store8(offset : Int32, value : Int32) =
  #|(func (param i32) (param i32) local.get 0 local.get 1 i32.store8)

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
fn mbt_ffi_load32(offset : Int32) -> Int32 {
  wasm_load32(offset)
}

///|
fn mbt_ffi_load64(offset : Int32) -> Int64 {
  wasm_load64(offset)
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
