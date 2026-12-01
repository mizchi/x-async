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
fn wasmImportResourceDropPollable(resource : Int32) = "wasi:io/poll@0.2.9" "[resource-drop]pollable"

///|
#doc(hidden)
fn wasmImportMethodPollableReady(p0 : Int32) -> Int32 = "wasi:io/poll@0.2.9" "[method]pollable.ready"

///|
#doc(hidden)
fn wasmImportMethodPollableBlock(p0 : Int32) = "wasi:io/poll@0.2.9" "[method]pollable.block"

///|
#doc(hidden)
fn wasmImportPoll(p0 : Int32, p1 : Int32, p2 : Int32) = "wasi:io/poll@0.2.9" "poll"

// Wasm-target FFI helpers

///|
extern "wasm" fn wasm_malloc(size : Int32) -> Int32 =
  #|(func (param i32) (result i32) local.get 0 call $moonbit.malloc)

///|
extern "wasm" fn wasm_decref(ptr : Int32) =
  #|(func (param i32) local.get 0 call $moonbit.decref)

///|
extern "wasm" fn wasm_load32(offset : Int32) -> Int32 =
  #|(func (param i32) (result i32) local.get 0 i32.load)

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
fn mbt_ffi_load32(offset : Int32) -> Int32 {
  wasm_load32(offset)
}

///|
fn mbt_ffi_store32(offset : Int32, value : Int32) -> Unit {
  wasm_store32(offset, value)
}

///|
fn mbt_ffi_ptr2uint_array(ptr : Int32, len : Int32) -> FixedArray[UInt32] {
  let arr : FixedArray[UInt32] = FixedArray::make(len, 0U)
  for i in 0..<len {
    arr[i] = wasm_load32(ptr + i * 4).reinterpret_as_uint()
  }
  arr
}
