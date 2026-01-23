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

// WASI Preview 1 FFI bindings for filesystem operations

///|
/// WASI fd_write - write to a file descriptor
fn wasi_fd_write(fd : Int, iovs_ptr : Int, iovs_len : Int, nwritten_ptr : Int) -> Int = "wasi_snapshot_preview1" "fd_write"

///|
/// WASI fd_read - read from a file descriptor
fn wasi_fd_read(fd : Int, iovs_ptr : Int, iovs_len : Int, nread_ptr : Int) -> Int = "wasi_snapshot_preview1" "fd_read"

///|
/// WASI fd_close - close a file descriptor
fn wasi_fd_close(fd : Int) -> Int = "wasi_snapshot_preview1" "fd_close"

///|
/// WASI path_open - open a file
fn wasi_path_open(
  fd : Int,
  dirflags : Int,
  path_ptr : Int,
  path_len : Int,
  oflags : Int,
  fs_rights_base : Int64,
  fs_rights_inheriting : Int64,
  fdflags : Int,
  fd_ptr : Int
) -> Int = "wasi_snapshot_preview1" "path_open"

///|
/// WASI path_unlink_file - remove a file
fn wasi_path_unlink_file(fd : Int, path_ptr : Int, path_len : Int) -> Int = "wasi_snapshot_preview1" "path_unlink_file"

///|
/// WASI path_create_directory - create a directory
fn wasi_path_create_directory(fd : Int, path_ptr : Int, path_len : Int) -> Int = "wasi_snapshot_preview1" "path_create_directory"

///|
/// WASI path_remove_directory - remove a directory
fn wasi_path_remove_directory(fd : Int, path_ptr : Int, path_len : Int) -> Int = "wasi_snapshot_preview1" "path_remove_directory"

///|
/// WASI fd_readdir - read directory entries
fn wasi_fd_readdir(fd : Int, buf_ptr : Int, buf_len : Int, cookie : Int64, bufused_ptr : Int) -> Int = "wasi_snapshot_preview1" "fd_readdir"

///|
/// WASI fd_filestat_get - get file stats
fn wasi_fd_filestat_get(fd : Int, buf_ptr : Int) -> Int = "wasi_snapshot_preview1" "fd_filestat_get"

// Memory helpers
///|
extern "wasm" fn wasm_memory_ptr(arr : FixedArray[Byte]) -> Int =
  #|(func (param i32) (result i32) local.get 0 i32.const 8 i32.add)

///|
extern "wasm" fn wasm_i32_store(ptr : Int, val : Int) -> Unit =
  #|(func (param i32) (param i32) local.get 0 local.get 1 i32.store)

///|
extern "wasm" fn wasm_i32_load(ptr : Int) -> Int =
  #|(func (param i32) (result i32) local.get 0 i32.load)

// WASI constants
let wasi_right_fd_read : Int64 = 2L
let wasi_right_fd_write : Int64 = 64L
let wasi_oflags_creat : Int = 1
let wasi_oflags_trunc : Int = 8
let wasi_fdflags_append : Int = 1
let wasi_preopentype_dir : Int = 0

// Preopen fd (usually 3 for first mounted directory)
let preopen_fd : Int = 3

///|
/// File handle for WASM
pub struct File {
  fd : Int
  kind : FileKind
}

///|
pub fn File::fd(self : File) -> Int {
  self.fd
}

///|
pub fn File::kind(self : File) -> FileKind {
  self.kind
}

///|
pub fn File::close(self : File) -> Unit {
  ignore(wasi_fd_close(self.fd))
}

///|
/// Open a file
pub fn open(
  path : String,
  mode~ : Mode,
  _sync? : SyncMode = NoSync,
  append? : Bool = false,
  create? : Int,
  truncate? : Bool = false
) -> File raise {
  let path_bytes = @encoding/utf8.encode(path)
  let path_ptr = wasm_memory_ptr(path_bytes.to_fixedarray())
  let path_len = path_bytes.length()

  let (rights_base, oflags, fdflags) = match mode {
    ReadOnly => (wasi_right_fd_read, 0, 0)
    WriteOnly => {
      let mut oflags = 0
      if create is Some(_) {
        oflags = oflags | wasi_oflags_creat
      }
      if truncate {
        oflags = oflags | wasi_oflags_trunc
      }
      let fdflags = if append { wasi_fdflags_append } else { 0 }
      (wasi_right_fd_write, oflags, fdflags)
    }
    ReadWrite => {
      let mut oflags = 0
      if create is Some(_) {
        oflags = oflags | wasi_oflags_creat
      }
      if truncate {
        oflags = oflags | wasi_oflags_trunc
      }
      let fdflags = if append { wasi_fdflags_append } else { 0 }
      (wasi_right_fd_read | wasi_right_fd_write, oflags, fdflags)
    }
  }

  let fd_buf = FixedArray::make(4, b'\x00')
  let fd_ptr = wasm_memory_ptr(fd_buf)

  let err = wasi_path_open(
    preopen_fd,
    0, // dirflags
    path_ptr,
    path_len,
    oflags,
    rights_base,
    rights_base, // inheriting
    fdflags,
    fd_ptr
  )

  if err != 0 {
    raise WasiError(err)
  }

  let fd = wasm_i32_load(fd_ptr)
  { fd, kind: Regular }
}

///|
/// Create a new file
pub fn create(path : String, permission~ : Int, _sync? : SyncMode = NoSync) -> File raise {
  ignore(permission)
  open(path, mode=WriteOnly, create=0o644, truncate=true)
}

///|
/// Read from a file
pub fn File::read(self : File, buf : FixedArray[Byte], offset? : Int = 0, max_len? : Int = buf.length() - offset) -> Int raise {
  let iov = FixedArray::make(8, b'\x00')
  let iov_ptr = wasm_memory_ptr(iov)
  let buf_ptr = wasm_memory_ptr(buf) + offset

  wasm_i32_store(iov_ptr, buf_ptr)
  wasm_i32_store(iov_ptr + 4, max_len)

  let nread_buf = FixedArray::make(4, b'\x00')
  let nread_ptr = wasm_memory_ptr(nread_buf)

  let err = wasi_fd_read(self.fd, iov_ptr, 1, nread_ptr)
  if err != 0 {
    raise WasiError(err)
  }

  wasm_i32_load(nread_ptr)
}

///|
/// Write to a file
pub fn File::write(self : File, data : Bytes) -> Unit raise {
  let buf = data.to_fixedarray()
  let iov = FixedArray::make(8, b'\x00')
  let iov_ptr = wasm_memory_ptr(iov)
  let buf_ptr = wasm_memory_ptr(buf)

  wasm_i32_store(iov_ptr, buf_ptr)
  wasm_i32_store(iov_ptr + 4, data.length())

  let nwritten_buf = FixedArray::make(4, b'\x00')
  let nwritten_ptr = wasm_memory_ptr(nwritten_buf)

  let err = wasi_fd_write(self.fd, iov_ptr, 1, nwritten_ptr)
  if err != 0 {
    raise WasiError(err)
  }
}

///|
/// Read entire file contents
pub fn read_file(path : String) -> Bytes raise {
  let file = open(path, mode=ReadOnly)

  // Read in chunks
  let chunks : Array[FixedArray[Byte]] = []
  let buf = FixedArray::make(4096, b'\x00')

  while true {
    let n = file.read(buf)
    if n == 0 {
      break
    }
    let chunk = FixedArray::make(n, b'\x00')
    for i in 0..<n {
      chunk[i] = buf[i]
    }
    chunks.push(chunk)
  }

  file.close()

  // Concatenate chunks
  let total_len = chunks.fold(init=0, fn(acc, chunk) { acc + chunk.length() })
  let result = FixedArray::make(total_len, b'\x00')
  let mut offset = 0
  for chunk in chunks {
    for i in 0..<chunk.length() {
      result[offset + i] = chunk[i]
    }
    offset += chunk.length()
  }

  Bytes::from_array(result)
}

///|
/// Write data to a file
pub fn write_file(
  path : String,
  content : Bytes,
  _sync? : SyncMode = Data,
  _append? : Bool = false,
  create~ : Int = 0o644,
  truncate~ : Bool = true
) -> Unit raise {
  let file = open(path, mode=WriteOnly, create=create, truncate=truncate)
  file.write(content)
  file.close()
}

///|
/// Remove a file
pub fn remove(path : String) -> Unit raise {
  let path_bytes = @encoding/utf8.encode(path)
  let path_ptr = wasm_memory_ptr(path_bytes.to_fixedarray())
  let path_len = path_bytes.length()

  let err = wasi_path_unlink_file(preopen_fd, path_ptr, path_len)
  if err != 0 {
    raise WasiError(err)
  }
}

///|
/// Create a directory
pub fn mkdir(path : String, permission~ : Int = 0o755) -> Unit raise {
  ignore(permission)
  let path_bytes = @encoding/utf8.encode(path)
  let path_ptr = wasm_memory_ptr(path_bytes.to_fixedarray())
  let path_len = path_bytes.length()

  let err = wasi_path_create_directory(preopen_fd, path_ptr, path_len)
  if err != 0 {
    raise WasiError(err)
  }
}

///|
/// Remove a directory
pub fn rmdir(path : String) -> Unit raise {
  let path_bytes = @encoding/utf8.encode(path)
  let path_ptr = wasm_memory_ptr(path_bytes.to_fixedarray())
  let path_len = path_bytes.length()

  let err = wasi_path_remove_directory(preopen_fd, path_ptr, path_len)
  if err != 0 {
    raise WasiError(err)
  }
}

///|
/// Check if a path exists
pub fn exists(path : String) -> Bool {
  try {
    let file = open(path, mode=ReadOnly)
    file.close()
    true
  } catch {
    _ => false
  }
}

///|
/// WASI error type
pub(all) suberror WasiError {
  WasiError(Int)
}

///|
pub fn WasiError::to_string(self : WasiError) -> String {
  match self {
    WasiError(code) => "WasiError(" + code.to_string() + ")"
  }
}
