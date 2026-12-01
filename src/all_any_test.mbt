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

///|
async test "all basic" {
  let start = @async.now()
  let results = @async.all([
    async fn() {
      @async.sleep(400)
      1
    },
    async fn() {
      @async.sleep(200)
      2
    },
    fn() { 3 },
  ])
  let duration = (@async.now() - start).to_int()
  @json.json_inspect(results, content=[1, 2, 3])
  inspect((duration + 50) / 200, content="2")
}

///|
async test "all preserves order" {
  let log = []
  let results = @async.all([
    async fn() {
      @async.sleep(300)
      log.push("task 0")
      0
    },
    async fn() {
      @async.sleep(100)
      log.push("task 1")
      1
    },
    fn() {
      log.push("task 2")
      2
    },
  ])
  @json.json_inspect(log, content=["task 2", "task 1", "task 0"])
  @json.json_inspect(results, content=[0, 1, 2])
}

///|
async test "all with max_concurrent" {
  let log = []
  let result = @async.all(
    [
      async fn() {
        log.push("task #1 started")
        defer log.push("task #1 completed")
        @async.sleep(200)
        0
      },
      async fn() {
        log.push("task #2 started")
        defer log.push("task #2 completed")
        @async.sleep(100)
        1
      },
      async fn() {
        log.push("task #3 started")
        defer log.push("task #3 completed")
        @async.sleep(200)
        2
      },
    ],
    max_concurrent=2,
  )
  @json.json_inspect(result, content=[0, 1, 2])
  @json.json_inspect(log, content=[
    "task #1 started", "task #2 started", "task #2 completed", "task #3 started",
    "task #1 completed", "task #3 completed",
  ])
}

///|
async test "all empty" {
  let results : Array[Int32] = @async.all([])
  @json.json_inspect(results, content=[])
}

///|
async test "all single task" {
  let result = @async.all([fn() { 42 }])
  @json.json_inspect(result, content=[42])
}

///|
#warnings("-fragile_catch_all")
async test "all failure propagates" {
  let log = []
  let result = Ok(
    @async.all([
      async fn() {
        @async.sleep(100)
        log.push("task #1 completed")
      },
      async fn() {
        @async.sleep(200)
        log.push("task #2 failing")
        raise Failure::Failure("Err")
      },
      async fn() {
        @async.sleep(300) catch {
          err => {
            log.push("task #3 cancelled with \{err}")
            raise err
          }
        }
        log.push("task #3 completed")
      },
    ]),
  ) catch {
    error => Err(error)
  }
  @json.json_inspect(result, content={ "Err": ["Failure", "Err"] })
  @json.json_inspect(log, content=[
    "task #1 completed", "task #2 failing", "task #3 cancelled with Cancelled",
  ])
}

///|
#warnings("-fragile_catch_all")
async test "all cancelled" {
  let log = []
  async fn task(idx : Int32, sleep_time : Int32) -> Int32 {
    @async.sleep(sleep_time) catch {
      err => {
        log.push("task #\{idx} cancelled with \{err}")
        raise err
      }
    }
    log.push("task #\{idx} completed")
    idx
  }

  let result = @async.with_timeout_opt(300, () => {
    @async.all([() => task(1, 450), () => task(2, 150)])
  })
  @debug.debug_inspect(result, content="None")
  @json.json_inspect(log, content=[
    "task #2 completed", "task #1 cancelled with Cancelled",
  ])
}

///|
async test "any basic" {
  let start = @async.now()
  let result = @async.any([
    async fn() {
      @async.sleep(600)
      1
    },
    async fn() {
      @async.sleep(200)
      2
    },
    async fn() {
      @async.sleep(400)
      3
    },
  ])
  let duration = (@async.now() - start).to_int()
  @json.json_inspect(result, content=2)
  inspect((duration + 50) / 200, content="1")
}

///|
#warnings("-fragile_catch_all")
async test "any returns first success" {
  let log = []
  async fn task(idx : Int32, sleep_time : Int32) -> Int32 {
    @async.sleep(sleep_time) catch {
      err => {
        log.push("task #\{idx} cancelled with \{err}")
        raise err
      }
    }
    log.push("task #\{idx} completed")
    idx
  }

  let result = @async.any([
    () => task(1, 600),
    () => task(2, 200),
    () => task(3, 400),
  ])
  @json.json_inspect(result, content=2)
  @json.json_inspect(log, content=[
    "task #2 completed", "task #1 cancelled with Cancelled", "task #3 cancelled with Cancelled",
  ])
}

///|
#warnings("-fragile_catch_all")
async test "any failure without allow_failure" {
  let log = []
  let result = Ok(
    @async.any([
      async fn() {
        @async.sleep(300) catch {
          err => {
            log.push("task #1 cancelled with \{err}")
            raise err
          }
        }
        log.push("task #1 completed")
      },
      async fn() {
        @async.sleep(150)
        raise Failure::Failure("Err")
      },
    ]),
  ) catch {
    error => Err(error)
  }
  @json.json_inspect(result, content={ "Err": ["Failure", "Err"] })
  @json.json_inspect(log, content=["task #1 cancelled with Cancelled"])
}

///|
async test "any with allow_failure" {
  let log = []
  let result = @async.any(
    [
      async fn() {
        @async.sleep(300)
        log.push("task #1 failing")
        raise Err
      },
      async fn() {
        @async.sleep(150)
        log.push("task #2 failing")
        raise Failure::Failure("fail")
      },
      async fn() {
        @async.sleep(450)
        log.push("task #3 completed")
        2
      },
    ],
    allow_failure=true,
  )
  @json.json_inspect(log, content=[
    "task #2 failing", "task #1 failing", "task #3 completed",
  ])
  @json.json_inspect(result, content=2)
}

///|
async test "any with allow_failure all fail" {
  let log = []
  let result = Ok(
    @async.any(
      [
        async fn() -> Int32 {
          @async.sleep(300)
          log.push("task #1 failing")
          raise Err
        },
        async fn() {
          @async.sleep(150)
          log.push("task #2 failing")
          raise Failure::Failure("fail")
        },
      ],
      allow_failure=true,
    ),
  ) catch {
    error => Err(error)
  }
  @json.json_inspect(log, content=["task #2 failing", "task #1 failing"])
  @debug.debug_inspect(
    result,
    content=(
      #|Err(<moonbitlang/async_blackbox_test.Err.Err: ...>)
    ),
  )
}

///|
async test "any single task" {
  let result = @async.any([fn() { 42 }])
  @json.json_inspect(result, content=42)
}

///|
async test "any empty fails" {
  let message : String = try {
    let _ : Unit = @async.any([])
    ""
  } catch {
    Failure(message) => message
    error => raise error
  }
  assert_true(message.has_suffix("FAILED: no tasks provided to any()"))
}

///|
#warnings("-fragile_catch_all")
async test "any cancelled" {
  let log = []
  async fn task(idx : Int32, sleep_time : Int32) -> Int32 {
    @async.sleep(sleep_time) catch {
      err => {
        log.push("task #\{idx} cancelled with \{err}")
        raise err
      }
    }
    log.push("task #\{idx} completed")
    idx
  }

  let result = @async.with_timeout_opt(200, () => {
    @async.any([() => task(1, 400), () => task(2, 400)])
  })
  @debug.debug_inspect(result, content="None")
  @json.json_inspect(log, content=[
    "task #1 cancelled with Cancelled", "task #2 cancelled with Cancelled",
  ])
}
