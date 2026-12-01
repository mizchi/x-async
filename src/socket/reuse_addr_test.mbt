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
async test "reuse addr" {
  let first = @socket.TcpServer::new(
    @socket.Addr::parse("127.0.0.1:0"),
    reuse_addr=true,
  )
  let addr = first.addr()
  async fn exchange(server : @socket.TcpServer) {
    defer server.close()
    @async.with_task_group(group => {
      group.spawn_bg(() => {
        let (conn, _) = server.accept()
        defer conn.close()
        conn.write("abcd")
      })
      let conn = @socket.Tcp::connect(addr)
      defer conn.close()
      inspect(conn.read_all().text(), content="abcd")
    })
  }
  exchange(first)
  exchange(@socket.TcpServer::new(addr, reuse_addr=true))
}
