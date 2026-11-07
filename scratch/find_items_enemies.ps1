$files = Get-ChildItem -Path .\rooms -Filter *.asm
foreach ($f in $files) {
    $room = $f.BaseName
    $items = Select-String -Path 'inc/items.asm' -Pattern ("RoomsListTable\." + $room + "Layout")
    if ($items) {
        $enemies = Select-String -Path $f.FullName -Pattern "Enemy\d:\s+DEFB\s+[^\r\n]+"
        $activeEnemies = @()
        foreach ($e in $enemies) {
            if ($e.Line -notmatch "DEFB 0, 0, 0, 0, 0") {
                $activeEnemies += $e.Line.Trim()
            }
        }
        if ($activeEnemies.Count -gt 0) {
            Write-Output "=== Room: $room ==="
            foreach ($it in $items) { Write-Output ("  ITEM: " + $it.Line.Trim()) }
            foreach ($en in $activeEnemies) { Write-Output ("  ENEMY: " + $en) }
        }
    }
}
