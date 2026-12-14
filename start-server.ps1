$ErrorActionPreference = "Stop"
$root = (Get-Location).Path
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:8000/")
try { $listener.Start() } catch { Write-Host "Could not start localhost:8000. Close another server using this port and retry." -ForegroundColor Red; exit 1 }
Start-Process "http://localhost:8000/"
Write-Host "Portfolio running at http://localhost:8000/" -ForegroundColor Green
Write-Host "Keep this window open. Press Ctrl+C to stop."
$mime = @{'.html'='text/html; charset=utf-8';'.css'='text/css';'.js'='application/javascript';'.png'='image/png';'.webp'='image/webp';'.pdf'='application/pdf';'.svg'='image/svg+xml';'.jpg'='image/jpeg'}
while ($listener.IsListening) {
  $ctx = $listener.GetContext(); $path = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'))
  if ([string]::IsNullOrWhiteSpace($path)) { $path = 'index.html' }
  $full = Join-Path $root $path
  if ((Test-Path $full -PathType Container)) { $full = Join-Path $full 'index.html' }
  if (Test-Path $full -PathType Leaf) {
    $ext = [IO.Path]::GetExtension($full).ToLower(); if (!$mime.ContainsKey($ext)) { $mime[$ext] = 'application/octet-stream' }
    $bytes = [IO.File]::ReadAllBytes($full); $ctx.Response.StatusCode = 200; $ctx.Response.ContentType = $mime[$ext]; $ctx.Response.ContentLength64 = $bytes.Length; $ctx.Response.OutputStream.Write($bytes,0,$bytes.Length)
  } else { $bytes = [Text.Encoding]::UTF8.GetBytes('404 - Not Found'); $ctx.Response.StatusCode = 404; $ctx.Response.OutputStream.Write($bytes,0,$bytes.Length) }
  $ctx.Response.OutputStream.Close()
}
