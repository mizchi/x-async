// sandbox_async example: Demonstrates sandbox async operations
//
// Run with:
//   cd examples && moon run --target native sandbox

///|
async fn demo_sandbox_fs() -> Unit {
  println("=== Sandbox FileSystem Demo ===")

  let ctx = @sandbox_async.SandboxContext::new()

  // Write a file
  ctx.write_text("/hello.txt", "Hello, Sandbox World!")
  println("Created /hello.txt")

  // Read it back
  let content = ctx.read_text("/hello.txt")
  println("Content: \{content}")

  // Create directory and files
  ctx.mkdir("/data")
  ctx.write_text("/data/config.json", "{\"version\": 1}")
  ctx.write_text("/data/readme.md", "# Data Directory")

  // List directory
  let entries = ctx.readdir("/data")
  println("\n/data/ contains:")
  for entry in entries {
    println("  - \{entry.name}")
  }

  // Check existence
  let exists1 = ctx.exists("/hello.txt")
  let exists2 = ctx.exists("/missing.txt")
  println("\n/hello.txt exists: \{exists1}")
  println("/missing.txt exists: \{exists2}")
}

///|
async fn demo_channel() -> Unit {
  println("\n=== Channel Demo (Producer-Consumer) ===")

  let (sender, receiver) : (@sandbox_async.Sender[String], @sandbox_async.Receiver[String]) = @sandbox_async.new_channel()

  // Producer
  let _ = @sandbox_async.spawn(async fn() {
    for i in 0..<5 {
      let msg = "Message \{i}"
      sender.send(msg) |> ignore
      println("Sent: \{msg}")
    }
    sender.close()
    println("Producer closed")
  })

  // Consumer
  while true {
    match receiver.recv() {
      Some(msg) => println("Received: \{msg}")
      None => {
        println("Channel closed, consumer done")
        break
      }
    }
  }
}

///|
async fn demo_future() -> Unit {
  println("\n=== Future Demo ===")

  let (reader, writer) : (@sandbox_async.FutureRead[Int], @sandbox_async.FutureWrite[Int]) = @sandbox_async.new_future()

  // Resolve in background
  let _ = @sandbox_async.spawn(async fn() {
    @async.sleep(10)
    println("Resolving future with value 42")
    let _ = writer.resolve(42)
  })

  // Wait for result
  println("Waiting for future...")
  let value : Int = reader.await_()
  println("Future resolved with: \{value}")
}

///|
async fn demo_byte_stream() -> Unit {
  println("\n=== ByteStream Demo ===")

  let (reader, writer) = @sandbox_async.new_byte_stream()

  // Writer task
  let _ = @sandbox_async.spawn(async fn() {
    let _ = writer.write(b"Hello, ")
    let _ = writer.write(b"Stream!")
    writer.close()
    println("Writer closed")
  })

  // Reader task - collect chunks
  let chunks : Array[Bytes] = []
  while true {
    let chunk = reader.read()
    if chunk.length() == 0 {
      break
    }
    println("Read \{chunk.length()} bytes")
    chunks.push(chunk)
  }

  let mut total_len = 0
  for chunk in chunks {
    total_len = total_len + chunk.length()
  }
  println("Total received: \{total_len} bytes")
}

///|
async fn demo_timeout() -> Unit {
  println("\n=== Timeout Demo ===")

  // Success case
  let result = @sandbox_async.with_timeout(1000, async fn() {
    @async.sleep(10)
    "Fast task completed"
  })
  match result {
    Ok(msg) => println("Success: \{msg}")
    Err(_) => println("Timeout error")
  }

  println("Timeout demo complete")
}

///|
async fn demo_wait_all() -> Unit {
  println("\n=== Wait All Demo ===")

  let (r1, w1) : (@sandbox_async.FutureRead[Int], @sandbox_async.FutureWrite[Int]) = @sandbox_async.new_future()
  let (r2, w2) : (@sandbox_async.FutureRead[Int], @sandbox_async.FutureWrite[Int]) = @sandbox_async.new_future()

  // Resolve futures in background
  let _ = @sandbox_async.spawn(async fn() {
    @async.sleep(20)
    let _ = w1.resolve(1)
    println("Future 1 resolved")
  })

  let _ = @sandbox_async.spawn(async fn() {
    @async.sleep(10)
    let _ = w2.resolve(2)
    println("Future 2 resolved")
  })

  // Wait for all
  println("Waiting for all futures...")
  let waitables = [r1.as_waitable(), r2.as_waitable()]
  @sandbox_async.wait_all(waitables)
  println("All futures ready!")
}

///|
async fn run() -> Unit {
  println("========================================")
  println("   sandbox_async Demo")
  println("========================================\n")

  demo_sandbox_fs()
  demo_channel()
  demo_future()
  demo_byte_stream()
  demo_timeout()
  demo_wait_all()

  println("\n=== All Demos Complete ===")
}

///|
fn main {
  @async.run_async_main(run)
}
