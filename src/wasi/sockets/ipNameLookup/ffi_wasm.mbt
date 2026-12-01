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
fn wasmImportResourceDropResolveAddressStream(resource : Int32) = "wasi:sockets/ip-name-lookup@0.2.9" "[resource-drop]resolve-address-stream"

///|
#doc(hidden)
fn wasmImportMethodResolveAddressStreamResolveNextAddress(
  p0 : Int32,
  p1 : Int32,
) = "wasi:sockets/ip-name-lookup@0.2.9" "[method]resolve-address-stream.resolve-next-address"

///|
#doc(hidden)
fn wasmImportMethodResolveAddressStreamSubscribe(p0 : Int32) -> Int32 = "wasi:sockets/ip-name-lookup@0.2.9" "[method]resolve-address-stream.subscribe"

///|
#doc(hidden)
fn wasmImportResolveAddresses(p0 : Int32, p1 : Int32, p2 : Int32, p3 : Int32) = "wasi:sockets/ip-name-lookup@0.2.9" "resolve-addresses"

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
fn mbt_ffi_load16_u(offset : Int32) -> Int32 {
  wasm_load16_u(offset)
}

///|
fn mbt_ffi_load32(offset : Int32) -> Int32 {
  wasm_load32(offset)
}

///|
fn mbt_ffi_str2ptr(str : String) -> Int32 {
  let bytes = @utf8.encode(str)
  let len = bytes.length()
  let ptr = wasm_malloc(len)
  for i in 0..<len {
    wasm_store8(ptr + i, bytes[i].to_int())
  }
  ptr
}
