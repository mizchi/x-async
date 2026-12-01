// FFI implementation for wasm (linear memory) target
// Alternative to ffi.mbt which uses wasm-gc specific intrinsics

///|
#doc(hidden)
fn wasmImportGetEnvironment(p0 : Int32) = "wasi:cli/environment@0.2.9" "get-environment"

///|
#doc(hidden)
fn wasmImportGetArguments(p0 : Int32) = "wasi:cli/environment@0.2.9" "get-arguments"

///|
#doc(hidden)
fn wasmImportInitialCwd(p0 : Int32) = "wasi:cli/environment@0.2.9" "initial-cwd"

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
fn mbt_ffi_ptr2str(ptr : Int32, len : Int32) -> String {
  let arr : FixedArray[Byte] = FixedArray::make(len, b'\x00')
  for i in 0..<len {
    arr[i] = wasm_load8_u(ptr + i).to_byte()
  }
  Bytes::from_array(arr[:]).to_unchecked_string()
}
