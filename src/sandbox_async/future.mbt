/// Future - WASI 0.3 future<T> compatible single-value channel
///
/// Design notes:
/// - Single value: exactly one value is transferred
/// - Once resolved, the value can be read multiple times
/// - Async await blocks until value is available

/// Future state
pub(all) enum FutureState[T] {
  Pending
  Resolved(T)
  Failed(Error)
}

/// Internal shared state
pub struct FutureInner[T] {
  mut state : FutureState[T]
  waiters : Array[@coroutine.Coroutine]
}

/// Readable end of a Future (for awaiting)
pub struct FutureRead[T] {
  inner : FutureInner[T]
}

/// Writable end of a Future (for resolving)
pub struct FutureWrite[T] {
  inner : FutureInner[T]
}

/// Create a new (readable, writable) future pair
pub fn new_future[T]() -> (FutureRead[T], FutureWrite[T]) {
  let inner : FutureInner[T] = {
    state: Pending,
    waiters: [],
  }
  ({ inner, }, { inner, })
}

/// Await the future value. Blocks until resolved or failed.
pub async fn FutureRead::await[T](self : FutureRead[T]) -> T raise Error {
  while true {
    match self.inner.state {
      Resolved(value) => return value
      Failed(err) => raise err
      Pending => {
        self.inner.waiters.push(@coroutine.current_coroutine())
        @coroutine.suspend()
      }
    }
  }
  // Unreachable
  panic()
}

/// Check if the future is resolved without blocking
pub fn FutureRead::poll[T](self : FutureRead[T]) -> T?? {
  match self.inner.state {
    Resolved(value) => Some(Some(value))
    Failed(_) => Some(None)  // Failed, but caller needs to await for error
    Pending => None
  }
}

/// Check if future is pending
pub fn FutureRead::is_pending[T](self : FutureRead[T]) -> Bool {
  self.inner.state is Pending
}

/// Check if future is resolved (success or failure)
pub fn FutureRead::is_done[T](self : FutureRead[T]) -> Bool {
  not(self.inner.state is Pending)
}

/// Resolve the future with a value
pub fn FutureWrite::resolve[T](self : FutureWrite[T], value : T) -> Bool {
  match self.inner.state {
    Pending => {
      self.inner.state = Resolved(value)
      // Wake all waiters
      for coro in self.inner.waiters {
        coro.wake()
      }
      self.inner.waiters.clear()
      true
    }
    _ => false  // Already resolved or failed
  }
}

/// Fail the future with an error
pub fn FutureWrite::fail[T](self : FutureWrite[T], err : Error) -> Bool {
  match self.inner.state {
    Pending => {
      self.inner.state = Failed(err)
      // Wake all waiters
      for coro in self.inner.waiters {
        coro.wake()
      }
      self.inner.waiters.clear()
      true
    }
    _ => false
  }
}

/// Check if future is still writable (pending)
pub fn FutureWrite::is_pending[T](self : FutureWrite[T]) -> Bool {
  self.inner.state is Pending
}
