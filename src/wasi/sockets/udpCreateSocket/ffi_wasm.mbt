// FFI implementation for wasm (linear memory) target

///|
#doc(hidden)
fn wasmImportCreateUdpSocket(p0 : Int, p1 : Int) = "wasi:sockets/udp-create-socket@0.2.9" "create-udp-socket"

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
fn mbt_ffi_load8_u(offset : Int) -> Int {
  wasm_load8_u(offset)
}

///|
fn mbt_ffi_load32(offset : Int) -> Int {
  wasm_load32(offset)
}
