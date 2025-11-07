Get-Content ./.env | ForEach-Object {
    # Skip empty lines or comments
    if ($_ -match '^\s*(#|$)' ) { return }

    # Use a regex to capture key=value, ignoring surrounding quotes and comments
    if ($_ -match '^\s*([^=]+?)\s*=\s*(.*)$') {
        $key = $Matches[1].Trim()
        $value = $Matches[2].Trim().Trim('"').Trim("'") # Remove surrounding quotes
        
        # Set the environment variable
        Set-Item -Path Env: -Name $key -Value $value
        Write-Host "Loaded environment variable: $($key)" -ForegroundColor Green
    }
}