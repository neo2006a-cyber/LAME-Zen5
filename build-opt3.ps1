param([string]$Source = (Join-Path $PSScriptRoot 'lame-4.1'), [string]$Destination = (Join-Path $PSScriptRoot 'dist'))
$ErrorActionPreference = 'Stop'
if (!(Test-Path (Join-Path $Source 'vc_solution/vs_lame_lame.vcxproj'))) {
    & tar.exe -xzf (Join-Path $PSScriptRoot 'lame-4.1.tar.gz') -C $PSScriptRoot
    if ($LASTEXITCODE -ne 0) { throw 'Source extraction failed' }
}
$Source = (Resolve-Path $Source).Path
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio/Installer/vswhere.exe'
$msbuild = & $vswhere -latest -products '*' -requires Microsoft.Component.MSBuild -find 'MSBuild\**\Bin\MSBuild.exe' | Select-Object -First 1
if (!$msbuild) { throw 'MSBuild not found' }
$solution = Join-Path $Source 'vc_solution'
$old = @{CL=$env:CL; _CL_=$env:_CL_; LINK=$env:LINK; _LINK_=$env:_LINK_}
try {
    $env:CL = $null
    $env:LINK = $null
    $env:_CL_ = '/O2 /Ob3 /Oi /Ot /GL /Gy /Gw /arch:AVX512 /fp:precise'
    $env:_LINK_ = '/LTCG /OPT:REF /OPT:ICF'
    foreach ($project in @('vs_lame_lame.vcxproj','vs_lame_enc_dll.vcxproj')) {
        & $msbuild (Join-Path $solution $project) /m /t:Rebuild /p:Configuration=Release /p:Platform=x64 "/p:SolutionDir=$solution/" /p:HaveMpg123=false /p:HaveLibsndfile=false
        if ($LASTEXITCODE -ne 0) { throw "Build failed: $project" }
    }
} finally {
    foreach ($name in $old.Keys) { [Environment]::SetEnvironmentVariable($name, $old[$name], 'Process') }
}
New-Item -ItemType Directory -Force $Destination | Out-Null
foreach ($file in @('lame.exe','lame_enc.dll')) {
    $path = Join-Path $Source "output/x64/Release/$file"
    if (!(Test-Path $path)) { throw "Missing $file" }
    Copy-Item $path $Destination -Force
}
foreach ($file in @('COPYING','LICENSE')) { Copy-Item (Join-Path $Source $file) $Destination -Force }
Get-ChildItem $Destination | Select-Object Name,Length
