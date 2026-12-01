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

// WASI Preview 2 filesystem implementation for wasm-gc

///|
/// File handle for WASM-GC using WASI Preview 2
pub struct File {
  descriptor : @wasiFs.Descriptor
  kind : FileKind
}

///|
pub fn File::fd(self : File) -> Int32 {
  let @wasiFs.Descriptor(fd) = self.descriptor
  fd
}

///|
pub fn File::kind(self : File) -> FileKind {
  self.kind
}

///|
pub fn File::close(self : File) -> Unit {
  self.descriptor.drop()
}

///|
/// Get the root directory descriptor from preopens
fn get_root_dir() -> @wasiFs.Descriptor raise {
  let dirs = @wasiPreopens.get_directories()
  if dirs.is_empty() {
    raise FsError("No preopened directories available")
  }
  dirs[0].0
}

///|
/// Convert WASI descriptor type to FileKind
fn descriptor_type_to_kind(t : @wasiFs.DescriptorType) -> FileKind {
  match t {
    REGULAR_FILE => Regular
    DIRECTORY => Directory
    SYMBOLIC_LINK => SymLink
    SOCKET => Socket
    FIFO => Pipe
    BLOCK_DEVICE => BlockDevice
    CHARACTER_DEVICE => CharDevice
    UNKNOWN => Unknown
  }
}

///|
/// Open a file
pub fn open(
  path : String,
  mode~ : Mode,
  _sync~ : SyncMode = NoSync,
  append~ : Bool = false,
  create? : Int32,
  truncate~ : Bool = false,
) -> File raise {
  let root = get_root_dir()

  let path_flags = @wasiFs.PathFlags::default()

  let mut open_flags = @wasiFs.OpenFlags::default()
  if create is Some(_) {
    open_flags = open_flags.set(@wasiFs.OpenFlagsFlag::CREATE)
  }
  if truncate {
    open_flags = open_flags.set(@wasiFs.OpenFlagsFlag::TRUNCATE)
  }

  let mut desc_flags = @wasiFs.DescriptorFlags::default()
  match mode {
    ReadOnly => desc_flags = desc_flags.set(@wasiFs.DescriptorFlagsFlag::READ)
    WriteOnly => desc_flags = desc_flags.set(@wasiFs.DescriptorFlagsFlag::WRITE)
    ReadWrite => {
      desc_flags = desc_flags.set(@wasiFs.DescriptorFlagsFlag::READ)
      desc_flags = desc_flags.set(@wasiFs.DescriptorFlagsFlag::WRITE)
    }
  }

  ignore(append)

  match root.open_at(path_flags, path, open_flags, desc_flags) {
    Ok(descriptor) => {
      let kind = match descriptor.get_type() {
        Ok(t) => descriptor_type_to_kind(t)
        Err(_) => Unknown
      }
      { descriptor, kind, }
    }
    Err(e) => raise FsError(Show::to_string(e))
  }
}

///|
/// Create a new file
pub fn create(
  path : String,
  permission~ : Int32,
  _sync~ : SyncMode = NoSync,
) -> File raise {
  ignore(permission)
  open(path, mode=WriteOnly, create=0o644, truncate=true)
}

///|
/// Read from a file
pub fn File::read(
  self : File,
  buf : FixedArray[Byte],
  offset~ : Int32 = 0,
  max_len~ : Int32 = buf.length() - offset,
) -> Int32 raise {
  match
    self.descriptor.read(
      max_len.to_int64().reinterpret_as_uint64(),
      offset.to_int64().reinterpret_as_uint64(),
    ) {
    Ok((data, _eof)) => {
      let len = data.length()
      for i in 0..<len {
        buf[offset + i] = data[i]
      }
      len
    }
    Err(e) => raise FsError(Show::to_string(e))
  }
}

///|
/// Write to a file
pub fn File::write(self : File, data : Bytes) -> Unit raise {
  let buf = data.to_fixedarray()
  match self.descriptor.write(buf, 0UL) {
    Ok(_) => ()
    Err(e) => raise FsError(Show::to_string(e))
  }
}

///|
/// Read entire file contents
pub fn read_file(path : String) -> Bytes raise {
  let file = open(path, mode=ReadOnly)

  // Get file size
  let size = match file.descriptor.stat() {
    Ok(stat) => stat.size.to_int()
    Err(e) => {
      file.close()
      raise FsError(Show::to_string(e))
    }
  }

  let buf = FixedArray::make(size, b'\x00')
  let n = file.read(buf)
  file.close()

  if n < size {
    // Truncate to actual read size
    let result = FixedArray::make(n, b'\x00')
    for i in 0..<n {
      result[i] = buf[i]
    }
    Bytes::from_array(result)
  } else {
    Bytes::from_array(buf)
  }
}

///|
/// Write data to a file
pub fn write_file(
  path : String,
  content : Bytes,
  _sync~ : SyncMode = Data,
  _append~ : Bool = false,
  create~ : Int32 = 0o644,
  truncate~ : Bool = true,
) -> Unit raise {
  let file = open(path, mode=WriteOnly, create~, truncate~)
  file.write(content)
  file.close()
}

///|
/// Remove a file
pub fn remove(path : String) -> Unit raise {
  let root = get_root_dir()
  match root.unlink_file_at(path) {
    Ok(_) => ()
    Err(e) => raise FsError(Show::to_string(e))
  }
}

///|
/// Create a directory
pub fn mkdir(path : String, permission~ : Int32 = 0o755) -> Unit raise {
  ignore(permission)
  let root = get_root_dir()
  match root.create_directory_at(path) {
    Ok(_) => ()
    Err(e) => raise FsError(Show::to_string(e))
  }
}

///|
/// Remove a directory
pub fn rmdir(path : String) -> Unit raise {
  let root = get_root_dir()
  match root.remove_directory_at(path) {
    Ok(_) => ()
    Err(e) => raise FsError(Show::to_string(e))
  }
}

///|
/// Check if a path exists
pub fn exists(path : String) -> Bool {
  try {
    let root = get_root_dir()
    match root.stat_at(@wasiFs.PathFlags::default(), path) {
      Ok(_) => true
      Err(_) => false
    }
  } catch {
    _ => false
  }
}

///|
/// Filesystem error type
pub(all) suberror FsError {
  FsError(String)
}

///|
pub fn FsError::to_string(self : FsError) -> String {
  match self {
    FsError(msg) => "FsError: " + msg
  }
}
