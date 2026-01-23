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

// WASI Preview 2 time implementation using wasi:clocks/wall-clock

///|
/// Get the current wall-clock time in milliseconds.
pub fn ms_since_epoch() -> Int64 {
  let datetime = @wallClock.now()
  let seconds_ms = datetime.seconds.reinterpret_as_int64() * 1000L
  let nanos_ms = datetime.nanoseconds.reinterpret_as_int() / 1000000
  seconds_ms + nanos_ms.to_int64()
}
