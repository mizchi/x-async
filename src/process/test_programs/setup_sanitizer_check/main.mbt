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
#cfg(platform="windows")
let sanitizer_flags = "/Z7 /fsanitize=address"

///|
#cfg(not(platform="windows"))
let sanitizer_flags = "-fsanitize=address -g -fno-omit-frame-pointer"

///|
fn add_sanitizer_options(content : String) -> String {
  let options_header = "options("
  let sanitizer_options =
    $|  // AddressSanitizer flags for the CI test build.
    $|  link: {
    $|    "native": {
    $|      "cc-flags": "\{sanitizer_flags}",
    $|      "stub-cc-flags": "\{sanitizer_flags}",
    $|    },
    $|  },
    $|
  if content.contains("// AddressSanitizer flags for the CI test build.") {
    return content
  }
  if content.find(options_header) is Some(index) {
    let after_header = index + options_header.length()
    content[:after_header].to_owned() +
    "\n" +
    sanitizer_options +
    content[after_header:].to_owned()
  } else {
    content + "\n" + options_header + "\n" + sanitizer_options + ")\n"
  }
}

///|
async fn main {
  fn exclude(path : String) {
    path.has_suffix("/_build") ||
    path.has_suffix("/target") ||
    // This program tests running with a nearly empty environment.
    path == "src/process/test_programs/dump_env"
  }

  for directory in ["src", "examples"] {
    @fs.walk(directory, exclude~, (path, files) => {
      if files.contains("moon.pkg") {
        let full_path = "\{path}/moon.pkg"
        let original = @fs.read_file(full_path).text()
        let updated = add_sanitizer_options(original)
        if updated != original {
          @fs.write_file(full_path, updated)
        }
      }
    })
  }
}
