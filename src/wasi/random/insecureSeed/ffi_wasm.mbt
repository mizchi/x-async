// FFI implementation for wasm (linear memory) target

///|
#doc(hidden)
fn wasmImportInsecureSeed(p0 : Int) = "wasi:random/insecure-seed@0.2.9" "insecure-seed"

// Wasm-target FFI helpers

///|
extern "wasm" fn wasm_malloc(size : Int) -> Int =
  #|(func (param i32) (result i32) local.get 0 call $moonbit.malloc)

///|
extern "wasm" fn wasm_decref(ptr : Int) =
  #|(func (param i32) local.get 0 call $moonbit.decref)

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
fn mbt_ffi_load64(offset : Int) -> Int64 {
  wasm_load64(offset)
}
