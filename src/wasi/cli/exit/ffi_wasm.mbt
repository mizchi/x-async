// FFI implementation for wasm (linear memory) target

///|
#doc(hidden)
fn wasmImportExit(p0 : Int32) = "wasi:cli/exit@0.2.9" "exit"
