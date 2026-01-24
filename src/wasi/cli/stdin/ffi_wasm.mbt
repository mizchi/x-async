// FFI implementation for wasm (linear memory) target

///|
#doc(hidden)
fn wasmImportGetStdin() -> Int = "wasi:cli/stdin@0.2.9" "get-stdin"
