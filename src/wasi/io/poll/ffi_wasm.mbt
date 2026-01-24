// FFI implementation for wasm (linear memory) target

///|
fn wasmImportResourceDropPollable(resource : Int) = "wasi:io/poll@0.2.9" "[resource-drop]pollable"

///|
#doc(hidden)
fn wasmImportMethodPollableReady(p0 : Int) -> Int = "wasi:io/poll@0.2.9" "[method]pollable.ready"

///|
#doc(hidden)
fn wasmImportMethodPollableBlock(p0 : Int) = "wasi:io/poll@0.2.9" "[method]pollable.block"

///|
#doc(hidden)
fn wasmImportPoll(p0 : Int, p1 : Int, p2 : Int) = "wasi:io/poll@0.2.9" "poll"

// Wasm-target FFI helpers

///|
extern "wasm" fn wasm_malloc(size : Int) -> Int =
  #|(func (param i32) (result i32) local.get 0 call $moonbit.malloc)

///|
extern "wasm" fn wasm_decref(ptr : Int) =
  #|(func (param i32) local.get 0 call $moonbit.decref)

///|
extern "wasm" fn wasm_load32(offset : Int) -> Int =
  #|(func (param i32) (result i32) local.get 0 i32.load)

///|
extern "wasm" fn wasm_store32(offset : Int, value : Int) =
  #|(func (param i32) (param i32) local.get 0 local.get 1 i32.store)

///|
fn mbt_ffi_malloc(size : Int) -> Int {
  wasm_malloc(size)
}

///|
fn mbt_ffi_free(ptr : Int) -> Unit {
  wasm_decref(ptr)
}

///|
fn mbt_ffi_load32(offset : Int) -> Int {
  wasm_load32(offset)
}

///|
fn mbt_ffi_store32(offset : Int, value : Int) -> Unit {
  wasm_store32(offset, value)
}

///|
fn mbt_ffi_ptr2uint_array(ptr : Int, len : Int) -> FixedArray[UInt] {
  let arr : FixedArray[UInt] = FixedArray::make(len, 0U)
  for i in 0..<len {
    arr[i] = wasm_load32(ptr + i * 4).reinterpret_as_uint()
  }
  arr
}
