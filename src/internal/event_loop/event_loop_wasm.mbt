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

// WASI Preview 2 event loop implementation for wasm target

///|
let _ignore_unused_import : Unit = {
  ignore(@c_buffer.unimplemented)
  ignore(@fd_util.unimplemented)
  ignore(@os_string.unimplemented)
  ignore(@os_error.unimplemented)
  ignore(@time.ms_since_epoch)
  ignore(@coroutine.is_being_cancelled)
}

// Event loop state: maps pollable resource IDs to coroutines
///|
let event_loop : Map[Int, @coroutine.Coroutine] = {}

///|
/// Reschedule ready coroutines
pub fn reschedule() -> Unit {
  guard not(@coroutine.no_more_work())
  @coroutine.reschedule()

  // Continue scheduling while there are ready tasks
  if @coroutine.has_immediately_ready_task() {
    reschedule()
  }
}

///|
/// Suspend the current coroutine until the pollable is ready
pub async fn suspend_for_pollable(pollable : @poll.Pollable) -> Unit {
  defer pollable.drop()
  let coro = @coroutine.current_coroutine()
  event_loop.set(pollable.0, coro)
  defer event_loop.remove(pollable.0)
  @coroutine.suspend() catch {
    err => raise err
  }
}

///|
/// Sleep for the given duration in milliseconds using WASI monotonic clock
pub async fn sleep(duration : Int) -> Unit {
  let duration_ns = duration.to_int64() * 1000000L
  let pollable = @monotonicClock.subscribe_duration(duration_ns.reinterpret_as_uint64())
  suspend_for_pollable(pollable)
}
