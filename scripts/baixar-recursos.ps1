$ErrorActionPreference = 'Stop'
$docs = Join-Path $PSScriptRoot '../docs'
$vendor = Join-Path $docs 'vendor'

function Save-Resource([string]$url, [string]$path) {
    New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
    Invoke-WebRequest -Uri $url -OutFile "$path.part"
    Move-Item -LiteralPath "$path.part" -Destination $path -Force
}

function Save-Stylesheet([string]$url, [string]$relativePath) {
    $cssPath = Join-Path $vendor $relativePath
    Save-Resource $url $cssPath
    $css = [IO.File]::ReadAllText($cssPath)
    $assets = [regex]::Matches($css, 'url\(\s*["'']?([^)"''\s]+)') |
        ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
    foreach ($asset in $assets) {
        if ($asset.StartsWith('data:')) { continue }
        $remote = [uri]::new([uri]$url, $asset)
        $file = ($asset -split '[?#]')[0]
        if ($file) { Save-Resource $remote.AbsoluteUri (Join-Path (Split-Path $cssPath) $file) }
    }
}

$fonts = 'https://cdn.jsdelivr.net/npm/@fontsource/poppins@5'
foreach ($weight in 400, 600) {
    Save-Stylesheet "$fonts/latin-$weight.css" "poppins/latin-$weight.css"
}
Save-Resource "$fonts/LICENSE" (Join-Path $vendor 'poppins/LICENSE')

$awesome = 'https://cdn.jsdelivr.net/npm/@fortawesome/fontawesome-free@6.5.1'
Save-Stylesheet "$awesome/css/all.min.css" 'fontawesome/css/all.min.css'
Save-Resource "$awesome/LICENSE.txt" (Join-Path $vendor 'fontawesome/LICENSE.txt')

$devicon = 'https://cdn.jsdelivr.net/gh/devicons/devicon@v2.15.1'
Save-Stylesheet "$devicon/devicon.min.css" 'devicon/devicon.min.css'
Save-Resource "$devicon/LICENSE" (Join-Path $vendor 'devicon/LICENSE')

# Só ativa os caminhos locais depois de obter todas as fontes e licenças.
$index = Join-Path $docs 'index.html'
$html = [IO.File]::ReadAllText($index)
$html = $html.Replace('<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&display=swap" rel="stylesheet">', "<link rel='stylesheet' href='vendor/poppins/latin-400.css'>`n  <link rel='stylesheet' href='vendor/poppins/latin-600.css'>")
$html = $html.Replace('https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css', 'vendor/fontawesome/css/all.min.css')
$html = $html.Replace("$devicon/devicon.min.css", 'vendor/devicon/devicon.min.css')
[IO.File]::WriteAllText($index, $html, [Text.UTF8Encoding]::new($false))
