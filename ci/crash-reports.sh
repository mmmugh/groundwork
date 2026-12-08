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

# crash-reports.sh: after a failed weekly job on a Mac, copies the reports macOS wrote when a process crashed or was
# killed for memory (a JetsamEvent) into one folder, for the workflow to keep with the run, and lists them in the log
# with each one's process and kind, so the log alone says whether WebKit crashed or the system killed it (D131).
#   bash ci/crash-reports.sh <out> [<reports folder>...]   (default: the user's and the system's DiagnosticReports)
out=${1:?usage: bash ci/crash-reports.sh <out> [<reports folder>...]}; shift
[ $# -gt 0 ] || set -- "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports
mkdir -p "$out"
for d in "$@"; do
  [ -d "$d" ] || continue
  # The system's folder is root's: sudo reads it on the runner, where sudo needs no password; elsewhere a folder the
  # user can read is copied without it.
  if [ -r "$d" ]; then cp -p "$d"/*.ips "$d"/*.crash "$out"/ 2>/dev/null
  else sudo -n cp -p "$d"/*.ips "$d"/*.crash "$out"/ 2>/dev/null; sudo -n chown "$(id -u)" "$out"/* 2>/dev/null; fi
done
n=0
for f in "$out"/*; do
  [ -f "$f" ] || continue
  n=$((n + 1))
  # An .ips report's first line is JSON naming the process and the kind of report (bug_type 298 is a JetsamEvent).
  echo "crash report: $(basename "$f")  $(head -1 "$f" | sed -n 's/.*"app_name" *: *"\([^"]*\)".*/app=\1/p') $(head -1 "$f" | sed -n 's/.*"bug_type" *: *"\([^"]*\)".*/bug_type=\1/p')"
done
echo "crash reports: $n, in $out"
exit 0
