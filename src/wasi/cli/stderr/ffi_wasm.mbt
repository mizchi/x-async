// FFI implementation for wasm (linear memory) target

///|
#doc(hidden)
fn wasmImportGetStderr() -> Int32 = "wasi:cli/stderr@0.2.9" "get-stderr"
