$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")
$ff = (Get-Command ffmpeg -ErrorAction SilentlyContinue).Source
if (-not $ff) { $ff = (Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Recurse -Filter ffmpeg.exe | Select-Object -First 1).FullName }
if (-not $ff) { Write-Error "ffmpeg not found"; exit 1 }
$src = "D:\Portfolio\Assets"
$bak = "D:\Portfolio\Originales"
New-Item -ItemType Directory -Force $bak | Out-Null
@(Get-ChildItem $src -Filter *.mp4) | ForEach-Object {
  $orig = Join-Path $bak $_.Name
  if (-not (Test-Path $orig)) { Move-Item $_.FullName $orig }
  $out = Join-Path $src $_.Name
  & $ff -y -loglevel error -stats -i $orig -vf "scale='min(1920,iw)':-2" -c:v libx264 -preset slow -crf 26 -pix_fmt yuv420p -c:a aac -b:a 128k -movflags +faststart $out
  "{0}: {1:N1} MB -> {2:N1} MB" -f $_.Name, ((Get-Item $orig).Length/1MB), ((Get-Item $out).Length/1MB)
}
