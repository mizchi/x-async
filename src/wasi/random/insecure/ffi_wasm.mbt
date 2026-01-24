// FFI implementation for wasm (linear memory) target

///|
#doc(hidden)
fn wasmImportGetInsecureRandomBytes(p0 : Int64, p1 : Int) = "wasi:random/insecure@0.2.9" "get-insecure-random-bytes"

///|
#doc(hidden)
fn wasmImportGetInsecureRandomU64() -> Int64 = "wasi:random/insecure@0.2.9" "get-insecure-random-u64"

// Wasm-target FFI helpers

///|
extern "wasm" fn wasm_malloc(size : Int) -> Int =
  #|(func (param i32) (result i32) local.get 0 call $moonbit.malloc)

///|
extern "wasm" fn wasm_decref(ptr : Int) =
  #|(func (param i32) local.get 0 call $moonbit.decref)

///|
extern "wasm" fn wasm_load8_u(offset : Int) -> Int =
  #|(func (param i32) (result i32) local.get 0 i32.load8_u)

///|
extern "wasm" fn wasm_load32(offset : Int) -> Int =
  #|(func (param i32) (result i32) local.get 0 i32.load)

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
fn mbt_ffi_ptr2bytes(ptr : Int, len : Int) -> FixedArray[Byte] {
  let arr : FixedArray[Byte] = FixedArray::make(len, b'\x00')
  for i in 0..<len {
    arr[i] = wasm_load8_u(ptr + i).to_byte()
  }
  arr
}
