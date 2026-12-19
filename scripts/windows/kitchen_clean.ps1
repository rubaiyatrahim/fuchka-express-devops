$ErrorActionPreference = "Stop"
Write-Output "=== Windows Kitchen Maintenance ==="
Write-Output "Host: $env:COMPUTERNAME | User: $env:USERNAME | Date: $(Get-Date)"

Write-Output "--- Disk Usage ---"
Get-PSDrive -PSProvider FileSystem |
  Select-Object Name, @{N="UsedGB";E={[math]::Round($_.Used/1GB,2)}}, @{N="FreeGB";E={[math]::Round($_.Free/1GB,2)}} |
  Format-Table -AutoSize

Write-Output "--- Top 10 Running Services ---"
Get-Service |
  Where-Object { $_.Status -eq 'Running' } |
  Select-Object -First 10 Name, DisplayName, Status |
  Format-Table -AutoSize

Write-Output "--- Cleaning Temp Folder ---"
$before = (Get-ChildItem -Path $env:TEMP -Force -ErrorAction SilentlyContinue | Measure-Object).Count
Get-ChildItem -Path $env:TEMP -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
Write-Output "Windows Temp cleanup completed (items scanned: $before)."
