// Copyright 2025 International Digital Economy Academy
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

// WASI Preview 1 FFI bindings for stdio

///|
/// WASI fd_write - write to a file descriptor
fn wasi_fd_write(
  fd : Int32,
  iovs_ptr : Int32,
  iovs_len : Int32,
  nwritten_ptr : Int32,
) -> Int32 = "wasi_snapshot_preview1" "fd_write"

///|
/// WASI fd_read - read from a file descriptor
fn wasi_fd_read(
  fd : Int32,
  iovs_ptr : Int32,
  iovs_len : Int32,
  nread_ptr : Int32,
) -> Int32 = "wasi_snapshot_preview1" "fd_read"

// Memory helpers

///|
#owned(arr)
extern "wasm" fn wasm_memory_ptr(arr : FixedArray[Byte]) -> Int32 =
  #|(func (param i32) (result i32) local.get 0 i32.const 8 i32.add)

///|
extern "wasm" fn wasm_i32_store(ptr : Int32, val : Int32) -> Unit =
  #|(func (param i32) (param i32) local.get 0 local.get 1 i32.store)

///|
extern "wasm" fn wasm_i32_load(ptr : Int32) -> Int32 =
  #|(func (param i32) (result i32) local.get 0 i32.load)

// Standard file descriptors

///|
let stdin_fd : Int32 = 0

///|
let stdout_fd : Int32 = 1

///|
let stderr_fd : Int32 = 2

///|
/// Input stream for reading from stdin
pub struct Input {
  fd : Int32
  read_buf : @io.ReaderBuffer
}

///|
pub impl @io.Reader for Input with fn _get_internal_buffer(self) {
  self.read_buf
}

///|
pub impl @io.Reader for Input with fn _direct_read(self, buf, offset~, max_len~) {
  let iov = FixedArray::make(8, b'\x00')
  let iov_ptr = wasm_memory_ptr(iov)
  let buf_ptr = wasm_memory_ptr(buf) + offset

  wasm_i32_store(iov_ptr, buf_ptr)
  wasm_i32_store(iov_ptr + 4, max_len)

  let nread_buf = FixedArray::make(4, b'\x00')
  let nread_ptr = wasm_memory_ptr(nread_buf)

  let err = wasi_fd_read(self.fd, iov_ptr, 1, nread_ptr)
  if err != 0 {
    return 0 // Return 0 on error (EOF-like behavior)
  }

  wasm_i32_load(nread_ptr)
}

///|
/// Output stream for writing to stdout/stderr
pub struct Output {
  fd : Int32
}

///|
pub impl @io.Writer for Output with fn write_once(self, data, offset~, len~) {
  let buf = data.to_fixedarray()
  let iov = FixedArray::make(8, b'\x00')
  let iov_ptr = wasm_memory_ptr(iov)
  let buf_ptr = wasm_memory_ptr(buf) + offset

  wasm_i32_store(iov_ptr, buf_ptr)
  wasm_i32_store(iov_ptr + 4, len)

  let nwritten_buf = FixedArray::make(4, b'\x00')
  let nwritten_ptr = wasm_memory_ptr(nwritten_buf)

  let err = wasi_fd_write(self.fd, iov_ptr, 1, nwritten_ptr)
  if err != 0 {
    return 0 // Return 0 on error
  }

  wasm_i32_load(nwritten_ptr)
}

///|
/// The standard input channel.
pub let stdin : Input = { fd: stdin_fd, read_buf: @io.ReaderBuffer::new(), }

///|
/// The standard output channel.
pub let stdout : Output = { fd: stdout_fd, }

///|
/// The standard error channel.
pub let stderr : Output = { fd: stderr_fd, }
