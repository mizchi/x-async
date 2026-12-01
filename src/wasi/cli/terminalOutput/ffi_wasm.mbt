// FFI implementation for wasm (linear memory) target

///|
fn wasmImportResourceDropTerminalOutput(resource : Int32) = "wasi:cli/terminal-output@0.2.9" "[resource-drop]terminal-output"
