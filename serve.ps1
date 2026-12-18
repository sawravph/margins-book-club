# Tiny static file server for this folder, bound to 127.0.0.1 only. Stop it with Ctrl+C.
param([string]$Root = $PSScriptRoot, [int]$Port = 8765)
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://127.0.0.1:$Port/")
$l.Start()
Write-Host "Serving $Root on http://127.0.0.1:$Port/"
$types = @{ '.html' = 'text/html; charset=utf-8'; '.md' = 'text/plain; charset=utf-8'; '.css' = 'text/css'; '.js' = 'text/javascript' }
while ($l.IsListening) {
  $ctx = $l.GetContext()
  $path = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'))
  if ($path -eq '') { $path = 'index.html' }
  $full = [IO.Path]::GetFullPath((Join-Path $Root $path))
  if ($full.StartsWith($Root) -and (Test-Path $full -PathType Leaf)) {
    $bytes = [IO.File]::ReadAllBytes($full)
    $ext = [IO.Path]::GetExtension($full)
    $ctx.Response.ContentType = $(if ($types[$ext]) { $types[$ext] } else { 'application/octet-stream' })
    $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
  } else { $ctx.Response.StatusCode = 404 }
  $ctx.Response.Close()
}
