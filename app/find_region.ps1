$regions = Get-AzLocation |
    Where-Object { $_.Providers -contains "Microsoft.Compute" } |
    Select-Object -ExpandProperty Location |
    Sort-Object -Unique

$availableRegions = @()

foreach ($region in $regions) {
    Write-Host "Checking $region..."

    try {
        $sku = Get-AzComputeResourceSku -Location $region -ErrorAction Stop |
            Where-Object {
                $_.Name -eq "Standard_B1s" -and
                $_.ResourceType -eq "virtualMachines"
            }

        if ($sku -and $sku.Restrictions.Type -notcontains "Location") {
            Write-Host "$region : Available" -ForegroundColor Green
            $availableRegions += $region
        } else {
            Write-Host "$region : Unavailable" -ForegroundColor Red
        }
    } catch {
        Write-Host "$region : Request failed" -ForegroundColor Yellow
    }
}

Write-Host "`nAvailable regions:" -ForegroundColor Cyan
$availableRegions