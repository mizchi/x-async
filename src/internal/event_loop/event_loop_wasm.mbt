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

// WASI Preview 1 event loop implementation

///|
let _ignore_unused_import : Unit = {
  ignore(@c_buffer.unimplemented)
  ignore(@fd_util.unimplemented)
  ignore(@os_string.unimplemented)
  ignore(@os_error.unimplemented)
  ignore(@time.ms_since_epoch)
  ignore(@coroutine.is_being_cancelled)
}

// For WASM, we use a simple busy-wait approach for sleep
// since WASI P1's poll_oneoff has complex memory layout requirements.
// This uses the @time module to get current time and wait until
// the target time is reached.

///|
/// Sleep for the specified duration in milliseconds using busy-wait
fn wasi_sleep(duration_ms : Int) -> Unit {
  let start = @time.ms_since_epoch()
  let target = start + duration_ms.to_int64()
  while @time.ms_since_epoch() < target {
    // Busy wait - not ideal but works for simple cases
    // This allows the WASM runtime to handle the delay
  }
}

// Timer queue for managing sleeping coroutines
priv struct Timer {
  expire_time : Int64
  coro : @coroutine.Coroutine
} derive(Eq)

///|
impl Compare for Timer with compare(self, other) {
  self.expire_time.compare(other.expire_time)
}

///|
let timers : Ref[Array[Timer]] = Ref::new([])

///|
/// Reschedule ready coroutines
pub fn reschedule() -> Unit {
  // First, check and wake up any expired timers
  let now = @time.ms_since_epoch()
  let remaining : Array[Timer] = []
  for timer in timers.val {
    if timer.expire_time <= now {
      timer.coro.wake()
    } else {
      remaining.push(timer)
    }
  }
  timers.val = remaining

  guard not(@coroutine.no_more_work())
  @coroutine.reschedule()

  // Continue scheduling while there are ready tasks
  if @coroutine.has_immediately_ready_task() {
    reschedule()
  } else if not(timers.val.is_empty()) {
    // If there are pending timers, do a short busy-wait and reschedule
    let next_timer = timers.val.iter().fold(
      init=9223372036854775807L,
      fn(min, t) { if t.expire_time < min { t.expire_time } else { min } },
    )
    wasi_sleep((next_timer - @time.ms_since_epoch()).to_int())
    reschedule()
  }
}

///|
/// Sleep for the given duration in milliseconds
pub async fn sleep(duration : Int) -> Unit {
  let coro = @coroutine.current_coroutine()
  let expire_time = @time.ms_since_epoch() + duration.to_int64()
  let timer = Timer::{ expire_time, coro }
  timers.val.push(timer)
  @coroutine.suspend() catch {
    err => {
      // Remove timer on cancellation
      timers.val = timers.val.filter(fn(t) { not(t == timer) })
      raise err
    }
  }
}
