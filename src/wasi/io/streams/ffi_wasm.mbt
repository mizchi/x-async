// FFI implementation for wasm (linear memory) target

///|
fn wasmImportResourceDropInputStream(resource : Int) = "wasi:io/streams@0.2.9" "[resource-drop]input-stream"

///|
fn wasmImportResourceDropOutputStream(resource : Int) = "wasi:io/streams@0.2.9" "[resource-drop]output-stream"

///|
#doc(hidden)
fn wasmImportMethodInputStreamRead(p0 : Int, p1 : Int64, p2 : Int) = "wasi:io/streams@0.2.9" "[method]input-stream.read"

///|
#doc(hidden)
fn wasmImportMethodInputStreamBlockingRead(p0 : Int, p1 : Int64, p2 : Int) = "wasi:io/streams@0.2.9" "[method]input-stream.blocking-read"

///|
#doc(hidden)
fn wasmImportMethodInputStreamSkip(p0 : Int, p1 : Int64, p2 : Int) = "wasi:io/streams@0.2.9" "[method]input-stream.skip"

///|
#doc(hidden)
fn wasmImportMethodInputStreamBlockingSkip(p0 : Int, p1 : Int64, p2 : Int) = "wasi:io/streams@0.2.9" "[method]input-stream.blocking-skip"

///|
#doc(hidden)
fn wasmImportMethodInputStreamSubscribe(p0 : Int) -> Int = "wasi:io/streams@0.2.9" "[method]input-stream.subscribe"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamCheckWrite(p0 : Int, p1 : Int) = "wasi:io/streams@0.2.9" "[method]output-stream.check-write"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamWrite(p0 : Int, p1 : Int, p2 : Int, p3 : Int) = "wasi:io/streams@0.2.9" "[method]output-stream.write"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamBlockingWriteAndFlush(
  p0 : Int,
  p1 : Int,
  p2 : Int,
  p3 : Int,
) = "wasi:io/streams@0.2.9" "[method]output-stream.blocking-write-and-flush"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamFlush(p0 : Int, p1 : Int) = "wasi:io/streams@0.2.9" "[method]output-stream.flush"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamBlockingFlush(p0 : Int, p1 : Int) = "wasi:io/streams@0.2.9" "[method]output-stream.blocking-flush"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamSubscribe(p0 : Int) -> Int = "wasi:io/streams@0.2.9" "[method]output-stream.subscribe"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamWriteZeroes(p0 : Int, p1 : Int64, p2 : Int) = "wasi:io/streams@0.2.9" "[method]output-stream.write-zeroes"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamBlockingWriteZeroesAndFlush(
  p0 : Int,
  p1 : Int64,
  p2 : Int,
) = "wasi:io/streams@0.2.9" "[method]output-stream.blocking-write-zeroes-and-flush"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamSplice(p0 : Int, p1 : Int, p2 : Int64, p3 : Int) = "wasi:io/streams@0.2.9" "[method]output-stream.splice"

///|
#doc(hidden)
fn wasmImportMethodOutputStreamBlockingSplice(
  p0 : Int,
  p1 : Int,
  p2 : Int64,
  p3 : Int,
) = "wasi:io/streams@0.2.9" "[method]output-stream.blocking-splice"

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
extern "wasm" fn wasm_load64(offset : Int) -> Int64 =
  #|(func (param i32) (result i64) local.get 0 i64.load)

///|
extern "wasm" fn wasm_store8(offset : Int, value : Int) =
  #|(func (param i32) (param i32) local.get 0 local.get 1 i32.store8)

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

///|
fn mbt_ffi_load64(offset : Int) -> Int64 {
  wasm_load64(offset)
}

///|
fn mbt_ffi_ptr2bytes(ptr : Int, len : Int) -> FixedArray[Byte] {
  let arr : FixedArray[Byte] = FixedArray::make(len, b'\x00')
  for i in 0..<len {
    arr[i] = wasm_load8_u(ptr + i).to_byte()
  }
  arr
}

///|
fn mbt_ffi_bytes2ptr(bytes : FixedArray[Byte]) -> Int {
  let len = bytes.length()
  let ptr = wasm_malloc(len)
  for i in 0..<len {
    wasm_store8(ptr + i, bytes[i].to_int())
  }
  ptr
}
