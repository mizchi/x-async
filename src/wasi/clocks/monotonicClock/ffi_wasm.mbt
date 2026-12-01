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

// FFI implementation for wasm (linear memory) target

///|
#doc(hidden)
fn wasmImportNow() -> Int64 = "wasi:clocks/monotonic-clock@0.2.9" "now"

///|
#doc(hidden)
fn wasmImportResolution() -> Int64 = "wasi:clocks/monotonic-clock@0.2.9" "resolution"

///|
#doc(hidden)
fn wasmImportSubscribeInstant(p0 : Int64) -> Int32 = "wasi:clocks/monotonic-clock@0.2.9" "subscribe-instant"

///|
#doc(hidden)
fn wasmImportSubscribeDuration(p0 : Int64) -> Int32 = "wasi:clocks/monotonic-clock@0.2.9" "subscribe-duration"
