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

// x-async example: Demonstrates async operations
//
// Run with:
//   moon run --target wasm src/example
//   or
//   moon run --target native src/example

///|
async fn demo_sleep() -> Unit {
  println("Starting sleep demo...")
  let start = @async.now()
  @async.sleep(100)
  let elapsed = @async.now() - start
  println("Slept for \{elapsed}ms (requested 100ms)")
}

///|
async fn demo_concurrent_tasks() -> Unit {
  println("\nStarting concurrent tasks demo...")
  let start = @async.now()

  // Run multiple tasks concurrently using all()
  let results = @async.all(
    [
      async fn() {
        @async.sleep(50)
        "Task A done"
      },
      async fn() {
        @async.sleep(30)
        "Task B done"
      },
      async fn() {
        @async.sleep(40)
        "Task C done"
      },
    ][:],
  )

  let elapsed = @async.now() - start
  for result in results {
    println("  - \{result}")
  }
  println("All tasks completed in \{elapsed}ms (should be ~50ms, not 120ms)")
}

///|
async fn demo_timeout() -> Unit {
  println("\nStarting timeout demo...")

  // Task that completes within timeout
  let result = @async.with_timeout_opt(200, async fn() {
    @async.sleep(50)
    "Completed!"
  })
  match result {
    Some(msg) => println("  Success: \{msg}")
    None => println("  Timed out")
  }

  // Task that times out
  let result2 = @async.with_timeout_opt(30, async fn() {
    @async.sleep(100)
    "This won't be reached"
  })
  match result2 {
    Some(msg) => println("  Success: \{msg}")
    None => println("  Timed out (as expected)")
  }
}

///|
async fn run() -> Unit {
  println("=== x-async Demo ===\n")

  demo_sleep()
  demo_concurrent_tasks()
  demo_timeout()

  println("\n=== Demo Complete ===")
}

///|
fn main {
  @async.run_async_main(run)
}
