// FFI implementation for wasm (linear memory) target

///|
#doc(hidden)
fn wasmImportHandle(p0 : Int, p1 : Int, p2 : Int, p3 : Int) = "wasi:http/outgoing-handler@0.2.9" "handle"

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
extern "wasm" fn wasm_load16_u(offset : Int) -> Int =
  #|(func (param i32) (result i32) local.get 0 i32.load16_u)

///|
extern "wasm" fn wasm_load32(offset : Int) -> Int =
  #|(func (param i32) (result i32) local.get 0 i32.load)

///|
extern "wasm" fn wasm_load64(offset : Int) -> Int64 =
  #|(func (param i32) (result i64) local.get 0 i64.load)

///|
fn mbt_ffi_malloc(size : Int) -> Int {
  wasm_malloc(size)
}

///|
fn mbt_ffi_free(ptr : Int) -> Unit {
  wasm_decref(ptr)
}

///|
fn mbt_ffi_load8_u(offset : Int) -> Int {
  wasm_load8_u(offset)
}

///|
fn mbt_ffi_load16_u(offset : Int) -> Int {
  wasm_load16_u(offset)
}

///|
fn mbt_ffi_load32(offset : Int) -> Int {
  wasm_load32(offset)
}

///|
fn mbt_ffi_load64(offset : Int) -> Int64 {
  wasm_load64(offset)
}

///|
fn mbt_ffi_ptr2str(ptr : Int, len : Int) -> String {
  let arr : FixedArray[Byte] = FixedArray::make(len, b'\x00')
  for i in 0..<len {
    arr[i] = wasm_load8_u(ptr + i).to_byte()
  }
  Bytes::from_array(arr[:]).to_unchecked_string()
}
