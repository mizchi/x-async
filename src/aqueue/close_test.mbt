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
async test "put after closed" {
  let q = @aqueue.new(kind=Unbounded)
  q.close()
  @debug.debug_inspect(
    Ok(q.put(42)) catch {
      error => Err(error)
    },
    content=(
      #|Err(<moonbitlang/async/aqueue.QueueAlreadyClosed.QueueAlreadyClosed: ...>)
    ),
  )
  @debug.debug_inspect(
    Ok(q.try_put(42)) catch {
      error => Err(error)
    },
    content=(
      #|Err(<moonbitlang/async/aqueue.QueueAlreadyClosed.QueueAlreadyClosed: ...>)
    ),
  )
}

///|
async test "get after closed" {
  let q = @aqueue.new(kind=Unbounded)
  q.put(42)
  q.close()
  @debug.debug_inspect(
    Ok(q.get()) catch {
      error => Err(error)
    },
    content="Ok(42)",
  )
  @debug.debug_inspect(
    Ok(q.get()) catch {
      error => Err(error)
    },
    content=(
      #|Err(<moonbitlang/async/aqueue.QueueAlreadyClosed.QueueAlreadyClosed: ...>)
    ),
  )
}

///|
async test "try_get after closed" {
  let q = @aqueue.new(kind=Unbounded)
  q.put(42)
  q.close()
  @debug.debug_inspect(
    Ok(q.try_get()) catch {
      error => Err(error)
    },
    content="Ok(Some(42))",
  )
  @debug.debug_inspect(
    Ok(q.try_get()) catch {
      error => Err(error)
    },
    content=(
      #|Err(<moonbitlang/async/aqueue.QueueAlreadyClosed.QueueAlreadyClosed: ...>)
    ),
  )
}

///|
async test "get after hard close" {
  let q = @aqueue.new(kind=Unbounded)
  q.put(42)
  q.close(clear=true)
  @debug.debug_inspect(
    Ok(q.get()) catch {
      error => Err(error)
    },
    content=(
      #|Err(<moonbitlang/async/aqueue.QueueAlreadyClosed.QueueAlreadyClosed: ...>)
    ),
  )
}

///|
async test "try_get after hard close" {
  let q = @aqueue.new(kind=Unbounded)
  q.put(42)
  q.close(clear=true)
  @debug.debug_inspect(
    Ok(q.try_get()) catch {
      error => Err(error)
    },
    content=(
      #|Err(<moonbitlang/async/aqueue.QueueAlreadyClosed.QueueAlreadyClosed: ...>)
    ),
  )
}

///|
async test "close with blocking put" {
  let q = @aqueue.new(kind=Blocking(1))
  q.put(1)
  @async.with_task_group(group => {
    let start = @async.now()
    group.spawn_bg(() => {
      @async.sleep(200)
      q.close()
    })
    @debug.debug_inspect(
      Ok(q.put(2)) catch {
        error => Err(error)
      },
      content=(
        #|Err(<moonbitlang/async/aqueue.QueueAlreadyClosed.QueueAlreadyClosed: ...>)
      ),
    )
    let now = @async.now()
    let duration = (now + 10 - start) / 200
    inspect(
      duration,
      content=(
        #|1
      ),
    )
  })
}

///|
async test "close with blocking get" {
  let q : @aqueue.Queue[Int32] = @aqueue.new(kind=Unbounded)
  @async.with_task_group(group => {
    let start = @async.now()
    group.spawn_bg(() => {
      @async.sleep(200)
      q.close()
    })
    @debug.debug_inspect(
      Ok(q.get()) catch {
        error => Err(error)
      },
      content=(
        #|Err(<moonbitlang/async/aqueue.QueueAlreadyClosed.QueueAlreadyClosed: ...>)
      ),
    )
    let now = @async.now()
    let duration = (now + 10 - start) / 200
    inspect(
      duration,
      content=(
        #|1
      ),
    )
  })
}
