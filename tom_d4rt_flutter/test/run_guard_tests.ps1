#!/usr/bin/env pwsh
# The fast, transport-free guards for tom_d4rt_flutter — Windows (PowerShell /
# pwsh) flavour of run_guard_tests.sh. macOS / Linux users: run_guard_tests.sh.
#
# SCE198. Same checks and order as the .sh: this package's own guards, then the
# PAIR guards, which live in tom_d4rt_flutter_ast because their subject spans
# both twins and are reached through that package's runner with --pair. Kept in
# step with the .sh by scd142's F-SCE197-1.
#
# Exit code 0 when every check passed, 1 otherwise.

$ErrorActionPreference = 'Continue'
Set-Location (Join-Path $PSScriptRoot '..')

$script:status = 0

function run([string]$Label, [scriptblock]$Command) {
  Write-Host -NoNewline "$Label ... "
  $out = & $Command 2>&1 | Out-String
  if ($LASTEXITCODE -eq 0) {
    Write-Host 'ok'
  } else {
    Write-Host 'FAILED'
    foreach ($line in ($out -split "`r?`n")) { Write-Host "    $line" }
    $script:status = 1
  }
}

run 'bridged enums resolve to themselves' { flutter test test/scd133_registry_enum_resolution_test.dart }
run 'no bridged name covers two native classes' { flutter test test/scd195_registry_collision_test.dart }
run 'bridge registration is pooled (step #19)' { flutter test test/registration_skip_test.dart }
run 'precise bridge match beats fuzzy prefix' { flutter test test/mapped_iterable_resolution_test.dart }
run 'script Diagnosticable classes run on their proxy' { flutter test test/ghissues25_diagnosticable_proxy_test.dart }
run 'super.m() on a hand-written receiver runs once' { flutter test test/ghissues35_hand_written_receiver_test.dart }
run "a proxied override's list reaches native code typed" { flutter test test/ghissues38_proxy_list_return_test.dart }
run 'an unimported bridged name stays undefined' { flutter test test/ghfeatures2_sub_package_barrel_test.dart }
run 'name-keyed dispatch reads nullable and nested type arguments' { flutter test test/ghissues42_type_arg_names_test.dart }
run 'bridged void callbacks leave no timer pending' { flutter test test/cbtimer1_bridged_callback_no_pending_timer_test.dart }
run 'a script delegate''s and clipper''s values reach native code' { flutter test test/addtestext5_proxy_value_unwrap_test.dart }
run 'a script RouterDelegate''s overrides reach native code' { flutter test test/addtestext32_router_delegate_proxy_forwarding_test.dart }
run 'no bridge file above the GitHub size budget' { flutter test test/relaxsize1_bridge_file_size_test.dart }
run 'the committed bridges match the generator' { flutter test test/bridges_fresh_test.dart }

Write-Host ''
& (Join-Path $PSScriptRoot '../../tom_d4rt_flutter_ast/test/run_guard_tests.ps1') --pair
if ($LASTEXITCODE -ne 0) { $script:status = 1 }
Set-Location (Join-Path $PSScriptRoot '..')

if ($script:status -eq 0) {
  Write-Host 'all guards passed'
} else {
  Write-Host 'one or more guards FAILED'
}
exit $script:status
