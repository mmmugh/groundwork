# Copyright 2026 Groundwork contributors.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# machine.sh: one record of the runner the browser tests run on (cores, memory, load), printed before and after them, so a
# slow week can be told apart from a slow machine. It prints only, and never fails the job.
#   bash ci/machine.sh
case "$(uname -s)" in
  Darwin)
    echo "machine: $(sysctl -n machdep.cpu.brand_string), $(sysctl -n hw.ncpu) cores, $(( $(sysctl -n hw.memsize) / 1048576 )) MiB"
    memory_pressure 2>/dev/null | tail -1 ;;
  Linux)
    echo "machine: $(lscpu | sed -n 's/^Model name: *//p' | head -1), $(nproc) cores"
    free -m ;;
esac
echo "load: $(uptime)"
exit 0
