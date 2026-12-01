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
test "resolve_url" {
  @debug.debug_inspect(
    Ok(resolve_url("http://www.example.org")) catch {
      error => Err(error)
    },
    content=(
      #|Ok((Http, 80, "www.example.org", "/"))
    ),
  )
  @debug.debug_inspect(
    Ok(resolve_url("http://www.example.org/path/to")) catch {
      error => Err(error)
    },
    content=(
      #|Ok((Http, 80, "www.example.org", "/path/to"))
    ),
  )
  @debug.debug_inspect(
    Ok(resolve_url("https://www.example.org/path/to?search=q")) catch {
      error => Err(error)
    },
    content=(
      #|Ok((Https, 443, "www.example.org", "/path/to?search=q"))
    ),
  )
  @debug.debug_inspect(
    Ok(resolve_url("ftp://www.example.org")) catch {
      error => Err(error)
    },
    content=(
      #|Err(<moonbitlang/async/http.URIParseError.UnsupportedProtocol: ...>)
    ),
  )
  @debug.debug_inspect(
    Ok(resolve_url("http://www.example.org:10042")) catch {
      error => Err(error)
    },
    content=(
      #|Ok((Http, 10042, "www.example.org", "/"))
    ),
  )
  @debug.debug_inspect(
    Ok(resolve_url("http://www.example.org:10042/path")) catch {
      error => Err(error)
    },
    content=(
      #|Ok((Http, 10042, "www.example.org", "/path"))
    ),
  )
  for url in ["http://www.example.org:0", "http://www.example.org:100042"] {
    let result = Ok(resolve_url(url)) catch { error => Err(error) }
    assert_true(result is Err(URIParseError::InvalidFormat))
  }
}
