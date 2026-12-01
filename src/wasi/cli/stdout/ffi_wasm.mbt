// FFI implementation for wasm (linear memory) target

///|
#doc(hidden)
fn wasmImportGetStdout() -> Int32 = "wasi:cli/stdout@0.2.9" "get-stdout"
