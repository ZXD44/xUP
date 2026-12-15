
function Find-App($Name) {
    Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
}

function Refresh-InstallerPath {
    $paths = @($env:Path -split ';')
    foreach ($scope in @('Machine','User')) {
        $value = [Environment]::GetEnvironmentVariable('Path',$scope)
        if ($value) { $paths += [Environment]::ExpandEnvironmentVariables($value) -split ';' }
    }
    if ($env:APPDATA) { $paths += Join-Path $env:APPDATA 'npm' }
    $env:Path = ($paths | Where-Object { $_ } | Select-Object -Unique) -join ';'
}

function Invoke-Native($Exe, [string[]]$Arguments) {
    if ($Target -eq 'WSL' -and $Exe -ne 'wsl.exe') {
        $Arguments = @('-d',$script:wslDistro,'--cd','~','--exec',$Exe) + $Arguments
        $Exe = 'wsl.exe'
    }
    $command = Find-App $Exe
    if (!$command) { return [pscustomobject]@{code=127; output=''} }
    $ErrorActionPreference = 'Continue'
    $PSNativeCommandUseErrorActionPreference = $false
    $output = (& $command.Source @Arguments 2>&1 | Out-String) -replace '\x00',''
    [pscustomobject]@{code=$LASTEXITCODE; output=$output}
}

function Initialize-Wsl {
    $result = Invoke-Native 'wsl.exe' @('--list','--verbose')
    if ($result.code -ne 0) { throw 'WSL is unavailable. Use InstallWsl, then initialize the distribution.' }
    $distros = @(
        foreach ($line in $result.output -split '\r?\n') {
            if ($line -match '^\s*(?<default>\*)?\s*(?<name>[A-Za-z0-9._-]+)\s+.+?\s+2\s*$') {
                [pscustomobject]@{name=$Matches.name; default=($Matches.default -eq '*')}
            }
        }
    )
    if ($Distro) {
        if ($Distro -notin @($distros | ForEach-Object name)) { throw "WSL2 distribution not found: $Distro" }
        $script:wslDistro = $Distro
    } else {
        $script:wslDistro = ($distros | Where-Object default | Select-Object -First 1).name
        if (!$script:wslDistro) { throw 'Select a WSL2 distribution with -Distro.' }
    }
}

function Get-Provider($Package) {
    if ($Package.architecture -eq 'x64' -and $env:PROCESSOR_ARCHITECTURE -ne 'AMD64' -and $env:PROCESSOR_ARCHITEW6432 -ne 'AMD64') { return }
    if ($Target -eq 'Windows') { $Package.windows } else { $Package.wsl }
}

function Get-NpmCommand {
    if ($Target -eq 'Windows') { 'npm.cmd' } else { 'npm' }
}

function Get-PackageDependencies($Package) {
    if ($Target -eq 'WSL' -and $Package.wslDependencies) { return $Package.wslDependencies }
    $Package.dependencies
}

function Get-PackageState($Package, [switch]$Offline) {
    $provider = Get-Provider $Package
    $status = if ($provider) { 'Missing' } else { 'Manual' }
    $version = ''
    if (!$Offline -and !$provider -and $Target -eq 'Windows' -and $Package.extensionId) {
        $response=Invoke-Native code @('--list-extensions','--show-versions')
        if ($response.code -eq 0 -and $response.output -match ('(?m)^'+[regex]::Escape($Package.extensionId)+'@([^\r\n]+)')) { $version=$Matches[1] }
    }
    if (!$Offline) {
        switch ($provider.kind) {
            winget {
                $argsList = @('list','--id',$provider.package,'--exact','--source','winget','--disable-interactivity')
                if ($Proxy) { $argsList += @('--proxy',$Proxy) }
                $result = Invoke-Native winget.exe $argsList
                if ($result.code -eq 0 -and $result.output -match ([regex]::Escape($provider.package)+'\s+(\S+)')) { $version=$Matches[1] }
                elseif ($result.code -ne -1978335212) { $status='Unknown' }
            }
            npm {
                $result = Invoke-Native (Get-NpmCommand) @('list','--global','--depth=0','--json','--ignore-scripts')
                try {
                    $deps = ($result.output | ConvertFrom-Json -ErrorAction Stop).dependencies
                    if ($deps) { $version=$deps.PSObject.Properties[$provider.package].Value.version }
                    if ($result.code -ne 0 -and !$version) { $status='Unknown' }
                } catch { $status='Unknown' }
            }
            apt {
                $fields = '$' + '{Status} $' + '{Version}'
                $result = Invoke-Native dpkg-query @('-W','-f',$fields,$provider.package)
                if ($result.code -eq 0 -and $result.output -match '^install ok installed\s+(\S+)') { $version=$Matches[1] }
                elseif ($result.code -notin @(0,1)) { $status='Unknown' }
            }
            'vscode-extension' {
                $result = Invoke-Native code @('--list-extensions','--show-versions')
                if ($result.code -eq 0 -and $result.output -match ('(?m)^'+[regex]::Escape($provider.package)+'@([^\r\n]+)')) { $version=$Matches[1] }
                elseif ($result.code -ne 0) { $status='Unknown' }
            }
        }
    }
    if ($version) { $status='Installed' }
    else {
        foreach ($name in $Package.commands) {
            if ($Target -eq 'Windows') {
                $cmd = Find-App $name
                if ($cmd -and !($name -in @('python','python3') -and $cmd.Source -like '*\WindowsApps\*')) {
                    $status='Detected'
                    if ($cmd.Source -like '*.exe') { $version=[Diagnostics.FileVersionInfo]::GetVersionInfo($cmd.Source).ProductVersion }
                    break
                }
            } elseif (!$Offline -and (Invoke-Native /usr/bin/which @($name)).code -eq 0) { $status='Detected'; break }
        }
        if ($Target -eq 'Windows' -and $status -ne 'Detected') {
            foreach ($candidate in $Package.detectPaths) {
                $path = [Environment]::ExpandEnvironmentVariables($candidate)
                if ([IO.File]::Exists($path)) { $status='Detected'; break }
            }
        }
        if ($Offline -and $Target -eq 'WSL') { $status='Unchecked' }
    }
    [pscustomobject]@{id=$Package.id; status=$status; version=$version; provider=$provider.kind; name=$Package.name}
}

function Get-PackagePlan([string[]]$Ids) {
    $visited=@{}
    $active=@{}
    function Visit([string]$Id) {
        if ($active.ContainsKey($Id)) { throw "Dependency cycle at $Id" }
        if ($visited.ContainsKey($Id)) { return }
        if (!$script:packages.Contains($Id)) { throw "Unknown package: $Id" }
        $active[$Id]=$true
        $package=$script:packages[$Id]
        foreach ($dependency in (Get-PackageDependencies $package)) { Visit $dependency }
        $active.Remove($Id)
        $visited[$Id]=$true
        $package
    }
    foreach ($id in $Ids) { Visit $id }
}

function Invoke-PackageProvider($Package, $Provider, [string]$Operation) {
    $id=$Provider.package
    $version=$Provider.version
    if ($id -notmatch '^(?:@[a-zA-Z0-9._-]+/)?[a-zA-Z0-9][a-zA-Z0-9.+_-]*$') { throw 'Invalid package identifier.' }
    if ($version -and $version -notmatch '^[0-9][a-zA-Z0-9.+:~-]*$') { throw 'Invalid package version.' }
    Push-Location -LiteralPath $StateRoot
    try {
        switch ($Provider.kind) {
            winget {
                $verb=@{Install='install';Update='upgrade';Repair='repair';Uninstall='uninstall';Stage='download'}[$Operation]
                $argsList=@($verb,'--id',$id,'--exact','--source','winget','--disable-interactivity','--accept-source-agreements')
                if ($Operation -in @('Install','Update','Stage')) { $argsList+='--accept-package-agreements' }
                if ($Operation -eq 'Install') { $argsList+='--no-upgrade' }
                if ($Operation -in @('Install','Update','Stage') -and $version) { $argsList+=@('--version',$version) }
                if ($Silent -and $Operation -ne 'Stage') { $argsList+='--silent' }
                if ($Operation -eq 'Stage') {
                    $download=Join-Path (Join-Path $StateRoot 'downloads') $Package.id
                    Assert-InstallerPlainPath $download
                    [void][IO.Directory]::CreateDirectory($download)
                    $argsList+=@('--download-directory',$download)
                }
                if ($Proxy) { $argsList+=@('--proxy',$Proxy) }
                Invoke-Native winget.exe $argsList
            }
            npm {
                $spec=if ($version) { "$id@$version" } else { $id }
                if (($Package.minNode -or $Package.minNodeVersion) -and $Operation -ne 'Uninstall') {
                    $node=Invoke-Native node @('--version')
                    $minimum=if ($Package.minNodeVersion) { [version]$Package.minNodeVersion } else { [version]"$($Package.minNode).0.0" }
                    if ($node.code -ne 0 -or $node.output -notmatch '^v(\d+\.\d+\.\d+)' -or [version]$Matches[1] -lt $minimum) {
                        throw "Node.js $minimum or newer is required."
                    }
                }
                $argsList=switch ($Operation) {
                    Uninstall { @('uninstall','--global',$id) }
                    Stage { @('cache','add',$spec) }
                    default { @('install','--global','--engine-strict',$spec) }
                }
                $argsList+=@('--ignore-scripts','--no-audit','--no-fund','--strict-ssl=true','--registry','https://registry.npmjs.org/')
                if ($Operation -eq 'Stage' -and $Target -eq 'Windows') {
                    $cache=Join-Path $StateRoot 'npm-cache'
                    Assert-InstallerPlainPath $cache
                    $argsList+=@('--cache',$cache)
                }
                if ($Proxy) { $argsList+=@('--proxy',$Proxy,'--https-proxy',$Proxy) }
                Invoke-Native (Get-NpmCommand) $argsList
            }
            apt {
                if ($Proxy) { throw 'Configure APT proxy inside WSL before using distro packages.' }
                if ($Operation -eq 'Uninstall') { throw "Review APT removals inside the distribution, including affected dependents: sudo apt-get remove $id" }
                if (!$script:aptReady) {
                    if ((Invoke-Native sudo @('-n','apt-get','update')).code -ne 0) {
                        throw 'APT index refresh failed. Verify APT sources and noninteractive sudo access in the selected distro.'
                    }
                    $script:aptReady=$true
                }
                $argsList=@('-n','apt-get','-y','--no-remove','install')
                if ($Operation -eq 'Repair') { $argsList+='--reinstall' }
                if ($Operation -eq 'Update') { $argsList+='--only-upgrade' }
                Invoke-Native sudo ($argsList+$id)
            }
            'vscode-extension' {
                if ($Proxy) { throw 'Configure the proxy in VS Code before installing extensions.' }
                $flag=if ($Operation -eq 'Uninstall') { '--uninstall-extension' } else { '--install-extension' }
                $argsList=@($flag,$id)
                if ($Operation -in @('Update','Repair')) { $argsList+='--force' }
                Invoke-Native code $argsList
            }
            default { throw "Unsupported provider: $($Provider.kind)" }
        }
    } finally { Pop-Location }
}

function Get-Receipt([string]$Id) {
    $script:ledger.entries | Where-Object { $_.id -eq $Id -and $_.target -eq $Target -and [string]$_.distro -eq [string]$script:wslDistro } | Select-Object -First 1
}

function Set-Receipt([string]$Id, [string]$Status, [string]$Version) {
    $current=Get-Receipt $Id
    $script:ledger.entries=@($script:ledger.entries | Where-Object { $_ -and $_ -ne $current })
    if ($Status) {
        $script:ledger.entries += [pscustomobject]@{id=$Id; target=$Target; distro=$script:wslDistro; status=$Status; version=$Version; changed=[DateTimeOffset]::Now.ToString('o')}
    }
    Save-InstallerLedger
}

function Invoke-PackagePlan([object[]]$Plan, [string]$Operation) {
    $failures=@{}
    $activity=if ($script:interactive) { $script:menuActions[$Operation] } else { "$Operation packages" }
    for ($index=0; $index -lt $Plan.Count; $index++) {
        $package=$Plan[$index]
        $id=$package.id
        $provider=Get-Provider $package
        Write-Progress -Activity $activity -Status $package.name -PercentComplete (100*$index/$Plan.Count)
        try {
            if ($package.optional -and !$IncludeOptional -and $Operation -in @('Install','Stage')) { "$id skipped (optional)"; continue }
            if ($Operation -eq 'Stage' -and $provider.kind -notin @('winget','npm')) { "$id skipped (no staging provider)"; continue }
            if ($DryRun) {
                $preview=Get-PackageState $package -Offline
                "$Operation $id [$($preview.status)] $($provider.package)"
                continue
            }
            if ($Operation -eq 'Install' -and @((Get-PackageDependencies $package) | Where-Object { $_ -and $failures.ContainsKey($_) }).Count) { throw 'A dependency failed.' }
            $receipt=Get-Receipt $id
            if ($Operation -ne 'Stage' -and $receipt.status -eq 'pending') {
                if ($Operation -eq 'Install' -and (Get-PackageState $package).status -eq 'Missing') { Set-Receipt $id '' '' }
                else { throw 'A prior install has uncertain ownership. Review it using the original package manager.' }
            }
            if ($Operation -in @('Update','Repair','Uninstall') -and $receipt.status -ne 'managed') { continue }
            $providerOperation=$Operation
            if ($Operation -ne 'Stage') {
                $before=Get-PackageState $package
                if ($Operation -eq 'Install' -and $before.status -in @('Installed','Detected')) { "$id already available"; continue }
                if ($before.status -eq 'Unknown') { throw 'Provider status is unavailable. Check the package manager and its source.' }
                if ($Operation -in @('Update','Repair') -and $before.status -eq 'Installed' -and $before.version -ne $receipt.version) {
                    throw 'Package version changed outside the installer. Review it using the original package manager.'
                }
                if ($Operation -eq 'Update' -and $provider.version -and $before.version -eq $provider.version) {
                    "$id already meets the catalog pin"; continue
                }
                if ($Operation -eq 'Uninstall') {
                    if ($before.status -eq 'Missing') { Set-Receipt $id '' ''; continue }
                    if ($before.status -ne 'Installed' -or $before.version -ne $receipt.version) { throw 'Installed identity or version changed. Review it in the original package manager.' }
                }
                if ($Operation -eq 'Repair' -and $before.status -eq 'Missing') { $providerOperation='Install' }
            }
            if (!$provider) { throw "No automated provider for this target. $($package.wslNotes) See $($package.source)" }
            if ($Operation -eq 'Install') { Set-Receipt $id 'pending' '' }
            Write-InstallerLog "$Operation started: $id"
            for ($attempt=1; $attempt -le $Retries; $attempt++) {
                $result=Invoke-PackageProvider $package $provider $providerOperation
                if ($result.code -eq 0 -or $Operation -in @('Uninstall','Update','Repair')) { break }
                if ($Operation -eq 'Install' -and (Get-PackageState $package).status -ne 'Missing') { break }
                if ($attempt -lt $Retries) { Start-Sleep -Seconds $attempt }
            }
            if ($result.code -ne 0 -and !($Operation -eq 'Update' -and $provider.kind -eq 'winget' -and $result.code -eq -1978335189)) {
                throw "Provider returned code $($result.code). Check the provider's own logs."
            }
            if ($Operation -ne 'Stage') {
                if ($Target -eq 'Windows') { Refresh-InstallerPath }
                $after=Get-PackageState $package
                if ($Operation -eq 'Uninstall') {
                    if ($after.status -notin @('Missing','Detected')) { throw 'Removal could not be verified.' }
                    Set-Receipt $id '' ''
                } else {
                    if ($after.status -ne 'Installed' -or !$after.version) { throw 'Provider could not confirm identity and version.' }
                    if ($provider.version -and $provider.version -ne $after.version) { throw 'Installed version differs from the catalog pin.' }
                    Set-Receipt $id 'managed' $after.version
                }
            }
            "$Operation finished: $id"
            Write-InstallerLog "$Operation finished: $id"
        } catch {
            $failures[$id]=$true
            Write-Warning "$id - $($_.Exception.Message)"
            Write-InstallerLog "$Operation failed: $id"
        }
    }
    Write-Progress -Activity $activity -Completed
    if ($failures.Count) { throw "$($failures.Count) package operation(s) could not complete." }
}
