async test "future: basic resolve and await" {
  let (reader, writer) = @sandbox_async.new_future()

  // Spawn resolver
  let _ = @coroutine.spawn(async fn() {
    let _ = writer.resolve(42)
  })

  // Await
  let value : Int = reader.await()
  assert_eq!(value, 42)
}

async test "future: multiple awaiters" {
  let (reader, writer) = @sandbox_async.new_future()

  let results : Array[Int] = []

  // Spawn multiple awaiters
  let _ = @coroutine.spawn(async fn() {
    let v : Int = reader.await()
    results.push(v)
  })

  let _ = @coroutine.spawn(async fn() {
    let v : Int = reader.await()
    results.push(v)
  })

  // Resolve
  let _ = @coroutine.spawn(async fn() {
    @async.sleep(0)
    let _ = writer.resolve(100)
  })

  // Wait for all
  @async.sleep(10)

  assert_eq!(results.length(), 2)
  assert_eq!(results[0], 100)
  assert_eq!(results[1], 100)
}

test "future: poll pending" {
  let (reader, _writer) : (@sandbox_async.FutureRead[Int], @sandbox_async.FutureWrite[Int]) = @sandbox_async.new_future()

  assert_true!(reader.is_pending())
  assert_true!(reader.poll() is None)
}

test "future: poll resolved" {
  let (reader, writer) : (@sandbox_async.FutureRead[Int], @sandbox_async.FutureWrite[Int]) = @sandbox_async.new_future()

  let _ = writer.resolve(42)

  assert_false!(reader.is_pending())
  assert_true!(reader.is_done())

  match reader.poll() {
    Some(Some(v)) => assert_eq!(v, 42)
    _ => panic()
  }
}

test "future: cannot resolve twice" {
  let (_reader, writer) : (@sandbox_async.FutureRead[Int], @sandbox_async.FutureWrite[Int]) = @sandbox_async.new_future()

  assert_true!(writer.resolve(1))
  assert_false!(writer.resolve(2))  // Should fail
}
