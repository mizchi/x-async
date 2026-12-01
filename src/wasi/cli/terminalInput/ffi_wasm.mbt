// FFI implementation for wasm (linear memory) target

///|
fn wasmImportResourceDropTerminalInput(resource : Int32) = "wasi:cli/terminal-input@0.2.9" "[resource-drop]terminal-input"
