# Define the necessary parameters
$organization = "${adourl}"
$project = "${project}"
$workload = "${workload}"

# Define the necessary parameters
$repourl = [uri](git config --get remote.origin.url)
$organization = "$($repourl.Scheme)://$($repourl.DnsSafeHost)/$($repourl.LocalPath.split("/")[1])/"
$project = "$($repourl.LocalPath.split("/")[2])"
$workload = "$($repourl.LocalPath.split("/")[2])"

$tokenResponse = az account get-access-token --resource "499b84ac-1321-427f-aa17-267ca6975798" --query "{accessToken:accessToken}" -o "json"
$bearer = ($tokenResponse | ConvertFrom-Json).accessToken
$httHeaders =
@{
    Authorization = "Bearer $($bearer)" 
}
$getVarGroupsApiUri = "$($organization)/$($project)/_apis/distributedtask/variablegroups?api-version=6.1-preview.2"
try {
    $varGroupsResponse = Invoke-RestMethod -Uri $getVarGroupsApiUri -Headers $httHeaders -ContentType "application/json"
}
catch {
    write-host -ForegroundColor Red "Error retrieving environments.  Are you working from a vended project ?"
    Exit
}
$groups = ($varGroupsResponse.value | Where-Object { ($_.name).StartsWith("vend-global") }).name 
if ($groups.count -gt 1) {
    # Present a menu for selecting the workloads available within this project.
    Write-Host "====== Select Workload within LZ ======"
    for ($i = 0 ; $i -lt $groups.count ; $i++) {
        Write-Host "[$i] : $($groups[$i])"
    }
    Write-Host "[q] : Quit."
    do {
        $selection = Read-Host "Selection: "
        if ($selection -eq "q") {
            break
        }
        try {
            $workload = $groups[$selection].replace("vend-global-","")
            break
        }
        catch {
            write-host "Invalid option"
        }
        pause
    } until ($selection -eq 'q')
    if ($selection -eq "q") {
        Exit
    }
}
else {
    $workload = $groups.replace("vend-global-","")
}

$getVarGroupNameApiUri = "$($organization)/$($project)/_apis/distributedtask/variablegroups?groupName=vend-global-$($workload)&api-version=6.1-preview.2"
try {
    $varGroupsResponse = Invoke-RestMethod -Uri $getVarGroupNameApiUri -Headers $httHeaders -ContentType "application/json"
}
catch {
    write-host -ForegroundColor Red "Error retrieving environments.  Are you working from a vended project ?"
    Exit
}
$environments = $varGroupsResponse.value.variables.TF_VAR_ENVIRONMENTS.value # | Get-Member -MemberType NoteProperty # | Select -ExpandProperty Name

Write-Host "====== Select LZ/Workload Environment ======"
for ($i = 0 ; $i -lt $environments.split(",").count ; $i++) {
    Write-Host "[$i] : $($environments.split(",")[$i])"
}
Write-Host "[q] : Quit."

do {
    $selection = Read-Host "Selection: "
    if ($selection -eq "q") {
        break
    }
    try {
        $env = $environments.split(",")[$selection]
        break
    }
    catch {
        write-host "Invalid option"
    }
    pause
} until ($selection -eq 'q')
if ($selection -eq "q") {
    Exit
}

if ($env) {
    write-host "Rigging environment for $env"

    "# Rigged TFVars" | Set-Content -path "$($PSScriptRoot)\..\terraform.tfvars"

    $varGroupsResponse.value.variables | ForEach-Object {
        $_.psobject.properties | ForEach-Object {
            if (($_.name).StartsWith("TF_VAR_")) {
                $varname = $_.name.Substring(7).ToUpper()
                $varvalue = $_.value.value
                $numvarvalue = $null
                if ( [double]::TryParse($varvalue, [ref]$numvarvalue) ) {
                    "$($varname)=$($varvalue)" | Add-Content -path "$($PSScriptRoot)\..\terraform.tfvars"
                }
                else {
                    # Escape strings for TF
                    if ($varvalue) { $strvalue = $varvalue.replace("`"", "\`"") }
                    "$($varname)=`"$($strvalue)`"" | Add-Content -path "$($PSScriptRoot)\..\terraform.tfvars"
                }
            }
        }
    }
    $envgetVarGroupNameApiUri = "$($organization)/$($project)/_apis/distributedtask/variablegroups?groupName=vend-$($workload)-$($env)&api-version=6.1-preview.2"
    $envvarGroupsResponse = Invoke-RestMethod -Uri $envgetVarGroupNameApiUri  -Headers $httHeaders -ContentType "application/json"
    $envvarGroupsResponse.value.variables | ForEach-Object {
        $_.psobject.properties | ForEach-Object {
            if (($_.name).StartsWith("TF_VAR_")) {
                $varname = $_.name.Substring(7).ToUpper()
                $varvalue = $_.value.value
                $numvarvalue = $null
                if ( [double]::TryParse($varvalue, [ref]$numvarvalue) ) {
                    "$($varname)=$($varvalue)" | Add-Content -path "$($PSScriptRoot)\..\terraform.tfvars"
                }
                else {
                    # Escape strings for TF
                    if ($varvalue) { $strvalue = $varvalue.replace("`"", "\`"") }
                    "$($varname)=`"$($strvalue)`"" | Add-Content -path "$($PSScriptRoot)\..\terraform.tfvars"
                }
            }
        }
    }
    # Construct the backend hcl file
    "subscription_id=`"$($envvarGroupsResponse.value.variables.TF_VAR_SUBSCRIPTION_ID.value)`" " | Add-Content -path "$($PSScriptRoot)\..\backend.hcl"
    "resource_group_name=`"$($envvarGroupsResponse.value.variables.resourcegroup.value)`" " | Add-Content -path "$($PSScriptRoot)\..\backend.hcl"
    "storage_account_name=`"$($envvarGroupsResponse.value.variables.storageaccount.value)`" " | Add-Content -path "$($PSScriptRoot)\..\backend.hcl"
    "container_name=`"$($workload)`" " | Add-Content -path "$($PSScriptRoot)\..\backend.hcl"
    "key=`"$($env).terraform.tfstate`" " | Add-Content -path "$($PSScriptRoot)\..\backend.hcl"


    write-host -ForegroundColor Green "Init terraform using: terraform init -backend-config=backend.hcl"
    write-host -ForegroundColor Green "Plan terraform using: terraform plan --var-file=vars-global.tfvars --var-file=vars-$($env).tfvars"
}

