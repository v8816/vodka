# The shader hashes depend on the exact DXC build, which changes with the runner image.
$ErrorActionPreference = 'Stop'
$version = '10.0.26100.7175'
$package = "microsoft.windows.sdk.cpp.$version.nupkg"
$dir = New-Item -ItemType Directory -Path (Join-Path $env:RUNNER_TEMP 'vodka-dxc')
$archive = Join-Path $dir.FullName $package
curl.exe --fail --silent --show-error --retry 2 --output $archive "https://api.nuget.org/v3-flatcontainer/microsoft.windows.sdk.cpp/$version/$package"
if ($LASTEXITCODE -ne 0) { throw "Download failed for $package" }
if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne '49a5cf3dac64864d939a11412345052f9a1279ab425f1f36109bab879a1d7044') {
    throw "SHA-256 mismatch for $package"
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [IO.Compression.ZipFile]::OpenRead($archive)
try {
    foreach ($name in 'dxc.exe', 'dxcompiler.dll', 'dxil.dll') {
        $entry = $zip.GetEntry("c/Redist/D3D/x64/$name")
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, (Join-Path $dir.FullName $name))
    }
} finally {
    $zip.Dispose()
}
"DXC=$($dir.FullName)\dxc.exe", "LARP_DXIL=$($dir.FullName)\dxil.dll" |
    Out-File -FilePath $env:GITHUB_ENV -Encoding utf8 -Append
