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

// WASI Preview 2 stdio implementation

///|
struct Input {
  io : @streams.InputStream
  read_buf : @io.ReaderBuffer
}

///|
pub impl @io.Reader for Input with fn _direct_read(self, buf, offset~, max_len~) {
  let read = match self.io.read(max_len.to_int64().reinterpret_as_uint64()) {
    Ok(data) => data
    Err(@streams.StreamError::Closed) => return 0
    Err(_) => return 0
  }
  read.blit_to(buf, len=read.length(), dst_offset=offset)
  read.length()
}

///|
pub impl @io.Reader for Input with fn _get_internal_buffer(self) {
  self.read_buf
}

///|
struct Output(@streams.OutputStream)

///|
pub impl @io.Writer for Output with fn write_once(self, buf, offset~, len~) {
  let can_write = self.0.check_write().unwrap().to_int()
  if can_write == 0 {
    return 0
  }
  let write_len = if can_write < len { can_write } else { len }
  let buffer = FixedArray::make(write_len, b'\x00')
  buffer.blit_from_bytes(0, buf, offset, write_len)
  self.0.write(buffer).unwrap()
  write_len
}

///|
/// The standard input channel.
pub let stdin : Input = {
  io: @wasiStdin.get_stdin(),
  read_buf: @io.ReaderBuffer::new(),
}

///|
/// The standard output channel.
pub let stdout : Output = @wasiStdout.get_stdout()

///|
/// The standard error channel.
pub let stderr : Output = @wasiStderr.get_stderr()
