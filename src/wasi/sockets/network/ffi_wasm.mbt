// FFI implementation for wasm (linear memory) target

///|
fn wasmImportResourceDropNetwork(resource : Int) = "wasi:sockets/network@0.2.9" "[resource-drop]network"

///|
#doc(hidden)
fn wasmImportNetworkErrorCode(p0 : Int, p1 : Int) = "wasi:sockets/network@0.2.9" "network-error-code"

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
