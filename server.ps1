$port = 8000
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()
Write-Host "Server running at http://localhost:$port/"
Write-Host "Press Ctrl+C to stop"

while ($true) {
    $context = $listener.GetContext()
    $request = $context.Request
    $response = $context.Response
    
    $localPath = $request.Url.LocalPath
    if ($localPath -eq "/") {
        $localPath = "/CHAKARA.html"
    }
    
    $filePath = "g:\Coding\SLIP" + $localPath.Replace("/", "\")
    
    if (Test-Path $filePath) {
        $content = [System.IO.File]::ReadAllBytes($filePath)
        $response.ContentType = if ($filePath -match "\.js$") { "application/javascript" } 
                               elseif ($filePath -match "\.css$") { "text/css" }
                               elseif ($filePath -match "\.jpg$|\.jpeg$") { "image/jpeg" }
                               elseif ($filePath -match "\.png$") { "image/png" }
                               else { "text/html" }
        $response.OutputStream.Write($content, 0, $content.Length)
    } else {
        $response.StatusCode = 404
        $errorMsg = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
        $response.OutputStream.Write($errorMsg, 0, $errorMsg.Length)
    }
    
    $response.Close()
}
