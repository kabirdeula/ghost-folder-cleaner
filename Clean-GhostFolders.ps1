# Clean-GhostFolders.ps1
# This script finds and removes ghost folders (with trailing spaces or dots)

$drive = "D:\" # Change this if needed

Write-Host "Scanning $drive for ghost folders..." -ForegroundColor Cyan

# Find ghost folders
$ghosts = Get-ChildItem -LiteralPath "\\?\$drive" | Where-Object {
    $_.Name -match '\s+$' -or $_.Name -match '\.+$'
} 

if($ghosts.Count -eq 0){
    Write-Host "No ghost folders found ✅" -ForegroundColor Green
    exit
}

Write-Host "`nFound the following ghost folders:" - ForegroundColor Yellow
$ghosts | ForEach-Object { Write-Host " - $($_.Name)" -ForegroundColor Magenta }

# Ask for confirmation
$confirmation = Read-Host "`nDo you want to delete these folders? (Y/N)"

if ($confirmation -match '^[Yy]$') {
    foreach ($folder in $ghosts) {
        $fullPath = "\\?\$drive$($folder.Name)"
        Write-Host "Deleting ghost folder -> '$($folder.Name)'" -ForegroundColor Red
        try {
            Remove-Item -LiteralPath $fullPath -Recurse -Force -ErrorAction Stop
            Write-Host "Deleted successfully: $($folder.Name)" -ForegroundColor Green
        } catch {
            Write-Host "Failed to delete: $($folder.Name) - $($_.Exception.Message)" -ForegroundColor Yellow
        }
    }
} else {
    Write-Host "Deletion cancelled. No folders were removed." -ForegroundColor Cyan
}